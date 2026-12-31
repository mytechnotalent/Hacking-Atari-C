;
; FILE: kernel.s
;
; DESCRIPTION:
; Vault Chase Kernel Functions. Draws the text, and below it the maze, one
; line after the other while the beam moves. A scanline is 76 cycles long.
; Comments give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _g_maze_pf0                                         ; maze, columns 0 to 3
  .import   _g_maze_pf1                                         ; maze, columns 4 to 11
  .import   _g_maze_pf2                                         ; maze, columns 12 to 19
  .import   _BannerPlace                                        ; places the text
  .import   _BannerDraw                                         ; draws the text
  .export   _g_maze_first: abs                                  ; first line of the maze in the tables
  .export   _g_runner_x: abs                                    ; left edge of the runner
  .export   _g_runner_y: abs                                    ; top row of the runner
  .export   _g_runner_art: abs                                  ; first picture line of the runner
  .export   _g_runner_side: abs                                 ; 0, or 8 to mirror the runner
  .export   _g_guard_x: abs                                     ; left edge of the guard
  .export   _g_guard_y: abs                                     ; top row of the guard
  .export   _g_guard_art: abs                                   ; first picture line of the guard
  .export   _g_guard_color: abs                                 ; color of the guard
  .export   _g_coin_x: abs                                      ; column of the coin
  .export   _g_coin_y: abs                                      ; top row of the coin
  .export   _g_coin_size: abs                                   ; width of the coin
  .export   PlaceSprite                                         ; places one object
  .export   _KernelPlace                                        ; places the text and the coin
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 88                              ; rows on the screen, as in kernel.h
SPRITE_ROWS                   = 8                               ; rows of a sprite
COIN_ROWS                     = 3                               ; rows of a coin
COIN_ON                       = 2                               ; value that shows the coin
DELAY_ON                      = 1                               ; value that lets a sprite wait
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_RUNNER                  = $1E                             ; color of the runner and of the coin

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_maze_first:
  .res      1                                                   ; first line of the maze in the tables
_g_runner_x:
  .res      1                                                   ; left edge of the runner
_g_runner_y:
  .res      1                                                   ; top row of the runner
_g_runner_art:
  .res      1                                                   ; first picture line of the runner
_g_runner_side:
  .res      1                                                   ; 0, or 8 to mirror the runner
_g_guard_x:
  .res      1                                                   ; left edge of the guard
_g_guard_y:
  .res      1                                                   ; top row of the guard
_g_guard_art:
  .res      1                                                   ; first picture line of the guard
_g_guard_color:
  .res      1                                                   ; color of the guard
_g_coin_x:
  .res      1                                                   ; column of the coin
_g_coin_y:
  .res      1                                                   ; top row of the coin
_g_coin_size:
  .res      1                                                   ; width of the coin
KERNEL_LINE:
  .res      1                                                   ; keeps the line of the maze

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Places a sprite, always in one scanline.
;
; @details The fine move is kept in A, and must be stored right after this.
;
; @param   a     left edge in pixels
; @param   resp  register for the rough position
; @retval  None
;
  .macro    PlaceFast resp                                      ; begin of the macro
  .local    PlaceFast_Divide                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_LINE                                         ; use up 3 cycles (cycle 3)
  sec                                                           ; set carry for the subtract (cycle 5)
PlaceFast_Divide:
  sbc       #15                                                 ; subtract 15 pixels
  bcs       PlaceFast_Divide                                    ; branch until below 0
  .assert   >PlaceFast_Divide = >*, lderror, "crosses a page"   ; stop if the loop crosses a page
  eor       #7                                                  ; turn the rest into a fine move
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  sta       a:resp                                              ; set rough position (cycle 73 at most)
  sta       WSYNC                                               ; wait for next scanline
  .endmacro                                                     ; end of the macro

;
; @brief   Sets the rough column and fine move of one object.
;
; @details Each turn of the loop is 5 cycles, or 15 pixels. What is left over
;          becomes a fine move of -8 to +7 pixels.
;
; @param   a  left edge in pixels, 0 to 159
; @param   x  0 or 1 sprite, 2 or 3 shot, 4 ball
; @retval  None
;
PlaceSprite:
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_LINE                                         ; use up 3 cycles (cycle 3)
  sec                                                           ; set carry for the subtract (cycle 5)
PlaceSprite_Divide:
  sbc       #15                                                 ; subtract 15 pixels
  bcs       PlaceSprite_Divide                                  ; branch until below 0
  .assert   >PlaceSprite_Divide = >*, lderror, "crosses a page" ; stop if the loop crosses a page
  eor       #7                                                  ; turn the rest into a fine move
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  sta       RESP0,x                                             ; set rough position to the beam
  sta       HMP0,x                                              ; store fine move
  rts                                                           ; return to caller

;
; @brief   Moves the text and the coin into place.
;
; @param   None
; @retval  None
;
_KernelPlace:
  sta       HMCLR                                               ; clear all fine moves
  lda       _g_coin_x                                           ; load column of the coin
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  jmp       _BannerPlace                                        ; jump to function

;
; @brief   Draws the text and the whole maze.
;
; @details Each row is two scanlines. The first one shows both sprites and the
;          walls, all of it left of the beam, and works out the coin. The
;          second one shows the coin and works out both sprites.
;
;          A holds the picture of the runner from one row to the next. The
;          picture of the guard waits inside GRP1, because VDELP1 delays it
;          until GRP0 is written.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear moves, or the coin would move twice
  lda       #COLOR_RUNNER                                       ; load color of the runner
  sta       COLUP0                                              ; store color of the first sprite
  lda       _g_runner_side                                      ; load side of the runner
  sta       REFP0                                               ; store mirror of the first sprite
  lda       _g_guard_color                                      ; load color of the guard
  sta       COLUP1                                              ; store color of the second sprite
  lda       _g_coin_size                                        ; load width of the coin
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_runner_x                                         ; load left edge of the runner
  PlaceFast RESP0                                               ; place the first sprite
  sta       HMP0                                                ; store fine move
  lda       _g_guard_x                                          ; load left edge of the guard
  PlaceFast RESP1                                               ; place the second sprite
  sta       HMP1                                                ; store fine move
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  lda       #DELAY_ON                                           ; load delay on value
  sta       VDELP1                                              ; store delay of the second sprite
  ldy       _g_maze_first                                       ; load first line of the maze in the tables
  ldx       #0                                                  ; load first row
  txa                                                           ; clear picture of the first sprite
  sta       CXCLR                                               ; clear touches, forget what has touched
KernelDraw_Row:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  lda       _g_maze_pf0,y                                       ; load maze columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 10, before 22)
  lda       _g_maze_pf1,y                                       ; load maze columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 17, before 28)
  lda       _g_maze_pf2,y                                       ; load maze columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 24, before 38)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  and       #7                                                  ; test for a new line, every 8 rows
  bne       KernelDraw_Same_Line                                ; branch if on the same line
  iny                                                           ; increment line of the maze
KernelDraw_Same_Line:
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_coin_y                                           ; subtract top row of the coin
  cmp       #COIN_ROWS                                          ; compare with rows of a coin
  lda       #0                                                  ; load coin off value
  bcs       KernelDraw_Keep_Coin                                ; branch if above or below
  lda       #COIN_ON                                            ; load coin on value
KernelDraw_Keep_Coin:
  sta       WSYNC                                               ; wait for next scanline (cycle 53)
  sta       ENAM0                                               ; store first shot
  sty       KERNEL_LINE                                         ; keep line of the maze
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_guard_y                                          ; subtract top row of the guard
  cmp       #SPRITE_ROWS                                        ; compare with sprite height
  bcs       KernelDraw_No_Guard                                 ; branch if above or below
  adc       _g_guard_art                                        ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
KernelDraw_Show_Guard:
  sta       GRP1                                                ; store second sprite
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_runner_y                                         ; subtract top row of the runner
  cmp       #SPRITE_ROWS                                        ; compare with sprite height
  bcs       KernelDraw_No_Runner                                ; branch if above or below
  adc       _g_runner_art                                       ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
KernelDraw_Keep_Runner:
  ldy       KERNEL_LINE                                         ; load line of the maze
  cpx       #KERNEL_ROWS                                        ; compare with number of rows
  bne       KernelDraw_Row                                      ; branch if not the last row (cycle 60)
  beq       KernelDraw_Done                                     ; branch always
KernelDraw_No_Guard:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Show_Guard                               ; branch always
KernelDraw_No_Runner:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Keep_Runner                              ; branch always
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load empty walls
  sta       PF0                                                 ; store walls
  sta       PF1                                                 ; store walls
  sta       PF2                                                 ; store walls
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load empty picture
  sta       GRP1                                                ; store second sprite
  sta       GRP0                                                ; store first sprite
  sta       ENAM0                                               ; store first shot
  sta       VDELP1                                              ; store delay of the second sprite
  sta       REFP0                                               ; store 0, or the text would be mirrored
  rts                                                           ; return to caller

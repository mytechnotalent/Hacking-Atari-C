;
; FILE: kernel.s
;
; DESCRIPTION:
; Sky Swarm Kernel Functions. Draws the text, and below it the sky with
; everything that flies, while the beam moves. A scanline is 76 cycles long.
; Comments give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _BannerPlace                                        ; places the text
  .import   _BannerDraw                                         ; draws the text
  .export   _g_ship_x: abs                                      ; left edge of the ship
  .export   _g_ship_art: abs                                    ; first picture line of the ship
  .export   _g_shot_x: abs                                      ; column of the shot
  .export   _g_shot_y: abs                                      ; top row of the shot
  .export   PlaceSprite                                         ; places one object
  .export   _KernelPlace                                        ; places the text and the shots
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 88                              ; rows on the screen, as in kernel.h
SHIP_Y                        = 80                              ; top row of the ship, as in kernel.h
SHIP_ROWS                     = 8                               ; rows of the ship
SHOT_ROWS                     = 3                               ; rows of a shot
SIZE_SHOT                     = $10                             ; width of a shot
SHOT_ON                       = 2                               ; value that shows a shot
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_SHIP                    = $9C                             ; color of the ship and its shot
COLOR_GROUND                  = $C4                             ; color of the ground

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_ship_x:
  .res      1                                                   ; left edge of the ship
_g_ship_art:
  .res      1                                                   ; first picture line of the ship
_g_shot_x:
  .res      1                                                   ; column of the shot
_g_shot_y:
  .res      1                                                   ; top row of the shot
KERNEL_LINE:
  .res      1                                                   ; picture of the ship for the next row
KERNEL_SHOT:
  .res      1                                                   ; keeps the shot until the next row

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Draws the first scanline of a row.
;
; @details It shows what is ready, and works out the shot of the next row. X
;          is the row.
;
; @param   x  row
; @retval  None
;
  .macro    RowTop                                              ; begin of the macro
  .local    RowTop_Keep_Shot                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_SHOT                                         ; load shot
  sta       ENAM0                                               ; store first shot (cycle 6, before 22)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_shot_y                                           ; subtract top row of the shot
  cmp       #SHOT_ROWS                                          ; compare with rows of a shot
  lda       #0                                                  ; load shot off value
  bcs       RowTop_Keep_Shot                                    ; branch if above or below
  lda       #SHOT_ON                                            ; load shot on value
RowTop_Keep_Shot:
  sta       KERNEL_SHOT                                         ; keep shot for the next row
  .endmacro                                                     ; end of the macro

;
; @brief   Places a sprite, always in one scanline.
;
; @details The column in A must be 149 or less.
;
; @param   a     left edge in pixels, 0 to 149
; @param   resp  register for the rough position
; @param   hmp   register for the fine move
; @retval  None
;
  .macro    PlaceFast resp, hmp                                 ; begin of the macro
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
  sta       a:resp                                              ; set rough position to the beam
  sta       hmp                                                 ; store fine move (cycle 70 at most)
  .endmacro                                                     ; end of the macro

;
; @brief   Sets the rough column and fine move of one object.
;
; @details Each turn of the loop is 5 cycles, or 15 pixels. What is left over
;          becomes a fine move of -8 to +7 pixels.
;
; @param   a  left edge in pixels, 0 to 152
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
; @brief   Moves the text and the shot into place.
;
; @param   None
; @retval  None
;
_KernelPlace:
  sta       HMCLR                                               ; clear all fine moves
  lda       _g_shot_x                                           ; load column of the shot
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  jmp       _BannerPlace                                        ; jump to function

;
; @brief   Draws the text and the whole sky.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear moves, or the shot would move twice
  lda       #COLOR_SHIP                                         ; load color of the ship
  sta       COLUP0                                              ; store color of the first sprite
  lda       #SIZE_SHOT                                          ; load width of a shot
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_ship_x                                           ; load left edge of the ship
  PlaceFast RESP0, HMP0                                         ; place the first sprite
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  ldx       #0                                                  ; load 0
  stx       KERNEL_SHOT                                         ; clear shot
  sta       WSYNC                                               ; wait for next scanline
  sta       HMCLR                                               ; clear all fine moves
  lda       #0                                                  ; load empty picture
  sta       KERNEL_LINE                                         ; keep picture of the ship
KernelDraw_Ground_Row:
  RowTop                                                        ; show what is ready
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_LINE                                         ; load picture of the ship
  sta       GRP0                                                ; store first sprite (cycle 6, before 22)
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       #SHIP_Y                                             ; subtract top row of the ship
  cmp       #SHIP_ROWS                                          ; compare with rows of the ship
  bcs       KernelDraw_No_Ship                                  ; branch if above or below
  adc       _g_ship_art                                         ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
  bcc       KernelDraw_Keep_Ship                                ; branch always
KernelDraw_No_Ship:
  lda       #0                                                  ; load empty picture
KernelDraw_Keep_Ship:
  sta       KERNEL_LINE                                         ; keep picture of the ship
  cpx       #KERNEL_ROWS                                        ; compare with number of rows
  bne       KernelDraw_Ground_Row                               ; branch if not the last row
  lda       #0                                                  ; load empty picture
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; store first sprite
  sta       ENAM0                                               ; store first shot
  lda       #COLOR_GROUND                                       ; load color of the ground
  sta       COLUBK                                              ; store background color
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load black
  sta       COLUBK                                              ; store background color
  rts                                                           ; return to caller

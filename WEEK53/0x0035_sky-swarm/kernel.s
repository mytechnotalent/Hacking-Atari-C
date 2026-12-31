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
  .import   _g_lane_colors                                      ; color of each lane
  .import   _g_lane_arts                                        ; first picture line of each lane
  .import   _g_lane_shifts                                      ; way to the first thing in a lane
  .import   _g_lane_sizes                                       ; number of copies for each lane
  .import   _BannerPlace                                        ; places the text
  .import   _BannerDraw                                         ; draws the text
  .export   _g_lanes: abs                                       ; things in each lane, a bit for each column
  .export   _g_lane_end: abs                                    ; first lane at the bottom that is empty
  .export   _g_swarm_x: abs                                     ; left edge of the swarm
  .export   _g_saucer_x: abs                                    ; left edge of the saucer
  .export   _g_sky_gap: abs                                     ; empty rows between lane 0 and lane 1
  .export   _g_ship_x: abs                                      ; left edge of the ship
  .export   _g_ship_art: abs                                    ; first picture line of the ship
  .export   _g_shot_x: abs                                      ; column of the shot
  .export   _g_shot_y: abs                                      ; top row of the shot
  .export   _g_burst: abs                                       ; frames until the burst is gone, or 0
  .export   _g_bomb_x: abs                                      ; column of the bomb
  .export   _g_bomb_y: abs                                      ; top row of the bomb
  .export   _g_wings: abs                                       ; goes up by 8 in each step of the wings
  .export   PlaceSprite                                         ; places one object
  .export   _KernelPlace                                        ; places the text and the shots
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 88                              ; rows on the screen, as in kernel.h
LANE_COUNT                    = 7                               ; number of lanes, as in kernel.h
SHIP_Y                        = 80                              ; top row of the ship, as in kernel.h
SHIP_ROWS                     = 8                               ; rows of the ship
SHOT_ROWS                     = 3                               ; rows of a shot and of a bomb
PLACE_LIMIT                   = 150                             ; first column that takes too long to place
SIZE_SHOT                     = $10                             ; width of a shot
SIZE_BURST                    = $30                             ; width of the burst
SHOT_ON                       = 2                               ; value that shows a shot
WINGS                         = 8                               ; bit of the wings that changes the picture
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_SHIP                    = $9C                             ; color of the ship and its shot
COLOR_GROUND                  = $C4                             ; color of the ground

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_lanes:
  .res      LANE_COUNT                                          ; things in each lane, a bit for each column
_g_swarm_x:
  .res      1                                                   ; left edge of the swarm
_g_saucer_x:
  .res      1                                                   ; left edge of the saucer
_g_lane_end:
  .res      1                                                   ; first lane at the bottom that is empty
_g_wings:
  .res      1                                                   ; goes up by 8 in each step of the wings
_g_sky_gap:
  .res      1                                                   ; empty rows between lane 0 and lane 1
_g_ship_x:
  .res      1                                                   ; left edge of the ship
_g_ship_art:
  .res      1                                                   ; first picture line of the ship
_g_shot_x:
  .res      1                                                   ; column of the shot
_g_shot_y:
  .res      1                                                   ; top row of the shot
_g_burst:
  .res      1                                                   ; frames until the burst is gone, or 0
_g_bomb_x:
  .res      1                                                   ; column of the bomb
_g_bomb_y:
  .res      1                                                   ; top row of the bomb
KERNEL_PLACE:
  .res      1                                                   ; left edge of the sprite in the next lane
KERNEL_LANE:
  .res      1                                                   ; number of the lane, or rows in the gap
KERNEL_STOP:
  .res      1                                                   ; lane at which DrawLanes stops
KERNEL_LINE:
  .res      1                                                   ; line of the picture that comes next
KERNEL_ROW:
  .res      1                                                   ; keeps the row while X is needed
KERNEL_PICTURE:
  .res      1                                                   ; picture for the next scanline
KERNEL_SHOT:
  .res      1                                                   ; keeps the shot until the next row
KERNEL_BOMB:
  .res      1                                                   ; keeps the bomb until the next row

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Draws the first scanline of a row.
;
; @details It shows what is ready, and works out the shot and the bomb of the
;          next row. X is the row.
;
; @param   x  row
; @retval  None
;
  .macro    RowTop                                              ; begin of the macro
  .local    RowTop_Keep_Shot                                    ; new name each time
  .local    RowTop_Keep_Bomb                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_PICTURE                                      ; load picture
  sta       GRP1                                                ; store second sprite (cycle 6)
  lda       KERNEL_SHOT                                         ; load shot
  sta       ENAM0                                               ; store first shot (cycle 12)
  lda       KERNEL_BOMB                                         ; load bomb
  sta       ENABL                                               ; store ball (cycle 18, before 22)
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
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_bomb_y                                           ; subtract top row of the bomb
  cmp       #SHOT_ROWS                                          ; compare with rows of a shot
  lda       #0                                                  ; load shot off value
  bcs       RowTop_Keep_Bomb                                    ; branch if above or below
  lda       #SHOT_ON                                            ; load shot on value
RowTop_Keep_Bomb:
  sta       KERNEL_BOMB                                         ; keep bomb for the next row (cycle 56)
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
  bit       KERNEL_LANE                                         ; use up 3 cycles (cycle 3)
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
  bit       KERNEL_LANE                                         ; use up 3 cycles (cycle 3)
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
; @brief   Moves the text, the shot and the bomb into place.
;
; @param   None
; @retval  None
;
_KernelPlace:
  sta       HMCLR                                               ; clear all fine moves
  lda       _g_shot_x                                           ; load column of the shot
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_bomb_x                                           ; load column of the bomb
  ldx       #4                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  jmp       _BannerPlace                                        ; jump to function

;
; @brief   Works out where the sprite of a lane begins.
;
; @details An empty lane can be left of the screen. It goes to column 0,
;          because placing it there would take too long. Y is the lane.
;
; @param   y  lane
; @retval  None
;
  .macro    FindPlace                                           ; begin of the macro
  .local    FindPlace_Keep_Place                                ; new name each time
  lda       _g_lanes,y                                          ; load things in the lane
  tay                                                           ; move things into index
  lda       _g_lane_shifts,y                                    ; load way to the first thing
  clc                                                           ; clear carry for the add
  adc       _g_swarm_x                                          ; add left edge of the swarm
  cmp       #PLACE_LIMIT                                        ; compare with first column too far right
  bcc       FindPlace_Keep_Place                                ; branch if on the screen
  lda       #0                                                  ; load left edge of the screen
FindPlace_Keep_Place:
  sta       KERNEL_PLACE                                        ; keep left edge of the lane
  .endmacro                                                     ; end of the macro

;
; @brief   Draws lanes until the lane in stop, 6 rows each.
;
; @details The first row places the sprite, the second one moves it, and the
;          last four show its picture of 8 lines.
;
; @param   None
; @retval  None
;
DrawLanes:
  RowTop                                                        ; show what is ready
  lda       KERNEL_PLACE                                        ; load left edge of the lane
  PlaceFast RESP1, HMP1                                         ; place the second sprite
  RowTop                                                        ; show what is ready
  stx       KERNEL_ROW                                          ; keep row
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  ldy       KERNEL_LANE                                         ; load lane
  lda       _g_lane_colors,y                                    ; load color of the lane
  sta       COLUP1                                              ; store color of the second sprite
  ldx       _g_lanes,y                                          ; load things in the lane
  lda       _g_lane_sizes,x                                     ; load number of copies
  sta       NUSIZ1                                              ; store size of the second sprite
  txa                                                           ; move things into accumulator
  beq       DrawLanes_Keep_Line                                 ; branch if empty, picture 0 is empty
  lda       _g_wings                                            ; load wings
  and       #WINGS                                              ; keep the bit that changes the picture
  ora       _g_lane_arts,y                                      ; add first picture line of the lane
DrawLanes_Keep_Line:
  ldx       KERNEL_ROW                                          ; load row
  sta       KERNEL_LINE                                         ; keep picture line
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
  sta       KERNEL_PICTURE                                      ; keep picture for the next scanline
  inc       KERNEL_LANE                                         ; increment lane (cycle 57 at most)
DrawLanes_Next_Row:
  RowTop                                                        ; show what is ready
  sta       WSYNC                                               ; wait for next scanline
  ldy       KERNEL_LINE                                         ; load picture line
  lda       _g_art+1,y                                          ; load next picture line
  sta       GRP1                                                ; store second sprite (cycle 10, before 22)
  iny                                                           ; increment picture line
  iny                                                           ; increment picture line
  sty       KERNEL_LINE                                         ; keep picture line
  lda       _g_art,y                                            ; load picture line
  sta       KERNEL_PICTURE                                      ; keep picture for the next scanline
  tya                                                           ; move picture line into accumulator
  and       #7                                                  ; test for the end, the picture has 8 lines
  bne       DrawLanes_Next_Row                                  ; branch until the picture is done
  sta       KERNEL_PICTURE                                      ; clear picture
  ldy       KERNEL_LANE                                         ; load lane
  cpy       KERNEL_STOP                                         ; compare with last lane
  beq       DrawLanes_Done                                      ; branch if the last lane is done
  FindPlace                                                     ; work out left edge of the lane
  jmp       DrawLanes                                           ; jump to function (cycle 68)
DrawLanes_Done:
  rts                                                           ; return to caller

;
; @brief   Draws the text and the whole sky.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  sta       CXCLR                                               ; clear touches, forget what has touched
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear moves, or the shots would move twice
  lda       #COLOR_SHIP                                         ; load color of the ship
  sta       COLUP0                                              ; store color of the first sprite
  lda       #SIZE_SHOT                                          ; load width of a shot
  ldx       _g_burst                                            ; load frames of the burst
  beq       KernelDraw_Set_Size                                 ; branch if there is no burst
  lda       #SIZE_BURST                                         ; load width of the burst
KernelDraw_Set_Size:
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_ship_x                                           ; load left edge of the ship
  PlaceFast RESP0, HMP0                                         ; place the first sprite
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  lda       _g_saucer_x                                         ; load left edge of the saucer
  sta       KERNEL_PLACE                                        ; keep left edge of the lane
  ldx       #0                                                  ; load 0
  stx       KERNEL_PICTURE                                      ; clear picture
  stx       KERNEL_SHOT                                         ; clear shot
  stx       KERNEL_BOMB                                         ; clear bomb
  stx       KERNEL_LANE                                         ; store lane 0
  inx                                                           ; load lane 1
  stx       KERNEL_STOP                                         ; keep last lane
  dex                                                           ; load 0 again
  sta       WSYNC                                               ; wait for next scanline
  sta       HMCLR                                               ; clear all fine moves
  jsr       DrawLanes                                           ; call function
  lda       _g_sky_gap                                          ; load empty rows
  sta       KERNEL_LINE                                         ; keep number of empty rows
KernelDraw_Gap:
  RowTop                                                        ; show what is ready
  sta       WSYNC                                               ; wait for next scanline
  dec       KERNEL_LINE                                         ; decrement empty rows
  bpl       KernelDraw_Gap                                      ; branch until the gap is done
  ldy       KERNEL_LANE                                         ; load lane
  FindPlace                                                     ; work out left edge of the lane
  lda       _g_lane_end                                         ; load first empty lane
  sta       KERNEL_STOP                                         ; keep last lane
  cmp       KERNEL_LANE                                         ; compare with this lane
  beq       KernelDraw_Low                                      ; branch if no lane is left
  jsr       DrawLanes                                           ; call function
KernelDraw_Low:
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
  sta       GRP1                                                ; store second sprite
  sta       ENAM0                                               ; store first shot
  sta       ENABL                                               ; store ball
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

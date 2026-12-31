;
; FILE: kernel.s
;
; DESCRIPTION:
; Lampkeeper Kernel Functions. Draws the picture scanline by scanline while
; the beam moves. A scanline is 76 cycles long. Comments give the cycle at
; which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_keeper_x                                         ; keeper left edge
  .import   _g_keeper_y                                         ; keeper top row
  .import   _g_keeper_art                                       ; keeper picture
  .import   _g_item_shown_x                                     ; shown item left edge
  .import   _g_item_shown_y                                     ; shown item top row
  .import   _g_item_shown_art                                   ; first picture row of the item
  .import   _g_item_art                                         ; item pictures
  .import   _g_item_held                                        ; carried item
  .import   _g_item_floor_color                                 ; item color in the floor
  .import   _g_shot_xs                                          ; columns of both shots
  .import   _g_shot_ys                                          ; top rows of both shots
  .import   _g_room                                             ; current room
  .import   _g_room_blocks                                      ; column of the side wall in each room
  .import   _g_room_first                                       ; first wall table entry
  .import   _g_room_pf0                                         ; walls, columns 0 to 3
  .import   _g_room_pf1                                         ; walls, columns 4 to 11
  .import   _g_room_pf2                                         ; walls, columns 12 to 19
  .export   _KernelPlaceSprites                                 ; places all objects
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 96                              ; rows on the screen, as in kernel.h
ROOM_ROWS                     = 88                              ; rows above the floor, the last band
SIZE_ITEM                     = $20                             ; normal width, as in item.c
SPRITE_HEIGHT                 = 8                               ; sprite height in rows, as in keeper.h
BLANK_ON                      = 2                               ; value that blanks the screen
SHOT_ON                       = 2                               ; value that shows a shot

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
KERNEL_BAND:
  .res      1                                                   ; keeps the band while Y counts in a picture
KERNEL_SPIT:
  .res      1                                                   ; keeps the spit until the next scanline

;
; Initialize the CODE segment. The CODE segment holds the functions in the
; ROM.
;
  .segment  "CODE"                                              ; functions

;
; @brief   Moves the sprites, shots and side wall into place.
;
; @param   None
; @retval  None
;
_KernelPlaceSprites:
  ldy       _g_room                                             ; load current room
  lda       _g_room_blocks,y                                    ; load side wall column
  ldx       #4                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_shot_xs+1                                        ; load column of the spit
  ldx       #3                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_shot_xs                                          ; load column of the blast
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_item_shown_x                                     ; load shown item left edge
  ldx       #1                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_keeper_x                                         ; load keeper left edge
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  rts                                                           ; return to caller

;
; @brief   Sets the rough column and fine move of one object.
;
; @details A sprite appears where the beam is when RESP0 is written. Each turn
;          of the loop is 5 cycles, or 15 pixels. What is left over becomes a
;          fine move of -8 to +7 pixels.
;
; @param   a  left edge in pixels, 0 to 152
; @param   x  0 keeper, 1 item, 2 blast, 3 spit, 4 side wall
; @retval  None
;
PlaceSprite:
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_BAND                                         ; use up 3 cycles (cycle 3)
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
; @brief   Draws the room, both sprites and both shots.
;
; @details Each row is two scanlines. The first changes the picture, all of it
;          left of the beam, and works out the shots. The second shows the
;          shots and works out the sprites. A holds the keeper picture from
;          one row to the next. The item picture waits inside GRP1, because
;          VDELP1 delays it until GRP0 is written.
;
;          The last band is the floor. Its walls never change, so there is
;          time to show the carried item in it.
;
;          The screen is also blanked here, because C cannot do it on the
;          exact line.
;
; @param   None
; @retval  None
;
_KernelDraw:
  ldy       _g_room_first                                       ; load first wall table entry
  ldx       #0                                                  ; load first row
  txa                                                           ; clear picture of the first sprite
KernelDraw_Row:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store 0, it only counts on row 0 (cycle 8)
  lda       _g_room_pf0,y                                       ; load wall columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 15, before 22)
  lda       _g_room_pf1,y                                       ; load wall columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 22, before 28)
  lda       _g_room_pf2,y                                       ; load wall columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 29, before 38)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  and       #7                                                  ; test for a new band, every 8 rows
  bne       KernelDraw_Same_Band                                ; branch if in the same band
  iny                                                           ; increment wall table entry
KernelDraw_Same_Band:
  sty       KERNEL_BAND                                         ; keep wall table entry (cycle 42)
  lda       #0                                                  ; load shot off value
  cpx       _g_shot_ys+1                                        ; compare with row of the spit
  bne       KernelDraw_Keep_Spit                                ; branch if in another row
  lda       #SHOT_ON                                            ; load shot on value
KernelDraw_Keep_Spit:
  sta       KERNEL_SPIT                                         ; keep spit for the next scanline
  lda       #0                                                  ; load shot off value
  cpx       _g_shot_ys                                          ; compare with row of the blast
  bne       KernelDraw_Second_Line                              ; branch if in another row
  lda       #SHOT_ON                                            ; load shot on value
KernelDraw_Second_Line:
  sta       WSYNC                                               ; wait for next line (cycle 65, before 73)
  sta       ENAM0                                               ; store first shot (cycle 3)
  lda       KERNEL_SPIT                                         ; load spit
  sta       ENAM1                                               ; store second shot (cycle 9)
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_item_shown_y                                     ; subtract top row of the item
  cmp       #SPRITE_HEIGHT                                      ; compare with sprite height
  bcs       KernelDraw_No_Item                                  ; branch if above or below
  ora       _g_item_shown_art                                   ; add first picture row
  tay                                                           ; move picture row into index
  lda       _g_item_art,y                                       ; load picture row
KernelDraw_Show_Item:
  sta       GRP1                                                ; store second sprite (cycle 34)
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_keeper_y                                         ; subtract top row of the keeper
  cmp       #SPRITE_HEIGHT                                      ; compare with sprite height
  bcs       KernelDraw_No_Keeper                                ; branch if above or below
  tay                                                           ; move picture row into index
  lda       _g_keeper_art,y                                     ; load picture row
KernelDraw_Keep_Keeper:
  ldy       KERNEL_BAND                                         ; load wall table entry (cycle 55)
  cpx       #ROOM_ROWS                                          ; compare with first row of the floor
  bne       KernelDraw_Row                                      ; branch if not the last row (cycle 60)
  beq       KernelDraw_Floor                                    ; branch always (cycle 62, before 73)
KernelDraw_No_Item:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Show_Item                                ; branch always
KernelDraw_No_Keeper:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Keep_Keeper                              ; branch always
KernelDraw_Floor:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  lda       _g_room_pf0,y                                       ; load wall columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 10, before 22)
  lda       _g_room_pf1,y                                       ; load wall columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 17, before 28)
  lda       _g_room_pf2,y                                       ; load wall columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 24, before 38)
  sta       RESP1                                               ; place item, the floor is solid (cycle 27)
  lda       #0                                                  ; load mirror off value
  sta       REFP1                                               ; store mirror of the second sprite
  lda       #SIZE_ITEM                                          ; load normal width
  sta       NUSIZ1                                              ; store size of the second sprite
  lda       _g_item_floor_color                                 ; load item color in the floor
  sta       COLUP1                                              ; store color of the second sprite
  lda       _g_item_held                                        ; load carried item
  asl       a                                                   ; multiply by 2
  asl       a                                                   ; multiply by 2
  asl       a                                                   ; multiply by 2
  sta       KERNEL_BAND                                         ; keep picture row, not the band any more
  sta       WSYNC                                               ; wait for next line (cycle 59, before 73)
KernelDraw_Floor_Row:
  inx                                                           ; increment row
  inc       KERNEL_BAND                                         ; increment picture row
  ldy       KERNEL_BAND                                         ; load picture row
  lda       _g_item_art,y                                       ; load picture row
  sta       GRP1                                                ; store second sprite
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_keeper_y                                         ; subtract top row of the keeper
  cmp       #SPRITE_HEIGHT                                      ; compare with sprite height
  bcs       KernelDraw_Floor_Empty                              ; branch if above or below
  tay                                                           ; move picture row into index
  lda       _g_keeper_art,y                                     ; load picture row
KernelDraw_Floor_Show:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  sta       WSYNC                                               ; wait for next scanline
  cpx       #KERNEL_ROWS-1                                      ; compare with last row
  bne       KernelDraw_Floor_Row                                ; branch if not the last row
  beq       KernelDraw_Done                                     ; branch always
KernelDraw_Floor_Empty:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Floor_Show                               ; branch always
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load empty picture
  sta       GRP1                                                ; store second sprite
  sta       GRP0                                                ; store first sprite
  sta       PF0                                                 ; store walls
  sta       PF1                                                 ; store walls
  sta       PF2                                                 ; store walls
  rts                                                           ; return to caller

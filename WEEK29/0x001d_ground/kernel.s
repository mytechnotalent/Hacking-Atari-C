;
; FILE: kernel.s
;
; DESCRIPTION:
; Star Catch Kernel Functions. Draws the text, and below it one lane after
; the other while the beam moves. A scanline is 76 cycles long. Comments
; give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _BannerDraw                                         ; draws the text
  .export   _g_sky_color: abs                                   ; color of the sky
  .export   _g_catcher_x: abs                                   ; left edge of the catcher
  .export   _g_catcher_lane: abs                                ; lane of the catcher
  .export   _g_catcher_art: abs                                 ; first picture line of the catcher
  .export   PlaceSprite                                         ; places one object
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
LANE_COUNT                    = 8                               ; number of lanes, as in kernel.h
LANE_GROUND                   = 7                               ; number of the ground, as in kernel.h
LAST_LINE                     = 7                               ; last line of a picture
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_CATCHER                 = $9C                             ; color of the catcher
COLOR_GROUND                  = $C4                             ; color of the ground

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_sky_color:
  .res      1                                                   ; color of the sky
_g_catcher_x:
  .res      1                                                   ; left edge of the catcher
_g_catcher_lane:
  .res      1                                                   ; lane of the catcher
_g_catcher_art:
  .res      1                                                   ; first picture line of the catcher
KERNEL_CATCHER:
  .res      2                                                   ; address of the catcher picture, or empty
KERNEL_BACK:
  .res      1                                                   ; color behind the lane

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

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
  bit       KERNEL_CATCHER                                      ; use up 3 cycles (cycle 3)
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
  sta       WSYNC                                               ; wait for next scanline
  sta       HMP0,x                                              ; store fine move
  rts                                                           ; return to caller

;
; @brief   Puts the address of a picture into two bytes.
;
; @details A is the first line of the picture in g_art.
;
; @param   a        first line of the picture in g_art
; @param   address  two bytes that get the address
; @retval  None
;
  .macro    FindPicture address                                 ; begin of the macro
  clc                                                           ; clear carry for the add
  adc       #<_g_art                                            ; add low byte of the table
  sta       address                                             ; store low byte
  lda       #>_g_art                                            ; load high byte of the table
  adc       #0                                                  ; add carry
  sta       address+1                                           ; store high byte
  .endmacro                                                     ; end of the macro

;
; @brief   Draws the text and all lanes, 22 scanlines each.
;
; @details One scanline finds the picture. X is the lane. One scanline finds
;          the color behind the lane. Each line of the pictures is two
;          scanlines high.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear all fine moves
  lda       #COLOR_CATCHER                                      ; load color of the catcher
  sta       COLUP0                                              ; store color of the first sprite
  lda       #0                                                  ; load normal width
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_catcher_x                                        ; load left edge of the catcher
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  ldx       #0                                                  ; load first lane
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
KernelDraw_Lane:
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load first picture line
  cpx       _g_catcher_lane                                     ; compare with lane of the catcher
  bne       KernelDraw_Catcher_Address                          ; branch if in another lane
  lda       _g_catcher_art                                      ; load first picture line of the catcher
KernelDraw_Catcher_Address:
  FindPicture KERNEL_CATCHER                                    ; store picture address, ART_EMPTY is 0
  sta       WSYNC                                               ; wait for next scanline
  ldy       #LAST_LINE                                          ; load last line of a picture
  lda       _g_sky_color                                        ; load color of the sky
  cpx       #LANE_GROUND                                        ; compare with lane of the ground
  bne       KernelDraw_Keep_Back                                ; branch if above the ground
  lda       #COLOR_GROUND                                       ; load color of the ground
KernelDraw_Keep_Back:
  sta       KERNEL_BACK                                         ; keep color behind the lane
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
KernelDraw_Line:
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_BACK                                         ; load color behind the lane
  sta       COLUBK                                              ; store background color (cycle 6)
  lda       (KERNEL_CATCHER),y                                  ; load picture line of the catcher
  sta       GRP0                                                ; store first sprite (cycle 14, before 24)
  sta       WSYNC                                               ; wait for next scanline
  dey                                                           ; decrement picture line
  bpl       KernelDraw_Line                                     ; branch until the last line
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load black
  sta       COLUBK                                              ; store background color
  sta       GRP0                                                ; store first sprite
  inx                                                           ; increment lane
  cpx       #LANE_COUNT                                         ; compare with number of lanes
  beq       KernelDraw_Done                                     ; branch if all lanes are done
  jmp       KernelDraw_Lane                                     ; jump to the next lane
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  rts                                                           ; return to caller

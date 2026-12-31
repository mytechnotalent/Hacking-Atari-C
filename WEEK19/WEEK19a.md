# Week 19a: Every Line and Every Step in Stella

This is the second notebook of [Week 19](WEEK19.md), *To the Right Column: Placing a Sprite*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 19 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK19-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9B` `g_x`, `$9C` `g_row`.

## All the code, and every line explained

Here is the **complete** program: 290 lines, in the folder [`0x0013_place`](0x0013_place). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                          | **What it is**                                        | **This week**                                               |
| --------------------------------- | ----------------------------------------------------- | ----------------------------------------------------------- |
| [`main.c`](0x0013_place/main.c)   | The main loop. Here the program begins                | new or changed: `DrawSprite`, `DrawPicture`, `Move`, `main` |
| [`place.h`](0x0013_place/place.h) | The names in `place.s` that other files may use       | new                                                         |
| [`place.s`](0x0013_place/place.s) | Places a sprite, in assembly                          | new                                                         |
| [`frame.c`](0x0013_place/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                                              |
| [`frame.h`](0x0013_place/frame.h) | The names in `frame.c` that other files may use       | same as before                                              |

#### File: [`main.c`](0x0013_place/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "place.h"
#include <atari2600.h>

/** Rows of the sprite. */
#define SPRITE_ROWS 8
/** Scanlines above the sprite. */
#define LINES_ABOVE 90
/** Color of the sprite, yellow. */
#define COLOR_SPRITE 0x1E
/** Farthest right column of the sprite. */
#define EDGE_RIGHT 152

/** Column of the sprite. */
static unsigned char g_x;
/** Row of the sprite that is drawn. */
static unsigned char g_row;

/** Picture of the sprite, one byte for each row. */
static const unsigned char g_art[SPRITE_ROWS] = {
    0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C};

/**
 * @brief Waits for some scanlines.
 * @param lines Number of the scanlines.
 */
static void __fastcall__ Skip(unsigned char lines) {
    while (lines) {
        TIA.wsync = 0;
        --lines;
    }
}

/**
 * @brief Draws the sprite, two scanlines for each row.
 */
static void DrawSprite(void) {
    for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {
        TIA.wsync = 0;
        TIA.grp0 = g_art[g_row];
        TIA.wsync = 0;
    }
    TIA.wsync = 0;
    TIA.grp0 = 0;
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    DrawSprite();
    FrameEndPicture();
}

/**
 * @brief Moves the sprite one pixel, and back to the left at the
 *        end.
 */
static void Move(void) {
    ++g_x;
    if (g_x > EDGE_RIGHT)
        g_x = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_SPRITE;
    for (;;) {
        FrameBegin();
        PlaceFirst(g_x);
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        Move();
        FrameWaitEnd();
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "place.h"` | Brings in `place.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 12 | `#define SPRITE_ROWS 8` | From now on, `SPRITE_ROWS` means `8`. Rows of the sprite. It needs no memory. |
| 14 | `#define LINES_ABOVE 90` | From now on, `LINES_ABOVE` means `90`. Scanlines above the sprite. It needs no memory. |
| 16 | `#define COLOR_SPRITE 0x1E` | From now on, `COLOR_SPRITE` means `0x1E`. Color of the sprite, yellow. It needs no memory. |
| 18 | `#define EDGE_RIGHT 152` | From now on, `EDGE_RIGHT` means `152`. Farthest right column of the sprite. It needs no memory. |
| 21 | `static unsigned char g_x;` | The variable `g_x`: Column of the sprite. It lies in the RAM. Only this file can use it. |
| 23 | `static unsigned char g_row;` | The variable `g_row`: Row of the sprite that is drawn. It lies in the RAM. Only this file can use it. |
| 26 | `static const unsigned char g_art[SPRITE_ROWS] = {` | The table `g_art`: Picture of the sprite, one byte for each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 27 | `0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C};` | This line has rows 0 to 7 of the sprite. As a picture: `..####..`, `.######.`, `##.##.##`, `########`, `########`, `##.##.##`, `.##..##.`, `..####..`. |
| 33 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 34 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 35 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 36 | `--lines;` | Takes 1 away from `lines`. |
| 37 | `}` | The end of the loop, back to its beginning. |
| 38 | `}` | The end of the function `Skip`. |
| 43 | `static void DrawSprite(void) {` | The function `DrawSprite` begins here. Draws the sprite, two scanlines for each row. |
| 44 | `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {` | A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite. `!=` asks if both sides are different. |
| 45 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 46 | `TIA.grp0 = g_art[g_row];` | Puts `g_art[g_row]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_art`: Picture of the sprite, one byte for each row. `g_row`: Row of the sprite that is drawn. |
| 47 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 48 | `}` | The end of the loop, back to its beginning. |
| 49 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 50 | `TIA.grp0 = 0;` | Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. |
| 51 | `}` | The end of the function `DrawSprite`. |
| 56 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 57 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 58 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the sprite. |
| 59 | `DrawSprite();` | Calls the function `DrawSprite`: Draws the sprite, two scanlines for each row. After that, the program goes on here. |
| 60 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 61 | `}` | The end of the function `DrawPicture`. |
| 67 | `static void Move(void) {` | The function `Move` begins here. Moves the sprite one pixel, and back to the left at the end. |
| 68 | `++g_x;` | Adds 1 to `g_x`. `g_x`: Column of the sprite. |
| 69 | `if (g_x > EDGE_RIGHT)` | Is `g_x > EDGE_RIGHT` true? Then the next part runs. `g_x`: Column of the sprite. `EDGE_RIGHT` is `152`: Farthest right column of the sprite. |
| 70 | `g_x = 0;` | Puts `0` into `g_x`. `g_x`: Column of the sprite. |
| 71 | `}` | The end of the function `Move`. |
| 76 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 77 | `TIA.colup0 = COLOR_SPRITE;` | Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow. |
| 78 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 79 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 80 | `PlaceFirst(g_x);` | Calls the function `PlaceFirst`: Moves the first sprite to a column. It gets `g_x`. After that, the program goes on here. `g_x`: Column of the sprite. |
| 81 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 82 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 83 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 84 | `Move();` | Calls the function `Move`: Moves the sprite one pixel, and back to the left at the end. After that, the program goes on here. |
| 85 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 86 | `}` | The end of the loop, back to its beginning. |
| 87 | `}` | The end of the function `main`. |

#### File: [`place.h`](0x0013_place/place.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef PLACE_H
#define PLACE_H

/**
 * @brief Moves the first sprite to a column. This takes three
 *        scanlines.
 * @param column Left edge in pixels, 0 to 152.
 */
void __fastcall__ PlaceFirst(unsigned char column);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef PLACE_H` | Reads the rest of the file only if `PLACE_H` is not known yet. So nothing is read twice. |
| 8 | `#define PLACE_H` | Remembers that this file was read. From now on, `PLACE_H` is known. |
| 15 | `void __fastcall__ PlaceFirst(unsigned char column);` | Says that there is a function `PlaceFirst`. Its code is in another file. Moves the first sprite to a column. It gets the number `column`: Left edge in pixels, 0 to 152. |
| 17 | `#endif` | The end of `#ifndef`. |

#### File: [`place.s`](0x0013_place/place.s)

```nasm
;
; FILE: place.s
;
; DESCRIPTION:
; Place Functions. Moves a sprite to any column of the screen.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .export   _PlaceFirst                                         ; places the first sprite
  .export   PlaceSprite                                         ; places one object

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
PLACE_SPARE:
  .res      1                                                   ; nobody needs this byte, reading takes time

;
; Initialize the STARTUP segment. It comes first in the ROM, so no loop
; crosses a page.
;
  .segment  "STARTUP"                                           ; first in the ROM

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
  bit       PLACE_SPARE                                         ; use up 3 cycles (cycle 3)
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
; @brief   Moves the first sprite to the column in A.
;
; @param   a  left edge in pixels, 0 to 152
; @retval  None
;
_PlaceFirst:
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 14 | `.export _PlaceFirst` | Lets the other files use: `PlaceFirst`. The compiler puts `_` in front of every name of C. `PlaceFirst`: Moves the first sprite to the column in A. |
| 15 | `.export PlaceSprite` | Lets the other files use: `PlaceSprite`. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 21 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 22 | `PLACE_SPARE:` | `PLACE_SPARE` is the name of this place in the memory. Nobody needs this byte, reading takes time. |
| 23 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 29 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 41 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 42 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 43 | `bit PLACE_SPARE` | Reads `PLACE_SPARE`, but does nothing with it. `PLACE_SPARE`: Nobody needs this byte, reading takes time. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 44 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 45 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 47. |
| 46 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 47 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 45. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 48 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 49 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 50 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 51 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 52 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 53 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 54 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 55 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 56 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 57 | `rts` | Goes back to the place that has called this function. |
| 65 | `_PlaceFirst:` | The function `PlaceFirst` begins here. Moves the first sprite to the column in A. |
| 66 | `ldx #0` | Loads the number `0` into X. |
| 67 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 68 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 69 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 70 | `rts` | Goes back to the place that has called this function. |

#### File: [`frame.c`](0x0013_place/frame.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/*
 * One tick is 64 cycles, and one scanline is 76. Each timer starts at
 * the beginning of a line. These numbers are chosen so that no timer
 * runs out near the end of a line. Else a frame could get one line
 * more now and then, and the picture would jump. All three together
 * make 262 lines.
 */

/** Timer ticks until the picture starts. */
#define VBLANK_TICKS 39
/** Timer ticks for the overscan, below the picture. */
#define OVERSCAN_TICKS 36
/** Timer ticks for a picture that only has text. */
#define PICTURE_TICKS 228
/** Value that turns on vertical sync, or blanks the screen. */
#define SIGNAL_ON 0x02
/** Timer flag bit that is set once time has run out. */
#define TIMER_DONE 0x80

/**
 * @brief Waits until the timer has run out.
 */
static void WaitTimer(void) {
    while (!(RIOT.timint & TIMER_DONE)) {
    }
}

void FrameBegin(void) {
    /* Same value twice, so sync starts early in the line. */
    TIA.wsync = SIGNAL_ON;
    TIA.vsync = SIGNAL_ON;
    TIA.wsync = 0;
    TIA.wsync = 0;
    TIA.wsync = 0;
    TIA.vsync = 0;
    RIOT.tim64t = VBLANK_TICKS;
}

void FrameWaitVisible(void) {
    WaitTimer();
    TIA.wsync = 0;
}

void FrameBeginPicture(void) {
    RIOT.tim64t = PICTURE_TICKS;
    TIA.vblank = 0;
}

void FrameEndPicture(void) {
    WaitTimer();
    TIA.wsync = 0;
    TIA.vblank = SIGNAL_ON;
}

void FrameBeginOverscan(void) {
    /* The timer always starts at the beginning of a line. */
    TIA.wsync = 0;
    RIOT.tim64t = OVERSCAN_TICKS;
}

void FrameWaitEnd(void) {
    WaitTimer();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 19 | `#define VBLANK_TICKS 39` | From now on, `VBLANK_TICKS` means `39`. Timer ticks until the picture starts. It needs no memory. |
| 21 | `#define OVERSCAN_TICKS 36` | From now on, `OVERSCAN_TICKS` means `36`. Timer ticks for the overscan, below the picture. It needs no memory. |
| 23 | `#define PICTURE_TICKS 228` | From now on, `PICTURE_TICKS` means `228`. Timer ticks for a picture that only has text. It needs no memory. |
| 25 | `#define SIGNAL_ON 0x02` | From now on, `SIGNAL_ON` means `0x02`. Value that turns on vertical sync, or blanks the screen. It needs no memory. |
| 27 | `#define TIMER_DONE 0x80` | From now on, `TIMER_DONE` means `0x80`. Timer flag bit that is set once time has run out. It needs no memory. |
| 32 | `static void WaitTimer(void) {` | The function `WaitTimer` begins here. Waits until the timer has run out. |
| 33 | `while (!(RIOT.timint & TIMER_DONE)) {` | Repeats the next part while `!(RIOT.timint & TIMER_DONE)` is true, so not 0. `RIOT.timint` has bit 7 on when the time is over. `TIMER_DONE` is `0x80`: Timer flag bit that is set once time has run out. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 34 | `}` | The end of the loop, back to its beginning. |
| 35 | `}` | The end of the function `WaitTimer`. |
| 37 | `void FrameBegin(void) {` | The function `FrameBegin` begins here. Sends vertical sync and starts vertical blank. |
| 39 | `TIA.wsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. The comment above it says why: Same value twice, so sync starts early in the line. |
| 40 | `TIA.vsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. |
| 41 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 42 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 43 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 44 | `TIA.vsync = 0;` | Puts `0` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. |
| 45 | `RIOT.tim64t = VBLANK_TICKS;` | Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `39`: Timer ticks until the picture starts. |
| 46 | `}` | The end of the function `FrameBegin`. |
| 48 | `void FrameWaitVisible(void) {` | The function `FrameWaitVisible` begins here. Waits for the last line of vertical blank. |
| 49 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 50 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 51 | `}` | The end of the function `FrameWaitVisible`. |
| 53 | `void FrameBeginPicture(void) {` | The function `FrameBeginPicture` begins here. Starts the time of the picture. |
| 54 | `RIOT.tim64t = PICTURE_TICKS;` | Puts `PICTURE_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `PICTURE_TICKS` is `228`: Timer ticks for a picture that only has text. |
| 55 | `TIA.vblank = 0;` | Puts `0` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. |
| 56 | `}` | The end of the function `FrameBeginPicture`. |
| 58 | `void FrameEndPicture(void) {` | The function `FrameEndPicture` begins here. Waits for the end of the picture, and blanks the screen. |
| 59 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 60 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 61 | `TIA.vblank = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. |
| 62 | `}` | The end of the function `FrameEndPicture`. |
| 64 | `void FrameBeginOverscan(void) {` | The function `FrameBeginOverscan` begins here. Starts the overscan timer after the picture. |
| 66 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. The comment above it says why: The timer always starts at the beginning of a line. |
| 67 | `RIOT.tim64t = OVERSCAN_TICKS;` | Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `36`: Timer ticks for the overscan, below the picture. |
| 68 | `}` | The end of the function `FrameBeginOverscan`. |
| 70 | `void FrameWaitEnd(void) {` | The function `FrameWaitEnd` begins here. Waits for the last line of overscan. |
| 71 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 72 | `}` | The end of the function `FrameWaitEnd`. |

#### File: [`frame.h`](0x0013_place/frame.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef FRAME_H
#define FRAME_H

/**
 * @brief Sends vertical sync and starts vertical blank.
 *
 * Finishes the current scanline first, so sync always covers
 * three whole lines.
 */
void FrameBegin(void);

/**
 * @brief Waits for the last line of vertical blank.
 */
void FrameWaitVisible(void);

/**
 * @brief Starts the time of the picture. Only for screens that C
 *        draws.
 */
void FrameBeginPicture(void);

/**
 * @brief Waits for the end of the picture, and blanks the screen.
 */
void FrameEndPicture(void);

/**
 * @brief Starts the overscan timer after the picture.
 */
void FrameBeginOverscan(void);

/**
 * @brief Waits for the last line of overscan.
 */
void FrameWaitEnd(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef FRAME_H` | Reads the rest of the file only if `FRAME_H` is not known yet. So nothing is read twice. |
| 8 | `#define FRAME_H` | Remembers that this file was read. From now on, `FRAME_H` is known. |
| 16 | `void FrameBegin(void);` | Says that there is a function `FrameBegin`. Its code is in another file. Sends vertical sync and starts vertical blank. |
| 21 | `void FrameWaitVisible(void);` | Says that there is a function `FrameWaitVisible`. Its code is in another file. Waits for the last line of vertical blank. |
| 27 | `void FrameBeginPicture(void);` | Says that there is a function `FrameBeginPicture`. Its code is in another file. Starts the time of the picture. |
| 32 | `void FrameEndPicture(void);` | Says that there is a function `FrameEndPicture`. Its code is in another file. Waits for the end of the picture, and blanks the screen. |
| 37 | `void FrameBeginOverscan(void);` | Says that there is a function `FrameBeginOverscan`. Its code is in another file. Starts the overscan timer after the picture. |
| 42 | `void FrameWaitEnd(void);` | Says that there is a function `FrameWaitEnd`. Its code is in another file. Waits for the last line of overscan. |
| 44 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f0e5  main
```

### `main` in `main.c`

#### Step 1 of 25, `main.c` line 77: `TIA.colup0 = COLOR_SPRITE;`

```text
> stepWhile pc!=f0e9      frame 0  line 37  cycle 20
F0E5  lda #$1e
F0E7  sta colup0
A=1E  X=00  Y=00  SP=FD  PC=F0E9
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 36 F0
```

- **What:** Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$1E`.
- **Picture:** There is no frame yet.

#### Step 2 of 25, `main.c` line 79: `FrameBegin();`

```text
> stepWhile pc!=f03a      frame 0  line 37  cycle 26
F0E9  jsr FrameBegin
A=1E  X=00  Y=00  SP=FB  PC=F03A
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*EB*F0 36 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f0ec` to go on.

#### Step 3 of 25, `main.c` line 80: `PlaceFirst(g_x);`

```text
> stepWhile pc!=f016      frame 1  line 0  cycle 25
F0EC  lda g_x
F0EF  jsr PlaceFirst
A=00  X=00  Y=00  SP=FB  PC=F016
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*F1 F0 36 F0
```

- **What:** Calls the function `PlaceFirst`: Moves the first sprite to a column. It gets `g_x`. After that, the program goes on here. `g_x`: Column of the sprite.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 7.

The program runs through lines that you know. Type `stepWhile pc!=f0f2` to go on.

#### Step 4 of 25, `main.c` line 81: `FrameWaitVisible();`

```text
> stepWhile pc!=f050      frame 1  line 3  cycle 15
F0F2  jsr FrameWaitVisible
A=60  X=00  Y=00  SP=FB  PC=F050
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1A F0*F4 F0 36 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0f5` to go on.

#### Step 5 of 25, `main.c` line 82: `DrawPicture();`

```text
> stepWhile pc!=f0c7      frame 1  line 34  cycle 12
F0F5  jsr DrawPicture
A=00  X=00  Y=00  SP=FB  PC=F0C7
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 52 F0*F7 F0 36 F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 6 of 25, `main.c` line 57: `FrameBeginPicture();`

```text
> stepWhile pc!=f058      frame 1  line 34  cycle 18
F0C7  jsr FrameBeginPicture
A=00  X=00  Y=00  SP=F9  PC=F058
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*C9 F0 F7 F0 36 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0ca` to go on.

#### Step 7 of 25, `main.c` line 58: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f083      frame 1  line 34  cycle 43
F0CA  lda #$5a
F0CC  jsr Skip
A=5A  X=00  Y=00  SP=F9  PC=F083
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*CE F0 F7 F0 36 F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the sprite.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f0cf` to go on.

#### Step 8 of 25, `main.c` line 59: `DrawSprite();`

```text
> stepWhile pc!=f09e      frame 1  line 125  cycle 49
F0CF  jsr DrawSprite
A=00  X=00  Y=00  SP=F9  PC=F09E
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0*D1 F0 F7 F0 36 F0
```

- **What:** Calls the function `DrawSprite`: Draws the sprite, two scanlines for each row. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 125 after the vertical sync, at pixel 79.

### `DrawSprite` in `main.c`

#### Step 9 of 25, `main.c` line 44: `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {`

```text
> stepWhile pc!=f0aa      frame 1  line 125  cycle 63
F09E  lda #$00
F0A0  sta g_row
F0A3  lda g_row
F0A6  cmp #$08
F0A8  beq $f0c0
A=00  X=00  Y=00  SP=F9  PC=F0AA
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 125 after the vertical sync, at pixel 121.

#### Step 10 of 25, `main.c` line 45: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0ae      frame 1  line 126  cycle 0
F0AA  lda #$00
F0AC  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F0AE
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 126 after the vertical sync, in the dark part at the left.

#### Step 11 of 25, `main.c` line 46: `TIA.grp0 = g_art[g_row];`

```text
> stepWhile pc!=f0b6      frame 1  line 126  cycle 11
F0AE  ldy g_row
F0B1  lda g_art,y
F0B4  sta grp0
A=3C  X=00  Y=00  SP=F9  PC=F0B6
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** Puts `g_art[g_row]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_art`: Picture of the sprite, one byte for each row. `g_row`: Row of the sprite that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `GRP0` gets `$3C`.
- **Picture:** The beam is in line 126 after the vertical sync, in the dark part at the left.

#### Step 12 of 25, `main.c` line 47: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0ba      frame 1  line 127  cycle 0
F0B6  lda #$00
F0B8  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F0BA
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 127 after the vertical sync, in the dark part at the left.

#### Step 13 of 25, `main.c` line 44: `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {`

```text
> stepWhile pc!=f0aa      frame 1  line 127  cycle 17
F0BA  inc g_row
F0BD  jmp $f0a3
F0A3  lda g_row
F0A6  cmp #$08
F0A8  beq $f0c0
A=01  X=00  Y=00  SP=F9  PC=F0AA
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite.
- **RAM:** `g_row` at `$9C` was 0 and is now **1**.
- **Picture:** The beam is in line 127 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0c0` to go on.

#### Step 14 of 25, `main.c` line 49: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0c4      frame 1  line 142  cycle 0
F0C0  lda #$00
F0C2  sta wsync
A=00  X=00  Y=07  SP=F9  PC=F0C4
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 142 after the vertical sync, in the dark part at the left.

#### Step 15 of 25, `main.c` line 50: `TIA.grp0 = 0;`

```text
> stepWhile pc!=f0c6      frame 1  line 142  cycle 3
F0C4  sta grp0
A=00  X=00  Y=07  SP=F9  PC=F0C6
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `GRP0` gets `$00`.
- **Picture:** The beam is in line 142 after the vertical sync, in the dark part at the left.

#### Step 16 of 25, `main.c` line 51: `}`

```text
> stepWhile pc!=f0d2      frame 1  line 142  cycle 9
F0C6  rts
A=00  X=00  Y=07  SP=FB  PC=F0D2
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** The end of the function `DrawSprite`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 142 after the vertical sync, in the dark part at the left.

#### Step 17 of 25, `main.c` line 60: `FrameEndPicture();`

```text
> stepWhile pc!=f062      frame 1  line 142  cycle 12
F0D2  jmp FrameEndPicture
A=00  X=00  Y=07  SP=FB  PC=F062
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D1 F0 F7 F0 36 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 142 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0f8` to go on.

#### Step 18 of 25, `main.c` line 83: `FrameBeginOverscan();`

```text
> stepWhile pc!=f06e      frame 1  line 227  cycle 17
F0F8  jsr FrameBeginOverscan
A=02  X=00  Y=07  SP=FB  PC=F06E
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*FA F0 36 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0fb` to go on.

#### Step 19 of 25, `main.c` line 84: `Move();`

```text
> stepWhile pc!=f0d5      frame 1  line 228  cycle 18
F0FB  jsr Move
A=24  X=00  Y=07  SP=FB  PC=F0D5
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*FD F0 36 F0
```

- **What:** Calls the function `Move`: Moves the sprite one pixel, and back to the left at the end. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

### `Move` in `main.c`

#### Step 20 of 25, `main.c` line 68: `++g_x;`

```text
> stepWhile pc!=f0d8      frame 1  line 228  cycle 24
F0D5  inc g_x
A=24  X=00  Y=07  SP=FB  PC=F0D8
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*01 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 FD F0 36 F0
```

- **What:** Adds 1 to `g_x`. `g_x`: Column of the sprite.
- **RAM:** `g_x` at `$9B` was 0 and is now **1**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 4.

#### Step 21 of 25, `main.c` line 69: `if (g_x > EDGE_RIGHT)`

```text
> stepWhile pc!=f0e4      frame 1  line 228  cycle 33
F0D8  lda g_x
F0DB  cmp #$99
F0DD  bcc $f0e4
A=01  X=00  Y=07  SP=FB  PC=F0E4
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 01 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 FD F0 36 F0
```

- **What:** Is `g_x > EDGE_RIGHT` true? Then the next part runs. `g_x`: Column of the sprite. `EDGE_RIGHT` is `152`: Farthest right column of the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 31.

#### Step 22 of 25, `main.c` line 71: `}`

```text
> stepWhile pc!=f0fe      frame 1  line 228  cycle 39
F0E4  rts
A=01  X=00  Y=07  SP=FD  PC=F0FE
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 01 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 FD F0 36 F0
```

- **What:** The end of the function `Move`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 49.

#### Step 23 of 25, `main.c` line 85: `FrameWaitEnd();`

```text
> stepWhile pc!=f078      frame 1  line 228  cycle 45
F0FE  jsr FrameWaitEnd
A=01  X=00  Y=07  SP=FB  PC=F078
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 01 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*00*F1 36 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 67.

The program runs through lines that you know. Type `stepWhile pc!=f101` to go on.

#### Step 24 of 25, `main.c` line 86: `}`

```text
> stepWhile pc!=f0e9      frame 1  line 258  cycle 44
F101  jmp $f0e9
A=80  X=00  Y=07  SP=FD  PC=F0E9
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 01 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 00 F1 36 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 64.

---

**Let the sprite be at the right edge.** Start the program again, and type:

```text
> stepWhile pc!=f0d5  Move
> ram $9b #152  g_x = 152
> stepWhile pc!=f0df  here the steps begin
```

#### Step 25 of 25, `main.c` line 70: `g_x = 0;`

```text
> stepWhile pc!=f0e4      frame 1  line 228  cycle 38
F0DF  lda #$00
F0E1  sta g_x
A=00  X=00  Y=07  SP=FB  PC=F0E4
$80  00 F0 00 00 00 00 00 00   00 56 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*00 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 FD F0 36 F0
```

- **What:** Puts `0` into `g_x`. `g_x`: Column of the sprite.
- **RAM:** `g_x` at `$9B` was 153 and is now **0**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 46.

---

[Back to Week 19](WEEK19.md) | [All weeks](../README.md#syllabus)

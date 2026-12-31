# Week 21a: Every Line and Every Step in Stella

This is the second notebook of [Week 21](WEEK21.md), *Digits: A Table with Ten Pictures*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 21 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK21-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_digit`, `$9B` `g_wait`, `$9C` `g_place`, `$9D` `g_rows`.

## All the code, and every line explained

Here is the **complete** program: 249 lines, in the folder [`0x0015_digits`](0x0015_digits). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                           | **What it is**                                        | **This week**                                               |
| ---------------------------------- | ----------------------------------------------------- | ----------------------------------------------------------- |
| [`main.c`](0x0015_digits/main.c)   | The main loop. Here the program begins                | new or changed: `DrawDigit`, `Count`, `DrawPicture`, `main` |
| [`font.s`](0x0015_digits/font.s)   | The pictures of the letters and digits                | new                                                         |
| [`frame.c`](0x0015_digits/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                                              |
| [`frame.h`](0x0015_digits/frame.h) | The names in `frame.c` that other files may use       | same as before                                              |

#### File: [`main.c`](0x0015_digits/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Rows of one digit. */
#define DIGIT_ROWS 8
/** Scanlines above the digit. */
#define LINES_ABOVE 60
/** Scanlines of one row. */
#define ROW_LINES 8
/** Color of the digit, white. */
#define COLOR_DIGIT 0x0E
/** Value that makes the sprite four times as wide. */
#define SIZE_WIDE 0x07
/** Frames in one second. */
#define SECOND 60

/** Table of the digits, from the file font.s. */
extern const unsigned char g_font[];

/** Digit that is shown. */
static unsigned char g_digit;
/** Frames until the next second. */
static unsigned char g_wait;
/** Place in the table that is drawn. */
static unsigned char g_place;
/** Rows that are left. */
static unsigned char g_rows;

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
 * @brief Draws the digit. The top row is the last one in the table.
 */
static void DrawDigit(void) {
    g_place = (g_digit << 3) + DIGIT_ROWS;
    for (g_rows = DIGIT_ROWS; g_rows; --g_rows) {
        --g_place;
        TIA.wsync = 0;
        TIA.grp0 = g_font[g_place];
        Skip(ROW_LINES - 1);
    }
    TIA.wsync = 0;
    TIA.grp0 = 0;
}

/**
 * @brief Counts the frames, and goes to the next digit after one
 *        second.
 */
static void Count(void) {
    if (g_wait) {
        --g_wait;
        return;
    }
    g_wait = SECOND - 1;
    ++g_digit;
    if (g_digit == 10)
        g_digit = 0;
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    DrawDigit();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_DIGIT;
    TIA.nusiz0 = SIZE_WIDE;
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        Count();
        FrameWaitEnd();
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 11 | `#define DIGIT_ROWS 8` | From now on, `DIGIT_ROWS` means `8`. Rows of one digit. It needs no memory. |
| 13 | `#define LINES_ABOVE 60` | From now on, `LINES_ABOVE` means `60`. Scanlines above the digit. It needs no memory. |
| 15 | `#define ROW_LINES 8` | From now on, `ROW_LINES` means `8`. Scanlines of one row. It needs no memory. |
| 17 | `#define COLOR_DIGIT 0x0E` | From now on, `COLOR_DIGIT` means `0x0E`. Color of the digit, white. It needs no memory. |
| 19 | `#define SIZE_WIDE 0x07` | From now on, `SIZE_WIDE` means `0x07`. Value that makes the sprite four times as wide. It needs no memory. |
| 21 | `#define SECOND 60` | From now on, `SECOND` means `60`. Frames in one second. It needs no memory. |
| 24 | `extern const unsigned char g_font[];` | The table `g_font`: Table of the digits, from the file font.s. It is made in another file. This line only says that it exists. |
| 27 | `static unsigned char g_digit;` | The variable `g_digit`: Digit that is shown. It lies in the RAM. Only this file can use it. |
| 29 | `static unsigned char g_wait;` | The variable `g_wait`: Frames until the next second. It lies in the RAM. Only this file can use it. |
| 31 | `static unsigned char g_place;` | The variable `g_place`: Place in the table that is drawn. It lies in the RAM. Only this file can use it. |
| 33 | `static unsigned char g_rows;` | The variable `g_rows`: Rows that are left. It lies in the RAM. Only this file can use it. |
| 39 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 40 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 41 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 42 | `--lines;` | Takes 1 away from `lines`. |
| 43 | `}` | The end of the loop, back to its beginning. |
| 44 | `}` | The end of the function `Skip`. |
| 49 | `static void DrawDigit(void) {` | The function `DrawDigit` begins here. Draws the digit. |
| 50 | `g_place = (g_digit << 3) + DIGIT_ROWS;` | Puts `(g_digit << 3) + DIGIT_ROWS` into `g_place`. `g_place`: Place in the table that is drawn. `g_digit`: Digit that is shown. `DIGIT_ROWS` is `8`: Rows of one digit. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 51 | `for (g_rows = DIGIT_ROWS; g_rows; --g_rows) {` | A loop. It begins with `g_rows = DIGIT_ROWS`. It goes on while `g_rows` is true, and does `--g_rows` after each round. `g_rows`: Rows that are left. `DIGIT_ROWS` is `8`: Rows of one digit. |
| 52 | `--g_place;` | Takes 1 away from `g_place`. `g_place`: Place in the table that is drawn. |
| 53 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 54 | `TIA.grp0 = g_font[g_place];` | Puts `g_font[g_place]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_font`: Table of the digits, from the file font.s. `g_place`: Place in the table that is drawn. |
| 55 | `Skip(ROW_LINES - 1);` | Calls the function `Skip`: Waits for some scanlines. It gets `ROW_LINES - 1`. After that, the program goes on here. `ROW_LINES` is `8`: Scanlines of one row. |
| 56 | `}` | The end of the loop, back to its beginning. |
| 57 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 58 | `TIA.grp0 = 0;` | Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. |
| 59 | `}` | The end of the function `DrawDigit`. |
| 65 | `static void Count(void) {` | The function `Count` begins here. Counts the frames, and goes to the next digit after one second. |
| 66 | `if (g_wait) {` | Is `g_wait` true? Then the next part runs. `g_wait`: Frames until the next second. |
| 67 | `--g_wait;` | Takes 1 away from `g_wait`. `g_wait`: Frames until the next second. |
| 68 | `return;` | Leaves the function now. |
| 69 | `}` | The end of this part. |
| 70 | `g_wait = SECOND - 1;` | Puts `SECOND - 1` into `g_wait`. `g_wait`: Frames until the next second. `SECOND` is `60`: Frames in one second. |
| 71 | `++g_digit;` | Adds 1 to `g_digit`. `g_digit`: Digit that is shown. |
| 72 | `if (g_digit == 10)` | Is `g_digit == 10` true? Then the next part runs. `g_digit`: Digit that is shown. `==` asks if both sides are the same. |
| 73 | `g_digit = 0;` | Puts `0` into `g_digit`. `g_digit`: Digit that is shown. |
| 74 | `}` | The end of the function `Count`. |
| 79 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 80 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 81 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `60`: Scanlines above the digit. |
| 82 | `DrawDigit();` | Calls the function `DrawDigit`: Draws the digit. After that, the program goes on here. |
| 83 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 84 | `}` | The end of the function `DrawPicture`. |
| 89 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 90 | `TIA.colup0 = COLOR_DIGIT;` | Puts `COLOR_DIGIT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_DIGIT` is `0x0E`: Color of the digit, white. |
| 91 | `TIA.nusiz0 = SIZE_WIDE;` | Puts `SIZE_WIDE` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_WIDE` is `0x07`: Value that makes the sprite four times as wide. |
| 92 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 93 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 94 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 95 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 96 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 97 | `Count();` | Calls the function `Count`: Counts the frames, and goes to the next digit after one second. After that, the program goes on here. |
| 98 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 99 | `}` | The end of the loop, back to its beginning. |
| 100 | `}` | The end of the function `main`. |

#### File: [`font.s`](0x0015_digits/font.s)

```nasm
;
; FILE: font.s
;
; DESCRIPTION:
; Font Data. Holds the pictures of all signs that the text can show.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .export   _g_font                                             ; pictures of all signs

;
; Initialize the STARTUP segment. This segment comes first in the ROM, so
; the table begins on a page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; Digits of eight rows each. The bottom row comes first.
;
_g_font:
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; 0
  .byte     $3C, $18, $18, $18, $18, $18, $38, $18              ; 1
  .byte     $7E, $60, $30, $18, $0C, $06, $66, $3C              ; 2
  .byte     $3C, $66, $06, $06, $1C, $06, $66, $3C              ; 3
  .byte     $0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C              ; 4
  .byte     $3C, $66, $06, $06, $7C, $60, $60, $7E              ; 5
  .byte     $3C, $66, $66, $66, $7C, $60, $60, $3C              ; 6
  .byte     $30, $30, $18, $18, $0C, $0C, $06, $7E              ; 7
  .byte     $3C, $66, $66, $66, $3C, $66, $66, $3C              ; 8
  .byte     $38, $0C, $06, $3E, $66, $66, $66, $3C              ; 9
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.export _g_font` | Lets the other files use: `g_font`. The compiler puts `_` in front of every name of C. `g_font`: Pictures of all signs. |
| 18 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 23 | `_g_font:` | `g_font` is the name of this place in the memory. Pictures of all signs. |
| 24 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: 0. The bottom row comes first. |
| 25 | `.byte $3C, $18, $18, $18, $18, $18, $38, $18` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $38, $18`. This is the picture of the sign: 1. The bottom row comes first. |
| 26 | `.byte $7E, $60, $30, $18, $0C, $06, $66, $3C` | These numbers go straight into the ROM: `$7E, $60, $30, $18, $0C, $06, $66, $3C`. This is the picture of the sign: 2. The bottom row comes first. |
| 27 | `.byte $3C, $66, $06, $06, $1C, $06, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $1C, $06, $66, $3C`. This is the picture of the sign: 3. The bottom row comes first. |
| 28 | `.byte $0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C` | These numbers go straight into the ROM: `$0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C`. This is the picture of the sign: 4. The bottom row comes first. |
| 29 | `.byte $3C, $66, $06, $06, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $7C, $60, $60, $7E`. This is the picture of the sign: 5. The bottom row comes first. |
| 30 | `.byte $3C, $66, $66, $66, $7C, $60, $60, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $7C, $60, $60, $3C`. This is the picture of the sign: 6. The bottom row comes first. |
| 31 | `.byte $30, $30, $18, $18, $0C, $0C, $06, $7E` | These numbers go straight into the ROM: `$30, $30, $18, $18, $0C, $0C, $06, $7E`. This is the picture of the sign: 7. The bottom row comes first. |
| 32 | `.byte $3C, $66, $66, $66, $3C, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $3C, $66, $66, $3C`. This is the picture of the sign: 8. The bottom row comes first. |
| 33 | `.byte $38, $0C, $06, $3E, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$38, $0C, $06, $3E, $66, $66, $66, $3C`. This is the picture of the sign: 9. The bottom row comes first. |

#### File: [`frame.c`](0x0015_digits/frame.c)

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

#### File: [`frame.h`](0x0015_digits/frame.h)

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
> stepWhile pc!=f12f  main
```

### `main` in `main.c`

#### Step 1 of 31, `main.c` line 90: `TIA.colup0 = COLOR_DIGIT;`

```text
> stepWhile pc!=f133      frame 0  line 37  cycle 20
F12F  lda #$0e
F131  sta colup0
A=0E  X=00  Y=00  SP=FD  PC=F133
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 66 F0
```

- **What:** Puts `COLOR_DIGIT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_DIGIT` is `0x0E`: Color of the digit, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 2 of 31, `main.c` line 91: `TIA.nusiz0 = SIZE_WIDE;`

```text
> stepWhile pc!=f137      frame 0  line 37  cycle 25
F133  lda #$07
F135  sta nusiz0
A=07  X=00  Y=00  SP=FD  PC=F137
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 66 F0
```

- **What:** Puts `SIZE_WIDE` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_WIDE` is `0x07`: Value that makes the sprite four times as wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ0` gets `$07`.
- **Picture:** There is no frame yet.

#### Step 3 of 31, `main.c` line 93: `FrameBegin();`

```text
> stepWhile pc!=f06a      frame 0  line 37  cycle 31
F137  jsr FrameBegin
A=07  X=00  Y=00  SP=FB  PC=F06A
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*39*F1 66 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f13a` to go on.

#### Step 4 of 31, `main.c` line 94: `FrameWaitVisible();`

```text
> stepWhile pc!=f080      frame 1  line 0  cycle 21
F13A  jsr FrameWaitVisible
A=27  X=00  Y=00  SP=FB  PC=F080
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*3C F1 66 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f13d` to go on.

#### Step 5 of 31, `main.c` line 95: `DrawPicture();`

```text
> stepWhile pc!=f121      frame 1  line 34  cycle 12
F13D  jsr DrawPicture
A=00  X=00  Y=00  SP=FB  PC=F121
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 82 F0*3F F1 66 F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 6 of 31, `main.c` line 80: `FrameBeginPicture();`

```text
> stepWhile pc!=f088      frame 1  line 34  cycle 18
F121  jsr FrameBeginPicture
A=00  X=00  Y=00  SP=F9  PC=F088
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*23*F1 3F F1 66 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f124` to go on.

#### Step 7 of 31, `main.c` line 81: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f0b3      frame 1  line 34  cycle 43
F124  lda #$3c
F126  jsr Skip
A=3C  X=00  Y=00  SP=F9  PC=F0B3
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*28 F1 3F F1 66 F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `60`: Scanlines above the digit.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f129` to go on.

#### Step 8 of 31, `main.c` line 82: `DrawDigit();`

```text
> stepWhile pc!=f0ce      frame 1  line 95  cycle 49
F129  jsr DrawDigit
A=00  X=00  Y=00  SP=F9  PC=F0CE
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   B5 F0*2B F1 3F F1 66 F0
```

- **What:** Calls the function `DrawDigit`: Draws the digit. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 95 after the vertical sync, at pixel 79.

### `DrawDigit` in `main.c`

#### Step 9 of 31, `main.c` line 50: `g_place = (g_digit << 3) + DIGIT_ROWS;`

```text
> stepWhile pc!=f0da      frame 1  line 95  cycle 67
F0CE  lda g_digit
F0D1  asl a
F0D2  asl a
F0D3  asl a
F0D4  clc
F0D5  adc #$08
F0D7  sta g_place
A=08  X=00  Y=00  SP=F9  PC=F0DA
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   B5 F0 2B F1 3F F1 66 F0
```

- **What:** Puts `(g_digit << 3) + DIGIT_ROWS` into `g_place`. `g_place`: Place in the table that is drawn. `g_digit`: Digit that is shown. `DIGIT_ROWS` is `8`: Rows of one digit.
- **RAM:** `g_place` at `$9C` was 0 and is now **8**.
- **Picture:** The beam is in line 95 after the vertical sync, at pixel 133.

#### Step 10 of 31, `main.c` line 51: `for (g_rows = DIGIT_ROWS; g_rows; --g_rows) {`

```text
> stepWhile pc!=f0e4      frame 1  line 96  cycle 3
F0DA  lda #$08
F0DC  sta g_rows
F0DF  lda g_rows
F0E2  beq $f0fe
A=08  X=00  Y=00  SP=F9  PC=F0E4
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 08*08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   B5 F0 2B F1 3F F1 66 F0
```

- **What:** A loop. It begins with `g_rows = DIGIT_ROWS`. It goes on while `g_rows` is true, and does `--g_rows` after each round. `g_rows`: Rows that are left. `DIGIT_ROWS` is `8`: Rows of one digit.
- **RAM:** `g_rows` at `$9D` was 0 and is now **8**.
- **Picture:** The beam is in line 96 after the vertical sync, in the dark part at the left.

#### Step 11 of 31, `main.c` line 52: `--g_place;`

```text
> stepWhile pc!=f0e7      frame 1  line 96  cycle 9
F0E4  dec g_place
A=08  X=00  Y=00  SP=F9  PC=F0E7
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*07 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   B5 F0 2B F1 3F F1 66 F0
```

- **What:** Takes 1 away from `g_place`. `g_place`: Place in the table that is drawn.
- **RAM:** `g_place` at `$9C` was 8 and is now **7**.
- **Picture:** The beam is in line 96 after the vertical sync, in the dark part at the left.

#### Step 12 of 31, `main.c` line 53: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0eb      frame 1  line 97  cycle 0
F0E7  lda #$00
F0E9  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F0EB
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 07 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   B5 F0 2B F1 3F F1 66 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 97 after the vertical sync, in the dark part at the left.

#### Step 13 of 31, `main.c` line 54: `TIA.grp0 = g_font[g_place];`

```text
> stepWhile pc!=f0f3      frame 1  line 97  cycle 11
F0EB  ldy g_place
F0EE  lda g_font,y
F0F1  sta grp0
A=3C  X=00  Y=07  SP=F9  PC=F0F3
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 07 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   B5 F0 2B F1 3F F1 66 F0
```

- **What:** Puts `g_font[g_place]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_font`: Table of the digits, from the file font.s. `g_place`: Place in the table that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `GRP0` gets `$3C`.
- **Picture:** The beam is in line 97 after the vertical sync, in the dark part at the left.

#### Step 14 of 31, `main.c` line 55: `Skip(ROW_LINES - 1);`

```text
> stepWhile pc!=f0b3      frame 1  line 97  cycle 19
F0F3  lda #$07
F0F5  jsr Skip
A=07  X=00  Y=07  SP=F7  PC=F0B3
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 07 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *F7 F0 2B F1 3F F1 66 F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `ROW_LINES - 1`. After that, the program goes on here. `ROW_LINES` is `8`: Scanlines of one row.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 97 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0f8` to go on.

#### Step 15 of 31, `main.c` line 51: `for (g_rows = DIGIT_ROWS; g_rows; --g_rows) {`

```text
> stepWhile pc!=f0e4      frame 1  line 104  cycle 58
F0F8  dec g_rows
F0FB  jmp $f0df
F0DF  lda g_rows
F0E2  beq $f0fe
A=07  X=00  Y=00  SP=F9  PC=F0E4
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 07*07 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 2B F1 3F F1 66 F0
```

- **What:** A loop. It begins with `g_rows = DIGIT_ROWS`. It goes on while `g_rows` is true, and does `--g_rows` after each round. `g_rows`: Rows that are left. `DIGIT_ROWS` is `8`: Rows of one digit.
- **RAM:** `g_rows` at `$9D` was 8 and is now **7**.
- **Picture:** The beam is in line 104 after the vertical sync, at pixel 106.

The program runs through lines that you know. Type `stepWhile pc!=f0fe` to go on.

#### Step 16 of 31, `main.c` line 57: `TIA.wsync = 0;`

```text
> stepWhile pc!=f100      frame 1  line 161  cycle 0
F0FE  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F100
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 2B F1 3F F1 66 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 161 after the vertical sync, in the dark part at the left.

#### Step 17 of 31, `main.c` line 58: `TIA.grp0 = 0;`

```text
> stepWhile pc!=f102      frame 1  line 161  cycle 3
F100  sta grp0
A=00  X=00  Y=00  SP=F9  PC=F102
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 2B F1 3F F1 66 F0
```

- **What:** Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `GRP0` gets `$00`.
- **Picture:** The beam is in line 161 after the vertical sync, in the dark part at the left.

#### Step 18 of 31, `main.c` line 59: `}`

```text
> stepWhile pc!=f12c      frame 1  line 161  cycle 9
F102  rts
A=00  X=00  Y=00  SP=FB  PC=F12C
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 2B F1 3F F1 66 F0
```

- **What:** The end of the function `DrawDigit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 161 after the vertical sync, in the dark part at the left.

#### Step 19 of 31, `main.c` line 83: `FrameEndPicture();`

```text
> stepWhile pc!=f092      frame 1  line 161  cycle 12
F12C  jmp FrameEndPicture
A=00  X=00  Y=00  SP=FB  PC=F092
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 2B F1 3F F1 66 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 161 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f140` to go on.

#### Step 20 of 31, `main.c` line 96: `FrameBeginOverscan();`

```text
> stepWhile pc!=f09e      frame 1  line 227  cycle 17
F140  jsr FrameBeginOverscan
A=02  X=00  Y=00  SP=FB  PC=F09E
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0*42 F1 66 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f143` to go on.

#### Step 21 of 31, `main.c` line 97: `Count();`

```text
> stepWhile pc!=f103      frame 1  line 228  cycle 18
F143  jsr Count
A=24  X=00  Y=00  SP=FB  PC=F103
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0*45 F1 66 F0
```

- **What:** Calls the function `Count`: Counts the frames, and goes to the next digit after one second. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

### `Count` in `main.c`

#### Step 22 of 31, `main.c` line 66: `if (g_wait) {`

```text
> stepWhile pc!=f10c      frame 1  line 228  cycle 25
F103  lda g_wait
F106  beq $f10c
A=00  X=00  Y=00  SP=FB  PC=F10C
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Is `g_wait` true? Then the next part runs. `g_wait`: Frames until the next second.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 7.

#### Step 23 of 31, `main.c` line 70: `g_wait = SECOND - 1;`

```text
> stepWhile pc!=f111      frame 1  line 228  cycle 31
F10C  lda #$3b
F10E  sta g_wait
A=3B  X=00  Y=00  SP=FB  PC=F111
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Puts `SECOND - 1` into `g_wait`. `g_wait`: Frames until the next second. `SECOND` is `60`: Frames in one second.
- **RAM:** `g_wait` at `$9B` was 0 and is now **59**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 25.

#### Step 24 of 31, `main.c` line 71: `++g_digit;`

```text
> stepWhile pc!=f114      frame 1  line 228  cycle 37
F111  inc g_digit
A=3B  X=00  Y=00  SP=FB  PC=F114
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Adds 1 to `g_digit`. `g_digit`: Digit that is shown.
- **RAM:** `g_digit` at `$9A` was 0 and is now **1**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 43.

#### Step 25 of 31, `main.c` line 72: `if (g_digit == 10)`

```text
> stepWhile pc!=f120      frame 1  line 228  cycle 46
F114  lda g_digit
F117  cmp #$0a
F119  bne $f120
A=01  X=00  Y=00  SP=FB  PC=F120
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Is `g_digit == 10` true? Then the next part runs. `g_digit`: Digit that is shown.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 70.

#### Step 26 of 31, `main.c` line 74: `}`

```text
> stepWhile pc!=f146      frame 1  line 228  cycle 52
F120  rts
A=01  X=00  Y=00  SP=FD  PC=F146
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** The end of the function `Count`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 88.

#### Step 27 of 31, `main.c` line 98: `FrameWaitEnd();`

```text
> stepWhile pc!=f0a8      frame 1  line 228  cycle 58
F146  jsr FrameWaitEnd
A=01  X=00  Y=00  SP=FB  PC=F0A8
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0*48 F1 66 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 106.

The program runs through lines that you know. Type `stepWhile pc!=f149` to go on.

#### Step 28 of 31, `main.c` line 99: `}`

```text
> stepWhile pc!=f137      frame 1  line 258  cycle 48
F149  jmp $f137
A=80  X=00  Y=00  SP=FD  PC=F137
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 48 F1 66 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 76.

The program runs through lines that you know. Type `stepWhile pc!=f108` to go on.

#### Step 29 of 31, `main.c` line 67: `--g_wait;`

```text
> stepWhile pc!=f10b      frame 2  line 228  cycle 30
F108  dec g_wait
A=3B  X=00  Y=00  SP=FB  PC=F10B
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01*3A 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Takes 1 away from `g_wait`. `g_wait`: Frames until the next second.
- **RAM:** `g_wait` at `$9B` was 59 and is now **58**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 22.

#### Step 30 of 31, `main.c` line 68: `return;`

```text
> stepWhile pc!=f146      frame 2  line 228  cycle 36
F10B  rts
A=3B  X=00  Y=00  SP=FD  PC=F146
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 3A 08 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 40.

---

**Let the digit be 9, one frame before the next second.** Start the program again, and type:

```text
> stepWhile pc!=f103  Count
> ram $9a #9  g_digit = 9
> ram $9b #0  g_wait = 0
> stepWhile pc!=f11b  here the steps begin
```

#### Step 31 of 31, `main.c` line 73: `g_digit = 0;`

```text
> stepWhile pc!=f120      frame 1  line 228  cycle 51
F11B  lda #$00
F11D  sta g_digit
A=00  X=00  Y=00  SP=FB  PC=F120
$80  F0 00 00 00 00 00 00 00   96 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*00 3B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 B5 F0   F7 F0 94 F0 45 F1 66 F0
```

- **What:** Puts `0` into `g_digit`. `g_digit`: Digit that is shown.
- **RAM:** `g_digit` at `$9A` was 10 and is now **0**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 85.

---

[Back to Week 21](WEEK21.md) | [All weeks](../README.md#syllabus)

# Week 21: Digits: A Table with Ten Pictures

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Find the right eight bytes for a digit
- Explain why the bottom row comes first
- Count seconds with the frames

This week belongs to **Chapter 21: Digits** of the [FREE book, Part 2: Drawing on a TV](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 20

Last week was about *The Joystick: You Are in Control*. You should be able to explain these sentences in your own words:

- `RIOT.swcha` has the four directions in its upper four bits.
- A pushed direction is a 0.
- Before you move, ask if there is room.
- Put brackets around a mask.

---

| ![Stella](img/WEEK21-FIG01.png) | ![Stella](img/WEEK21-FIG02.png) |
| :---: | :---: |
| *After two seconds.* | *After five seconds.* |

| ![Stella](img/WEEK21-FIG03.png) |
| :---: |
| *After the 9, it begins again with the 0.* |

A game needs points, lives and levels. So it must be able to write numbers. This week you show one digit. It counts the seconds.

---

## Part 1: Ten pictures in a row

The TIA has no letters and no digits. For it, a 7 is only a little picture. So somebody has to draw all ten digits, 8 rows for each. Such a set of pictures is called a **font**.

All ten lie in one table, one behind the other. The 0 has the places 0 to 7, the 1 has 8 to 15, the 2 has 16 to 23. Where does digit number 5 begin? At 5 times 8.

Times 8 is a shift by 3 places, and that is very fast:

```text
g_place = (g_digit << 3) + DIGIT_ROWS;
```

And why the `+ DIGIT_ROWS`? In our table the **bottom row comes first**. So the loop begins behind the last row and counts down. The chip likes to count down to 0, and next week a much faster drawing program will need it like this.

---

## Part 2: The table

The font is in a file of its own, `font.s`. This is assembly, but there is only data in it. `.byte` means: put these bytes here. The segment with the name `STARTUP` comes first in the cartridge, and we need this next week.

C does not know what is in `font.s`. So `main.c` announces the table with `extern`.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0015_digits`](0x0015_digits)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK21/
|   +-- 0x0015_digits/
|   |   +-- font.s
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK21.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - Digits

### Step 1: Review the Source Code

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

### Step 2: Understand How It Works

`Count` waits for one second. One second has 60 frames, so it sets `g_wait` to 59 and counts down. While `g_wait` is not 0, the function ends early, with `return`. After the 9 comes the 0 again.

You will meet this pattern everywhere: **a counter that goes down once in each frame**. It can hold a door open, make a hero blink, or end a song.

### Step 3: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 21 -Run
```

Take a watch. Is the program right? An Atari makes 59.94 frames in a second, not quite 60. After one hour it is about three and a half seconds late.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK21\0x0015_digits
PS> .\build.ps1 -Run
```

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 21 -Step
```

![The debugger](img/WEEK21-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK21a.md](WEEK21a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Write 11 in place of 10 in `if (g_digit == 10)`.

### What happened

After the 9 there comes a strange picture, or nothing at all. The program looks for digit number 10, which does not exist. It reads the bytes **behind** the table and draws them. They are code, or something else that lies there. Pictures full of garbage nearly always mean this: a wrong place in a table.

---

## Part 6: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

Make the program four times as fast. 59 is `3B`:

The address is `$F10C`. In the cartridge this is byte `0x10C`.

```text
before
$F10C  A9 3B     lda #$3b

after
$F10C  A9 0E     lda #$0e
```

```powershell
PS> .\book\build_chapter.ps1 21 -At 0x10C -Old "A9 3B" -New "A9 0E" -Run
```

`0E` is 14, so each digit now stays for 15 frames, a quarter of a second.

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Where is it?

At which places of the table are the rows of the 7? Which one is its top row?

### Exercise 2: Countdown

Let the digits run backwards: 9, 8, 7 and so on, and after the 0 the 9 again.

### Exercise 3: Half a second

What must you change so that each digit stays for half a second?

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What is a font?
2. Why is `g_digit << 3` better than `g_digit * 8`?
3. Why does a wrong number show garbage?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 21 -Answer down -Run
```

### File: [`answers/down.c`](0x0015_digits/answers/down.c)

```c
/* FILE: main.c */
/**
 * @brief Counts the frames, and goes back one digit after one
 *        second.
 */
static void Count(void) {
    if (g_wait) {
        --g_wait;
        return;
    }
    g_wait = SECOND - 1;
    if (!g_digit)
        g_digit = 10;
    --g_digit;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `static void Count(void) {` | The function `Count` begins here. Counts the frames, and goes back one digit after one second. |
| 7 | `if (g_wait) {` | Is `g_wait` true? Then the next part runs. `g_wait`: Frames until the next second. |
| 8 | `--g_wait;` | Takes 1 away from `g_wait`. `g_wait`: Frames until the next second. |
| 9 | `return;` | Leaves the function now. |
| 10 | `}` | The end of this part. |
| 11 | `g_wait = SECOND - 1;` | Puts `SECOND - 1` into `g_wait`. `g_wait`: Frames until the next second. `SECOND` is `60`: Frames in one second. |
| 12 | `if (!g_digit)` | Is `!g_digit` true? Then the next part runs. `g_digit`: Digit that is shown. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 13 | `g_digit = 10;` | Puts `10` into `g_digit`. `g_digit`: Digit that is shown. |
| 14 | `--g_digit;` | Takes 1 away from `g_digit`. `g_digit`: Digit that is shown. |
| 15 | `}` | The end of the function `Count`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Find the right eight bytes for a digit
2. Explain why the bottom row comes first
3. Count seconds with the frames

---

## Key Takeaways

1. A font is a table of little pictures.
2. Picture number n begins at n times the number of its rows.
3. A shift by 3 is times 8.
4. A counter that goes down in each frame measures time.

---

## Glossary

| **Word** | **Meaning**                            |
| -------- | -------------------------------------- |
| **Font** | The pictures of all letters and digits |

---

## Additional Resources

- [Slides of this week](WEEK21-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK21a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 20](../WEEK20/WEEK20.md) | [All weeks](../README.md#syllabus) | [Week 22](../WEEK22/WEEK22.md)

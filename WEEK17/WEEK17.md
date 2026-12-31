# Week 17: Walls of Blocks: The Playfield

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

- Say what the playfield is
- Turn a row of blocks into three bytes
- Draw walls from tables in the ROM
- Explain what the mirror does

This week belongs to **Chapter 17: Walls of blocks** of the [FREE book, Part 2: Drawing on a TV](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 16

Last week was about *A Rainbow: One Color for Every Line*. You should be able to explain these sentences in your own words:

- The TIA knows only the line that is drawn right now.
- Change a color between two lines, and you see both colors.
- A number that grows in each frame makes a picture move.
- All work for one line must fit into 76 cycles.

---

![Figure](img/WEEK17-FIG01.png)

*Walls, and maybe a face.*

A maze needs walls. This week you draw with big blocks.

---

## Part 1: Twenty blocks

The TIA has a pattern of blocks for each line, the **playfield**. It has 20 bits for the left half of the line. Each bit is a block that is 4 pixels wide.

The right half has no bits of its own. The TIA draws the left half again, either the same or as a mirror image. We take the mirror. Bit 0 of `TIA.ctrlpf` switches it on.

![Figure](img/WEEK17-FIG02.svg)

*Three registers, and three different directions.*

The 20 bits are in three places, and their order is, let us say, historic:

| **Register** | **Bits**               | **Direction**                   |
| ------------ | ---------------------- | ------------------------------- |
| `TIA.pf0`    | only 4, bit 4 to bit 7 | backwards                       |
| `TIA.pf1`    | 8                      | normal: bit 7 is at the left    |
| `TIA.pf2`    | 8                      | backwards: bit 0 is at the left |

Nobody planned this for you. It saved a few wires in the chip.

---

## Part 2: From a drawing to bytes

Take the row with the mouth: an outer wall, and the lower lip. As blocks it looks like this:

```text
#... ....#### ########
pf0  pf1      pf2
```

- `pf0`: only the first block is on. Backwards, that is bit 4, so `0x10`.
- `pf1`: the last four blocks are on: `00001111`, so `0x0F`.
- `pf2`: all eight blocks are on: `0xFF`.

Look for these three numbers in the tables. They are all at place 8, because the tables count the rows from 0.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0011_walls`](0x0011_walls)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK17/
|   +-- 0x0011_walls/
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK17.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - Walls of blocks

### Step 1: Review the Source Code

Three tables hold the walls: one for each register, with a byte for each of the 11 rows. Each row is 16 scanlines high.

Here is the **complete** program: 190 lines, in the folder [`0x0011_walls`](0x0011_walls). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                          | **What it is**                                        | **This week**                                  |
| --------------------------------- | ----------------------------------------------------- | ---------------------------------------------- |
| [`main.c`](0x0011_walls/main.c)   | The main loop. Here the program begins                | new or changed: `DrawRow`, `DrawWalls`, `main` |
| [`frame.c`](0x0011_walls/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                                 |
| [`frame.h`](0x0011_walls/frame.h) | The names in `frame.c` that other files may use       | same as before                                 |

#### File: [`main.c`](0x0011_walls/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Rows of the drawing. */
#define ROWS 11
/** Scanlines in one row. */
#define ROW_LINES 16
/** Color of the walls, orange. */
#define COLOR_WALLS 0x38
/** Value that mirrors the right half. */
#define MIRROR 0x01

/** Row that is drawn. */
static unsigned char g_row;
/** Scanlines that are left in the row. */
static unsigned char g_lines;

/** Walls in columns 0 to 3 of each row. */
static const unsigned char g_pf0[ROWS] = {
    0xF0, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0xF0};
/** Walls in columns 4 to 11 of each row. */
static const unsigned char g_pf1[ROWS] = {
    0xFF, 0x00, 0x18, 0x18, 0x18, 0x00, 0x20, 0x10, 0x0F, 0x00, 0xFF};
/** Walls in columns 12 to 19 of each row. */
static const unsigned char g_pf2[ROWS] = {
    0xFF, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x00, 0xFF};

/**
 * @brief Draws one row. All walls must be ready before the beam
 *        comes to them.
 */
static void DrawRow(void) {
    TIA.wsync = 0;
    TIA.pf0 = g_pf0[g_row];
    TIA.pf1 = g_pf1[g_row];
    TIA.pf2 = g_pf2[g_row];
    for (g_lines = ROW_LINES - 1; g_lines; --g_lines)
        TIA.wsync = 0;
}

/**
 * @brief Draws all rows.
 */
static void DrawWalls(void) {
    for (g_row = 0; g_row != ROWS; ++g_row)
        DrawRow();
    TIA.wsync = 0;
    TIA.pf0 = 0;
    TIA.pf1 = 0;
    TIA.pf2 = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colupf = COLOR_WALLS;
    TIA.ctrlpf = MIRROR;
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        FrameBeginPicture();
        DrawWalls();
        FrameEndPicture();
        FrameBeginOverscan();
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
| 11 | `#define ROWS 11` | From now on, `ROWS` means `11`. Rows of the drawing. It needs no memory. |
| 13 | `#define ROW_LINES 16` | From now on, `ROW_LINES` means `16`. Scanlines in one row. It needs no memory. |
| 15 | `#define COLOR_WALLS 0x38` | From now on, `COLOR_WALLS` means `0x38`. Color of the walls, orange. It needs no memory. |
| 17 | `#define MIRROR 0x01` | From now on, `MIRROR` means `0x01`. Value that mirrors the right half. It needs no memory. |
| 20 | `static unsigned char g_row;` | The variable `g_row`: Row that is drawn. It lies in the RAM. Only this file can use it. |
| 22 | `static unsigned char g_lines;` | The variable `g_lines`: Scanlines that are left in the row. It lies in the RAM. Only this file can use it. |
| 25 | `static const unsigned char g_pf0[ROWS] = {` | The table `g_pf0`: Walls in columns 0 to 3 of each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 26 | `0xF0, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0xF0};` | This line has rows 0 to 10 of the picture. As a picture: `####....`, `...#....`, `...#....`, `...#....`, `...#....`, `...#....`, `...#....`, `...#....`, `...#....`, `...#....`, `####....`. |
| 28 | `static const unsigned char g_pf1[ROWS] = {` | The table `g_pf1`: Walls in columns 4 to 11 of each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 29 | `0xFF, 0x00, 0x18, 0x18, 0x18, 0x00, 0x20, 0x10, 0x0F, 0x00, 0xFF};` | This line has rows 0 to 10 of the picture. As a picture: `########`, `........`, `...##...`, `...##...`, `...##...`, `........`, `..#.....`, `...#....`, `....####`, `........`, `########`. |
| 31 | `static const unsigned char g_pf2[ROWS] = {` | The table `g_pf2`: Walls in columns 12 to 19 of each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 32 | `0xFF, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x00, 0xFF};` | This line has rows 0 to 10 of the picture. As a picture: `########`, `........`, `........`, `........`, `........`, `........`, `........`, `........`, `########`, `........`, `########`. |
| 38 | `static void DrawRow(void) {` | The function `DrawRow` begins here. Draws one row. |
| 39 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 40 | `TIA.pf0 = g_pf0[g_row];` | Puts `g_pf0[g_row]` into `TIA.pf0`. `TIA.pf0` holds the walls in columns 0 to 3. `g_pf0`: Walls in columns 0 to 3 of each row. `g_row`: Row that is drawn. |
| 41 | `TIA.pf1 = g_pf1[g_row];` | Puts `g_pf1[g_row]` into `TIA.pf1`. `TIA.pf1` holds the walls in columns 4 to 11. `g_pf1`: Walls in columns 4 to 11 of each row. `g_row`: Row that is drawn. |
| 42 | `TIA.pf2 = g_pf2[g_row];` | Puts `g_pf2[g_row]` into `TIA.pf2`. `TIA.pf2` holds the walls in columns 12 to 19. `g_pf2`: Walls in columns 12 to 19 of each row. `g_row`: Row that is drawn. |
| 43 | `for (g_lines = ROW_LINES - 1; g_lines; --g_lines)` | A loop. It begins with `g_lines = ROW_LINES - 1`. It goes on while `g_lines` is true, and does `--g_lines` after each round. `g_lines`: Scanlines that are left in the row. `ROW_LINES` is `16`: Scanlines in one row. |
| 44 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 45 | `}` | The end of the function `DrawRow`. |
| 50 | `static void DrawWalls(void) {` | The function `DrawWalls` begins here. Draws all rows. |
| 51 | `for (g_row = 0; g_row != ROWS; ++g_row)` | A loop. It begins with `g_row = 0`. It goes on while `g_row != ROWS` is true, and does `++g_row` after each round. `g_row`: Row that is drawn. `ROWS` is `11`: Rows of the drawing. `!=` asks if both sides are different. |
| 52 | `DrawRow();` | Calls the function `DrawRow`: Draws one row. After that, the program goes on here. |
| 53 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 54 | `TIA.pf0 = 0;` | Puts `0` into `TIA.pf0`. `TIA.pf0` holds the walls in columns 0 to 3. |
| 55 | `TIA.pf1 = 0;` | Puts `0` into `TIA.pf1`. `TIA.pf1` holds the walls in columns 4 to 11. |
| 56 | `TIA.pf2 = 0;` | Puts `0` into `TIA.pf2`. `TIA.pf2` holds the walls in columns 12 to 19. |
| 57 | `}` | The end of the function `DrawWalls`. |
| 62 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 63 | `TIA.colupf = COLOR_WALLS;` | Puts `COLOR_WALLS` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `COLOR_WALLS` is `0x38`: Color of the walls, orange. |
| 64 | `TIA.ctrlpf = MIRROR;` | Puts `MIRROR` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `MIRROR` is `0x01`: Value that mirrors the right half. |
| 65 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 66 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 67 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 68 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 69 | `DrawWalls();` | Calls the function `DrawWalls`: Draws all rows. After that, the program goes on here. |
| 70 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 71 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 72 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 73 | `}` | The end of the loop, back to its beginning. |
| 74 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x0011_walls/frame.c)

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

#### File: [`frame.h`](0x0011_walls/frame.h)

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

`DrawRow` waits for a new line. Then it stores the three bytes of its row, as fast as it can, because the beam is already on its way. After that it only waits for the other 15 lines. The playfield stays as it is until somebody changes it.

`DrawWalls` goes through all rows, and at the end it clears the three registers. Else the last row would go on down to the edge of the screen.

### Step 3: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 17 -Run
```

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK17\0x0011_walls
PS> .\build.ps1 -Run
```

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 17 -Step
```

![The debugger](img/WEEK17-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK17a.md](WEEK17a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Remove the line `TIA.ctrlpf = MIRROR;`.

> **Stop and predict**
>
> What happens to the right half?

### What happened

The left half is **repeated**, not mirrored. The outer wall of the right side is now in the middle of the screen, and the mouth is broken. For a skyline this can be nice. For a maze we want the mirror.

---

## Part 6: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

The eyes are in the table `g_pf1`. Give the face sleepy eyes: take away the uppermost row of them:

The address is `$F10E`. In the cartridge this is byte `0x10E`.

```text
before
$F10E  18

after
$F10E  00
```

```powershell
PS> .\book\build_chapter.ps1 17 -At 0x10E -Old "18" -New "00" -Run
```

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Three bytes

Which bytes make this row? `##.. ##....## ........`

### Exercise 2: A door

Open the outer wall at the left and the right side, in row 5. A tunnel for a maze!

### Exercise 3: A picture of your own

Draw a picture with 11 rows and 20 blocks on squared paper. Turn it into the three tables.

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How wide is one block of the playfield?
2. Which register has only four bits?
3. Which bit of `TIA.pf2` is at the left?
4. Why does `DrawWalls` clear the registers at the end?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 17 -Answer door -Run
```

### File: [`answers/door.c`](0x0011_walls/answers/door.c)

```c
/* FILE: main.c */
/** Walls in columns 0 to 3 of each row. Row 5 is open. */
static const unsigned char g_pf0[ROWS] = {
    0xF0, 0x10, 0x10, 0x10, 0x10, 0x00, 0x10, 0x10, 0x10, 0x10, 0xF0};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `static const unsigned char g_pf0[ROWS] = {` | The table `g_pf0`: Walls in columns 0 to 3 of each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 4 | `0xF0, 0x10, 0x10, 0x10, 0x10, 0x00, 0x10, 0x10, 0x10, 0x10, 0xF0};` | This line has rows 0 to 10 of the picture. As a picture: `####....`, `...#....`, `...#....`, `...#....`, `...#....`, `........`, `...#....`, `...#....`, `...#....`, `...#....`, `####....`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Say what the playfield is
2. Turn a row of blocks into three bytes
3. Draw walls from tables in the ROM
4. Explain what the mirror does

---

## Key Takeaways

1. The playfield has 20 blocks for half a line, in three registers.
2. PF0 and PF2 are backwards, and PF1 is normal.
3. The right half is a copy or a mirror image.
4. A drawing becomes a table, and a small loop draws it.

---

## Glossary

| **Word**      | **Meaning**                                |
| ------------- | ------------------------------------------ |
| **Pixel**     | The smallest dot on the screen             |
| **Playfield** | The big blocks. Our walls are made of them |

---

## Additional Resources

- [Slides of this week](WEEK17-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK17a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 16](../WEEK16/WEEK16.md) | [All weeks](../README.md#syllabus) | [Week 18](../WEEK18/WEEK18.md)

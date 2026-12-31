# Week 17a: Every Line and Every Step in Stella

This is the second notebook of [Week 17](WEEK17.md), *Walls of Blocks: The Playfield*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 17 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK17-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_row`, `$9B` `g_lines`.

## All the code, and every line explained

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f0b4  main
```

### `main` in `main.c`

#### Step 1 of 26, `main.c` line 63: `TIA.colupf = COLOR_WALLS;`

```text
> stepWhile pc!=f0b8      frame 0  line 37  cycle 20
F0B4  lda #$38
F0B6  sta colupf
A=38  X=00  Y=00  SP=FD  PC=F0B8
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `COLOR_WALLS` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `COLOR_WALLS` is `0x38`: Color of the walls, orange.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUPF` gets `$38`.
- **Picture:** There is no frame yet.

#### Step 2 of 26, `main.c` line 64: `TIA.ctrlpf = MIRROR;`

```text
> stepWhile pc!=f0bc      frame 0  line 37  cycle 25
F0B8  lda #$01
F0BA  sta ctrlpf
A=01  X=00  Y=00  SP=FD  PC=F0BC
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `MIRROR` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `MIRROR` is `0x01`: Value that mirrors the right half.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `CTRLPF` gets `$01`.
- **Picture:** There is no frame yet.

#### Step 3 of 26, `main.c` line 66: `FrameBegin();`

```text
> stepWhile pc!=f01a      frame 0  line 37  cycle 31
F0BC  jsr FrameBegin
A=01  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*BE*F0 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f0bf` to go on.

#### Step 4 of 26, `main.c` line 67: `FrameWaitVisible();`

```text
> stepWhile pc!=f030      frame 1  line 0  cycle 21
F0BF  jsr FrameWaitVisible
A=27  X=00  Y=00  SP=FB  PC=F030
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*C1 F0 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0c2` to go on.

#### Step 5 of 26, `main.c` line 68: `FrameBeginPicture();`

```text
> stepWhile pc!=f038      frame 1  line 34  cycle 12
F0C2  jsr FrameBeginPicture
A=00  X=00  Y=00  SP=FB  PC=F038
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*C4 F0 16 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0c5` to go on.

#### Step 6 of 26, `main.c` line 69: `DrawWalls();`

```text
> stepWhile pc!=f094      frame 1  line 34  cycle 35
F0C5  jsr DrawWalls
A=00  X=00  Y=00  SP=FB  PC=F094
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*C7 F0 16 F0
```

- **What:** Calls the function `DrawWalls`: Draws all rows. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 37.

### `DrawWalls` in `main.c`

#### Step 7 of 26, `main.c` line 51: `for (g_row = 0; g_row != ROWS; ++g_row)`

```text
> stepWhile pc!=f0a0      frame 1  line 34  cycle 49
F094  lda #$00
F096  sta g_row
F099  lda g_row
F09C  cmp #$0b
F09E  beq $f0a9
A=00  X=00  Y=00  SP=FB  PC=F0A0
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 C7 F0 16 F0
```

- **What:** A loop. It begins with `g_row = 0`. It goes on while `g_row != ROWS` is true, and does `++g_row` after each round. `g_row`: Row that is drawn. `ROWS` is `11`: Rows of the drawing.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 79.

#### Step 8 of 26, `main.c` line 52: `DrawRow();`

```text
> stepWhile pc!=f063      frame 1  line 34  cycle 55
F0A0  jsr DrawRow
A=00  X=00  Y=00  SP=F9  PC=F063
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*A2 F0 C7 F0 16 F0
```

- **What:** Calls the function `DrawRow`: Draws one row. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 97.

### `DrawRow` in `main.c`

#### Step 9 of 26, `main.c` line 39: `TIA.wsync = 0;`

```text
> stepWhile pc!=f067      frame 1  line 35  cycle 0
F063  lda #$00
F065  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F067
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

#### Step 10 of 26, `main.c` line 40: `TIA.pf0 = g_pf0[g_row];`

```text
> stepWhile pc!=f06f      frame 1  line 35  cycle 11
F067  ldy g_row
F06A  lda g_pf0,y
F06D  sta pf0
A=F0  X=00  Y=00  SP=F9  PC=F06F
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `g_pf0[g_row]` into `TIA.pf0`. `TIA.pf0` holds the walls in columns 0 to 3. `g_pf0`: Walls in columns 0 to 3 of each row. `g_row`: Row that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF0` gets `$F0`.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

#### Step 11 of 26, `main.c` line 41: `TIA.pf1 = g_pf1[g_row];`

```text
> stepWhile pc!=f077      frame 1  line 35  cycle 22
F06F  ldy g_row
F072  lda g_pf1,y
F075  sta pf1
A=FF  X=00  Y=00  SP=F9  PC=F077
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `g_pf1[g_row]` into `TIA.pf1`. `TIA.pf1` holds the walls in columns 4 to 11. `g_pf1`: Walls in columns 4 to 11 of each row. `g_row`: Row that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF1` gets `$FF`.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

#### Step 12 of 26, `main.c` line 42: `TIA.pf2 = g_pf2[g_row];`

```text
> stepWhile pc!=f07f      frame 1  line 35  cycle 33
F077  ldy g_row
F07A  lda g_pf2,y
F07D  sta pf2
A=FF  X=00  Y=00  SP=F9  PC=F07F
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `g_pf2[g_row]` into `TIA.pf2`. `TIA.pf2` holds the walls in columns 12 to 19. `g_pf2`: Walls in columns 12 to 19 of each row. `g_row`: Row that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF2` gets `$FF`.
- **Picture:** The beam is in line 35 after the vertical sync, at pixel 31.

#### Step 13 of 26, `main.c` line 43: `for (g_lines = ROW_LINES - 1; g_lines; --g_lines)`

```text
> stepWhile pc!=f089      frame 1  line 35  cycle 45
F07F  lda #$0f
F081  sta g_lines
F084  lda g_lines
F087  beq $f093
A=0F  X=00  Y=00  SP=F9  PC=F089
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*0F 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** A loop. It begins with `g_lines = ROW_LINES - 1`. It goes on while `g_lines` is true, and does `--g_lines` after each round. `g_lines`: Scanlines that are left in the row. `ROW_LINES` is `16`: Scanlines in one row.
- **RAM:** `g_lines` at `$9B` was 0 and is now **15**.
- **Picture:** The beam is in line 35 after the vertical sync, at pixel 67.

#### Step 14 of 26, `main.c` line 44: `TIA.wsync = 0;`

```text
> stepWhile pc!=f08d      frame 1  line 36  cycle 0
F089  lda #$00
F08B  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F08D
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0F 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

#### Step 15 of 26, `main.c` line 43: `for (g_lines = ROW_LINES - 1; g_lines; --g_lines)`

```text
> stepWhile pc!=f089      frame 1  line 36  cycle 15
F08D  dec g_lines
F090  jmp $f084
F084  lda g_lines
F087  beq $f093
A=0E  X=00  Y=00  SP=F9  PC=F089
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*0E 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** A loop. It begins with `g_lines = ROW_LINES - 1`. It goes on while `g_lines` is true, and does `--g_lines` after each round. `g_lines`: Scanlines that are left in the row. `ROW_LINES` is `16`: Scanlines in one row.
- **RAM:** `g_lines` at `$9B` was 15 and is now **14**.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f093` to go on.

#### Step 16 of 26, `main.c` line 45: `}`

```text
> stepWhile pc!=f0a3      frame 1  line 50  cycle 22
F093  rts
A=00  X=00  Y=00  SP=FB  PC=F0A3
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** The end of the function `DrawRow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 50 after the vertical sync, in the dark part at the left.

#### Step 17 of 26, `main.c` line 51: `for (g_row = 0; g_row != ROWS; ++g_row)`

```text
> stepWhile pc!=f0a0      frame 1  line 50  cycle 39
F0A3  inc g_row
F0A6  jmp $f099
F099  lda g_row
F09C  cmp #$0b
F09E  beq $f0a9
A=01  X=00  Y=00  SP=FB  PC=F0A0
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** A loop. It begins with `g_row = 0`. It goes on while `g_row != ROWS` is true, and does `++g_row` after each round. `g_row`: Row that is drawn. `ROWS` is `11`: Rows of the drawing.
- **RAM:** `g_row` at `$9A` was 0 and is now **1**.
- **Picture:** The beam is in line 50 after the vertical sync, at pixel 49.

The program runs through lines that you know. Type `stepWhile pc!=f0a9` to go on.

#### Step 18 of 26, `main.c` line 53: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0ad      frame 1  line 211  cycle 0
F0A9  lda #$00
F0AB  sta wsync
A=00  X=00  Y=0A  SP=FB  PC=F0AD
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

#### Step 19 of 26, `main.c` line 54: `TIA.pf0 = 0;`

```text
> stepWhile pc!=f0af      frame 1  line 211  cycle 3
F0AD  sta pf0
A=00  X=00  Y=0A  SP=FB  PC=F0AF
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `0` into `TIA.pf0`. `TIA.pf0` holds the walls in columns 0 to 3.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF0` gets `$00`.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

#### Step 20 of 26, `main.c` line 55: `TIA.pf1 = 0;`

```text
> stepWhile pc!=f0b1      frame 1  line 211  cycle 6
F0AF  sta pf1
A=00  X=00  Y=0A  SP=FB  PC=F0B1
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `0` into `TIA.pf1`. `TIA.pf1` holds the walls in columns 4 to 11.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF1` gets `$00`.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

#### Step 21 of 26, `main.c` line 56: `TIA.pf2 = 0;`

```text
> stepWhile pc!=f0b3      frame 1  line 211  cycle 9
F0B1  sta pf2
A=00  X=00  Y=0A  SP=FB  PC=F0B3
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** Puts `0` into `TIA.pf2`. `TIA.pf2` holds the walls in columns 12 to 19.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF2` gets `$00`.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

#### Step 22 of 26, `main.c` line 57: `}`

```text
> stepWhile pc!=f0c8      frame 1  line 211  cycle 15
F0B3  rts
A=00  X=00  Y=0A  SP=FD  PC=F0C8
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0 C7 F0 16 F0
```

- **What:** The end of the function `DrawWalls`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

#### Step 23 of 26, `main.c` line 70: `FrameEndPicture();`

```text
> stepWhile pc!=f042      frame 1  line 211  cycle 21
F0C8  jsr FrameEndPicture
A=00  X=00  Y=0A  SP=FB  PC=F042
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A2 F0*CA F0 16 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0cb` to go on.

#### Step 24 of 26, `main.c` line 71: `FrameBeginOverscan();`

```text
> stepWhile pc!=f04e      frame 1  line 227  cycle 17
F0CB  jsr FrameBeginOverscan
A=02  X=00  Y=0A  SP=FB  PC=F04E
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0*CD F0 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0ce` to go on.

#### Step 25 of 26, `main.c` line 72: `FrameWaitEnd();`

```text
> stepWhile pc!=f058      frame 1  line 228  cycle 18
F0CE  jsr FrameWaitEnd
A=24  X=00  Y=0A  SP=FB  PC=F058
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0*D0 F0 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0d1` to go on.

#### Step 26 of 26, `main.c` line 73: `}`

```text
> stepWhile pc!=f0bc      frame 1  line 258  cycle 44
F0D1  jmp $f0bc
A=80  X=00  Y=0A  SP=FD  PC=F0BC
$80  F0 00 00 00 00 00 00 00   22 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 D0 F0 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 64.

---

[Back to Week 17](WEEK17.md) | [All weeks](../README.md#syllabus)

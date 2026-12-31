# Week 20a: Every Line and Every Step in Stella

This is the second notebook of [Week 20](WEEK20.md), *The Joystick: You Are in Control*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 20 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK20-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9B` `g_x`, `$9C` `g_y`, `$9D` `g_row`.

## All the code, and every line explained

Here is the **complete** program: 313 lines, in the folder [`0x0014_joystick`](0x0014_joystick). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                             | **What it is**                                        | **This week**                                                       |
| ------------------------------------ | ----------------------------------------------------- | ------------------------------------------------------------------- |
| [`main.c`](0x0014_joystick/main.c)   | The main loop. Here the program begins                | new or changed: `DrawPicture`, `MoveSideways`, `MoveUpDown`, `main` |
| [`frame.c`](0x0014_joystick/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                                                      |
| [`frame.h`](0x0014_joystick/frame.h) | The names in `frame.c` that other files may use       | same as before                                                      |
| [`place.h`](0x0014_joystick/place.h) | The names in `place.s` that other files may use       | same as before                                                      |
| [`place.s`](0x0014_joystick/place.s) | Places a sprite, in assembly                          | same as before                                                      |

#### File: [`main.c`](0x0014_joystick/main.c)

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
/** Color of the sprite, yellow. */
#define COLOR_SPRITE 0x1E
/** Farthest right column of the sprite. */
#define EDGE_RIGHT 152
/** Lowest place of the sprite. */
#define EDGE_LOW 160
/** Joystick up bit, 0 while pressed. */
#define JOY_UP 0x10
/** Joystick down bit, 0 while pressed. */
#define JOY_DOWN 0x20
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80

/** Column of the sprite. */
static unsigned char g_x;
/** Scanlines above the sprite. */
static unsigned char g_y;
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
    Skip(g_y);
    DrawSprite();
    FrameEndPicture();
}

/**
 * @brief Moves the sprite left or right.
 */
static void MoveSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_x)
        --g_x;
    if (!(RIOT.swcha & JOY_RIGHT) && g_x != EDGE_RIGHT)
        ++g_x;
}

/**
 * @brief Moves the sprite up or down.
 */
static void MoveUpDown(void) {
    if (!(RIOT.swcha & JOY_UP) && g_y)
        --g_y;
    if (!(RIOT.swcha & JOY_DOWN) && g_y != EDGE_LOW)
        ++g_y;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_SPRITE;
    g_x = 76;
    g_y = 90;
    for (;;) {
        FrameBegin();
        PlaceFirst(g_x);
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        MoveSideways();
        MoveUpDown();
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
| 14 | `#define COLOR_SPRITE 0x1E` | From now on, `COLOR_SPRITE` means `0x1E`. Color of the sprite, yellow. It needs no memory. |
| 16 | `#define EDGE_RIGHT 152` | From now on, `EDGE_RIGHT` means `152`. Farthest right column of the sprite. It needs no memory. |
| 18 | `#define EDGE_LOW 160` | From now on, `EDGE_LOW` means `160`. Lowest place of the sprite. It needs no memory. |
| 20 | `#define JOY_UP 0x10` | From now on, `JOY_UP` means `0x10`. Joystick up bit, 0 while pressed. It needs no memory. |
| 22 | `#define JOY_DOWN 0x20` | From now on, `JOY_DOWN` means `0x20`. Joystick down bit, 0 while pressed. It needs no memory. |
| 24 | `#define JOY_LEFT 0x40` | From now on, `JOY_LEFT` means `0x40`. Joystick left bit, 0 while pressed. It needs no memory. |
| 26 | `#define JOY_RIGHT 0x80` | From now on, `JOY_RIGHT` means `0x80`. Joystick right bit, 0 while pressed. It needs no memory. |
| 29 | `static unsigned char g_x;` | The variable `g_x`: Column of the sprite. It lies in the RAM. Only this file can use it. |
| 31 | `static unsigned char g_y;` | The variable `g_y`: Scanlines above the sprite. It lies in the RAM. Only this file can use it. |
| 33 | `static unsigned char g_row;` | The variable `g_row`: Row of the sprite that is drawn. It lies in the RAM. Only this file can use it. |
| 36 | `static const unsigned char g_art[SPRITE_ROWS] = {` | The table `g_art`: Picture of the sprite, one byte for each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 37 | `0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C};` | This line has rows 0 to 7 of the sprite. As a picture: `..####..`, `.######.`, `##.##.##`, `########`, `########`, `##.##.##`, `.##..##.`, `..####..`. |
| 43 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 44 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 45 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 46 | `--lines;` | Takes 1 away from `lines`. |
| 47 | `}` | The end of the loop, back to its beginning. |
| 48 | `}` | The end of the function `Skip`. |
| 53 | `static void DrawSprite(void) {` | The function `DrawSprite` begins here. Draws the sprite, two scanlines for each row. |
| 54 | `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {` | A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite. `!=` asks if both sides are different. |
| 55 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 56 | `TIA.grp0 = g_art[g_row];` | Puts `g_art[g_row]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_art`: Picture of the sprite, one byte for each row. `g_row`: Row of the sprite that is drawn. |
| 57 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 58 | `}` | The end of the loop, back to its beginning. |
| 59 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 60 | `TIA.grp0 = 0;` | Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. |
| 61 | `}` | The end of the function `DrawSprite`. |
| 66 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 67 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 68 | `Skip(g_y);` | Calls the function `Skip`: Waits for some scanlines. It gets `g_y`. After that, the program goes on here. `g_y`: Scanlines above the sprite. |
| 69 | `DrawSprite();` | Calls the function `DrawSprite`: Draws the sprite, two scanlines for each row. After that, the program goes on here. |
| 70 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 71 | `}` | The end of the function `DrawPicture`. |
| 76 | `static void MoveSideways(void) {` | The function `MoveSideways` begins here. Moves the sprite left or right. |
| 77 | `if (!(RIOT.swcha & JOY_LEFT) && g_x)` | Is `!(RIOT.swcha & JOY_LEFT) && g_x` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed. `g_x`: Column of the sprite. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 78 | `--g_x;` | Takes 1 away from `g_x`. `g_x`: Column of the sprite. |
| 79 | `if (!(RIOT.swcha & JOY_RIGHT) && g_x != EDGE_RIGHT)` | Is `!(RIOT.swcha & JOY_RIGHT) && g_x != EDGE_RIGHT` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed. `g_x`: Column of the sprite. `EDGE_RIGHT` is `152`: Farthest right column of the sprite. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 80 | `++g_x;` | Adds 1 to `g_x`. `g_x`: Column of the sprite. |
| 81 | `}` | The end of the function `MoveSideways`. |
| 86 | `static void MoveUpDown(void) {` | The function `MoveUpDown` begins here. Moves the sprite up or down. |
| 87 | `if (!(RIOT.swcha & JOY_UP) && g_y)` | Is `!(RIOT.swcha & JOY_UP) && g_y` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed. `g_y`: Scanlines above the sprite. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 88 | `--g_y;` | Takes 1 away from `g_y`. `g_y`: Scanlines above the sprite. |
| 89 | `if (!(RIOT.swcha & JOY_DOWN) && g_y != EDGE_LOW)` | Is `!(RIOT.swcha & JOY_DOWN) && g_y != EDGE_LOW` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed. `g_y`: Scanlines above the sprite. `EDGE_LOW` is `160`: Lowest place of the sprite. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 90 | `++g_y;` | Adds 1 to `g_y`. `g_y`: Scanlines above the sprite. |
| 91 | `}` | The end of the function `MoveUpDown`. |
| 96 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 97 | `TIA.colup0 = COLOR_SPRITE;` | Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow. |
| 98 | `g_x = 76;` | Puts `76` into `g_x`. `g_x`: Column of the sprite. |
| 99 | `g_y = 90;` | Puts `90` into `g_y`. `g_y`: Scanlines above the sprite. |
| 100 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 101 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 102 | `PlaceFirst(g_x);` | Calls the function `PlaceFirst`: Moves the first sprite to a column. It gets `g_x`. After that, the program goes on here. `g_x`: Column of the sprite. |
| 103 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 104 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 105 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 106 | `MoveSideways();` | Calls the function `MoveSideways`: Moves the sprite left or right. After that, the program goes on here. |
| 107 | `MoveUpDown();` | Calls the function `MoveUpDown`: Moves the sprite up or down. After that, the program goes on here. |
| 108 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 109 | `}` | The end of the loop, back to its beginning. |
| 110 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x0014_joystick/frame.c)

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

#### File: [`frame.h`](0x0014_joystick/frame.h)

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

#### File: [`place.h`](0x0014_joystick/place.h)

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

#### File: [`place.s`](0x0014_joystick/place.s)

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f11a  main
```

### `main` in `main.c`

#### Step 1 of 26, `main.c` line 97: `TIA.colup0 = COLOR_SPRITE;`

```text
> stepWhile pc!=f11e      frame 0  line 37  cycle 20
F11A  lda #$1e
F11C  sta colup0
A=1E  X=00  Y=00  SP=FD  PC=F11E
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 36 F0
```

- **What:** Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$1E`.
- **Picture:** There is no frame yet.

#### Step 2 of 26, `main.c` line 98: `g_x = 76;`

```text
> stepWhile pc!=f123      frame 0  line 37  cycle 26
F11E  lda #$4c
F120  sta g_x
A=4C  X=00  Y=00  SP=FD  PC=F123
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*4C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 36 F0
```

- **What:** Puts `76` into `g_x`. `g_x`: Column of the sprite.
- **RAM:** `g_x` at `$9B` was 0 and is now **76**.
- **Picture:** There is no frame yet.

#### Step 3 of 26, `main.c` line 99: `g_y = 90;`

```text
> stepWhile pc!=f128      frame 0  line 37  cycle 32
F123  lda #$5a
F125  sta g_y
A=5A  X=00  Y=00  SP=FD  PC=F128
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C*5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 36 F0
```

- **What:** Puts `90` into `g_y`. `g_y`: Scanlines above the sprite.
- **RAM:** `g_y` at `$9C` was 0 and is now **90**.
- **Picture:** There is no frame yet.

#### Step 4 of 26, `main.c` line 101: `FrameBegin();`

```text
> stepWhile pc!=f03a      frame 0  line 37  cycle 38
F128  jsr FrameBegin
A=5A  X=00  Y=00  SP=FB  PC=F03A
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*2A*F1 36 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f12b` to go on.

#### Step 5 of 26, `main.c` line 102: `PlaceFirst(g_x);`

```text
> stepWhile pc!=f016      frame 1  line 0  cycle 25
F12B  lda g_x
F12E  jsr PlaceFirst
A=4C  X=00  Y=00  SP=FB  PC=F016
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*30 F1 36 F0
```

- **What:** Calls the function `PlaceFirst`: Moves the first sprite to a column. It gets `g_x`. After that, the program goes on here. `g_x`: Column of the sprite.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 7.

The program runs through lines that you know. Type `stepWhile pc!=f131` to go on.

#### Step 6 of 26, `main.c` line 103: `FrameWaitVisible();`

```text
> stepWhile pc!=f050      frame 1  line 3  cycle 15
F131  jsr FrameWaitVisible
A=50  X=00  Y=00  SP=FB  PC=F050
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1A F0*33 F1 36 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f134` to go on.

#### Step 7 of 26, `main.c` line 104: `DrawPicture();`

```text
> stepWhile pc!=f0c7      frame 1  line 34  cycle 12
F134  jsr DrawPicture
A=00  X=00  Y=00  SP=FB  PC=F0C7
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 52 F0*36 F1 36 F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 8 of 26, `main.c` line 67: `FrameBeginPicture();`

```text
> stepWhile pc!=f058      frame 1  line 34  cycle 18
F0C7  jsr FrameBeginPicture
A=00  X=00  Y=00  SP=F9  PC=F058
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*C9 F0 36 F1 36 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0ca` to go on.

#### Step 9 of 26, `main.c` line 68: `Skip(g_y);`

```text
> stepWhile pc!=f083      frame 1  line 34  cycle 45
F0CA  lda g_y
F0CD  jsr Skip
A=5A  X=00  Y=00  SP=F9  PC=F083
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*CF F0 36 F1 36 F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `g_y`. After that, the program goes on here. `g_y`: Scanlines above the sprite.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 67.

The program runs through lines that you know. Type `stepWhile pc!=f0d0` to go on.

#### Step 10 of 26, `main.c` line 69: `DrawSprite();`

```text
> stepWhile pc!=f09e      frame 1  line 125  cycle 49
F0D0  jsr DrawSprite
A=00  X=00  Y=00  SP=F9  PC=F09E
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0*D2 F0 36 F1 36 F0
```

- **What:** Calls the function `DrawSprite`: Draws the sprite, two scanlines for each row. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 125 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f0d3` to go on.

#### Step 11 of 26, `main.c` line 70: `FrameEndPicture();`

```text
> stepWhile pc!=f062      frame 1  line 142  cycle 12
F0D3  jmp FrameEndPicture
A=00  X=00  Y=07  SP=FB  PC=F062
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 D2 F0 36 F1 36 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 142 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f137` to go on.

#### Step 12 of 26, `main.c` line 105: `FrameBeginOverscan();`

```text
> stepWhile pc!=f06e      frame 1  line 227  cycle 17
F137  jsr FrameBeginOverscan
A=02  X=00  Y=07  SP=FB  PC=F06E
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*39 F1 36 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f13a` to go on.

#### Step 13 of 26, `main.c` line 106: `MoveSideways();`

```text
> stepWhile pc!=f0d6      frame 1  line 228  cycle 18
F13A  jsr MoveSideways
A=24  X=00  Y=07  SP=FB  PC=F0D6
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*3C F1 36 F0
```

- **What:** Calls the function `MoveSideways`: Moves the sprite left or right. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

### `MoveSideways` in `main.c`

#### Step 14 of 26, `main.c` line 77: `if (!(RIOT.swcha & JOY_LEFT) && g_x)`

```text
> stepWhile pc!=f0e5      frame 1  line 228  cycle 27
F0D6  lda SWCHA
F0D9  and #$40
F0DB  bne $f0e5
A=40  X=00  Y=07  SP=FB  PC=F0E5
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3C F1 36 F0
```

- **What:** Is `!(RIOT.swcha & JOY_LEFT) && g_x` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed. `g_x`: Column of the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 13.

#### Step 15 of 26, `main.c` line 79: `if (!(RIOT.swcha & JOY_RIGHT) && g_x != EDGE_RIGHT)`

```text
> stepWhile pc!=f13d      frame 1  line 228  cycle 42
F0E5  lda SWCHA
F0E8  and #$80
F0EA  bne $f0f3
F0F3  rts
A=80  X=00  Y=07  SP=FD  PC=F13D
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3C F1 36 F0
```

- **What:** Is `!(RIOT.swcha & JOY_RIGHT) && g_x != EDGE_RIGHT` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed. `g_x`: Column of the sprite. `EDGE_RIGHT` is `152`: Farthest right column of the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 58.

#### Step 16 of 26, `main.c` line 107: `MoveUpDown();`

```text
> stepWhile pc!=f0f8      frame 1  line 228  cycle 48
F13D  jsr MoveUpDown
A=80  X=00  Y=07  SP=FB  PC=F0F8
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*3F F1 36 F0
```

- **What:** Calls the function `MoveUpDown`: Moves the sprite up or down. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 76.

### `MoveUpDown` in `main.c`

#### Step 17 of 26, `main.c` line 87: `if (!(RIOT.swcha & JOY_UP) && g_y)`

```text
> stepWhile pc!=f107      frame 1  line 228  cycle 58
F0F8  lda SWCHA
F0FB  and #$10
F0FD  bne $f107
A=10  X=00  Y=07  SP=FB  PC=F107
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3F F1 36 F0
```

- **What:** Is `!(RIOT.swcha & JOY_UP) && g_y` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed. `g_y`: Scanlines above the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 106.

#### Step 18 of 26, `main.c` line 89: `if (!(RIOT.swcha & JOY_DOWN) && g_y != EDGE_LOW)`

```text
> stepWhile pc!=f140      frame 1  line 228  cycle 73
F107  lda SWCHA
F10A  and #$20
F10C  bne $f115
F115  rts
A=20  X=00  Y=07  SP=FD  PC=F140
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3F F1 36 F0
```

- **What:** Is `!(RIOT.swcha & JOY_DOWN) && g_y != EDGE_LOW` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed. `g_y`: Scanlines above the sprite. `EDGE_LOW` is `160`: Lowest place of the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 151.

#### Step 19 of 26, `main.c` line 108: `FrameWaitEnd();`

```text
> stepWhile pc!=f078      frame 1  line 229  cycle 3
F140  jsr FrameWaitEnd
A=20  X=00  Y=07  SP=FB  PC=F078
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0*42 F1 36 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f143` to go on.

#### Step 20 of 26, `main.c` line 109: `}`

```text
> stepWhile pc!=f128      frame 1  line 258  cycle 51
F143  jmp $f128
A=80  X=00  Y=07  SP=FD  PC=F128
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4C 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 42 F1 36 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 85.

---

**Hold the joystick to the left and up.** Start the program again, and type:

```text
> stepWhile pc!=f0d6  MoveSideways
> joy0Up 0  up is held
> joy0Left 0  left is held
> stepWhile pc!=f0e2  here the steps begin
```

#### Step 21 of 26, `main.c` line 78: `--g_x;`

```text
> stepWhile pc!=f0e5      frame 1  line 228  cycle 38
F0E2  dec g_x
A=4C  X=00  Y=07  SP=FB  PC=F0E5
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*4B 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3C F1 36 F0
```

- **What:** Takes 1 away from `g_x`. `g_x`: Column of the sprite.
- **RAM:** `g_x` at `$9B` was 76 and is now **75**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 46.

The program runs through lines that you know. Type `stepWhile pc!=f104` to go on.

#### Step 22 of 26, `main.c` line 88: `--g_y;`

```text
> stepWhile pc!=f107      frame 1  line 229  cycle 3
F104  dec g_y
A=5A  X=00  Y=07  SP=FB  PC=F107
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4B*59 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3F F1 36 F0
```

- **What:** Takes 1 away from `g_y`. `g_y`: Scanlines above the sprite.
- **RAM:** `g_y` at `$9C` was 90 and is now **89**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

---

**Hold the joystick to the right and down.** Start the program again, and type:

```text
> stepWhile pc!=f0d6  MoveSideways
> joy0Down 0  down is held
> joy0Right 0  right is held
> stepWhile pc!=f0f4  here the steps begin
```

#### Step 23 of 26, `main.c` line 80: `++g_x;`

```text
> stepWhile pc!=f0f7      frame 1  line 228  cycle 50
F0F4  inc g_x
A=4C  X=00  Y=07  SP=FB  PC=F0F7
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*4D 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3C F1 36 F0
```

- **What:** Adds 1 to `g_x`. `g_x`: Column of the sprite.
- **RAM:** `g_x` at `$9B` was 76 and is now **77**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 82.

#### Step 24 of 26, `main.c` line 81: `}`

```text
> stepWhile pc!=f13d      frame 1  line 228  cycle 56
F0F7  rts
A=4C  X=00  Y=07  SP=FD  PC=F13D
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4D 5A 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3C F1 36 F0
```

- **What:** The end of the function `MoveSideways`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 100.

The program runs through lines that you know. Type `stepWhile pc!=f116` to go on.

#### Step 25 of 26, `main.c` line 90: `++g_y;`

```text
> stepWhile pc!=f119      frame 1  line 229  cycle 19
F116  inc g_y
A=5A  X=00  Y=07  SP=FB  PC=F119
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4D*5B 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3F F1 36 F0
```

- **What:** Adds 1 to `g_y`. `g_y`: Scanlines above the sprite.
- **RAM:** `g_y` at `$9C` was 90 and is now **91**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 26 of 26, `main.c` line 91: `}`

```text
> stepWhile pc!=f140      frame 1  line 229  cycle 25
F119  rts
A=5A  X=00  Y=07  SP=FD  PC=F140
$80  00 F0 00 00 00 00 00 00   00 98 F1 9B 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 4D 5B 08 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   85 F0 64 F0 3F F1 36 F0
```

- **What:** The end of the function `MoveUpDown`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 7.

---

[Back to Week 20](WEEK20.md) | [All weeks](../README.md#syllabus)

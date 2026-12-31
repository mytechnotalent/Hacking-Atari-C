# Week 18: A Picture That Can Move: Your First Sprite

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

- Turn a drawing with 8 times 8 pixels into eight bytes
- Draw a sprite row by row
- Say what the TIA calls a player
- Change the size and the color of a sprite

This week belongs to **Chapter 18: A picture that can move** of the [FREE book, Part 2: Drawing on a TV](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 17

Last week was about *Walls of Blocks: The Playfield*. You should be able to explain these sentences in your own words:

- The playfield has 20 blocks for half a line, in three registers.
- PF0 and PF2 are backwards, and PF1 is normal.
- The right half is a copy or a mirror image.
- A drawing becomes a table, and a small loop draws it.

---

![Figure](img/WEEK18-FIG01.png)

*Eight bytes with a smile.*

Blocks are good for walls. But a hero made of blocks looks like a wall. This week you draw a fine little picture.

---

## Part 1: Two little pictures

The TIA has two small pictures that can stand anywhere in a line. Each one is 8 pixels wide. We call such a picture a **sprite**. The TIA calls it a **player**, because in the first games it was the player.

One byte is one row of the sprite. A 1 is a pixel, and a 0 is a hole:

```text
. . # # # # . .
. # # # # # # .
# # . # # . # #
# # # # # # # #
# # # # # # # #
# # . # # . # #
. # # . . # # .
. . # # # # . .
```

Read the first row: two empty squares, four full ones, two empty ones. That is `00111100`, so `0x3C`.

These are the registers for the first sprite:

| **Name**     | **What it does**                                            |
| ------------ | ----------------------------------------------------------- |
| `TIA.grp0`   | The 8 pixels that are drawn now                             |
| `TIA.colup0` | The color                                                   |
| `TIA.nusiz0` | The size: 0 is normal, 5 is double, 7 is four times as wide |
| `TIA.resp0`  | Puts the sprite to the place where the beam is **now**      |

The second sprite has the same registers with a 1 at the end.

---

## Part 2: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0012_sprite`](0x0012_sprite)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK18/
|   +-- 0x0012_sprite/
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK18.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 3: Hands-On Tutorial - A picture that can move

### Step 1: Review the Source Code

Here is the **complete** program: 184 lines, in the folder [`0x0012_sprite`](0x0012_sprite). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                           | **What it is**                                        | **This week**                                |
| ---------------------------------- | ----------------------------------------------------- | -------------------------------------------- |
| [`main.c`](0x0012_sprite/main.c)   | The main loop. Here the program begins                | new or changed: `Skip`, `DrawSprite`, `main` |
| [`frame.c`](0x0012_sprite/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                               |
| [`frame.h`](0x0012_sprite/frame.h) | The names in `frame.c` that other files may use       | same as before                               |

#### File: [`main.c`](0x0012_sprite/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Rows of the sprite. */
#define SPRITE_ROWS 8
/** Scanlines above the sprite. */
#define LINES_ABOVE 70
/** Color of the sprite, yellow. */
#define COLOR_SPRITE 0x1E
/** Value that makes the sprite four times as wide. */
#define SIZE_WIDE 0x07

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
 * @brief Draws the sprite, 8 scanlines for each row.
 */
static void DrawSprite(void) {
    for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {
        TIA.wsync = 0;
        TIA.grp0 = g_art[g_row];
        Skip(7);
    }
    TIA.wsync = 0;
    TIA.grp0 = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_SPRITE;
    TIA.nusiz0 = SIZE_WIDE;
    TIA.wsync = 0;
    TIA.resp0 = 0;
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        FrameBeginPicture();
        Skip(LINES_ABOVE);
        DrawSprite();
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
| 11 | `#define SPRITE_ROWS 8` | From now on, `SPRITE_ROWS` means `8`. Rows of the sprite. It needs no memory. |
| 13 | `#define LINES_ABOVE 70` | From now on, `LINES_ABOVE` means `70`. Scanlines above the sprite. It needs no memory. |
| 15 | `#define COLOR_SPRITE 0x1E` | From now on, `COLOR_SPRITE` means `0x1E`. Color of the sprite, yellow. It needs no memory. |
| 17 | `#define SIZE_WIDE 0x07` | From now on, `SIZE_WIDE` means `0x07`. Value that makes the sprite four times as wide. It needs no memory. |
| 20 | `static unsigned char g_row;` | The variable `g_row`: Row of the sprite that is drawn. It lies in the RAM. Only this file can use it. |
| 23 | `static const unsigned char g_art[SPRITE_ROWS] = {` | The table `g_art`: Picture of the sprite, one byte for each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 24 | `0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C};` | This line has rows 0 to 7 of the sprite. As a picture: `..####..`, `.######.`, `##.##.##`, `########`, `########`, `##.##.##`, `.##..##.`, `..####..`. |
| 30 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 31 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 32 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 33 | `--lines;` | Takes 1 away from `lines`. |
| 34 | `}` | The end of the loop, back to its beginning. |
| 35 | `}` | The end of the function `Skip`. |
| 40 | `static void DrawSprite(void) {` | The function `DrawSprite` begins here. Draws the sprite, 8 scanlines for each row. |
| 41 | `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {` | A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite. `!=` asks if both sides are different. |
| 42 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 43 | `TIA.grp0 = g_art[g_row];` | Puts `g_art[g_row]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_art`: Picture of the sprite, one byte for each row. `g_row`: Row of the sprite that is drawn. |
| 44 | `Skip(7);` | Calls the function `Skip`: Waits for some scanlines. It gets `7`. After that, the program goes on here. |
| 45 | `}` | The end of the loop, back to its beginning. |
| 46 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 47 | `TIA.grp0 = 0;` | Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. |
| 48 | `}` | The end of the function `DrawSprite`. |
| 53 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 54 | `TIA.colup0 = COLOR_SPRITE;` | Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow. |
| 55 | `TIA.nusiz0 = SIZE_WIDE;` | Puts `SIZE_WIDE` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_WIDE` is `0x07`: Value that makes the sprite four times as wide. |
| 56 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 57 | `TIA.resp0 = 0;` | Puts `0` into `TIA.resp0`. `TIA.resp0` puts the first sprite where the beam is at this moment. |
| 58 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 59 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 60 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 61 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 62 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `70`: Scanlines above the sprite. |
| 63 | `DrawSprite();` | Calls the function `DrawSprite`: Draws the sprite, 8 scanlines for each row. After that, the program goes on here. |
| 64 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 65 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 66 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 67 | `}` | The end of the loop, back to its beginning. |
| 68 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x0012_sprite/frame.c)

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

#### File: [`frame.h`](0x0012_sprite/frame.h)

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

The TIA knows only one line. So you do the same as with the rainbow: wait for a line, and put the next byte into `TIA.grp0`. Each byte stays for eight lines, because the sprite is four times as wide, and small pixels would look strange. After the last row we store a 0. Else the last row would go on to the bottom of the screen.

`Skip` is a small helper: it lets some lines go by.

And why does the sprite stand at the left? There is no register for the column! You can only say _here_, while the beam is running. In `main`, we wait for a new line and say _here_ at once. So it lands at the left edge. Next week we do that better.

### Step 3: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 18 -Run
```

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK18\0x0012_sprite
PS> .\build.ps1 -Run
```

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 18 -Step
```

![The debugger](img/WEEK18-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK18a.md](WEEK18a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 4: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Remove the last line of `DrawSprite`, the one with `TIA.grp0 = 0;`.

### What happened

The chin gets a long, long beard. The last row, `0x3C`, is drawn again and again, down to the end of the picture. And in the next frame the beard is also above the head. The TIA does not forget. It draws what it has, until you give it something else.

---

## Part 5: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

The face is a table, `g_art`. The mouth is in the rows 5 and 6. Turn the smile into a straight line:

The address is `$F122`. In the cartridge this is byte `0x122`.

```text
before
$F122  DB 66

after
$F122  FF 42
```

```powershell
PS> .\book\build_chapter.ps1 18 -At 0x122 -Old "DB 66" -New "FF 42" -Run
```

The two rows lie next to each other in the table, so you can change both at once.

---

## Part 6: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Read a sprite

Draw these eight bytes on squared paper: `18 3C 7E FF 18 18 18 18`. What is it?

### Exercise 2: A heart

Draw a red heart.

### Exercise 3: Twice as wide

Make the sprite double as wide, not four times. How many lines should each row have now, if the pixels should be nearly square? One pixel is about 1.8 times as wide as a line is high.

---

## Part 7: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How many sprites does the TIA have?
2. Which byte draws a full row?
3. Why is the sprite cleared after the last row?
4. What does `TIA.resp0 = 0;` do?

---

## Part 8: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 18 -Answer heart -Run
```

### File: [`answers/heart.c`](0x0012_sprite/answers/heart.c)

```c
/* FILE: main.c */
/** Color of the sprite, red. */
#define COLOR_SPRITE 0x46

/** Picture of a heart, one byte for each row. */
static const unsigned char g_art[SPRITE_ROWS] = {
    0x66, 0xFF, 0xFF, 0xFF, 0x7E, 0x3C, 0x18, 0x00};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `#define COLOR_SPRITE 0x46` | From now on, `COLOR_SPRITE` means `0x46`. Color of the sprite, red. It needs no memory. |
| 6 | `static const unsigned char g_art[SPRITE_ROWS] = {` | The table `g_art`: Picture of a heart, one byte for each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 7 | `0x66, 0xFF, 0xFF, 0xFF, 0x7E, 0x3C, 0x18, 0x00};` | This line has rows 0 to 7 of the sprite. As a picture: `.##..##.`, `########`, `########`, `########`, `.######.`, `..####..`, `...##...`, `........`. |

---

## Part 9: Summary and Review

### What We Accomplished

Now you can:

1. Turn a drawing with 8 times 8 pixels into eight bytes
2. Draw a sprite row by row
3. Say what the TIA calls a player
4. Change the size and the color of a sprite

---

## Key Takeaways

1. A sprite is 8 pixels wide. One byte is one row.
2. The TIA has two of them, and calls them players.
3. You draw a sprite row by row, while the beam goes down.
4. After the last row, clear the sprite.
5. There is no register for the column.

---

## Glossary

| **Word**   | **Meaning**                                  |
| ---------- | -------------------------------------------- |
| **Player** | The name of the TIA for a sprite of 8 pixels |
| **Sprite** | A picture that can move                      |

---

## Additional Resources

- [Slides of this week](WEEK18-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK18a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 17](../WEEK17/WEEK17.md) | [All weeks](../README.md#syllabus) | [Week 19](../WEEK19/WEEK19.md)

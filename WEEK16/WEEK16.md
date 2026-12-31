# Week 16: A Rainbow: One Color for Every Line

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

- Give every line of the screen a color of its own
- Let a picture move with the time
- Say how many cycles one line of C may take

This week belongs to **Chapter 16: A rainbow** of the [FREE book, Part 2: Drawing on a TV](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 15

Last week was about *The Heartbeat of the TV: One Frame with 262 Lines*. You should be able to explain these sentences in your own words:

- The TV draws 262 lines for each frame, 60 times in a second.
- Vertical sync, vertical blank, picture and overscan are the four parts.
- The game thinks while the screen is dark.
- The timer makes every frame equally long.
- The main loop goes around once for each frame.

---

| ![Stella](img/WEEK16-FIG01.png) | ![Stella](img/WEEK16-FIG02.png) |
| :---: | :---: |
| *The rainbow after one second.* | *One second later, every color has moved up by one line in each frame.* |

| ![Stella](img/WEEK16-FIG03.png) |
| :---: |
| *It never stops, and it never looks the same.* |

The TIA knows only **one** color for the background. But look at the picture! This week you learn the most famous trick of the Atari.

---

## Part 1: Change it on the way

The TIA has no memory for a picture. It only knows the line that the beam draws right now. If you change the color between two lines, the lines above keep the old color, because they are already on the glass.

So you wait for a line, change the color, wait for the next line, and change it again. The people who built the Atari did not plan 100 colors on one screen. The programmers found it.

---

## Part 2: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0010_rainbow`](0x0010_rainbow)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK16/
|   +-- 0x0010_rainbow/
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK16.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 3: Hands-On Tutorial - A rainbow

### Step 1: Review the Source Code

Here is the **complete** program: 160 lines, in the folder [`0x0010_rainbow`](0x0010_rainbow). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                                        | **This week**                         |
| ----------------------------------- | ----------------------------------------------------- | ------------------------------------- |
| [`main.c`](0x0010_rainbow/main.c)   | The main loop. Here the program begins                | new or changed: `DrawRainbow`, `main` |
| [`frame.c`](0x0010_rainbow/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                        |
| [`frame.h`](0x0010_rainbow/frame.h) | The names in `frame.c` that other files may use       | same as before                        |

#### File: [`main.c`](0x0010_rainbow/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Lines with a color of their own. */
#define LINES 180

/** Counts the frames. */
static unsigned char g_time;
/** Counts the lines of the picture. */
static unsigned char g_line;

/**
 * @brief Gives each line another color.
 */
static void DrawRainbow(void) {
    for (g_line = 0; g_line != LINES; ++g_line) {
        TIA.wsync = 0;
        TIA.colubk = g_line + g_time;
    }
    TIA.wsync = 0;
    TIA.colubk = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        FrameBeginPicture();
        DrawRainbow();
        FrameEndPicture();
        FrameBeginOverscan();
        ++g_time;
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
| 11 | `#define LINES 180` | From now on, `LINES` means `180`. Lines with a color of their own. It needs no memory. |
| 14 | `static unsigned char g_time;` | The variable `g_time`: Counts the frames. It lies in the RAM. Only this file can use it. |
| 16 | `static unsigned char g_line;` | The variable `g_line`: Counts the lines of the picture. It lies in the RAM. Only this file can use it. |
| 21 | `static void DrawRainbow(void) {` | The function `DrawRainbow` begins here. Gives each line another color. |
| 22 | `for (g_line = 0; g_line != LINES; ++g_line) {` | A loop. It begins with `g_line = 0`. It goes on while `g_line != LINES` is true, and does `++g_line` after each round. `g_line`: Counts the lines of the picture. `LINES` is `180`: Lines with a color of their own. `!=` asks if both sides are different. |
| 23 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 24 | `TIA.colubk = g_line + g_time;` | Puts `g_line + g_time` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_line`: Counts the lines of the picture. `g_time`: Counts the frames. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 27 | `TIA.colubk = 0;` | Puts `0` into `TIA.colubk`. `TIA.colubk` is the color of the background. |
| 28 | `}` | The end of the function `DrawRainbow`. |
| 33 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 34 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 35 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 36 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 37 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 38 | `DrawRainbow();` | Calls the function `DrawRainbow`: Gives each line another color. After that, the program goes on here. |
| 39 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 40 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 41 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts the frames. |
| 42 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 43 | `}` | The end of the loop, back to its beginning. |
| 44 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x0010_rainbow/frame.c)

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

#### File: [`frame.h`](0x0010_rainbow/frame.h)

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

`frame.c` and `frame.h` are the same as last week.

### Step 2: Understand How It Works

`DrawRainbow` runs its loop 180 times. In each round it sleeps until a new line begins. Then it puts a new color into the TIA. After the last line it switches back to black.

The color is `g_line + g_time`. `g_line` gives each line another number. And because `g_time` grows by 1 in each frame, all colors walk upwards. You have made your first **moving** picture, with one plus sign.

A line has 76 cycles. One round of our loop takes 35, so there is room. If a round took more than 76 cycles, every color would cover two lines, and the picture would be too long.

### Step 3: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 16 -Run
```

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK16\0x0010_rainbow
PS> .\build.ps1 -Run
```

### Step 4: Look inside

Start it with `-Step`, and type `scanLine #100`. This runs on for 100 lines. Now type `scanLine #1` a few times. In the small picture at the top left, you see how the rainbow grows line by line.

### Step 5: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 16 -Step
```

![The debugger](img/WEEK16-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK16a.md](WEEK16a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 4: Breaking It on Purpose

### Step 6: Make a Mistake, and Look What Happens

Take away the first `TIA.wsync = 0;`, the one inside of the loop.

### What happened

Now the loop does not wait for the beam. It runs as fast as it can, and several colors land in the **same** line. You see a pattern of short pieces, and the rainbow is squeezed into the upper part. The frame still has 262 lines, because the timer takes care of it.

---

## Part 5: Hacking the Cartridge

### Step 7: Change the Finished Cartridge

The loop ends when `g_line` is 180, which is `B4`. Let it end after 60 lines:

The address is `$F06B`. In the cartridge this is byte `0x06B`.

```text
before
$F06B  C9 B4     cmp #$b4

after
$F06B  C9 3C     cmp #$3c
```

```powershell
PS> .\book\build_chapter.ps1 16 -At 0x06B -Old "C9 B4" -New "C9 3C" -Run
```

---

## Part 6: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: The other way

Let the colors walk **down**. You only have to change one sign.

### Exercise 2: Broad bars

Make bars that do not move, with 16 lines each. Tip: the mask `0xF0` makes 16 numbers in a row equal.

### Exercise 3: In your head

The colors walk one line in each frame. How long does it take until the same picture comes again? The TIA does not look at bit 0 of a color.

---

## Part 7: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How can one screen have more than one color for the background?
2. What happens if one round of the loop takes 80 cycles?
3. Which variable makes the rainbow move?

---

## Part 8: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 16 -Answer bars -Run
```

### File: [`answers/bars.c`](0x0010_rainbow/answers/bars.c)

```c
/* FILE: main.c */
/**
 * @brief Gives 16 lines the same color.
 */
static void DrawRainbow(void) {
    for (g_line = 0; g_line != LINES; ++g_line) {
        TIA.wsync = 0;
        TIA.colubk = (g_line & 0xF0) | 0x06;
    }
    TIA.wsync = 0;
    TIA.colubk = 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 5 | `static void DrawRainbow(void) {` | The function `DrawRainbow` begins here. Gives 16 lines the same color. |
| 6 | `for (g_line = 0; g_line != LINES; ++g_line) {` | A loop. It begins with `g_line = 0`. It goes on while `g_line != LINES` is true, and does `++g_line` after each round. `g_line`: Counts the lines of the picture. `LINES` is `180`: Lines with a color of their own. `!=` asks if both sides are different. |
| 7 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 8 | `TIA.colubk = (g_line & 0xF0) \| 0x06;` | Puts `(g_line & 0xF0) \| 0x06` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_line`: Counts the lines of the picture. `&` keeps only the bits that are 1 on both sides. `\|` puts the bits of both sides together. |
| 9 | `}` | The end of the loop, back to its beginning. |
| 10 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 11 | `TIA.colubk = 0;` | Puts `0` into `TIA.colubk`. `TIA.colubk` is the color of the background. |
| 12 | `}` | The end of the function `DrawRainbow`. |

### File: [`answers/down.c`](0x0010_rainbow/answers/down.c)

```c
/* FILE: main.c */
/**
 * @brief Gives each line another color.
 */
static void DrawRainbow(void) {
    for (g_line = 0; g_line != LINES; ++g_line) {
        TIA.wsync = 0;
        TIA.colubk = g_line - g_time;
    }
    TIA.wsync = 0;
    TIA.colubk = 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 5 | `static void DrawRainbow(void) {` | The function `DrawRainbow` begins here. Gives each line another color. |
| 6 | `for (g_line = 0; g_line != LINES; ++g_line) {` | A loop. It begins with `g_line = 0`. It goes on while `g_line != LINES` is true, and does `++g_line` after each round. `g_line`: Counts the lines of the picture. `LINES` is `180`: Lines with a color of their own. `!=` asks if both sides are different. |
| 7 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 8 | `TIA.colubk = g_line - g_time;` | Puts `g_line - g_time` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_line`: Counts the lines of the picture. `g_time`: Counts the frames. |
| 9 | `}` | The end of the loop, back to its beginning. |
| 10 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 11 | `TIA.colubk = 0;` | Puts `0` into `TIA.colubk`. `TIA.colubk` is the color of the background. |
| 12 | `}` | The end of the function `DrawRainbow`. |

---

## Part 9: Summary and Review

### What We Accomplished

Now you can:

1. Give every line of the screen a color of its own
2. Let a picture move with the time
3. Say how many cycles one line of C may take

---

## Key Takeaways

1. The TIA knows only the line that is drawn right now.
2. Change a color between two lines, and you see both colors.
3. A number that grows in each frame makes a picture move.
4. All work for one line must fit into 76 cycles.

---

## Additional Resources

- [Slides of this week](WEEK16-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK16a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 15](../WEEK15/WEEK15.md) | [All weeks](../README.md#syllabus) | [Week 17](../WEEK17/WEEK17.md)

# Week 15: The Heartbeat of the TV: One Frame with 262 Lines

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

- Say what a scanline and a frame are
- Name the four parts of a frame
- Explain why every frame needs 262 lines
- Read the main loop that every game in this course has

This week belongs to **Chapter 15: The heartbeat of the TV** of the [FREE book, Part 2: Drawing on a TV](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 14

Last week was about *What the Compiler Makes: Every Line Has a Price*. You should be able to explain these sentences in your own words:

- One line of the TV is 76 cycles.
- The timer of the RIOT counts while your program works.
- Shifts are fast. Real multiplying and dividing is very slow.
- A table is faster than working something out.
- A measurement can be wrong. Think about it.

---

![Figure](img/WEEK15-FIG01.png)

*A steady blue picture, and now all of it is made by you.*

In [chapter 1](../WEEK01/WEEK01.md) you painted the screen blue. But that program never told the TV where a picture begins. This week you do it right. Then all games of this course can stand on it.

---

## Part 1: A beam of light

An old TV draws with one beam of light. It runs from left to right, jumps back, and draws the next line below. One such line is a **scanline**. When all lines are drawn, the beam goes back to the top. One whole picture is a **frame**.

The TV wants **262 lines** for each frame, 60 times in each second. On most machines a chip takes care of that. On the Atari **your program** must do it. If a frame has 263 lines, the picture rolls or jumps.

---

## Part 2: Four parts

![Figure](img/WEEK15-FIG02.svg)

*One frame. Only the middle part is a picture.*

| **Part**           | **About** | **What happens**                                  |
| ------------------ | --------- | ------------------------------------------------- |
| **Vertical sync**  | 3 lines   | The TV hears: a new frame                         |
| **Vertical blank** | 37 lines  | The beam goes back to the top. The screen is dark |
| **Picture**        | 192 lines | The beam draws                                    |
| **Overscan**       | 30 lines  | Lines below the edge of the screen                |

While the beam draws, the 6507 is busy with the picture. So all thinking happens in the two dark parts.

Three places in the TIA help you:

| **Name**     | **What happens when you write to it**                                          |
| ------------ | ------------------------------------------------------------------------------ |
| `TIA.wsync`  | The 6507 sleeps until the beam starts the next line. The value does not matter |
| `TIA.vsync`  | 2 tells the TV: here a new frame begins. 0 ends the signal                     |
| `TIA.vblank` | 2 makes the screen dark, and 0 makes it bright                                 |

---

## Part 3: The egg timer

A game does not always think for the same time. But the picture must start at exactly the right line. How?

Do what you do with an egg. You set a kitchen timer, do something else, and then you wait until it rings.

**A look into [`frame.c`](0x000f_frame/frame.c):**

```c
static void WaitTimer(void) {
    while (!(RIOT.timint & TIMER_DONE)) {
    }
}
```

Between the brackets of the loop there is **nothing**. The program only asks again and again: is the time up? When the timer goes below 0, bit 7 of `RIOT.timint` becomes 1.

`RIOT.tim64t` counts one down every 64 cycles. One line has 76 cycles. So 228 ticks are 228 times 64 divided by 76, and that is exactly 192 lines.

> **Remember**
>
> It does not matter how long your game thinks, as long as it is ready before the timer. Then every frame has 262 lines.

---

## Part 4: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x000f_frame`](0x000f_frame)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK15/
|   +-- 0x000f_frame/
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK15.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 5: Hands-On Tutorial - The heartbeat of the TV

### Step 1: Review the Source Code

The file `frame.c` is a module with six small functions. All programs from here on use it, and you will never have to change it. `main.c` calls them in their order. This is the heartbeat of every game.

Here is the **complete** program: 146 lines, in the folder [`0x000f_frame`](0x000f_frame). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                          | **What it is**                                        | **This week**          |
| --------------------------------- | ----------------------------------------------------- | ---------------------- |
| [`main.c`](0x000f_frame/main.c)   | The main loop. Here the program begins                | new or changed: `main` |
| [`frame.c`](0x000f_frame/frame.c) | Vertical sync, vertical blank, overscan and the timer | new                    |
| [`frame.h`](0x000f_frame/frame.h) | The names in `frame.c` that other files may use       | new                    |

#### File: [`main.c`](0x000f_frame/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Color of the picture, blue. */
#define MY_COLOR 0x94

/** Counts the frames. */
static unsigned char g_time;

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        TIA.colubk = MY_COLOR;
        FrameBeginPicture();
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
| 11 | `#define MY_COLOR 0x94` | From now on, `MY_COLOR` means `0x94`. Color of the picture, blue. It needs no memory. |
| 14 | `static unsigned char g_time;` | The variable `g_time`: Counts the frames. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 21 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 22 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 23 | `TIA.colubk = MY_COLOR;` | Puts `MY_COLOR` into `TIA.colubk`. `TIA.colubk` is the color of the background. `MY_COLOR` is `0x94`: Color of the picture, blue. |
| 24 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 25 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 26 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 27 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts the frames. |
| 28 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 29 | `}` | The end of the loop, back to its beginning. |
| 30 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x000f_frame/frame.c)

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

#### File: [`frame.h`](0x000f_frame/frame.h)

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

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 15 -Run
```

Before the window opens, you read this:

```text
Frame check: 1680 frames of 262 lines
```

A test program has played your cartridge with all directions of the joystick, and it counted the lines of 1,680 frames. It does this every time you build.

Look at the upper left corner of the picture. The very first line begins a bit too late. The program needs some cycles to switch the light on, and the beam does not wait. You will feel this race again and again.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK15\0x000f_frame
PS> .\build.ps1 -Run
```

### Step 3: Look inside

Start it with `-Step`, and run on with the command `frame`. At the top of the debugger there is _Frame_, and next to it _Scn Ln_, the number of the line. With each `frame` the variable `g_time` grows by 1. After 256 frames, about four seconds, it begins at 0 again. Nearly all movement in our games is made with this little clock.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 15 -Step
```

![The debugger](img/WEEK15-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK15a.md](WEEK15a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 6: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

In `frame.c`, write 45 in place of 36 for `OVERSCAN_TICKS`.

### What happened

The frame check stops the build. The frame is about eight lines too long, because the last part takes more time. Stella would still show you a picture, because it is patient. A TV from 1977 is not.

A frame is like a day. It has 24 hours, and if you play longer, you sleep less. If you want more time for one part, take it from another one.

---

## Part 7: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

Change the blue to a dark red:

The address is `$F069`. In the cartridge this is byte `0x069`.

```text
before
$F069  A9 94     lda #$94

after
$F069  A9 42     lda #$42
```

```powershell
PS> .\book\build_chapter.ps1 15 -At 0x069 -Old "A9 94" -New "A9 42" -Run
```

---

## Part 8: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Where does it belong?

Vertical blank, picture or overscan: where would you put reading the joystick, changing the color in the middle of the screen, and adding points?

### Exercise 2: Work it out

How many ticks of the 64-cycle timer are 20 lines?

### Exercise 3: A slow glow

Let the color of the whole screen change slowly with the time.

---

## Part 9: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How many lines has a frame, and who makes them?
2. What does `TIA.wsync = 0;` do?
3. Why do we use a timer, and do not count lines?
4. How often does the main loop go around in a second?

---

## Part 10: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 15 -Answer glow -Run
```

### File: [`answers/glow.c`](0x000f_frame/answers/glow.c)

```c
/* FILE: main.c */
/* REMOVE: MY_COLOR */
/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        TIA.colubk = g_time >> 1;
        FrameBeginPicture();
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
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 8 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 9 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 10 | `TIA.colubk = g_time >> 1;` | Puts `g_time >> 1` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_time`: Counts the frames. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 11 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 12 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 13 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 14 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts the frames. |
| 15 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 16 | `}` | The end of the loop, back to its beginning. |
| 17 | `}` | The end of the function `main`. |

---

## Part 11: Summary and Review

### What We Accomplished

Now you can:

1. Say what a scanline and a frame are
2. Name the four parts of a frame
3. Explain why every frame needs 262 lines
4. Read the main loop that every game in this course has

---

## Key Takeaways

1. The TV draws 262 lines for each frame, 60 times in a second.
2. Vertical sync, vertical blank, picture and overscan are the four parts.
3. The game thinks while the screen is dark.
4. The timer makes every frame equally long.
5. The main loop goes around once for each frame.

---

## Glossary

| **Word**           | **Meaning**                                 |
| ------------------ | ------------------------------------------- |
| **Frame**          | One whole picture. There are 60 in a second |
| **Overscan**       | The dark lines below the picture            |
| **Scanline**       | One line of the TV picture                  |
| **Vertical blank** | The dark lines above the picture            |
| **Vertical sync**  | The signal for a new frame                  |

---

## Additional Resources

- [Slides of this week](WEEK15-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK15a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 14](../WEEK14/WEEK14.md) | [All weeks](../README.md#syllabus) | [Week 16](../WEEK16/WEEK16.md)

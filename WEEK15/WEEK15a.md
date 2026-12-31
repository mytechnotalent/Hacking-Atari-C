# Week 15a: Every Line and Every Step in Stella

This is the second notebook of [Week 15](WEEK15.md), *The Heartbeat of the TV: One Frame with 262 Lines*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 15 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK15-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_time`.

## All the code, and every line explained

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f063  main
```

### `main` in `main.c`

#### Step 1 of 33, `main.c` line 21: `FrameBegin();`

```text
> stepWhile pc!=f01a      frame 0  line 37  cycle 21
F063  jsr FrameBegin
A=F0  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*65*F0 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `FrameBegin` in `frame.c`

#### Step 2 of 33, `frame.c` line 39: `TIA.wsync = SIGNAL_ON;`

```text
> stepWhile pc!=f01e      frame 0  line 38  cycle 0
F01A  lda #$02
F01C  sta wsync
A=02  X=00  Y=00  SP=FB  PC=F01E
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `SIGNAL_ON` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$02`.
- **Picture:** There is no frame yet.

#### Step 3 of 33, `frame.c` line 40: `TIA.vsync = SIGNAL_ON;`

```text
> stepWhile pc!=f020      frame 0  line 38  cycle 3
F01E  sta vsync
A=02  X=00  Y=00  SP=FB  PC=F020
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `SIGNAL_ON` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VSYNC` gets `$02`.
- **Picture:** There is no frame yet.

#### Step 4 of 33, `frame.c` line 41: `TIA.wsync = 0;`

```text
> stepWhile pc!=f024      frame 0  line 39  cycle 0
F020  lda #$00
F022  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F024
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 5 of 33, `frame.c` line 42: `TIA.wsync = 0;`

```text
> stepWhile pc!=f026      frame 0  line 40  cycle 0
F024  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F026
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 6 of 33, `frame.c` line 43: `TIA.wsync = 0;`

```text
> stepWhile pc!=f028      frame 0  line 41  cycle 0
F026  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F028
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 7 of 33, `frame.c` line 44: `TIA.vsync = 0;`

```text
> stepWhile pc!=f02a      frame 1  line 0  cycle 3
F028  sta vsync
A=00  X=00  Y=00  SP=FB  PC=F02A
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `0` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VSYNC` gets `$00`.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 8 of 33, `frame.c` line 45: `RIOT.tim64t = VBLANK_TICKS;`

```text
> stepWhile pc!=f02f      frame 1  line 0  cycle 9
F02A  lda #$27
F02C  sta $0296
A=27  X=00  Y=00  SP=FB  PC=F02F
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `39`: Timer ticks until the picture starts.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `TIM64T` gets `$27`.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 9 of 33, `frame.c` line 46: `}`

```text
> stepWhile pc!=f066      frame 1  line 0  cycle 15
F02F  rts
A=27  X=00  Y=00  SP=FD  PC=F066
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 65 F0 16 F0
```

- **What:** The end of the function `FrameBegin`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 10 of 33, `main.c` line 22: `FrameWaitVisible();`

```text
> stepWhile pc!=f030      frame 1  line 0  cycle 21
F066  jsr FrameWaitVisible
A=27  X=00  Y=00  SP=FB  PC=F030
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*68 F0 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

### `FrameWaitVisible` in `frame.c`

#### Step 11 of 33, `frame.c` line 49: `WaitTimer();`

```text
> stepWhile pc!=f05b      frame 1  line 0  cycle 27
F030  jsr WaitTimer
A=27  X=00  Y=00  SP=F9  PC=F05B
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*32*F0 68 F0 16 F0
```

- **What:** Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 13.

### `WaitTimer` in `frame.c`

#### Step 12 of 33, `frame.c` line 33: `while (!(RIOT.timint & TIMER_DONE)) {`

```text
> stepWhile pc!=f062      frame 1  line 33  cycle 2
F05B  lda $0285
F05E  and #$80
F060  beq WaitTimer
A=80  X=00  Y=00  SP=F9  PC=F062
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 68 F0 16 F0
```

- **What:** Repeats the next part while `!(RIOT.timint & TIMER_DONE)` is true, so not 0. `RIOT.timint` has bit 7 on when the time is over. `TIMER_DONE` is `0x80`: Timer flag bit that is set once time has run out.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 33 after the vertical sync, in the dark part at the left.

#### Step 13 of 33, `frame.c` line 35: `}`

```text
> stepWhile pc!=f033      frame 1  line 33  cycle 8
F062  rts
A=80  X=00  Y=00  SP=FB  PC=F033
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 68 F0 16 F0
```

- **What:** The end of the function `WaitTimer`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 33 after the vertical sync, in the dark part at the left.

#### Step 14 of 33, `frame.c` line 50: `TIA.wsync = 0;`

```text
> stepWhile pc!=f037      frame 1  line 34  cycle 0
F033  lda #$00
F035  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F037
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 68 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

#### Step 15 of 33, `frame.c` line 51: `}`

```text
> stepWhile pc!=f069      frame 1  line 34  cycle 6
F037  rts
A=00  X=00  Y=00  SP=FD  PC=F069
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 68 F0 16 F0
```

- **What:** The end of the function `FrameWaitVisible`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

#### Step 16 of 33, `main.c` line 23: `TIA.colubk = MY_COLOR;`

```text
> stepWhile pc!=f06d      frame 1  line 34  cycle 11
F069  lda #$94
F06B  sta colubk
A=94  X=00  Y=00  SP=FD  PC=F06D
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 68 F0 16 F0
```

- **What:** Puts `MY_COLOR` into `TIA.colubk`. `TIA.colubk` is the color of the background. `MY_COLOR` is `0x94`: Color of the picture, blue.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$94`.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

#### Step 17 of 33, `main.c` line 24: `FrameBeginPicture();`

```text
> stepWhile pc!=f038      frame 1  line 34  cycle 17
F06D  jsr FrameBeginPicture
A=94  X=00  Y=00  SP=FB  PC=F038
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*6F F0 16 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `FrameBeginPicture` in `frame.c`

#### Step 18 of 33, `frame.c` line 54: `RIOT.tim64t = PICTURE_TICKS;`

```text
> stepWhile pc!=f03d      frame 1  line 34  cycle 23
F038  lda #$e4
F03A  sta $0296
A=E4  X=00  Y=00  SP=FB  PC=F03D
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 6F F0 16 F0
```

- **What:** Puts `PICTURE_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `PICTURE_TICKS` is `228`: Timer ticks for a picture that only has text.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `TIM64T` gets `$E4`.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 1.

#### Step 19 of 33, `frame.c` line 55: `TIA.vblank = 0;`

```text
> stepWhile pc!=f041      frame 1  line 34  cycle 28
F03D  lda #$00
F03F  sta vblank
A=00  X=00  Y=00  SP=FB  PC=F041
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 6F F0 16 F0
```

- **What:** Puts `0` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VBLANK` gets `$00`.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 16.

#### Step 20 of 33, `frame.c` line 56: `}`

```text
> stepWhile pc!=f070      frame 1  line 34  cycle 34
F041  rts
A=00  X=00  Y=00  SP=FD  PC=F070
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 6F F0 16 F0
```

- **What:** The end of the function `FrameBeginPicture`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 34.

#### Step 21 of 33, `main.c` line 25: `FrameEndPicture();`

```text
> stepWhile pc!=f042      frame 1  line 34  cycle 40
F070  jsr FrameEndPicture
A=00  X=00  Y=00  SP=FB  PC=F042
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*72 F0 16 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 52.

### `FrameEndPicture` in `frame.c`

#### Step 22 of 33, `frame.c` line 59: `WaitTimer();`

```text
> stepWhile pc!=f05b      frame 1  line 34  cycle 46
F042  jsr WaitTimer
A=00  X=00  Y=00  SP=F9  PC=F05B
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*44 F0 72 F0 16 F0
```

- **What:** Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 70.

The program runs through lines that you know. Type `stepWhile pc!=f045` to go on.

#### Step 23 of 33, `frame.c` line 60: `TIA.wsync = 0;`

```text
> stepWhile pc!=f049      frame 1  line 227  cycle 0
F045  lda #$00
F047  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F049
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 72 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

#### Step 24 of 33, `frame.c` line 61: `TIA.vblank = SIGNAL_ON;`

```text
> stepWhile pc!=f04d      frame 1  line 227  cycle 5
F049  lda #$02
F04B  sta vblank
A=02  X=00  Y=00  SP=FB  PC=F04D
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 72 F0 16 F0
```

- **What:** Puts `SIGNAL_ON` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VBLANK` gets `$02`.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

#### Step 25 of 33, `frame.c` line 62: `}`

```text
> stepWhile pc!=f073      frame 1  line 227  cycle 11
F04D  rts
A=02  X=00  Y=00  SP=FD  PC=F073
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 72 F0 16 F0
```

- **What:** The end of the function `FrameEndPicture`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

#### Step 26 of 33, `main.c` line 26: `FrameBeginOverscan();`

```text
> stepWhile pc!=f04e      frame 1  line 227  cycle 17
F073  jsr FrameBeginOverscan
A=02  X=00  Y=00  SP=FB  PC=F04E
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0*75 F0 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

### `FrameBeginOverscan` in `frame.c`

#### Step 27 of 33, `frame.c` line 66: `TIA.wsync = 0;`

```text
> stepWhile pc!=f052      frame 1  line 228  cycle 0
F04E  lda #$00
F050  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F052
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 75 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 28 of 33, `frame.c` line 67: `RIOT.tim64t = OVERSCAN_TICKS;`

```text
> stepWhile pc!=f057      frame 1  line 228  cycle 6
F052  lda #$24
F054  sta $0296
A=24  X=00  Y=00  SP=FB  PC=F057
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 75 F0 16 F0
```

- **What:** Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `36`: Timer ticks for the overscan, below the picture.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `TIM64T` gets `$24`.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 29 of 33, `frame.c` line 68: `}`

```text
> stepWhile pc!=f076      frame 1  line 228  cycle 12
F057  rts
A=24  X=00  Y=00  SP=FD  PC=F076
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 75 F0 16 F0
```

- **What:** The end of the function `FrameBeginOverscan`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 30 of 33, `main.c` line 27: `++g_time;`

```text
> stepWhile pc!=f079      frame 1  line 228  cycle 18
F076  inc g_time
A=24  X=00  Y=00  SP=FD  PC=F079
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 75 F0 16 F0
```

- **What:** Adds 1 to `g_time`. `g_time`: Counts the frames.
- **RAM:** `g_time` at `$9A` was 0 and is now **1**.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 31 of 33, `main.c` line 28: `FrameWaitEnd();`

```text
> stepWhile pc!=f058      frame 1  line 228  cycle 24
F079  jsr FrameWaitEnd
A=24  X=00  Y=00  SP=FB  PC=F058
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0*7B F0 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 4.

### `FrameWaitEnd` in `frame.c`

#### Step 32 of 33, `frame.c` line 71: `WaitTimer();`

```text
> stepWhile pc!=f05b      frame 1  line 228  cycle 27
F058  jmp WaitTimer
A=24  X=00  Y=00  SP=FB  PC=F05B
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 7B F0 16 F0
```

- **What:** Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 13.

The program runs through lines that you know. Type `stepWhile pc!=f07c` to go on.

#### Step 33 of 33, `main.c` line 29: `}`

```text
> stepWhile pc!=f063      frame 1  line 258  cycle 50
F07C  jmp main
A=80  X=00  Y=00  SP=FD  PC=F063
$80  F0 00 00 00 00 00 00 00   AC F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 7B F0 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 82.

---

[Back to Week 15](WEEK15.md) | [All weeks](../README.md#syllabus)

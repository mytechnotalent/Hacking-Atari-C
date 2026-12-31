# Week 16a: Every Line and Every Step in Stella

This is the second notebook of [Week 16](WEEK16.md), *A Rainbow: One Color for Every Line*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 16 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK16-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_time`, `$9B` `g_line`.

## All the code, and every line explained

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f089  main
```

### `main` in `main.c`

#### Step 1 of 16, `main.c` line 35: `FrameBegin();`

```text
> stepWhile pc!=f01a      frame 0  line 37  cycle 21
F089  jsr FrameBegin
A=F0  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*8B*F0 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f08c` to go on.

#### Step 2 of 16, `main.c` line 36: `FrameWaitVisible();`

```text
> stepWhile pc!=f030      frame 1  line 0  cycle 21
F08C  jsr FrameWaitVisible
A=27  X=00  Y=00  SP=FB  PC=F030
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*8E F0 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f08f` to go on.

#### Step 3 of 16, `main.c` line 37: `FrameBeginPicture();`

```text
> stepWhile pc!=f038      frame 1  line 34  cycle 12
F08F  jsr FrameBeginPicture
A=00  X=00  Y=00  SP=FB  PC=F038
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*91 F0 16 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f092` to go on.

#### Step 4 of 16, `main.c` line 38: `DrawRainbow();`

```text
> stepWhile pc!=f063      frame 1  line 34  cycle 35
F092  jsr DrawRainbow
A=00  X=00  Y=00  SP=FB  PC=F063
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*94 F0 16 F0
```

- **What:** Calls the function `DrawRainbow`: Gives each line another color. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 37.

### `DrawRainbow` in `main.c`

#### Step 5 of 16, `main.c` line 22: `for (g_line = 0; g_line != LINES; ++g_line) {`

```text
> stepWhile pc!=f06f      frame 1  line 34  cycle 49
F063  lda #$00
F065  sta g_line
F068  lda g_line
F06B  cmp #$b4
F06D  beq $f082
A=00  X=00  Y=00  SP=FB  PC=F06F
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** A loop. It begins with `g_line = 0`. It goes on while `g_line != LINES` is true, and does `++g_line` after each round. `g_line`: Counts the lines of the picture. `LINES` is `180`: Lines with a color of their own.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 79.

#### Step 6 of 16, `main.c` line 23: `TIA.wsync = 0;`

```text
> stepWhile pc!=f073      frame 1  line 35  cycle 0
F06F  lda #$00
F071  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F073
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

#### Step 7 of 16, `main.c` line 24: `TIA.colubk = g_line + g_time;`

```text
> stepWhile pc!=f07c      frame 1  line 35  cycle 13
F073  lda g_line
F076  clc
F077  adc g_time
F07A  sta colubk
A=00  X=00  Y=00  SP=FB  PC=F07C
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** Puts `g_line + g_time` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_line`: Counts the lines of the picture. `g_time`: Counts the frames.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$00`.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

#### Step 8 of 16, `main.c` line 22: `for (g_line = 0; g_line != LINES; ++g_line) {`

```text
> stepWhile pc!=f06f      frame 1  line 35  cycle 30
F07C  inc g_line
F07F  jmp $f068
F068  lda g_line
F06B  cmp #$b4
F06D  beq $f082
A=01  X=00  Y=00  SP=FB  PC=F06F
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*01 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** A loop. It begins with `g_line = 0`. It goes on while `g_line != LINES` is true, and does `++g_line` after each round. `g_line`: Counts the lines of the picture. `LINES` is `180`: Lines with a color of their own.
- **RAM:** `g_line` at `$9B` was 0 and is now **1**.
- **Picture:** The beam is in line 35 after the vertical sync, at pixel 22.

The program runs through lines that you know. Type `stepWhile pc!=f082` to go on.

#### Step 9 of 16, `main.c` line 26: `TIA.wsync = 0;`

```text
> stepWhile pc!=f086      frame 1  line 215  cycle 0
F082  lda #$00
F084  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F086
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 215 after the vertical sync, in the dark part at the left.

#### Step 10 of 16, `main.c` line 27: `TIA.colubk = 0;`

```text
> stepWhile pc!=f088      frame 1  line 215  cycle 3
F086  sta colubk
A=00  X=00  Y=00  SP=FB  PC=F088
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** Puts `0` into `TIA.colubk`. `TIA.colubk` is the color of the background.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$00`.
- **Picture:** The beam is in line 215 after the vertical sync, in the dark part at the left.

#### Step 11 of 16, `main.c` line 28: `}`

```text
> stepWhile pc!=f095      frame 1  line 215  cycle 9
F088  rts
A=00  X=00  Y=00  SP=FD  PC=F095
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 94 F0 16 F0
```

- **What:** The end of the function `DrawRainbow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 215 after the vertical sync, in the dark part at the left.

#### Step 12 of 16, `main.c` line 39: `FrameEndPicture();`

```text
> stepWhile pc!=f042      frame 1  line 215  cycle 15
F095  jsr FrameEndPicture
A=00  X=00  Y=00  SP=FB  PC=F042
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*97 F0 16 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 215 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f098` to go on.

#### Step 13 of 16, `main.c` line 40: `FrameBeginOverscan();`

```text
> stepWhile pc!=f04e      frame 1  line 227  cycle 17
F098  jsr FrameBeginOverscan
A=02  X=00  Y=00  SP=FB  PC=F04E
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0*9A F0 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f09b` to go on.

#### Step 14 of 16, `main.c` line 41: `++g_time;`

```text
> stepWhile pc!=f09e      frame 1  line 228  cycle 18
F09B  inc g_time
A=24  X=00  Y=00  SP=FD  PC=F09E
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 9A F0 16 F0
```

- **What:** Adds 1 to `g_time`. `g_time`: Counts the frames.
- **RAM:** `g_time` at `$9A` was 0 and is now **1**.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 15 of 16, `main.c` line 42: `FrameWaitEnd();`

```text
> stepWhile pc!=f058      frame 1  line 228  cycle 24
F09E  jsr FrameWaitEnd
A=24  X=00  Y=00  SP=FB  PC=F058
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0*A0 F0 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f0a1` to go on.

#### Step 16 of 16, `main.c` line 43: `}`

```text
> stepWhile pc!=f089      frame 1  line 258  cycle 50
F0A1  jmp main
A=80  X=00  Y=00  SP=FD  PC=F089
$80  F0 00 00 00 00 00 00 00   D1 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 B4 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 44 F0 A0 F0 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 82.

---

[Back to Week 16](WEEK16.md) | [All weeks](../README.md#syllabus)

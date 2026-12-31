# Week 18a: Every Line and Every Step in Stella

This is the second notebook of [Week 18](WEEK18.md), *A Picture That Can Move: Your First Sprite*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 18 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK18-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_row`.

## All the code, and every line explained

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f0a8  main
```

### `main` in `main.c`

#### Step 1 of 26, `main.c` line 54: `TIA.colup0 = COLOR_SPRITE;`

```text
> stepWhile pc!=f0ac      frame 0  line 37  cycle 20
F0A8  lda #$1e
F0AA  sta colup0
A=1E  X=00  Y=00  SP=FD  PC=F0AC
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$1E`.
- **Picture:** There is no frame yet.

#### Step 2 of 26, `main.c` line 55: `TIA.nusiz0 = SIZE_WIDE;`

```text
> stepWhile pc!=f0b0      frame 0  line 37  cycle 25
F0AC  lda #$07
F0AE  sta nusiz0
A=07  X=00  Y=00  SP=FD  PC=F0B0
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `SIZE_WIDE` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_WIDE` is `0x07`: Value that makes the sprite four times as wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ0` gets `$07`.
- **Picture:** There is no frame yet.

#### Step 3 of 26, `main.c` line 56: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0b4      frame 0  line 38  cycle 0
F0B0  lda #$00
F0B2  sta wsync
A=00  X=00  Y=00  SP=FD  PC=F0B4
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 4 of 26, `main.c` line 57: `TIA.resp0 = 0;`

```text
> stepWhile pc!=f0b6      frame 0  line 38  cycle 3
F0B4  sta resp0
A=00  X=00  Y=00  SP=FD  PC=F0B6
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `TIA.resp0`. `TIA.resp0` puts the first sprite where the beam is at this moment.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `RESP0` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 5 of 26, `main.c` line 59: `FrameBegin();`

```text
> stepWhile pc!=f01a      frame 0  line 38  cycle 9
F0B6  jsr FrameBegin
A=00  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*B8*F0 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f0b9` to go on.

#### Step 6 of 26, `main.c` line 60: `FrameWaitVisible();`

```text
> stepWhile pc!=f030      frame 1  line 0  cycle 21
F0B9  jsr FrameWaitVisible
A=27  X=00  Y=00  SP=FB  PC=F030
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*BB F0 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0bc` to go on.

#### Step 7 of 26, `main.c` line 61: `FrameBeginPicture();`

```text
> stepWhile pc!=f038      frame 1  line 34  cycle 12
F0BC  jsr FrameBeginPicture
A=00  X=00  Y=00  SP=FB  PC=F038
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*BE F0 16 F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0bf` to go on.

#### Step 8 of 26, `main.c` line 62: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f063      frame 1  line 34  cycle 37
F0BF  lda #$46
F0C1  jsr Skip
A=46  X=00  Y=00  SP=FB  PC=F063
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*C3 F0 16 F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `70`: Scanlines above the sprite.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 43.

### `Skip` in `main.c`

#### Step 9 of 26, `main.c` line 30: `static void __fastcall__ Skip(unsigned char lines) {`

```text
> stepWhile pc!=f066      frame 1  line 34  cycle 67
F063  jsr pusha
F10B  ldy c_sp
F10D  beq $f116
F10F  dec c_sp
F111  ldy #$00
F113  sta (c_sp),y
F115  rts
A=46  X=00  Y=00  SP=FB  PC=F066
$80 *EF 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*46   00 00 00 00 00 00 00 00   00 00*65 F0 C3 F0 16 F0
```

- **What:** The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines.
- **RAM:** `c_sp` at `$80` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 133.

#### Step 10 of 26, `main.c` line 31: `while (lines) {`

```text
> stepWhile pc!=f069      frame 1  line 35  cycle 4
F066  jmp $f075
F075  ldy #$00
F077  lda (c_sp),y
F079  bne $f069
A=46  X=00  Y=00  SP=FB  PC=F069
$80  EF 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 46   00 00 00 00 00 00 00 00   00 00 65 F0 C3 F0 16 F0
```

- **What:** Repeats the next part while `lines` is true, so not 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

#### Step 11 of 26, `main.c` line 32: `TIA.wsync = 0;`

```text
> stepWhile pc!=f06d      frame 1  line 36  cycle 0
F069  lda #$00
F06B  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F06D
$80  EF 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 46   00 00 00 00 00 00 00 00   00 00 65 F0 C3 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

#### Step 12 of 26, `main.c` line 33: `--lines;`

```text
> stepWhile pc!=f075      frame 1  line 36  cycle 17
F06D  tay
F06E  lda (c_sp),y
F070  sec
F071  sbc #$01
F073  sta (c_sp),y
A=45  X=00  Y=00  SP=FB  PC=F075
$80  EF 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*45   00 00 00 00 00 00 00 00   00 00 65 F0 C3 F0 16 F0
```

- **What:** Takes 1 away from `lines`.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f07b` to go on.

#### Step 13 of 26, `main.c` line 35: `}`

```text
> stepWhile pc!=f0c4      frame 1  line 105  cycle 43
F07B  jmp incsp1
F100  inc c_sp
F102  bne $f106
F106  rts
A=00  X=00  Y=00  SP=FD  PC=F0C4
$80 *F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 65 F0 C3 F0 16 F0
```

- **What:** The end of the function `Skip`.
- **RAM:** `c_sp` at `$80` was 239 and is now **240**.
- **Picture:** The beam is in line 105 after the vertical sync, at pixel 61.

#### Step 14 of 26, `main.c` line 63: `DrawSprite();`

```text
> stepWhile pc!=f07e      frame 1  line 105  cycle 49
F0C4  jsr DrawSprite
A=00  X=00  Y=00  SP=FB  PC=F07E
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 65 F0*C6 F0 16 F0
```

- **What:** Calls the function `DrawSprite`: Draws the sprite, 8 scanlines for each row. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 105 after the vertical sync, at pixel 79.

### `DrawSprite` in `main.c`

#### Step 15 of 26, `main.c` line 41: `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {`

```text
> stepWhile pc!=f08a      frame 1  line 105  cycle 63
F07E  lda #$00
F080  sta g_row
F083  lda g_row
F086  cmp #$08
F088  beq $f0a1
A=00  X=00  Y=00  SP=FB  PC=F08A
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 65 F0 C6 F0 16 F0
```

- **What:** A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 105 after the vertical sync, at pixel 121.

#### Step 16 of 26, `main.c` line 42: `TIA.wsync = 0;`

```text
> stepWhile pc!=f08e      frame 1  line 106  cycle 0
F08A  lda #$00
F08C  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F08E
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 65 F0 C6 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 106 after the vertical sync, in the dark part at the left.

#### Step 17 of 26, `main.c` line 43: `TIA.grp0 = g_art[g_row];`

```text
> stepWhile pc!=f096      frame 1  line 106  cycle 11
F08E  ldy g_row
F091  lda g_art,y
F094  sta grp0
A=3C  X=00  Y=00  SP=FB  PC=F096
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 65 F0 C6 F0 16 F0
```

- **What:** Puts `g_art[g_row]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_art`: Picture of the sprite, one byte for each row. `g_row`: Row of the sprite that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `GRP0` gets `$3C`.
- **Picture:** The beam is in line 106 after the vertical sync, in the dark part at the left.

#### Step 18 of 26, `main.c` line 44: `Skip(7);`

```text
> stepWhile pc!=f063      frame 1  line 106  cycle 19
F096  lda #$07
F098  jsr Skip
A=07  X=00  Y=00  SP=F9  PC=F063
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*9A F0 C6 F0 16 F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `7`. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 106 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f09b` to go on.

#### Step 19 of 26, `main.c` line 41: `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {`

```text
> stepWhile pc!=f08a      frame 1  line 113  cycle 60
F09B  inc g_row
F09E  jmp $f083
F083  lda g_row
F086  cmp #$08
F088  beq $f0a1
A=01  X=00  Y=00  SP=FB  PC=F08A
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 9A F0 C6 F0 16 F0
```

- **What:** A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite.
- **RAM:** `g_row` at `$9A` was 0 and is now **1**.
- **Picture:** The beam is in line 113 after the vertical sync, at pixel 112.

The program runs through lines that you know. Type `stepWhile pc!=f0a1` to go on.

#### Step 20 of 26, `main.c` line 46: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0a5      frame 1  line 170  cycle 0
F0A1  lda #$00
F0A3  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F0A5
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 9A F0 C6 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 170 after the vertical sync, in the dark part at the left.

#### Step 21 of 26, `main.c` line 47: `TIA.grp0 = 0;`

```text
> stepWhile pc!=f0a7      frame 1  line 170  cycle 3
F0A5  sta grp0
A=00  X=00  Y=00  SP=FB  PC=F0A7
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 9A F0 C6 F0 16 F0
```

- **What:** Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `GRP0` gets `$00`.
- **Picture:** The beam is in line 170 after the vertical sync, in the dark part at the left.

#### Step 22 of 26, `main.c` line 48: `}`

```text
> stepWhile pc!=f0c7      frame 1  line 170  cycle 9
F0A7  rts
A=00  X=00  Y=00  SP=FD  PC=F0C7
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 9A F0 C6 F0 16 F0
```

- **What:** The end of the function `DrawSprite`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 170 after the vertical sync, in the dark part at the left.

#### Step 23 of 26, `main.c` line 64: `FrameEndPicture();`

```text
> stepWhile pc!=f042      frame 1  line 170  cycle 15
F0C7  jsr FrameEndPicture
A=00  X=00  Y=00  SP=FB  PC=F042
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 9A F0*C9 F0 16 F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 170 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0ca` to go on.

#### Step 24 of 26, `main.c` line 65: `FrameBeginOverscan();`

```text
> stepWhile pc!=f04e      frame 1  line 227  cycle 17
F0CA  jsr FrameBeginOverscan
A=02  X=00  Y=00  SP=FB  PC=F04E
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 44 F0*CC F0 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0cd` to go on.

#### Step 25 of 26, `main.c` line 66: `FrameWaitEnd();`

```text
> stepWhile pc!=f058      frame 1  line 228  cycle 18
F0CD  jsr FrameWaitEnd
A=24  X=00  Y=00  SP=FB  PC=F058
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 44 F0*CF F0 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0d0` to go on.

#### Step 26 of 26, `main.c` line 67: `}`

```text
> stepWhile pc!=f0b6      frame 1  line 258  cycle 44
F0D0  jmp $f0b6
A=80  X=00  Y=00  SP=FD  PC=F0B6
$80  F0 00 00 00 00 00 00 00   25 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   65 F0 44 F0 CF F0 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 64.

---

[Back to Week 18](WEEK18.md) | [All weeks](../README.md#syllabus)

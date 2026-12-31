# Week 54a: Every Line and Every Step in Stella

This is the second notebook of [Week 54](WEEK54.md), *Drawing a Room: The Playfield in Pure C*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 54 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK54-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_entry`, `$9B` `g_bands`, `$9C` `g_lines`, `$9D` `g_room`, `$9E` `g_room_first`.

## All the code, and every line explained

Here is the **complete** program: 382 lines, in the folder [`0x0036_room`](0x0036_room). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                                 | **What it is**                                              | **This week**                        |
| ---------------------------------------- | ----------------------------------------------------------- | ------------------------------------ |
| [`main.c`](0x0036_room/main.c)           | The main loop. Here the program begins                      | new or changed: `main`               |
| [`frame.c`](0x0036_room/frame.c)         | Vertical sync, vertical blank, overscan and the timer       | new or changed: `FrameBeginOverscan` |
| [`picture.c`](0x0036_room/picture.c)     | Draws the room in pure C                                    | new                                  |
| [`picture.h`](0x0036_room/picture.h)     | The names in `picture.c` that other files may use           | new                                  |
| [`room.c`](0x0036_room/room.c)           | The rooms, the walls and the way from room to room          | new                                  |
| [`room.h`](0x0036_room/room.h)           | The names in `room.c` that other files may use              | new                                  |
| [`room_data.c`](0x0036_room/room_data.c) | Tables with the walls of all rooms, made by `pack_rooms.py` | new                                  |
| [`room_data.h`](0x0036_room/room_data.h) | The names in `room_data.c` that other files may use         | new                                  |
| [`frame.h`](0x0036_room/frame.h)         | The names in `frame.c` that other files may use             | same as before                       |

#### File: [`main.c`](0x0036_room/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "picture.h"
#include "room.h"

/**
 * @brief Program entry point.
 */
void main(void) {
    RoomInit();
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        PictureDraw();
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
| 8 | `#include "picture.h"` | Brings in `picture.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 15 | `RoomInit();` | Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here. |
| 16 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 17 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 18 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 19 | `PictureDraw();` | Calls the function `PictureDraw`: Draws the walls of the current room. After that, the program goes on here. |
| 20 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 21 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 22 | `}` | The end of the loop, back to its beginning. |
| 23 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x0036_room/frame.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/**
 * Timer ticks for 36 vertical blank lines (36 * 76 / 64).
 *
 * The kernel uses up line 37 while it waits for the picture.
 */
#define VBLANK_TICKS 42
/**
 * Timer ticks for 30 overscan lines (30 * 76 / 64).
 *
 * One less than the exact 35, because the timer starts part way
 * into the first line. With 35 it can run out too late, which
 * adds a scanline and makes the picture roll.
 */
#define OVERSCAN_TICKS 34
/** Value that turns on vertical sync. */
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

void FrameBeginOverscan(void) {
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
| 15 | `#define VBLANK_TICKS 42` | From now on, `VBLANK_TICKS` means `42`. Timer ticks for 36 vertical blank lines (36 * 76 / 64). It needs no memory. |
| 23 | `#define OVERSCAN_TICKS 34` | From now on, `OVERSCAN_TICKS` means `34`. Timer ticks for 30 overscan lines (30 * 76 / 64). It needs no memory. |
| 25 | `#define SIGNAL_ON 0x02` | From now on, `SIGNAL_ON` means `0x02`. Value that turns on vertical sync. It needs no memory. |
| 27 | `#define TIMER_DONE 0x80` | From now on, `TIMER_DONE` means `0x80`. Timer flag bit that is set once time has run out. It needs no memory. |
| 32 | `static void WaitTimer(void) {` | The function `WaitTimer` begins here. Waits until the timer has run out. |
| 33 | `while (!(RIOT.timint & TIMER_DONE)) {` | Repeats the next part while `!(RIOT.timint & TIMER_DONE)` is true, so not 0. `RIOT.timint` has bit 7 on when the time is over. `TIMER_DONE` is `0x80`: Timer flag bit that is set once time has run out. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 34 | `}` | The end of the loop, back to its beginning. |
| 35 | `}` | The end of the function `WaitTimer`. |
| 37 | `void FrameBegin(void) {` | The function `FrameBegin` begins here. Sends vertical sync and starts vertical blank. |
| 39 | `TIA.wsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync. The comment above it says why: Same value twice, so sync starts early in the line. |
| 40 | `TIA.vsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync. |
| 41 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 42 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 43 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 44 | `TIA.vsync = 0;` | Puts `0` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. |
| 45 | `RIOT.tim64t = VBLANK_TICKS;` | Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `42`: Timer ticks for 36 vertical blank lines (36 * 76 / 64). |
| 46 | `}` | The end of the function `FrameBegin`. |
| 48 | `void FrameWaitVisible(void) {` | The function `FrameWaitVisible` begins here. Waits for the last line of vertical blank. |
| 49 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 50 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 51 | `}` | The end of the function `FrameWaitVisible`. |
| 53 | `void FrameBeginOverscan(void) {` | The function `FrameBeginOverscan` begins here. Starts the overscan timer after the picture. |
| 54 | `RIOT.tim64t = OVERSCAN_TICKS;` | Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `34`: Timer ticks for 30 overscan lines (30 * 76 / 64). |
| 55 | `}` | The end of the function `FrameBeginOverscan`. |
| 57 | `void FrameWaitEnd(void) {` | The function `FrameWaitEnd` begins here. Waits for the last line of overscan. |
| 58 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 59 | `}` | The end of the function `FrameWaitEnd`. |

#### File: [`picture.c`](0x0036_room/picture.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "picture.h"
#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Bands of a room. */
#define BANDS 12
/** Scanlines of a band. */
#define BAND_LINES 16
/** Value that makes the screen dark. */
#define BLANK_ON 0x02

/** Table entry of the band that is drawn. */
static unsigned char g_entry;
/** Bands that are left. */
static unsigned char g_bands;
/** Lines of the band that are left. */
static unsigned char g_lines;

/**
 * @brief Draws one band of the room.
 *
 * The stores come first, because the beam is fast.
 */
static void DrawBand(void) {
    TIA.wsync = 0;
    TIA.vblank = 0;
    TIA.pf0 = g_room_pf0[g_entry];
    TIA.pf1 = g_room_pf1[g_entry];
    TIA.pf2 = g_room_pf2[g_entry];
    for (g_lines = BAND_LINES - 1; g_lines; --g_lines)
        TIA.wsync = 0;
}

void PictureDraw(void) {
    g_entry = g_room_first;
    for (g_bands = BANDS; g_bands; --g_bands) {
        DrawBand();
        ++g_entry;
    }
    TIA.wsync = 0;
    TIA.vblank = BLANK_ON;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "picture.h"` | Brings in `picture.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 13 | `#define BANDS 12` | From now on, `BANDS` means `12`. Bands of a room. It needs no memory. |
| 15 | `#define BAND_LINES 16` | From now on, `BAND_LINES` means `16`. Scanlines of a band. It needs no memory. |
| 17 | `#define BLANK_ON 0x02` | From now on, `BLANK_ON` means `0x02`. Value that makes the screen dark. It needs no memory. |
| 20 | `static unsigned char g_entry;` | The variable `g_entry`: Table entry of the band that is drawn. It lies in the RAM. Only this file can use it. |
| 22 | `static unsigned char g_bands;` | The variable `g_bands`: Bands that are left. It lies in the RAM. Only this file can use it. |
| 24 | `static unsigned char g_lines;` | The variable `g_lines`: Lines of the band that are left. It lies in the RAM. Only this file can use it. |
| 31 | `static void DrawBand(void) {` | The function `DrawBand` begins here. Draws one band of the room. |
| 32 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 33 | `TIA.vblank = 0;` | Puts `0` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. |
| 34 | `TIA.pf0 = g_room_pf0[g_entry];` | Puts `g_room_pf0[g_entry]` into `TIA.pf0`. `TIA.pf0` holds the walls in columns 0 to 3. `g_room_pf0`: Walls in columns 0 to 3 of each band. `g_entry`: Table entry of the band that is drawn. |
| 35 | `TIA.pf1 = g_room_pf1[g_entry];` | Puts `g_room_pf1[g_entry]` into `TIA.pf1`. `TIA.pf1` holds the walls in columns 4 to 11. `g_room_pf1`: Walls in columns 4 to 11 of each band. `g_entry`: Table entry of the band that is drawn. |
| 36 | `TIA.pf2 = g_room_pf2[g_entry];` | Puts `g_room_pf2[g_entry]` into `TIA.pf2`. `TIA.pf2` holds the walls in columns 12 to 19. `g_room_pf2`: Walls in columns 12 to 19 of each band. `g_entry`: Table entry of the band that is drawn. |
| 37 | `for (g_lines = BAND_LINES - 1; g_lines; --g_lines)` | A loop. It begins with `g_lines = BAND_LINES - 1`. It goes on while `g_lines` is true, and does `--g_lines` after each round. `g_lines`: Lines of the band that are left. `BAND_LINES` is `16`: Scanlines of a band. |
| 38 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 39 | `}` | The end of the function `DrawBand`. |
| 41 | `void PictureDraw(void) {` | The function `PictureDraw` begins here. Draws the walls of the current room. |
| 42 | `g_entry = g_room_first;` | Puts `g_room_first` into `g_entry`. `g_entry`: Table entry of the band that is drawn. `g_room_first`: First table entry of the current room. |
| 43 | `for (g_bands = BANDS; g_bands; --g_bands) {` | A loop. It begins with `g_bands = BANDS`. It goes on while `g_bands` is true, and does `--g_bands` after each round. `g_bands`: Bands that are left. `BANDS` is `12`: Bands of a room. |
| 44 | `DrawBand();` | Calls the function `DrawBand`: Draws one band of the room. After that, the program goes on here. |
| 45 | `++g_entry;` | Adds 1 to `g_entry`. `g_entry`: Table entry of the band that is drawn. |
| 46 | `}` | The end of the loop, back to its beginning. |
| 47 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 48 | `TIA.vblank = BLANK_ON;` | Puts `BLANK_ON` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. `BLANK_ON` is `0x02`: Value that makes the screen dark. |
| 49 | `}` | The end of the function `PictureDraw`. |

#### File: [`picture.h`](0x0036_room/picture.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef PICTURE_H
#define PICTURE_H

/**
 * @brief Draws the walls of the current room.
 *
 * Call during the last vertical blank line.
 */
void PictureDraw(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef PICTURE_H` | Reads the rest of the file only if `PICTURE_H` is not known yet. So nothing is read twice. |
| 8 | `#define PICTURE_H` | Remembers that this file was read. From now on, `PICTURE_H` is known. |
| 15 | `void PictureDraw(void);` | Says that there is a function `PictureDraw`. Its code is in another file. Draws the walls of the current room. |
| 17 | `#endif` | The end of `#ifndef`. |

#### File: [`room.c`](0x0036_room/room.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Mirrored playfield, and a ball eight pixels wide. */
#define PLAYFIELD_MODE 0x31
/** Value that shows the ball, which walls off one side. */
#define BALL_ON 0x02

/** Number of the current room. */
unsigned char g_room;
/** First table entry of the current room. */
unsigned char g_room_first;

void RoomInit(void) {
    TIA.ctrlpf = PLAYFIELD_MODE;
    RoomEnter(ROOM_ROCKS);
}

void __fastcall__ RoomEnter(unsigned char room) {
    g_room = room;
    g_room_first = g_room_firsts[g_room];
    TIA.colubk = g_room_ground[g_room];
    TIA.colupf = g_room_walls[g_room];
    TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 12 | `#define PLAYFIELD_MODE 0x31` | From now on, `PLAYFIELD_MODE` means `0x31`. Mirrored playfield, and a ball eight pixels wide. It needs no memory. |
| 14 | `#define BALL_ON 0x02` | From now on, `BALL_ON` means `0x02`. Value that shows the ball, which walls off one side. It needs no memory. |
| 17 | `unsigned char g_room;` | The variable `g_room`: Number of the current room. It lies in the RAM. |
| 19 | `unsigned char g_room_first;` | The variable `g_room_first`: First table entry of the current room. It lies in the RAM. |
| 21 | `void RoomInit(void) {` | The function `RoomInit` begins here. Sets up the playfield and enters the first room. |
| 22 | `TIA.ctrlpf = PLAYFIELD_MODE;` | Puts `PLAYFIELD_MODE` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `PLAYFIELD_MODE` is `0x31`: Mirrored playfield, and a ball eight pixels wide. |
| 23 | `RoomEnter(ROOM_ROCKS);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room. |
| 24 | `}` | The end of the function `RoomInit`. |
| 26 | `void __fastcall__ RoomEnter(unsigned char room) {` | The function `RoomEnter` begins here. Enters a room and sets its colors. It gets the number `room`: Number of the room, such as ROOM_ROCKS. |
| 27 | `g_room = room;` | Puts `room` into `g_room`. `g_room`: Number of the current room. |
| 28 | `g_room_first = g_room_firsts[g_room];` | Puts `g_room_firsts[g_room]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room. |
| 29 | `TIA.colubk = g_room_ground[g_room];` | Puts `g_room_ground[g_room]` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_room_ground`: Ground color of each room. `g_room`: Number of the current room. |
| 30 | `TIA.colupf = g_room_walls[g_room];` | Puts `g_room_walls[g_room]` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room. |
| 31 | `TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;` | Puts `g_room_blocks[g_room] ? BALL_ON : 0` into `TIA.enabl`. `TIA.enabl` shows or hides the ball. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BALL_ON` is `0x02`: Value that shows the ball, which walls off one side. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 32 | `}` | The end of the function `RoomEnter`. |

#### File: [`room.h`](0x0036_room/room.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ROOM_H
#define ROOM_H

/** Number of the current room, such as ROOM_ROCKS. */
extern unsigned char g_room;
/** First table entry of the current room. */
extern unsigned char g_room_first;

/**
 * @brief Sets up the playfield and enters the first room.
 */
void RoomInit(void);

/**
 * @brief Enters a room and sets its colors.
 *
 * Call while the screen is blank, so the colors do not tear.
 *
 * @param room Number of the room, such as ROOM_ROCKS.
 */
void __fastcall__ RoomEnter(unsigned char room);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ROOM_H` | Reads the rest of the file only if `ROOM_H` is not known yet. So nothing is read twice. |
| 8 | `#define ROOM_H` | Remembers that this file was read. From now on, `ROOM_H` is known. |
| 11 | `extern unsigned char g_room;` | The variable `g_room`: Number of the current room, such as ROOM_ROCKS. It is made in another file. This line only says that it exists. |
| 13 | `extern unsigned char g_room_first;` | The variable `g_room_first`: First table entry of the current room. It is made in another file. This line only says that it exists. |
| 18 | `void RoomInit(void);` | Says that there is a function `RoomInit`. Its code is in another file. Sets up the playfield and enters the first room. |
| 27 | `void __fastcall__ RoomEnter(unsigned char room);` | Says that there is a function `RoomEnter`. Its code is in another file. Enters a room and sets its colors. It gets the number `room`: Number of the room, such as ROOM_ROCKS. |
| 29 | `#endif` | The end of `#ifndef`. |

#### File: [`room_data.c`](0x0036_room/room_data.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/* Made by pack_rooms.py from rooms.txt. Do not edit. */

#include "room_data.h"

/** Walls in columns 0 to 3 of each band. */
const unsigned char g_room_pf0[] = {
    0xF0, 0x30, 0x30, 0x30, 0x30, 0x00, 0x00, 0x30, 0x30, 0x30,
    0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00, 0x00, 0x30,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00,
    0x00, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x00, 0x00, 0x30, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30,
    0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30, 0x30,
    0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30,
    0x30, 0x00, 0x00, 0x30, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30, 0x30, 0xF0,
    0xF0, 0xF0};
/** Walls in columns 4 to 11 of each band. */
const unsigned char g_room_pf1[] = {
    0xFF, 0x00, 0x00, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30,
    0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,
    0xF0, 0xF0, 0xF0, 0xFF, 0xFF, 0xFF, 0x00, 0x0F, 0x0C, 0x0C,
    0x0C, 0x0C, 0x0F, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFC, 0xFC,
    0xFC, 0xFC, 0xFC, 0xF0, 0xF0, 0xC0, 0xC0, 0xFF, 0xFF, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,
    0xFF, 0xF0, 0xC0, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x03, 0xC0,
    0xF0, 0xFF, 0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F,
    0x30, 0x00, 0xC0, 0xFF, 0xFF, 0x00, 0x00, 0x3F, 0x30, 0x30,
    0x3F, 0x00, 0x00, 0xC0, 0xF0, 0xFF, 0xFF, 0x00, 0x00, 0x3C,
    0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30, 0x00, 0xFF, 0xFF, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,
    0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F, 0x30, 0x00,
    0xC0, 0xFF};
/** Walls in columns 12 to 19 of each band. */
const unsigned char g_room_pf2[] = {
    0x0F, 0x0C, 0x00, 0x00, 0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00,
    0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,
    0x30, 0x30, 0x00, 0x0F, 0xFF, 0xFF, 0x00, 0xFF, 0x00, 0x00,
    0x00, 0x00, 0x03, 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00, 0xF0,
    0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0F, 0x0F, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F,
    0x0F, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x03, 0xF0,
    0xFC, 0xFF, 0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00,
    0x00, 0x30, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x03, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x3F, 0x00, 0xFF, 0xFF, 0x0C, 0x00, 0x00,
    0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x0F, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0x00, 0xFF, 0x5F, 0x00, 0x00, 0x0F,
    0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00, 0x00, 0x30,
    0x00, 0xFF};
/** First wall table entry of each room. */
const unsigned char g_room_firsts[] =
    {0x00, 0x0C, 0x18, 0x24, 0x30, 0x3C, 0x48, 0x54};
/** Column of the wall that closes one side, or 0. */
const unsigned char g_room_blocks[] =
    {0x00, 0x99, 0x01, 0x00, 0x00, 0x01, 0x99, 0x00};
/** Ground color of each room. */
const unsigned char g_room_ground[] =
    {0xA0, 0x90, 0x20, 0x00, 0xB0, 0x00, 0x60, 0x80};
/** Wall color of each room. */
const unsigned char g_room_walls[] =
    {0x06, 0x24, 0x36, 0x0A, 0x08, 0x62, 0xC6, 0xF4};
/** Room above each room. */
const unsigned char g_room_up[] =
    {0x03, 0x00, 0x00, 0x00, 0x01, 0x04, 0x00, 0x06};
/** Room below each room. */
const unsigned char g_room_down[] =
    {0x00, 0x04, 0x00, 0x00, 0x05, 0x00, 0x07, 0x00};
/** Room to the left of each room. */
const unsigned char g_room_left[] =
    {0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x00};
/** Room to the right of each room. */
const unsigned char g_room_right[] =
    {0x01, 0x00, 0x00, 0x00, 0x00, 0x06, 0x00, 0x00};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 9 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `const unsigned char g_room_pf0[] = {` | The table `g_room_pf0`: Walls in columns 0 to 3 of each band. It never changes, so it lies in the ROM. |
| 13 | `0xF0, 0x30, 0x30, 0x30, 0x30, 0x00, 0x00, 0x30, 0x30, 0x30,` | This line has bands 0 to 9 of the Rocks. |
| 14 | `0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00, 0x00, 0x30,` | This line has bands 10 and 11 of the Rocks and bands 0 to 7 of the Pier. |
| 15 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00,` | This line has bands 8 to 11 of the Pier and bands 0 to 5 of the Boathouse. |
| 16 | `0x00, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 6 to 11 of the Boathouse and bands 0 to 3 of the Tower. |
| 17 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 4 to 11 of the Tower and bands 0 and 1 of the Sluice. |
| 18 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 2 to 11 of the Sluice. |
| 19 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x00, 0x00, 0x30, 0xF0, 0xF0,` | This line has bands 0 to 9 of the Cave. |
| 20 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30,` | This line has bands 10 and 11 of the Cave and bands 0 to 7 of the Grotto. |
| 21 | `0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30, 0x30,` | This line has bands 8 to 11 of the Grotto and bands 0 to 5 of the Wreck. |
| 22 | `0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30,` | This line has bands 6 to 11 of the Wreck and bands 0 to 3 of the Rocks with a shut door. |
| 23 | `0x30, 0x00, 0x00, 0x30, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0,` | This line has bands 4 to 11 of the Rocks with a shut door and bands 0 and 1 of the Sluice with a shut gate. |
| 24 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 2 to 11 of the Sluice with a shut gate. |
| 25 | `0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30, 0x30, 0xF0,` | This line has bands 0 to 9 of the Grotto with a shut lair. |
| 26 | `0xF0, 0xF0};` | This line has bands 10 and 11 of the Grotto with a shut lair. |
| 28 | `const unsigned char g_room_pf1[] = {` | The table `g_room_pf1`: Walls in columns 4 to 11 of each band. It never changes, so it lies in the ROM. |
| 29 | `0xFF, 0x00, 0x00, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30,` | This line has bands 0 to 9 of the Rocks. |
| 30 | `0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,` | This line has bands 10 and 11 of the Rocks and bands 0 to 7 of the Pier. |
| 31 | `0xF0, 0xF0, 0xF0, 0xFF, 0xFF, 0xFF, 0x00, 0x0F, 0x0C, 0x0C,` | This line has bands 8 to 11 of the Pier and bands 0 to 5 of the Boathouse. |
| 32 | `0x0C, 0x0C, 0x0F, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFC, 0xFC,` | This line has bands 6 to 11 of the Boathouse and bands 0 to 3 of the Tower. |
| 33 | `0xFC, 0xFC, 0xFC, 0xF0, 0xF0, 0xC0, 0xC0, 0xFF, 0xFF, 0x00,` | This line has bands 4 to 11 of the Tower and bands 0 and 1 of the Sluice. |
| 34 | `0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,` | This line has bands 2 to 11 of the Sluice. |
| 35 | `0xFF, 0xF0, 0xC0, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x03, 0xC0,` | This line has bands 0 to 9 of the Cave. |
| 36 | `0xF0, 0xFF, 0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F,` | This line has bands 10 and 11 of the Cave and bands 0 to 7 of the Grotto. |
| 37 | `0x30, 0x00, 0xC0, 0xFF, 0xFF, 0x00, 0x00, 0x3F, 0x30, 0x30,` | This line has bands 8 to 11 of the Grotto and bands 0 to 5 of the Wreck. |
| 38 | `0x3F, 0x00, 0x00, 0xC0, 0xF0, 0xFF, 0xFF, 0x00, 0x00, 0x3C,` | This line has bands 6 to 11 of the Wreck and bands 0 to 3 of the Rocks with a shut door. |
| 39 | `0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30, 0x00, 0xFF, 0xFF, 0x00,` | This line has bands 4 to 11 of the Rocks with a shut door and bands 0 and 1 of the Sluice with a shut gate. |
| 40 | `0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,` | This line has bands 2 to 11 of the Sluice with a shut gate. |
| 41 | `0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F, 0x30, 0x00,` | This line has bands 0 to 9 of the Grotto with a shut lair. |
| 42 | `0xC0, 0xFF};` | This line has bands 10 and 11 of the Grotto with a shut lair. |
| 44 | `const unsigned char g_room_pf2[] = {` | The table `g_room_pf2`: Walls in columns 12 to 19 of each band. It never changes, so it lies in the ROM. |
| 45 | `0x0F, 0x0C, 0x00, 0x00, 0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00,` | This line has bands 0 to 9 of the Rocks. |
| 46 | `0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,` | This line has bands 10 and 11 of the Rocks and bands 0 to 7 of the Pier. |
| 47 | `0x30, 0x30, 0x00, 0x0F, 0xFF, 0xFF, 0x00, 0xFF, 0x00, 0x00,` | This line has bands 8 to 11 of the Pier and bands 0 to 5 of the Boathouse. |
| 48 | `0x00, 0x00, 0x03, 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00, 0xF0,` | This line has bands 6 to 11 of the Boathouse and bands 0 to 3 of the Tower. |
| 49 | `0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0F, 0x0F, 0x00,` | This line has bands 4 to 11 of the Tower and bands 0 and 1 of the Sluice. |
| 50 | `0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F,` | This line has bands 2 to 11 of the Sluice. |
| 51 | `0x0F, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x03, 0xF0,` | This line has bands 0 to 9 of the Cave. |
| 52 | `0xFC, 0xFF, 0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00,` | This line has bands 10 and 11 of the Cave and bands 0 to 7 of the Grotto. |
| 53 | `0x00, 0x30, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x03, 0x00, 0x00,` | This line has bands 8 to 11 of the Grotto and bands 0 to 5 of the Wreck. |
| 54 | `0x00, 0x00, 0x00, 0x3F, 0x00, 0xFF, 0xFF, 0x0C, 0x00, 0x00,` | This line has bands 6 to 11 of the Wreck and bands 0 to 3 of the Rocks with a shut door. |
| 55 | `0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x0F, 0x00,` | This line has bands 4 to 11 of the Rocks with a shut door and bands 0 and 1 of the Sluice with a shut gate. |
| 56 | `0x00, 0x0F, 0x0F, 0x00, 0x00, 0xFF, 0x5F, 0x00, 0x00, 0x0F,` | This line has bands 2 to 11 of the Sluice with a shut gate. |
| 57 | `0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00, 0x00, 0x30,` | This line has bands 0 to 9 of the Grotto with a shut lair. |
| 58 | `0x00, 0xFF};` | This line has bands 10 and 11 of the Grotto with a shut lair. |
| 60 | `const unsigned char g_room_firsts[] =` | The table `g_room_firsts`: First wall table entry of each room. It never changes, so it lies in the ROM. |
| 61 | `{0x00, 0x0C, 0x18, 0x24, 0x30, 0x3C, 0x48, 0x54};` | The numbers in this line are for the Rocks: `0x00`, the Pier: `0x0C`, the Boathouse: `0x18`, the Tower: `0x24`, the Sluice: `0x30`, the Cave: `0x3C`, the Grotto: `0x48`, the Wreck: `0x54`. |
| 63 | `const unsigned char g_room_blocks[] =` | The table `g_room_blocks`: Column of the wall that closes one side, or 0. It never changes, so it lies in the ROM. |
| 64 | `{0x00, 0x99, 0x01, 0x00, 0x00, 0x01, 0x99, 0x00};` | The numbers in this line are for the Rocks: `0x00`, the Pier: `0x99`, the Boathouse: `0x01`, the Tower: `0x00`, the Sluice: `0x00`, the Cave: `0x01`, the Grotto: `0x99`, the Wreck: `0x00`. |
| 66 | `const unsigned char g_room_ground[] =` | The table `g_room_ground`: Ground color of each room. It never changes, so it lies in the ROM. |
| 67 | `{0xA0, 0x90, 0x20, 0x00, 0xB0, 0x00, 0x60, 0x80};` | The numbers in this line are for the Rocks: `0xA0`, the Pier: `0x90`, the Boathouse: `0x20`, the Tower: `0x00`, the Sluice: `0xB0`, the Cave: `0x00`, the Grotto: `0x60`, the Wreck: `0x80`. |
| 69 | `const unsigned char g_room_walls[] =` | The table `g_room_walls`: Wall color of each room. It never changes, so it lies in the ROM. |
| 70 | `{0x06, 0x24, 0x36, 0x0A, 0x08, 0x62, 0xC6, 0xF4};` | The numbers in this line are for the Rocks: `0x06`, the Pier: `0x24`, the Boathouse: `0x36`, the Tower: `0x0A`, the Sluice: `0x08`, the Cave: `0x62`, the Grotto: `0xC6`, the Wreck: `0xF4`. |
| 72 | `const unsigned char g_room_up[] =` | The table `g_room_up`: Room above each room. It never changes, so it lies in the ROM. |
| 73 | `{0x03, 0x00, 0x00, 0x00, 0x01, 0x04, 0x00, 0x06};` | The numbers in this line are for the Rocks: `0x03`, the Pier: `0x00`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x01`, the Cave: `0x04`, the Grotto: `0x00`, the Wreck: `0x06`. |
| 75 | `const unsigned char g_room_down[] =` | The table `g_room_down`: Room below each room. It never changes, so it lies in the ROM. |
| 76 | `{0x00, 0x04, 0x00, 0x00, 0x05, 0x00, 0x07, 0x00};` | The numbers in this line are for the Rocks: `0x00`, the Pier: `0x04`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x05`, the Cave: `0x00`, the Grotto: `0x07`, the Wreck: `0x00`. |
| 78 | `const unsigned char g_room_left[] =` | The table `g_room_left`: Room to the left of each room. It never changes, so it lies in the ROM. |
| 79 | `{0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x00};` | The numbers in this line are for the Rocks: `0x02`, the Pier: `0x00`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x00`, the Cave: `0x00`, the Grotto: `0x05`, the Wreck: `0x00`. |
| 81 | `const unsigned char g_room_right[] =` | The table `g_room_right`: Room to the right of each room. It never changes, so it lies in the ROM. |
| 82 | `{0x01, 0x00, 0x00, 0x00, 0x00, 0x06, 0x00, 0x00};` | The numbers in this line are for the Rocks: `0x01`, the Pier: `0x00`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x00`, the Cave: `0x06`, the Grotto: `0x00`, the Wreck: `0x00`. |

#### File: [`room_data.h`](0x0036_room/room_data.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/* Made by pack_rooms.py from rooms.txt. Do not edit. */

#ifndef ROOM_DATA_H
#define ROOM_DATA_H

/** Number of the Rocks room. */
#define ROOM_ROCKS 0
/** Number of the Pier room. */
#define ROOM_PIER 1
/** Number of the Boathouse room. */
#define ROOM_BOATHOUSE 2
/** Number of the Tower room. */
#define ROOM_TOWER 3
/** Number of the Sluice room. */
#define ROOM_SLUICE 4
/** Number of the Cave room. */
#define ROOM_CAVE 5
/** Number of the Grotto room. */
#define ROOM_GROTTO 6
/** Number of the Wreck room. */
#define ROOM_WRECK 7
/** First wall entry of Rocks, gate shut. */
#define FIRST_ROCKS_SHUT 96
/** First wall entry of Sluice, gate shut. */
#define FIRST_SLUICE_SHUT 108
/** First wall entry of Grotto, gate shut. */
#define FIRST_GROTTO_SHUT 120

/** Walls in columns 0 to 3 of each band. */
extern const unsigned char g_room_pf0[];
/** Walls in columns 4 to 11 of each band. */
extern const unsigned char g_room_pf1[];
/** Walls in columns 12 to 19 of each band. */
extern const unsigned char g_room_pf2[];
/** First wall table entry of each room. */
extern const unsigned char g_room_firsts[];
/** Column of the wall that closes one side, or 0. */
extern const unsigned char g_room_blocks[];
/** Ground color of each room. */
extern const unsigned char g_room_ground[];
/** Wall color of each room. */
extern const unsigned char g_room_walls[];
/** Room above each room. */
extern const unsigned char g_room_up[];
/** Room below each room. */
extern const unsigned char g_room_down[];
/** Room to the left of each room. */
extern const unsigned char g_room_left[];
/** Room to the right of each room. */
extern const unsigned char g_room_right[];

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 9 | `#ifndef ROOM_DATA_H` | Reads the rest of the file only if `ROOM_DATA_H` is not known yet. So nothing is read twice. |
| 10 | `#define ROOM_DATA_H` | Remembers that this file was read. From now on, `ROOM_DATA_H` is known. |
| 13 | `#define ROOM_ROCKS 0` | From now on, `ROOM_ROCKS` means `0`. Number of the Rocks room. It needs no memory. |
| 15 | `#define ROOM_PIER 1` | From now on, `ROOM_PIER` means `1`. Number of the Pier room. It needs no memory. |
| 17 | `#define ROOM_BOATHOUSE 2` | From now on, `ROOM_BOATHOUSE` means `2`. Number of the Boathouse room. It needs no memory. |
| 19 | `#define ROOM_TOWER 3` | From now on, `ROOM_TOWER` means `3`. Number of the Tower room. It needs no memory. |
| 21 | `#define ROOM_SLUICE 4` | From now on, `ROOM_SLUICE` means `4`. Number of the Sluice room. It needs no memory. |
| 23 | `#define ROOM_CAVE 5` | From now on, `ROOM_CAVE` means `5`. Number of the Cave room. It needs no memory. |
| 25 | `#define ROOM_GROTTO 6` | From now on, `ROOM_GROTTO` means `6`. Number of the Grotto room. It needs no memory. |
| 27 | `#define ROOM_WRECK 7` | From now on, `ROOM_WRECK` means `7`. Number of the Wreck room. It needs no memory. |
| 29 | `#define FIRST_ROCKS_SHUT 96` | From now on, `FIRST_ROCKS_SHUT` means `96`. First wall entry of Rocks, gate shut. It needs no memory. |
| 31 | `#define FIRST_SLUICE_SHUT 108` | From now on, `FIRST_SLUICE_SHUT` means `108`. First wall entry of Sluice, gate shut. It needs no memory. |
| 33 | `#define FIRST_GROTTO_SHUT 120` | From now on, `FIRST_GROTTO_SHUT` means `120`. First wall entry of Grotto, gate shut. It needs no memory. |
| 36 | `extern const unsigned char g_room_pf0[];` | The table `g_room_pf0`: Walls in columns 0 to 3 of each band. It is made in another file. This line only says that it exists. |
| 38 | `extern const unsigned char g_room_pf1[];` | The table `g_room_pf1`: Walls in columns 4 to 11 of each band. It is made in another file. This line only says that it exists. |
| 40 | `extern const unsigned char g_room_pf2[];` | The table `g_room_pf2`: Walls in columns 12 to 19 of each band. It is made in another file. This line only says that it exists. |
| 42 | `extern const unsigned char g_room_firsts[];` | The table `g_room_firsts`: First wall table entry of each room. It is made in another file. This line only says that it exists. |
| 44 | `extern const unsigned char g_room_blocks[];` | The table `g_room_blocks`: Column of the wall that closes one side, or 0. It is made in another file. This line only says that it exists. |
| 46 | `extern const unsigned char g_room_ground[];` | The table `g_room_ground`: Ground color of each room. It is made in another file. This line only says that it exists. |
| 48 | `extern const unsigned char g_room_walls[];` | The table `g_room_walls`: Wall color of each room. It is made in another file. This line only says that it exists. |
| 50 | `extern const unsigned char g_room_up[];` | The table `g_room_up`: Room above each room. It is made in another file. This line only says that it exists. |
| 52 | `extern const unsigned char g_room_down[];` | The table `g_room_down`: Room below each room. It is made in another file. This line only says that it exists. |
| 54 | `extern const unsigned char g_room_left[];` | The table `g_room_left`: Room to the left of each room. It is made in another file. This line only says that it exists. |
| 56 | `extern const unsigned char g_room_right[];` | The table `g_room_right`: Room to the right of each room. It is made in another file. This line only says that it exists. |
| 58 | `#endif` | The end of `#ifndef`. |

#### File: [`frame.h`](0x0036_room/frame.h)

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
| 26 | `void FrameBeginOverscan(void);` | Says that there is a function `FrameBeginOverscan`. Its code is in another file. Starts the overscan timer after the picture. |
| 31 | `void FrameWaitEnd(void);` | Says that there is a function `FrameWaitEnd`. Its code is in another file. Waits for the last line of overscan. |
| 33 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f049  main
```

### `main` in `main.c`

#### Step 1 of 35, `main.c` line 15: `RoomInit();`

```text
> stepWhile pc!=f0b4      frame 0  line 37  cycle 21
F049  jsr RoomInit
A=F0  X=00  Y=00  SP=FB  PC=F0B4
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*4B*F0 16 F0
```

- **What:** Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `RoomInit` in `room.c`

#### Step 2 of 35, `room.c` line 22: `TIA.ctrlpf = PLAYFIELD_MODE;`

```text
> stepWhile pc!=f0b8      frame 0  line 37  cycle 26
F0B4  lda #$31
F0B6  sta ctrlpf
A=31  X=00  Y=00  SP=FB  PC=F0B8
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4B F0 16 F0
```

- **What:** Puts `PLAYFIELD_MODE` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `PLAYFIELD_MODE` is `0x31`: Mirrored playfield, and a ball eight pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `CTRLPF` gets `$31`.
- **Picture:** There is no frame yet.

#### Step 3 of 35, `room.c` line 23: `RoomEnter(ROOM_ROCKS);`

```text
> stepWhile pc!=f0bd      frame 0  line 37  cycle 31
F0B8  lda #$00
F0BA  jmp RoomEnter
A=00  X=00  Y=00  SP=FB  PC=F0BD
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4B F0 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

### `RoomEnter` in `room.c`

#### Step 4 of 35, `room.c` line 26: `void __fastcall__ RoomEnter(unsigned char room) {`

```text
> stepWhile pc!=f0c0      frame 0  line 37  cycle 61
F0BD  jsr pusha
F127  ldy c_sp
F129  beq $f132
F12B  dec c_sp
F12D  ldy #$00
F12F  sta (c_sp),y
F131  rts
A=00  X=00  Y=00  SP=FB  PC=F0C0
$80 *EF 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*BF*F0 4B F0 16 F0
```

- **What:** The function `RoomEnter` begins here. Enters a room and sets its colors. It gets the number `room`: Number of the room, such as ROOM_ROCKS.
- **RAM:** `c_sp` at `$80` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 5 of 35, `room.c` line 27: `g_room = room;`

```text
> stepWhile pc!=f0c7      frame 0  line 37  cycle 72
F0C0  ldy #$00
F0C2  lda (c_sp),y
F0C4  sta g_room
A=00  X=00  Y=00  SP=FB  PC=F0C7
$80  EF 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0 4B F0 16 F0
```

- **What:** Puts `room` into `g_room`. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 6 of 35, `room.c` line 28: `g_room_first = g_room_firsts[g_room];`

```text
> stepWhile pc!=f0d0      frame 0  line 38  cycle 8
F0C7  ldy g_room
F0CA  lda g_room_firsts,y
F0CD  sta g_room_first
A=00  X=00  Y=00  SP=FB  PC=F0D0
$80  EF 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0 4B F0 16 F0
```

- **What:** Puts `g_room_firsts[g_room]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 35, `room.c` line 29: `TIA.colubk = g_room_ground[g_room];`

```text
> stepWhile pc!=f0d8      frame 0  line 38  cycle 19
F0D0  ldy g_room
F0D3  lda g_room_ground,y
F0D6  sta colubk
A=A0  X=00  Y=00  SP=FB  PC=F0D8
$80  EF 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0 4B F0 16 F0
```

- **What:** Puts `g_room_ground[g_room]` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_room_ground`: Ground color of each room. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$A0`.
- **Picture:** There is no frame yet.

#### Step 8 of 35, `room.c` line 30: `TIA.colupf = g_room_walls[g_room];`

```text
> stepWhile pc!=f0e0      frame 0  line 38  cycle 30
F0D8  ldy g_room
F0DB  lda g_room_walls,y
F0DE  sta colupf
A=06  X=00  Y=00  SP=FB  PC=F0E0
$80  EF 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0 4B F0 16 F0
```

- **What:** Puts `g_room_walls[g_room]` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUPF` gets `$06`.
- **Picture:** There is no frame yet.

#### Step 9 of 35, `room.c` line 31: `TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;`

```text
> stepWhile pc!=f0ec      frame 0  line 38  cycle 44
F0E0  ldy g_room
F0E3  lda g_room_blocks,y
F0E6  beq $f0ea
F0EA  sta enabl
A=00  X=00  Y=00  SP=FB  PC=F0EC
$80  EF 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0 4B F0 16 F0
```

- **What:** Puts `g_room_blocks[g_room] ? BALL_ON : 0` into `TIA.enabl`. `TIA.enabl` shows or hides the ball. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BALL_ON` is `0x02`: Value that shows the ball, which walls off one side.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `ENABL` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 10 of 35, `room.c` line 32: `}`

```text
> stepWhile pc!=f04c      frame 0  line 38  cycle 61
F0EC  jmp incsp1
F11C  inc c_sp
F11E  bne $f122
F122  rts
A=00  X=00  Y=00  SP=FD  PC=F04C
$80 *F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0 4B F0 16 F0
```

- **What:** The end of the function `RoomEnter`.
- **RAM:** `c_sp` at `$80` was 239 and is now **240**.
- **Picture:** There is no frame yet.

#### Step 11 of 35, `main.c` line 17: `FrameBegin();`

```text
> stepWhile pc!=f01a      frame 0  line 38  cycle 67
F04C  jsr FrameBegin
A=00  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0*4E F0 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f04f` to go on.

#### Step 12 of 35, `main.c` line 18: `FrameWaitVisible();`

```text
> stepWhile pc!=f030      frame 1  line 0  cycle 21
F04F  jsr FrameWaitVisible
A=2A  X=00  Y=00  SP=FB  PC=F030
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 BF F0*51 F0 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f052` to go on.

#### Step 13 of 35, `main.c` line 19: `PictureDraw();`

```text
> stepWhile pc!=f05e      frame 1  line 36  cycle 12
F052  jsr PictureDraw
A=00  X=00  Y=00  SP=FB  PC=F05E
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0*54 F0 16 F0
```

- **What:** Calls the function `PictureDraw`: Draws the walls of the current room. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

### `PictureDraw` in `picture.c`

#### Step 14 of 35, `picture.c` line 42: `g_entry = g_room_first;`

```text
> stepWhile pc!=f064      frame 1  line 36  cycle 20
F05E  lda g_room_first
F061  sta g_entry
A=00  X=00  Y=00  SP=FB  PC=F064
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 54 F0 16 F0
```

- **What:** Puts `g_room_first` into `g_entry`. `g_entry`: Table entry of the band that is drawn. `g_room_first`: First table entry of the current room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

#### Step 15 of 35, `picture.c` line 43: `for (g_bands = BANDS; g_bands; --g_bands) {`

```text
> stepWhile pc!=f06e      frame 1  line 36  cycle 32
F064  lda #$0c
F066  sta g_bands
F069  lda g_bands
F06C  beq $f07a
A=0C  X=00  Y=00  SP=FB  PC=F06E
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 F0 54 F0 16 F0
```

- **What:** A loop. It begins with `g_bands = BANDS`. It goes on while `g_bands` is true, and does `--g_bands` after each round. `g_bands`: Bands that are left. `BANDS` is `12`: Bands of a room.
- **RAM:** `g_bands` at `$9B` was 0 and is now **12**.
- **Picture:** The beam is in line 36 after the vertical sync, at pixel 28.

#### Step 16 of 35, `picture.c` line 44: `DrawBand();`

```text
> stepWhile pc!=f081      frame 1  line 36  cycle 38
F06E  jsr DrawBand
A=0C  X=00  Y=00  SP=F9  PC=F081
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*70 F0 54 F0 16 F0
```

- **What:** Calls the function `DrawBand`: Draws one band of the room. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 36 after the vertical sync, at pixel 46.

### `DrawBand` in `picture.c`

#### Step 17 of 35, `picture.c` line 32: `TIA.wsync = 0;`

```text
> stepWhile pc!=f085      frame 1  line 37  cycle 0
F081  lda #$00
F083  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F085
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 37 after the vertical sync, in the dark part at the left.

#### Step 18 of 35, `picture.c` line 33: `TIA.vblank = 0;`

```text
> stepWhile pc!=f087      frame 1  line 37  cycle 3
F085  sta vblank
A=00  X=00  Y=00  SP=F9  PC=F087
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `0` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VBLANK` gets `$00`.
- **Picture:** The beam is in line 37 after the vertical sync, in the dark part at the left.

#### Step 19 of 35, `picture.c` line 34: `TIA.pf0 = g_room_pf0[g_entry];`

```text
> stepWhile pc!=f08f      frame 1  line 37  cycle 14
F087  ldy g_entry
F08A  lda g_room_pf0,y
F08D  sta pf0
A=F0  X=00  Y=00  SP=F9  PC=F08F
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `g_room_pf0[g_entry]` into `TIA.pf0`. `TIA.pf0` holds the walls in columns 0 to 3. `g_room_pf0`: Walls in columns 0 to 3 of each band. `g_entry`: Table entry of the band that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF0` gets `$F0`.
- **Picture:** The beam is in line 37 after the vertical sync, in the dark part at the left.

#### Step 20 of 35, `picture.c` line 35: `TIA.pf1 = g_room_pf1[g_entry];`

```text
> stepWhile pc!=f097      frame 1  line 37  cycle 25
F08F  ldy g_entry
F092  lda g_room_pf1,y
F095  sta pf1
A=FF  X=00  Y=00  SP=F9  PC=F097
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `g_room_pf1[g_entry]` into `TIA.pf1`. `TIA.pf1` holds the walls in columns 4 to 11. `g_room_pf1`: Walls in columns 4 to 11 of each band. `g_entry`: Table entry of the band that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF1` gets `$FF`.
- **Picture:** The beam is in line 37 after the vertical sync, at pixel 7.

#### Step 21 of 35, `picture.c` line 36: `TIA.pf2 = g_room_pf2[g_entry];`

```text
> stepWhile pc!=f09f      frame 1  line 37  cycle 36
F097  ldy g_entry
F09A  lda g_room_pf2,y
F09D  sta pf2
A=0F  X=00  Y=00  SP=F9  PC=F09F
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `g_room_pf2[g_entry]` into `TIA.pf2`. `TIA.pf2` holds the walls in columns 12 to 19. `g_room_pf2`: Walls in columns 12 to 19 of each band. `g_entry`: Table entry of the band that is drawn.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `PF2` gets `$0F`.
- **Picture:** The beam is in line 37 after the vertical sync, at pixel 40.

#### Step 22 of 35, `picture.c` line 37: `for (g_lines = BAND_LINES - 1; g_lines; --g_lines)`

```text
> stepWhile pc!=f0a9      frame 1  line 37  cycle 48
F09F  lda #$0f
F0A1  sta g_lines
F0A4  lda g_lines
F0A7  beq $f0b3
A=0F  X=00  Y=00  SP=F9  PC=F0A9
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C*0F 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** A loop. It begins with `g_lines = BAND_LINES - 1`. It goes on while `g_lines` is true, and does `--g_lines` after each round. `g_lines`: Lines of the band that are left. `BAND_LINES` is `16`: Scanlines of a band.
- **RAM:** `g_lines` at `$9C` was 0 and is now **15**.
- **Picture:** The beam is in line 37 after the vertical sync, at pixel 76.

#### Step 23 of 35, `picture.c` line 38: `TIA.wsync = 0;`

```text
> stepWhile pc!=f0ad      frame 1  line 38  cycle 0
F0A9  lda #$00
F0AB  sta wsync
A=00  X=00  Y=00  SP=F9  PC=F0AD
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 0F 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 38 after the vertical sync, in the dark part at the left.

#### Step 24 of 35, `picture.c` line 37: `for (g_lines = BAND_LINES - 1; g_lines; --g_lines)`

```text
> stepWhile pc!=f0a9      frame 1  line 38  cycle 15
F0AD  dec g_lines
F0B0  jmp $f0a4
F0A4  lda g_lines
F0A7  beq $f0b3
A=0E  X=00  Y=00  SP=F9  PC=F0A9
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C*0E 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** A loop. It begins with `g_lines = BAND_LINES - 1`. It goes on while `g_lines` is true, and does `--g_lines` after each round. `g_lines`: Lines of the band that are left. `BAND_LINES` is `16`: Scanlines of a band.
- **RAM:** `g_lines` at `$9C` was 15 and is now **14**.
- **Picture:** The beam is in line 38 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0b3` to go on.

#### Step 25 of 35, `picture.c` line 39: `}`

```text
> stepWhile pc!=f071      frame 1  line 52  cycle 22
F0B3  rts
A=00  X=00  Y=00  SP=FB  PC=F071
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** The end of the function `DrawBand`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 52 after the vertical sync, in the dark part at the left.

#### Step 26 of 35, `picture.c` line 45: `++g_entry;`

```text
> stepWhile pc!=f074      frame 1  line 52  cycle 28
F071  inc g_entry
A=00  X=00  Y=00  SP=FB  PC=F074
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 0C 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Adds 1 to `g_entry`. `g_entry`: Table entry of the band that is drawn.
- **RAM:** `g_entry` at `$9A` was 0 and is now **1**.
- **Picture:** The beam is in line 52 after the vertical sync, at pixel 16.

#### Step 27 of 35, `picture.c` line 43: `for (g_bands = BANDS; g_bands; --g_bands) {`

```text
> stepWhile pc!=f06e      frame 1  line 52  cycle 43
F074  dec g_bands
F077  jmp $f069
F069  lda g_bands
F06C  beq $f07a
A=0B  X=00  Y=00  SP=FB  PC=F06E
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01*0B 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** A loop. It begins with `g_bands = BANDS`. It goes on while `g_bands` is true, and does `--g_bands` after each round. `g_bands`: Bands that are left. `BANDS` is `12`: Bands of a room.
- **RAM:** `g_bands` at `$9B` was 12 and is now **11**.
- **Picture:** The beam is in line 52 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f07a` to go on.

#### Step 28 of 35, `picture.c` line 47: `TIA.wsync = 0;`

```text
> stepWhile pc!=f07c      frame 1  line 229  cycle 0
F07A  sta wsync
A=00  X=00  Y=0B  SP=FB  PC=F07C
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 29 of 35, `picture.c` line 48: `TIA.vblank = BLANK_ON;`

```text
> stepWhile pc!=f080      frame 1  line 229  cycle 5
F07C  lda #$02
F07E  sta vblank
A=02  X=00  Y=0B  SP=FB  PC=F080
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** Puts `BLANK_ON` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. `BLANK_ON` is `0x02`: Value that makes the screen dark.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VBLANK` gets `$02`.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 30 of 35, `picture.c` line 49: `}`

```text
> stepWhile pc!=f055      frame 1  line 229  cycle 11
F080  rts
A=02  X=00  Y=0B  SP=FD  PC=F055
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 54 F0 16 F0
```

- **What:** The end of the function `PictureDraw`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 31 of 35, `main.c` line 20: `FrameBeginOverscan();`

```text
> stepWhile pc!=f038      frame 1  line 229  cycle 17
F055  jsr FrameBeginOverscan
A=02  X=00  Y=0B  SP=FB  PC=F038
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0*57 F0 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

### `FrameBeginOverscan` in `frame.c`

#### Step 32 of 35, `frame.c` line 54: `RIOT.tim64t = OVERSCAN_TICKS;`

```text
> stepWhile pc!=f03d      frame 1  line 229  cycle 23
F038  lda #$22
F03A  sta $0296
A=22  X=00  Y=0B  SP=FB  PC=F03D
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 57 F0 16 F0
```

- **What:** Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `34`: Timer ticks for 30 overscan lines (30 * 76 / 64).
- **RAM:** Nothing in the RAM changes.
- **Chips:** `TIM64T` gets `$22`.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 1.

#### Step 33 of 35, `frame.c` line 55: `}`

```text
> stepWhile pc!=f058      frame 1  line 229  cycle 29
F03D  rts
A=22  X=00  Y=0B  SP=FD  PC=F058
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 57 F0 16 F0
```

- **What:** The end of the function `FrameBeginOverscan`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 19.

#### Step 34 of 35, `main.c` line 21: `FrameWaitEnd();`

```text
> stepWhile pc!=f03e      frame 1  line 229  cycle 35
F058  jsr FrameWaitEnd
A=22  X=00  Y=0B  SP=FB  PC=F03E
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0*5A F0 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 37.

The program runs through lines that you know. Type `stepWhile pc!=f05b` to go on.

#### Step 35 of 35, `main.c` line 22: `}`

```text
> stepWhile pc!=f04c      frame 1  line 258  cycle 11
F05B  jmp $f04c
A=80  X=00  Y=0B  SP=FD  PC=F04C
$80  F0 00 00 00 00 00 00 00   05 F3 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 70 F0 5A F0 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, in the dark part at the left.

---

[Back to Week 54](WEEK54.md) | [All weeks](../README.md#syllabus)

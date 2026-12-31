# Week 19: To the Right Column: Placing a Sprite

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

- Explain why a sprite is placed with time
- Say what the rough and the fine move are
- Call a function that is written in assembly
- Move a sprite across the screen

This week belongs to **Chapter 19: To the right column** of the [FREE book, Part 2: Drawing on a TV](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 18

Last week was about *A Picture That Can Move: Your First Sprite*. You should be able to explain these sentences in your own words:

- A sprite is 8 pixels wide. One byte is one row.
- The TIA has two of them, and calls them players.
- You draw a sprite row by row, while the beam goes down.
- After the last row, clear the sprite.
- There is no register for the column.

---

| ![Stella](img/WEEK19-FIG01.png) | ![Stella](img/WEEK19-FIG02.png) |
| :---: | :---: |
| *The face starts at the left.* | *One pixel further in each frame.* |

| ![Stella](img/WEEK19-FIG03.png) |
| :---: |
| *Almost at the right edge. Then it begins again.* |

You want to put a hero to column 80. But the TIA has no such register. This week you learn how to do it, and your sprite starts to walk.

---

## Part 1: Say "here"

`RESP0` means: the sprite is _here_, where the beam is now. So you must wait until the beam is at the right column, and then say it. It is like a person who paints a line on a wall from a moving train. The train does not stop.

While the 6507 does one cycle, the beam moves 3 pixels. The smallest loop takes 5 cycles for a round. That is 15 pixels. So with a loop alone, the sprite could only stand at every 15th column.

---

## Part 2: Rough and fine

For the rest there is a second register. `HMP0` holds a **fine move**, from 8 pixels to the right up to 7 to the left. When you write to `HMOVE`, all fine moves happen at once.

So we need to divide the column by 15. The number of the rounds is the rough place, and the rest is the fine move. And here comes a beautiful idea: the loop that **divides** is the same loop that **waits**. It takes away 15 in each round, and each round takes just as long as the beam needs for 15 pixels.

C is too slow and not exact enough for this. We need to know every single cycle. So this is your first piece of assembly. You do not have to be able to write it. Read it once, slowly, and then use it as a tool: `PlaceFirst(80);`

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0013_place`](0x0013_place)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK19/
|   +-- 0x0013_place/
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- main.c
|   |   +-- place.h
|   |   +-- place.s
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK19.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - To the right column

### Step 1: Review the Source Code

Here is the **complete** program: 290 lines, in the folder [`0x0013_place`](0x0013_place). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                          | **What it is**                                        | **This week**                                               |
| --------------------------------- | ----------------------------------------------------- | ----------------------------------------------------------- |
| [`main.c`](0x0013_place/main.c)   | The main loop. Here the program begins                | new or changed: `DrawSprite`, `DrawPicture`, `Move`, `main` |
| [`place.h`](0x0013_place/place.h) | The names in `place.s` that other files may use       | new                                                         |
| [`place.s`](0x0013_place/place.s) | Places a sprite, in assembly                          | new                                                         |
| [`frame.c`](0x0013_place/frame.c) | Vertical sync, vertical blank, overscan and the timer | same as before                                              |
| [`frame.h`](0x0013_place/frame.h) | The names in `frame.c` that other files may use       | same as before                                              |

#### File: [`main.c`](0x0013_place/main.c)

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
/** Scanlines above the sprite. */
#define LINES_ABOVE 90
/** Color of the sprite, yellow. */
#define COLOR_SPRITE 0x1E
/** Farthest right column of the sprite. */
#define EDGE_RIGHT 152

/** Column of the sprite. */
static unsigned char g_x;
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
    Skip(LINES_ABOVE);
    DrawSprite();
    FrameEndPicture();
}

/**
 * @brief Moves the sprite one pixel, and back to the left at the
 *        end.
 */
static void Move(void) {
    ++g_x;
    if (g_x > EDGE_RIGHT)
        g_x = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_SPRITE;
    for (;;) {
        FrameBegin();
        PlaceFirst(g_x);
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        Move();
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
| 14 | `#define LINES_ABOVE 90` | From now on, `LINES_ABOVE` means `90`. Scanlines above the sprite. It needs no memory. |
| 16 | `#define COLOR_SPRITE 0x1E` | From now on, `COLOR_SPRITE` means `0x1E`. Color of the sprite, yellow. It needs no memory. |
| 18 | `#define EDGE_RIGHT 152` | From now on, `EDGE_RIGHT` means `152`. Farthest right column of the sprite. It needs no memory. |
| 21 | `static unsigned char g_x;` | The variable `g_x`: Column of the sprite. It lies in the RAM. Only this file can use it. |
| 23 | `static unsigned char g_row;` | The variable `g_row`: Row of the sprite that is drawn. It lies in the RAM. Only this file can use it. |
| 26 | `static const unsigned char g_art[SPRITE_ROWS] = {` | The table `g_art`: Picture of the sprite, one byte for each row. It never changes, so it lies in the ROM. Only this file can use it. |
| 27 | `0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C};` | This line has rows 0 to 7 of the sprite. As a picture: `..####..`, `.######.`, `##.##.##`, `########`, `########`, `##.##.##`, `.##..##.`, `..####..`. |
| 33 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 34 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 35 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 36 | `--lines;` | Takes 1 away from `lines`. |
| 37 | `}` | The end of the loop, back to its beginning. |
| 38 | `}` | The end of the function `Skip`. |
| 43 | `static void DrawSprite(void) {` | The function `DrawSprite` begins here. Draws the sprite, two scanlines for each row. |
| 44 | `for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {` | A loop. It begins with `g_row = 0`. It goes on while `g_row != SPRITE_ROWS` is true, and does `++g_row` after each round. `g_row`: Row of the sprite that is drawn. `SPRITE_ROWS` is `8`: Rows of the sprite. `!=` asks if both sides are different. |
| 45 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 46 | `TIA.grp0 = g_art[g_row];` | Puts `g_art[g_row]` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. `g_art`: Picture of the sprite, one byte for each row. `g_row`: Row of the sprite that is drawn. |
| 47 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 48 | `}` | The end of the loop, back to its beginning. |
| 49 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 50 | `TIA.grp0 = 0;` | Puts `0` into `TIA.grp0`. `TIA.grp0` holds the picture of the first sprite, 8 dots for this line. |
| 51 | `}` | The end of the function `DrawSprite`. |
| 56 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 57 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 58 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the sprite. |
| 59 | `DrawSprite();` | Calls the function `DrawSprite`: Draws the sprite, two scanlines for each row. After that, the program goes on here. |
| 60 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 61 | `}` | The end of the function `DrawPicture`. |
| 67 | `static void Move(void) {` | The function `Move` begins here. Moves the sprite one pixel, and back to the left at the end. |
| 68 | `++g_x;` | Adds 1 to `g_x`. `g_x`: Column of the sprite. |
| 69 | `if (g_x > EDGE_RIGHT)` | Is `g_x > EDGE_RIGHT` true? Then the next part runs. `g_x`: Column of the sprite. `EDGE_RIGHT` is `152`: Farthest right column of the sprite. |
| 70 | `g_x = 0;` | Puts `0` into `g_x`. `g_x`: Column of the sprite. |
| 71 | `}` | The end of the function `Move`. |
| 76 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 77 | `TIA.colup0 = COLOR_SPRITE;` | Puts `COLOR_SPRITE` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_SPRITE` is `0x1E`: Color of the sprite, yellow. |
| 78 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 79 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 80 | `PlaceFirst(g_x);` | Calls the function `PlaceFirst`: Moves the first sprite to a column. It gets `g_x`. After that, the program goes on here. `g_x`: Column of the sprite. |
| 81 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 82 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 83 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 84 | `Move();` | Calls the function `Move`: Moves the sprite one pixel, and back to the left at the end. After that, the program goes on here. |
| 85 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 86 | `}` | The end of the loop, back to its beginning. |
| 87 | `}` | The end of the function `main`. |

#### File: [`place.h`](0x0013_place/place.h)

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

#### File: [`place.s`](0x0013_place/place.s)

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

#### File: [`frame.c`](0x0013_place/frame.c)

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

#### File: [`frame.h`](0x0013_place/frame.h)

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

The function takes three lines of the TV. So we call it in the vertical blank, where nobody sees it.

`Move` adds 1 to the column in each frame. 60 pixels in a second! At column 152 the sprite touches the right edge, because the line has 160 pixels, and the sprite is 8 wide. Then it starts again at 0.

You have seen this pattern now: **change a number while the screen is dark, and then draw again.** All movement in all games is this.

### Step 3: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 19 -Run
```

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK19\0x0013_place
PS> .\build.ps1 -Run
```

### Step 4: Look inside

Start it with `-Step`, and type `frame #10` a few times. Each time `g_x` grows by 10, and the face makes a jump.

### Step 5: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 19 -Step
```

![The debugger](img/WEEK19-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK19a.md](WEEK19a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 6: Make a Mistake, and Look What Happens

Write 250 in place of 152 for `EDGE_RIGHT`.

### What happened

The sprite leaves the screen at the right, and comes back at the left. That still looks nice. But for the numbers above 159 there is no column. The loop in `PlaceSprite` takes too long, and the beam is already in the next line. So the sprite lands somewhere else. No message tells you, because it all happens in the dark part, and the timer hides the lost line. The function promises to work for 0 to 152. If you give it something else, it promises nothing.

---

## Part 6: Hacking the Cartridge

### Step 7: Change the Finished Cartridge

The face walks one pixel in each frame, because of the step `EE`, `inc`. Turn it into `CE`, `dec`. The face walks backwards:

The address is `$F0D5`. In the cartridge this is byte `0x0D5`.

```text
before
$F0D5  EE 9B 00  inc $009b

after
$F0D5  CE 9B 00  dec $009b
```

```powershell
PS> .\book\build_chapter.ps1 19 -At 0x0D5 -Old "EE" -New "CE" -Run
```

At column 0 it jumps to 255, and that is more than 152, so it goes to 0. Now it stands still in the corner forever. A hack often breaks something else!

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: How long?

How many seconds does the face need from the left edge to the right one?

### Exercise 2: There and back

Let the face turn around at both edges. You need one more variable: the direction.

### Exercise 3: In your head

Column 80 is to be reached. How many rounds of 15 pixels are that, and how much is left?

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How many pixels does the beam move in one cycle?
2. What does `HMOVE` do?
3. Why is `PlaceSprite` not written in C?
4. Why is the largest column 152 and not 159?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 19 -Answer bounce -Run
```

### File: [`answers/bounce.c`](0x0013_place/answers/bounce.c)

```c
/* FILE: main.c */
/** Direction of the sprite: 0 is right, 1 is left. */
static unsigned char g_is_left;
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `static unsigned char g_is_left;` | The variable `g_is_left`: Direction of the sprite: 0 is right, 1 is left. It lies in the RAM. Only this file can use it. |

```c
/**
 * @brief Moves the sprite one pixel, and turns around at both
 *        edges.
 */
static void Move(void) {
    if (g_is_left)
        --g_x;
    else
        ++g_x;
    if (g_x == EDGE_RIGHT)
        g_is_left = 1;
    if (!g_x)
        g_is_left = 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 9 | `static void Move(void) {` | The function `Move` begins here. Moves the sprite one pixel, and turns around at both edges. |
| 10 | `if (g_is_left)` | Is `g_is_left` true? Then the next part runs. `g_is_left`: Direction of the sprite: 0 is right, 1 is left. |
| 11 | `--g_x;` | Takes 1 away from `g_x`. `g_x`: Column of the sprite. |
| 12 | `else` | If not, the next part runs. |
| 13 | `++g_x;` | Adds 1 to `g_x`. `g_x`: Column of the sprite. |
| 14 | `if (g_x == EDGE_RIGHT)` | Is `g_x == EDGE_RIGHT` true? Then the next part runs. `g_x`: Column of the sprite. `EDGE_RIGHT` is `152`: Farthest right column of the sprite. `==` asks if both sides are the same. |
| 15 | `g_is_left = 1;` | Puts `1` into `g_is_left`. `g_is_left`: Direction of the sprite: 0 is right, 1 is left. |
| 16 | `if (!g_x)` | Is `!g_x` true? Then the next part runs. `g_x`: Column of the sprite. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 17 | `g_is_left = 0;` | Puts `0` into `g_is_left`. `g_is_left`: Direction of the sprite: 0 is right, 1 is left. |
| 18 | `}` | The end of the function `Move`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Explain why a sprite is placed with time
2. Say what the rough and the fine move are
3. Call a function that is written in assembly
4. Move a sprite across the screen

---

## Key Takeaways

1. A sprite is placed with time: say _here_ when the beam is there.
2. One cycle is 3 pixels.
3. A loop finds the rough place, and `HMOVE` does the rest.
4. C can call a function that is written in assembly.
5. To move something, change its number once in each frame.

---

## Additional Resources

- [Slides of this week](WEEK19-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK19a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 18](../WEEK18/WEEK18.md) | [All weeks](../README.md#syllabus) | [Week 20](../WEEK20/WEEK20.md)

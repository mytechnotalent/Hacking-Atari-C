# Week 28a: Every Line and Every Step in Stella

This is the second notebook of [Week 28](WEEK28.md), *Star Catch 1: The Title and the End of the Game*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 28 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK28-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$8E` `g_decimal`, `$AA` `g_time`, `$AB` `g_random`, `$AC` `g_score`, `$AE` `g_best`, `$B0` `g_lives`, `$B1` `g_level`, `$B2` `g_ready`, `$B3` `g_screen`, `$B7` `g_left`, `$B8` `g_pitch`, `$B9` `g_slide`, `$BA` `g_note`, `$BB` `g_note_left`, `$BC` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 1058 lines, in the folder [`0x001c_title`](0x001c_title). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                              | **What it is**                                        | **This week**                            |
| ------------------------------------- | ----------------------------------------------------- | ---------------------------------------- |
| [`main.c`](0x001c_title/main.c)       | The main loop. Here the program begins                | new or changed: `main`                   |
| [`font.s`](0x001c_title/font.s)       | The pictures of the letters and digits                | new or changed: some lines               |
| [`score.c`](0x001c_title/score.c)     | The score and the lives                               | new or changed: `ScoreInit`, `ScoreKeep` |
| [`score.h`](0x001c_title/score.h)     | The names in `score.c` that other files may use       | new or changed: some lines               |
| [`screen.c`](0x001c_title/screen.c)   | The title and the end                                 | new                                      |
| [`screen.h`](0x001c_title/screen.h)   | The names in `screen.c` that other files may use      | new                                      |
| [`text.c`](0x001c_title/text.c)       | Words on the screen                                   | new or changed: some lines               |
| [`text.h`](0x001c_title/text.h)       | The names in `text.c` that other files may use        | new or changed: some lines               |
| [`banner.h`](0x001c_title/banner.h)   | The names in `banner.s` that other files may use      | same as before                           |
| [`banner.s`](0x001c_title/banner.s)   | Draws a line of text or the score, in assembly        | same as before                           |
| [`decimal.h`](0x001c_title/decimal.h) | The names in `decimal.s` that other files may use     | same as before                           |
| [`decimal.s`](0x001c_title/decimal.s) | Adds decimal numbers, in assembly                     | same as before                           |
| [`frame.c`](0x001c_title/frame.c)     | Vertical sync, vertical blank, overscan and the timer | same as before                           |
| [`frame.h`](0x001c_title/frame.h)     | The names in `frame.c` that other files may use       | same as before                           |
| [`place.s`](0x001c_title/place.s)     | Places a sprite, in assembly                          | same as before                           |
| [`random.c`](0x001c_title/random.c)   | Random numbers                                        | same as before                           |
| [`random.h`](0x001c_title/random.h)   | The names in `random.c` that other files may use      | same as before                           |
| [`sound.c`](0x001c_title/sound.c)     | Sound effects and the song                            | same as before                           |
| [`sound.h`](0x001c_title/sound.h)     | The names in `sound.c` that other files may use       | same as before                           |

#### File: [`main.c`](0x001c_title/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "screen.h"

/**
 * @brief Program entry point.
 */
void main(void) {
    FrameBeginOverscan();
    for (;;) {
        ScreenShow(SCREEN_TITLE);
        ScreenShow(SCREEN_OVER);
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 14 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 15 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 16 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 17 | `ScreenShow(SCREEN_OVER);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_OVER`. After that, the program goes on here. `SCREEN_OVER` is `1`: The end of a game. |
| 18 | `}` | The end of the loop, back to its beginning. |
| 19 | `}` | The end of the function `main`. |

#### File: [`font.s`](0x001c_title/font.s)

```nasm
;
; FILE: font.s
;
; DESCRIPTION:
; Font Data. Holds the pictures of all signs that the text can show.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .export   _g_font                                             ; pictures of all signs

;
; Initialize the STARTUP segment. This segment comes first in the ROM, so
; the table begins on a page. A table that crosses a page would make the
; text too slow.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; Letters of eight rows each. The bottom row comes first.
;
_g_font:
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; 0
  .byte     $3C, $18, $18, $18, $18, $18, $38, $18              ; 1
  .byte     $7E, $60, $30, $18, $0C, $06, $66, $3C              ; 2
  .byte     $3C, $66, $06, $06, $1C, $06, $66, $3C              ; 3
  .byte     $0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C              ; 4
  .byte     $3C, $66, $06, $06, $7C, $60, $60, $7E              ; 5
  .byte     $3C, $66, $66, $66, $7C, $60, $60, $3C              ; 6
  .byte     $30, $30, $18, $18, $0C, $0C, $06, $7E              ; 7
  .byte     $3C, $66, $66, $66, $3C, $66, $66, $3C              ; 8
  .byte     $38, $0C, $06, $3E, $66, $66, $66, $3C              ; 9
  .byte     $00, $00, $00, $00, $00, $00, $00, $00              ; space
  .byte     $18, $3C, $3C, $99, $7E, $18, $3C, $66              ; catcher
  .byte     $3C, $66, $06, $06, $3C, $60, $66, $3C              ; S
  .byte     $18, $18, $18, $18, $18, $18, $18, $7E              ; T
  .byte     $66, $66, $66, $7E, $66, $66, $3C, $18              ; A
  .byte     $66, $66, $6C, $78, $7C, $66, $66, $7C              ; R
  .byte     $3C, $66, $60, $60, $60, $60, $66, $3C              ; C
  .byte     $66, $66, $66, $66, $7E, $66, $66, $66              ; H
  .byte     $60, $60, $60, $60, $7C, $60, $60, $7E              ; F
  .byte     $3C, $18, $18, $18, $18, $18, $18, $3C              ; I
  .byte     $7E, $60, $60, $60, $7C, $60, $60, $7E              ; E
  .byte     $3C, $66, $66, $6E, $60, $60, $66, $3C              ; G
  .byte     $63, $63, $63, $63, $6B, $7F, $77, $63              ; M
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; O
  .byte     $18, $3C, $3C, $66, $66, $66, $66, $66              ; V
  .byte     $7E, $60, $60, $60, $60, $60, $60, $60              ; L
  .assert   <_g_font = 0, lderror, "font is not on a page"      ; stop if the table is not on a page
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.export _g_font` | Lets the other files use: `g_font`. The compiler puts `_` in front of every name of C. `g_font`: Pictures of all signs. |
| 19 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 24 | `_g_font:` | `g_font` is the name of this place in the memory. Pictures of all signs. |
| 25 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: 0. The bottom row comes first. |
| 26 | `.byte $3C, $18, $18, $18, $18, $18, $38, $18` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $38, $18`. This is the picture of the sign: 1. The bottom row comes first. |
| 27 | `.byte $7E, $60, $30, $18, $0C, $06, $66, $3C` | These numbers go straight into the ROM: `$7E, $60, $30, $18, $0C, $06, $66, $3C`. This is the picture of the sign: 2. The bottom row comes first. |
| 28 | `.byte $3C, $66, $06, $06, $1C, $06, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $1C, $06, $66, $3C`. This is the picture of the sign: 3. The bottom row comes first. |
| 29 | `.byte $0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C` | These numbers go straight into the ROM: `$0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C`. This is the picture of the sign: 4. The bottom row comes first. |
| 30 | `.byte $3C, $66, $06, $06, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $7C, $60, $60, $7E`. This is the picture of the sign: 5. The bottom row comes first. |
| 31 | `.byte $3C, $66, $66, $66, $7C, $60, $60, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $7C, $60, $60, $3C`. This is the picture of the sign: 6. The bottom row comes first. |
| 32 | `.byte $30, $30, $18, $18, $0C, $0C, $06, $7E` | These numbers go straight into the ROM: `$30, $30, $18, $18, $0C, $0C, $06, $7E`. This is the picture of the sign: 7. The bottom row comes first. |
| 33 | `.byte $3C, $66, $66, $66, $3C, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $3C, $66, $66, $3C`. This is the picture of the sign: 8. The bottom row comes first. |
| 34 | `.byte $38, $0C, $06, $3E, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$38, $0C, $06, $3E, $66, $66, $66, $3C`. This is the picture of the sign: 9. The bottom row comes first. |
| 35 | `.byte $00, $00, $00, $00, $00, $00, $00, $00` | These numbers go straight into the ROM: `$00, $00, $00, $00, $00, $00, $00, $00`. This is the picture of the sign: space. The bottom row comes first. |
| 36 | `.byte $18, $3C, $3C, $99, $7E, $18, $3C, $66` | These numbers go straight into the ROM: `$18, $3C, $3C, $99, $7E, $18, $3C, $66`. This is the picture of the sign: catcher. The bottom row comes first. |
| 37 | `.byte $3C, $66, $06, $06, $3C, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $3C, $60, $66, $3C`. This is the picture of the sign: S. The bottom row comes first. |
| 38 | `.byte $18, $18, $18, $18, $18, $18, $18, $7E` | These numbers go straight into the ROM: `$18, $18, $18, $18, $18, $18, $18, $7E`. This is the picture of the sign: T. The bottom row comes first. |
| 39 | `.byte $66, $66, $66, $7E, $66, $66, $3C, $18` | These numbers go straight into the ROM: `$66, $66, $66, $7E, $66, $66, $3C, $18`. This is the picture of the sign: A. The bottom row comes first. |
| 40 | `.byte $66, $66, $6C, $78, $7C, $66, $66, $7C` | These numbers go straight into the ROM: `$66, $66, $6C, $78, $7C, $66, $66, $7C`. This is the picture of the sign: R. The bottom row comes first. |
| 41 | `.byte $3C, $66, $60, $60, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $60, $60, $60, $60, $66, $3C`. This is the picture of the sign: C. The bottom row comes first. |
| 42 | `.byte $66, $66, $66, $66, $7E, $66, $66, $66` | These numbers go straight into the ROM: `$66, $66, $66, $66, $7E, $66, $66, $66`. This is the picture of the sign: H. The bottom row comes first. |
| 43 | `.byte $60, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$60, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: F. The bottom row comes first. |
| 44 | `.byte $3C, $18, $18, $18, $18, $18, $18, $3C` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $18, $3C`. This is the picture of the sign: I. The bottom row comes first. |
| 45 | `.byte $7E, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: E. The bottom row comes first. |
| 46 | `.byte $3C, $66, $66, $6E, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $6E, $60, $60, $66, $3C`. This is the picture of the sign: G. The bottom row comes first. |
| 47 | `.byte $63, $63, $63, $63, $6B, $7F, $77, $63` | These numbers go straight into the ROM: `$63, $63, $63, $63, $6B, $7F, $77, $63`. This is the picture of the sign: M. The bottom row comes first. |
| 48 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: O. The bottom row comes first. |
| 49 | `.byte $18, $3C, $3C, $66, $66, $66, $66, $66` | These numbers go straight into the ROM: `$18, $3C, $3C, $66, $66, $66, $66, $66`. This is the picture of the sign: V. The bottom row comes first. |
| 50 | `.byte $7E, $60, $60, $60, $60, $60, $60, $60` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $60, $60, $60, $60`. This is the picture of the sign: L. The bottom row comes first. |
| 51 | `.assert <_g_font = 0, lderror, "font is not on a page"` | Stops the build if the table does not begin on a page. Else the text would be drawn too slowly. |

#### File: [`score.c`](0x001c_title/score.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "decimal.h"
#include "score.h"

/** Two digits that cannot grow. */
#define DIGITS_FULL 0x99

/** Last two digits of the score, and first two digits. */
unsigned char g_score[2];
/** The best score since the console was switched on. */
unsigned char g_best[2];
/** Lives that are left. */
unsigned char g_lives;
/** Number of the level, two digits. */
unsigned char g_level;

void ScoreInit(void) {
    g_score[0] = 0;
    g_score[1] = 0;
    g_level = 0;
    g_lives = LIVES_START;
}

/**
 * @brief Adds 1 to the first two digits of the score.
 */
static void AddHundred(void) {
    if (g_score[1] == DIGITS_FULL) {
        g_score[0] = DIGITS_FULL;
        return;
    }
    g_decimal = g_score[1];
    g_score[1] = DecimalAdd(1);
}

void __fastcall__ ScoreAdd(unsigned char points) {
    g_decimal = g_score[0];
    points = DecimalAdd(points);
    if (points < g_score[0]) {
        g_score[0] = points;
        AddHundred();
        return;
    }
    g_score[0] = points;
}

void ScoreKeep(void) {
    if (g_score[1] < g_best[1])
        return;
    if (g_score[1] == g_best[1] && g_score[0] < g_best[0])
        return;
    g_best[0] = g_score[0];
    g_best[1] = g_score[1];
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "decimal.h"` | Brings in `decimal.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#define DIGITS_FULL 0x99` | From now on, `DIGITS_FULL` means `0x99`. Two digits that cannot grow. It needs no memory. |
| 14 | `unsigned char g_score[2];` | The table `g_score`: Last two digits of the score, and first two digits. It lies in the RAM. |
| 16 | `unsigned char g_best[2];` | The table `g_best`: The best score since the console was switched on. It lies in the RAM. |
| 18 | `unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It lies in the RAM. |
| 20 | `unsigned char g_level;` | The variable `g_level`: Number of the level, two digits. It lies in the RAM. |
| 22 | `void ScoreInit(void) {` | The function `ScoreInit` begins here. Sets the score to 0 and fills up the lives. |
| 23 | `g_score[0] = 0;` | Puts `0` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 24 | `g_score[1] = 0;` | Puts `0` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. |
| 25 | `g_level = 0;` | Puts `0` into `g_level`. `g_level`: Number of the level, two digits. |
| 26 | `g_lives = LIVES_START;` | Puts `LIVES_START` into `g_lives`. `g_lives`: Lives that are left. `LIVES_START` is `3`: Lives at the start of a game. |
| 27 | `}` | The end of the function `ScoreInit`. |
| 32 | `static void AddHundred(void) {` | The function `AddHundred` begins here. Adds 1 to the first two digits of the score. |
| 33 | `if (g_score[1] == DIGITS_FULL) {` | Is `g_score[1] == DIGITS_FULL` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. `==` asks if both sides are the same. |
| 34 | `g_score[0] = DIGITS_FULL;` | Puts `DIGITS_FULL` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. |
| 35 | `return;` | Leaves the function now. |
| 36 | `}` | The end of this part. |
| 37 | `g_decimal = g_score[1];` | Puts `g_score[1]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 38 | `g_score[1] = DecimalAdd(1);` | Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 39 | `}` | The end of the function `AddHundred`. |
| 41 | `void __fastcall__ ScoreAdd(unsigned char points) {` | The function `ScoreAdd` begins here. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 42 | `g_decimal = g_score[0];` | Puts `g_score[0]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 43 | `points = DecimalAdd(points);` | Puts `DecimalAdd(points)` into `points`. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 44 | `if (points < g_score[0]) {` | Is `points < g_score[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. |
| 45 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 46 | `AddHundred();` | Calls the function `AddHundred`: Adds 1 to the first two digits of the score. After that, the program goes on here. |
| 47 | `return;` | Leaves the function now. |
| 48 | `}` | The end of this part. |
| 49 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 50 | `}` | The end of the function `ScoreAdd`. |
| 52 | `void ScoreKeep(void) {` | The function `ScoreKeep` begins here. Keeps the score if it is the best one. |
| 53 | `if (g_score[1] < g_best[1])` | Is `g_score[1] < g_best[1]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `g_best`: The best score since the console was switched on. |
| 54 | `return;` | Leaves the function now. |
| 55 | `if (g_score[1] == g_best[1] && g_score[0] < g_best[0])` | Is `g_score[1] == g_best[1] && g_score[0] < g_best[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `g_best`: The best score since the console was switched on. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 56 | `return;` | Leaves the function now. |
| 57 | `g_best[0] = g_score[0];` | Puts `g_score[0]` into `g_best[0]`. `g_best`: The best score since the console was switched on. `g_score`: Last two digits of the score, and first two digits. |
| 58 | `g_best[1] = g_score[1];` | Puts `g_score[1]` into `g_best[1]`. `g_best`: The best score since the console was switched on. `g_score`: Last two digits of the score, and first two digits. |
| 59 | `}` | The end of the function `ScoreKeep`. |

#### File: [`score.h`](0x001c_title/score.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SCORE_H
#define SCORE_H

/** Lives at the start of a game. */
#define LIVES_START 3

/** Last two digits of the score, and first two digits. */
extern unsigned char g_score[];
/** The best score since the console was switched on. */
extern unsigned char g_best[];
/** Lives that are left. */
extern unsigned char g_lives;
/** Number of the level, two digits. */
extern unsigned char g_level;

/**
 * @brief Sets the score to 0 and fills up the lives.
 */
void ScoreInit(void);

/**
 * @brief Adds points.
 * @param points Two digits, such as 0x25 for 25.
 */
void __fastcall__ ScoreAdd(unsigned char points);

/**
 * @brief Keeps the score if it is the best one.
 */
void ScoreKeep(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SCORE_H` | Reads the rest of the file only if `SCORE_H` is not known yet. So nothing is read twice. |
| 8 | `#define SCORE_H` | Remembers that this file was read. From now on, `SCORE_H` is known. |
| 11 | `#define LIVES_START 3` | From now on, `LIVES_START` means `3`. Lives at the start of a game. It needs no memory. |
| 14 | `extern unsigned char g_score[];` | The table `g_score`: Last two digits of the score, and first two digits. It is made in another file. This line only says that it exists. |
| 16 | `extern unsigned char g_best[];` | The table `g_best`: The best score since the console was switched on. It is made in another file. This line only says that it exists. |
| 18 | `extern unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_level;` | The variable `g_level`: Number of the level, two digits. It is made in another file. This line only says that it exists. |
| 25 | `void ScoreInit(void);` | Says that there is a function `ScoreInit`. Its code is in another file. Sets the score to 0 and fills up the lives. |
| 31 | `void __fastcall__ ScoreAdd(unsigned char points);` | Says that there is a function `ScoreAdd`. Its code is in another file. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 36 | `void ScoreKeep(void);` | Says that there is a function `ScoreKeep`. Its code is in another file. Keeps the score if it is the best one. |
| 38 | `#endif` | The end of `#ifndef`. |

#### File: [`screen.c`](0x001c_title/screen.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "screen.h"
#include "banner.h"
#include "frame.h"
#include "random.h"
#include "score.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Frames in which the button does nothing. */
#define DEAF_TIME 60
/** Bit of the time that makes a word blink. */
#define BLINK 0x20
/** Scanlines above the text and between its lines. */
#define SPACE_LINES 14
/** Color of the first word. */
#define COLOR_FIRST 0x1E
/** Color of the second word. */
#define COLOR_SECOND 0x9C
/** Color of all other text. */
#define COLOR_TEXT 0x0E

/** Number of the screen. */
static unsigned char g_screen;
/** Frames until the button works. */
unsigned char g_ready;

/** First word of each screen. */
static const unsigned char g_firsts[] = {TEXT_STAR, TEXT_GAME};
/** Second word of each screen. */
static const unsigned char g_seconds[] = {TEXT_CATCH, TEXT_OVER};
/** Song of each screen. */
static const unsigned char g_songs[] = {SONG_TITLE, SONG_OVER};

/**
 * @brief Waits for some empty scanlines.
 */
static void Space(void) {
    unsigned char lines = SPACE_LINES;
    while (--lines)
        TIA.wsync = 0;
}

/**
 * @brief Colors the text.
 * @param color The color.
 */
static void __fastcall__ Color(unsigned char color) {
    TIA.colup0 = color;
    TIA.colup1 = color;
}

/**
 * @brief Draws the two words of the screen.
 */
static void DrawWords(void) {
    Color(COLOR_FIRST);
    TextWord(g_firsts[g_screen]);
    Space();
    BannerDrawTall();
    Color(COLOR_SECOND);
    TextWord(g_seconds[g_screen]);
    Space();
    BannerDrawTall();
}

/**
 * @brief Draws the score. The title shows the best one.
 */
static void DrawScore(void) {
    const unsigned char* score = g_screen ? g_score : g_best;
    Color(COLOR_TEXT);
    TextWord(TEXT_EMPTY);
    g_text_place = 2;
    TextDigits(score[1]);
    TextDigits(score[0]);
    Space();
    BannerDraw();
}

/**
 * @brief Draws the word FIRE, which blinks when the button works.
 */
static void DrawFire(void) {
    if (!g_ready && (g_time & BLINK))
        TextWord(TEXT_FIRE);
    else
        TextWord(TEXT_EMPTY);
    Space();
    BannerDraw();
}

/**
 * @brief Draws all lines of the picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Space();
    DrawWords();
    DrawScore();
    DrawFire();
    FrameEndPicture();
}

/**
 * @brief Runs one frame of the screen.
 */
static void Draw(void) {
    FrameWaitEnd();
    FrameBegin();
    SoundUpdate();
    BannerPlace();
    FrameWaitVisible();
    DrawPicture();
    FrameBeginOverscan();
    ++g_time;
}

/**
 * @brief Checks if the player starts.
 * @return 1 if the button works and is pressed, else 0.
 */
static unsigned char IsStarted(void) {
    if (g_ready) {
        --g_ready;
        return 0;
    }
    return !(TIA.inpt4 & BUTTON_UP);
}

void __fastcall__ ScreenShow(unsigned char screen) {
    g_screen = screen;
    g_ready = DEAF_TIME;
    SoundSong(g_songs[screen]);
    do {
        Draw();
    } while (!IsStarted());
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "banner.h"` | Brings in `banner.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 17 | `#define BUTTON_UP 0x80` | From now on, `BUTTON_UP` means `0x80`. Button bit, 0 while pressed. It needs no memory. |
| 19 | `#define DEAF_TIME 60` | From now on, `DEAF_TIME` means `60`. Frames in which the button does nothing. It needs no memory. |
| 21 | `#define BLINK 0x20` | From now on, `BLINK` means `0x20`. Bit of the time that makes a word blink. It needs no memory. |
| 23 | `#define SPACE_LINES 14` | From now on, `SPACE_LINES` means `14`. Scanlines above the text and between its lines. It needs no memory. |
| 25 | `#define COLOR_FIRST 0x1E` | From now on, `COLOR_FIRST` means `0x1E`. Color of the first word. It needs no memory. |
| 27 | `#define COLOR_SECOND 0x9C` | From now on, `COLOR_SECOND` means `0x9C`. Color of the second word. It needs no memory. |
| 29 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of all other text. It needs no memory. |
| 32 | `static unsigned char g_screen;` | The variable `g_screen`: Number of the screen. It lies in the RAM. Only this file can use it. |
| 34 | `unsigned char g_ready;` | The variable `g_ready`: Frames until the button works. It lies in the RAM. |
| 37 | `static const unsigned char g_firsts[] = {TEXT_STAR, TEXT_GAME};` | The table `g_firsts`: First word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_STAR` (6), the end of a game: `TEXT_GAME` (24). |
| 39 | `static const unsigned char g_seconds[] = {TEXT_CATCH, TEXT_OVER};` | The table `g_seconds`: Second word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_CATCH` (12), the end of a game: `TEXT_OVER` (30). |
| 41 | `static const unsigned char g_songs[] = {SONG_TITLE, SONG_OVER};` | The table `g_songs`: Song of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `SONG_TITLE` (0), the end of a game: `SONG_OVER` (17). |
| 46 | `static void Space(void) {` | The function `Space` begins here. Waits for some empty scanlines. |
| 47 | `unsigned char lines = SPACE_LINES;` | Makes a small variable `lines` for this function only, and puts `SPACE_LINES` into it. `SPACE_LINES` is `14`: Scanlines above the text and between its lines. |
| 48 | `while (--lines)` | Repeats the next part while `--lines` is true, so not 0. |
| 49 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 50 | `}` | The end of the function `Space`. |
| 56 | `static void __fastcall__ Color(unsigned char color) {` | The function `Color` begins here. Colors the text. It gets the number `color`: The color. |
| 57 | `TIA.colup0 = color;` | Puts `color` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. |
| 58 | `TIA.colup1 = color;` | Puts `color` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. |
| 59 | `}` | The end of the function `Color`. |
| 64 | `static void DrawWords(void) {` | The function `DrawWords` begins here. Draws the two words of the screen. |
| 65 | `Color(COLOR_FIRST);` | Calls the function `Color`: Colors the text. It gets `COLOR_FIRST`. After that, the program goes on here. `COLOR_FIRST` is `0x1E`: Color of the first word. |
| 66 | `TextWord(g_firsts[g_screen]);` | Calls the function `TextWord`: Puts a word into the banner. It gets `g_firsts[g_screen]`. After that, the program goes on here. `g_firsts`: First word of each screen. `g_screen`: Number of the screen. |
| 67 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 68 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 69 | `Color(COLOR_SECOND);` | Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x9C`: Color of the second word. |
| 70 | `TextWord(g_seconds[g_screen]);` | Calls the function `TextWord`: Puts a word into the banner. It gets `g_seconds[g_screen]`. After that, the program goes on here. `g_seconds`: Second word of each screen. `g_screen`: Number of the screen. |
| 71 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 72 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 73 | `}` | The end of the function `DrawWords`. |
| 78 | `static void DrawScore(void) {` | The function `DrawScore` begins here. Draws the score. |
| 79 | `const unsigned char* score = g_screen ? g_score : g_best;` | Makes a pointer `score` for this function only. It holds the address of a table: `g_screen ? g_score : g_best`. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 80 | `Color(COLOR_TEXT);` | Calls the function `Color`: Colors the text. It gets `COLOR_TEXT`. After that, the program goes on here. `COLOR_TEXT` is `0x0E`: Color of all other text. |
| 81 | `TextWord(TEXT_EMPTY);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text. |
| 82 | `g_text_place = 2;` | Puts `2` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 83 | `TextDigits(score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `score[1]`. After that, the program goes on here. |
| 84 | `TextDigits(score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `score[0]`. After that, the program goes on here. |
| 85 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 86 | `BannerDraw();` | Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here. |
| 87 | `}` | The end of the function `DrawScore`. |
| 92 | `static void DrawFire(void) {` | The function `DrawFire` begins here. Draws the word FIRE, which blinks when the button works. |
| 93 | `if (!g_ready && (g_time & BLINK))` | Is `!g_ready && (g_time & BLINK)` true? Then the next part runs. `g_ready`: Frames until the button works. `g_time`: Counts all frames. `BLINK` is `0x20`: Bit of the time that makes a word blink. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 94 | `TextWord(TEXT_FIRE);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_FIRE`. After that, the program goes on here. `TEXT_FIRE` is `18`: The word FIRE. |
| 95 | `else` | If not, the next part runs. |
| 96 | `TextWord(TEXT_EMPTY);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text. |
| 97 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 98 | `BannerDraw();` | Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here. |
| 99 | `}` | The end of the function `DrawFire`. |
| 104 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws all lines of the picture. |
| 105 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 106 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 107 | `DrawWords();` | Calls the function `DrawWords`: Draws the two words of the screen. After that, the program goes on here. |
| 108 | `DrawScore();` | Calls the function `DrawScore`: Draws the score. After that, the program goes on here. |
| 109 | `DrawFire();` | Calls the function `DrawFire`: Draws the word FIRE, which blinks when the button works. After that, the program goes on here. |
| 110 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 111 | `}` | The end of the function `DrawPicture`. |
| 116 | `static void Draw(void) {` | The function `Draw` begins here. Runs one frame of the screen. |
| 117 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 118 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 119 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 120 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 121 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 122 | `DrawPicture();` | Calls the function `DrawPicture`: Draws all lines of the picture. After that, the program goes on here. |
| 123 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 124 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts all frames. |
| 125 | `}` | The end of the function `Draw`. |
| 131 | `static unsigned char IsStarted(void) {` | The function `IsStarted` begins here. Checks if the player starts. It gives back: 1 if the button works and is pressed, else 0. |
| 132 | `if (g_ready) {` | Is `g_ready` true? Then the next part runs. `g_ready`: Frames until the button works. |
| 133 | `--g_ready;` | Takes 1 away from `g_ready`. `g_ready`: Frames until the button works. |
| 134 | `return 0;` | Leaves the function and gives back `0`. |
| 135 | `}` | The end of this part. |
| 136 | `return !(TIA.inpt4 & BUTTON_UP);` | Leaves the function and gives back `!(TIA.inpt4 & BUTTON_UP)`. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 137 | `}` | The end of the function `IsStarted`. |
| 139 | `void __fastcall__ ScreenShow(unsigned char screen) {` | The function `ScreenShow` begins here. Shows a screen with text until the button is pressed. It gets the number `screen`: Number of the screen, such as SCREEN_TITLE. |
| 140 | `g_screen = screen;` | Puts `screen` into `g_screen`. `g_screen`: Number of the screen. |
| 141 | `g_ready = DEAF_TIME;` | Puts `DEAF_TIME` into `g_ready`. `g_ready`: Frames until the button works. `DEAF_TIME` is `60`: Frames in which the button does nothing. |
| 142 | `SoundSong(g_songs[screen]);` | Calls the function `SoundSong`: Starts a song. It gets `g_songs[screen]`. After that, the program goes on here. `g_songs`: Song of each screen. |
| 143 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 144 | `Draw();` | Calls the function `Draw`: Runs one frame of the screen. After that, the program goes on here. |
| 145 | `} while (!IsStarted());` | The end of the loop. While `!IsStarted()` is true, it goes back to `do`. `IsStarted`: Checks if the player starts. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 146 | `}` | The end of the function `ScreenShow`. |

#### File: [`screen.h`](0x001c_title/screen.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SCREEN_H
#define SCREEN_H

/** The title. */
#define SCREEN_TITLE 0
/** The end of a game. */
#define SCREEN_OVER 1

/** Frames until the game or the button works, or 0. */
extern unsigned char g_ready;

/**
 * @brief Shows a screen with text until the button is pressed.
 * @param screen Number of the screen, such as SCREEN_TITLE.
 */
void __fastcall__ ScreenShow(unsigned char screen);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SCREEN_H` | Reads the rest of the file only if `SCREEN_H` is not known yet. So nothing is read twice. |
| 8 | `#define SCREEN_H` | Remembers that this file was read. From now on, `SCREEN_H` is known. |
| 11 | `#define SCREEN_TITLE 0` | From now on, `SCREEN_TITLE` means `0`. The title. It needs no memory. |
| 13 | `#define SCREEN_OVER 1` | From now on, `SCREEN_OVER` means `1`. The end of a game. It needs no memory. |
| 16 | `extern unsigned char g_ready;` | The variable `g_ready`: Frames until the game or the button works, or 0. It is made in another file. This line only says that it exists. |
| 22 | `void __fastcall__ ScreenShow(unsigned char screen);` | Says that there is a function `ScreenShow`. Its code is in another file. Shows a screen with text until the button is pressed. It gets the number `screen`: Number of the screen, such as SCREEN_TITLE. |
| 24 | `#endif` | The end of `#ifndef`. |

#### File: [`text.c`](0x001c_title/text.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "text.h"
#include "banner.h"

/** Table of the letters, on a page of its own. */
extern const unsigned char g_font[];

/** Place of the next letter in the banner. */
unsigned char g_text_place;

/** All words, six letters each. */
static const unsigned char g_words[] = {
    10, 10, 10, 10, 10, 10,    /* empty */
    10, 12, 13, 14, 15, 10,    /* STAR */
    16, 14, 13, 16, 17, 10,    /* CATCH */
    10, 18, 19, 15, 20, 10,    /* FIRE */
    10, 21, 14, 22, 20, 10,    /* GAME */
    10, 23, 24, 20, 15, 10,    /* OVER */
    25, 20, 24, 10, 10, 10}; /* LEV */

void __fastcall__ TextLetter(unsigned char letter) {
    g_banner[g_text_place] = letter << 3;
    ++g_text_place;
    g_banner[g_text_place] = (unsigned)g_font >> 8;
    ++g_text_place;
}

void __fastcall__ TextDigits(unsigned char digits) {
    TextLetter(digits >> 4);
    TextLetter(digits & 0x0F);
}

void __fastcall__ TextWord(unsigned char word) {
    g_text_place = 0;
    do {
        TextLetter(g_words[word]);
        ++word;
    } while (g_text_place != BANNER_LETTERS * 2);
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "banner.h"` | Brings in `banner.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `extern const unsigned char g_font[];` | The table `g_font`: Table of the letters, on a page of its own. It is made in another file. This line only says that it exists. |
| 14 | `unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner. It lies in the RAM. |
| 17 | `static const unsigned char g_words[] = {` | The table `g_words`: All words, six letters each. It never changes, so it lies in the ROM. Only this file can use it. |
| 18 | `10, 10, 10, 10, 10, 10,    /* empty */` | The numbers in this line are for entry 0: `10`, entry 1: `10`, entry 2: `10`, entry 3: `10`, entry 4: `10`, entry 5: `10`. The comment says what it is: empty. |
| 19 | `10, 12, 13, 14, 15, 10,    /* STAR */` | The numbers in this line are for entry 6: `10`, entry 7: `12`, entry 8: `13`, entry 9: `14`, entry 10: `15`, entry 11: `10`. The comment says what it is: STAR. |
| 20 | `16, 14, 13, 16, 17, 10,    /* CATCH */` | The numbers in this line are for entry 12: `16`, entry 13: `14`, entry 14: `13`, entry 15: `16`, entry 16: `17`, entry 17: `10`. The comment says what it is: CATCH. |
| 21 | `10, 18, 19, 15, 20, 10,    /* FIRE */` | The numbers in this line are for entry 18: `10`, entry 19: `18`, entry 20: `19`, entry 21: `15`, entry 22: `20`, entry 23: `10`. The comment says what it is: FIRE. |
| 22 | `10, 21, 14, 22, 20, 10,    /* GAME */` | The numbers in this line are for entry 24: `10`, entry 25: `21`, entry 26: `14`, entry 27: `22`, entry 28: `20`, entry 29: `10`. The comment says what it is: GAME. |
| 23 | `10, 23, 24, 20, 15, 10,    /* OVER */` | The numbers in this line are for entry 30: `10`, entry 31: `23`, entry 32: `24`, entry 33: `20`, entry 34: `15`, entry 35: `10`. The comment says what it is: OVER. |
| 24 | `25, 20, 24, 10, 10, 10}; /* LEV */` | The numbers in this line are for entry 36: `25`, entry 37: `20`, entry 38: `24`, entry 39: `10`, entry 40: `10`, entry 41: `10`. The comment says what it is: LEV. |
| 26 | `void __fastcall__ TextLetter(unsigned char letter) {` | The function `TextLetter` begins here. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 27 | `g_banner[g_text_place] = letter << 3;` | Puts `letter << 3` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 28 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 29 | `g_banner[g_text_place] = (unsigned)g_font >> 8;` | Puts `(unsigned)g_font >> 8` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `g_font`: Table of the letters, on a page of its own. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 30 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 31 | `}` | The end of the function `TextLetter`. |
| 33 | `void __fastcall__ TextDigits(unsigned char digits) {` | The function `TextDigits` begins here. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 34 | `TextLetter(digits >> 4);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits >> 4`. After that, the program goes on here. `>> 4` moves all bits 4 to the right. That divides by 16. |
| 35 | `TextLetter(digits & 0x0F);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits & 0x0F`. After that, the program goes on here. `&` keeps only the bits that are 1 on both sides. |
| 36 | `}` | The end of the function `TextDigits`. |
| 38 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_LEVEL. |
| 39 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 40 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 41 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 42 | `++word;` | Adds 1 to `word`. |
| 43 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 44 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x001c_title/text.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef TEXT_H
#define TEXT_H

/** Number of the space in the font. */
#define LETTER_SPACE 10
/** Number of the catcher in the font. */
#define LETTER_CATCHER 11

/** An empty text. */
#define TEXT_EMPTY 0
/** The word STAR. */
#define TEXT_STAR 6
/** The word CATCH. */
#define TEXT_CATCH 12
/** The word FIRE. */
#define TEXT_FIRE 18
/** The word GAME. */
#define TEXT_GAME 24
/** The word OVER. */
#define TEXT_OVER 30
/** The word LEV, for level. */
#define TEXT_LEVEL 36

/** Place of the next letter in the banner: 0, 2, 4 to 10. */
extern unsigned char g_text_place;

/**
 * @brief Puts one letter or digit into the banner.
 * @param letter Number of the letter in the font.
 */
void __fastcall__ TextLetter(unsigned char letter);

/**
 * @brief Puts two digits into the banner.
 * @param digits The digits, such as 0x25.
 */
void __fastcall__ TextDigits(unsigned char digits);

/**
 * @brief Puts a word into the banner.
 * @param word First letter of the word in the table, such as
 *             TEXT_LEVEL.
 */
void __fastcall__ TextWord(unsigned char word);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef TEXT_H` | Reads the rest of the file only if `TEXT_H` is not known yet. So nothing is read twice. |
| 8 | `#define TEXT_H` | Remembers that this file was read. From now on, `TEXT_H` is known. |
| 11 | `#define LETTER_SPACE 10` | From now on, `LETTER_SPACE` means `10`. Number of the space in the font. It needs no memory. |
| 13 | `#define LETTER_CATCHER 11` | From now on, `LETTER_CATCHER` means `11`. Number of the catcher in the font. It needs no memory. |
| 16 | `#define TEXT_EMPTY 0` | From now on, `TEXT_EMPTY` means `0`. An empty text. It needs no memory. |
| 18 | `#define TEXT_STAR 6` | From now on, `TEXT_STAR` means `6`. The word STAR. It needs no memory. |
| 20 | `#define TEXT_CATCH 12` | From now on, `TEXT_CATCH` means `12`. The word CATCH. It needs no memory. |
| 22 | `#define TEXT_FIRE 18` | From now on, `TEXT_FIRE` means `18`. The word FIRE. It needs no memory. |
| 24 | `#define TEXT_GAME 24` | From now on, `TEXT_GAME` means `24`. The word GAME. It needs no memory. |
| 26 | `#define TEXT_OVER 30` | From now on, `TEXT_OVER` means `30`. The word OVER. It needs no memory. |
| 28 | `#define TEXT_LEVEL 36` | From now on, `TEXT_LEVEL` means `36`. The word LEV, for level. It needs no memory. |
| 31 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 37 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 43 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 50 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_LEVEL. |
| 52 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x001c_title/banner.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef BANNER_H
#define BANNER_H

/** Letters in one line of text. */
#define BANNER_LETTERS 6

/** Where each letter begins in the font: low byte, high byte. */
extern unsigned char g_banner[];

/**
 * @brief Places the two sprites that make the text.
 */
void BannerPlace(void);

/**
 * @brief Draws the text, 8 scanlines high.
 */
void BannerDraw(void);

/**
 * @brief Draws the text, 16 scanlines high.
 */
void BannerDrawTall(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef BANNER_H` | Reads the rest of the file only if `BANNER_H` is not known yet. So nothing is read twice. |
| 8 | `#define BANNER_H` | Remembers that this file was read. From now on, `BANNER_H` is known. |
| 11 | `#define BANNER_LETTERS 6` | From now on, `BANNER_LETTERS` means `6`. Letters in one line of text. It needs no memory. |
| 14 | `extern unsigned char g_banner[];` | The table `g_banner`: Where each letter begins in the font: low byte, high byte. It is made in another file. This line only says that it exists. |
| 19 | `void BannerPlace(void);` | Says that there is a function `BannerPlace`. Its code is in another file. Places the two sprites that make the text. |
| 24 | `void BannerDraw(void);` | Says that there is a function `BannerDraw`. Its code is in another file. Draws the text, 8 scanlines high. |
| 29 | `void BannerDrawTall(void);` | Says that there is a function `BannerDrawTall`. Its code is in another file. Draws the text, 16 scanlines high. |
| 31 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.s`](0x001c_title/banner.s)

```nasm
;
; FILE: banner.s
;
; DESCRIPTION:
; Banner Functions. Draws a line of six letters with two sprites. A scanline
; is 76 cycles long. Comments give the cycle at which a time-critical store
; ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   PlaceSprite                                         ; places one object
  .export   _g_banner: abs                                      ; address of each letter in the font
  .export   _BannerPlace                                        ; places the text
  .export   _BannerDraw                                         ; draws the text
  .export   _BannerDrawTall                                     ; draws the text twice as high

;
; Constants.
;
THREE_COPIES                  = 3                               ; three copies of a sprite, close together
DELAY_ON                      = 1                               ; value that lets a sprite wait
TEXT_X                        = 56                              ; left edge of the text
LAST_ROW                      = 7                               ; last row of a letter

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_banner:
  .res      12                                                  ; address of each letter in the font
BANNER_ROW:
  .res      1                                                   ; row of the letters, counted down to 0
BANNER_FOURTH:
  .res      1                                                   ; keeps the fourth letter until its turn

;
; Initialize the CODE segment. The CODE segment holds the functions in the
; ROM.
;
  .segment  "CODE"                                              ; functions

;
; @brief   Draws one scanline of six letters.
;
; @details The writes at cycles 44 to 53 change each sprite between two of its
;          copies.
;
; @param   None
; @retval  None
;
  .macro    TextLine                                            ; begin of the macro
  ldy       BANNER_ROW                                          ; load row of the letters
  lda       (_g_banner),y                                       ; load first letter
  sta       GRP0                                                ; store first sprite
  sta       WSYNC                                               ; wait for next scanline
  lda       (_g_banner+2),y                                     ; load second letter
  sta       GRP1                                                ; store second sprite (cycle 8)
  lda       (_g_banner+4),y                                     ; load third letter
  sta       GRP0                                                ; store first sprite (cycle 16)
  lda       (_g_banner+6),y                                     ; load fourth letter
  sta       BANNER_FOURTH                                       ; keep fourth letter (cycle 24)
  lda       (_g_banner+8),y                                     ; load fifth letter
  tax                                                           ; move fifth letter into index
  lda       (_g_banner+10),y                                    ; load sixth letter
  tay                                                           ; move sixth letter into index (cycle 38)
  lda       BANNER_FOURTH                                       ; load fourth letter
  sta       GRP1                                                ; store second sprite (cycle 44)
  stx       GRP0                                                ; store first sprite (cycle 47)
  sty       GRP1                                                ; store second sprite (cycle 50)
  sta       GRP0                                                ; store first sprite (cycle 53)
  .endmacro                                                     ; end of the macro

;
; @brief   Places the two sprites that make the text.
;
; @param   None
; @retval  None
;
_BannerPlace:
  lda       #TEXT_X                                             ; load left edge of the text
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       #TEXT_X+8                                           ; load left edge of the second letter
  ldx       #1                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  rts                                                           ; return to caller

;
; @brief   Lets each sprite make three letters.
;
; @param   None
; @retval  None
;
TextOn:
  lda       #THREE_COPIES                                       ; load size for three copies
  sta       NUSIZ0                                              ; store size of the first sprite
  sta       NUSIZ1                                              ; store size of the second sprite
  lda       #DELAY_ON                                           ; load delay on value
  sta       VDELP0                                              ; store delay of the first sprite
  sta       VDELP1                                              ; store delay of the second sprite
  lda       #LAST_ROW                                           ; load last row of a letter
  sta       BANNER_ROW                                          ; keep row of the letters
  rts                                                           ; return to caller

;
; @brief   Makes both sprites empty and normal again.
;
; @param   None
; @retval  None
;
TextOff:
  lda       #0                                                  ; load empty picture
  sta       GRP0                                                ; store first sprite
  sta       GRP1                                                ; store second sprite
  sta       GRP0                                                ; store first sprite
  sta       VDELP0                                              ; store delay of the first sprite
  sta       VDELP1                                              ; store delay of the second sprite
  sta       NUSIZ0                                              ; store size of the first sprite
  sta       NUSIZ1                                              ; store size of the second sprite
  rts                                                           ; return to caller

;
; @brief   Draws the text, 8 scanlines high.
;
; @param   None
; @retval  None
;
_BannerDraw:
  jsr       TextOn                                              ; call function
BannerDraw_Next:
  TextLine                                                      ; draw one scanline of the text
  dec       BANNER_ROW                                          ; decrement row of the letters
  bpl       BannerDraw_Next                                     ; branch until the last row, 75 cycles each
  jmp       TextOff                                             ; jump to function

;
; @brief   Draws the text, 16 scanlines high.
;
; @param   None
; @retval  None
;
_BannerDrawTall:
  jsr       TextOn                                              ; call function
BannerDrawTall_Next:
  TextLine                                                      ; draw one scanline of the text
  TextLine                                                      ; draw one scanline of the text
  dec       BANNER_ROW                                          ; decrement row of the letters
  bpl       BannerDrawTall_Next                                 ; branch until the last row
  jmp       TextOff                                             ; jump to function
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import PlaceSprite` | Uses names that are made in other files: `PlaceSprite`. |
| 17 | `.export _g_banner: abs` | Lets the other files use: `g_banner`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_banner`: Address of each letter in the font. |
| 18 | `.export _BannerPlace` | Lets the other files use: `BannerPlace`. The compiler puts `_` in front of every name of C. `BannerPlace`: Places the two sprites that make the text. |
| 19 | `.export _BannerDraw` | Lets the other files use: `BannerDraw`. The compiler puts `_` in front of every name of C. `BannerDraw`: Draws the text, 8 scanlines high. |
| 20 | `.export _BannerDrawTall` | Lets the other files use: `BannerDrawTall`. The compiler puts `_` in front of every name of C. `BannerDrawTall`: Draws the text, 16 scanlines high. |
| 25 | `THREE_COPIES = 3` | From now on, `THREE_COPIES` means `3`. Three copies of a sprite, close together. It needs no memory. |
| 26 | `DELAY_ON = 1` | From now on, `DELAY_ON` means `1`. Value that lets a sprite wait. It needs no memory. |
| 27 | `TEXT_X = 56` | From now on, `TEXT_X` means `56`. Left edge of the text. It needs no memory. |
| 28 | `LAST_ROW = 7` | From now on, `LAST_ROW` means `7`. Last row of a letter. It needs no memory. |
| 34 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 35 | `_g_banner:` | `g_banner` is the name of this place in the memory. Address of each letter in the font. |
| 36 | `.res 12` | Keeps 12 bytes of the RAM free for it. |
| 37 | `BANNER_ROW:` | `BANNER_ROW` is the name of this place in the memory. Row of the letters, counted down to 0. |
| 38 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 39 | `BANNER_FOURTH:` | `BANNER_FOURTH` is the name of this place in the memory. Keeps the fourth letter until its turn. |
| 40 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 46 | `.segment "CODE"` | Now the program itself begins. It lies in the ROM. |
| 57 | `.macro TextLine` | A macro with the name `TextLine` begins here. Draws one scanline of six letters. |
| 58 | `ldy BANNER_ROW` | Loads `BANNER_ROW` into Y. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 59 | `lda (_g_banner),y` | Loads the byte number Y behind the address that stands in `g_banner` into A. `g_banner`: Address of each letter in the font. |
| 60 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 61 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 62 | `lda (_g_banner+2),y` | Loads the byte number Y behind the address that stands in `g_banner`, 2 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 63 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 8 of the scanline. |
| 64 | `lda (_g_banner+4),y` | Loads the byte number Y behind the address that stands in `g_banner`, 4 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 65 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 16 of the scanline. |
| 66 | `lda (_g_banner+6),y` | Loads the byte number Y behind the address that stands in `g_banner`, 6 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 67 | `sta BANNER_FOURTH` | Stores A in `BANNER_FOURTH`. A keeps its number. `BANNER_FOURTH`: Keeps the fourth letter until its turn. It is done at cycle 24 of the scanline. |
| 68 | `lda (_g_banner+8),y` | Loads the byte number Y behind the address that stands in `g_banner`, 8 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 69 | `tax` | Copies A to X. A keeps its number. |
| 70 | `lda (_g_banner+10),y` | Loads the byte number Y behind the address that stands in `g_banner`, 10 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 71 | `tay` | Copies A to Y, because Y can count through a table and A cannot. It is done at cycle 38 of the scanline. |
| 72 | `lda BANNER_FOURTH` | Loads `BANNER_FOURTH` into A. `BANNER_FOURTH`: Keeps the fourth letter until its turn. |
| 73 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 44 of the scanline. |
| 74 | `stx GRP0` | Stores X in `GRP0`. X keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 47 of the scanline. |
| 75 | `sty GRP1` | Stores Y in `GRP1`. Y keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 50 of the scanline. Because `VDELP0` and `VDELP1` are on, each write to one sprite also makes the waiting picture of the other one visible. |
| 76 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 53 of the scanline. |
| 77 | `.endmacro` | The end of the macro. |
| 85 | `_BannerPlace:` | The function `BannerPlace` begins here. Places the two sprites that make the text. |
| 86 | `lda #TEXT_X` | Loads the number `TEXT_X` into A. `TEXT_X`: Left edge of the text. |
| 87 | `ldx #0` | Loads the number `0` into X. |
| 88 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. |
| 89 | `lda #TEXT_X+8` | Loads the number `TEXT_X+8` into A. `TEXT_X`: Left edge of the text. |
| 90 | `ldx #1` | Loads the number `1` into X. |
| 91 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. |
| 92 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 93 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 94 | `rts` | Goes back to the place that has called this function. |
| 102 | `TextOn:` | The function `TextOn` begins here. Lets each sprite make three letters. |
| 103 | `lda #THREE_COPIES` | Loads the number `THREE_COPIES` into A. `THREE_COPIES`: Three copies of a sprite, close together. |
| 104 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 105 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. |
| 106 | `lda #DELAY_ON` | Loads the number `DELAY_ON` into A. `DELAY_ON`: Value that lets a sprite wait. |
| 107 | `sta VDELP0` | Stores A in `VDELP0`. A keeps its number. `VDELP0` belongs to the TIA: with 1, a new picture for the first sprite waits until the second one gets its own. |
| 108 | `sta VDELP1` | Stores A in `VDELP1`. A keeps its number. `VDELP1` belongs to the TIA: with 1, a new picture for the second sprite waits until the first one gets its own. |
| 109 | `lda #LAST_ROW` | Loads the number `LAST_ROW` into A. `LAST_ROW`: Last row of a letter. |
| 110 | `sta BANNER_ROW` | Stores A in `BANNER_ROW`. A keeps its number. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 111 | `rts` | Goes back to the place that has called this function. |
| 119 | `TextOff:` | The function `TextOff` begins here. Makes both sprites empty and normal again. |
| 120 | `lda #0` | Loads the number `0` into A. |
| 121 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 122 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 123 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 124 | `sta VDELP0` | Stores A in `VDELP0`. A keeps its number. `VDELP0` belongs to the TIA: with 1, a new picture for the first sprite waits until the second one gets its own. |
| 125 | `sta VDELP1` | Stores A in `VDELP1`. A keeps its number. `VDELP1` belongs to the TIA: with 1, a new picture for the second sprite waits until the first one gets its own. |
| 126 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 127 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. |
| 128 | `rts` | Goes back to the place that has called this function. |
| 136 | `_BannerDraw:` | The function `BannerDraw` begins here. Draws the text, 8 scanlines high. |
| 137 | `jsr TextOn` | Calls `TextOn`. After that, the program goes on in the next line. `TextOn`: Lets each sprite make three letters. |
| 138 | `BannerDraw_Next:` | `BannerDraw_Next` is a name for this place. The program jumps here from line 141. |
| 139 | `TextLine` | Puts all lines of the macro `TextLine` here, as if they stood in this place. Draws one scanline of six letters. |
| 140 | `dec BANNER_ROW` | Takes 1 away from `BANNER_ROW`. The chip remembers whether the result is 0 or below 0. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 141 | `bpl BannerDraw_Next` | If the last result was not below 0, the program jumps to `BannerDraw_Next`. That is line 138. If not, it goes on below. In short: 75 cycles each. |
| 142 | `jmp TextOff` | The program jumps to `TextOff`, always. That is line 119. Its `rts` goes back for this function, too. |
| 150 | `_BannerDrawTall:` | The function `BannerDrawTall` begins here. Draws the text, 16 scanlines high. |
| 151 | `jsr TextOn` | Calls `TextOn`. After that, the program goes on in the next line. `TextOn`: Lets each sprite make three letters. |
| 152 | `BannerDrawTall_Next:` | `BannerDrawTall_Next` is a name for this place. The program jumps here from line 156. |
| 153 | `TextLine` | Puts all lines of the macro `TextLine` here, as if they stood in this place. Draws one scanline of six letters. |
| 154 | `TextLine` | Puts all lines of the macro `TextLine` here, as if they stood in this place. Draws one scanline of six letters. |
| 155 | `dec BANNER_ROW` | Takes 1 away from `BANNER_ROW`. The chip remembers whether the result is 0 or below 0. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 156 | `bpl BannerDrawTall_Next` | If the last result was not below 0, the program jumps to `BannerDrawTall_Next`. That is line 152. If not, it goes on below. |
| 157 | `jmp TextOff` | The program jumps to `TextOff`, always. That is line 119. Its `rts` goes back for this function, too. |

#### File: [`decimal.h`](0x001c_title/decimal.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef DECIMAL_H
#define DECIMAL_H

/** The first number of the sum. */
extern unsigned char g_decimal;

/**
 * @brief Adds a number of two digits to g_decimal.
 * @param number The second number, such as 0x03.
 * @return The last two digits of the sum, such as 0x22.
 */
unsigned char __fastcall__ DecimalAdd(unsigned char number);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef DECIMAL_H` | Reads the rest of the file only if `DECIMAL_H` is not known yet. So nothing is read twice. |
| 8 | `#define DECIMAL_H` | Remembers that this file was read. From now on, `DECIMAL_H` is known. |
| 11 | `extern unsigned char g_decimal;` | The variable `g_decimal`: The first number of the sum. It is made in another file. This line only says that it exists. |
| 18 | `unsigned char __fastcall__ DecimalAdd(unsigned char number);` | Says that there is a function `DecimalAdd`. Its code is in another file. Adds a number of two digits to g_decimal. It gets the number `number`: The second number, such as 0x03. It gives back: The last two digits of the sum, such as 0x22. |
| 20 | `#endif` | The end of `#ifndef`. |

#### File: [`decimal.s`](0x001c_title/decimal.s)

```nasm
;
; FILE: decimal.s
;
; DESCRIPTION:
; Decimal Functions. Adds two numbers in decimal digits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .export   _g_decimal: abs                                     ; first number of the sum
  .export   _DecimalAdd                                         ; adds two decimal numbers

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_decimal:
  .res      1                                                   ; first number of the sum

;
; Initialize the CODE segment. The CODE segment holds the functions in the
; ROM.
;
  .segment  "CODE"                                              ; functions

;
; @brief   Adds a number of two digits to g_decimal.
;
; @param   a  the second number
; @retval  x  0, the high byte of the result
;
_DecimalAdd:
  sed                                                           ; set decimal mode, a half byte is a digit
  clc                                                           ; clear carry for the add
  adc       _g_decimal                                          ; add first number of the sum
  cld                                                           ; clear decimal mode
  ldx       #0                                                  ; load high byte, C wants 0 here
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.export _g_decimal: abs` | Lets the other files use: `g_decimal`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_decimal`: First number of the sum. |
| 13 | `.export _DecimalAdd` | Lets the other files use: `DecimalAdd`. The compiler puts `_` in front of every name of C. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 19 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 20 | `_g_decimal:` | `g_decimal` is the name of this place in the memory. First number of the sum. |
| 21 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 27 | `.segment "CODE"` | Now the program itself begins. It lies in the ROM. |
| 35 | `_DecimalAdd:` | The function `DecimalAdd` begins here. Adds a number of two digits to g_decimal. |
| 36 | `sed` | From here on, `adc` adds decimal digits. In short: a half byte is a digit. After this, 9 + 1 is not hex A. It is 0, and 1 is carried over to the next digit. |
| 37 | `clc` | Sets the carry to 0. `adc` needs this, or its result could be 1 too big. |
| 38 | `adc _g_decimal` | Adds `g_decimal` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_decimal`: First number of the sum. |
| 39 | `cld` | From here on, `adc` adds normal numbers again. Every other part of the program needs normal numbers. |
| 40 | `ldx #0` | Loads the number `0` into X. In short: C wants 0 here. |
| 41 | `rts` | Goes back to the place that has called this function. |

#### File: [`frame.c`](0x001c_title/frame.c)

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

#### File: [`frame.h`](0x001c_title/frame.h)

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

#### File: [`place.s`](0x001c_title/place.s)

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
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 14 | `.export PlaceSprite` | Lets the other files use: `PlaceSprite`. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 20 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 21 | `PLACE_SPARE:` | `PLACE_SPARE` is the name of this place in the memory. Nobody needs this byte, reading takes time. |
| 22 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 28 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 40 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 41 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 42 | `bit PLACE_SPARE` | Reads `PLACE_SPARE`, but does nothing with it. `PLACE_SPARE`: Nobody needs this byte, reading takes time. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 43 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 44 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 46. |
| 45 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 46 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 44. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 47 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 48 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 49 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 50 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 51 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 52 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 53 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 54 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 55 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 56 | `rts` | Goes back to the place that has called this function. |

#### File: [`random.c`](0x001c_title/random.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "random.h"

/** Bits that flip when a 1 falls out. They reach all numbers. */
#define FLIP_BITS 0xB8

/** Counts all frames. */
unsigned char g_time;
/** The last random number. */
static unsigned char g_random;

unsigned char Random(void) {
    /* A 0 would stay 0 forever. */
    if (!g_random)
        g_random = g_time | 1;
    if (g_random & 1)
        g_random = (g_random >> 1) ^ FLIP_BITS;
    else
        g_random >>= 1;
    return g_random;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#define FLIP_BITS 0xB8` | From now on, `FLIP_BITS` means `0xB8`. Bits that flip when a 1 falls out. It needs no memory. |
| 13 | `unsigned char g_time;` | The variable `g_time`: Counts all frames. It lies in the RAM. |
| 15 | `static unsigned char g_random;` | The variable `g_random`: The last random number. It lies in the RAM. Only this file can use it. |
| 17 | `unsigned char Random(void) {` | The function `Random` begins here. Makes the next random number. It gives back: A number from 1 to 255. |
| 19 | `if (!g_random)` | Is `!g_random` true? Then the next part runs. `g_random`: The last random number. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. The comment above it says why: A 0 would stay 0 forever. |
| 20 | `g_random = g_time \| 1;` | Puts `g_time \| 1` into `g_random`. `g_random`: The last random number. `g_time`: Counts all frames. `\|` puts the bits of both sides together. |
| 21 | `if (g_random & 1)` | Is `g_random & 1` true? Then the next part runs. `g_random`: The last random number. `&` keeps only the bits that are 1 on both sides. |
| 22 | `g_random = (g_random >> 1) ^ FLIP_BITS;` | Puts `(g_random >> 1) ^ FLIP_BITS` into `g_random`. `g_random`: The last random number. `FLIP_BITS` is `0xB8`: Bits that flip when a 1 falls out. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 23 | `else` | If not, the next part runs. |
| 24 | `g_random >>= 1;` | Moves all bits of `g_random` to the right, `1` places. `g_random`: The last random number. `>=` means: bigger, or the same. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 25 | `return g_random;` | Leaves the function and gives back `g_random`. `g_random`: The last random number. |
| 26 | `}` | The end of the function `Random`. |

#### File: [`random.h`](0x001c_title/random.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef RANDOM_H
#define RANDOM_H

/** Counts all frames. */
extern unsigned char g_time;

/**
 * @brief Makes the next random number.
 * @return A number from 1 to 255.
 */
unsigned char Random(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef RANDOM_H` | Reads the rest of the file only if `RANDOM_H` is not known yet. So nothing is read twice. |
| 8 | `#define RANDOM_H` | Remembers that this file was read. From now on, `RANDOM_H` is known. |
| 11 | `extern unsigned char g_time;` | The variable `g_time`: Counts all frames. It is made in another file. This line only says that it exists. |
| 17 | `unsigned char Random(void);` | Says that there is a function `Random`. Its code is in another file. Makes the next random number. It gives back: A number from 1 to 255. |
| 19 | `#endif` | The end of `#ifndef`. |

#### File: [`sound.c`](0x001c_title/sound.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "sound.h"
#include <atari2600.h>

/** Sound type of a pure tone. */
#define TONE_PURE 4
/** Loudest volume. */
#define VOLUME_MAX 15
/** Loudness of the songs. */
#define VOLUME_SONG 8
/** Frames in the shortest note. */
#define BEAT 7
/** A note without a tone. */
#define PAUSE 32
/** The end of a song. */
#define SONG_END 255

/** Frames until the sound ends. */
static unsigned char g_left;
/** Pitch of the sound. Higher numbers sound lower. */
static unsigned char g_pitch;
/** Added to the pitch every frame. */
static unsigned char g_slide;
/** Next note of the song. */
static unsigned char g_note;
/** Frames until the next note. */
static unsigned char g_note_left;

/** Type of each sound: tone, buzz or noise. */
static const unsigned char g_types[] = {4, 12, 4, 8, 12, 4};
/** First pitch of each sound. */
static const unsigned char g_pitches[] = {14, 14, 26, 6, 20, 24};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] = {255, 255, 255, 1, 255, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] = {4, 10, 24, 30, 18, 22};
/** Pitch of each note: first the title song, then the sad one. */
static const unsigned char g_notes[] = {
    29, 23, 19, 14, PAUSE, 19, 14, PAUSE, 26, 19, 17, 14, PAUSE,
    17, 19, 14, SONG_END, 14, 17, 19, 23, 26, 29, SONG_END};
/** Length of each note in beats. */
static const unsigned char g_beats[] = {
    2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2, 6, 0,
    2, 2, 2, 2, 2, 8, 0};

void SoundInit(void) {
    g_left = 0;
    g_note = SONG_OVER - 1;
    g_note_left = 0;
}

void __fastcall__ SoundPlay(unsigned char sound) {
    TIA.audc0 = g_types[sound];
    g_pitch = g_pitches[sound];
    g_slide = g_slides[sound];
    g_left = g_lengths[sound];
}

void __fastcall__ SoundSong(unsigned char song) {
    g_note = song;
    g_note_left = 0;
}

/**
 * @brief Starts one note of the song, or a pause.
 * @param pitch Pitch of the note, or PAUSE.
 */
static void __fastcall__ PlayNote(unsigned char pitch) {
    TIA.audc1 = TONE_PURE;
    TIA.audf1 = pitch;
    TIA.audv1 = pitch == PAUSE ? 0 : VOLUME_SONG;
    g_note_left = g_beats[g_note] * BEAT;
    ++g_note;
}

/**
 * @brief Goes on to the next note, until the song ends.
 */
static void NextNote(void) {
    TIA.audv1 = 0;
    if (g_notes[g_note] != SONG_END)
        PlayNote(g_notes[g_note]);
}

/**
 * @brief Plays one frame of the sound. Its volume is the time that
 *        is left, so it fades out.
 */
static void PlaySound(void) {
    TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;
    if (!g_left)
        return;
    --g_left;
    TIA.audf0 = g_pitch;
    g_pitch += g_slide;
}

void SoundUpdate(void) {
    if (g_note_left)
        --g_note_left;
    else
        NextNote();
    PlaySound();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 11 | `#define TONE_PURE 4` | From now on, `TONE_PURE` means `4`. Sound type of a pure tone. It needs no memory. |
| 13 | `#define VOLUME_MAX 15` | From now on, `VOLUME_MAX` means `15`. Loudest volume. It needs no memory. |
| 15 | `#define VOLUME_SONG 8` | From now on, `VOLUME_SONG` means `8`. Loudness of the songs. It needs no memory. |
| 17 | `#define BEAT 7` | From now on, `BEAT` means `7`. Frames in the shortest note. It needs no memory. |
| 19 | `#define PAUSE 32` | From now on, `PAUSE` means `32`. A note without a tone. It needs no memory. |
| 21 | `#define SONG_END 255` | From now on, `SONG_END` means `255`. The end of a song. It needs no memory. |
| 24 | `static unsigned char g_left;` | The variable `g_left`: Frames until the sound ends. It lies in the RAM. Only this file can use it. |
| 26 | `static unsigned char g_pitch;` | The variable `g_pitch`: Pitch of the sound. It lies in the RAM. Only this file can use it. |
| 28 | `static unsigned char g_slide;` | The variable `g_slide`: Added to the pitch every frame. It lies in the RAM. Only this file can use it. |
| 30 | `static unsigned char g_note;` | The variable `g_note`: Next note of the song. It lies in the RAM. Only this file can use it. |
| 32 | `static unsigned char g_note_left;` | The variable `g_note_left`: Frames until the next note. It lies in the RAM. Only this file can use it. |
| 35 | `static const unsigned char g_types[] = {4, 12, 4, 8, 12, 4};` | The table `g_types`: Type of each sound: tone, buzz or noise. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `4`, a star: `12`, the last star of a level: `4`, a rock hits the catcher: `8`, one more life: `12`, a new level begins: `4`. |
| 37 | `static const unsigned char g_pitches[] = {14, 14, 26, 6, 20, 24};` | The table `g_pitches`: First pitch of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `14`, a star: `14`, the last star of a level: `26`, a rock hits the catcher: `6`, one more life: `20`, a new level begins: `24`. |
| 39 | `static const unsigned char g_slides[] = {255, 255, 255, 1, 255, 255};` | The table `g_slides`: Pitch change of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `255`, a star: `255`, the last star of a level: `255`, a rock hits the catcher: `1`, one more life: `255`, a new level begins: `255`. |
| 41 | `static const unsigned char g_lengths[] = {4, 10, 24, 30, 18, 22};` | The table `g_lengths`: Length of each sound in frames. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `4`, a star: `10`, the last star of a level: `24`, a rock hits the catcher: `30`, one more life: `18`, a new level begins: `22`. |
| 43 | `static const unsigned char g_notes[] = {` | The table `g_notes`: Pitch of each note: first the title song, then the sad one. It never changes, so it lies in the ROM. Only this file can use it. |
| 44 | `29, 23, 19, 14, PAUSE, 19, 14, PAUSE, 26, 19, 17, 14, PAUSE,` | The numbers in this line are for note 1: `29`, note 2: `23`, note 3: `19`, note 4: `14`, note 5: `PAUSE` (32), note 6: `19`, note 7: `14`, note 8: `PAUSE` (32), note 9: `26`, note 10: `19`, note 11: `17`, note 12: `14`, note 13: `PAUSE` (32). |
| 45 | `17, 19, 14, SONG_END, 14, 17, 19, 23, 26, 29, SONG_END};` | The numbers in this line are for note 14: `17`, note 15: `19`, note 16: `14`, note 17: `SONG_END` (255), note 18: `14`, note 19: `17`, note 20: `19`, note 21: `23`, note 22: `26`, note 23: `29`, note 24: `SONG_END` (255). |
| 47 | `static const unsigned char g_beats[] = {` | The table `g_beats`: Length of each note in beats. It never changes, so it lies in the ROM. Only this file can use it. |
| 48 | `2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2, 6, 0,` | The numbers in this line are for note 1: `2`, note 2: `2`, note 3: `2`, note 4: `3`, note 5: `1`, note 6: `2`, note 7: `4`, note 8: `2`, note 9: `2`, note 10: `2`, note 11: `2`, note 12: `3`, note 13: `1`, note 14: `2`, note 15: `2`, note 16: `6`, note 17: `0`. |
| 49 | `2, 2, 2, 2, 2, 8, 0};` | The numbers in this line are for note 18: `2`, note 19: `2`, note 20: `2`, note 21: `2`, note 22: `2`, note 23: `8`, note 24: `0`. |
| 51 | `void SoundInit(void) {` | The function `SoundInit` begins here. Stops all sound. |
| 52 | `g_left = 0;` | Puts `0` into `g_left`. `g_left`: Frames until the sound ends. |
| 53 | `g_note = SONG_OVER - 1;` | Puts `SONG_OVER - 1` into `g_note`. `g_note`: Next note of the song. `SONG_OVER` is `17`: First note of the sad song. |
| 54 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note. |
| 55 | `}` | The end of the function `SoundInit`. |
| 57 | `void __fastcall__ SoundPlay(unsigned char sound) {` | The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_STAR. |
| 58 | `TIA.audc0 = g_types[sound];` | Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise. |
| 59 | `g_pitch = g_pitches[sound];` | Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound. |
| 60 | `g_slide = g_slides[sound];` | Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound. |
| 61 | `g_left = g_lengths[sound];` | Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames. |
| 62 | `}` | The end of the function `SoundPlay`. |
| 64 | `void __fastcall__ SoundSong(unsigned char song) {` | The function `SoundSong` begins here. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 65 | `g_note = song;` | Puts `song` into `g_note`. `g_note`: Next note of the song. |
| 66 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note. |
| 67 | `}` | The end of the function `SoundSong`. |
| 73 | `static void __fastcall__ PlayNote(unsigned char pitch) {` | The function `PlayNote` begins here. Starts one note of the song, or a pause. It gets the number `pitch`: Pitch of the note, or PAUSE. |
| 74 | `TIA.audc1 = TONE_PURE;` | Puts `TONE_PURE` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_PURE` is `4`: Sound type of a pure tone. |
| 75 | `TIA.audf1 = pitch;` | Puts `pitch` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice. |
| 76 | `TIA.audv1 = pitch == PAUSE ? 0 : VOLUME_SONG;` | Puts `pitch == PAUSE ? 0 : VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `PAUSE` is `32`: A note without a tone. `VOLUME_SONG` is `8`: Loudness of the songs. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 77 | `g_note_left = g_beats[g_note] * BEAT;` | Puts `g_beats[g_note] * BEAT` into `g_note_left`. `g_note_left`: Frames until the next note. `g_beats`: Length of each note in beats. `g_note`: Next note of the song. `BEAT` is `7`: Frames in the shortest note. |
| 78 | `++g_note;` | Adds 1 to `g_note`. `g_note`: Next note of the song. |
| 79 | `}` | The end of the function `PlayNote`. |
| 84 | `static void NextNote(void) {` | The function `NextNote` begins here. Goes on to the next note, until the song ends. |
| 85 | `TIA.audv1 = 0;` | Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. |
| 86 | `if (g_notes[g_note] != SONG_END)` | Is `g_notes[g_note] != SONG_END` true? Then the next part runs. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. `SONG_END` is `255`: The end of a song. `!=` asks if both sides are different. |
| 87 | `PlayNote(g_notes[g_note]);` | Calls the function `PlayNote`: Starts one note of the song, or a pause. It gets `g_notes[g_note]`. After that, the program goes on here. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. |
| 88 | `}` | The end of the function `NextNote`. |
| 94 | `static void PlaySound(void) {` | The function `PlaySound` begins here. Plays one frame of the sound. |
| 95 | `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;` | Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 96 | `if (!g_left)` | Is `!g_left` true? Then the next part runs. `g_left`: Frames until the sound ends. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 97 | `return;` | Leaves the function now. |
| 98 | `--g_left;` | Takes 1 away from `g_left`. `g_left`: Frames until the sound ends. |
| 99 | `TIA.audf0 = g_pitch;` | Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound. |
| 100 | `g_pitch += g_slide;` | Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame. |
| 101 | `}` | The end of the function `PlaySound`. |
| 103 | `void SoundUpdate(void) {` | The function `SoundUpdate` begins here. Plays one frame of all sounds. |
| 104 | `if (g_note_left)` | Is `g_note_left` true? Then the next part runs. `g_note_left`: Frames until the next note. |
| 105 | `--g_note_left;` | Takes 1 away from `g_note_left`. `g_note_left`: Frames until the next note. |
| 106 | `else` | If not, the next part runs. |
| 107 | `NextNote();` | Calls the function `NextNote`: Goes on to the next note, until the song ends. After that, the program goes on here. |
| 108 | `PlaySound();` | Calls the function `PlaySound`: Plays one frame of the sound. After that, the program goes on here. |
| 109 | `}` | The end of the function `SoundUpdate`. |

#### File: [`sound.h`](0x001c_title/sound.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SOUND_H
#define SOUND_H

/** A hop to the next lane. */
#define SOUND_HOP 0
/** A star. */
#define SOUND_STAR 1
/** The last star of a level. */
#define SOUND_LAST 2
/** A rock hits the catcher. */
#define SOUND_HIT 3
/** One more life. */
#define SOUND_LIFE 4
/** A new level begins. */
#define SOUND_LEVEL 5

/** First note of the title song. */
#define SONG_TITLE 0
/** First note of the sad song. */
#define SONG_OVER 17

/**
 * @brief Stops all sound.
 */
void SoundInit(void);

/**
 * @brief Starts a sound, in place of the one playing.
 * @param sound Number of the sound, such as SOUND_STAR.
 */
void __fastcall__ SoundPlay(unsigned char sound);

/**
 * @brief Starts a song.
 * @param song Its first note, such as SONG_TITLE.
 */
void __fastcall__ SoundSong(unsigned char song);

/**
 * @brief Plays one frame of all sounds. Call it in every frame.
 */
void SoundUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SOUND_H` | Reads the rest of the file only if `SOUND_H` is not known yet. So nothing is read twice. |
| 8 | `#define SOUND_H` | Remembers that this file was read. From now on, `SOUND_H` is known. |
| 11 | `#define SOUND_HOP 0` | From now on, `SOUND_HOP` means `0`. A hop to the next lane. It needs no memory. |
| 13 | `#define SOUND_STAR 1` | From now on, `SOUND_STAR` means `1`. A star. It needs no memory. |
| 15 | `#define SOUND_LAST 2` | From now on, `SOUND_LAST` means `2`. The last star of a level. It needs no memory. |
| 17 | `#define SOUND_HIT 3` | From now on, `SOUND_HIT` means `3`. A rock hits the catcher. It needs no memory. |
| 19 | `#define SOUND_LIFE 4` | From now on, `SOUND_LIFE` means `4`. One more life. It needs no memory. |
| 21 | `#define SOUND_LEVEL 5` | From now on, `SOUND_LEVEL` means `5`. A new level begins. It needs no memory. |
| 24 | `#define SONG_TITLE 0` | From now on, `SONG_TITLE` means `0`. First note of the title song. It needs no memory. |
| 26 | `#define SONG_OVER 17` | From now on, `SONG_OVER` means `17`. First note of the sad song. It needs no memory. |
| 31 | `void SoundInit(void);` | Says that there is a function `SoundInit`. Its code is in another file. Stops all sound. |
| 37 | `void __fastcall__ SoundPlay(unsigned char sound);` | Says that there is a function `SoundPlay`. Its code is in another file. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_STAR. |
| 43 | `void __fastcall__ SoundSong(unsigned char song);` | Says that there is a function `SoundSong`. Its code is in another file. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 48 | `void SoundUpdate(void);` | Says that there is a function `SoundUpdate`. Its code is in another file. Plays one frame of all sounds. |
| 50 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f149  main
```

### `main` in `main.c`

#### Step 1 of 59, `main.c` line 14: `FrameBeginOverscan();`

```text
> stepWhile pc!=f134      frame 0  line 37  cycle 21
F149  jsr FrameBeginOverscan
A=F0  X=00  Y=00  SP=FB  PC=F134
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*4B*F1 FC F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f14c` to go on.

#### Step 2 of 59, `main.c` line 16: `ScreenShow(SCREEN_TITLE);`

```text
> stepWhile pc!=f1fd      frame 0  line 38  cycle 20
F14C  lda #$00
F14E  jsr ScreenShow
A=00  X=00  Y=00  SP=FB  PC=F1FD
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*50 F1 FC F0
```

- **What:** Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `ScreenShow` in `screen.c`

#### Step 3 of 59, `screen.c` line 139: `void __fastcall__ ScreenShow(unsigned char screen) {`

```text
> stepWhile pc!=f200      frame 0  line 38  cycle 50
F1FD  jsr pusha
F594  ldy c_sp
F596  beq $f59f
F598  dec c_sp
F59A  ldy #$00
F59C  sta (c_sp),y
F59E  rts
A=00  X=00  Y=00  SP=FB  PC=F200
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*FF*F1 50 F1 FC F0
```

- **What:** The function `ScreenShow` begins here. Shows a screen with text until the button is pressed. It gets the number `screen`: Number of the screen, such as SCREEN_TITLE.
- **RAM:** `c_sp` at `$90` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 4 of 59, `screen.c` line 140: `g_screen = screen;`

```text
> stepWhile pc!=f207      frame 0  line 38  cycle 61
F200  ldy #$00
F202  lda (c_sp),y
F204  sta g_screen
A=00  X=00  Y=00  SP=FB  PC=F207
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 FF F1 50 F1 FC F0
```

- **What:** Puts `screen` into `g_screen`. `g_screen`: Number of the screen.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 5 of 59, `screen.c` line 141: `g_ready = DEAF_TIME;`

```text
> stepWhile pc!=f20c      frame 0  line 38  cycle 67
F207  lda #$3c
F209  sta g_ready
A=3C  X=00  Y=00  SP=FB  PC=F20C
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*3C 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 FF F1 50 F1 FC F0
```

- **What:** Puts `DEAF_TIME` into `g_ready`. `g_ready`: Frames until the button works. `DEAF_TIME` is `60`: Frames in which the button does nothing.
- **RAM:** `g_ready` at `$B2` was 0 and is now **60**.
- **Picture:** There is no frame yet.

#### Step 6 of 59, `screen.c` line 142: `SoundSong(g_songs[screen]);`

```text
> stepWhile pc!=f353      frame 0  line 39  cycle 8
F20C  lda (c_sp),y
F20E  tay
F20F  lda g_songs,y
F212  jsr SoundSong
A=00  X=00  Y=00  SP=F9  PC=F353
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*14*F2 50 F1 FC F0
```

- **What:** Calls the function `SoundSong`: Starts a song. It gets `g_songs[screen]`. After that, the program goes on here. `g_songs`: Song of each screen.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f215` to go on.

#### Step 7 of 59, `screen.c` line 144: `Draw();`

```text
> stepWhile pc!=f2e6      frame 0  line 40  cycle 0
F215  jsr Draw
A=00  X=00  Y=00  SP=F9  PC=F2E6
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   55 F3*17 F2 50 F1 FC F0
```

- **What:** Calls the function `Draw`: Runs one frame of the screen. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `Draw` in `screen.c`

#### Step 8 of 59, `screen.c` line 117: `FrameWaitEnd();`

```text
> stepWhile pc!=f13e      frame 0  line 40  cycle 6
F2E6  jsr FrameWaitEnd
A=00  X=00  Y=00  SP=F7  PC=F13E
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *E8*F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f2e9` to go on.

#### Step 9 of 59, `screen.c` line 118: `FrameBegin();`

```text
> stepWhile pc!=f100      frame 1  line 17  cycle 52
F2E9  jsr FrameBegin
A=80  X=00  Y=00  SP=F7  PC=F100
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *EB F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 17 after the vertical sync, at pixel 88.

The program runs through lines that you know. Type `stepWhile pc!=f2ec` to go on.

#### Step 10 of 59, `screen.c` line 119: `SoundUpdate();`

```text
> stepWhile pc!=f363      frame 2  line 0  cycle 21
F2EC  jsr SoundUpdate
A=27  X=00  Y=00  SP=F7  PC=F363
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   1E F6 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *EE F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2ef` to go on.

#### Step 11 of 59, `screen.c` line 120: `BannerPlace();`

```text
> stepWhile pc!=f45a      frame 2  line 3  cycle 29
F2EF  jsr BannerPlace
A=00  X=00  Y=00  SP=F7  PC=F45A
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 70 F3  *F1 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 19.

The program runs through lines that you know. Type `stepWhile pc!=f2f2` to go on.

#### Step 12 of 59, `screen.c` line 121: `FrameWaitVisible();`

```text
> stepWhile pc!=f116      frame 2  line 8  cycle 15
F2F2  jsr FrameWaitVisible
A=20  X=01  Y=00  SP=F7  PC=F116
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 67 F4  *F4 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2f5` to go on.

#### Step 13 of 59, `screen.c` line 122: `DrawPicture();`

```text
> stepWhile pc!=f2d4      frame 2  line 34  cycle 12
F2F5  jsr DrawPicture
A=00  X=01  Y=00  SP=F7  PC=F2D4
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 18 F1  *F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `DrawPicture`: Draws all lines of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `screen.c`

#### Step 14 of 59, `screen.c` line 105: `FrameBeginPicture();`

```text
> stepWhile pc!=f11e      frame 2  line 34  cycle 18
F2D4  jsr FrameBeginPicture
A=00  X=01  Y=00  SP=F5  PC=F11E
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3*D6*F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2d7` to go on.

#### Step 15 of 59, `screen.c` line 106: `Space();`

```text
> stepWhile pc!=f221      frame 2  line 34  cycle 41
F2D7  jsr Space
A=00  X=01  Y=00  SP=F5  PC=F221
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3*D9 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 55.

### `Space` in `screen.c`

#### Step 16 of 59, `screen.c` line 47: `unsigned char lines = SPACE_LINES;`

```text
> stepWhile pc!=f226      frame 2  line 34  cycle 47
F221  lda #$0e
F223  sta M0001
A=0E  X=01  Y=00  SP=F5  PC=F226
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00*0E 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 D9 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Makes a small variable `lines` for this function only, and puts `SPACE_LINES` into it. `SPACE_LINES` is `14`: Scanlines above the text and between its lines.
- **RAM:** `M0001` at `$B4` was 0 and is now **14**.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 73.

#### Step 17 of 59, `screen.c` line 48: `while (--lines)`

```text
> stepWhile pc!=f229      frame 2  line 34  cycle 59
F226  jmp $f22d
F22D  dec M0001
F230  bne $f229
A=0E  X=01  Y=00  SP=F5  PC=F229
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00*0D 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 D9 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Repeats the next part while `--lines` is true, so not 0.
- **RAM:** `M0001` at `$B4` was 14 and is now **13**.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 109.

#### Step 18 of 59, `screen.c` line 49: `TIA.wsync = 0;`

```text
> stepWhile pc!=f22d      frame 2  line 35  cycle 0
F229  lda #$00
F22B  sta wsync
A=00  X=01  Y=00  SP=F5  PC=F22D
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 0D 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 D9 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 35 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f232` to go on.

#### Step 19 of 59, `screen.c` line 50: `}`

```text
> stepWhile pc!=f2da      frame 2  line 47  cycle 14
F232  rts
A=00  X=01  Y=00  SP=F7  PC=F2DA
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3 D9 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** The end of the function `Space`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 47 after the vertical sync, in the dark part at the left.

#### Step 20 of 59, `screen.c` line 107: `DrawWords();`

```text
> stepWhile pc!=f243      frame 2  line 47  cycle 20
F2DA  jsr DrawWords
A=00  X=01  Y=00  SP=F5  PC=F243
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E 99 F3*DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `DrawWords`: Draws the two words of the screen. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 47 after the vertical sync, in the dark part at the left.

### `DrawWords` in `screen.c`

#### Step 21 of 59, `screen.c` line 65: `Color(COLOR_FIRST);`

```text
> stepWhile pc!=f233      frame 2  line 47  cycle 28
F243  lda #$1e
F245  jsr Color
A=1E  X=01  Y=00  SP=F3  PC=F233
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D 00   00 00 00 0E*47*F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Color`: Colors the text. It gets `COLOR_FIRST`. After that, the program goes on here. `COLOR_FIRST` is `0x1E`: Color of the first word.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 47 after the vertical sync, at pixel 16.

### `Color` in `screen.c`

#### Step 22 of 59, `screen.c` line 56: `static void __fastcall__ Color(unsigned char color) {`

```text
> stepWhile pc!=f236      frame 2  line 47  cycle 58
F233  jsr pusha
F594  ldy c_sp
F596  beq $f59f
F598  dec c_sp
F59A  ldy #$00
F59C  sta (c_sp),y
F59E  rts
A=1E  X=01  Y=00  SP=F3  PC=F236
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *EE 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00*1E 00   00 00*35*F2 47 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** The function `Color` begins here. Colors the text. It gets the number `color`: The color.
- **RAM:** `c_sp` at `$90` was 239 and is now **238**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 47 after the vertical sync, at pixel 106.

#### Step 23 of 59, `screen.c` line 57: `TIA.colup0 = color;`

```text
> stepWhile pc!=f23c      frame 2  line 47  cycle 68
F236  ldy #$00
F238  lda (c_sp),y
F23A  sta colup0
A=1E  X=01  Y=00  SP=F3  PC=F23C
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EE 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1E 00   00 00 35 F2 47 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Puts `color` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$1E`.
- **Picture:** The beam is in line 47 after the vertical sync, at pixel 136.

#### Step 24 of 59, `screen.c` line 58: `TIA.colup1 = color;`

```text
> stepWhile pc!=f240      frame 2  line 48  cycle 0
F23C  lda (c_sp),y
F23E  sta colup1
A=1E  X=01  Y=00  SP=F3  PC=F240
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EE 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1E 00   00 00 35 F2 47 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Puts `color` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$1E`.
- **Picture:** The beam is in line 48 after the vertical sync, in the dark part at the left.

#### Step 25 of 59, `screen.c` line 59: `}`

```text
> stepWhile pc!=f248      frame 2  line 48  cycle 17
F240  jmp incsp1
F544  inc c_sp
F546  bne $f54a
F54A  rts
A=1E  X=01  Y=00  SP=F5  PC=F248
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1E 00   00 00 35 F2 47 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** The end of the function `Color`.
- **RAM:** `c_sp` at `$90` was 238 and is now **239**.
- **Picture:** The beam is in line 48 after the vertical sync, in the dark part at the left.

#### Step 26 of 59, `screen.c` line 66: `TextWord(g_firsts[g_screen]);`

```text
> stepWhile pc!=f435      frame 2  line 48  cycle 31
F248  ldy g_screen
F24B  lda g_firsts,y
F24E  jsr TextWord
A=06  X=01  Y=00  SP=F3  PC=F435
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   EF 00 00 00 00 00 00 00   02 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 1E 00   00 00 35 F2*50 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `g_firsts[g_screen]`. After that, the program goes on here. `g_firsts`: First word of each screen. `g_screen`: Number of the screen.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 48 after the vertical sync, at pixel 25.

The program runs through lines that you know. Type `stepWhile pc!=f251` to go on.

#### Step 27 of 59, `screen.c` line 67: `Space();`

```text
> stepWhile pc!=f221      frame 2  line 62  cycle 29
F251  jsr Space
A=0C  X=00  Y=00  SP=F3  PC=F221
$80  50 F0 60 F0 68 F0 70 F0   78 F0 50 F0 00 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 0C 00   E6 F3 46 F4*53 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 62 after the vertical sync, at pixel 19.

The program runs through lines that you know. Type `stepWhile pc!=f254` to go on.

#### Step 28 of 59, `screen.c` line 68: `BannerDrawTall();`

```text
> stepWhile pc!=f4bd      frame 2  line 75  cycle 20
F254  jsr BannerDrawTall
A=00  X=00  Y=00  SP=F3  PC=F4BD
$80  50 F0 60 F0 68 F0 70 F0   78 F0 50 F0 00 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 0C 00   E6 F3 46 F4*56 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 75 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f257` to go on.

#### Step 29 of 59, `screen.c` line 69: `Color(COLOR_SECOND);`

```text
> stepWhile pc!=f233      frame 2  line 92  cycle 24
F257  lda #$9c
F259  jsr Color
A=9C  X=66  Y=00  SP=F3  PC=F233
$80  50 F0 60 F0 68 F0 70 F0   78 F0 50 F0 FF 66 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 0C 00   E6 F3 BF F4*5B F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x9C`: Color of the second word.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 92 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f25c` to go on.

#### Step 30 of 59, `screen.c` line 70: `TextWord(g_seconds[g_screen]);`

```text
> stepWhile pc!=f435      frame 2  line 93  cycle 27
F25C  ldy g_screen
F25F  lda g_seconds,y
F262  jsr TextWord
A=0C  X=66  Y=00  SP=F3  PC=F435
$80  50 F0 60 F0 68 F0 70 F0   78 F0 50 F0 FF 66 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 9C 00   E6 F3 35 F2*64 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `g_seconds[g_screen]`. After that, the program goes on here. `g_seconds`: Second word of each screen. `g_screen`: Number of the screen.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 93 after the vertical sync, at pixel 13.

The program runs through lines that you know. Type `stepWhile pc!=f265` to go on.

#### Step 31 of 59, `screen.c` line 71: `Space();`

```text
> stepWhile pc!=f221      frame 2  line 107  cycle 31
F265  jsr Space
A=0C  X=00  Y=00  SP=F3  PC=F221
$80  80 F0 70 F0 68 F0 80 F0   88 F0 50 F0 FF 66 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 12 00   E6 F3 46 F4*67 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 107 after the vertical sync, at pixel 25.

The program runs through lines that you know. Type `stepWhile pc!=f268` to go on.

#### Step 32 of 59, `screen.c` line 72: `BannerDrawTall();`

```text
> stepWhile pc!=f4bd      frame 2  line 120  cycle 17
F268  jmp BannerDrawTall
A=00  X=00  Y=00  SP=F5  PC=F4BD
$80  80 F0 70 F0 68 F0 80 F0   88 F0 50 F0 FF 66 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 12 00   E6 F3 46 F4 67 F2 DC F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 120 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2dd` to go on.

#### Step 33 of 59, `screen.c` line 108: `DrawScore();`

```text
> stepWhile pc!=f26b      frame 2  line 137  cycle 22
F2DD  jsr DrawScore
A=00  X=66  Y=00  SP=F5  PC=F26B
$80  80 F0 70 F0 68 F0 80 F0   88 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 12 00   E6 F3 46 F4 BF F4*DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `DrawScore`: Draws the score. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 137 after the vertical sync, in the dark part at the left.

### `DrawScore` in `screen.c`

#### Step 34 of 59, `screen.c` line 79: `const unsigned char* score = g_screen ? g_score : g_best;`

```text
> stepWhile pc!=f281      frame 2  line 137  cycle 41
F26B  lda g_screen
F26E  beq $f277
F277  lda #$ae
F279  ldx #$00
F27B  sta $00b5
F27E  stx $00b6
A=AE  X=00  Y=00  SP=F5  PC=F281
$80  80 F0 70 F0 68 F0 80 F0   88 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00*AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 12 00   E6 F3 46 F4 BF F4 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Makes a pointer `score` for this function only. It holds the address of a table: `g_screen ? g_score : g_best`.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 137 after the vertical sync, at pixel 55.

#### Step 35 of 59, `screen.c` line 80: `Color(COLOR_TEXT);`

```text
> stepWhile pc!=f233      frame 2  line 137  cycle 49
F281  lda #$0e
F283  jsr Color
A=0E  X=00  Y=00  SP=F3  PC=F233
$80  80 F0 70 F0 68 F0 80 F0   88 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 12 00   E6 F3 46 F4*85*F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Color`: Colors the text. It gets `COLOR_TEXT`. After that, the program goes on here. `COLOR_TEXT` is `0x0E`: Color of all other text.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 137 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f286` to go on.

#### Step 36 of 59, `screen.c` line 81: `TextWord(TEXT_EMPTY);`

```text
> stepWhile pc!=f435      frame 2  line 138  cycle 46
F286  lda #$00
F288  jsr TextWord
A=00  X=00  Y=00  SP=F3  PC=F435
$80  80 F0 70 F0 68 F0 80 F0   88 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 0E 00   E6 F3 35 F2*8A F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 138 after the vertical sync, at pixel 70.

The program runs through lines that you know. Type `stepWhile pc!=f28b` to go on.

#### Step 37 of 59, `screen.c` line 82: `g_text_place = 2;`

```text
> stepWhile pc!=f290      frame 2  line 152  cycle 44
F28B  lda #$02
F28D  sta g_text_place
A=02  X=00  Y=00  SP=F5  PC=F290
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E*02 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 8A F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Puts `2` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10.
- **RAM:** `g_text_place` at `$BC` was 12 and is now **2**.
- **Picture:** The beam is in line 152 after the vertical sync, at pixel 64.

#### Step 38 of 59, `screen.c` line 83: `TextDigits(score[1]);`

```text
> stepWhile pc!=f41b      frame 2  line 152  cycle 71
F290  lda $00b5
F293  ldx $00b6
F296  ldy #$01
F298  sta ptr1
F29A  stx $99
F29C  lda (ptr1),y
F29E  jsr TextDigits
A=00  X=00  Y=01  SP=F3  PC=F41B
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00  *AE 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 02 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4*A0 F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextDigits`: Puts two digits into the banner. It gets `score[1]`. After that, the program goes on here.
- **RAM:** `ptr1` at `$98` was 139 and is now **174**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 152 after the vertical sync, at pixel 145.

The program runs through lines that you know. Type `stepWhile pc!=f2a1` to go on.

#### Step 39 of 59, `screen.c` line 84: `TextDigits(score[0]);`

```text
> stepWhile pc!=f41b      frame 2  line 157  cycle 49
F2A1  lda $00b6
F2A4  sta $99
F2A6  lda $00b5
F2A9  sta ptr1
F2AB  ldy #$00
F2AD  lda (ptr1),y
F2AF  jsr TextDigits
A=00  X=00  Y=00  SP=F3  PC=F41B
$80  50 F0 00 F0 00 F0 50 F0   50 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00  *AE 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 06 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4*B1 F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextDigits`: Puts two digits into the banner. It gets `score[0]`. After that, the program goes on here.
- **RAM:** `ptr1` at `$98` was 133 and is now **174**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 157 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f2b2` to go on.

#### Step 40 of 59, `screen.c` line 85: `Space();`

```text
> stepWhile pc!=f221      frame 2  line 162  cycle 6
F2B2  jsr Space
A=F0  X=00  Y=00  SP=F3  PC=F221
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0A 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4*B4 F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 162 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2b5` to go on.

#### Step 41 of 59, `screen.c` line 86: `BannerDraw();`

```text
> stepWhile pc!=f48f      frame 2  line 175  cycle 17
F2B5  jmp BannerDraw
A=00  X=00  Y=00  SP=F5  PC=F48F
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0A 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4 B4 F2 DF F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 175 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2e0` to go on.

#### Step 42 of 59, `screen.c` line 109: `DrawFire();`

```text
> stepWhile pc!=f2b8      frame 2  line 184  cycle 22
F2E0  jsr DrawFire
A=00  X=3C  Y=00  SP=F5  PC=F2B8
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0A 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4 91 F4*E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `DrawFire`: Draws the word FIRE, which blinks when the button works. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 184 after the vertical sync, in the dark part at the left.

### `DrawFire` in `screen.c`

#### Step 43 of 59, `screen.c` line 93: `if (!g_ready && (g_time & BLINK))`

```text
> stepWhile pc!=f2cb      frame 2  line 184  cycle 34
F2B8  lda g_ready
F2BB  bne $f2c4
F2C4  lda #$00
F2C6  jmp $f2cb
A=00  X=3C  Y=00  SP=F5  PC=F2CB
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0A 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4 91 F4 E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Is `!g_ready && (g_time & BLINK)` true? Then the next part runs. `g_ready`: Frames until the button works. `g_time`: Counts all frames. `BLINK` is `0x20`: Bit of the time that makes a word blink.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 184 after the vertical sync, at pixel 34.

#### Step 44 of 59, `screen.c` line 96: `TextWord(TEXT_EMPTY);`

```text
> stepWhile pc!=f435      frame 2  line 184  cycle 40
F2CB  jsr TextWord
A=00  X=3C  Y=00  SP=F3  PC=F435
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0A 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4*CD*F2 E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 184 after the vertical sync, at pixel 52.

The program runs through lines that you know. Type `stepWhile pc!=f2ce` to go on.

#### Step 45 of 59, `screen.c` line 97: `Space();`

```text
> stepWhile pc!=f221      frame 2  line 198  cycle 38
F2CE  jsr Space
A=0C  X=00  Y=00  SP=F3  PC=F221
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4*D0 F2 E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 198 after the vertical sync, at pixel 46.

The program runs through lines that you know. Type `stepWhile pc!=f2d1` to go on.

#### Step 46 of 59, `screen.c` line 98: `BannerDraw();`

```text
> stepWhile pc!=f48f      frame 2  line 211  cycle 17
F2D1  jmp BannerDraw
A=00  X=00  Y=00  SP=F5  PC=F48F
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 D0 F2 E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 211 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2e3` to go on.

#### Step 47 of 59, `screen.c` line 110: `FrameEndPicture();`

```text
> stepWhile pc!=f128      frame 2  line 220  cycle 19
F2E3  jmp FrameEndPicture
A=00  X=00  Y=00  SP=F7  PC=F128
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 220 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2f8` to go on.

#### Step 48 of 59, `screen.c` line 123: `FrameBeginOverscan();`

```text
> stepWhile pc!=f134      frame 2  line 227  cycle 17
F2F8  jsr FrameBeginOverscan
A=02  X=00  Y=00  SP=F7  PC=F134
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1  *FA F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f2fb` to go on.

#### Step 49 of 59, `screen.c` line 124: `++g_time;`

```text
> stepWhile pc!=f2fe      frame 2  line 228  cycle 18
F2FB  inc g_time
A=24  X=00  Y=00  SP=F9  PC=F2FE
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2 17 F2 50 F1 FC F0
```

- **What:** Adds 1 to `g_time`. `g_time`: Counts all frames.
- **RAM:** `g_time` at `$AA` was 0 and is now **1**.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 50 of 59, `screen.c` line 125: `}`

```text
> stepWhile pc!=f218      frame 2  line 228  cycle 24
F2FE  rts
A=24  X=00  Y=00  SP=FB  PC=F218
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2 17 F2 50 F1 FC F0
```

- **What:** The end of the function `Draw`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 4.

#### Step 51 of 59, `screen.c` line 145: `} while (!IsStarted());`

```text
> stepWhile pc!=f2ff      frame 2  line 228  cycle 30
F218  jsr IsStarted
A=24  X=00  Y=00  SP=F9  PC=F2FF
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2*1A F2 50 F1 FC F0
```

- **What:** The end of the loop. While `!IsStarted()` is true, it goes back to `do`. `IsStarted`: Checks if the player starts.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 22.

### `IsStarted` in `screen.c`

#### Step 52 of 59, `screen.c` line 132: `if (g_ready) {`

```text
> stepWhile pc!=f304      frame 2  line 228  cycle 36
F2FF  lda g_ready
F302  beq $f30b
A=3C  X=00  Y=00  SP=F9  PC=F304
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00   00 00 3C 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2 50 F1 FC F0
```

- **What:** Is `g_ready` true? Then the next part runs. `g_ready`: Frames until the button works.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 40.

#### Step 53 of 59, `screen.c` line 133: `--g_ready;`

```text
> stepWhile pc!=f307      frame 2  line 228  cycle 42
F304  dec g_ready
A=3C  X=00  Y=00  SP=F9  PC=F307
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00   00 00*3B 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2 50 F1 FC F0
```

- **What:** Takes 1 away from `g_ready`. `g_ready`: Frames until the button works.
- **RAM:** `g_ready` at `$B2` was 60 and is now **59**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 58.

#### Step 54 of 59, `screen.c` line 134: `return 0;`

```text
> stepWhile pc!=f21b      frame 2  line 228  cycle 52
F307  ldx #$00
F309  txa
F30A  rts
A=00  X=00  Y=00  SP=FB  PC=F21B
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00   00 00 3B 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2 50 F1 FC F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 88.

#### Step 55 of 59, `screen.c` line 145: `} while (!IsStarted());`

```text
> stepWhile pc!=f215      frame 2  line 228  cycle 57
F21B  tax
F21C  beq $f215
A=00  X=00  Y=00  SP=FB  PC=F215
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 01 00 00 00 00 00   00 00 3B 00 00 AE 00 00   00 00 01 0E 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 06 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2 50 F1 FC F0
```

- **What:** The end of the loop. While `!IsStarted()` is true, it goes back to `do`. `IsStarted`: Checks if the player starts.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 103.

---

**Hold the button on the title screen.** Start the program again, and type:

```text
> stepWhile pc!=f1fd  ScreenShow
> joy0Fire 0  button is held
> stepWhile pc!=f2c9  here the steps begin
```

#### Step 56 of 59, `screen.c` line 94: `TextWord(TEXT_FIRE);`

```text
> stepWhile pc!=f2cb      frame 62  line 184  cycle 39
F2C9  lda #$12
A=12  X=3C  Y=00  SP=F5  PC=F2CB
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 3C 00 00 00 00 00   00 00 00 00 00 AE 00 00   00 00 04 06 0A 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   E6 F3 31 F4 91 F4 E2 F2   F7 F2 17 F2 50 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_FIRE`. After that, the program goes on here. `TEXT_FIRE` is `18`: The word FIRE.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 184 after the vertical sync, at pixel 49.

The program runs through lines that you know. Type `stepWhile pc!=f30b` to go on.

#### Step 57 of 59, `screen.c` line 136: `return !(TIA.inpt4 & BUTTON_UP);`

```text
> stepWhile pc!=f21b      frame 62  line 228  cycle 57
F30B  lda inpt4
F30D  and #$80
F30F  jmp booleq
F551  bne ret0
F553  ldx #$00
F555  lda #$01
F557  rts
A=01  X=00  Y=00  SP=FB  PC=F21B
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   EF 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 3D 00 00 00 00 00   00 00 00 00 00 AE 00 00   00 00 04 06 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2 50 F1 FC F0
```

- **What:** Leaves the function and gives back `!(TIA.inpt4 & BUTTON_UP)`. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 103.

The program runs through lines that you know. Type `stepWhile pc!=f21e` to go on.

#### Step 58 of 59, `screen.c` line 146: `}`

```text
> stepWhile pc!=f151      frame 62  line 229  cycle 2
F21E  jmp incsp1
F544  inc c_sp
F546  bne $f54a
F54A  rts
A=01  X=01  Y=00  SP=FD  PC=F151
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00  *F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 3D 00 00 00 00 00   00 00 00 00 00 AE 00 00   00 00 04 06 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2 50 F1 FC F0
```

- **What:** The end of the function `ScreenShow`.
- **RAM:** `c_sp` at `$90` was 239 and is now **240**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 59 of 59, `main.c` line 17: `ScreenShow(SCREEN_OVER);`

```text
> stepWhile pc!=f1fd      frame 62  line 229  cycle 10
F151  lda #$01
F153  jsr ScreenShow
A=01  X=01  Y=00  SP=FB  PC=F1FD
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 3D 00 00 00 00 00   00 00 00 00 00 AE 00 00   00 00 04 06 0C 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 00   E6 F3 46 F4 91 F4 2A F1   FA F2 1A F2*55 F1 FC F0
```

- **What:** Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_OVER`. After that, the program goes on here. `SCREEN_OVER` is `1`: The end of a game.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

### Lines that did not run

These lines never ran in our recordings:

- `main.c` line 18: `}`
- `score.c` line 23: `g_score[0] = 0;`
- `score.c` line 24: `g_score[1] = 0;`
- `score.c` line 25: `g_level = 0;`
- `score.c` line 26: `g_lives = LIVES_START;`
- `score.c` line 27: `}`
- `score.c` line 53: `if (g_score[1] < g_best[1])`
- `score.c` line 54: `return;`
- `score.c` line 55: `if (g_score[1] == g_best[1] && g_score[0] < g_best[0])`
- `score.c` line 56: `return;`
- `score.c` line 57: `g_best[0] = g_score[0];`
- `score.c` line 58: `g_best[1] = g_score[1];`
- `score.c` line 59: `}`

---

[Back to Week 28](WEEK28.md) | [All weeks](../README.md#syllabus)

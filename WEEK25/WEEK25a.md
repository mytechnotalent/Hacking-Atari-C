# Week 25a: Every Line and Every Step in Stella

This is the second notebook of [Week 25](WEEK25.md), *Points: Counting in Decimal*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 25 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK25-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$8E` `g_decimal`, `$AA` `g_button`, `$AC` `g_score`, `$AE` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 694 lines, in the folder [`0x0019_score`](0x0019_score). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                              | **What it is**                                        | **This week**                                                     |
| ------------------------------------- | ----------------------------------------------------- | ----------------------------------------------------------------- |
| [`main.c`](0x0019_score/main.c)       | The main loop. Here the program begins                | new or changed: `CheckButton`, `DrawScore`, `DrawPicture`, `main` |
| [`decimal.h`](0x0019_score/decimal.h) | The names in `decimal.s` that other files may use     | new                                                               |
| [`decimal.s`](0x0019_score/decimal.s) | Adds decimal numbers, in assembly                     | new                                                               |
| [`score.c`](0x0019_score/score.c)     | The score and the lives                               | new                                                               |
| [`score.h`](0x0019_score/score.h)     | The names in `score.c` that other files may use       | new                                                               |
| [`text.c`](0x0019_score/text.c)       | Words on the screen                                   | new or changed: some lines                                        |
| [`text.h`](0x0019_score/text.h)       | The names in `text.c` that other files may use        | new or changed: some lines                                        |
| [`banner.h`](0x0019_score/banner.h)   | The names in `banner.s` that other files may use      | same as before                                                    |
| [`banner.s`](0x0019_score/banner.s)   | Draws a line of text or the score, in assembly        | same as before                                                    |
| [`font.s`](0x0019_score/font.s)       | The pictures of the letters and digits                | same as before                                                    |
| [`frame.c`](0x0019_score/frame.c)     | Vertical sync, vertical blank, overscan and the timer | same as before                                                    |
| [`frame.h`](0x0019_score/frame.h)     | The names in `frame.c` that other files may use       | same as before                                                    |
| [`place.s`](0x0019_score/place.s)     | Places a sprite, in assembly                          | same as before                                                    |

#### File: [`main.c`](0x0019_score/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "score.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the word. */
#define LINES_ABOVE 70
/** Scanlines between the word and the score. */
#define LINES_BETWEEN 20
/** Color of the text, white. */
#define COLOR_TEXT 0x0E
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Points for one press of the button. */
#define PRESS_POINTS 0x25

/** The button in the frame before. */
static unsigned char g_button;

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
 * @brief Gives points once for each press of the button.
 */
static void CheckButton(void) {
    unsigned char button = TIA.inpt4 & BUTTON_UP;
    if (!button && g_button)
        ScoreAdd(PRESS_POINTS);
    g_button = button;
}

/**
 * @brief Draws the four digits of the score.
 */
static void DrawScore(void) {
    TextWord(TEXT_EMPTY);
    g_text_place = 2;
    TextDigits(g_score[1]);
    TextDigits(g_score[0]);
    BannerDrawTall();
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    TextWord(TEXT_SCORE);
    BannerDraw();
    Skip(LINES_BETWEEN);
    DrawScore();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        CheckButton();
        FrameWaitEnd();
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "banner.h"` | Brings in `banner.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 14 | `#define LINES_ABOVE 70` | From now on, `LINES_ABOVE` means `70`. Scanlines above the word. It needs no memory. |
| 16 | `#define LINES_BETWEEN 20` | From now on, `LINES_BETWEEN` means `20`. Scanlines between the word and the score. It needs no memory. |
| 18 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of the text, white. It needs no memory. |
| 20 | `#define BUTTON_UP 0x80` | From now on, `BUTTON_UP` means `0x80`. Button bit, 0 while pressed. It needs no memory. |
| 22 | `#define PRESS_POINTS 0x25` | From now on, `PRESS_POINTS` means `0x25`. Points for one press of the button. It needs no memory. |
| 25 | `static unsigned char g_button;` | The variable `g_button`: The button in the frame before. It lies in the RAM. Only this file can use it. |
| 31 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 32 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 33 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 34 | `--lines;` | Takes 1 away from `lines`. |
| 35 | `}` | The end of the loop, back to its beginning. |
| 36 | `}` | The end of the function `Skip`. |
| 41 | `static void CheckButton(void) {` | The function `CheckButton` begins here. Gives points once for each press of the button. |
| 42 | `unsigned char button = TIA.inpt4 & BUTTON_UP;` | Makes a small variable `button` for this function only, and puts `TIA.inpt4 & BUTTON_UP` into it. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed. `&` keeps only the bits that are 1 on both sides. |
| 43 | `if (!button && g_button)` | Is `!button && g_button` true? Then the next part runs. `g_button`: The button in the frame before. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 44 | `ScoreAdd(PRESS_POINTS);` | Calls the function `ScoreAdd`: Adds points. It gets `PRESS_POINTS`. After that, the program goes on here. `PRESS_POINTS` is `0x25`: Points for one press of the button. |
| 45 | `g_button = button;` | Puts `button` into `g_button`. `g_button`: The button in the frame before. |
| 46 | `}` | The end of the function `CheckButton`. |
| 51 | `static void DrawScore(void) {` | The function `DrawScore` begins here. Draws the four digits of the score. |
| 52 | `TextWord(TEXT_EMPTY);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text. |
| 53 | `g_text_place = 2;` | Puts `2` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 54 | `TextDigits(g_score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[1]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 55 | `TextDigits(g_score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[0]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 56 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 57 | `}` | The end of the function `DrawScore`. |
| 62 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 63 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 64 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `70`: Scanlines above the word. |
| 65 | `TextWord(TEXT_SCORE);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_SCORE`. After that, the program goes on here. `TEXT_SCORE` is `6`: The word SCORE. |
| 66 | `BannerDraw();` | Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here. |
| 67 | `Skip(LINES_BETWEEN);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_BETWEEN`. After that, the program goes on here. `LINES_BETWEEN` is `20`: Scanlines between the word and the score. |
| 68 | `DrawScore();` | Calls the function `DrawScore`: Draws the four digits of the score. After that, the program goes on here. |
| 69 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 70 | `}` | The end of the function `DrawPicture`. |
| 75 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 76 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text, white. |
| 77 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text, white. |
| 78 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 79 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 80 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 81 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 82 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 83 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 84 | `CheckButton();` | Calls the function `CheckButton`: Gives points once for each press of the button. After that, the program goes on here. |
| 85 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 86 | `}` | The end of the loop, back to its beginning. |
| 87 | `}` | The end of the function `main`. |

#### File: [`decimal.h`](0x0019_score/decimal.h)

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

#### File: [`decimal.s`](0x0019_score/decimal.s)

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

#### File: [`score.c`](0x0019_score/score.c)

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
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "decimal.h"` | Brings in `decimal.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#define DIGITS_FULL 0x99` | From now on, `DIGITS_FULL` means `0x99`. Two digits that cannot grow. It needs no memory. |
| 14 | `unsigned char g_score[2];` | The table `g_score`: Last two digits of the score, and first two digits. It lies in the RAM. |
| 19 | `static void AddHundred(void) {` | The function `AddHundred` begins here. Adds 1 to the first two digits of the score. |
| 20 | `if (g_score[1] == DIGITS_FULL) {` | Is `g_score[1] == DIGITS_FULL` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. `==` asks if both sides are the same. |
| 21 | `g_score[0] = DIGITS_FULL;` | Puts `DIGITS_FULL` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. |
| 22 | `return;` | Leaves the function now. |
| 23 | `}` | The end of this part. |
| 24 | `g_decimal = g_score[1];` | Puts `g_score[1]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 25 | `g_score[1] = DecimalAdd(1);` | Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 26 | `}` | The end of the function `AddHundred`. |
| 28 | `void __fastcall__ ScoreAdd(unsigned char points) {` | The function `ScoreAdd` begins here. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 29 | `g_decimal = g_score[0];` | Puts `g_score[0]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 30 | `points = DecimalAdd(points);` | Puts `DecimalAdd(points)` into `points`. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 31 | `if (points < g_score[0]) {` | Is `points < g_score[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. |
| 32 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 33 | `AddHundred();` | Calls the function `AddHundred`: Adds 1 to the first two digits of the score. After that, the program goes on here. |
| 34 | `return;` | Leaves the function now. |
| 35 | `}` | The end of this part. |
| 36 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 37 | `}` | The end of the function `ScoreAdd`. |

#### File: [`score.h`](0x0019_score/score.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SCORE_H
#define SCORE_H

/** Last two digits of the score, and first two digits. */
extern unsigned char g_score[];

/**
 * @brief Adds points.
 * @param points Two digits, such as 0x25 for 25.
 */
void __fastcall__ ScoreAdd(unsigned char points);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SCORE_H` | Reads the rest of the file only if `SCORE_H` is not known yet. So nothing is read twice. |
| 8 | `#define SCORE_H` | Remembers that this file was read. From now on, `SCORE_H` is known. |
| 11 | `extern unsigned char g_score[];` | The table `g_score`: Last two digits of the score, and first two digits. It is made in another file. This line only says that it exists. |
| 17 | `void __fastcall__ ScoreAdd(unsigned char points);` | Says that there is a function `ScoreAdd`. Its code is in another file. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 19 | `#endif` | The end of `#ifndef`. |

#### File: [`text.c`](0x0019_score/text.c)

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
    10, 12, 16, 23, 15, 20}; /* SCORE */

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
| 19 | `10, 12, 16, 23, 15, 20}; /* SCORE */` | The numbers in this line are for entry 6: `10`, entry 7: `12`, entry 8: `16`, entry 9: `23`, entry 10: `15`, entry 11: `20`. The comment says what it is: SCORE. |
| 21 | `void __fastcall__ TextLetter(unsigned char letter) {` | The function `TextLetter` begins here. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 22 | `g_banner[g_text_place] = letter << 3;` | Puts `letter << 3` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 23 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 24 | `g_banner[g_text_place] = (unsigned)g_font >> 8;` | Puts `(unsigned)g_font >> 8` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `g_font`: Table of the letters, on a page of its own. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 25 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 26 | `}` | The end of the function `TextLetter`. |
| 28 | `void __fastcall__ TextDigits(unsigned char digits) {` | The function `TextDigits` begins here. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 29 | `TextLetter(digits >> 4);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits >> 4`. After that, the program goes on here. `>> 4` moves all bits 4 to the right. That divides by 16. |
| 30 | `TextLetter(digits & 0x0F);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits & 0x0F`. After that, the program goes on here. `&` keeps only the bits that are 1 on both sides. |
| 31 | `}` | The end of the function `TextDigits`. |
| 33 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_SCORE. |
| 34 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 35 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 36 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 37 | `++word;` | Adds 1 to `word`. |
| 38 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 39 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x0019_score/text.h)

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

/** An empty text. */
#define TEXT_EMPTY 0
/** The word SCORE. */
#define TEXT_SCORE 6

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
 *             TEXT_SCORE.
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
| 14 | `#define TEXT_EMPTY 0` | From now on, `TEXT_EMPTY` means `0`. An empty text. It needs no memory. |
| 16 | `#define TEXT_SCORE 6` | From now on, `TEXT_SCORE` means `6`. The word SCORE. It needs no memory. |
| 19 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 25 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 31 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 38 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_SCORE. |
| 40 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x0019_score/banner.h)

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

#### File: [`banner.s`](0x0019_score/banner.s)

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

#### File: [`font.s`](0x0019_score/font.s)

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
  .byte     $66, $66, $66, $6E, $7E, $76, $66, $66              ; N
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
| 36 | `.byte $66, $66, $66, $6E, $7E, $76, $66, $66` | These numbers go straight into the ROM: `$66, $66, $66, $6E, $7E, $76, $66, $66`. This is the picture of the sign: N. The bottom row comes first. |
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

#### File: [`frame.c`](0x0019_score/frame.c)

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

#### File: [`frame.h`](0x0019_score/frame.h)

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

#### File: [`place.s`](0x0019_score/place.s)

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f1b5  main
```

### `main` in `main.c`

#### Step 1 of 44, `main.c` line 76: `TIA.colup0 = COLOR_TEXT;`

```text
> stepWhile pc!=f1b9      frame 0  line 37  cycle 20
F1B5  lda #$0e
F1B7  sta colup0
A=0E  X=00  Y=00  SP=FD  PC=F1B9
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 FC F0
```

- **What:** Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 2 of 44, `main.c` line 77: `TIA.colup1 = COLOR_TEXT;`

```text
> stepWhile pc!=f1bb      frame 0  line 37  cycle 23
F1B9  sta colup1
A=0E  X=00  Y=00  SP=FD  PC=F1BB
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 FC F0
```

- **What:** Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 3 of 44, `main.c` line 79: `FrameBegin();`

```text
> stepWhile pc!=f100      frame 0  line 37  cycle 29
F1BB  jsr FrameBegin
A=0E  X=00  Y=00  SP=FB  PC=F100
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*BD*F1 FC F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f1be` to go on.

#### Step 4 of 44, `main.c` line 80: `BannerPlace();`

```text
> stepWhile pc!=f28f      frame 1  line 0  cycle 21
F1BE  jsr BannerPlace
A=27  X=00  Y=00  SP=FB  PC=F28F
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*C0 F1 FC F0
```

- **What:** Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1c1` to go on.

#### Step 5 of 44, `main.c` line 81: `FrameWaitVisible();`

```text
> stepWhile pc!=f116      frame 1  line 5  cycle 15
F1C1  jsr FrameWaitVisible
A=20  X=01  Y=00  SP=FB  PC=F116
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 9C F2*C3 F1 FC F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1c4` to go on.

#### Step 6 of 44, `main.c` line 82: `DrawPicture();`

```text
> stepWhile pc!=f19a      frame 1  line 34  cycle 12
F1C4  jsr DrawPicture
A=00  X=01  Y=00  SP=FB  PC=F19A
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 18 F1*C6 F1 FC F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 7 of 44, `main.c` line 63: `FrameBeginPicture();`

```text
> stepWhile pc!=f11e      frame 1  line 34  cycle 18
F19A  jsr FrameBeginPicture
A=00  X=01  Y=00  SP=F9  PC=F11E
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*9C F1 C6 F1 FC F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f19d` to go on.

#### Step 8 of 44, `main.c` line 64: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f149      frame 1  line 34  cycle 43
F19D  lda #$46
F19F  jsr Skip
A=46  X=01  Y=00  SP=F9  PC=F149
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*A1 F1 C6 F1 FC F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `70`: Scanlines above the word.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f1a2` to go on.

#### Step 9 of 44, `main.c` line 65: `TextWord(TEXT_SCORE);`

```text
> stepWhile pc!=f26a      frame 1  line 105  cycle 51
F1A2  lda #$06
F1A4  jsr TextWord
A=06  X=01  Y=00  SP=F9  PC=F26A
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   F0 00 00 00 00 00 00 00   A2 F3 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   4B F1*A6 F1 C6 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_SCORE`. After that, the program goes on here. `TEXT_SCORE` is `6`: The word SCORE.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 105 after the vertical sync, at pixel 85.

The program runs through lines that you know. Type `stepWhile pc!=f1a7` to go on.

#### Step 10 of 44, `main.c` line 66: `BannerDraw();`

```text
> stepWhile pc!=f2c4      frame 1  line 119  cycle 49
F1A7  jsr BannerDraw
A=0C  X=00  Y=00  SP=F9  PC=F2C4
$80  50 F0 60 F0 80 F0 B8 F0   78 F0 A0 F0 00 00 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 14 0C   00 00 00 00 00 00 1B F2   7B F2*A9 F1 C6 F1 FC F0
```

- **What:** Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 119 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f1aa` to go on.

#### Step 11 of 44, `main.c` line 67: `Skip(LINES_BETWEEN);`

```text
> stepWhile pc!=f149      frame 1  line 129  cycle 24
F1AA  lda #$14
F1AC  jsr Skip
A=14  X=66  Y=7E  SP=F9  PC=F149
$80  50 F0 60 F0 80 F0 B8 F0   78 F0 A0 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 14 0C   00 00 00 00 00 00 1B F2   C6 F2*AE F1 C6 F1 FC F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_BETWEEN`. After that, the program goes on here. `LINES_BETWEEN` is `20`: Scanlines between the word and the score.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 129 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f1af` to go on.

#### Step 12 of 44, `main.c` line 68: `DrawScore();`

```text
> stepWhile pc!=f181      frame 1  line 149  cycle 49
F1AF  jsr DrawScore
A=00  X=66  Y=00  SP=F9  PC=F181
$80  50 F0 60 F0 80 F0 B8 F0   78 F0 A0 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 14 00   00 00 00 00 00 00 1B F2   4B F1*B1 F1 C6 F1 FC F0
```

- **What:** Calls the function `DrawScore`: Draws the four digits of the score. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 149 after the vertical sync, at pixel 79.

### `DrawScore` in `main.c`

#### Step 13 of 44, `main.c` line 52: `TextWord(TEXT_EMPTY);`

```text
> stepWhile pc!=f26a      frame 1  line 149  cycle 57
F181  lda #$00
F183  jsr TextWord
A=00  X=66  Y=00  SP=F7  PC=F26A
$80  50 F0 60 F0 80 F0 B8 F0   78 F0 A0 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 14 00   00 00 00 00 00 00 1B F2  *85 F1 B1 F1 C6 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 149 after the vertical sync, at pixel 103.

The program runs through lines that you know. Type `stepWhile pc!=f186` to go on.

#### Step 14 of 44, `main.c` line 53: `g_text_place = 2;`

```text
> stepWhile pc!=f18b      frame 1  line 163  cycle 55
F186  lda #$02
F188  sta g_text_place
A=02  X=00  Y=00  SP=F9  PC=F18B
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00*02 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 1B F2 7B F2   85 F1 B1 F1 C6 F1 FC F0
```

- **What:** Puts `2` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10.
- **RAM:** `g_text_place` at `$AE` was 12 and is now **2**.
- **Picture:** The beam is in line 163 after the vertical sync, at pixel 97.

#### Step 15 of 44, `main.c` line 54: `TextDigits(g_score[1]);`

```text
> stepWhile pc!=f250      frame 1  line 163  cycle 65
F18B  lda g_score+1
F18E  jsr TextDigits
A=00  X=00  Y=00  SP=F7  PC=F250
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   8B 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 1B F2 7B F2  *90 F1 B1 F1 C6 F1 FC F0
```

- **What:** Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[1]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 163 after the vertical sync, at pixel 127.

The program runs through lines that you know. Type `stepWhile pc!=f191` to go on.

#### Step 16 of 44, `main.c` line 55: `TextDigits(g_score[0]);`

```text
> stepWhile pc!=f250      frame 1  line 168  cycle 26
F191  lda g_score
F194  jsr TextDigits
A=00  X=00  Y=00  SP=F7  PC=F250
$80  50 F0 00 F0 00 F0 50 F0   50 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   85 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2  *96 F1 B1 F1 C6 F1 FC F0
```

- **What:** Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[0]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 168 after the vertical sync, at pixel 10.

The program runs through lines that you know. Type `stepWhile pc!=f197` to go on.

#### Step 17 of 44, `main.c` line 56: `BannerDrawTall();`

```text
> stepWhile pc!=f2f2      frame 1  line 172  cycle 56
F197  jmp BannerDrawTall
A=F0  X=00  Y=00  SP=F9  PC=F2F2
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   96 F1 B1 F1 C6 F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 172 after the vertical sync, at pixel 100.

The program runs through lines that you know. Type `stepWhile pc!=f1b2` to go on.

#### Step 18 of 44, `main.c` line 69: `FrameEndPicture();`

```text
> stepWhile pc!=f128      frame 1  line 190  cycle 19
F1B2  jmp FrameEndPicture
A=00  X=3C  Y=00  SP=FB  PC=F128
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 B1 F1 C6 F1 FC F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 190 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1c7` to go on.

#### Step 19 of 44, `main.c` line 83: `FrameBeginOverscan();`

```text
> stepWhile pc!=f134      frame 1  line 227  cycle 17
F1C7  jsr FrameBeginOverscan
A=02  X=3C  Y=00  SP=FB  PC=F134
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1*C9 F1 FC F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1ca` to go on.

#### Step 20 of 44, `main.c` line 84: `CheckButton();`

```text
> stepWhile pc!=f164      frame 1  line 228  cycle 18
F1CA  jsr CheckButton
A=24  X=3C  Y=00  SP=FB  PC=F164
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1*CC F1 FC F0
```

- **What:** Calls the function `CheckButton`: Gives points once for each press of the button. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

### `CheckButton` in `main.c`

#### Step 21 of 44, `main.c` line 42: `unsigned char button = TIA.inpt4 & BUTTON_UP;`

```text
> stepWhile pc!=f16b      frame 1  line 228  cycle 27
F164  lda inpt4
F166  and #$80
F168  sta M0001
A=80  X=3C  Y=00  SP=FB  PC=F16B
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00*80 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1 CC F1 FC F0
```

- **What:** Makes a small variable `button` for this function only, and puts `TIA.inpt4 & BUTTON_UP` into it. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed.
- **RAM:** `M0001` at `$AB` was 0 and is now **128**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 13.

#### Step 22 of 44, `main.c` line 43: `if (!button && g_button)`

```text
> stepWhile pc!=f17a      frame 1  line 228  cycle 34
F16B  lda M0001
F16E  bne $f17a
A=80  X=3C  Y=00  SP=FB  PC=F17A
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 80 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1 CC F1 FC F0
```

- **What:** Is `!button && g_button` true? Then the next part runs. `g_button`: The button in the frame before.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 34.

#### Step 23 of 44, `main.c` line 45: `g_button = button;`

```text
> stepWhile pc!=f180      frame 1  line 228  cycle 42
F17A  lda M0001
F17D  sta g_button
A=80  X=3C  Y=00  SP=FB  PC=F180
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00*80 80 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1 CC F1 FC F0
```

- **What:** Puts `button` into `g_button`. `g_button`: The button in the frame before.
- **RAM:** `g_button` at `$AA` was 0 and is now **128**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 58.

#### Step 24 of 44, `main.c` line 46: `}`

```text
> stepWhile pc!=f1cd      frame 1  line 228  cycle 48
F180  rts
A=80  X=3C  Y=00  SP=FD  PC=F1CD
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 80 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1 CC F1 FC F0
```

- **What:** The end of the function `CheckButton`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 76.

#### Step 25 of 44, `main.c` line 85: `FrameWaitEnd();`

```text
> stepWhile pc!=f13e      frame 1  line 228  cycle 54
F1CD  jsr FrameWaitEnd
A=80  X=3C  Y=00  SP=FB  PC=F13E
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 80 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1*CF F1 FC F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 94.

The program runs through lines that you know. Type `stepWhile pc!=f1d0` to go on.

#### Step 26 of 44, `main.c` line 86: `}`

```text
> stepWhile pc!=f1bb      frame 1  line 258  cycle 44
F1D0  jmp $f1bb
A=80  X=3C  Y=00  SP=FD  PC=F1BB
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 80 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2 2A F1 CF F1 FC F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 64.

---

**Press the button. The player has no points.** Start the program again, and type:

```text
> stepWhile pc!=f164  CheckButton
> joy0Fire 0  button is held
> ram $aa #128  g_button = 128
> stepWhile pc!=f175  here the steps begin
```

#### Step 27 of 44, `main.c` line 44: `ScoreAdd(PRESS_POINTS);`

```text
> stepWhile pc!=f1d3      frame 1  line 228  cycle 47
F175  lda #$25
F177  jsr ScoreAdd
A=25  X=3C  Y=00  SP=F9  PC=F1D3
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1B F2 66 F2   F4 F2*79 F1 CC F1 FC F0
```

- **What:** Calls the function `ScoreAdd`: Adds points. It gets `PRESS_POINTS`. After that, the program goes on here. `PRESS_POINTS` is `0x25`: Points for one press of the button.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 73.

### `ScoreAdd` in `score.c`

#### Step 28 of 44, `score.c` line 28: `void __fastcall__ ScoreAdd(unsigned char points) {`

```text
> stepWhile pc!=f1d6      frame 1  line 229  cycle 1
F1D3  jsr pusha
F384  ldy c_sp
F386  beq $f38f
F388  dec c_sp
F38A  ldy #$00
F38C  sta (c_sp),y
F38E  rts
A=25  X=3C  Y=00  SP=F9  PC=F1D6
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00  *EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*25   00 00 00 00 1B F2 66 F2  *D5*F1 79 F1 CC F1 FC F0
```

- **What:** The function `ScoreAdd` begins here. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25.
- **RAM:** `c_sp` at `$90` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 29 of 44, `score.c` line 29: `g_decimal = g_score[0];`

```text
> stepWhile pc!=f1dc      frame 1  line 229  cycle 9
F1D6  lda g_score
F1D9  sta g_decimal
A=00  X=3C  Y=00  SP=F9  PC=F1DC
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 25   00 00 00 00 1B F2 66 F2   D5 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `g_score[0]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 30 of 44, `score.c` line 30: `points = DecimalAdd(points);`

```text
> stepWhile pc!=f344      frame 1  line 229  cycle 22
F1DC  ldy #$00
F1DE  lda (c_sp),y
F1E0  jsr DecimalAdd
A=25  X=3C  Y=00  SP=F7  PC=F344
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 25   00 00 00 00 1B F2 66 F2  *E2 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `DecimalAdd(points)` into `points`. `DecimalAdd`: Adds a number of two digits to g_decimal.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1e3` to go on.

#### Step 31 of 44, `score.c` line 30: `points = DecimalAdd(points);`

```text
> stepWhile pc!=f1e7      frame 1  line 229  cycle 47
F1E3  ldy #$00
F1E5  sta (c_sp),y
A=25  X=00  Y=00  SP=F9  PC=F1E7
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 25   00 00 00 00 1B F2 66 F2   E2 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `DecimalAdd(points)` into `points`. `DecimalAdd`: Adds a number of two digits to g_decimal.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 73.

#### Step 32 of 44, `score.c` line 31: `if (points < g_score[0]) {`

```text
> stepWhile pc!=f1f7      frame 1  line 229  cycle 54
F1E7  cmp g_score
F1EA  bcs $f1f7
A=25  X=00  Y=00  SP=F9  PC=F1F7
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 00 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 25   00 00 00 00 1B F2 66 F2   E2 F1 79 F1 CC F1 FC F0
```

- **What:** Is `points < g_score[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 94.

#### Step 33 of 44, `score.c` line 36: `g_score[0] = points;`

```text
> stepWhile pc!=f1fc      frame 1  line 229  cycle 63
F1F7  lda (c_sp),y
F1F9  sta g_score
A=25  X=00  Y=00  SP=F9  PC=F1FC
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00*25 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 25   00 00 00 00 1B F2 66 F2   E2 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** `g_score` at `$AC` was 0 and is now **37**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 121.

#### Step 34 of 44, `score.c` line 37: `}`

```text
> stepWhile pc!=f17a      frame 1  line 230  cycle 4
F1FC  jmp incsp1
F379  inc c_sp
F37B  bne $f37f
F37F  rts
A=25  X=00  Y=00  SP=FB  PC=F17A
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00  *F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 25 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 25   00 00 00 00 1B F2 66 F2   E2 F1 79 F1 CC F1 FC F0
```

- **What:** The end of the function `ScoreAdd`.
- **RAM:** `c_sp` at `$90` was 239 and is now **240**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

---

**Press the button. The player has 99 points.** Start the program again, and type:

```text
> stepWhile pc!=f164  CheckButton
> joy0Fire 0  button is held
> ram $ac #153  g_score = 153
> ram $aa #128  g_button = 128
> stepWhile pc!=f1ec  here the steps begin
```

#### Step 35 of 44, `score.c` line 32: `g_score[0] = points;`

```text
> stepWhile pc!=f1f1      frame 1  line 229  cycle 62
F1EC  lda (c_sp),y
F1EE  sta g_score
A=24  X=00  Y=00  SP=F9  PC=F1F1
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 99 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00*24 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 66 F2   E2 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** `g_score` at `$AC` was 153 and is now **36**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 118.

#### Step 36 of 44, `score.c` line 33: `AddHundred();`

```text
> stepWhile pc!=f1ff      frame 1  line 229  cycle 68
F1F1  jsr AddHundred
A=24  X=00  Y=00  SP=F7  PC=F1FF
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 99 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 66 F2  *F3 F1 79 F1 CC F1 FC F0
```

- **What:** Calls the function `AddHundred`: Adds 1 to the first two digits of the score. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 136.

### `AddHundred` in `score.c`

#### Step 37 of 44, `score.c` line 20: `if (g_score[1] == DIGITS_FULL) {`

```text
> stepWhile pc!=f20a      frame 1  line 230  cycle 1
F1FF  lda g_score+1
F202  cmp #$99
F204  bne $f20a
A=00  X=00  Y=00  SP=F7  PC=F20A
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 99 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 66 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Is `g_score[1] == DIGITS_FULL` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 38 of 44, `score.c` line 24: `g_decimal = g_score[1];`

```text
> stepWhile pc!=f210      frame 1  line 230  cycle 9
F20A  lda g_score+1
F20D  sta g_decimal
A=00  X=00  Y=00  SP=F7  PC=F210
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C*00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 66 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `g_score[1]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** `g_decimal` at `$8E` was 153 and is now **0**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 39 of 44, `score.c` line 25: `g_score[1] = DecimalAdd(1);`

```text
> stepWhile pc!=f344      frame 1  line 230  cycle 17
F210  lda #$01
F212  jsr DecimalAdd
A=01  X=00  Y=00  SP=F5  PC=F344
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24 00 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2*14 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f215` to go on.

#### Step 40 of 44, `score.c` line 25: `g_score[1] = DecimalAdd(1);`

```text
> stepWhile pc!=f218      frame 1  line 230  cycle 38
F215  sta g_score+1
A=01  X=00  Y=00  SP=F7  PC=F218
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24*01 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 14 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal.
- **RAM:** `g_score[1]` at `$AD` was 0 and is now **1**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 46.

#### Step 41 of 44, `score.c` line 26: `}`

```text
> stepWhile pc!=f1f4      frame 1  line 230  cycle 44
F218  rts
A=01  X=00  Y=00  SP=F9  PC=F1F4
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24 01 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 14 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** The end of the function `AddHundred`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 64.

#### Step 42 of 44, `score.c` line 34: `return;`

```text
> stepWhile pc!=f17a      frame 1  line 230  cycle 61
F1F4  jmp incsp1
F379  inc c_sp
F37B  bne $f37f
F37F  rts
A=01  X=00  Y=00  SP=FB  PC=F17A
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 00 00  *F0 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 24 01 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 14 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Leaves the function now.
- **RAM:** `c_sp` at `$90` was 239 and is now **240**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 115.

---

**Press the button. The player has 9,999 points.** Start the program again, and type:

```text
> stepWhile pc!=f164  CheckButton
> joy0Fire 0  button is held
> ram $ac #153  g_score = 153
> ram $ad #153  g_score[1] = 153
> ram $aa #128  g_button = 128
> stepWhile pc!=f206  here the steps begin
```

#### Step 43 of 44, `score.c` line 21: `g_score[0] = DIGITS_FULL;`

```text
> stepWhile pc!=f209      frame 1  line 230  cycle 4
F206  sta g_score
A=99  X=00  Y=00  SP=F7  PC=F209
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 99 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00*99 99 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 66 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Puts `DIGITS_FULL` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow.
- **RAM:** `g_score` at `$AC` was 36 and is now **153**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 44 of 44, `score.c` line 22: `return;`

```text
> stepWhile pc!=f1f4      frame 1  line 230  cycle 10
F209  rts
A=99  X=00  Y=00  SP=F9  PC=F1F4
$80  50 F0 00 F0 00 F0 00 F0   00 F0 50 F0 FF 3C 99 00   EF 00 00 00 00 00 00 00   89 00 AA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 80 00 99 99 0A 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 24   00 00 00 00 1B F2 66 F2   F3 F1 79 F1 CC F1 FC F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

---

[Back to Week 25](WEEK25.md) | [All weeks](../README.md#syllabus)

# Week 23a: Every Line and Every Step in Stella

This is the second notebook of [Week 23](WEEK23.md), *Words: A Text Module for All Games*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 23 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK23-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$A9` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 569 lines, in the folder [`0x0017_text`](0x0017_text). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                           | **What it is**                                        | **This week**                                               |
| ---------------------------------- | ----------------------------------------------------- | ----------------------------------------------------------- |
| [`main.c`](0x0017_text/main.c)     | The main loop. Here the program begins                | new or changed: `Color`, `DrawWords`, `DrawPicture`, `main` |
| [`font.s`](0x0017_text/font.s)     | The pictures of the letters and digits                | new or changed: some lines                                  |
| [`text.c`](0x0017_text/text.c)     | Words on the screen                                   | new                                                         |
| [`text.h`](0x0017_text/text.h)     | The names in `text.c` that other files may use        | new                                                         |
| [`banner.h`](0x0017_text/banner.h) | The names in `banner.s` that other files may use      | same as before                                              |
| [`banner.s`](0x0017_text/banner.s) | Draws a line of text or the score, in assembly        | same as before                                              |
| [`frame.c`](0x0017_text/frame.c)   | Vertical sync, vertical blank, overscan and the timer | same as before                                              |
| [`frame.h`](0x0017_text/frame.h)   | The names in `frame.c` that other files may use       | same as before                                              |
| [`place.s`](0x0017_text/place.s)   | Places a sprite, in assembly                          | same as before                                              |

#### File: [`main.c`](0x0017_text/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the first word. */
#define LINES_ABOVE 60
/** Scanlines between the words. */
#define LINES_BETWEEN 20
/** Color of the first word, yellow. */
#define COLOR_FIRST 0x1E
/** Color of the second word, blue. */
#define COLOR_SECOND 0x9C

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
 * @brief Colors the text. Both sprites get the same color.
 * @param color The color.
 */
static void __fastcall__ Color(unsigned char color) {
    TIA.colup0 = color;
    TIA.colup1 = color;
}

/**
 * @brief Draws the two words.
 */
static void DrawWords(void) {
    Color(COLOR_FIRST);
    TextWord(TEXT_HELLO);
    BannerDrawTall();
    Skip(LINES_BETWEEN);
    Color(COLOR_SECOND);
    TextWord(TEXT_ATARI);
    BannerDrawTall();
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    DrawWords();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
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
| 9 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 13 | `#define LINES_ABOVE 60` | From now on, `LINES_ABOVE` means `60`. Scanlines above the first word. It needs no memory. |
| 15 | `#define LINES_BETWEEN 20` | From now on, `LINES_BETWEEN` means `20`. Scanlines between the words. It needs no memory. |
| 17 | `#define COLOR_FIRST 0x1E` | From now on, `COLOR_FIRST` means `0x1E`. Color of the first word, yellow. It needs no memory. |
| 19 | `#define COLOR_SECOND 0x9C` | From now on, `COLOR_SECOND` means `0x9C`. Color of the second word, blue. It needs no memory. |
| 25 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 26 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 27 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 28 | `--lines;` | Takes 1 away from `lines`. |
| 29 | `}` | The end of the loop, back to its beginning. |
| 30 | `}` | The end of the function `Skip`. |
| 36 | `static void __fastcall__ Color(unsigned char color) {` | The function `Color` begins here. Colors the text. It gets the number `color`: The color. |
| 37 | `TIA.colup0 = color;` | Puts `color` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. |
| 38 | `TIA.colup1 = color;` | Puts `color` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. |
| 39 | `}` | The end of the function `Color`. |
| 44 | `static void DrawWords(void) {` | The function `DrawWords` begins here. Draws the two words. |
| 45 | `Color(COLOR_FIRST);` | Calls the function `Color`: Colors the text. It gets `COLOR_FIRST`. After that, the program goes on here. `COLOR_FIRST` is `0x1E`: Color of the first word, yellow. |
| 46 | `TextWord(TEXT_HELLO);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_HELLO`. After that, the program goes on here. `TEXT_HELLO` is `6`: The word HELLO. |
| 47 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 48 | `Skip(LINES_BETWEEN);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_BETWEEN`. After that, the program goes on here. `LINES_BETWEEN` is `20`: Scanlines between the words. |
| 49 | `Color(COLOR_SECOND);` | Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x9C`: Color of the second word, blue. |
| 50 | `TextWord(TEXT_ATARI);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_ATARI`. After that, the program goes on here. `TEXT_ATARI` is `12`: The word ATARI. |
| 51 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 52 | `}` | The end of the function `DrawWords`. |
| 57 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 58 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 59 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `60`: Scanlines above the first word. |
| 60 | `DrawWords();` | Calls the function `DrawWords`: Draws the two words. After that, the program goes on here. |
| 61 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 62 | `}` | The end of the function `DrawPicture`. |
| 67 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 68 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 69 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 70 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 71 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 72 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 73 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 74 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 75 | `}` | The end of the loop, back to its beginning. |
| 76 | `}` | The end of the function `main`. |

#### File: [`font.s`](0x0017_text/font.s)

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

#### File: [`text.c`](0x0017_text/text.c)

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
    10, 17, 20, 25, 25, 23,    /* HELLO */
    10, 14, 13, 14, 15, 19}; /* ATARI */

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
| 19 | `10, 17, 20, 25, 25, 23,    /* HELLO */` | The numbers in this line are for entry 6: `10`, entry 7: `17`, entry 8: `20`, entry 9: `25`, entry 10: `25`, entry 11: `23`. The comment says what it is: HELLO. |
| 20 | `10, 14, 13, 14, 15, 19}; /* ATARI */` | The numbers in this line are for entry 12: `10`, entry 13: `14`, entry 14: `13`, entry 15: `14`, entry 16: `15`, entry 17: `19`. The comment says what it is: ATARI. |
| 22 | `void __fastcall__ TextLetter(unsigned char letter) {` | The function `TextLetter` begins here. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 23 | `g_banner[g_text_place] = letter << 3;` | Puts `letter << 3` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 24 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 25 | `g_banner[g_text_place] = (unsigned)g_font >> 8;` | Puts `(unsigned)g_font >> 8` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `g_font`: Table of the letters, on a page of its own. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 26 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 27 | `}` | The end of the function `TextLetter`. |
| 29 | `void __fastcall__ TextDigits(unsigned char digits) {` | The function `TextDigits` begins here. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 30 | `TextLetter(digits >> 4);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits >> 4`. After that, the program goes on here. `>> 4` moves all bits 4 to the right. That divides by 16. |
| 31 | `TextLetter(digits & 0x0F);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits & 0x0F`. After that, the program goes on here. `&` keeps only the bits that are 1 on both sides. |
| 32 | `}` | The end of the function `TextDigits`. |
| 34 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_HELLO. |
| 35 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 36 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 37 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 38 | `++word;` | Adds 1 to `word`. |
| 39 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 40 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x0017_text/text.h)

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
/** The word HELLO. */
#define TEXT_HELLO 6
/** The word ATARI. */
#define TEXT_ATARI 12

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
 *             TEXT_HELLO.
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
| 16 | `#define TEXT_HELLO 6` | From now on, `TEXT_HELLO` means `6`. The word HELLO. It needs no memory. |
| 18 | `#define TEXT_ATARI 12` | From now on, `TEXT_ATARI` means `12`. The word ATARI. It needs no memory. |
| 21 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 27 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 33 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 40 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_HELLO. |
| 42 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x0017_text/banner.h)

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

#### File: [`banner.s`](0x0017_text/banner.s)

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

#### File: [`frame.c`](0x0017_text/frame.c)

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

#### File: [`frame.h`](0x0017_text/frame.h)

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

#### File: [`place.s`](0x0017_text/place.s)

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
> stepWhile pc!=f1a1  main
```

### `main` in `main.c`

#### Step 1 of 34, `main.c` line 69: `FrameBegin();`

```text
> stepWhile pc!=f100      frame 0  line 37  cycle 22
F1A1  jsr FrameBegin
A=F0  X=00  Y=00  SP=FB  PC=F100
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*A3*F1 FC F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f1a4` to go on.

#### Step 2 of 34, `main.c` line 70: `BannerPlace();`

```text
> stepWhile pc!=f22c      frame 1  line 0  cycle 21
F1A4  jsr BannerPlace
A=27  X=00  Y=00  SP=FB  PC=F22C
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*A6 F1 FC F0
```

- **What:** Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1a7` to go on.

#### Step 3 of 34, `main.c` line 71: `FrameWaitVisible();`

```text
> stepWhile pc!=f116      frame 1  line 5  cycle 15
F1A7  jsr FrameWaitVisible
A=20  X=01  Y=00  SP=FB  PC=F116
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 39 F2*A9 F1 FC F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1aa` to go on.

#### Step 4 of 34, `main.c` line 72: `DrawPicture();`

```text
> stepWhile pc!=f193      frame 1  line 34  cycle 12
F1AA  jsr DrawPicture
A=00  X=01  Y=00  SP=FB  PC=F193
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 18 F1*AC F1 FC F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 5 of 34, `main.c` line 58: `FrameBeginPicture();`

```text
> stepWhile pc!=f11e      frame 1  line 34  cycle 18
F193  jsr FrameBeginPicture
A=00  X=01  Y=00  SP=F9  PC=F11E
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*95 F1 AC F1 FC F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f196` to go on.

#### Step 6 of 34, `main.c` line 59: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f149      frame 1  line 34  cycle 43
F196  lda #$3c
F198  jsr Skip
A=3C  X=01  Y=00  SP=F9  PC=F149
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*9A F1 AC F1 FC F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `60`: Scanlines above the first word.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f19b` to go on.

#### Step 7 of 34, `main.c` line 60: `DrawWords();`

```text
> stepWhile pc!=f174      frame 1  line 95  cycle 49
F19B  jsr DrawWords
A=00  X=01  Y=00  SP=F9  PC=F174
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   4B F1*9D F1 AC F1 FC F0
```

- **What:** Calls the function `DrawWords`: Draws the two words. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 95 after the vertical sync, at pixel 79.

### `DrawWords` in `main.c`

#### Step 8 of 34, `main.c` line 45: `Color(COLOR_FIRST);`

```text
> stepWhile pc!=f164      frame 1  line 95  cycle 57
F174  lda #$1e
F176  jsr Color
A=1E  X=01  Y=00  SP=F7  PC=F164
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *78 F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `Color`: Colors the text. It gets `COLOR_FIRST`. After that, the program goes on here. `COLOR_FIRST` is `0x1E`: Color of the first word, yellow.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 95 after the vertical sync, at pixel 103.

### `Color` in `main.c`

#### Step 9 of 34, `main.c` line 36: `static void __fastcall__ Color(unsigned char color) {`

```text
> stepWhile pc!=f167      frame 1  line 96  cycle 11
F164  jsr pusha
F319  ldy c_sp
F31B  beq $f324
F31D  dec c_sp
F31F  ldy #$00
F321  sta (c_sp),y
F323  rts
A=1E  X=01  Y=00  SP=F7  PC=F167
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*EF   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*1E   00 00 00 00 00 00*66*F1   78 F1 9D F1 AC F1 FC F0
```

- **What:** The function `Color` begins here. Colors the text. It gets the number `color`: The color.
- **RAM:** `c_sp` at `$8F` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 96 after the vertical sync, in the dark part at the left.

#### Step 10 of 34, `main.c` line 37: `TIA.colup0 = color;`

```text
> stepWhile pc!=f16d      frame 1  line 96  cycle 21
F167  ldy #$00
F169  lda (c_sp),y
F16B  sta colup0
A=1E  X=01  Y=00  SP=F7  PC=F16D
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 EF   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 00 00 66 F1   78 F1 9D F1 AC F1 FC F0
```

- **What:** Puts `color` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$1E`.
- **Picture:** The beam is in line 96 after the vertical sync, in the dark part at the left.

#### Step 11 of 34, `main.c` line 38: `TIA.colup1 = color;`

```text
> stepWhile pc!=f171      frame 1  line 96  cycle 29
F16D  lda (c_sp),y
F16F  sta colup1
A=1E  X=01  Y=00  SP=F7  PC=F171
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 EF   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 00 00 66 F1   78 F1 9D F1 AC F1 FC F0
```

- **What:** Puts `color` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$1E`.
- **Picture:** The beam is in line 96 after the vertical sync, at pixel 19.

#### Step 12 of 34, `main.c` line 39: `}`

```text
> stepWhile pc!=f179      frame 1  line 96  cycle 46
F171  jmp incsp1
F30E  inc c_sp
F310  bne $f314
F314  rts
A=1E  X=01  Y=00  SP=F9  PC=F179
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 00 00 66 F1   78 F1 9D F1 AC F1 FC F0
```

- **What:** The end of the function `Color`.
- **RAM:** `c_sp` at `$8F` was 239 and is now **240**.
- **Picture:** The beam is in line 96 after the vertical sync, at pixel 70.

#### Step 13 of 34, `main.c` line 46: `TextWord(TEXT_HELLO);`

```text
> stepWhile pc!=f207      frame 1  line 96  cycle 54
F179  lda #$06
F17B  jsr TextWord
A=06  X=01  Y=00  SP=F7  PC=F207
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 00 00 66 F1  *7D F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_HELLO`. After that, the program goes on here. `TEXT_HELLO` is `6`: The word HELLO.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 96 after the vertical sync, at pixel 94.

### `TextWord` in `text.c`

#### Step 14 of 34, `text.c` line 34: `void __fastcall__ TextWord(unsigned char word) {`

```text
> stepWhile pc!=f20a      frame 1  line 97  cycle 8
F207  jsr pusha
F319  ldy c_sp
F31B  beq $f324
F31D  dec c_sp
F31F  ldy #$00
F321  sta (c_sp),y
F323  rts
A=06  X=01  Y=00  SP=F7  PC=F20A
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*EF   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*06   00 00 00 00 00 00*09*F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_HELLO.
- **RAM:** `c_sp` at `$8F` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 97 after the vertical sync, in the dark part at the left.

#### Step 15 of 34, `text.c` line 35: `g_text_place = 0;`

```text
> stepWhile pc!=f20f      frame 1  line 97  cycle 14
F20A  lda #$00
F20C  sta g_text_place
A=00  X=01  Y=00  SP=F7  PC=F20F
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 EF   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 06   00 00 00 00 00 00 09 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 97 after the vertical sync, in the dark part at the left.

#### Step 16 of 34, `text.c` line 37: `TextLetter(g_words[word]);`

```text
> stepWhile pc!=f1b6      frame 1  line 97  cycle 33
F20F  tay
F210  lda (c_sp),y
F212  tay
F213  lda g_words,y
F216  jsr TextLetter
A=0A  X=01  Y=06  SP=F5  PC=F1B6
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 EF   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 06   00 00 00 00 00 00*18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 97 after the vertical sync, at pixel 31.

### `TextLetter` in `text.c`

#### Step 17 of 34, `text.c` line 22: `void __fastcall__ TextLetter(unsigned char letter) {`

```text
> stepWhile pc!=f1b9      frame 1  line 97  cycle 63
F1B6  jsr pusha
F319  ldy c_sp
F31B  beq $f324
F31D  dec c_sp
F31F  ldy #$00
F321  sta (c_sp),y
F323  rts
A=0A  X=01  Y=00  SP=F5  PC=F1B9
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*EE   00 00 00 00 00 00 00 3D   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00*0A 06   00 00 00 00*B8*F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** The function `TextLetter` begins here. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font.
- **RAM:** `c_sp` at `$8F` was 239 and is now **238**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 97 after the vertical sync, at pixel 121.

#### Step 18 of 34, `text.c` line 23: `g_banner[g_text_place] = letter << 3;`

```text
> stepWhile pc!=f1d1      frame 1  line 98  cycle 25
F1B9  lda #$80
F1BB  ldx #$00
F1BD  clc
F1BE  adc g_text_place
F1C1  bcc $f1c4
F1C4  sta ptr1
F1C6  stx $98
F1C8  ldy #$00
F1CA  lda (c_sp),y
F1CC  asl a
F1CD  asl a
F1CE  asl a
... and 1 more instructions
A=50  X=00  Y=00  SP=F5  PC=F1D1
$80 *50 00 00 00 00 00 00 00   00 00 00 00 00 00 00 EE   00 00 00 00 00 00 00*80  *00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Puts `letter << 3` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner.
- **RAM:** `g_banner` at `$80` was 0 and is now **80**. `ptr1` at `$97` was 61 and is now **128**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 98 after the vertical sync, at pixel 7.

#### Step 19 of 34, `text.c` line 24: `++g_text_place;`

```text
> stepWhile pc!=f1d4      frame 1  line 98  cycle 31
F1D1  inc g_text_place
A=50  X=00  Y=00  SP=F5  PC=F1D4
$80  50 00 00 00 00 00 00 00   00 00 00 00 00 00 00 EE   00 00 00 00 00 00 00 80   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00*01 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner.
- **RAM:** `g_text_place` at `$A9` was 0 and is now **1**.
- **Picture:** The beam is in line 98 after the vertical sync, at pixel 25.

#### Step 20 of 34, `text.c` line 25: `g_banner[g_text_place] = (unsigned)g_font >> 8;`

```text
> stepWhile pc!=f1e7      frame 1  line 98  cycle 58
F1D4  lda #$80
F1D6  ldx #$00
F1D8  clc
F1D9  adc g_text_place
F1DC  bcc $f1df
F1DF  sta ptr1
F1E1  stx $98
F1E3  lda #$f0
F1E5  sta (ptr1),y
A=F0  X=00  Y=00  SP=F5  PC=F1E7
$80  50*F0 00 00 00 00 00 00   00 00 00 00 00 00 00 EE   00 00 00 00 00 00 00*81   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 01 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Puts `(unsigned)g_font >> 8` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `g_font`: Table of the letters, on a page of its own.
- **RAM:** `g_banner[1]` at `$81` was 0 and is now **240**. `ptr1` at `$97` was 128 and is now **129**.
- **Picture:** The beam is in line 98 after the vertical sync, at pixel 106.

#### Step 21 of 34, `text.c` line 26: `++g_text_place;`

```text
> stepWhile pc!=f1ea      frame 1  line 98  cycle 64
F1E7  inc g_text_place
A=F0  X=00  Y=00  SP=F5  PC=F1EA
$80  50 F0 00 00 00 00 00 00   00 00 00 00 00 00 00 EE   00 00 00 00 00 00 00 81   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00*02 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner.
- **RAM:** `g_text_place` at `$A9` was 1 and is now **2**.
- **Picture:** The beam is in line 98 after the vertical sync, at pixel 124.

#### Step 22 of 34, `text.c` line 27: `}`

```text
> stepWhile pc!=f219      frame 1  line 99  cycle 5
F1EA  jmp incsp1
F30E  inc c_sp
F310  bne $f314
F314  rts
A=F0  X=00  Y=00  SP=F7  PC=F219
$80  50 F0 00 00 00 00 00 00   00 00 00 00 00 00 00*EF   00 00 00 00 00 00 00 81   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 02 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** The end of the function `TextLetter`.
- **RAM:** `c_sp` at `$8F` was 238 and is now **239**.
- **Picture:** The beam is in line 99 after the vertical sync, in the dark part at the left.

#### Step 23 of 34, `text.c` line 38: `++word;`

```text
> stepWhile pc!=f222      frame 1  line 99  cycle 22
F219  ldy #$00
F21B  clc
F21C  lda #$01
F21E  adc (c_sp),y
F220  sta (c_sp),y
A=07  X=00  Y=00  SP=F7  PC=F222
$80  50 F0 00 00 00 00 00 00   00 00 00 00 00 00 00 EF   00 00 00 00 00 00 00 81   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 02 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A*07   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** Adds 1 to `word`.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 99 after the vertical sync, in the dark part at the left.

#### Step 24 of 34, `text.c` line 39: `} while (g_text_place != BANNER_LETTERS * 2);`

```text
> stepWhile pc!=f210      frame 1  line 99  cycle 31
F222  lda g_text_place
F225  cmp #$0c
F227  bne $f210
A=02  X=00  Y=00  SP=F7  PC=F210
$80  50 F0 00 00 00 00 00 00   00 00 00 00 00 00 00 EF   00 00 00 00 00 00 00 81   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 02 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 07   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 99 after the vertical sync, at pixel 25.

The program runs through lines that you know. Type `stepWhile pc!=f229` to go on.

#### Step 25 of 34, `text.c` line 40: `}`

```text
> stepWhile pc!=f17e      frame 1  line 110  cycle 46
F229  jmp incsp1
F30E  inc c_sp
F310  bne $f314
F314  rts
A=0C  X=00  Y=00  SP=F9  PC=F17E
$80  50 F0 88 F0 A0 F0 C8 F0   C8 F0 B8 F0 00 00 00*F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 17 0C   00 00 00 00 B8 F1 18 F2   7D F1 9D F1 AC F1 FC F0
```

- **What:** The end of the function `TextWord`.
- **RAM:** `c_sp` at `$8F` was 239 and is now **240**.
- **Picture:** The beam is in line 110 after the vertical sync, at pixel 70.

#### Step 26 of 34, `main.c` line 47: `BannerDrawTall();`

```text
> stepWhile pc!=f28f      frame 1  line 110  cycle 52
F17E  jsr BannerDrawTall
A=0C  X=00  Y=00  SP=F7  PC=F28F
$80  50 F0 88 F0 A0 F0 C8 F0   C8 F0 B8 F0 00 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 17 0C   00 00 00 00 B8 F1 18 F2  *80 F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 110 after the vertical sync, at pixel 88.

The program runs through lines that you know. Type `stepWhile pc!=f181` to go on.

#### Step 27 of 34, `main.c` line 48: `Skip(LINES_BETWEEN);`

```text
> stepWhile pc!=f149      frame 1  line 128  cycle 24
F181  lda #$14
F183  jsr Skip
A=14  X=7E  Y=3C  SP=F7  PC=F149
$80  50 F0 88 F0 A0 F0 C8 F0   C8 F0 B8 F0 FF 7E 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 17 0C   00 00 00 00 B8 F1 91 F2  *85 F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_BETWEEN`. After that, the program goes on here. `LINES_BETWEEN` is `20`: Scanlines between the words.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 128 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f186` to go on.

#### Step 28 of 34, `main.c` line 49: `Color(COLOR_SECOND);`

```text
> stepWhile pc!=f164      frame 1  line 148  cycle 51
F186  lda #$9c
F188  jsr Color
A=9C  X=7E  Y=00  SP=F7  PC=F164
$80  50 F0 88 F0 A0 F0 C8 F0   C8 F0 B8 F0 FF 7E 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 17 00   00 00 00 00 B8 F1 4B F1  *8A F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x9C`: Color of the second word, blue.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 148 after the vertical sync, at pixel 85.

The program runs through lines that you know. Type `stepWhile pc!=f18b` to go on.

#### Step 29 of 34, `main.c` line 50: `TextWord(TEXT_ATARI);`

```text
> stepWhile pc!=f207      frame 1  line 149  cycle 48
F18B  lda #$0c
F18D  jsr TextWord
A=0C  X=7E  Y=00  SP=F7  PC=F207
$80  50 F0 88 F0 A0 F0 C8 F0   C8 F0 B8 F0 FF 7E 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 17 9C   00 00 00 00 B8 F1 66 F1  *8F F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_ATARI`. After that, the program goes on here. `TEXT_ATARI` is `12`: The word ATARI.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 149 after the vertical sync, at pixel 76.

The program runs through lines that you know. Type `stepWhile pc!=f190` to go on.

#### Step 30 of 34, `main.c` line 51: `BannerDrawTall();`

```text
> stepWhile pc!=f28f      frame 1  line 163  cycle 43
F190  jmp BannerDrawTall
A=0C  X=00  Y=00  SP=F9  PC=F28F
$80  50 F0 70 F0 68 F0 70 F0   78 F0 98 F0 FF 7E 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 13 12   00 00 00 00 B8 F1 18 F2   8F F1 9D F1 AC F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 163 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f19e` to go on.

#### Step 31 of 34, `main.c` line 61: `FrameEndPicture();`

```text
> stepWhile pc!=f128      frame 1  line 181  cycle 19
F19E  jmp FrameEndPicture
A=00  X=66  Y=3C  SP=FB  PC=F128
$80  50 F0 70 F0 68 F0 70 F0   78 F0 98 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 13 12   00 00 00 00 B8 F1 18 F2   91 F2 9D F1 AC F1 FC F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1ad` to go on.

#### Step 32 of 34, `main.c` line 73: `FrameBeginOverscan();`

```text
> stepWhile pc!=f134      frame 1  line 227  cycle 17
F1AD  jsr FrameBeginOverscan
A=02  X=66  Y=3C  SP=FB  PC=F134
$80  50 F0 70 F0 68 F0 70 F0   78 F0 98 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 13 12   00 00 00 00 B8 F1 18 F2   91 F2 2A F1*AF F1 FC F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b0` to go on.

#### Step 33 of 34, `main.c` line 74: `FrameWaitEnd();`

```text
> stepWhile pc!=f13e      frame 1  line 228  cycle 18
F1B0  jsr FrameWaitEnd
A=24  X=66  Y=3C  SP=FB  PC=F13E
$80  50 F0 70 F0 68 F0 70 F0   78 F0 98 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 13 12   00 00 00 00 B8 F1 18 F2   91 F2 2A F1*B2 F1 FC F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b3` to go on.

#### Step 34 of 34, `main.c` line 75: `}`

```text
> stepWhile pc!=f1a1      frame 1  line 258  cycle 44
F1B3  jmp main
A=80  X=66  Y=3C  SP=FD  PC=F1A1
$80  50 F0 70 F0 68 F0 70 F0   78 F0 98 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 13 12   00 00 00 00 B8 F1 18 F2   91 F2 2A F1 B2 F1 FC F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 64.

### Lines that did not run

These lines never ran in our recordings:

- `text.c` line 29: `void __fastcall__ TextDigits(unsigned char digits) {`
- `text.c` line 30: `TextLetter(digits >> 4);`
- `text.c` line 31: `TextLetter(digits & 0x0F);`
- `text.c` line 32: `}`

---

[Back to Week 23](WEEK23.md) | [All weeks](../README.md#syllabus)

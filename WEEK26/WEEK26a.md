# Week 26a: Every Line and Every Step in Stella

This is the second notebook of [Week 26](WEEK26.md), *Sounds: Beeps, Buzzes and Explosions*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 26 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK26-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$A9` `g_word`, `$AB` `g_left`, `$AC` `g_pitch`, `$AD` `g_slide`, `$AE` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 659 lines, in the folder [`0x001a_effects`](0x001a_effects). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                              | **What it is**                                        | **This week**                                          |
| ------------------------------------- | ----------------------------------------------------- | ------------------------------------------------------ |
| [`main.c`](0x001a_effects/main.c)     | The main loop. Here the program begins                | new or changed: `CheckJoystick`, `DrawPicture`, `main` |
| [`sound.c`](0x001a_effects/sound.c)   | Sound effects and the song                            | new                                                    |
| [`sound.h`](0x001a_effects/sound.h)   | The names in `sound.c` that other files may use       | new                                                    |
| [`text.c`](0x001a_effects/text.c)     | Words on the screen                                   | new or changed: some lines                             |
| [`text.h`](0x001a_effects/text.h)     | The names in `text.c` that other files may use        | new or changed: some lines                             |
| [`banner.h`](0x001a_effects/banner.h) | The names in `banner.s` that other files may use      | same as before                                         |
| [`banner.s`](0x001a_effects/banner.s) | Draws a line of text or the score, in assembly        | same as before                                         |
| [`font.s`](0x001a_effects/font.s)     | The pictures of the letters and digits                | same as before                                         |
| [`frame.c`](0x001a_effects/frame.c)   | Vertical sync, vertical blank, overscan and the timer | same as before                                         |
| [`frame.h`](0x001a_effects/frame.h)   | The names in `frame.c` that other files may use       | same as before                                         |
| [`place.s`](0x001a_effects/place.s)   | Places a sprite, in assembly                          | same as before                                         |

#### File: [`main.c`](0x001a_effects/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the word. */
#define LINES_ABOVE 90
/** Color of the word, white. */
#define COLOR_TEXT 0x0E
/** Directions of the joystick. */
#define WAYS 4

/** Word that is shown. */
static unsigned char g_word;

/** Joystick bit of each direction, 0 while pressed. */
static const unsigned char g_bits[WAYS] = {0x10, 0x20, 0x40, 0x80};
/** Sound of each direction. */
static const unsigned char g_sounds[WAYS] = {
    SOUND_STAR, SOUND_LAST, SOUND_HIT, SOUND_LIFE};
/** Word of each direction. */
static const unsigned char g_names[WAYS] = {
    TEXT_STAR, TEXT_LAST, TEXT_HIT, TEXT_LIFE};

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
 * @brief Plays the sound of the direction that is held.
 */
static void CheckJoystick(void) {
    unsigned char way;
    for (way = 0; way != WAYS; ++way) {
        if (!(RIOT.swcha & g_bits[way])) {
            SoundPlay(g_sounds[way]);
            g_word = g_names[way];
        }
    }
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    TextWord(g_word);
    BannerDrawTall();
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
        CheckJoystick();
        SoundUpdate();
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
| 9 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 14 | `#define LINES_ABOVE 90` | From now on, `LINES_ABOVE` means `90`. Scanlines above the word. It needs no memory. |
| 16 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of the word, white. It needs no memory. |
| 18 | `#define WAYS 4` | From now on, `WAYS` means `4`. Directions of the joystick. It needs no memory. |
| 21 | `static unsigned char g_word;` | The variable `g_word`: Word that is shown. It lies in the RAM. Only this file can use it. |
| 24 | `static const unsigned char g_bits[WAYS] = {0x10, 0x20, 0x40, 0x80};` | The table `g_bits`: Joystick bit of each direction, 0 while pressed. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `0x10`, down: `0x20`, left: `0x40`, right: `0x80`. |
| 26 | `static const unsigned char g_sounds[WAYS] = {` | The table `g_sounds`: Sound of each direction. It never changes, so it lies in the ROM. Only this file can use it. |
| 27 | `SOUND_STAR, SOUND_LAST, SOUND_HIT, SOUND_LIFE};` | The numbers in this line are for up: `SOUND_STAR` (1), down: `SOUND_LAST` (2), left: `SOUND_HIT` (3), right: `SOUND_LIFE` (4). |
| 29 | `static const unsigned char g_names[WAYS] = {` | The table `g_names`: Word of each direction. It never changes, so it lies in the ROM. Only this file can use it. |
| 30 | `TEXT_STAR, TEXT_LAST, TEXT_HIT, TEXT_LIFE};` | The numbers in this line are for up: `TEXT_STAR` (12), down: `TEXT_LAST` (24), left: `TEXT_HIT` (6), right: `TEXT_LIFE` (18). |
| 36 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 37 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 38 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 39 | `--lines;` | Takes 1 away from `lines`. |
| 40 | `}` | The end of the loop, back to its beginning. |
| 41 | `}` | The end of the function `Skip`. |
| 46 | `static void CheckJoystick(void) {` | The function `CheckJoystick` begins here. Plays the sound of the direction that is held. |
| 47 | `unsigned char way;` | Makes a small variable `way` for this function only. |
| 48 | `for (way = 0; way != WAYS; ++way) {` | A loop. It begins with `way = 0`. It goes on while `way != WAYS` is true, and does `++way` after each round. `WAYS` is `4`: Directions of the joystick. `!=` asks if both sides are different. |
| 49 | `if (!(RIOT.swcha & g_bits[way])) {` | Is `!(RIOT.swcha & g_bits[way])` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `g_bits`: Joystick bit of each direction, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 50 | `SoundPlay(g_sounds[way]);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `g_sounds[way]`. After that, the program goes on here. `g_sounds`: Sound of each direction. |
| 51 | `g_word = g_names[way];` | Puts `g_names[way]` into `g_word`. `g_word`: Word that is shown. `g_names`: Word of each direction. |
| 52 | `}` | The end of this part. |
| 53 | `}` | The end of the loop, back to its beginning. |
| 54 | `}` | The end of the function `CheckJoystick`. |
| 59 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 60 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 61 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the word. |
| 62 | `TextWord(g_word);` | Calls the function `TextWord`: Puts a word into the banner. It gets `g_word`. After that, the program goes on here. `g_word`: Word that is shown. |
| 63 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 64 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 65 | `}` | The end of the function `DrawPicture`. |
| 70 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 71 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white. |
| 72 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white. |
| 73 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 74 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 75 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 76 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 77 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 78 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 79 | `CheckJoystick();` | Calls the function `CheckJoystick`: Plays the sound of the direction that is held. After that, the program goes on here. |
| 80 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 81 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 82 | `}` | The end of the loop, back to its beginning. |
| 83 | `}` | The end of the function `main`. |

#### File: [`sound.c`](0x001a_effects/sound.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "sound.h"
#include <atari2600.h>

/** Loudest volume. */
#define VOLUME_MAX 15

/** Frames until the sound ends. */
static unsigned char g_left;
/** Pitch of the sound. Higher numbers sound lower. */
static unsigned char g_pitch;
/** Added to the pitch every frame. */
static unsigned char g_slide;

/** Type of each sound: tone, buzz or noise. */
static const unsigned char g_types[] = {4, 12, 4, 8, 12, 4};
/** First pitch of each sound. */
static const unsigned char g_pitches[] = {14, 14, 26, 6, 20, 24};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] = {255, 255, 255, 1, 255, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] = {4, 10, 24, 30, 18, 22};

void __fastcall__ SoundPlay(unsigned char sound) {
    TIA.audc0 = g_types[sound];
    g_pitch = g_pitches[sound];
    g_slide = g_slides[sound];
    g_left = g_lengths[sound];
}

void SoundUpdate(void) {
    TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;
    if (!g_left)
        return;
    --g_left;
    TIA.audf0 = g_pitch;
    g_pitch += g_slide;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 11 | `#define VOLUME_MAX 15` | From now on, `VOLUME_MAX` means `15`. Loudest volume. It needs no memory. |
| 14 | `static unsigned char g_left;` | The variable `g_left`: Frames until the sound ends. It lies in the RAM. Only this file can use it. |
| 16 | `static unsigned char g_pitch;` | The variable `g_pitch`: Pitch of the sound. It lies in the RAM. Only this file can use it. |
| 18 | `static unsigned char g_slide;` | The variable `g_slide`: Added to the pitch every frame. It lies in the RAM. Only this file can use it. |
| 21 | `static const unsigned char g_types[] = {4, 12, 4, 8, 12, 4};` | The table `g_types`: Type of each sound: tone, buzz or noise. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `4`, a star: `12`, the last star of a level: `4`, a rock hits the catcher: `8`, one more life: `12`, a new level begins: `4`. |
| 23 | `static const unsigned char g_pitches[] = {14, 14, 26, 6, 20, 24};` | The table `g_pitches`: First pitch of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `14`, a star: `14`, the last star of a level: `26`, a rock hits the catcher: `6`, one more life: `20`, a new level begins: `24`. |
| 25 | `static const unsigned char g_slides[] = {255, 255, 255, 1, 255, 255};` | The table `g_slides`: Pitch change of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `255`, a star: `255`, the last star of a level: `255`, a rock hits the catcher: `1`, one more life: `255`, a new level begins: `255`. |
| 27 | `static const unsigned char g_lengths[] = {4, 10, 24, 30, 18, 22};` | The table `g_lengths`: Length of each sound in frames. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a hop to the next lane: `4`, a star: `10`, the last star of a level: `24`, a rock hits the catcher: `30`, one more life: `18`, a new level begins: `22`. |
| 29 | `void __fastcall__ SoundPlay(unsigned char sound) {` | The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_STAR. |
| 30 | `TIA.audc0 = g_types[sound];` | Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise. |
| 31 | `g_pitch = g_pitches[sound];` | Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound. |
| 32 | `g_slide = g_slides[sound];` | Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound. |
| 33 | `g_left = g_lengths[sound];` | Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames. |
| 34 | `}` | The end of the function `SoundPlay`. |
| 36 | `void SoundUpdate(void) {` | The function `SoundUpdate` begins here. Plays one frame of all sounds. |
| 37 | `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;` | Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 38 | `if (!g_left)` | Is `!g_left` true? Then the next part runs. `g_left`: Frames until the sound ends. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 39 | `return;` | Leaves the function now. |
| 40 | `--g_left;` | Takes 1 away from `g_left`. `g_left`: Frames until the sound ends. |
| 41 | `TIA.audf0 = g_pitch;` | Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound. |
| 42 | `g_pitch += g_slide;` | Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame. |
| 43 | `}` | The end of the function `SoundUpdate`. |

#### File: [`sound.h`](0x001a_effects/sound.h)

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

/**
 * @brief Starts a sound, in place of the one playing.
 * @param sound Number of the sound, such as SOUND_STAR.
 */
void __fastcall__ SoundPlay(unsigned char sound);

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
| 27 | `void __fastcall__ SoundPlay(unsigned char sound);` | Says that there is a function `SoundPlay`. Its code is in another file. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_STAR. |
| 32 | `void SoundUpdate(void);` | Says that there is a function `SoundUpdate`. Its code is in another file. Plays one frame of all sounds. |
| 34 | `#endif` | The end of `#ifndef`. |

#### File: [`text.c`](0x001a_effects/text.c)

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
    10, 17, 19, 13, 10, 10,    /* HIT */
    10, 12, 13, 14, 15, 10,    /* STAR */
    10, 25, 19, 18, 20, 10,    /* LIFE */
    10, 25, 14, 12, 13, 10}; /* LAST */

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
| 19 | `10, 17, 19, 13, 10, 10,    /* HIT */` | The numbers in this line are for entry 6: `10`, entry 7: `17`, entry 8: `19`, entry 9: `13`, entry 10: `10`, entry 11: `10`. The comment says what it is: HIT. |
| 20 | `10, 12, 13, 14, 15, 10,    /* STAR */` | The numbers in this line are for entry 12: `10`, entry 13: `12`, entry 14: `13`, entry 15: `14`, entry 16: `15`, entry 17: `10`. The comment says what it is: STAR. |
| 21 | `10, 25, 19, 18, 20, 10,    /* LIFE */` | The numbers in this line are for entry 18: `10`, entry 19: `25`, entry 20: `19`, entry 21: `18`, entry 22: `20`, entry 23: `10`. The comment says what it is: LIFE. |
| 22 | `10, 25, 14, 12, 13, 10}; /* LAST */` | The numbers in this line are for entry 24: `10`, entry 25: `25`, entry 26: `14`, entry 27: `12`, entry 28: `13`, entry 29: `10`. The comment says what it is: LAST. |
| 24 | `void __fastcall__ TextLetter(unsigned char letter) {` | The function `TextLetter` begins here. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 25 | `g_banner[g_text_place] = letter << 3;` | Puts `letter << 3` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 26 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 27 | `g_banner[g_text_place] = (unsigned)g_font >> 8;` | Puts `(unsigned)g_font >> 8` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `g_font`: Table of the letters, on a page of its own. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 28 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 29 | `}` | The end of the function `TextLetter`. |
| 31 | `void __fastcall__ TextDigits(unsigned char digits) {` | The function `TextDigits` begins here. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 32 | `TextLetter(digits >> 4);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits >> 4`. After that, the program goes on here. `>> 4` moves all bits 4 to the right. That divides by 16. |
| 33 | `TextLetter(digits & 0x0F);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits & 0x0F`. After that, the program goes on here. `&` keeps only the bits that are 1 on both sides. |
| 34 | `}` | The end of the function `TextDigits`. |
| 36 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_HIT. |
| 37 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 38 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 39 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 40 | `++word;` | Adds 1 to `word`. |
| 41 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 42 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x001a_effects/text.h)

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
/** The word HIT. */
#define TEXT_HIT 6
/** The word STAR. */
#define TEXT_STAR 12
/** The word LIFE. */
#define TEXT_LIFE 18
/** The word LAST. */
#define TEXT_LAST 24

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
 *             TEXT_HIT.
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
| 16 | `#define TEXT_HIT 6` | From now on, `TEXT_HIT` means `6`. The word HIT. It needs no memory. |
| 18 | `#define TEXT_STAR 12` | From now on, `TEXT_STAR` means `12`. The word STAR. It needs no memory. |
| 20 | `#define TEXT_LIFE 18` | From now on, `TEXT_LIFE` means `18`. The word LIFE. It needs no memory. |
| 22 | `#define TEXT_LAST 24` | From now on, `TEXT_LAST` means `24`. The word LAST. It needs no memory. |
| 25 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 31 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 37 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 44 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_HIT. |
| 46 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x001a_effects/banner.h)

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

#### File: [`banner.s`](0x001a_effects/banner.s)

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

#### File: [`font.s`](0x001a_effects/font.s)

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

#### File: [`frame.c`](0x001a_effects/frame.c)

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

#### File: [`frame.h`](0x001a_effects/frame.h)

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

#### File: [`place.s`](0x001a_effects/place.s)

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
> stepWhile pc!=f1a8  main
```

### `main` in `main.c`

#### Step 1 of 35, `main.c` line 71: `TIA.colup0 = COLOR_TEXT;`

```text
> stepWhile pc!=f1ac      frame 0  line 37  cycle 20
F1A8  lda #$0e
F1AA  sta colup0
A=0E  X=00  Y=00  SP=FD  PC=F1AC
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 FC F0
```

- **What:** Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 2 of 35, `main.c` line 72: `TIA.colup1 = COLOR_TEXT;`

```text
> stepWhile pc!=f1ae      frame 0  line 37  cycle 23
F1AC  sta colup1
A=0E  X=00  Y=00  SP=FD  PC=F1AE
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 FC F0
```

- **What:** Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 3 of 35, `main.c` line 74: `FrameBegin();`

```text
> stepWhile pc!=f100      frame 0  line 37  cycle 29
F1AE  jsr FrameBegin
A=0E  X=00  Y=00  SP=FB  PC=F100
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*B0*F1 FC F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f1b1` to go on.

#### Step 4 of 35, `main.c` line 75: `BannerPlace();`

```text
> stepWhile pc!=f299      frame 1  line 0  cycle 21
F1B1  jsr BannerPlace
A=27  X=00  Y=00  SP=FB  PC=F299
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*B3 F1 FC F0
```

- **What:** Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b4` to go on.

#### Step 5 of 35, `main.c` line 76: `FrameWaitVisible();`

```text
> stepWhile pc!=f116      frame 1  line 5  cycle 15
F1B4  jsr FrameWaitVisible
A=20  X=01  Y=00  SP=FB  PC=F116
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 A6 F2*B6 F1 FC F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b7` to go on.

#### Step 6 of 35, `main.c` line 77: `DrawPicture();`

```text
> stepWhile pc!=f194      frame 1  line 34  cycle 12
F1B7  jsr DrawPicture
A=00  X=01  Y=00  SP=FB  PC=F194
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 18 F1*B9 F1 FC F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 7 of 35, `main.c` line 60: `FrameBeginPicture();`

```text
> stepWhile pc!=f11e      frame 1  line 34  cycle 18
F194  jsr FrameBeginPicture
A=00  X=01  Y=00  SP=F9  PC=F11E
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*96 F1 B9 F1 FC F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f197` to go on.

#### Step 8 of 35, `main.c` line 61: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f149      frame 1  line 34  cycle 43
F197  lda #$5a
F199  jsr Skip
A=5A  X=01  Y=00  SP=F9  PC=F149
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*9B F1 B9 F1 FC F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the word.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f19c` to go on.

#### Step 9 of 35, `main.c` line 62: `TextWord(g_word);`

```text
> stepWhile pc!=f274      frame 1  line 125  cycle 53
F19C  lda g_word
F19F  jsr TextWord
A=00  X=01  Y=00  SP=F9  PC=F274
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 DA   F3 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   4B F1*A1 F1 B9 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `g_word`. After that, the program goes on here. `g_word`: Word that is shown.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 125 after the vertical sync, at pixel 91.

The program runs through lines that you know. Type `stepWhile pc!=f1a2` to go on.

#### Step 10 of 35, `main.c` line 63: `BannerDrawTall();`

```text
> stepWhile pc!=f2fc      frame 1  line 139  cycle 51
F1A2  jsr BannerDrawTall
A=0C  X=00  Y=00  SP=F9  PC=F2FC
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 00 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   85 F2*A4 F1 B9 F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 139 after the vertical sync, at pixel 85.

The program runs through lines that you know. Type `stepWhile pc!=f1a5` to go on.

#### Step 11 of 35, `main.c` line 64: `FrameEndPicture();`

```text
> stepWhile pc!=f128      frame 1  line 157  cycle 19
F1A5  jmp FrameEndPicture
A=00  X=00  Y=00  SP=FB  PC=F128
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 A4 F1 B9 F1 FC F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 157 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1ba` to go on.

#### Step 12 of 35, `main.c` line 78: `FrameBeginOverscan();`

```text
> stepWhile pc!=f134      frame 1  line 227  cycle 17
F1BA  jsr FrameBeginOverscan
A=02  X=00  Y=00  SP=FB  PC=F134
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1*BC F1 FC F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1bd` to go on.

#### Step 13 of 35, `main.c` line 79: `CheckJoystick();`

```text
> stepWhile pc!=f164      frame 1  line 228  cycle 18
F1BD  jsr CheckJoystick
A=24  X=00  Y=00  SP=FB  PC=F164
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1*BF F1 FC F0
```

- **What:** Calls the function `CheckJoystick`: Plays the sound of the direction that is held. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

### `CheckJoystick` in `main.c`

#### Step 14 of 35, `main.c` line 48: `for (way = 0; way != WAYS; ++way) {`

```text
> stepWhile pc!=f170      frame 1  line 228  cycle 32
F164  lda #$00
F166  sta M0001
F169  lda M0001
F16C  cmp #$04
F16E  beq $f193
A=00  X=00  Y=00  SP=FB  PC=F170
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 BF F1 FC F0
```

- **What:** A loop. It begins with `way = 0`. It goes on while `way != WAYS` is true, and does `++way` after each round. `WAYS` is `4`: Directions of the joystick.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 28.

#### Step 15 of 35, `main.c` line 49: `if (!(RIOT.swcha & g_bits[way])) {`

```text
> stepWhile pc!=f18d      frame 1  line 228  cycle 47
F170  lda SWCHA
F173  ldy M0001
F176  and g_bits,y
F179  bne $f18d
A=10  X=00  Y=00  SP=FB  PC=F18D
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 BF F1 FC F0
```

- **What:** Is `!(RIOT.swcha & g_bits[way])` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `g_bits`: Joystick bit of each direction, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 73.

#### Step 16 of 35, `main.c` line 48: `for (way = 0; way != WAYS; ++way) {`

```text
> stepWhile pc!=f170      frame 1  line 228  cycle 64
F18D  inc M0001
F190  jmp $f169
F169  lda M0001
F16C  cmp #$04
F16E  beq $f193
A=01  X=00  Y=00  SP=FB  PC=F170
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00*01 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 BF F1 FC F0
```

- **What:** A loop. It begins with `way = 0`. It goes on while `way != WAYS` is true, and does `++way` after each round. `WAYS` is `4`: Directions of the joystick.
- **RAM:** `M0001` at `$AA` was 0 and is now **1**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 124.

The program runs through lines that you know. Type `stepWhile pc!=f193` to go on.

#### Step 17 of 35, `main.c` line 54: `}`

```text
> stepWhile pc!=f1c0      frame 1  line 230  cycle 15
F193  rts
A=04  X=00  Y=03  SP=FD  PC=F1C0
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 BF F1 FC F0
```

- **What:** The end of the function `CheckJoystick`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 18 of 35, `main.c` line 80: `SoundUpdate();`

```text
> stepWhile pc!=f1fa      frame 1  line 230  cycle 21
F1C0  jsr SoundUpdate
A=04  X=00  Y=03  SP=FB  PC=F1FA
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1*C2 F1 FC F0
```

- **What:** Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

### `SoundUpdate` in `sound.c`

#### Step 19 of 35, `sound.c` line 37: `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;`

```text
> stepWhile pc!=f20b      frame 1  line 230  cycle 37
F1FA  lda g_left
F1FD  cmp #$10
F1FF  bcc $f206
F206  lda g_left
F209  sta audv0
A=00  X=00  Y=03  SP=FB  PC=F20B
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 C2 F1 FC F0
```

- **What:** Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV0` gets `$00`.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 43.

#### Step 20 of 35, `sound.c` line 38: `if (!g_left)`

```text
> stepWhile pc!=f20e      frame 1  line 230  cycle 41
F20B  lda g_left
A=00  X=00  Y=03  SP=FB  PC=F20E
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 C2 F1 FC F0
```

- **What:** Is `!g_left` true? Then the next part runs. `g_left`: Frames until the sound ends.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 55.

#### Step 21 of 35, `sound.c` line 39: `return;`

```text
> stepWhile pc!=f222      frame 1  line 230  cycle 44
F20E  beq $f222
A=00  X=00  Y=03  SP=FB  PC=F222
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 C2 F1 FC F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 64.

#### Step 22 of 35, `sound.c` line 43: `}`

```text
> stepWhile pc!=f1c3      frame 1  line 230  cycle 50
F222  rts
A=00  X=00  Y=03  SP=FD  PC=F1C3
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 C2 F1 FC F0
```

- **What:** The end of the function `SoundUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 82.

#### Step 23 of 35, `main.c` line 81: `FrameWaitEnd();`

```text
> stepWhile pc!=f13e      frame 1  line 230  cycle 56
F1C3  jsr FrameWaitEnd
A=00  X=00  Y=03  SP=FB  PC=F13E
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1*C5 F1 FC F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 100.

The program runs through lines that you know. Type `stepWhile pc!=f1c6` to go on.

#### Step 24 of 35, `main.c` line 82: `}`

```text
> stepWhile pc!=f1ae      frame 1  line 258  cycle 45
F1C6  jmp $f1ae
A=80  X=00  Y=03  SP=FD  PC=F1AE
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 04 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2 2A F1 C5 F1 FC F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 67.

---

**Hold the joystick up.** Start the program again, and type:

```text
> stepWhile pc!=f164  CheckJoystick
> joy0Up 0  up is held
> stepWhile pc!=f17b  here the steps begin
```

#### Step 25 of 35, `main.c` line 50: `SoundPlay(g_sounds[way]);`

```text
> stepWhile pc!=f1c9      frame 1  line 228  cycle 60
F17B  ldy M0001
F17E  lda g_sounds,y
F181  jsr SoundPlay
A=01  X=00  Y=00  SP=F9  PC=F1C9
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 06   00 00 00 00 00 00 25 F2   FE F2*83 F1 BF F1 FC F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `g_sounds[way]`. After that, the program goes on here. `g_sounds`: Sound of each direction.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 112.

### `SoundPlay` in `sound.c`

#### Step 26 of 35, `sound.c` line 29: `void __fastcall__ SoundPlay(unsigned char sound) {`

```text
> stepWhile pc!=f1cc      frame 1  line 229  cycle 14
F1C9  jsr pusha
F386  ldy c_sp
F388  beq $f391
F38A  dec c_sp
F38C  ldy #$00
F38E  sta (c_sp),y
F390  rts
A=01  X=00  Y=00  SP=F9  PC=F1CC
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00*EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A*01   00 00 00 00 00 00 25 F2  *CB*F1 83 F1 BF F1 FC F0
```

- **What:** The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_STAR.
- **RAM:** `c_sp` at `$8F` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 27 of 35, `sound.c` line 30: `TIA.audc0 = g_types[sound];`

```text
> stepWhile pc!=f1d6      frame 1  line 229  cycle 30
F1CC  ldy #$00
F1CE  lda (c_sp),y
F1D0  tay
F1D1  lda g_types,y
F1D4  sta audc0
A=0C  X=00  Y=01  SP=F9  PC=F1D6
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 BF F1 FC F0
```

- **What:** Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDC0` gets `$0C`.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 22.

#### Step 28 of 35, `sound.c` line 31: `g_pitch = g_pitches[sound];`

```text
> stepWhile pc!=f1e1      frame 1  line 229  cycle 47
F1D6  ldy #$00
F1D8  lda (c_sp),y
F1DA  tay
F1DB  lda g_pitches,y
F1DE  sta g_pitch
A=0E  X=00  Y=01  SP=F9  PC=F1E1
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00*0E 00 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 BF F1 FC F0
```

- **What:** Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound.
- **RAM:** `g_pitch` at `$AC` was 0 and is now **14**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 73.

#### Step 29 of 35, `sound.c` line 32: `g_slide = g_slides[sound];`

```text
> stepWhile pc!=f1ec      frame 1  line 229  cycle 64
F1E1  ldy #$00
F1E3  lda (c_sp),y
F1E5  tay
F1E6  lda g_slides,y
F1E9  sta g_slide
A=FF  X=00  Y=01  SP=F9  PC=F1EC
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 0E*FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 BF F1 FC F0
```

- **What:** Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound.
- **RAM:** `g_slide` at `$AD` was 0 and is now **255**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 124.

#### Step 30 of 35, `sound.c` line 33: `g_left = g_lengths[sound];`

```text
> stepWhile pc!=f1f7      frame 1  line 230  cycle 5
F1EC  ldy #$00
F1EE  lda (c_sp),y
F1F0  tay
F1F1  lda g_lengths,y
F1F4  sta g_left
A=0A  X=00  Y=01  SP=F9  PC=F1F7
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00*0A 0E FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 BF F1 FC F0
```

- **What:** Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames.
- **RAM:** `g_left` at `$AB` was 0 and is now **10**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 31 of 35, `sound.c` line 34: `}`

```text
> stepWhile pc!=f184      frame 1  line 230  cycle 22
F1F7  jmp incsp1
F37B  inc c_sp
F37D  bne $f381
F381  rts
A=0A  X=00  Y=01  SP=FB  PC=F184
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00*F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 0A 0E FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 BF F1 FC F0
```

- **What:** The end of the function `SoundPlay`.
- **RAM:** `c_sp` at `$8F` was 239 and is now **240**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 32 of 35, `main.c` line 51: `g_word = g_names[way];`

```text
> stepWhile pc!=f18d      frame 1  line 230  cycle 34
F184  ldy M0001
F187  lda g_names,y
F18A  sta g_word
A=0C  X=00  Y=00  SP=FB  PC=F18D
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00*0C 00 0A 0E FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 BF F1 FC F0
```

- **What:** Puts `g_names[way]` into `g_word`. `g_word`: Word that is shown. `g_names`: Word of each direction.
- **RAM:** `g_word` at `$A9` was 0 and is now **12**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 34.

The program runs through lines that you know. Type `stepWhile pc!=f210` to go on.

#### Step 33 of 35, `sound.c` line 40: `--g_left;`

```text
> stepWhile pc!=f213      frame 1  line 232  cycle 36
F210  dec g_left
A=0A  X=00  Y=03  SP=FB  PC=F213
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 04*09 0E FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 C2 F1 FC F0
```

- **What:** Takes 1 away from `g_left`. `g_left`: Frames until the sound ends.
- **RAM:** `g_left` at `$AB` was 10 and is now **9**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 40.

#### Step 34 of 35, `sound.c` line 41: `TIA.audf0 = g_pitch;`

```text
> stepWhile pc!=f218      frame 1  line 232  cycle 43
F213  lda g_pitch
F216  sta audf0
A=0E  X=00  Y=03  SP=FB  PC=F218
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 04 09 0E FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 C2 F1 FC F0
```

- **What:** Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDF0` gets `$0E`.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 61.

#### Step 35 of 35, `sound.c` line 42: `g_pitch += g_slide;`

```text
> stepWhile pc!=f222      frame 1  line 232  cycle 57
F218  lda g_slide
F21B  clc
F21C  adc g_pitch
F21F  sta g_pitch
A=0D  X=00  Y=03  SP=FB  PC=F222
$80  50 F0 50 F0 50 F0 50 F0   50 F0 50 F0 FF 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 0C 04 09*0D FF 0C 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 25 F2   CB F1 83 F1 C2 F1 FC F0
```

- **What:** Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame.
- **RAM:** `g_pitch` at `$AC` was 14 and is now **13**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 103.

---

[Back to Week 26](WEEK26.md) | [All weeks](../README.md#syllabus)

# Week 27a: Every Line and Every Step in Stella

This is the second notebook of [Week 27](WEEK27.md), *A Song: Notes, Beats and Pauses*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 27 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK27-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$A9` `g_button`, `$AA` `g_next`, `$AC` `g_left`, `$AD` `g_pitch`, `$AE` `g_slide`, `$AF` `g_note`, `$B0` `g_note_left`, `$B1` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 727 lines, in the folder [`0x001b_song`](0x001b_song). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                           | **What it is**                                        | **This week**                                                                                |
| ---------------------------------- | ----------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| [`main.c`](0x001b_song/main.c)     | The main loop. Here the program begins                | new or changed: `CheckButton`, `DrawPicture`, `main`                                         |
| [`sound.c`](0x001b_song/sound.c)   | Sound effects and the song                            | new or changed: `SoundInit`, `SoundSong`, `PlayNote`, `NextNote`, `PlaySound`, `SoundUpdate` |
| [`sound.h`](0x001b_song/sound.h)   | The names in `sound.c` that other files may use       | new or changed: some lines                                                                   |
| [`text.c`](0x001b_song/text.c)     | Words on the screen                                   | new or changed: some lines                                                                   |
| [`text.h`](0x001b_song/text.h)     | The names in `text.c` that other files may use        | new or changed: some lines                                                                   |
| [`banner.h`](0x001b_song/banner.h) | The names in `banner.s` that other files may use      | same as before                                                                               |
| [`banner.s`](0x001b_song/banner.s) | Draws a line of text or the score, in assembly        | same as before                                                                               |
| [`font.s`](0x001b_song/font.s)     | The pictures of the letters and digits                | same as before                                                                               |
| [`frame.c`](0x001b_song/frame.c)   | Vertical sync, vertical blank, overscan and the timer | same as before                                                                               |
| [`frame.h`](0x001b_song/frame.h)   | The names in `frame.c` that other files may use       | same as before                                                                               |
| [`place.s`](0x001b_song/place.s)   | Places a sprite, in assembly                          | same as before                                                                               |

#### File: [`main.c`](0x001b_song/main.c)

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
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80

/** The button in the frame before. */
static unsigned char g_button;
/** First note of the song that comes next. */
static unsigned char g_next;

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
 * @brief Starts a song at each press of the button. It is the
 *        other one each time.
 */
static void CheckButton(void) {
    unsigned char button = TIA.inpt4 & BUTTON_UP;
    if (!button && g_button) {
        SoundPlay(SOUND_STAR);
        SoundSong(g_next);
        g_next = SONG_OVER - g_next;
    }
    g_button = button;
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    TextWord(TEXT_SONG);
    BannerDrawTall();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    SoundInit();
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        CheckButton();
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
| 18 | `#define BUTTON_UP 0x80` | From now on, `BUTTON_UP` means `0x80`. Button bit, 0 while pressed. It needs no memory. |
| 21 | `static unsigned char g_button;` | The variable `g_button`: The button in the frame before. It lies in the RAM. Only this file can use it. |
| 23 | `static unsigned char g_next;` | The variable `g_next`: First note of the song that comes next. It lies in the RAM. Only this file can use it. |
| 29 | `static void __fastcall__ Skip(unsigned char lines) {` | The function `Skip` begins here. Waits for some scanlines. It gets the number `lines`: Number of the scanlines. |
| 30 | `while (lines) {` | Repeats the next part while `lines` is true, so not 0. |
| 31 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 32 | `--lines;` | Takes 1 away from `lines`. |
| 33 | `}` | The end of the loop, back to its beginning. |
| 34 | `}` | The end of the function `Skip`. |
| 40 | `static void CheckButton(void) {` | The function `CheckButton` begins here. Starts a song at each press of the button. |
| 41 | `unsigned char button = TIA.inpt4 & BUTTON_UP;` | Makes a small variable `button` for this function only, and puts `TIA.inpt4 & BUTTON_UP` into it. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed. `&` keeps only the bits that are 1 on both sides. |
| 42 | `if (!button && g_button) {` | Is `!button && g_button` true? Then the next part runs. `g_button`: The button in the frame before. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 43 | `SoundPlay(SOUND_STAR);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_STAR`. After that, the program goes on here. `SOUND_STAR` is `1`: A star. |
| 44 | `SoundSong(g_next);` | Calls the function `SoundSong`: Starts a song. It gets `g_next`. After that, the program goes on here. `g_next`: First note of the song that comes next. |
| 45 | `g_next = SONG_OVER - g_next;` | Puts `SONG_OVER - g_next` into `g_next`. `g_next`: First note of the song that comes next. `SONG_OVER` is `17`: First note of the sad song. |
| 46 | `}` | The end of this part. |
| 47 | `g_button = button;` | Puts `button` into `g_button`. `g_button`: The button in the frame before. |
| 48 | `}` | The end of the function `CheckButton`. |
| 53 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws the whole picture. |
| 54 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 55 | `Skip(LINES_ABOVE);` | Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the word. |
| 56 | `TextWord(TEXT_SONG);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_SONG`. After that, the program goes on here. `TEXT_SONG` is `6`: The word SONG. |
| 57 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 58 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 59 | `}` | The end of the function `DrawPicture`. |
| 64 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 65 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white. |
| 66 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white. |
| 67 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 68 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 69 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 70 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 71 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 72 | `DrawPicture();` | Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here. |
| 73 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 74 | `CheckButton();` | Calls the function `CheckButton`: Starts a song at each press of the button. After that, the program goes on here. |
| 75 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 76 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 77 | `}` | The end of the loop, back to its beginning. |
| 78 | `}` | The end of the function `main`. |

#### File: [`sound.c`](0x001b_song/sound.c)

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

#### File: [`sound.h`](0x001b_song/sound.h)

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

#### File: [`text.c`](0x001b_song/text.c)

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
    10, 12, 23, 11, 21, 10}; /* SONG */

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
| 19 | `10, 12, 23, 11, 21, 10}; /* SONG */` | The numbers in this line are for entry 6: `10`, entry 7: `12`, entry 8: `23`, entry 9: `11`, entry 10: `21`, entry 11: `10`. The comment says what it is: SONG. |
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
| 33 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_SONG. |
| 34 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 35 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 36 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 37 | `++word;` | Adds 1 to `word`. |
| 38 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 39 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x001b_song/text.h)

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
/** The word SONG. */
#define TEXT_SONG 6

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
 *             TEXT_SONG.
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
| 16 | `#define TEXT_SONG 6` | From now on, `TEXT_SONG` means `6`. The word SONG. It needs no memory. |
| 19 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 25 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 31 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 38 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_SONG. |
| 40 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x001b_song/banner.h)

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

#### File: [`banner.s`](0x001b_song/banner.s)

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

#### File: [`font.s`](0x001b_song/font.s)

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

#### File: [`frame.c`](0x001b_song/frame.c)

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

#### File: [`frame.h`](0x001b_song/frame.h)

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

#### File: [`place.s`](0x001b_song/place.s)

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
> stepWhile pc!=f1a3  main
```

### `main` in `main.c`

#### Step 1 of 55, `main.c` line 65: `TIA.colup0 = COLOR_TEXT;`

```text
> stepWhile pc!=f1a7      frame 0  line 37  cycle 20
F1A3  lda #$0e
F1A5  sta colup0
A=0E  X=00  Y=00  SP=FD  PC=F1A7
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 FC F0
```

- **What:** Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 2 of 55, `main.c` line 66: `TIA.colup1 = COLOR_TEXT;`

```text
> stepWhile pc!=f1a9      frame 0  line 37  cycle 23
F1A7  sta colup1
A=0E  X=00  Y=00  SP=FD  PC=F1A9
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 FC F0
```

- **What:** Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the word, white.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$0E`.
- **Picture:** There is no frame yet.

#### Step 3 of 55, `main.c` line 67: `SoundInit();`

```text
> stepWhile pc!=f1c7      frame 0  line 37  cycle 29
F1A9  jsr SoundInit
A=0E  X=00  Y=00  SP=FB  PC=F1C7
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*AB*F1 FC F0
```

- **What:** Calls the function `SoundInit`: Stops all sound. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `SoundInit` in `sound.c`

#### Step 4 of 55, `sound.c` line 52: `g_left = 0;`

```text
> stepWhile pc!=f1cc      frame 0  line 37  cycle 35
F1C7  lda #$00
F1C9  sta g_left
A=00  X=00  Y=00  SP=FB  PC=F1CC
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 AB F1 FC F0
```

- **What:** Puts `0` into `g_left`. `g_left`: Frames until the sound ends.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 5 of 55, `sound.c` line 53: `g_note = SONG_OVER - 1;`

```text
> stepWhile pc!=f1d1      frame 0  line 37  cycle 41
F1CC  lda #$10
F1CE  sta g_note
A=10  X=00  Y=00  SP=FB  PC=F1D1
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 AB F1 FC F0
```

- **What:** Puts `SONG_OVER - 1` into `g_note`. `g_note`: Next note of the song. `SONG_OVER` is `17`: First note of the sad song.
- **RAM:** `g_note` at `$AF` was 0 and is now **16**.
- **Picture:** There is no frame yet.

#### Step 6 of 55, `sound.c` line 54: `g_note_left = 0;`

```text
> stepWhile pc!=f1d6      frame 0  line 37  cycle 47
F1D1  lda #$00
F1D3  sta g_note_left
A=00  X=00  Y=00  SP=FB  PC=F1D6
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 AB F1 FC F0
```

- **What:** Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 55, `sound.c` line 55: `}`

```text
> stepWhile pc!=f1ac      frame 0  line 37  cycle 53
F1D6  rts
A=00  X=00  Y=00  SP=FD  PC=F1AC
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 AB F1 FC F0
```

- **What:** The end of the function `SoundInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 8 of 55, `main.c` line 69: `FrameBegin();`

```text
> stepWhile pc!=f100      frame 0  line 37  cycle 59
F1AC  jsr FrameBegin
A=00  X=00  Y=00  SP=FB  PC=F100
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*AE F1 FC F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f1af` to go on.

#### Step 9 of 55, `main.c` line 70: `BannerPlace();`

```text
> stepWhile pc!=f30f      frame 1  line 0  cycle 21
F1AF  jsr BannerPlace
A=27  X=00  Y=00  SP=FB  PC=F30F
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*B1 F1 FC F0
```

- **What:** Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b2` to go on.

#### Step 10 of 55, `main.c` line 71: `FrameWaitVisible();`

```text
> stepWhile pc!=f116      frame 1  line 5  cycle 15
F1B2  jsr FrameWaitVisible
A=20  X=01  Y=00  SP=FB  PC=F116
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C F3*B4 F1 FC F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b5` to go on.

#### Step 11 of 55, `main.c` line 72: `DrawPicture();`

```text
> stepWhile pc!=f190      frame 1  line 34  cycle 12
F1B5  jsr DrawPicture
A=00  X=01  Y=00  SP=FB  PC=F190
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 18 F1*B7 F1 FC F0
```

- **What:** Calls the function `DrawPicture`: Draws the whole picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

### `DrawPicture` in `main.c`

#### Step 12 of 55, `main.c` line 54: `FrameBeginPicture();`

```text
> stepWhile pc!=f11e      frame 1  line 34  cycle 18
F190  jsr FrameBeginPicture
A=00  X=01  Y=00  SP=F9  PC=F11E
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*92 F1 B7 F1 FC F0
```

- **What:** Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f193` to go on.

#### Step 13 of 55, `main.c` line 55: `Skip(LINES_ABOVE);`

```text
> stepWhile pc!=f149      frame 1  line 34  cycle 43
F193  lda #$5a
F195  jsr Skip
A=5A  X=01  Y=00  SP=F9  PC=F149
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*97 F1 B7 F1 FC F0
```

- **What:** Calls the function `Skip`: Waits for some scanlines. It gets `LINES_ABOVE`. After that, the program goes on here. `LINES_ABOVE` is `90`: Scanlines above the word.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 34 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f198` to go on.

#### Step 14 of 55, `main.c` line 56: `TextWord(TEXT_SONG);`

```text
> stepWhile pc!=f2ea      frame 1  line 125  cycle 51
F198  lda #$06
F19A  jsr TextWord
A=06  X=01  Y=00  SP=F9  PC=F2EA
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 7B   F4 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   4B F1*9C F1 B7 F1 FC F0
```

- **What:** Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_SONG`. After that, the program goes on here. `TEXT_SONG` is `6`: The word SONG.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 125 after the vertical sync, at pixel 85.

The program runs through lines that you know. Type `stepWhile pc!=f19d` to go on.

#### Step 15 of 55, `main.c` line 57: `BannerDrawTall();`

```text
> stepWhile pc!=f372      frame 1  line 139  cycle 54
F19D  jsr BannerDrawTall
A=0C  X=00  Y=00  SP=F9  PC=F372
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 00 00 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   FB F2*9F F1 B7 F1 FC F0
```

- **What:** Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 139 after the vertical sync, at pixel 94.

The program runs through lines that you know. Type `stepWhile pc!=f1a0` to go on.

#### Step 16 of 55, `main.c` line 58: `FrameEndPicture();`

```text
> stepWhile pc!=f128      frame 1  line 157  cycle 19
F1A0  jmp FrameEndPicture
A=00  X=3C  Y=00  SP=FB  PC=F128
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 9F F1 B7 F1 FC F0
```

- **What:** Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 157 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1b8` to go on.

#### Step 17 of 55, `main.c` line 73: `FrameBeginOverscan();`

```text
> stepWhile pc!=f134      frame 1  line 227  cycle 17
F1B8  jsr FrameBeginOverscan
A=02  X=3C  Y=00  SP=FB  PC=F134
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1*BA F1 FC F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f1bb` to go on.

#### Step 18 of 55, `main.c` line 74: `CheckButton();`

```text
> stepWhile pc!=f164      frame 1  line 228  cycle 18
F1BB  jsr CheckButton
A=24  X=3C  Y=00  SP=FB  PC=F164
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1*BD F1 FC F0
```

- **What:** Calls the function `CheckButton`: Starts a song at each press of the button. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

### `CheckButton` in `main.c`

#### Step 19 of 55, `main.c` line 41: `unsigned char button = TIA.inpt4 & BUTTON_UP;`

```text
> stepWhile pc!=f16b      frame 1  line 228  cycle 27
F164  lda inpt4
F166  and #$80
F168  sta M0001
A=80  X=3C  Y=00  SP=FB  PC=F16B
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00*80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 BD F1 FC F0
```

- **What:** Makes a small variable `button` for this function only, and puts `TIA.inpt4 & BUTTON_UP` into it. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed.
- **RAM:** `M0001` at `$AB` was 0 and is now **128**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 13.

#### Step 20 of 55, `main.c` line 42: `if (!button && g_button) {`

```text
> stepWhile pc!=f189      frame 1  line 228  cycle 34
F16B  lda M0001
F16E  bne $f189
A=80  X=3C  Y=00  SP=FB  PC=F189
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 BD F1 FC F0
```

- **What:** Is `!button && g_button` true? Then the next part runs. `g_button`: The button in the frame before.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 34.

#### Step 21 of 55, `main.c` line 47: `g_button = button;`

```text
> stepWhile pc!=f18f      frame 1  line 228  cycle 42
F189  lda M0001
F18C  sta g_button
A=80  X=3C  Y=00  SP=FB  PC=F18F
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00*80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 BD F1 FC F0
```

- **What:** Puts `button` into `g_button`. `g_button`: The button in the frame before.
- **RAM:** `g_button` at `$A9` was 0 and is now **128**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 58.

#### Step 22 of 55, `main.c` line 48: `}`

```text
> stepWhile pc!=f1be      frame 1  line 228  cycle 48
F18F  rts
A=80  X=3C  Y=00  SP=FD  PC=F1BE
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 BD F1 FC F0
```

- **What:** The end of the function `CheckButton`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 76.

#### Step 23 of 55, `main.c` line 75: `SoundUpdate();`

```text
> stepWhile pc!=f218      frame 1  line 228  cycle 54
F1BE  jsr SoundUpdate
A=80  X=3C  Y=00  SP=FB  PC=F218
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1*C0 F1 FC F0
```

- **What:** Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 94.

### `SoundUpdate` in `sound.c`

#### Step 24 of 55, `sound.c` line 104: `if (g_note_left)`

```text
> stepWhile pc!=f223      frame 1  line 228  cycle 61
F218  lda g_note_left
F21B  beq $f223
A=00  X=3C  Y=00  SP=FB  PC=F223
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 C0 F1 FC F0
```

- **What:** Is `g_note_left` true? Then the next part runs. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 115.

#### Step 25 of 55, `sound.c` line 107: `NextNote();`

```text
> stepWhile pc!=f258      frame 1  line 228  cycle 67
F223  jsr NextNote
A=00  X=3C  Y=00  SP=F9  PC=F258
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3*25*F2 C0 F1 FC F0
```

- **What:** Calls the function `NextNote`: Goes on to the next note, until the song ends. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 133.

### `NextNote` in `sound.c`

#### Step 26 of 55, `sound.c` line 85: `TIA.audv1 = 0;`

```text
> stepWhile pc!=f25c      frame 1  line 228  cycle 72
F258  lda #$00
F25A  sta audv1
A=00  X=3C  Y=00  SP=F9  PC=F25C
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV1` gets `$00`.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 148.

#### Step 27 of 55, `sound.c` line 86: `if (g_notes[g_note] != SONG_END)`

```text
> stepWhile pc!=f26f      frame 1  line 229  cycle 9
F25C  ldy g_note
F25F  lda g_notes,y
F262  cmp #$ff
F264  beq $f26f
A=FF  X=3C  Y=10  SP=F9  PC=F26F
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** Is `g_notes[g_note] != SONG_END` true? Then the next part runs. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. `SONG_END` is `255`: The end of a song.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 28 of 55, `sound.c` line 88: `}`

```text
> stepWhile pc!=f226      frame 1  line 229  cycle 15
F26F  rts
A=FF  X=3C  Y=10  SP=FB  PC=F226
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** The end of the function `NextNote`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 29 of 55, `sound.c` line 108: `PlaySound();`

```text
> stepWhile pc!=f270      frame 1  line 229  cycle 18
F226  jmp PlaySound
A=FF  X=3C  Y=10  SP=FB  PC=F270
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** Calls the function `PlaySound`: Plays one frame of the sound. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

### `PlaySound` in `sound.c`

#### Step 30 of 55, `sound.c` line 95: `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;`

```text
> stepWhile pc!=f281      frame 1  line 229  cycle 34
F270  lda g_left
F273  cmp #$10
F275  bcc $f27c
F27C  lda g_left
F27F  sta audv0
A=00  X=3C  Y=10  SP=FB  PC=F281
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV0` gets `$00`.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 34.

#### Step 31 of 55, `sound.c` line 96: `if (!g_left)`

```text
> stepWhile pc!=f284      frame 1  line 229  cycle 38
F281  lda g_left
A=00  X=3C  Y=10  SP=FB  PC=F284
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** Is `!g_left` true? Then the next part runs. `g_left`: Frames until the sound ends.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 46.

#### Step 32 of 55, `sound.c` line 97: `return;`

```text
> stepWhile pc!=f298      frame 1  line 229  cycle 41
F284  beq $f298
A=00  X=3C  Y=10  SP=FB  PC=F298
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 55.

#### Step 33 of 55, `sound.c` line 101: `}`

```text
> stepWhile pc!=f1c1      frame 1  line 229  cycle 47
F298  rts
A=00  X=3C  Y=10  SP=FD  PC=F1C1
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C0 F1 FC F0
```

- **What:** The end of the function `PlaySound`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 73.

#### Step 34 of 55, `main.c` line 76: `FrameWaitEnd();`

```text
> stepWhile pc!=f13e      frame 1  line 229  cycle 53
F1C1  jsr FrameWaitEnd
A=00  X=3C  Y=10  SP=FB  PC=F13E
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2*C3 F1 FC F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 91.

The program runs through lines that you know. Type `stepWhile pc!=f1c4` to go on.

#### Step 35 of 55, `main.c` line 77: `}`

```text
> stepWhile pc!=f1ac      frame 1  line 258  cycle 47
F1C4  jmp $f1ac
A=80  X=3C  Y=10  SP=FD  PC=F1AC
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 80 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 25 F2 C3 F1 FC F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 258 after the vertical sync, at pixel 73.

---

**Press the button.** Start the program again, and type:

```text
> stepWhile pc!=f164  CheckButton
> joy0Fire 0  button is held
> ram $a9 #128  g_button = 128
> stepWhile pc!=f175  here the steps begin
```

#### Step 36 of 55, `main.c` line 43: `SoundPlay(SOUND_STAR);`

```text
> stepWhile pc!=f1d7      frame 1  line 228  cycle 47
F175  lda #$01
F177  jsr SoundPlay
A=01  X=3C  Y=00  SP=F9  PC=F1D7
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 00 00 00 00 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3*79 F1 BD F1 FC F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_STAR`. After that, the program goes on here. `SOUND_STAR` is `1`: A star.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 73.

The program runs through lines that you know. Type `stepWhile pc!=f17a` to go on.

#### Step 37 of 55, `main.c` line 44: `SoundSong(g_next);`

```text
> stepWhile pc!=f208      frame 1  line 230  cycle 19
F17A  lda g_next
F17D  jsr SoundSong
A=00  X=3C  Y=01  SP=F9  PC=F208
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 00 0A 0E FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 01   00 00 00 00 00 00 9B F2   D9 F1*7F F1 BD F1 FC F0
```

- **What:** Calls the function `SoundSong`: Starts a song. It gets `g_next`. After that, the program goes on here. `g_next`: First note of the song that comes next.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

### `SoundSong` in `sound.c`

#### Step 38 of 55, `sound.c` line 64: `void __fastcall__ SoundSong(unsigned char song) {`

```text
> stepWhile pc!=f20b      frame 1  line 230  cycle 49
F208  jsr pusha
F415  ldy c_sp
F417  beq $f420
F419  dec c_sp
F41B  ldy #$00
F41D  sta (c_sp),y
F41F  rts
A=00  X=3C  Y=00  SP=F9  PC=F20B
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00*EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 00 0A 0E FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A*00   00 00 00 00 00 00 9B F2  *0A*F2 7F F1 BD F1 FC F0
```

- **What:** The function `SoundSong` begins here. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE.
- **RAM:** `c_sp` at `$8F` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 79.

#### Step 39 of 55, `sound.c` line 65: `g_note = song;`

```text
> stepWhile pc!=f212      frame 1  line 230  cycle 60
F20B  ldy #$00
F20D  lda (c_sp),y
F20F  sta g_note
A=00  X=3C  Y=00  SP=F9  PC=F212
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 00 0A 0E FF*00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 9B F2   0A F2 7F F1 BD F1 FC F0
```

- **What:** Puts `song` into `g_note`. `g_note`: Next note of the song.
- **RAM:** `g_note` at `$AF` was 16 and is now **0**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 112.

#### Step 40 of 55, `sound.c` line 66: `g_note_left = 0;`

```text
> stepWhile pc!=f215      frame 1  line 230  cycle 64
F212  sty g_note_left
A=00  X=3C  Y=00  SP=F9  PC=F215
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 9B F2   0A F2 7F F1 BD F1 FC F0
```

- **What:** Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 124.

#### Step 41 of 55, `sound.c` line 67: `}`

```text
> stepWhile pc!=f180      frame 1  line 231  cycle 5
F215  jmp incsp1
F3F1  inc c_sp
F3F3  bne $f3f7
F3F7  rts
A=00  X=3C  Y=00  SP=FB  PC=F180
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00*F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80 00 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 9B F2   0A F2 7F F1 BD F1 FC F0
```

- **What:** The end of the function `SoundSong`.
- **RAM:** `c_sp` at `$8F` was 239 and is now **240**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 42 of 55, `main.c` line 45: `g_next = SONG_OVER - g_next;`

```text
> stepWhile pc!=f189      frame 1  line 231  cycle 17
F180  lda #$11
F182  sec
F183  sbc g_next
F186  sta g_next
A=11  X=3C  Y=00  SP=FB  PC=F189
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 80*11 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 9B F2   0A F2 7F F1 BD F1 FC F0
```

- **What:** Puts `SONG_OVER - g_next` into `g_next`. `g_next`: First note of the song that comes next. `SONG_OVER` is `17`: First note of the sad song.
- **RAM:** `g_next` at `$AA` was 0 and is now **17**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f266` to go on.

#### Step 43 of 55, `sound.c` line 87: `PlayNote(g_notes[g_note]);`

```text
> stepWhile pc!=f229      frame 1  line 232  cycle 2
F266  ldy g_note
F269  lda g_notes,y
F26C  jmp PlayNote
A=1D  X=3C  Y=00  SP=F9  PC=F229
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 00   00 00 00 00 00 00 9B F2   0A F2 25 F2 C0 F1 FC F0
```

- **What:** Calls the function `PlayNote`: Starts one note of the song, or a pause. It gets `g_notes[g_note]`. After that, the program goes on here. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

### `PlayNote` in `sound.c`

#### Step 44 of 55, `sound.c` line 73: `static void __fastcall__ PlayNote(unsigned char pitch) {`

```text
> stepWhile pc!=f22c      frame 1  line 232  cycle 32
F229  jsr pusha
F415  ldy c_sp
F417  beq $f420
F419  dec c_sp
F41B  ldy #$00
F41D  sta (c_sp),y
F41F  rts
A=1D  X=3C  Y=00  SP=F9  PC=F22C
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00*EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A*1D   00 00 00 00 00 00 9B F2  *2B F2 25 F2 C0 F1 FC F0
```

- **What:** The function `PlayNote` begins here. Starts one note of the song, or a pause. It gets the number `pitch`: Pitch of the note, or PAUSE.
- **RAM:** `c_sp` at `$8F` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 28.

#### Step 45 of 55, `sound.c` line 74: `TIA.audc1 = TONE_PURE;`

```text
> stepWhile pc!=f230      frame 1  line 232  cycle 37
F22C  lda #$04
F22E  sta audc1
A=04  X=3C  Y=00  SP=F9  PC=F230
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B F2   2B F2 25 F2 C0 F1 FC F0
```

- **What:** Puts `TONE_PURE` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_PURE` is `4`: Sound type of a pure tone.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDC1` gets `$04`.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 43.

#### Step 46 of 55, `sound.c` line 75: `TIA.audf1 = pitch;`

```text
> stepWhile pc!=f236      frame 1  line 232  cycle 47
F230  ldy #$00
F232  lda (c_sp),y
F234  sta audf1
A=1D  X=3C  Y=00  SP=F9  PC=F236
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B F2   2B F2 25 F2 C0 F1 FC F0
```

- **What:** Puts `pitch` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDF1` gets `$1D`.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 73.

#### Step 47 of 55, `sound.c` line 76: `TIA.audv1 = pitch == PAUSE ? 0 : VOLUME_SONG;`

```text
> stepWhile pc!=f244      frame 1  line 232  cycle 62
F236  lda (c_sp),y
F238  cmp #$20
F23A  bne $f240
F240  lda #$08
F242  sta audv1
A=08  X=3C  Y=00  SP=F9  PC=F244
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 00   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B F2   2B F2 25 F2 C0 F1 FC F0
```

- **What:** Puts `pitch == PAUSE ? 0 : VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `PAUSE` is `32`: A note without a tone. `VOLUME_SONG` is `8`: Loudness of the songs.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV1` gets `$08`.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 118.

#### Step 48 of 55, `sound.c` line 77: `g_note_left = g_beats[g_note] * BEAT;`

```text
> stepWhile pc!=f252      frame 1  line 233  cycle 60
F244  ldy g_note
F247  ldx #$00
F249  lda g_beats,y
F24C  jsr mulax7
F3F8  sta ptr1
F3FA  stx $98
F3FC  asl a
F3FD  rol $98
F3FF  asl a
F400  rol $98
F402  asl a
F403  rol $98
... and 10 more instructions
A=0E  X=00  Y=00  SP=F9  PC=F252
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00*02   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 00  *0E 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B*0E  *4E F2 25 F2 C0 F1 FC F0
```

- **What:** Puts `g_beats[g_note] * BEAT` into `g_note_left`. `g_note_left`: Frames until the next note. `g_beats`: Length of each note in beats. `g_note`: Next note of the song. `BEAT` is `7`: Frames in the shortest note.
- **RAM:** `ptr1` at `$97` was 139 and is now **2**. `g_note_left` at `$B0` was 0 and is now **14**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 112.

#### Step 49 of 55, `sound.c` line 78: `++g_note;`

```text
> stepWhile pc!=f255      frame 1  line 233  cycle 66
F252  inc g_note
A=0E  X=00  Y=00  SP=F9  PC=F255
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 EF   00 00 00 00 00 00 00 02   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF*01   0E 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B 0E   4E F2 25 F2 C0 F1 FC F0
```

- **What:** Adds 1 to `g_note`. `g_note`: Next note of the song.
- **RAM:** `g_note` at `$AF` was 0 and is now **1**.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 130.

#### Step 50 of 55, `sound.c` line 79: `}`

```text
> stepWhile pc!=f226      frame 1  line 234  cycle 7
F255  jmp incsp1
F3F1  inc c_sp
F3F3  bne $f3f7
F3F7  rts
A=0E  X=00  Y=00  SP=FB  PC=F226
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00*F0   00 00 00 00 00 00 00 02   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 0A 0E FF 01   0E 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B 0E   4E F2 25 F2 C0 F1 FC F0
```

- **What:** The end of the function `PlayNote`.
- **RAM:** `c_sp` at `$8F` was 239 and is now **240**.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f286` to go on.

#### Step 51 of 55, `sound.c` line 98: `--g_left;`

```text
> stepWhile pc!=f289      frame 1  line 234  cycle 38
F286  dec g_left
A=0A  X=00  Y=00  SP=FB  PC=F289
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 02   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00*09 0E FF 01   0E 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B 0E   4E F2 25 F2 C0 F1 FC F0
```

- **What:** Takes 1 away from `g_left`. `g_left`: Frames until the sound ends.
- **RAM:** `g_left` at `$AC` was 10 and is now **9**.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 46.

#### Step 52 of 55, `sound.c` line 99: `TIA.audf0 = g_pitch;`

```text
> stepWhile pc!=f28e      frame 1  line 234  cycle 45
F289  lda g_pitch
F28C  sta audf0
A=0E  X=00  Y=00  SP=FB  PC=F28E
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 02   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 09 0E FF 01   0E 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B 0E   4E F2 25 F2 C0 F1 FC F0
```

- **What:** Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDF0` gets `$0E`.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 67.

#### Step 53 of 55, `sound.c` line 100: `g_pitch += g_slide;`

```text
> stepWhile pc!=f298      frame 1  line 234  cycle 59
F28E  lda g_slide
F291  clc
F292  adc g_pitch
F295  sta g_pitch
A=0D  X=00  Y=00  SP=FB  PC=F298
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 02   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 09*0D FF 01   0E 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 1D   00 00 00 00 00 00 9B 0E   4E F2 25 F2 C0 F1 FC F0
```

- **What:** Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame.
- **RAM:** `g_pitch` at `$AD` was 14 and is now **13**.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 109.

The program runs through lines that you know. Type `stepWhile pc!=f21d` to go on.

#### Step 54 of 55, `sound.c` line 105: `--g_note_left;`

```text
> stepWhile pc!=f220      frame 2  line 228  cycle 72
F21D  dec g_note_left
A=0E  X=3C  Y=00  SP=FB  PC=F220
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 09 0D FF 01  *0D 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 C0 F1 FC F0
```

- **What:** Takes 1 away from `g_note_left`. `g_note_left`: Frames until the next note.
- **RAM:** `g_note_left` at `$B0` was 14 and is now **13**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 148.

#### Step 55 of 55, `sound.c` line 106: `else`

```text
> stepWhile pc!=f270      frame 2  line 228  cycle 75
F220  jmp PlaySound
A=0E  X=3C  Y=00  SP=FB  PC=F270
$80  50 F0 60 F0 B8 F0 58 F0   A8 F0 50 F0 FF 66 00 F0   00 00 00 00 00 00 00 8B   00 A9 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 11 00 09 0D FF 01   0D 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 0A 0C   00 00 00 00 00 00 9B F2   74 F3 2A F1 C0 F1 FC F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 157.

---

[Back to Week 27](WEEK27.md) | [All weeks](../README.md#syllabus)

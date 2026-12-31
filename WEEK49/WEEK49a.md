# Week 49a: Every Line and Every Step in Stella

This is the second notebook of [Week 49](WEEK49.md), *Sky Swarm 6: Hits and Points*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 49 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK49-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$8E` `g_decimal`, `$8F` `g_lanes`, `$96` `g_swarm_x`, `$97` `g_saucer_x`, `$98` `g_lane_end`, `$99` `g_wings`, `$9A` `g_sky_gap`, `$9B` `g_ship_x`, `$9C` `g_ship_art`, `$9D` `g_shot_x`, `$9E` `g_shot_y`, `$9F` `g_burst`, `$C1` `g_time`, `$C2` `g_random`, `$C3` `g_score`, `$C5` `g_best`, `$C7` `g_lives`, `$C8` `g_wave`, `$C9` `g_ready`, `$CA` `g_screen`, `$CE` `g_left`, `$CF` `g_pitch`, `$D0` `g_slide`, `$D1` `g_note`, `$D2` `g_note_left`, `$D3` `g_swarm_count`, `$D4` `g_swarm_move`, `$D5` `g_swarm_wait`, `$D6` `g_lane`, `$D7` `g_row`, `$D9` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 1956 lines, in the folder [`0x0031_hits`](0x0031_hits). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                             | **What it is**                                        | **This week**                                                    |
| ------------------------------------ | ----------------------------------------------------- | ---------------------------------------------------------------- |
| [`main.c`](0x0031_hits/main.c)       | The main loop. Here the program begins                | new or changed: `CheckHits`, `Fly`, `Play`                       |
| [`kernel.h`](0x0031_hits/kernel.h)   | The names in `kernel.s`                               | new or changed: some lines                                       |
| [`kernel.s`](0x0031_hits/kernel.s)   | Draws the picture line by line, in assembly           | new or changed: `KernelDraw`                                     |
| [`ship.c`](0x0031_hits/ship.c)       | Your ship and its shot                                | new or changed: `ShipInit`, `ShipUpdate`, `ShipBurst`            |
| [`ship.h`](0x0031_hits/ship.h)       | The names in `ship.c` that other files may use        | new or changed: some lines                                       |
| [`swarm.c`](0x0031_hits/swarm.c)     | The swarm: marching, landing and hits                 | new or changed: `FindLane`, `FindEnemy`, `TakeEnemy`, `SwarmHit` |
| [`swarm.h`](0x0031_hits/swarm.h)     | The names in `swarm.c` that other files may use       | new or changed: some lines                                       |
| [`art.c`](0x0031_hits/art.c)         | The pictures                                          | same as before                                                   |
| [`art.h`](0x0031_hits/art.h)         | The names in `art.c` that other files may use         | same as before                                                   |
| [`banner.h`](0x0031_hits/banner.h)   | The names in `banner.s` that other files may use      | same as before                                                   |
| [`banner.s`](0x0031_hits/banner.s)   | Draws a line of text or the score, in assembly        | same as before                                                   |
| [`decimal.h`](0x0031_hits/decimal.h) | The names in `decimal.s` that other files may use     | same as before                                                   |
| [`decimal.s`](0x0031_hits/decimal.s) | Adds decimal numbers, in assembly                     | same as before                                                   |
| [`font.s`](0x0031_hits/font.s)       | The pictures of the letters and digits                | same as before                                                   |
| [`frame.c`](0x0031_hits/frame.c)     | Vertical sync, vertical blank, overscan and the timer | same as before                                                   |
| [`frame.h`](0x0031_hits/frame.h)     | The names in `frame.c` that other files may use       | same as before                                                   |
| [`random.c`](0x0031_hits/random.c)   | Random numbers                                        | same as before                                                   |
| [`random.h`](0x0031_hits/random.h)   | The names in `random.c` that other files may use      | same as before                                                   |
| [`score.c`](0x0031_hits/score.c)     | The score and the lives                               | same as before                                                   |
| [`score.h`](0x0031_hits/score.h)     | The names in `score.c` that other files may use       | same as before                                                   |
| [`screen.c`](0x0031_hits/screen.c)   | The title and the end                                 | same as before                                                   |
| [`screen.h`](0x0031_hits/screen.h)   | The names in `screen.c` that other files may use      | same as before                                                   |
| [`sound.c`](0x0031_hits/sound.c)     | Sound effects and the song                            | same as before                                                   |
| [`sound.h`](0x0031_hits/sound.h)     | The names in `sound.c` that other files may use       | same as before                                                   |
| [`text.c`](0x0031_hits/text.c)       | Words on the screen                                   | same as before                                                   |
| [`text.h`](0x0031_hits/text.h)       | The names in `text.c` that other files may use        | same as before                                                   |

#### File: [`main.c`](0x0031_hits/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "kernel.h"
#include "random.h"
#include "score.h"
#include "screen.h"
#include "ship.h"
#include "sound.h"
#include "swarm.h"
#include "text.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01
/** Bit of CXM0P: the shot touches an enemy. */
#define SHOT_TOUCHES 0x80
/** Color of the text. */
#define COLOR_TEXT 0x0E

/**
 * @brief Brings a new swarm.
 */
static void StartWave(void) {
    SwarmInit();
    SoundPlay(SOUND_WAVE);
    ShipInit();
}

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    SoundInit();
    ScoreInit();
    StartWave();
}

/**
 * @brief Writes the score and the lives.
 */
static void ShowScore(void) {
    TextDigits(g_score[1]);
    TextDigits(g_score[0]);
    TextLetter(LETTER_SHIP);
    TextLetter(g_lives);
}

/**
 * @brief Puts the score on the screen.
 */
static void ShowText(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    g_text_place = 0;
    ShowScore();
}

/**
 * @brief Checks what has touched in the last picture.
 *
 * The TIA sees each pixel that two things share, and keeps a bit
 * for it. The kernel clears these bits before each picture.
 */
static void CheckHits(void) {
    if ((TIA.cxm0p & SHOT_TOUCHES) && !g_burst)
        SwarmHit();
}

/**
 * @brief Moves everything that flies. When the swarm has reached
 *        the ground, a new one comes.
 */
static void Fly(void) {
    CheckHits();
    ShipUpdate();
    SwarmUpdate();
    if (SwarmHasLanded())
        StartWave();
}

/**
 * @brief Goes on with the wave, or starts the next one.
 */
static void Play(void) {
    if (g_swarm_count)
        Fly();
    else
        StartWave();
}

/**
 * @brief Decides what happens in this frame.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET))
        StartGame();
    else
        Play();
}

/**
 * @brief Gets the sound and the picture ready.
 */
static void Prepare(void) {
    SoundUpdate();
    ShowText();
    KernelPlace();
}

/**
 * @brief Runs one frame of the game.
 *
 * It ends in the overscan, so there is time left to get the next
 * frame ready.
 */
static void RunFrame(void) {
    FrameWaitEnd();
    FrameBegin();
    Prepare();
    FrameWaitVisible();
    KernelDraw();
    FrameBeginOverscan();
    ++g_time;
    UpdateGame();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    FrameBeginOverscan();
    ScreenShow(SCREEN_TITLE);
    StartGame();
    for (;;)
        RunFrame();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "ship.h"` | Brings in `ship.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include "swarm.h"` | Brings in `swarm.h`, as if its text stood here. Now this file knows the names in it. |
| 15 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 19 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 21 | `#define SHOT_TOUCHES 0x80` | From now on, `SHOT_TOUCHES` means `0x80`. Bit of CXM0P: the shot touches an enemy. It needs no memory. |
| 23 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of the text. It needs no memory. |
| 28 | `static void StartWave(void) {` | The function `StartWave` begins here. Brings a new swarm. |
| 29 | `SwarmInit();` | Calls the function `SwarmInit`: Brings a new swarm. After that, the program goes on here. |
| 30 | `SoundPlay(SOUND_WAVE);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_WAVE`. After that, the program goes on here. `SOUND_WAVE` is `5`: A new wave comes. |
| 31 | `ShipInit();` | Calls the function `ShipInit`: Puts the ship into the middle, without a shot. After that, the program goes on here. |
| 32 | `}` | The end of the function `StartWave`. |
| 37 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 38 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 39 | `ScoreInit();` | Calls the function `ScoreInit`: Sets the score to 0 and fills up the lives. After that, the program goes on here. |
| 40 | `StartWave();` | Calls the function `StartWave`: Brings a new swarm. After that, the program goes on here. |
| 41 | `}` | The end of the function `StartGame`. |
| 46 | `static void ShowScore(void) {` | The function `ShowScore` begins here. Writes the score and the lives. |
| 47 | `TextDigits(g_score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[1]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 48 | `TextDigits(g_score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[0]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 49 | `TextLetter(LETTER_SHIP);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `LETTER_SHIP`. After that, the program goes on here. `LETTER_SHIP` is `11`: Number of the ship in the font. |
| 50 | `TextLetter(g_lives);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_lives`. After that, the program goes on here. `g_lives`: Lives that are left. |
| 51 | `}` | The end of the function `ShowScore`. |
| 56 | `static void ShowText(void) {` | The function `ShowText` begins here. Puts the score on the screen. |
| 57 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 58 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 59 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 60 | `ShowScore();` | Calls the function `ShowScore`: Writes the score and the lives. After that, the program goes on here. |
| 61 | `}` | The end of the function `ShowText`. |
| 69 | `static void CheckHits(void) {` | The function `CheckHits` begins here. Checks what has touched in the last picture. |
| 70 | `if ((TIA.cxm0p & SHOT_TOUCHES) && !g_burst)` | Is `(TIA.cxm0p & SHOT_TOUCHES) && !g_burst` true? Then the next part runs. `TIA.cxm0p` remembers what the shot of the first sprite has touched. `SHOT_TOUCHES` is `0x80`: Bit of CXM0P: the shot touches an enemy. `g_burst`: Frames until the burst of a shot is gone, or 0. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 71 | `SwarmHit();` | Calls the function `SwarmHit`: Removes the enemy that the shot touches. After that, the program goes on here. |
| 72 | `}` | The end of the function `CheckHits`. |
| 78 | `static void Fly(void) {` | The function `Fly` begins here. Moves everything that flies. |
| 79 | `CheckHits();` | Calls the function `CheckHits`: Checks what has touched in the last picture. After that, the program goes on here. |
| 80 | `ShipUpdate();` | Calls the function `ShipUpdate`: Flies with the joystick, and shoots with the button. After that, the program goes on here. |
| 81 | `SwarmUpdate();` | Calls the function `SwarmUpdate`: Moves the swarm when it is time. After that, the program goes on here. |
| 82 | `if (SwarmHasLanded())` | Is `SwarmHasLanded()` true? Then the next part runs. `SwarmHasLanded`: Checks if the swarm has reached the ground. |
| 83 | `StartWave();` | Calls the function `StartWave`: Brings a new swarm. After that, the program goes on here. |
| 84 | `}` | The end of the function `Fly`. |
| 89 | `static void Play(void) {` | The function `Play` begins here. Goes on with the wave, or starts the next one. |
| 90 | `if (g_swarm_count)` | Is `g_swarm_count` true? Then the next part runs. `g_swarm_count`: Enemies that are left. |
| 91 | `Fly();` | Calls the function `Fly`: Moves everything that flies. After that, the program goes on here. |
| 92 | `else` | If not, the next part runs. |
| 93 | `StartWave();` | Calls the function `StartWave`: Brings a new swarm. After that, the program goes on here. |
| 94 | `}` | The end of the function `Play`. |
| 99 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Decides what happens in this frame. |
| 100 | `if (!(RIOT.swchb & SWITCH_RESET))` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 101 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 102 | `else` | If not, the next part runs. |
| 103 | `Play();` | Calls the function `Play`: Goes on with the wave, or starts the next one. After that, the program goes on here. |
| 104 | `}` | The end of the function `UpdateGame`. |
| 109 | `static void Prepare(void) {` | The function `Prepare` begins here. Gets the sound and the picture ready. |
| 110 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 111 | `ShowText();` | Calls the function `ShowText`: Puts the score on the screen. After that, the program goes on here. |
| 112 | `KernelPlace();` | Calls the function `KernelPlace`: Moves the text and the shot into place. After that, the program goes on here. |
| 113 | `}` | The end of the function `Prepare`. |
| 121 | `static void RunFrame(void) {` | The function `RunFrame` begins here. Runs one frame of the game. |
| 122 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 123 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 124 | `Prepare();` | Calls the function `Prepare`: Gets the sound and the picture ready. After that, the program goes on here. |
| 125 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 126 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the text and the whole sky. After that, the program goes on here. |
| 127 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 128 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts all frames. |
| 129 | `UpdateGame();` | Calls the function `UpdateGame`: Decides what happens in this frame. After that, the program goes on here. |
| 130 | `}` | The end of the function `RunFrame`. |
| 135 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 136 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 137 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 138 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 139 | `for (;;)` | Repeats the next part forever. A console never ends its program. |
| 140 | `RunFrame();` | Calls the function `RunFrame`: Runs one frame of the game. After that, the program goes on here. |
| 141 | `}` | The end of the function `main`. |

#### File: [`kernel.h`](0x0031_hits/kernel.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows of the sky. Each row is two scanlines. */
#define KERNEL_ROWS 88
/** Lanes with flying things. Lane 0 is for the saucer. */
#define LANE_COUNT 7
/** Rows in one lane. */
#define LANE_ROWS 6
/** Top row of the ship, SHIP_Y in kernel.s. */
#define SHIP_Y 80
/** Row that hides a shot. */
#define ROW_HIDDEN 200

/** Things in each lane, one bit for each column. */
extern unsigned char g_lanes[];
/** Left edge of the first column of the swarm. */
extern unsigned char g_swarm_x;
/** Left edge of the saucer. */
extern unsigned char g_saucer_x;
/** First lane at the bottom that is empty, 1 to LANE_COUNT. */
extern unsigned char g_lane_end;
/** Goes up by 8 in each step. It moves the wings. */
extern unsigned char g_wings;
/** Empty rows between lane 0 and lane 1. */
extern unsigned char g_sky_gap;
/** Left edge of the ship, 0 to 152. */
extern unsigned char g_ship_x;
/** First line of the picture of the ship in g_art. */
extern unsigned char g_ship_art;
/** Column of the shot of the ship. */
extern unsigned char g_shot_x;
/** Top row of the shot of the ship. */
extern unsigned char g_shot_y;
/** Frames until the burst of a shot is gone, or 0. */
extern unsigned char g_burst;

/**
 * @brief Moves the text and the shot into place.
 */
void KernelPlace(void);

/**
 * @brief Draws the text and the whole sky. Must follow
 *        FrameWaitVisible.
 */
void KernelDraw(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef KERNEL_H` | Reads the rest of the file only if `KERNEL_H` is not known yet. So nothing is read twice. |
| 8 | `#define KERNEL_H` | Remembers that this file was read. From now on, `KERNEL_H` is known. |
| 11 | `#define KERNEL_ROWS 88` | From now on, `KERNEL_ROWS` means `88`. Rows of the sky. It needs no memory. |
| 13 | `#define LANE_COUNT 7` | From now on, `LANE_COUNT` means `7`. Lanes with flying things. It needs no memory. |
| 15 | `#define LANE_ROWS 6` | From now on, `LANE_ROWS` means `6`. Rows in one lane. It needs no memory. |
| 17 | `#define SHIP_Y 80` | From now on, `SHIP_Y` means `80`. Top row of the ship, SHIP_Y in kernel.s. It needs no memory. |
| 19 | `#define ROW_HIDDEN 200` | From now on, `ROW_HIDDEN` means `200`. Row that hides a shot. It needs no memory. |
| 22 | `extern unsigned char g_lanes[];` | The table `g_lanes`: Things in each lane, one bit for each column. It is made in another file. This line only says that it exists. |
| 24 | `extern unsigned char g_swarm_x;` | The variable `g_swarm_x`: Left edge of the first column of the swarm. It is made in another file. This line only says that it exists. |
| 26 | `extern unsigned char g_saucer_x;` | The variable `g_saucer_x`: Left edge of the saucer. It is made in another file. This line only says that it exists. |
| 28 | `extern unsigned char g_lane_end;` | The variable `g_lane_end`: First lane at the bottom that is empty, 1 to LANE_COUNT. It is made in another file. This line only says that it exists. |
| 30 | `extern unsigned char g_wings;` | The variable `g_wings`: Goes up by 8 in each step. It is made in another file. This line only says that it exists. |
| 32 | `extern unsigned char g_sky_gap;` | The variable `g_sky_gap`: Empty rows between lane 0 and lane 1. It is made in another file. This line only says that it exists. |
| 34 | `extern unsigned char g_ship_x;` | The variable `g_ship_x`: Left edge of the ship, 0 to 152. It is made in another file. This line only says that it exists. |
| 36 | `extern unsigned char g_ship_art;` | The variable `g_ship_art`: First line of the picture of the ship in g_art. It is made in another file. This line only says that it exists. |
| 38 | `extern unsigned char g_shot_x;` | The variable `g_shot_x`: Column of the shot of the ship. It is made in another file. This line only says that it exists. |
| 40 | `extern unsigned char g_shot_y;` | The variable `g_shot_y`: Top row of the shot of the ship. It is made in another file. This line only says that it exists. |
| 42 | `extern unsigned char g_burst;` | The variable `g_burst`: Frames until the burst of a shot is gone, or 0. It is made in another file. This line only says that it exists. |
| 47 | `void KernelPlace(void);` | Says that there is a function `KernelPlace`. Its code is in another file. Moves the text and the shot into place. |
| 53 | `void KernelDraw(void);` | Says that there is a function `KernelDraw`. Its code is in another file. Draws the text and the whole sky. |
| 55 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.s`](0x0031_hits/kernel.s)

```nasm
;
; FILE: kernel.s
;
; DESCRIPTION:
; Sky Swarm Kernel Functions. Draws the text, and below it the sky with
; everything that flies, while the beam moves. A scanline is 76 cycles long.
; Comments give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _g_lane_colors                                      ; color of each lane
  .import   _g_lane_arts                                        ; first picture line of each lane
  .import   _g_lane_shifts                                      ; way to the first thing in a lane
  .import   _g_lane_sizes                                       ; number of copies for each lane
  .import   _BannerPlace                                        ; places the text
  .import   _BannerDraw                                         ; draws the text
  .export   _g_lanes: abs                                       ; things in each lane, a bit for each column
  .export   _g_lane_end: abs                                    ; first lane at the bottom that is empty
  .export   _g_swarm_x: abs                                     ; left edge of the swarm
  .export   _g_saucer_x: abs                                    ; left edge of the saucer
  .export   _g_sky_gap: abs                                     ; empty rows between lane 0 and lane 1
  .export   _g_ship_x: abs                                      ; left edge of the ship
  .export   _g_ship_art: abs                                    ; first picture line of the ship
  .export   _g_shot_x: abs                                      ; column of the shot
  .export   _g_shot_y: abs                                      ; top row of the shot
  .export   _g_burst: abs                                       ; frames until the burst is gone, or 0
  .export   _g_wings: abs                                       ; goes up by 8 in each step of the wings
  .export   PlaceSprite                                         ; places one object
  .export   _KernelPlace                                        ; places the text and the shots
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 88                              ; rows on the screen, as in kernel.h
LANE_COUNT                    = 7                               ; number of lanes, as in kernel.h
SHIP_Y                        = 80                              ; top row of the ship, as in kernel.h
SHIP_ROWS                     = 8                               ; rows of the ship
SHOT_ROWS                     = 3                               ; rows of a shot
PLACE_LIMIT                   = 150                             ; first column that takes too long to place
SIZE_SHOT                     = $10                             ; width of a shot
SIZE_BURST                    = $30                             ; width of the burst
SHOT_ON                       = 2                               ; value that shows a shot
WINGS                         = 8                               ; bit of the wings that changes the picture
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_SHIP                    = $9C                             ; color of the ship and its shot
COLOR_GROUND                  = $C4                             ; color of the ground

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_lanes:
  .res      LANE_COUNT                                          ; things in each lane, a bit for each column
_g_swarm_x:
  .res      1                                                   ; left edge of the swarm
_g_saucer_x:
  .res      1                                                   ; left edge of the saucer
_g_lane_end:
  .res      1                                                   ; first lane at the bottom that is empty
_g_wings:
  .res      1                                                   ; goes up by 8 in each step of the wings
_g_sky_gap:
  .res      1                                                   ; empty rows between lane 0 and lane 1
_g_ship_x:
  .res      1                                                   ; left edge of the ship
_g_ship_art:
  .res      1                                                   ; first picture line of the ship
_g_shot_x:
  .res      1                                                   ; column of the shot
_g_shot_y:
  .res      1                                                   ; top row of the shot
_g_burst:
  .res      1                                                   ; frames until the burst is gone, or 0
KERNEL_PLACE:
  .res      1                                                   ; left edge of the sprite in the next lane
KERNEL_LANE:
  .res      1                                                   ; number of the lane, or rows in the gap
KERNEL_STOP:
  .res      1                                                   ; lane at which DrawLanes stops
KERNEL_LINE:
  .res      1                                                   ; line of the picture that comes next
KERNEL_ROW:
  .res      1                                                   ; keeps the row while X is needed
KERNEL_PICTURE:
  .res      1                                                   ; picture for the next scanline
KERNEL_SHOT:
  .res      1                                                   ; keeps the shot until the next row

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Draws the first scanline of a row.
;
; @details It shows what is ready, and works out the shot of the next row. X
;          is the row.
;
; @param   x  row
; @retval  None
;
  .macro    RowTop                                              ; begin of the macro
  .local    RowTop_Keep_Shot                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_PICTURE                                      ; load picture
  sta       GRP1                                                ; store second sprite (cycle 6)
  lda       KERNEL_SHOT                                         ; load shot
  sta       ENAM0                                               ; store first shot (cycle 12)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_shot_y                                           ; subtract top row of the shot
  cmp       #SHOT_ROWS                                          ; compare with rows of a shot
  lda       #0                                                  ; load shot off value
  bcs       RowTop_Keep_Shot                                    ; branch if above or below
  lda       #SHOT_ON                                            ; load shot on value
RowTop_Keep_Shot:
  sta       KERNEL_SHOT                                         ; keep shot for the next row (cycle 35)
  .endmacro                                                     ; end of the macro

;
; @brief   Places a sprite, always in one scanline.
;
; @details The column in A must be 149 or less.
;
; @param   a     left edge in pixels, 0 to 149
; @param   resp  register for the rough position
; @param   hmp   register for the fine move
; @retval  None
;
  .macro    PlaceFast resp, hmp                                 ; begin of the macro
  .local    PlaceFast_Divide                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_LANE                                         ; use up 3 cycles (cycle 3)
  sec                                                           ; set carry for the subtract (cycle 5)
PlaceFast_Divide:
  sbc       #15                                                 ; subtract 15 pixels
  bcs       PlaceFast_Divide                                    ; branch until below 0
  .assert   >PlaceFast_Divide = >*, lderror, "crosses a page"   ; stop if the loop crosses a page
  eor       #7                                                  ; turn the rest into a fine move
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  sta       a:resp                                              ; set rough position to the beam
  sta       hmp                                                 ; store fine move (cycle 70 at most)
  .endmacro                                                     ; end of the macro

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
  bit       KERNEL_LANE                                         ; use up 3 cycles (cycle 3)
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
  sta       HMP0,x                                              ; store fine move
  rts                                                           ; return to caller

;
; @brief   Moves the text and the shot into place.
;
; @param   None
; @retval  None
;
_KernelPlace:
  sta       HMCLR                                               ; clear all fine moves
  lda       _g_shot_x                                           ; load column of the shot
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  jmp       _BannerPlace                                        ; jump to function

;
; @brief   Works out where the sprite of a lane begins.
;
; @details An empty lane can be left of the screen. It goes to column 0,
;          because placing it there would take too long. Y is the lane.
;
; @param   y  lane
; @retval  None
;
  .macro    FindPlace                                           ; begin of the macro
  .local    FindPlace_Keep_Place                                ; new name each time
  lda       _g_lanes,y                                          ; load things in the lane
  tay                                                           ; move things into index
  lda       _g_lane_shifts,y                                    ; load way to the first thing
  clc                                                           ; clear carry for the add
  adc       _g_swarm_x                                          ; add left edge of the swarm
  cmp       #PLACE_LIMIT                                        ; compare with first column too far right
  bcc       FindPlace_Keep_Place                                ; branch if on the screen
  lda       #0                                                  ; load left edge of the screen
FindPlace_Keep_Place:
  sta       KERNEL_PLACE                                        ; keep left edge of the lane
  .endmacro                                                     ; end of the macro

;
; @brief   Draws lanes until the lane in stop, 6 rows each.
;
; @details The first row places the sprite, the second one moves it, and the
;          last four show its picture of 8 lines.
;
; @param   None
; @retval  None
;
DrawLanes:
  RowTop                                                        ; show what is ready
  lda       KERNEL_PLACE                                        ; load left edge of the lane
  PlaceFast RESP1, HMP1                                         ; place the second sprite
  RowTop                                                        ; show what is ready
  stx       KERNEL_ROW                                          ; keep row
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  ldy       KERNEL_LANE                                         ; load lane
  lda       _g_lane_colors,y                                    ; load color of the lane
  sta       COLUP1                                              ; store color of the second sprite
  ldx       _g_lanes,y                                          ; load things in the lane
  lda       _g_lane_sizes,x                                     ; load number of copies
  sta       NUSIZ1                                              ; store size of the second sprite
  txa                                                           ; move things into accumulator
  beq       DrawLanes_Keep_Line                                 ; branch if empty, picture 0 is empty
  lda       _g_wings                                            ; load wings
  and       #WINGS                                              ; keep the bit that changes the picture
  ora       _g_lane_arts,y                                      ; add first picture line of the lane
DrawLanes_Keep_Line:
  ldx       KERNEL_ROW                                          ; load row
  sta       KERNEL_LINE                                         ; keep picture line
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
  sta       KERNEL_PICTURE                                      ; keep picture for the next scanline
  inc       KERNEL_LANE                                         ; increment lane (cycle 57 at most)
DrawLanes_Next_Row:
  RowTop                                                        ; show what is ready
  sta       WSYNC                                               ; wait for next scanline
  ldy       KERNEL_LINE                                         ; load picture line
  lda       _g_art+1,y                                          ; load next picture line
  sta       GRP1                                                ; store second sprite (cycle 10, before 22)
  iny                                                           ; increment picture line
  iny                                                           ; increment picture line
  sty       KERNEL_LINE                                         ; keep picture line
  lda       _g_art,y                                            ; load picture line
  sta       KERNEL_PICTURE                                      ; keep picture for the next scanline
  tya                                                           ; move picture line into accumulator
  and       #7                                                  ; test for the end, the picture has 8 lines
  bne       DrawLanes_Next_Row                                  ; branch until the picture is done
  sta       KERNEL_PICTURE                                      ; clear picture
  ldy       KERNEL_LANE                                         ; load lane
  cpy       KERNEL_STOP                                         ; compare with last lane
  beq       DrawLanes_Done                                      ; branch if the last lane is done
  FindPlace                                                     ; work out left edge of the lane
  jmp       DrawLanes                                           ; jump to function (cycle 68)
DrawLanes_Done:
  rts                                                           ; return to caller

;
; @brief   Draws the text and the whole sky.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  sta       CXCLR                                               ; clear touches, forget what has touched
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear moves, or the shot would move twice
  lda       #COLOR_SHIP                                         ; load color of the ship
  sta       COLUP0                                              ; store color of the first sprite
  lda       #SIZE_SHOT                                          ; load width of a shot
  ldx       _g_burst                                            ; load frames of the burst
  beq       KernelDraw_Set_Size                                 ; branch if there is no burst
  lda       #SIZE_BURST                                         ; load width of the burst
KernelDraw_Set_Size:
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_ship_x                                           ; load left edge of the ship
  PlaceFast RESP0, HMP0                                         ; place the first sprite
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  lda       _g_saucer_x                                         ; load left edge of the saucer
  sta       KERNEL_PLACE                                        ; keep left edge of the lane
  ldx       #0                                                  ; load 0
  stx       KERNEL_PICTURE                                      ; clear picture
  stx       KERNEL_SHOT                                         ; clear shot
  stx       KERNEL_LANE                                         ; store lane 0
  inx                                                           ; load lane 1
  stx       KERNEL_STOP                                         ; keep last lane
  dex                                                           ; load 0 again
  sta       WSYNC                                               ; wait for next scanline
  sta       HMCLR                                               ; clear all fine moves
  jsr       DrawLanes                                           ; call function
  lda       _g_sky_gap                                          ; load empty rows
  sta       KERNEL_LINE                                         ; keep number of empty rows
KernelDraw_Gap:
  RowTop                                                        ; show what is ready
  sta       WSYNC                                               ; wait for next scanline
  dec       KERNEL_LINE                                         ; decrement empty rows
  bpl       KernelDraw_Gap                                      ; branch until the gap is done
  ldy       KERNEL_LANE                                         ; load lane
  FindPlace                                                     ; work out left edge of the lane
  lda       _g_lane_end                                         ; load first empty lane
  sta       KERNEL_STOP                                         ; keep last lane
  cmp       KERNEL_LANE                                         ; compare with this lane
  beq       KernelDraw_Low                                      ; branch if no lane is left
  jsr       DrawLanes                                           ; call function
KernelDraw_Low:
  lda       #0                                                  ; load empty picture
  sta       KERNEL_LINE                                         ; keep picture of the ship
KernelDraw_Ground_Row:
  RowTop                                                        ; show what is ready
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_LINE                                         ; load picture of the ship
  sta       GRP0                                                ; store first sprite (cycle 6, before 22)
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       #SHIP_Y                                             ; subtract top row of the ship
  cmp       #SHIP_ROWS                                          ; compare with rows of the ship
  bcs       KernelDraw_No_Ship                                  ; branch if above or below
  adc       _g_ship_art                                         ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
  bcc       KernelDraw_Keep_Ship                                ; branch always
KernelDraw_No_Ship:
  lda       #0                                                  ; load empty picture
KernelDraw_Keep_Ship:
  sta       KERNEL_LINE                                         ; keep picture of the ship
  cpx       #KERNEL_ROWS                                        ; compare with number of rows
  bne       KernelDraw_Ground_Row                               ; branch if not the last row
  lda       #0                                                  ; load empty picture
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; store first sprite
  sta       GRP1                                                ; store second sprite
  sta       ENAM0                                               ; store first shot
  lda       #COLOR_GROUND                                       ; load color of the ground
  sta       COLUBK                                              ; store background color
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load black
  sta       COLUBK                                              ; store background color
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import _g_art` | Uses names that are made in other files: `g_art`. The compiler puts `_` in front of every name of C. `g_art`: All pictures, eight lines each. |
| 17 | `.import _g_lane_colors` | Uses names that are made in other files: `g_lane_colors`. The compiler puts `_` in front of every name of C. `g_lane_colors`: Color of each lane. |
| 18 | `.import _g_lane_arts` | Uses names that are made in other files: `g_lane_arts`. The compiler puts `_` in front of every name of C. `g_lane_arts`: First line of the picture of each lane. |
| 19 | `.import _g_lane_shifts` | Uses names that are made in other files: `g_lane_shifts`. The compiler puts `_` in front of every name of C. `g_lane_shifts`: Way from the first column to the first enemy of a lane. |
| 20 | `.import _g_lane_sizes` | Uses names that are made in other files: `g_lane_sizes`. The compiler puts `_` in front of every name of C. `g_lane_sizes`: Copies of the sprite for the enemies of a lane. |
| 21 | `.import _BannerPlace` | Uses names that are made in other files: `BannerPlace`. The compiler puts `_` in front of every name of C. `BannerPlace`: Places the two sprites that make the text. |
| 22 | `.import _BannerDraw` | Uses names that are made in other files: `BannerDraw`. The compiler puts `_` in front of every name of C. `BannerDraw`: Draws the text, 8 scanlines high. |
| 23 | `.export _g_lanes: abs` | Lets the other files use: `g_lanes`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_lanes`: Things in each lane, a bit for each column. |
| 24 | `.export _g_lane_end: abs` | Lets the other files use: `g_lane_end`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_lane_end`: First lane at the bottom that is empty. |
| 25 | `.export _g_swarm_x: abs` | Lets the other files use: `g_swarm_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_swarm_x`: Left edge of the swarm. |
| 26 | `.export _g_saucer_x: abs` | Lets the other files use: `g_saucer_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_saucer_x`: Left edge of the saucer. |
| 27 | `.export _g_sky_gap: abs` | Lets the other files use: `g_sky_gap`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_sky_gap`: Empty rows between lane 0 and lane 1. |
| 28 | `.export _g_ship_x: abs` | Lets the other files use: `g_ship_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_ship_x`: Left edge of the ship. |
| 29 | `.export _g_ship_art: abs` | Lets the other files use: `g_ship_art`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_ship_art`: First picture line of the ship. |
| 30 | `.export _g_shot_x: abs` | Lets the other files use: `g_shot_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_shot_x`: Column of the shot. |
| 31 | `.export _g_shot_y: abs` | Lets the other files use: `g_shot_y`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_shot_y`: Top row of the shot. |
| 32 | `.export _g_burst: abs` | Lets the other files use: `g_burst`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_burst`: Frames until the burst is gone, or 0. |
| 33 | `.export _g_wings: abs` | Lets the other files use: `g_wings`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_wings`: Goes up by 8 in each step of the wings. |
| 34 | `.export PlaceSprite` | Lets the other files use: `PlaceSprite`. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 35 | `.export _KernelPlace` | Lets the other files use: `KernelPlace`. The compiler puts `_` in front of every name of C. `KernelPlace`: Moves the text and the shot into place. |
| 36 | `.export _KernelDraw` | Lets the other files use: `KernelDraw`. The compiler puts `_` in front of every name of C. `KernelDraw`: Draws the text and the whole sky. |
| 41 | `KERNEL_ROWS = 88` | From now on, `KERNEL_ROWS` means `88`. Rows on the screen, as in kernel.h. It needs no memory. |
| 42 | `LANE_COUNT = 7` | From now on, `LANE_COUNT` means `7`. Number of lanes, as in kernel.h. It needs no memory. |
| 43 | `SHIP_Y = 80` | From now on, `SHIP_Y` means `80`. Top row of the ship, as in kernel.h. It needs no memory. |
| 44 | `SHIP_ROWS = 8` | From now on, `SHIP_ROWS` means `8`. Rows of the ship. It needs no memory. |
| 45 | `SHOT_ROWS = 3` | From now on, `SHOT_ROWS` means `3`. Rows of a shot. It needs no memory. |
| 46 | `PLACE_LIMIT = 150` | From now on, `PLACE_LIMIT` means `150`. First column that takes too long to place. It needs no memory. |
| 47 | `SIZE_SHOT = $10` | From now on, `SIZE_SHOT` means `$10`. Width of a shot. It needs no memory. |
| 48 | `SIZE_BURST = $30` | From now on, `SIZE_BURST` means `$30`. Width of the burst. It needs no memory. |
| 49 | `SHOT_ON = 2` | From now on, `SHOT_ON` means `2`. Value that shows a shot. It needs no memory. |
| 50 | `WINGS = 8` | From now on, `WINGS` means `8`. Bit of the wings that changes the picture. It needs no memory. |
| 51 | `BLANK_ON = 2` | From now on, `BLANK_ON` means `2`. Value that blanks the screen. It needs no memory. |
| 52 | `COLOR_SHIP = $9C` | From now on, `COLOR_SHIP` means `$9C`. Color of the ship and its shot. It needs no memory. |
| 53 | `COLOR_GROUND = $C4` | From now on, `COLOR_GROUND` means `$C4`. Color of the ground. It needs no memory. |
| 59 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 60 | `_g_lanes:` | `g_lanes` is the name of this place in the memory. Things in each lane, a bit for each column. |
| 61 | `.res LANE_COUNT` | Keeps LANE_COUNT bytes of the RAM free for it. |
| 62 | `_g_swarm_x:` | `g_swarm_x` is the name of this place in the memory. Left edge of the swarm. |
| 63 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 64 | `_g_saucer_x:` | `g_saucer_x` is the name of this place in the memory. Left edge of the saucer. |
| 65 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 66 | `_g_lane_end:` | `g_lane_end` is the name of this place in the memory. First lane at the bottom that is empty. |
| 67 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 68 | `_g_wings:` | `g_wings` is the name of this place in the memory. Goes up by 8 in each step of the wings. |
| 69 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 70 | `_g_sky_gap:` | `g_sky_gap` is the name of this place in the memory. Empty rows between lane 0 and lane 1. |
| 71 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 72 | `_g_ship_x:` | `g_ship_x` is the name of this place in the memory. Left edge of the ship. |
| 73 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 74 | `_g_ship_art:` | `g_ship_art` is the name of this place in the memory. First picture line of the ship. |
| 75 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 76 | `_g_shot_x:` | `g_shot_x` is the name of this place in the memory. Column of the shot. |
| 77 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 78 | `_g_shot_y:` | `g_shot_y` is the name of this place in the memory. Top row of the shot. |
| 79 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 80 | `_g_burst:` | `g_burst` is the name of this place in the memory. Frames until the burst is gone, or 0. |
| 81 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 82 | `KERNEL_PLACE:` | `KERNEL_PLACE` is the name of this place in the memory. Left edge of the sprite in the next lane. |
| 83 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 84 | `KERNEL_LANE:` | `KERNEL_LANE` is the name of this place in the memory. Number of the lane, or rows in the gap. |
| 85 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 86 | `KERNEL_STOP:` | `KERNEL_STOP` is the name of this place in the memory. Lane at which DrawLanes stops. |
| 87 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 88 | `KERNEL_LINE:` | `KERNEL_LINE` is the name of this place in the memory. Line of the picture that comes next. |
| 89 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 90 | `KERNEL_ROW:` | `KERNEL_ROW` is the name of this place in the memory. Keeps the row while X is needed. |
| 91 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 92 | `KERNEL_PICTURE:` | `KERNEL_PICTURE` is the name of this place in the memory. Picture for the next scanline. |
| 93 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 94 | `KERNEL_SHOT:` | `KERNEL_SHOT` is the name of this place in the memory. Keeps the shot until the next row. |
| 95 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 102 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 113 | `.macro RowTop` | A macro with the name `RowTop` begins here. Draws the first scanline of a row. |
| 114 | `.local RowTop_Keep_Shot` | Makes the names `RowTop_Keep_Shot` new each time the macro is used. Else they would be there twice. |
| 115 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 116 | `lda KERNEL_PICTURE` | Loads `KERNEL_PICTURE` into A. `KERNEL_PICTURE`: Picture for the next scanline. |
| 117 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 6 of the scanline. |
| 118 | `lda KERNEL_SHOT` | Loads `KERNEL_SHOT` into A. `KERNEL_SHOT`: Keeps the shot until the next row. |
| 119 | `sta ENAM0` | Stores A in `ENAM0`. A keeps its number. `ENAM0` belongs to the TIA: it shows (2) or hides (0) the first shot. It is done at cycle 12 of the scanline. |
| 120 | `inx` | Adds 1 to X. |
| 121 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 122 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 123 | `sbc _g_shot_y` | Subtracts `g_shot_y` from A. The carry becomes 0 if the result is below 0. `g_shot_y`: Top row of the shot. |
| 124 | `cmp #SHOT_ROWS` | Compares A with the number `SHOT_ROWS`. A does not change. The carry becomes 1 if A is at least as big. `SHOT_ROWS`: Rows of a shot. |
| 125 | `lda #0` | Loads the number `0` into A. |
| 126 | `bcs RowTop_Keep_Shot` | If the carry is 1, the program jumps to `RowTop_Keep_Shot`. That is line 128. If not, it goes on below. |
| 127 | `lda #SHOT_ON` | Loads the number `SHOT_ON` into A. `SHOT_ON`: Value that shows a shot. |
| 128 | `RowTop_Keep_Shot:` | `RowTop_Keep_Shot` is a name for this place. The program jumps here from line 126. |
| 129 | `sta KERNEL_SHOT` | Stores A in `KERNEL_SHOT`. A keeps its number. `KERNEL_SHOT`: Keeps the shot until the next row. It is done at cycle 35 of the scanline. |
| 130 | `.endmacro` | The end of the macro. |
| 142 | `.macro PlaceFast resp, hmp` | A macro with the name `PlaceFast` begins here. Places a sprite, always in one scanline. It gets: `resp, hmp`. |
| 143 | `.local PlaceFast_Divide` | Makes the names `PlaceFast_Divide` new each time the macro is used. Else they would be there twice. |
| 144 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 145 | `bit KERNEL_LANE` | Reads `KERNEL_LANE`, but does nothing with it. `KERNEL_LANE`: Number of the lane, or rows in the gap. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 146 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 147 | `PlaceFast_Divide:` | `PlaceFast_Divide` is a name for this place. The program jumps here from line 149. |
| 148 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 149 | `bcs PlaceFast_Divide` | If the carry is 1, the program jumps to `PlaceFast_Divide`. That is line 147. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 150 | `.assert >PlaceFast_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 151 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 152 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 153 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 154 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 155 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 156 | `sta a:resp` | Stores A in `resp`. A keeps its number. `a:` makes the instruction one byte longer, so it takes 4 cycles, as many as in `PlaceSprite`. Then both place a sprite in the same way. |
| 157 | `sta hmp` | Stores A in `hmp`. A keeps its number. It is done at cycle 70 of the scanline. |
| 158 | `.endmacro` | The end of the macro. |
| 170 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 171 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 172 | `bit KERNEL_LANE` | Reads `KERNEL_LANE`, but does nothing with it. `KERNEL_LANE`: Number of the lane, or rows in the gap. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 173 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 174 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 176. |
| 175 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 176 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 174. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 177 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 178 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 179 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 180 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 181 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 182 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 183 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 184 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 185 | `rts` | Goes back to the place that has called this function. |
| 193 | `_KernelPlace:` | The function `KernelPlace` begins here. Moves the text and the shot into place. |
| 194 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. Old fine moves would be done again with the next `HMOVE`. |
| 195 | `lda _g_shot_x` | Loads `g_shot_x` into A. `g_shot_x`: Column of the shot. |
| 196 | `ldx #2` | Loads the number `2` into X. |
| 197 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 198 | `jmp _BannerPlace` | The program jumps to `BannerPlace`, always. It is in another file. `BannerPlace`: Places the two sprites that make the text. Its `rts` goes back for this function, too. |
| 209 | `.macro FindPlace` | A macro with the name `FindPlace` begins here. Works out where the sprite of a lane begins. |
| 210 | `.local FindPlace_Keep_Place` | Makes the names `FindPlace_Keep_Place` new each time the macro is used. Else they would be there twice. |
| 211 | `lda _g_lanes,y` | Loads entry number Y of the table `g_lanes` into A. `g_lanes`: Things in each lane, a bit for each column. |
| 212 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 213 | `lda _g_lane_shifts,y` | Loads entry number Y of the table `g_lane_shifts` into A. `g_lane_shifts`: Way from the first column to the first enemy of a lane. |
| 214 | `clc` | Sets the carry to 0. `adc` needs this, or its result could be 1 too big. |
| 215 | `adc _g_swarm_x` | Adds `g_swarm_x` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_swarm_x`: Left edge of the swarm. |
| 216 | `cmp #PLACE_LIMIT` | Compares A with the number `PLACE_LIMIT`. A does not change. The carry becomes 1 if A is at least as big. `PLACE_LIMIT`: First column that takes too long to place. |
| 217 | `bcc FindPlace_Keep_Place` | If the carry is 0, the program jumps to `FindPlace_Keep_Place`. That is line 219. If not, it goes on below. |
| 218 | `lda #0` | Loads the number `0` into A. |
| 219 | `FindPlace_Keep_Place:` | `FindPlace_Keep_Place` is a name for this place. The program jumps here from line 217. |
| 220 | `sta KERNEL_PLACE` | Stores A in `KERNEL_PLACE`. A keeps its number. `KERNEL_PLACE`: Left edge of the sprite in the next lane. |
| 221 | `.endmacro` | The end of the macro. |
| 232 | `DrawLanes:` | The function `DrawLanes` begins here. Draws lanes until the lane in stop, 6 rows each. |
| 233 | `RowTop` | Puts all lines of the macro `RowTop` here, as if they stood in this place. Draws the first scanline of a row. |
| 234 | `lda KERNEL_PLACE` | Loads `KERNEL_PLACE` into A. `KERNEL_PLACE`: Left edge of the sprite in the next lane. |
| 235 | `PlaceFast RESP1, HMP1` | Puts all lines of the macro `PlaceFast` here, as if they stood in this place. It gets `RESP1` and `HMP1`. Places a sprite, always in one scanline. |
| 236 | `RowTop` | Puts all lines of the macro `RowTop` here, as if they stood in this place. Draws the first scanline of a row. |
| 237 | `stx KERNEL_ROW` | Stores X in `KERNEL_ROW`. X keeps its number. `KERNEL_ROW`: Keeps the row while X is needed. |
| 238 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 239 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 240 | `ldy KERNEL_LANE` | Loads `KERNEL_LANE` into Y. `KERNEL_LANE`: Number of the lane, or rows in the gap. |
| 241 | `lda _g_lane_colors,y` | Loads entry number Y of the table `g_lane_colors` into A. `g_lane_colors`: Color of each lane. |
| 242 | `sta COLUP1` | Stores A in `COLUP1`. A keeps its number. `COLUP1` belongs to the TIA: it is the color of the second sprite. |
| 243 | `ldx _g_lanes,y` | Loads entry number Y of the table `g_lanes` into X. `g_lanes`: Things in each lane, a bit for each column. |
| 244 | `lda _g_lane_sizes,x` | Loads entry number X of the table `g_lane_sizes` into A. `g_lane_sizes`: Copies of the sprite for the enemies of a lane. |
| 245 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. |
| 246 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 247 | `beq DrawLanes_Keep_Line` | If the last result was 0, or the last two numbers were the same, the program jumps to `DrawLanes_Keep_Line`. That is line 251. If not, it goes on below. In short: picture 0 is empty. |
| 248 | `lda _g_wings` | Loads `g_wings` into A. `g_wings`: Goes up by 8 in each step of the wings. |
| 249 | `and #WINGS` | Keeps only those bits of A that are 1 in the number `WINGS`. All others become 0. `WINGS`: Bit of the wings that changes the picture. |
| 250 | `ora _g_lane_arts,y` | Turns on those bits of A that are 1 in entry number Y of the table `g_lane_arts`. The others stay as they are. `g_lane_arts`: First line of the picture of each lane. |
| 251 | `DrawLanes_Keep_Line:` | `DrawLanes_Keep_Line` is a name for this place. The program jumps here from line 247. |
| 252 | `ldx KERNEL_ROW` | Loads `KERNEL_ROW` into X. `KERNEL_ROW`: Keeps the row while X is needed. |
| 253 | `sta KERNEL_LINE` | Stores A in `KERNEL_LINE`. A keeps its number. `KERNEL_LINE`: Line of the picture that comes next. |
| 254 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 255 | `lda _g_art,y` | Loads entry number Y of the table `g_art` into A. `g_art`: All pictures, eight lines each. |
| 256 | `sta KERNEL_PICTURE` | Stores A in `KERNEL_PICTURE`. A keeps its number. `KERNEL_PICTURE`: Picture for the next scanline. |
| 257 | `inc KERNEL_LANE` | Adds 1 to `KERNEL_LANE`. `KERNEL_LANE`: Number of the lane, or rows in the gap. It is done at cycle 57 of the scanline. |
| 258 | `DrawLanes_Next_Row:` | `DrawLanes_Next_Row` is a name for this place. The program jumps here from line 271. |
| 259 | `RowTop` | Puts all lines of the macro `RowTop` here, as if they stood in this place. Draws the first scanline of a row. |
| 260 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 261 | `ldy KERNEL_LINE` | Loads `KERNEL_LINE` into Y. `KERNEL_LINE`: Line of the picture that comes next. |
| 262 | `lda _g_art+1,y` | Loads entry number Y of the table `g_art+1` into A. `g_art`: All pictures, eight lines each. |
| 263 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 10 of the scanline, and it must be done before cycle 22. |
| 264 | `iny` | Adds 1 to Y. |
| 265 | `iny` | Adds 1 to Y. |
| 266 | `sty KERNEL_LINE` | Stores Y in `KERNEL_LINE`. Y keeps its number. `KERNEL_LINE`: Line of the picture that comes next. |
| 267 | `lda _g_art,y` | Loads entry number Y of the table `g_art` into A. `g_art`: All pictures, eight lines each. |
| 268 | `sta KERNEL_PICTURE` | Stores A in `KERNEL_PICTURE`. A keeps its number. `KERNEL_PICTURE`: Picture for the next scanline. |
| 269 | `tya` | Copies Y to A, because only A can calculate. Y keeps its number. |
| 270 | `and #7` | Keeps only those bits of A that are 1 in the number `7`. All others become 0. In short: test for the end, the picture has 8 lines. |
| 271 | `bne DrawLanes_Next_Row` | If the last result was not 0, or the last two numbers were different, the program jumps to `DrawLanes_Next_Row`. That is line 258. If not, it goes on below. |
| 272 | `sta KERNEL_PICTURE` | Stores A in `KERNEL_PICTURE`. A keeps its number. `KERNEL_PICTURE`: Picture for the next scanline. |
| 273 | `ldy KERNEL_LANE` | Loads `KERNEL_LANE` into Y. `KERNEL_LANE`: Number of the lane, or rows in the gap. |
| 274 | `cpy KERNEL_STOP` | Compares Y with `KERNEL_STOP`. Y does not change. The chip remembers whether both are the same. `KERNEL_STOP`: Lane at which DrawLanes stops. |
| 275 | `beq DrawLanes_Done` | If the last result was 0, or the last two numbers were the same, the program jumps to `DrawLanes_Done`. That is line 278. If not, it goes on below. |
| 276 | `FindPlace` | Puts all lines of the macro `FindPlace` here, as if they stood in this place. Works out where the sprite of a lane begins. |
| 277 | `jmp DrawLanes` | The program jumps to `DrawLanes`, always. That is line 232. Its `rts` goes back for this function, too. It is done at cycle 68 of the scanline. |
| 278 | `DrawLanes_Done:` | `DrawLanes_Done` is a name for this place. The program jumps here from line 275. |
| 279 | `rts` | Goes back to the place that has called this function. |
| 287 | `_KernelDraw:` | The function `KernelDraw` begins here. Draws the text and the whole sky. |
| 288 | `lda #0` | Loads the number `0` into A. |
| 289 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 290 | `sta CXCLR` | Stores A in `CXCLR`. A keeps its number. `CXCLR` belongs to the TIA: it forgets everything that has touched. In short: forget what has touched. From now on, new touches are counted. |
| 291 | `jsr _BannerDraw` | Calls `BannerDraw`. After that, the program goes on in the next line. `BannerDraw`: Draws the text, 8 scanlines high. |
| 292 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. In short: or the shot would move twice. Old fine moves would be done again with the next `HMOVE`. |
| 293 | `lda #COLOR_SHIP` | Loads the number `COLOR_SHIP` into A. `COLOR_SHIP`: Color of the ship and its shot. |
| 294 | `sta COLUP0` | Stores A in `COLUP0`. A keeps its number. `COLUP0` belongs to the TIA: it is the color of the first sprite and its shot. |
| 295 | `lda #SIZE_SHOT` | Loads the number `SIZE_SHOT` into A. `SIZE_SHOT`: Width of a shot. |
| 296 | `ldx _g_burst` | Loads `g_burst` into X. `g_burst`: Frames until the burst is gone, or 0. |
| 297 | `beq KernelDraw_Set_Size` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Set_Size`. That is line 299. If not, it goes on below. |
| 298 | `lda #SIZE_BURST` | Loads the number `SIZE_BURST` into A. `SIZE_BURST`: Width of the burst. |
| 299 | `KernelDraw_Set_Size:` | `KernelDraw_Set_Size` is a name for this place. The program jumps here from line 297. |
| 300 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 301 | `lda _g_ship_x` | Loads `g_ship_x` into A. `g_ship_x`: Left edge of the ship. |
| 302 | `PlaceFast RESP0, HMP0` | Puts all lines of the macro `PlaceFast` here, as if they stood in this place. It gets `RESP0` and `HMP0`. Places a sprite, always in one scanline. |
| 303 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 304 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 305 | `lda _g_saucer_x` | Loads `g_saucer_x` into A. `g_saucer_x`: Left edge of the saucer. |
| 306 | `sta KERNEL_PLACE` | Stores A in `KERNEL_PLACE`. A keeps its number. `KERNEL_PLACE`: Left edge of the sprite in the next lane. |
| 307 | `ldx #0` | Loads the number `0` into X. |
| 308 | `stx KERNEL_PICTURE` | Stores X in `KERNEL_PICTURE`. X keeps its number. `KERNEL_PICTURE`: Picture for the next scanline. |
| 309 | `stx KERNEL_SHOT` | Stores X in `KERNEL_SHOT`. X keeps its number. `KERNEL_SHOT`: Keeps the shot until the next row. |
| 310 | `stx KERNEL_LANE` | Stores X in `KERNEL_LANE`. X keeps its number. `KERNEL_LANE`: Number of the lane, or rows in the gap. |
| 311 | `inx` | Adds 1 to X. |
| 312 | `stx KERNEL_STOP` | Stores X in `KERNEL_STOP`. X keeps its number. `KERNEL_STOP`: Lane at which DrawLanes stops. |
| 313 | `dex` | Takes 1 away from X. The chip remembers whether the result is 0. |
| 314 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 315 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. Old fine moves would be done again with the next `HMOVE`. |
| 316 | `jsr DrawLanes` | Calls `DrawLanes`. After that, the program goes on in the next line. `DrawLanes`: Draws lanes until the lane in stop, 6 rows each. |
| 317 | `lda _g_sky_gap` | Loads `g_sky_gap` into A. `g_sky_gap`: Empty rows between lane 0 and lane 1. |
| 318 | `sta KERNEL_LINE` | Stores A in `KERNEL_LINE`. A keeps its number. `KERNEL_LINE`: Line of the picture that comes next. |
| 319 | `KernelDraw_Gap:` | `KernelDraw_Gap` is a name for this place. The program jumps here from line 323. |
| 320 | `RowTop` | Puts all lines of the macro `RowTop` here, as if they stood in this place. Draws the first scanline of a row. |
| 321 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 322 | `dec KERNEL_LINE` | Takes 1 away from `KERNEL_LINE`. The chip remembers whether the result is 0 or below 0. `KERNEL_LINE`: Line of the picture that comes next. |
| 323 | `bpl KernelDraw_Gap` | If the last result was not below 0, the program jumps to `KernelDraw_Gap`. That is line 319. If not, it goes on below. |
| 324 | `ldy KERNEL_LANE` | Loads `KERNEL_LANE` into Y. `KERNEL_LANE`: Number of the lane, or rows in the gap. |
| 325 | `FindPlace` | Puts all lines of the macro `FindPlace` here, as if they stood in this place. Works out where the sprite of a lane begins. |
| 326 | `lda _g_lane_end` | Loads `g_lane_end` into A. `g_lane_end`: First lane at the bottom that is empty. |
| 327 | `sta KERNEL_STOP` | Stores A in `KERNEL_STOP`. A keeps its number. `KERNEL_STOP`: Lane at which DrawLanes stops. |
| 328 | `cmp KERNEL_LANE` | Compares A with `KERNEL_LANE`. A does not change. The carry becomes 1 if A is at least as big. `KERNEL_LANE`: Number of the lane, or rows in the gap. |
| 329 | `beq KernelDraw_Low` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Low`. That is line 331. If not, it goes on below. |
| 330 | `jsr DrawLanes` | Calls `DrawLanes`. After that, the program goes on in the next line. `DrawLanes`: Draws lanes until the lane in stop, 6 rows each. |
| 331 | `KernelDraw_Low:` | `KernelDraw_Low` is a name for this place. The program jumps here from line 329. |
| 332 | `lda #0` | Loads the number `0` into A. |
| 333 | `sta KERNEL_LINE` | Stores A in `KERNEL_LINE`. A keeps its number. `KERNEL_LINE`: Line of the picture that comes next. |
| 334 | `KernelDraw_Ground_Row:` | `KernelDraw_Ground_Row` is a name for this place. The program jumps here from line 353. |
| 335 | `RowTop` | Puts all lines of the macro `RowTop` here, as if they stood in this place. Draws the first scanline of a row. |
| 336 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 337 | `lda KERNEL_LINE` | Loads `KERNEL_LINE` into A. `KERNEL_LINE`: Line of the picture that comes next. |
| 338 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 6 of the scanline, and it must be done before cycle 22. |
| 339 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 340 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 341 | `sbc #SHIP_Y` | Subtracts the number `SHIP_Y` from A. The carry becomes 0 if the result is below 0. `SHIP_Y`: Top row of the ship, as in kernel.h. |
| 342 | `cmp #SHIP_ROWS` | Compares A with the number `SHIP_ROWS`. A does not change. The carry becomes 1 if A is at least as big. `SHIP_ROWS`: Rows of the ship. |
| 343 | `bcs KernelDraw_No_Ship` | If the carry is 1, the program jumps to `KernelDraw_No_Ship`. That is line 348. If not, it goes on below. |
| 344 | `adc _g_ship_art` | Adds `g_ship_art` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_ship_art`: First picture line of the ship. In short: the carry is 0 here. |
| 345 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 346 | `lda _g_art,y` | Loads entry number Y of the table `g_art` into A. `g_art`: All pictures, eight lines each. |
| 347 | `bcc KernelDraw_Keep_Ship` | If the carry is 0, the program jumps to `KernelDraw_Keep_Ship`. That is line 350. If not, it goes on below. |
| 348 | `KernelDraw_No_Ship:` | `KernelDraw_No_Ship` is a name for this place. The program jumps here from line 343. |
| 349 | `lda #0` | Loads the number `0` into A. |
| 350 | `KernelDraw_Keep_Ship:` | `KernelDraw_Keep_Ship` is a name for this place. The program jumps here from line 347. |
| 351 | `sta KERNEL_LINE` | Stores A in `KERNEL_LINE`. A keeps its number. `KERNEL_LINE`: Line of the picture that comes next. |
| 352 | `cpx #KERNEL_ROWS` | Compares X with the number `KERNEL_ROWS`. X does not change. The chip remembers whether both are the same. `KERNEL_ROWS`: Rows on the screen, as in kernel.h. |
| 353 | `bne KernelDraw_Ground_Row` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Ground_Row`. That is line 334. If not, it goes on below. |
| 354 | `lda #0` | Loads the number `0` into A. |
| 355 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 356 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 357 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 358 | `sta ENAM0` | Stores A in `ENAM0`. A keeps its number. `ENAM0` belongs to the TIA: it shows (2) or hides (0) the first shot. |
| 359 | `lda #COLOR_GROUND` | Loads the number `COLOR_GROUND` into A. `COLOR_GROUND`: Color of the ground. |
| 360 | `sta COLUBK` | Stores A in `COLUBK`. A keeps its number. `COLUBK` belongs to the TIA: it is the color of the background. |
| 361 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 362 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 363 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 364 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 365 | `lda #BLANK_ON` | Loads the number `BLANK_ON` into A. `BLANK_ON`: Value that blanks the screen. |
| 366 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 367 | `lda #0` | Loads the number `0` into A. |
| 368 | `sta COLUBK` | Stores A in `COLUBK`. A keeps its number. `COLUBK` belongs to the TIA: it is the color of the background. |
| 369 | `rts` | Goes back to the place that has called this function. |

#### File: [`ship.c`](0x0031_hits/ship.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "ship.h"
#include "art.h"
#include "kernel.h"
#include "sound.h"
#include <atari2600.h>

/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Column of a new ship. */
#define START_X 76
/** Farthest left column of the ship. */
#define EDGE_LEFT 4
/** Farthest right column of the ship. */
#define EDGE_RIGHT 148
/** Rows that the shot flies in one frame. */
#define SHOT_SPEED 3
/** Frames of the burst. */
#define BURST_TIME 6

void ShipInit(void) {
    g_ship_x = START_X;
    g_ship_art = ART_SHIP;
    g_burst = 0;
    g_shot_y = ROW_HIDDEN;
}

/**
 * @brief Moves the ship one pixel.
 */
static void Fly(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_ship_x != EDGE_LEFT)
        --g_ship_x;
    if (!(RIOT.swcha & JOY_RIGHT) && g_ship_x != EDGE_RIGHT)
        ++g_ship_x;
}

/**
 * @brief Starts a shot if the button is pressed.
 */
static void Shoot(void) {
    if (TIA.inpt4 & BUTTON_UP)
        return;
    g_shot_x = g_ship_x + 3;
    g_shot_y = SHIP_Y - SHOT_SPEED;
    SoundPlay(SOUND_SHOT);
}

/**
 * @brief Moves the shot up. There is only one at a time.
 */
static void MoveShot(void) {
    if (g_shot_y == ROW_HIDDEN)
        Shoot();
    else if (g_shot_y > SHOT_SPEED)
        g_shot_y -= SHOT_SPEED;
    else
        g_shot_y = ROW_HIDDEN;
}

void ShipUpdate(void) {
    Fly();
    if (!g_burst) {
        MoveShot();
        return;
    }
    --g_burst;
    if (!g_burst)
        g_shot_y = ROW_HIDDEN;
}

void ShipBurst(void) {
    g_shot_x = g_shot_x > 3 ? g_shot_x - 3 : 0;
    g_burst = BURST_TIME;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "ship.h"` | Brings in `ship.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 14 | `#define JOY_RIGHT 0x80` | From now on, `JOY_RIGHT` means `0x80`. Joystick right bit, 0 while pressed. It needs no memory. |
| 16 | `#define JOY_LEFT 0x40` | From now on, `JOY_LEFT` means `0x40`. Joystick left bit, 0 while pressed. It needs no memory. |
| 18 | `#define BUTTON_UP 0x80` | From now on, `BUTTON_UP` means `0x80`. Button bit, 0 while pressed. It needs no memory. |
| 20 | `#define START_X 76` | From now on, `START_X` means `76`. Column of a new ship. It needs no memory. |
| 22 | `#define EDGE_LEFT 4` | From now on, `EDGE_LEFT` means `4`. Farthest left column of the ship. It needs no memory. |
| 24 | `#define EDGE_RIGHT 148` | From now on, `EDGE_RIGHT` means `148`. Farthest right column of the ship. It needs no memory. |
| 26 | `#define SHOT_SPEED 3` | From now on, `SHOT_SPEED` means `3`. Rows that the shot flies in one frame. It needs no memory. |
| 28 | `#define BURST_TIME 6` | From now on, `BURST_TIME` means `6`. Frames of the burst. It needs no memory. |
| 30 | `void ShipInit(void) {` | The function `ShipInit` begins here. Puts the ship into the middle, without a shot. |
| 31 | `g_ship_x = START_X;` | Puts `START_X` into `g_ship_x`. `g_ship_x`: Left edge of the ship, 0 to 152. `START_X` is `76`: Column of a new ship. |
| 32 | `g_ship_art = ART_SHIP;` | Puts `ART_SHIP` into `g_ship_art`. `g_ship_art`: First line of the picture of the ship in g_art. `ART_SHIP` is `80`: The ship. |
| 33 | `g_burst = 0;` | Puts `0` into `g_burst`. `g_burst`: Frames until the burst of a shot is gone, or 0. |
| 34 | `g_shot_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `ROW_HIDDEN` is `200`: Row that hides a shot. |
| 35 | `}` | The end of the function `ShipInit`. |
| 40 | `static void Fly(void) {` | The function `Fly` begins here. Moves the ship one pixel. |
| 41 | `if (!(RIOT.swcha & JOY_LEFT) && g_ship_x != EDGE_LEFT)` | Is `!(RIOT.swcha & JOY_LEFT) && g_ship_x != EDGE_LEFT` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed. `g_ship_x`: Left edge of the ship, 0 to 152. `EDGE_LEFT` is `4`: Farthest left column of the ship. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 42 | `--g_ship_x;` | Takes 1 away from `g_ship_x`. `g_ship_x`: Left edge of the ship, 0 to 152. |
| 43 | `if (!(RIOT.swcha & JOY_RIGHT) && g_ship_x != EDGE_RIGHT)` | Is `!(RIOT.swcha & JOY_RIGHT) && g_ship_x != EDGE_RIGHT` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed. `g_ship_x`: Left edge of the ship, 0 to 152. `EDGE_RIGHT` is `148`: Farthest right column of the ship. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 44 | `++g_ship_x;` | Adds 1 to `g_ship_x`. `g_ship_x`: Left edge of the ship, 0 to 152. |
| 45 | `}` | The end of the function `Fly`. |
| 50 | `static void Shoot(void) {` | The function `Shoot` begins here. Starts a shot if the button is pressed. |
| 51 | `if (TIA.inpt4 & BUTTON_UP)` | Is `TIA.inpt4 & BUTTON_UP` true? Then the next part runs. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed. `&` keeps only the bits that are 1 on both sides. |
| 52 | `return;` | Leaves the function now. |
| 53 | `g_shot_x = g_ship_x + 3;` | Puts `g_ship_x + 3` into `g_shot_x`. `g_shot_x`: Column of the shot of the ship. `g_ship_x`: Left edge of the ship, 0 to 152. |
| 54 | `g_shot_y = SHIP_Y - SHOT_SPEED;` | Puts `SHIP_Y - SHOT_SPEED` into `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `SHIP_Y` is `80`: Top row of the ship, SHIP_Y in kernel.s. `SHOT_SPEED` is `3`: Rows that the shot flies in one frame. |
| 55 | `SoundPlay(SOUND_SHOT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_SHOT`. After that, the program goes on here. `SOUND_SHOT` is `0`: Shot of the ship. |
| 56 | `}` | The end of the function `Shoot`. |
| 61 | `static void MoveShot(void) {` | The function `MoveShot` begins here. Moves the shot up. |
| 62 | `if (g_shot_y == ROW_HIDDEN)` | Is `g_shot_y == ROW_HIDDEN` true? Then the next part runs. `g_shot_y`: Top row of the shot of the ship. `ROW_HIDDEN` is `200`: Row that hides a shot. `==` asks if both sides are the same. |
| 63 | `Shoot();` | Calls the function `Shoot`: Starts a shot if the button is pressed. After that, the program goes on here. |
| 64 | `else if (g_shot_y > SHOT_SPEED)` | If not, one more question: is `g_shot_y > SHOT_SPEED` true? Then the next part runs. `g_shot_y`: Top row of the shot of the ship. `SHOT_SPEED` is `3`: Rows that the shot flies in one frame. |
| 65 | `g_shot_y -= SHOT_SPEED;` | Takes `SHOT_SPEED` away from `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `SHOT_SPEED` is `3`: Rows that the shot flies in one frame. |
| 66 | `else` | If not, the next part runs. |
| 67 | `g_shot_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `ROW_HIDDEN` is `200`: Row that hides a shot. |
| 68 | `}` | The end of the function `MoveShot`. |
| 70 | `void ShipUpdate(void) {` | The function `ShipUpdate` begins here. Flies with the joystick, and shoots with the button. |
| 71 | `Fly();` | Calls the function `Fly`: Moves the ship one pixel. After that, the program goes on here. |
| 72 | `if (!g_burst) {` | Is `!g_burst` true? Then the next part runs. `g_burst`: Frames until the burst of a shot is gone, or 0. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 73 | `MoveShot();` | Calls the function `MoveShot`: Moves the shot up. After that, the program goes on here. |
| 74 | `return;` | Leaves the function now. |
| 75 | `}` | The end of this part. |
| 76 | `--g_burst;` | Takes 1 away from `g_burst`. `g_burst`: Frames until the burst of a shot is gone, or 0. |
| 77 | `if (!g_burst)` | Is `!g_burst` true? Then the next part runs. `g_burst`: Frames until the burst of a shot is gone, or 0. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 78 | `g_shot_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `ROW_HIDDEN` is `200`: Row that hides a shot. |
| 79 | `}` | The end of the function `ShipUpdate`. |
| 81 | `void ShipBurst(void) {` | The function `ShipBurst` begins here. Ends the shot with a small burst. |
| 82 | `g_shot_x = g_shot_x > 3 ? g_shot_x - 3 : 0;` | Puts `g_shot_x > 3 ? g_shot_x - 3 : 0` into `g_shot_x`. `g_shot_x`: Column of the shot of the ship. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 83 | `g_burst = BURST_TIME;` | Puts `BURST_TIME` into `g_burst`. `g_burst`: Frames until the burst of a shot is gone, or 0. `BURST_TIME` is `6`: Frames of the burst. |
| 84 | `}` | The end of the function `ShipBurst`. |

#### File: [`ship.h`](0x0031_hits/ship.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SHIP_H
#define SHIP_H

/**
 * @brief Puts the ship into the middle, without a shot.
 */
void ShipInit(void);

/**
 * @brief Flies with the joystick, and shoots with the button.
 */
void ShipUpdate(void);

/**
 * @brief Ends the shot with a small burst.
 */
void ShipBurst(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SHIP_H` | Reads the rest of the file only if `SHIP_H` is not known yet. So nothing is read twice. |
| 8 | `#define SHIP_H` | Remembers that this file was read. From now on, `SHIP_H` is known. |
| 13 | `void ShipInit(void);` | Says that there is a function `ShipInit`. Its code is in another file. Puts the ship into the middle, without a shot. |
| 18 | `void ShipUpdate(void);` | Says that there is a function `ShipUpdate`. Its code is in another file. Flies with the joystick, and shoots with the button. |
| 23 | `void ShipBurst(void);` | Says that there is a function `ShipBurst`. Its code is in another file. Ends the shot with a small burst. |
| 25 | `#endif` | The end of `#ifndef`. |

#### File: [`swarm.c`](0x0031_hits/swarm.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "swarm.h"
#include "kernel.h"
#include "score.h"
#include "ship.h"
#include "sound.h"

/** A lane with all three enemies. */
#define LANE_ALL 7
/** Farthest left and right for the edge of an enemy. */
#define EDGE_LEFT 6
/** Farthest right for the left edge of an enemy. */
#define EDGE_RIGHT 146
/** Pixels that the swarm moves in one step. */
#define STEP_X 2
/** Rows that the swarm comes down at the side. */
#define STEP_DOWN 3
/** Pixels from one enemy to the next, as a power of two. */
#define COLUMN_SHIFT 5
/** Pixels to the left of an enemy that still belong to it. */
#define COLUMN_ROOM 8
/** Empty rows above a new swarm. */
#define GAP_START 2
/** The value of g_wings that is added in each step. */
#define WINGS 8

/** Enemies that are left. */
unsigned char g_swarm_count;
/** Pixels to add in each step. 254 goes to the left. */
static unsigned char g_swarm_move;
/** Frames until the next step. */
static unsigned char g_swarm_wait;
/** Lane that a function works with. */
static unsigned char g_lane;
/** Row that a function works with. */
static unsigned char g_row;

/** Way from the first column to the first enemy of a lane. */
const unsigned char g_lane_shifts[] =
    {0, 0, 32, 0, 64, 0, 32, 0};
/** Copies of the sprite for the enemies of a lane. */
const unsigned char g_lane_sizes[] = {0, 0, 0, 2, 0, 4, 2, 6};
/** Way from the first column to the last enemy. */
static const unsigned char g_ends[] =
    {0, 0, 32, 32, 64, 64, 64, 64};
/** Row below each lane, without the gap. */
static const unsigned char g_rows_below[] =
    {7, 13, 19, 25, 31, 37, 43};
/** Bit of each column in a lane. */
static const unsigned char g_column_bits[] = {1, 2, 4, 0, 0, 0, 0, 0};
/** Points for an enemy of each lane. */
static const unsigned char g_points[] =
    {0, 0x30, 0x30, 0x20, 0x20, 0x10, 0x10};

/**
 * @brief Finds the lowest lane with an enemy.
 */
static void FindEnd(void) {
    g_lane_end = SWARM_LANES + 1;
    while (g_lane_end != 1 && !g_lanes[g_lane_end - 1])
        --g_lane_end;
}

void SwarmInit(void) {
    for (g_lane = 1; g_lane != LANE_COUNT; ++g_lane)
        g_lanes[g_lane] = LANE_ALL;
    g_swarm_count = SWARM_LANES * 3;
    g_swarm_x = 40;
    g_swarm_move = STEP_X;
    g_sky_gap = GAP_START;
    FindEnd();
}

/**
 * @brief Finds the columns that still have an enemy.
 * @return One bit for each column.
 */
static unsigned char FindColumns(void) {
    return g_lanes[1] | g_lanes[2] | g_lanes[3] | g_lanes[4] |
           g_lanes[5] | g_lanes[6];
}

/**
 * @brief Checks if the next step would leave the screen.
 * @return 1 if the swarm has to turn around, else 0.
 */
static unsigned char IsAtEdge(void) {
    g_row = g_swarm_x;
    if (g_swarm_move == STEP_X) {
        g_row += g_ends[FindColumns()];
        return g_row >= EDGE_RIGHT;
    }
    g_row += g_lane_shifts[FindColumns()];
    return g_row < EDGE_LEFT;
}

/**
 * @brief Works out how long the swarm waits.
 *
 * Few enemies are fast.
 */
static void SetWait(void) {
    g_swarm_wait = (g_swarm_count + 7) >> 1;
}

/**
 * @brief Moves the swarm to the side, or down at the edge.
 */
static void Step(void) {
    if (IsAtEdge()) {
        g_swarm_move = 0 - g_swarm_move;
        g_sky_gap += STEP_DOWN;
        return;
    }
    g_swarm_x += g_swarm_move;
}

void SwarmUpdate(void) {
    if (g_swarm_wait) {
        --g_swarm_wait;
        return;
    }
    SetWait();
    g_wings += WINGS;
    SoundStep(g_wings >> 3);
    Step();
}

/**
 * @brief Finds the lane of the shot and puts it into g_lane.
 *
 * The shot is three rows high, and there are two empty rows between
 * two lanes. So it never touches two enemies.
 */
static void FindLane(void) {
    g_lane = 1;
    g_row = g_shot_y - g_sky_gap - LANE_ROWS - 1;
    while (g_row >= LANE_ROWS && g_lane != SWARM_LANES) {
        g_row -= LANE_ROWS;
        ++g_lane;
    }
}

/**
 * @brief Finds the enemy in the column of the shot.
 * @return The bit of the enemy.
 */
static unsigned char FindEnemy(void) {
    g_row = g_shot_x - g_swarm_x + COLUMN_ROOM;
    return g_column_bits[g_row >> COLUMN_SHIFT];
}

/**
 * @brief Takes one enemy out of the lane g_lane.
 * @param enemy Bit of the enemy.
 */
static void __fastcall__ TakeEnemy(unsigned char enemy) {
    g_lanes[g_lane] ^= enemy;
    --g_swarm_count;
    ScoreAdd(g_points[g_lane]);
    SoundPlay(SOUND_HIT);
    ShipBurst();
    FindEnd();
}

void SwarmHit(void) {
    unsigned char enemy = FindEnemy();
    FindLane();
    if (g_lanes[g_lane] & enemy)
        TakeEnemy(enemy);
}

unsigned char SwarmHasLanded(void) {
    g_row = g_sky_gap + g_rows_below[g_lane_end - 1];
    return g_row > SHIP_Y - STEP_DOWN;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "swarm.h"` | Brings in `swarm.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "ship.h"` | Brings in `ship.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#define LANE_ALL 7` | From now on, `LANE_ALL` means `7`. A lane with all three enemies. It needs no memory. |
| 16 | `#define EDGE_LEFT 6` | From now on, `EDGE_LEFT` means `6`. Farthest left and right for the edge of an enemy. It needs no memory. |
| 18 | `#define EDGE_RIGHT 146` | From now on, `EDGE_RIGHT` means `146`. Farthest right for the left edge of an enemy. It needs no memory. |
| 20 | `#define STEP_X 2` | From now on, `STEP_X` means `2`. Pixels that the swarm moves in one step. It needs no memory. |
| 22 | `#define STEP_DOWN 3` | From now on, `STEP_DOWN` means `3`. Rows that the swarm comes down at the side. It needs no memory. |
| 24 | `#define COLUMN_SHIFT 5` | From now on, `COLUMN_SHIFT` means `5`. Pixels from one enemy to the next, as a power of two. It needs no memory. |
| 26 | `#define COLUMN_ROOM 8` | From now on, `COLUMN_ROOM` means `8`. Pixels to the left of an enemy that still belong to it. It needs no memory. |
| 28 | `#define GAP_START 2` | From now on, `GAP_START` means `2`. Empty rows above a new swarm. It needs no memory. |
| 30 | `#define WINGS 8` | From now on, `WINGS` means `8`. The value of g_wings that is added in each step. It needs no memory. |
| 33 | `unsigned char g_swarm_count;` | The variable `g_swarm_count`: Enemies that are left. It lies in the RAM. |
| 35 | `static unsigned char g_swarm_move;` | The variable `g_swarm_move`: Pixels to add in each step. It lies in the RAM. Only this file can use it. |
| 37 | `static unsigned char g_swarm_wait;` | The variable `g_swarm_wait`: Frames until the next step. It lies in the RAM. Only this file can use it. |
| 39 | `static unsigned char g_lane;` | The variable `g_lane`: Lane that a function works with. It lies in the RAM. Only this file can use it. |
| 41 | `static unsigned char g_row;` | The variable `g_row`: Row that a function works with. It lies in the RAM. Only this file can use it. |
| 44 | `const unsigned char g_lane_shifts[] =` | The table `g_lane_shifts`: Way from the first column to the first enemy of a lane. It never changes, so it lies in the ROM. |
| 45 | `{0, 0, 32, 0, 64, 0, 32, 0};` | The numbers in this line are for no column: `0`, column 0: `0`, column 1: `32`, columns 0 and 1: `0`, column 2: `64`, columns 0 and 2: `0`, columns 1 and 2: `32`, all columns: `0`. |
| 47 | `const unsigned char g_lane_sizes[] = {0, 0, 0, 2, 0, 4, 2, 6};` | The table `g_lane_sizes`: Copies of the sprite for the enemies of a lane. It never changes, so it lies in the ROM. The numbers in this line are for no column: `0`, column 0: `0`, column 1: `0`, columns 0 and 1: `2`, column 2: `0`, columns 0 and 2: `4`, columns 1 and 2: `2`, all columns: `6`. |
| 49 | `static const unsigned char g_ends[] =` | The table `g_ends`: Way from the first column to the last enemy. It never changes, so it lies in the ROM. Only this file can use it. |
| 50 | `{0, 0, 32, 32, 64, 64, 64, 64};` | The numbers in this line are for no column: `0`, column 0: `0`, column 1: `32`, columns 0 and 1: `32`, column 2: `64`, columns 0 and 2: `64`, columns 1 and 2: `64`, all columns: `64`. |
| 52 | `static const unsigned char g_rows_below[] =` | The table `g_rows_below`: Row below each lane, without the gap. It never changes, so it lies in the ROM. Only this file can use it. |
| 53 | `{7, 13, 19, 25, 31, 37, 43};` | The numbers in this line are for lane 0: `7`, lane 1: `13`, lane 2: `19`, lane 3: `25`, lane 4: `31`, lane 5: `37`, lane 6: `43`. |
| 55 | `static const unsigned char g_column_bits[] = {1, 2, 4, 0, 0, 0, 0, 0};` | The table `g_column_bits`: Bit of each column in a lane. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for column 0: `1`, column 1: `2`, column 2: `4`, column 3: `0`, column 4: `0`, column 5: `0`, column 6: `0`, column 7: `0`. |
| 57 | `static const unsigned char g_points[] =` | The table `g_points`: Points for an enemy of each lane. It never changes, so it lies in the ROM. Only this file can use it. |
| 58 | `{0, 0x30, 0x30, 0x20, 0x20, 0x10, 0x10};` | The numbers in this line are for lane 0: `0`, lane 1: `0x30`, lane 2: `0x30`, lane 3: `0x20`, lane 4: `0x20`, lane 5: `0x10`, lane 6: `0x10`. |
| 63 | `static void FindEnd(void) {` | The function `FindEnd` begins here. Finds the lowest lane with an enemy. |
| 64 | `g_lane_end = SWARM_LANES + 1;` | Puts `SWARM_LANES + 1` into `g_lane_end`. `g_lane_end`: First lane at the bottom that is empty, 1 to LANE_COUNT. `SWARM_LANES` is `6`: Lanes of the swarm. |
| 65 | `while (g_lane_end != 1 && !g_lanes[g_lane_end - 1])` | Repeats the next part while `g_lane_end != 1 && !g_lanes[g_lane_end - 1]` is true, so not 0. `g_lane_end`: First lane at the bottom that is empty, 1 to LANE_COUNT. `g_lanes`: Things in each lane, one bit for each column. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 66 | `--g_lane_end;` | Takes 1 away from `g_lane_end`. `g_lane_end`: First lane at the bottom that is empty, 1 to LANE_COUNT. |
| 67 | `}` | The end of the function `FindEnd`. |
| 69 | `void SwarmInit(void) {` | The function `SwarmInit` begins here. Brings a new swarm. |
| 70 | `for (g_lane = 1; g_lane != LANE_COUNT; ++g_lane)` | A loop. It begins with `g_lane = 1`. It goes on while `g_lane != LANE_COUNT` is true, and does `++g_lane` after each round. `g_lane`: Lane that a function works with. `LANE_COUNT` is `7`: Lanes with flying things. `!=` asks if both sides are different. |
| 71 | `g_lanes[g_lane] = LANE_ALL;` | Puts `LANE_ALL` into `g_lanes[g_lane]`. `g_lanes`: Things in each lane, one bit for each column. `g_lane`: Lane that a function works with. `LANE_ALL` is `7`: A lane with all three enemies. |
| 72 | `g_swarm_count = SWARM_LANES * 3;` | Puts `SWARM_LANES * 3` into `g_swarm_count`. `g_swarm_count`: Enemies that are left. `SWARM_LANES` is `6`: Lanes of the swarm. |
| 73 | `g_swarm_x = 40;` | Puts `40` into `g_swarm_x`. `g_swarm_x`: Left edge of the first column of the swarm. |
| 74 | `g_swarm_move = STEP_X;` | Puts `STEP_X` into `g_swarm_move`. `g_swarm_move`: Pixels to add in each step. `STEP_X` is `2`: Pixels that the swarm moves in one step. |
| 75 | `g_sky_gap = GAP_START;` | Puts `GAP_START` into `g_sky_gap`. `g_sky_gap`: Empty rows between lane 0 and lane 1. `GAP_START` is `2`: Empty rows above a new swarm. |
| 76 | `FindEnd();` | Calls the function `FindEnd`: Finds the lowest lane with an enemy. After that, the program goes on here. |
| 77 | `}` | The end of the function `SwarmInit`. |
| 83 | `static unsigned char FindColumns(void) {` | The function `FindColumns` begins here. Finds the columns that still have an enemy. It gives back: One bit for each column. |
| 84 | `return g_lanes[1] \| g_lanes[2] \| g_lanes[3] \| g_lanes[4] \|` | Leaves the function and gives back `g_lanes[1] \| g_lanes[2] \| g_lanes[3] \| g_lanes[4] \| g_lanes[5] \| g_lanes[6]`. `g_lanes`: Things in each lane, one bit for each column. `\|` puts the bits of both sides together. |
| 85 | `g_lanes[5] \| g_lanes[6];` | This belongs to the line above. `g_lanes`: Things in each lane, one bit for each column. |
| 86 | `}` | The end of the function `FindColumns`. |
| 92 | `static unsigned char IsAtEdge(void) {` | The function `IsAtEdge` begins here. Checks if the next step would leave the screen. It gives back: 1 if the swarm has to turn around, else 0. |
| 93 | `g_row = g_swarm_x;` | Puts `g_swarm_x` into `g_row`. `g_row`: Row that a function works with. `g_swarm_x`: Left edge of the first column of the swarm. |
| 94 | `if (g_swarm_move == STEP_X) {` | Is `g_swarm_move == STEP_X` true? Then the next part runs. `g_swarm_move`: Pixels to add in each step. `STEP_X` is `2`: Pixels that the swarm moves in one step. `==` asks if both sides are the same. |
| 95 | `g_row += g_ends[FindColumns()];` | Adds `g_ends[FindColumns()]` to `g_row`. `g_row`: Row that a function works with. `g_ends`: Way from the first column to the last enemy. `FindColumns`: Finds the columns that still have an enemy. |
| 96 | `return g_row >= EDGE_RIGHT;` | Leaves the function and gives back `g_row >= EDGE_RIGHT`. `g_row`: Row that a function works with. `EDGE_RIGHT` is `146`: Farthest right for the left edge of an enemy. `>=` means: bigger, or the same. |
| 97 | `}` | The end of this part. |
| 98 | `g_row += g_lane_shifts[FindColumns()];` | Adds `g_lane_shifts[FindColumns()]` to `g_row`. `g_row`: Row that a function works with. `g_lane_shifts`: Way from the first column to the first enemy of a lane. `FindColumns`: Finds the columns that still have an enemy. |
| 99 | `return g_row < EDGE_LEFT;` | Leaves the function and gives back `g_row < EDGE_LEFT`. `g_row`: Row that a function works with. `EDGE_LEFT` is `6`: Farthest left and right for the edge of an enemy. |
| 100 | `}` | The end of the function `IsAtEdge`. |
| 107 | `static void SetWait(void) {` | The function `SetWait` begins here. Works out how long the swarm waits. |
| 108 | `g_swarm_wait = (g_swarm_count + 7) >> 1;` | Puts `(g_swarm_count + 7) >> 1` into `g_swarm_wait`. `g_swarm_wait`: Frames until the next step. `g_swarm_count`: Enemies that are left. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 109 | `}` | The end of the function `SetWait`. |
| 114 | `static void Step(void) {` | The function `Step` begins here. Moves the swarm to the side, or down at the edge. |
| 115 | `if (IsAtEdge()) {` | Is `IsAtEdge()` true? Then the next part runs. `IsAtEdge`: Checks if the next step would leave the screen. |
| 116 | `g_swarm_move = 0 - g_swarm_move;` | Puts `0 - g_swarm_move` into `g_swarm_move`. `g_swarm_move`: Pixels to add in each step. |
| 117 | `g_sky_gap += STEP_DOWN;` | Adds `STEP_DOWN` to `g_sky_gap`. `g_sky_gap`: Empty rows between lane 0 and lane 1. `STEP_DOWN` is `3`: Rows that the swarm comes down at the side. |
| 118 | `return;` | Leaves the function now. |
| 119 | `}` | The end of this part. |
| 120 | `g_swarm_x += g_swarm_move;` | Adds `g_swarm_move` to `g_swarm_x`. `g_swarm_x`: Left edge of the first column of the swarm. `g_swarm_move`: Pixels to add in each step. |
| 121 | `}` | The end of the function `Step`. |
| 123 | `void SwarmUpdate(void) {` | The function `SwarmUpdate` begins here. Moves the swarm when it is time. |
| 124 | `if (g_swarm_wait) {` | Is `g_swarm_wait` true? Then the next part runs. `g_swarm_wait`: Frames until the next step. |
| 125 | `--g_swarm_wait;` | Takes 1 away from `g_swarm_wait`. `g_swarm_wait`: Frames until the next step. |
| 126 | `return;` | Leaves the function now. |
| 127 | `}` | The end of this part. |
| 128 | `SetWait();` | Calls the function `SetWait`: Works out how long the swarm waits. After that, the program goes on here. |
| 129 | `g_wings += WINGS;` | Adds `WINGS` to `g_wings`. `g_wings`: Goes up by 8 in each step. `WINGS` is `8`: The value of g_wings that is added in each step. |
| 130 | `SoundStep(g_wings >> 3);` | Calls the function `SoundStep`: Plays one of the four steps of the swarm. It gets `g_wings >> 3`. After that, the program goes on here. `g_wings`: Goes up by 8 in each step. `>> 3` moves all bits 3 to the right. That divides by 8. |
| 131 | `Step();` | Calls the function `Step`: Moves the swarm to the side, or down at the edge. After that, the program goes on here. |
| 132 | `}` | The end of the function `SwarmUpdate`. |
| 140 | `static void FindLane(void) {` | The function `FindLane` begins here. Finds the lane of the shot and puts it into g_lane. |
| 141 | `g_lane = 1;` | Puts `1` into `g_lane`. `g_lane`: Lane that a function works with. |
| 142 | `g_row = g_shot_y - g_sky_gap - LANE_ROWS - 1;` | Puts `g_shot_y - g_sky_gap - LANE_ROWS - 1` into `g_row`. `g_row`: Row that a function works with. `g_shot_y`: Top row of the shot of the ship. `g_sky_gap`: Empty rows between lane 0 and lane 1. `LANE_ROWS` is `6`: Rows in one lane. |
| 143 | `while (g_row >= LANE_ROWS && g_lane != SWARM_LANES) {` | Repeats the next part while `g_row >= LANE_ROWS && g_lane != SWARM_LANES` is true, so not 0. `g_row`: Row that a function works with. `LANE_ROWS` is `6`: Rows in one lane. `g_lane`: Lane that a function works with. `SWARM_LANES` is `6`: Lanes of the swarm. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `>=` means: bigger, or the same. |
| 144 | `g_row -= LANE_ROWS;` | Takes `LANE_ROWS` away from `g_row`. `g_row`: Row that a function works with. `LANE_ROWS` is `6`: Rows in one lane. |
| 145 | `++g_lane;` | Adds 1 to `g_lane`. `g_lane`: Lane that a function works with. |
| 146 | `}` | The end of the loop, back to its beginning. |
| 147 | `}` | The end of the function `FindLane`. |
| 153 | `static unsigned char FindEnemy(void) {` | The function `FindEnemy` begins here. Finds the enemy in the column of the shot. It gives back: The bit of the enemy. |
| 154 | `g_row = g_shot_x - g_swarm_x + COLUMN_ROOM;` | Puts `g_shot_x - g_swarm_x + COLUMN_ROOM` into `g_row`. `g_row`: Row that a function works with. `g_shot_x`: Column of the shot of the ship. `g_swarm_x`: Left edge of the first column of the swarm. `COLUMN_ROOM` is `8`: Pixels to the left of an enemy that still belong to it. |
| 155 | `return g_column_bits[g_row >> COLUMN_SHIFT];` | Leaves the function and gives back `g_column_bits[g_row >> COLUMN_SHIFT]`. `g_column_bits`: Bit of each column in a lane. `g_row`: Row that a function works with. `COLUMN_SHIFT` is `5`: Pixels from one enemy to the next, as a power of two. |
| 156 | `}` | The end of the function `FindEnemy`. |
| 162 | `static void __fastcall__ TakeEnemy(unsigned char enemy) {` | The function `TakeEnemy` begins here. Takes one enemy out of the lane g_lane. It gets the number `enemy`: Bit of the enemy. |
| 163 | `g_lanes[g_lane] ^= enemy;` | Switches those bits of `g_lanes[g_lane]` that are 1 in `enemy`. `g_lanes`: Things in each lane, one bit for each column. `g_lane`: Lane that a function works with. |
| 164 | `--g_swarm_count;` | Takes 1 away from `g_swarm_count`. `g_swarm_count`: Enemies that are left. |
| 165 | `ScoreAdd(g_points[g_lane]);` | Calls the function `ScoreAdd`: Adds points. It gets `g_points[g_lane]`. After that, the program goes on here. `g_points`: Points for an enemy of each lane. `g_lane`: Lane that a function works with. |
| 166 | `SoundPlay(SOUND_HIT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_HIT`. After that, the program goes on here. `SOUND_HIT` is `1`: An enemy breaks. |
| 167 | `ShipBurst();` | Calls the function `ShipBurst`: Ends the shot with a small burst. After that, the program goes on here. |
| 168 | `FindEnd();` | Calls the function `FindEnd`: Finds the lowest lane with an enemy. After that, the program goes on here. |
| 169 | `}` | The end of the function `TakeEnemy`. |
| 171 | `void SwarmHit(void) {` | The function `SwarmHit` begins here. Removes the enemy that the shot touches. |
| 172 | `unsigned char enemy = FindEnemy();` | Makes a small variable `enemy` for this function only, and puts `FindEnemy()` into it. `FindEnemy`: Finds the enemy in the column of the shot. |
| 173 | `FindLane();` | Calls the function `FindLane`: Finds the lane of the shot and puts it into g_lane. After that, the program goes on here. |
| 174 | `if (g_lanes[g_lane] & enemy)` | Is `g_lanes[g_lane] & enemy` true? Then the next part runs. `g_lanes`: Things in each lane, one bit for each column. `g_lane`: Lane that a function works with. `&` keeps only the bits that are 1 on both sides. |
| 175 | `TakeEnemy(enemy);` | Calls the function `TakeEnemy`: Takes one enemy out of the lane g_lane. It gets `enemy`. After that, the program goes on here. |
| 176 | `}` | The end of the function `SwarmHit`. |
| 178 | `unsigned char SwarmHasLanded(void) {` | The function `SwarmHasLanded` begins here. Checks if the swarm has reached the ground. It gives back: 1 if it has landed, else 0. |
| 179 | `g_row = g_sky_gap + g_rows_below[g_lane_end - 1];` | Puts `g_sky_gap + g_rows_below[g_lane_end - 1]` into `g_row`. `g_row`: Row that a function works with. `g_sky_gap`: Empty rows between lane 0 and lane 1. `g_rows_below`: Row below each lane, without the gap. `g_lane_end`: First lane at the bottom that is empty, 1 to LANE_COUNT. |
| 180 | `return g_row > SHIP_Y - STEP_DOWN;` | Leaves the function and gives back `g_row > SHIP_Y - STEP_DOWN`. `g_row`: Row that a function works with. `SHIP_Y` is `80`: Top row of the ship, SHIP_Y in kernel.s. `STEP_DOWN` is `3`: Rows that the swarm comes down at the side. |
| 181 | `}` | The end of the function `SwarmHasLanded`. |

#### File: [`swarm.h`](0x0031_hits/swarm.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SWARM_H
#define SWARM_H

/** Lanes of the swarm. */
#define SWARM_LANES 6

/** Enemies that are left. */
extern unsigned char g_swarm_count;

/**
 * @brief Brings a new swarm.
 */
void SwarmInit(void);

/**
 * @brief Moves the swarm when it is time.
 */
void SwarmUpdate(void);

/**
 * @brief Removes the enemy that the shot touches.
 */
void SwarmHit(void);

/**
 * @brief Checks if the swarm has reached the ground.
 * @return 1 if it has landed, else 0.
 */
unsigned char SwarmHasLanded(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SWARM_H` | Reads the rest of the file only if `SWARM_H` is not known yet. So nothing is read twice. |
| 8 | `#define SWARM_H` | Remembers that this file was read. From now on, `SWARM_H` is known. |
| 11 | `#define SWARM_LANES 6` | From now on, `SWARM_LANES` means `6`. Lanes of the swarm. It needs no memory. |
| 14 | `extern unsigned char g_swarm_count;` | The variable `g_swarm_count`: Enemies that are left. It is made in another file. This line only says that it exists. |
| 19 | `void SwarmInit(void);` | Says that there is a function `SwarmInit`. Its code is in another file. Brings a new swarm. |
| 24 | `void SwarmUpdate(void);` | Says that there is a function `SwarmUpdate`. Its code is in another file. Moves the swarm when it is time. |
| 29 | `void SwarmHit(void);` | Says that there is a function `SwarmHit`. Its code is in another file. Removes the enemy that the shot touches. |
| 35 | `unsigned char SwarmHasLanded(void);` | Says that there is a function `SwarmHasLanded`. Its code is in another file. Checks if the swarm has reached the ground. It gives back: 1 if it has landed, else 0. |
| 37 | `#endif` | The end of `#ifndef`. |

#### File: [`art.c`](0x0031_hits/art.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "art.h"

/** All pictures, eight lines each, the top line first. */
const unsigned char g_art[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x3C, 0x00,
    0x00, 0x18, 0x3C, 0x7E, 0xB6, 0xFF, 0x3C, 0x00,
    0x42, 0x24, 0x99, 0xBD, 0xFF, 0x7E, 0x3C, 0x24,
    0x81, 0x42, 0x18, 0x3C, 0x7E, 0xFF, 0xBD, 0xA5,
    0x24, 0x7E, 0xDB, 0xFF, 0x7E, 0x24, 0x42, 0x81,
    0x24, 0x7E, 0xDB, 0xFF, 0x7E, 0x5A, 0x81, 0x42,
    0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x5A, 0x24, 0x42,
    0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x5A, 0x81, 0x24,
    0x10, 0x10, 0x38, 0x38, 0x7C, 0xFE, 0xFE, 0x82,
    0x00, 0x44, 0x10, 0x28, 0x92, 0x54, 0xBA, 0xFE,
    0x82, 0x10, 0x44, 0x00, 0x92, 0x00, 0x28, 0x92};
/** Color of each lane: saucer, moths, beetles, squids. */
const unsigned char g_lane_colors[] =
    {0x46, 0x5A, 0x5A, 0x2A, 0x2A, 0xCA, 0xCA};
/** First line of the picture of each lane. */
const unsigned char g_lane_arts[] = {
    ART_SAUCER, ART_MOTH, ART_MOTH, ART_BEETLE,
    ART_BEETLE, ART_SQUID, ART_SQUID};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `const unsigned char g_art[] = {` | The table `g_art`: All pictures, eight lines each, the top line first. It never changes, so it lies in the ROM. |
| 11 | `0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,` | This line has rows 0 to 7 of nothing. |
| 12 | `0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,` | This line has rows 0 to 7 of nothing. |
| 13 | `0x00, 0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x3C, 0x00,` | This line has rows 0 to 7 of the saucer. |
| 14 | `0x00, 0x18, 0x3C, 0x7E, 0xB6, 0xFF, 0x3C, 0x00,` | This line has rows 0 to 7 of the saucer, second picture. |
| 15 | `0x42, 0x24, 0x99, 0xBD, 0xFF, 0x7E, 0x3C, 0x24,` | This line has rows 0 to 7 of the moth. |
| 16 | `0x81, 0x42, 0x18, 0x3C, 0x7E, 0xFF, 0xBD, 0xA5,` | This line has rows 0 to 7 of the moth, second picture. |
| 17 | `0x24, 0x7E, 0xDB, 0xFF, 0x7E, 0x24, 0x42, 0x81,` | This line has rows 0 to 7 of the beetle. |
| 18 | `0x24, 0x7E, 0xDB, 0xFF, 0x7E, 0x5A, 0x81, 0x42,` | This line has rows 0 to 7 of the beetle, second picture. |
| 19 | `0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x5A, 0x24, 0x42,` | This line has rows 0 to 7 of the squid. |
| 20 | `0x18, 0x3C, 0x7E, 0xDB, 0xFF, 0x5A, 0x81, 0x24,` | This line has rows 0 to 7 of the squid, second picture. |
| 21 | `0x10, 0x10, 0x38, 0x38, 0x7C, 0xFE, 0xFE, 0x82,` | This line has rows 0 to 7 of the ship. |
| 22 | `0x00, 0x44, 0x10, 0x28, 0x92, 0x54, 0xBA, 0xFE,` | This line has rows 0 to 7 of the broken ship. |
| 23 | `0x82, 0x10, 0x44, 0x00, 0x92, 0x00, 0x28, 0x92};` | This line has rows 0 to 7 of the broken ship, second picture. |
| 25 | `const unsigned char g_lane_colors[] =` | The table `g_lane_colors`: Color of each lane: saucer, moths, beetles, squids. It never changes, so it lies in the ROM. |
| 26 | `{0x46, 0x5A, 0x5A, 0x2A, 0x2A, 0xCA, 0xCA};` | The numbers in this line are for lane 0: `0x46`, lane 1: `0x5A`, lane 2: `0x5A`, lane 3: `0x2A`, lane 4: `0x2A`, lane 5: `0xCA`, lane 6: `0xCA`. |
| 28 | `const unsigned char g_lane_arts[] = {` | The table `g_lane_arts`: First line of the picture of each lane. It never changes, so it lies in the ROM. |
| 29 | `ART_SAUCER, ART_MOTH, ART_MOTH, ART_BEETLE,` | The numbers in this line are for lane 0: `ART_SAUCER` (16), lane 1: `ART_MOTH` (32), lane 2: `ART_MOTH` (32), lane 3: `ART_BEETLE` (48). |
| 30 | `ART_BEETLE, ART_SQUID, ART_SQUID};` | The numbers in this line are for lane 4: `ART_BEETLE` (48), lane 5: `ART_SQUID` (64), lane 6: `ART_SQUID` (64). |

#### File: [`art.h`](0x0031_hits/art.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ART_H
#define ART_H

/** An empty picture. */
#define ART_EMPTY 0
/** The saucer. Its second picture blinks. */
#define ART_SAUCER 16
/** The moth of the top lanes. */
#define ART_MOTH 32
/** The beetle of the middle lanes. */
#define ART_BEETLE 48
/** The squid of the bottom lanes. */
#define ART_SQUID 64
/** The ship. */
#define ART_SHIP 80
/** The ship breaks, first and second picture. */
#define ART_BROKEN 88

/** All pictures, eight lines each. */
extern const unsigned char g_art[];
/** Color of each lane. */
extern const unsigned char g_lane_colors[];
/** First line of the picture of each lane. */
extern const unsigned char g_lane_arts[];

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ART_H` | Reads the rest of the file only if `ART_H` is not known yet. So nothing is read twice. |
| 8 | `#define ART_H` | Remembers that this file was read. From now on, `ART_H` is known. |
| 11 | `#define ART_EMPTY 0` | From now on, `ART_EMPTY` means `0`. An empty picture. It needs no memory. |
| 13 | `#define ART_SAUCER 16` | From now on, `ART_SAUCER` means `16`. The saucer. It needs no memory. |
| 15 | `#define ART_MOTH 32` | From now on, `ART_MOTH` means `32`. The moth of the top lanes. It needs no memory. |
| 17 | `#define ART_BEETLE 48` | From now on, `ART_BEETLE` means `48`. The beetle of the middle lanes. It needs no memory. |
| 19 | `#define ART_SQUID 64` | From now on, `ART_SQUID` means `64`. The squid of the bottom lanes. It needs no memory. |
| 21 | `#define ART_SHIP 80` | From now on, `ART_SHIP` means `80`. The ship. It needs no memory. |
| 23 | `#define ART_BROKEN 88` | From now on, `ART_BROKEN` means `88`. The ship breaks, first and second picture. It needs no memory. |
| 26 | `extern const unsigned char g_art[];` | The table `g_art`: All pictures, eight lines each. It is made in another file. This line only says that it exists. |
| 28 | `extern const unsigned char g_lane_colors[];` | The table `g_lane_colors`: Color of each lane. It is made in another file. This line only says that it exists. |
| 30 | `extern const unsigned char g_lane_arts[];` | The table `g_lane_arts`: First line of the picture of each lane. It is made in another file. This line only says that it exists. |
| 32 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x0031_hits/banner.h)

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

#### File: [`banner.s`](0x0031_hits/banner.s)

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

#### File: [`decimal.h`](0x0031_hits/decimal.h)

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

#### File: [`decimal.s`](0x0031_hits/decimal.s)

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

#### File: [`font.s`](0x0031_hits/font.s)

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
  .byte     $82, $FE, $FE, $7C, $38, $38, $10, $00              ; ship
  .byte     $3C, $66, $06, $06, $3C, $60, $66, $3C              ; S
  .byte     $66, $66, $6C, $78, $70, $78, $6C, $66              ; K
  .byte     $18, $18, $18, $18, $3C, $66, $66, $66              ; Y
  .byte     $63, $77, $7F, $6B, $63, $63, $63, $63              ; W
  .byte     $66, $66, $66, $7E, $66, $66, $3C, $18              ; A
  .byte     $66, $66, $6C, $78, $7C, $66, $66, $7C              ; R
  .byte     $63, $63, $63, $63, $6B, $7F, $77, $63              ; M
  .byte     $3C, $66, $66, $6E, $60, $60, $66, $3C              ; G
  .byte     $7E, $60, $60, $60, $7C, $60, $60, $7E              ; E
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; O
  .byte     $18, $3C, $3C, $66, $66, $66, $66, $66              ; V
  .byte     $60, $60, $60, $60, $7C, $60, $60, $7E              ; F
  .byte     $3C, $18, $18, $18, $18, $18, $18, $3C              ; I
  .byte     $66, $66, $66, $66, $7E, $66, $66, $66              ; H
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
| 36 | `.byte $82, $FE, $FE, $7C, $38, $38, $10, $00` | These numbers go straight into the ROM: `$82, $FE, $FE, $7C, $38, $38, $10, $00`. This is the picture of the sign: ship. The bottom row comes first. |
| 37 | `.byte $3C, $66, $06, $06, $3C, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $3C, $60, $66, $3C`. This is the picture of the sign: S. The bottom row comes first. |
| 38 | `.byte $66, $66, $6C, $78, $70, $78, $6C, $66` | These numbers go straight into the ROM: `$66, $66, $6C, $78, $70, $78, $6C, $66`. This is the picture of the sign: K. The bottom row comes first. |
| 39 | `.byte $18, $18, $18, $18, $3C, $66, $66, $66` | These numbers go straight into the ROM: `$18, $18, $18, $18, $3C, $66, $66, $66`. This is the picture of the sign: Y. The bottom row comes first. |
| 40 | `.byte $63, $77, $7F, $6B, $63, $63, $63, $63` | These numbers go straight into the ROM: `$63, $77, $7F, $6B, $63, $63, $63, $63`. This is the picture of the sign: W. The bottom row comes first. |
| 41 | `.byte $66, $66, $66, $7E, $66, $66, $3C, $18` | These numbers go straight into the ROM: `$66, $66, $66, $7E, $66, $66, $3C, $18`. This is the picture of the sign: A. The bottom row comes first. |
| 42 | `.byte $66, $66, $6C, $78, $7C, $66, $66, $7C` | These numbers go straight into the ROM: `$66, $66, $6C, $78, $7C, $66, $66, $7C`. This is the picture of the sign: R. The bottom row comes first. |
| 43 | `.byte $63, $63, $63, $63, $6B, $7F, $77, $63` | These numbers go straight into the ROM: `$63, $63, $63, $63, $6B, $7F, $77, $63`. This is the picture of the sign: M. The bottom row comes first. |
| 44 | `.byte $3C, $66, $66, $6E, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $6E, $60, $60, $66, $3C`. This is the picture of the sign: G. The bottom row comes first. |
| 45 | `.byte $7E, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: E. The bottom row comes first. |
| 46 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: O. The bottom row comes first. |
| 47 | `.byte $18, $3C, $3C, $66, $66, $66, $66, $66` | These numbers go straight into the ROM: `$18, $3C, $3C, $66, $66, $66, $66, $66`. This is the picture of the sign: V. The bottom row comes first. |
| 48 | `.byte $60, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$60, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: F. The bottom row comes first. |
| 49 | `.byte $3C, $18, $18, $18, $18, $18, $18, $3C` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $18, $3C`. This is the picture of the sign: I. The bottom row comes first. |
| 50 | `.byte $66, $66, $66, $66, $7E, $66, $66, $66` | These numbers go straight into the ROM: `$66, $66, $66, $66, $7E, $66, $66, $66`. This is the picture of the sign: H. The bottom row comes first. |
| 51 | `.assert <_g_font = 0, lderror, "font is not on a page"` | Stops the build if the table does not begin on a page. Else the text would be drawn too slowly. |

#### File: [`frame.c`](0x0031_hits/frame.c)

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

#### File: [`frame.h`](0x0031_hits/frame.h)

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

#### File: [`random.c`](0x0031_hits/random.c)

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

#### File: [`random.h`](0x0031_hits/random.h)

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

#### File: [`score.c`](0x0031_hits/score.c)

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
/** Number of the wave, two digits. */
unsigned char g_wave;

void ScoreInit(void) {
    g_score[0] = 0;
    g_score[1] = 0;
    g_wave = 0;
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
| 20 | `unsigned char g_wave;` | The variable `g_wave`: Number of the wave, two digits. It lies in the RAM. |
| 22 | `void ScoreInit(void) {` | The function `ScoreInit` begins here. Sets the score to 0 and fills up the lives. |
| 23 | `g_score[0] = 0;` | Puts `0` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 24 | `g_score[1] = 0;` | Puts `0` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. |
| 25 | `g_wave = 0;` | Puts `0` into `g_wave`. `g_wave`: Number of the wave, two digits. |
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

#### File: [`score.h`](0x0031_hits/score.h)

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
/** Number of the wave, two digits. */
extern unsigned char g_wave;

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
| 20 | `extern unsigned char g_wave;` | The variable `g_wave`: Number of the wave, two digits. It is made in another file. This line only says that it exists. |
| 25 | `void ScoreInit(void);` | Says that there is a function `ScoreInit`. Its code is in another file. Sets the score to 0 and fills up the lives. |
| 31 | `void __fastcall__ ScoreAdd(unsigned char points);` | Says that there is a function `ScoreAdd`. Its code is in another file. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 36 | `void ScoreKeep(void);` | Says that there is a function `ScoreKeep`. Its code is in another file. Keeps the score if it is the best one. |
| 38 | `#endif` | The end of `#ifndef`. |

#### File: [`screen.c`](0x0031_hits/screen.c)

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
#define COLOR_FIRST 0x9C
/** Color of the second word. */
#define COLOR_SECOND 0x2A
/** Color of all other text. */
#define COLOR_TEXT 0x0E

/** Number of the screen. */
static unsigned char g_screen;
/** Frames until the button works. */
unsigned char g_ready;

/** First word of each screen. */
static const unsigned char g_firsts[] = {TEXT_SKY, TEXT_GAME};
/** Second word of each screen. */
static const unsigned char g_seconds[] = {TEXT_SWARM, TEXT_OVER};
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
| 25 | `#define COLOR_FIRST 0x9C` | From now on, `COLOR_FIRST` means `0x9C`. Color of the first word. It needs no memory. |
| 27 | `#define COLOR_SECOND 0x2A` | From now on, `COLOR_SECOND` means `0x2A`. Color of the second word. It needs no memory. |
| 29 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of all other text. It needs no memory. |
| 32 | `static unsigned char g_screen;` | The variable `g_screen`: Number of the screen. It lies in the RAM. Only this file can use it. |
| 34 | `unsigned char g_ready;` | The variable `g_ready`: Frames until the button works. It lies in the RAM. |
| 37 | `static const unsigned char g_firsts[] = {TEXT_SKY, TEXT_GAME};` | The table `g_firsts`: First word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_SKY` (6), the end of a game: `TEXT_GAME` (24). |
| 39 | `static const unsigned char g_seconds[] = {TEXT_SWARM, TEXT_OVER};` | The table `g_seconds`: Second word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_SWARM` (12), the end of a game: `TEXT_OVER` (30). |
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
| 65 | `Color(COLOR_FIRST);` | Calls the function `Color`: Colors the text. It gets `COLOR_FIRST`. After that, the program goes on here. `COLOR_FIRST` is `0x9C`: Color of the first word. |
| 66 | `TextWord(g_firsts[g_screen]);` | Calls the function `TextWord`: Puts a word into the banner. It gets `g_firsts[g_screen]`. After that, the program goes on here. `g_firsts`: First word of each screen. `g_screen`: Number of the screen. |
| 67 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 68 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 69 | `Color(COLOR_SECOND);` | Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x2A`: Color of the second word. |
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

#### File: [`screen.h`](0x0031_hits/screen.h)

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

#### File: [`sound.c`](0x0031_hits/sound.c)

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
/** Sound type of a deep tone. */
#define TONE_DEEP 6
/** Loudest volume. */
#define VOLUME_MAX 15
/** Loudness of the songs and of the steps. */
#define VOLUME_SONG 8
/** Frames in the shortest note. */
#define BEAT 7
/** Frames of one step of the swarm. */
#define STEP_LENGTH 5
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
/** Frames until the next note, or the step ends. */
static unsigned char g_note_left;

/** Type of each sound: tone, buzz or noise. */
static const unsigned char g_types[] = {8, 8, 4, 8, 12, 4};
/** First pitch of each sound. */
static const unsigned char g_pitches[] = {3, 10, 4, 12, 20, 24};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] = {1, 1, 1, 0, 255, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] = {12, 14, 28, 60, 18, 22};
/** Pitches of the four steps of the swarm. */
static const unsigned char g_steps[] = {24, 26, 28, 30};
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

void __fastcall__ SoundStep(unsigned char step) {
    TIA.audc1 = TONE_DEEP;
    TIA.audf1 = g_steps[step & 3];
    TIA.audv1 = VOLUME_SONG;
    g_note_left = STEP_LENGTH;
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
| 13 | `#define TONE_DEEP 6` | From now on, `TONE_DEEP` means `6`. Sound type of a deep tone. It needs no memory. |
| 15 | `#define VOLUME_MAX 15` | From now on, `VOLUME_MAX` means `15`. Loudest volume. It needs no memory. |
| 17 | `#define VOLUME_SONG 8` | From now on, `VOLUME_SONG` means `8`. Loudness of the songs and of the steps. It needs no memory. |
| 19 | `#define BEAT 7` | From now on, `BEAT` means `7`. Frames in the shortest note. It needs no memory. |
| 21 | `#define STEP_LENGTH 5` | From now on, `STEP_LENGTH` means `5`. Frames of one step of the swarm. It needs no memory. |
| 23 | `#define PAUSE 32` | From now on, `PAUSE` means `32`. A note without a tone. It needs no memory. |
| 25 | `#define SONG_END 255` | From now on, `SONG_END` means `255`. The end of a song. It needs no memory. |
| 28 | `static unsigned char g_left;` | The variable `g_left`: Frames until the sound ends. It lies in the RAM. Only this file can use it. |
| 30 | `static unsigned char g_pitch;` | The variable `g_pitch`: Pitch of the sound. It lies in the RAM. Only this file can use it. |
| 32 | `static unsigned char g_slide;` | The variable `g_slide`: Added to the pitch every frame. It lies in the RAM. Only this file can use it. |
| 34 | `static unsigned char g_note;` | The variable `g_note`: Next note of the song. It lies in the RAM. Only this file can use it. |
| 36 | `static unsigned char g_note_left;` | The variable `g_note_left`: Frames until the next note, or the step ends. It lies in the RAM. Only this file can use it. |
| 39 | `static const unsigned char g_types[] = {8, 8, 4, 8, 12, 4};` | The table `g_types`: Type of each sound: tone, buzz or noise. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for shot of the ship: `8`, an enemy breaks: `8`, the saucer breaks: `4`, the ship breaks: `8`, one more life: `12`, a new wave comes: `4`. |
| 41 | `static const unsigned char g_pitches[] = {3, 10, 4, 12, 20, 24};` | The table `g_pitches`: First pitch of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for shot of the ship: `3`, an enemy breaks: `10`, the saucer breaks: `4`, the ship breaks: `12`, one more life: `20`, a new wave comes: `24`. |
| 43 | `static const unsigned char g_slides[] = {1, 1, 1, 0, 255, 255};` | The table `g_slides`: Pitch change of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for shot of the ship: `1`, an enemy breaks: `1`, the saucer breaks: `1`, the ship breaks: `0`, one more life: `255`, a new wave comes: `255`. |
| 45 | `static const unsigned char g_lengths[] = {12, 14, 28, 60, 18, 22};` | The table `g_lengths`: Length of each sound in frames. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for shot of the ship: `12`, an enemy breaks: `14`, the saucer breaks: `28`, the ship breaks: `60`, one more life: `18`, a new wave comes: `22`. |
| 47 | `static const unsigned char g_steps[] = {24, 26, 28, 30};` | The table `g_steps`: Pitches of the four steps of the swarm. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for step 0: `24`, step 1: `26`, step 2: `28`, step 3: `30`. |
| 49 | `static const unsigned char g_notes[] = {` | The table `g_notes`: Pitch of each note: first the title song, then the sad one. It never changes, so it lies in the ROM. Only this file can use it. |
| 50 | `29, 23, 19, 14, PAUSE, 19, 14, PAUSE, 26, 19, 17, 14, PAUSE,` | The numbers in this line are for note 1: `29`, note 2: `23`, note 3: `19`, note 4: `14`, note 5: `PAUSE` (32), note 6: `19`, note 7: `14`, note 8: `PAUSE` (32), note 9: `26`, note 10: `19`, note 11: `17`, note 12: `14`, note 13: `PAUSE` (32). |
| 51 | `17, 19, 14, SONG_END, 14, 17, 19, 23, 26, 29, SONG_END};` | The numbers in this line are for note 14: `17`, note 15: `19`, note 16: `14`, note 17: `SONG_END` (255), note 18: `14`, note 19: `17`, note 20: `19`, note 21: `23`, note 22: `26`, note 23: `29`, note 24: `SONG_END` (255). |
| 53 | `static const unsigned char g_beats[] = {` | The table `g_beats`: Length of each note in beats. It never changes, so it lies in the ROM. Only this file can use it. |
| 54 | `2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2, 6, 0,` | The numbers in this line are for note 1: `2`, note 2: `2`, note 3: `2`, note 4: `3`, note 5: `1`, note 6: `2`, note 7: `4`, note 8: `2`, note 9: `2`, note 10: `2`, note 11: `2`, note 12: `3`, note 13: `1`, note 14: `2`, note 15: `2`, note 16: `6`, note 17: `0`. |
| 55 | `2, 2, 2, 2, 2, 8, 0};` | The numbers in this line are for note 18: `2`, note 19: `2`, note 20: `2`, note 21: `2`, note 22: `2`, note 23: `8`, note 24: `0`. |
| 57 | `void SoundInit(void) {` | The function `SoundInit` begins here. Stops all sound. |
| 58 | `g_left = 0;` | Puts `0` into `g_left`. `g_left`: Frames until the sound ends. |
| 59 | `g_note = SONG_OVER - 1;` | Puts `SONG_OVER - 1` into `g_note`. `g_note`: Next note of the song. `SONG_OVER` is `17`: First note of the sad song. |
| 60 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note, or the step ends. |
| 61 | `}` | The end of the function `SoundInit`. |
| 63 | `void __fastcall__ SoundPlay(unsigned char sound) {` | The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_HIT. |
| 64 | `TIA.audc0 = g_types[sound];` | Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise. |
| 65 | `g_pitch = g_pitches[sound];` | Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound. |
| 66 | `g_slide = g_slides[sound];` | Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound. |
| 67 | `g_left = g_lengths[sound];` | Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames. |
| 68 | `}` | The end of the function `SoundPlay`. |
| 70 | `void __fastcall__ SoundStep(unsigned char step) {` | The function `SoundStep` begins here. Plays one of the four steps of the swarm. It gets the number `step`: Number of the step. |
| 71 | `TIA.audc1 = TONE_DEEP;` | Puts `TONE_DEEP` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_DEEP` is `6`: Sound type of a deep tone. |
| 72 | `TIA.audf1 = g_steps[step & 3];` | Puts `g_steps[step & 3]` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice. `g_steps`: Pitches of the four steps of the swarm. `&` keeps only the bits that are 1 on both sides. |
| 73 | `TIA.audv1 = VOLUME_SONG;` | Puts `VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `VOLUME_SONG` is `8`: Loudness of the songs and of the steps. |
| 74 | `g_note_left = STEP_LENGTH;` | Puts `STEP_LENGTH` into `g_note_left`. `g_note_left`: Frames until the next note, or the step ends. `STEP_LENGTH` is `5`: Frames of one step of the swarm. |
| 75 | `}` | The end of the function `SoundStep`. |
| 77 | `void __fastcall__ SoundSong(unsigned char song) {` | The function `SoundSong` begins here. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 78 | `g_note = song;` | Puts `song` into `g_note`. `g_note`: Next note of the song. |
| 79 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note, or the step ends. |
| 80 | `}` | The end of the function `SoundSong`. |
| 86 | `static void __fastcall__ PlayNote(unsigned char pitch) {` | The function `PlayNote` begins here. Starts one note of the song, or a pause. It gets the number `pitch`: Pitch of the note, or PAUSE. |
| 87 | `TIA.audc1 = TONE_PURE;` | Puts `TONE_PURE` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_PURE` is `4`: Sound type of a pure tone. |
| 88 | `TIA.audf1 = pitch;` | Puts `pitch` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice. |
| 89 | `TIA.audv1 = pitch == PAUSE ? 0 : VOLUME_SONG;` | Puts `pitch == PAUSE ? 0 : VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `PAUSE` is `32`: A note without a tone. `VOLUME_SONG` is `8`: Loudness of the songs and of the steps. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 90 | `g_note_left = g_beats[g_note] * BEAT;` | Puts `g_beats[g_note] * BEAT` into `g_note_left`. `g_note_left`: Frames until the next note, or the step ends. `g_beats`: Length of each note in beats. `g_note`: Next note of the song. `BEAT` is `7`: Frames in the shortest note. |
| 91 | `++g_note;` | Adds 1 to `g_note`. `g_note`: Next note of the song. |
| 92 | `}` | The end of the function `PlayNote`. |
| 97 | `static void NextNote(void) {` | The function `NextNote` begins here. Goes on to the next note, until the song ends. |
| 98 | `TIA.audv1 = 0;` | Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. |
| 99 | `if (g_notes[g_note] != SONG_END)` | Is `g_notes[g_note] != SONG_END` true? Then the next part runs. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. `SONG_END` is `255`: The end of a song. `!=` asks if both sides are different. |
| 100 | `PlayNote(g_notes[g_note]);` | Calls the function `PlayNote`: Starts one note of the song, or a pause. It gets `g_notes[g_note]`. After that, the program goes on here. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. |
| 101 | `}` | The end of the function `NextNote`. |
| 107 | `static void PlaySound(void) {` | The function `PlaySound` begins here. Plays one frame of the sound. |
| 108 | `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;` | Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 109 | `if (!g_left)` | Is `!g_left` true? Then the next part runs. `g_left`: Frames until the sound ends. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 110 | `return;` | Leaves the function now. |
| 111 | `--g_left;` | Takes 1 away from `g_left`. `g_left`: Frames until the sound ends. |
| 112 | `TIA.audf0 = g_pitch;` | Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound. |
| 113 | `g_pitch += g_slide;` | Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame. |
| 114 | `}` | The end of the function `PlaySound`. |
| 116 | `void SoundUpdate(void) {` | The function `SoundUpdate` begins here. Plays one frame of all sounds. |
| 117 | `if (g_note_left)` | Is `g_note_left` true? Then the next part runs. `g_note_left`: Frames until the next note, or the step ends. |
| 118 | `--g_note_left;` | Takes 1 away from `g_note_left`. `g_note_left`: Frames until the next note, or the step ends. |
| 119 | `else` | If not, the next part runs. |
| 120 | `NextNote();` | Calls the function `NextNote`: Goes on to the next note, until the song ends. After that, the program goes on here. |
| 121 | `PlaySound();` | Calls the function `PlaySound`: Plays one frame of the sound. After that, the program goes on here. |
| 122 | `}` | The end of the function `SoundUpdate`. |

#### File: [`sound.h`](0x0031_hits/sound.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SOUND_H
#define SOUND_H

/** Shot of the ship. */
#define SOUND_SHOT 0
/** An enemy breaks. */
#define SOUND_HIT 1
/** The saucer breaks. */
#define SOUND_SAUCER 2
/** The ship breaks. */
#define SOUND_SHIP 3
/** One more life. */
#define SOUND_LIFE 4
/** A new wave comes. */
#define SOUND_WAVE 5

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
 * @param sound Number of the sound, such as SOUND_HIT.
 */
void __fastcall__ SoundPlay(unsigned char sound);

/**
 * @brief Plays one of the four steps of the swarm.
 * @param step Number of the step.
 */
void __fastcall__ SoundStep(unsigned char step);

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
| 11 | `#define SOUND_SHOT 0` | From now on, `SOUND_SHOT` means `0`. Shot of the ship. It needs no memory. |
| 13 | `#define SOUND_HIT 1` | From now on, `SOUND_HIT` means `1`. An enemy breaks. It needs no memory. |
| 15 | `#define SOUND_SAUCER 2` | From now on, `SOUND_SAUCER` means `2`. The saucer breaks. It needs no memory. |
| 17 | `#define SOUND_SHIP 3` | From now on, `SOUND_SHIP` means `3`. The ship breaks. It needs no memory. |
| 19 | `#define SOUND_LIFE 4` | From now on, `SOUND_LIFE` means `4`. One more life. It needs no memory. |
| 21 | `#define SOUND_WAVE 5` | From now on, `SOUND_WAVE` means `5`. A new wave comes. It needs no memory. |
| 24 | `#define SONG_TITLE 0` | From now on, `SONG_TITLE` means `0`. First note of the title song. It needs no memory. |
| 26 | `#define SONG_OVER 17` | From now on, `SONG_OVER` means `17`. First note of the sad song. It needs no memory. |
| 31 | `void SoundInit(void);` | Says that there is a function `SoundInit`. Its code is in another file. Stops all sound. |
| 37 | `void __fastcall__ SoundPlay(unsigned char sound);` | Says that there is a function `SoundPlay`. Its code is in another file. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_HIT. |
| 43 | `void __fastcall__ SoundStep(unsigned char step);` | Says that there is a function `SoundStep`. Its code is in another file. Plays one of the four steps of the swarm. It gets the number `step`: Number of the step. |
| 49 | `void __fastcall__ SoundSong(unsigned char song);` | Says that there is a function `SoundSong`. Its code is in another file. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 54 | `void SoundUpdate(void);` | Says that there is a function `SoundUpdate`. Its code is in another file. Plays one frame of all sounds. |
| 56 | `#endif` | The end of `#ifndef`. |

#### File: [`text.c`](0x0031_hits/text.c)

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
    10, 10, 10, 10, 10, 10,  /* empty */
    10, 12, 13, 14, 10, 10,  /* SKY */
    12, 15, 16, 17, 18, 10,  /* SWARM */
    10, 23, 24, 17, 20, 10,  /* FIRE */
    10, 19, 16, 18, 20, 10,  /* GAME */
    10, 21, 22, 20, 17, 10,  /* OVER */
    15, 16, 22, 20, 10, 10}; /* WAVE */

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
| 18 | `10, 10, 10, 10, 10, 10,  /* empty */` | The numbers in this line are for entry 0: `10`, entry 1: `10`, entry 2: `10`, entry 3: `10`, entry 4: `10`, entry 5: `10`. The comment says what it is: empty. |
| 19 | `10, 12, 13, 14, 10, 10,  /* SKY */` | The numbers in this line are for entry 6: `10`, entry 7: `12`, entry 8: `13`, entry 9: `14`, entry 10: `10`, entry 11: `10`. The comment says what it is: SKY. |
| 20 | `12, 15, 16, 17, 18, 10,  /* SWARM */` | The numbers in this line are for entry 12: `12`, entry 13: `15`, entry 14: `16`, entry 15: `17`, entry 16: `18`, entry 17: `10`. The comment says what it is: SWARM. |
| 21 | `10, 23, 24, 17, 20, 10,  /* FIRE */` | The numbers in this line are for entry 18: `10`, entry 19: `23`, entry 20: `24`, entry 21: `17`, entry 22: `20`, entry 23: `10`. The comment says what it is: FIRE. |
| 22 | `10, 19, 16, 18, 20, 10,  /* GAME */` | The numbers in this line are for entry 24: `10`, entry 25: `19`, entry 26: `16`, entry 27: `18`, entry 28: `20`, entry 29: `10`. The comment says what it is: GAME. |
| 23 | `10, 21, 22, 20, 17, 10,  /* OVER */` | The numbers in this line are for entry 30: `10`, entry 31: `21`, entry 32: `22`, entry 33: `20`, entry 34: `17`, entry 35: `10`. The comment says what it is: OVER. |
| 24 | `15, 16, 22, 20, 10, 10}; /* WAVE */` | The numbers in this line are for entry 36: `15`, entry 37: `16`, entry 38: `22`, entry 39: `20`, entry 40: `10`, entry 41: `10`. The comment says what it is: WAVE. |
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
| 38 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_WAVE. |
| 39 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 40 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 41 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 42 | `++word;` | Adds 1 to `word`. |
| 43 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 44 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x0031_hits/text.h)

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
/** Number of the ship in the font. */
#define LETTER_SHIP 11

/** An empty text. */
#define TEXT_EMPTY 0
/** The word SKY. */
#define TEXT_SKY 6
/** The word SWARM. */
#define TEXT_SWARM 12
/** The word FIRE. */
#define TEXT_FIRE 18
/** The word GAME. */
#define TEXT_GAME 24
/** The word OVER. */
#define TEXT_OVER 30
/** The word WAVE. */
#define TEXT_WAVE 36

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
 *             TEXT_WAVE.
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
| 13 | `#define LETTER_SHIP 11` | From now on, `LETTER_SHIP` means `11`. Number of the ship in the font. It needs no memory. |
| 16 | `#define TEXT_EMPTY 0` | From now on, `TEXT_EMPTY` means `0`. An empty text. It needs no memory. |
| 18 | `#define TEXT_SKY 6` | From now on, `TEXT_SKY` means `6`. The word SKY. It needs no memory. |
| 20 | `#define TEXT_SWARM 12` | From now on, `TEXT_SWARM` means `12`. The word SWARM. It needs no memory. |
| 22 | `#define TEXT_FIRE 18` | From now on, `TEXT_FIRE` means `18`. The word FIRE. It needs no memory. |
| 24 | `#define TEXT_GAME 24` | From now on, `TEXT_GAME` means `24`. The word GAME. It needs no memory. |
| 26 | `#define TEXT_OVER 30` | From now on, `TEXT_OVER` means `30`. The word OVER. It needs no memory. |
| 28 | `#define TEXT_WAVE 36` | From now on, `TEXT_WAVE` means `36`. The word WAVE. It needs no memory. |
| 31 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 37 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 43 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 50 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_WAVE. |
| 52 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**Press the button on the title screen. The game begins.** Type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f304  StartGame
> joy0Fire 1  button is not held any more
> stepWhile pc!=f557  here the steps begin
```

### `ShipInit` in `ship.c`

#### Step 1 of 48, `ship.c` line 31: `g_ship_x = START_X;`

```text
> stepWhile pc!=f55c      frame 62  line 235  cycle 20
F557  lda #$4c
F559  sta g_ship_x
A=4C  X=00  Y=05  SP=FB  PC=F55C
$80  50 F0 B8 F0 C0 F0 88 F0   A0 F0 50 F0 FF 66 00 00   07 07 07 07 07 07 28 00   07 00 02*4C 00 00 00 00
$A0  00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3D 00 00 00 00 00 03   00 00 00 00 C5 00 16 18   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   C6 F8 26 F9 71 F9 DA F2   07 F6 00 F3 97 F3 AC F2
```

- **What:** Puts `START_X` into `g_ship_x`. `g_ship_x`: Left edge of the ship, 0 to 152. `START_X` is `76`: Column of a new ship.
- **RAM:** `g_ship_x` at `$9B` was 0 and is now **76**.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 2 of 48, `ship.c` line 32: `g_ship_art = ART_SHIP;`

```text
> stepWhile pc!=f561      frame 62  line 235  cycle 26
F55C  lda #$50
F55E  sta g_ship_art
A=50  X=00  Y=05  SP=FB  PC=F561
$80  50 F0 B8 F0 C0 F0 88 F0   A0 F0 50 F0 FF 66 00 00   07 07 07 07 07 07 28 00   07 00 02 4C*50 00 00 00
$A0  00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3D 00 00 00 00 00 03   00 00 00 00 C5 00 16 18   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   C6 F8 26 F9 71 F9 DA F2   07 F6 00 F3 97 F3 AC F2
```

- **What:** Puts `ART_SHIP` into `g_ship_art`. `g_ship_art`: First line of the picture of the ship in g_art. `ART_SHIP` is `80`: The ship.
- **RAM:** `g_ship_art` at `$9C` was 0 and is now **80**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 10.

#### Step 3 of 48, `ship.c` line 33: `g_burst = 0;`

```text
> stepWhile pc!=f566      frame 62  line 235  cycle 32
F561  lda #$00
F563  sta g_burst
A=00  X=00  Y=05  SP=FB  PC=F566
$80  50 F0 B8 F0 C0 F0 88 F0   A0 F0 50 F0 FF 66 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 00 00
$A0  00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3D 00 00 00 00 00 03   00 00 00 00 C5 00 16 18   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   C6 F8 26 F9 71 F9 DA F2   07 F6 00 F3 97 F3 AC F2
```

- **What:** Puts `0` into `g_burst`. `g_burst`: Frames until the burst of a shot is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 28.

#### Step 4 of 48, `ship.c` line 34: `g_shot_y = ROW_HIDDEN;`

```text
> stepWhile pc!=f56b      frame 62  line 235  cycle 38
F566  lda #$c8
F568  sta g_shot_y
A=C8  X=00  Y=05  SP=FB  PC=F56B
$80  50 F0 B8 F0 C0 F0 88 F0   A0 F0 50 F0 FF 66 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00*C8 00
$A0  00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3D 00 00 00 00 00 03   00 00 00 00 C5 00 16 18   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   C6 F8 26 F9 71 F9 DA F2   07 F6 00 F3 97 F3 AC F2
```

- **What:** Puts `ROW_HIDDEN` into `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `ROW_HIDDEN` is `200`: Row that hides a shot.
- **RAM:** `g_shot_y` at `$9E` was 0 and is now **200**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 46.

#### Step 5 of 48, `ship.c` line 35: `}`

```text
> stepWhile pc!=f398      frame 62  line 235  cycle 44
F56B  rts
A=C8  X=00  Y=05  SP=FD  PC=F398
$80  50 F0 B8 F0 C0 F0 88 F0   A0 F0 50 F0 FF 66 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  00 00 00 00 00 00 00 F0   00 00 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3D 00 00 00 00 00 03   00 00 00 00 C5 00 16 18   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   C6 F8 26 F9 71 F9 DA F2   07 F6 00 F3 97 F3 AC F2
```

- **What:** The end of the function `ShipInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 64.

### `Play` in `main.c`

The program runs through lines that you know. Type `stepWhile pc!=f354` to go on.

#### Step 6 of 48, `main.c` line 90: `if (g_swarm_count)`

```text
> stepWhile pc!=f359      frame 63  line 228  cycle 39
F354  lda g_swarm_count
F357  beq $f35c
A=12  X=58  Y=57  SP=FB  PC=F359
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2 86 F3 9A F3 AC F2
```

- **What:** Is `g_swarm_count` true? Then the next part runs. `g_swarm_count`: Enemies that are left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 49.

#### Step 7 of 48, `main.c` line 91: `Fly();`

```text
> stepWhile pc!=f341      frame 63  line 228  cycle 42
F359  jmp $f341
A=12  X=58  Y=57  SP=FB  PC=F341
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2 86 F3 9A F3 AC F2
```

- **What:** Calls the function `Fly`: Moves everything that flies. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 58.

### `Fly` in `main.c`

#### Step 8 of 48, `main.c` line 79: `CheckHits();`

```text
> stepWhile pc!=f332      frame 63  line 228  cycle 48
F341  jsr CheckHits
A=12  X=58  Y=57  SP=F9  PC=F332
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2*43 F3 9A F3 AC F2
```

- **What:** Calls the function `CheckHits`: Checks what has touched in the last picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 76.

### `CheckHits` in `main.c`

#### Step 9 of 48, `main.c` line 70: `if ((TIA.cxm0p & SHOT_TOUCHES) && !g_burst)`

```text
> stepWhile pc!=f344      frame 63  line 228  cycle 62
F332  lda cxm0p
F334  and #$80
F336  beq $f33d
F33D  rts
A=00  X=58  Y=57  SP=FB  PC=F344
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2 43 F3 9A F3 AC F2
```

- **What:** Is `(TIA.cxm0p & SHOT_TOUCHES) && !g_burst` true? Then the next part runs. `TIA.cxm0p` remembers what the shot of the first sprite has touched. `SHOT_TOUCHES` is `0x80`: Bit of CXM0P: the shot touches an enemy. `g_burst`: Frames until the burst of a shot is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 118.

#### Step 10 of 48, `main.c` line 80: `ShipUpdate();`

```text
> stepWhile pc!=f56c      frame 63  line 228  cycle 68
F344  jsr ShipUpdate
A=00  X=58  Y=57  SP=F9  PC=F56C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2*46 F3 9A F3 AC F2
```

- **What:** Calls the function `ShipUpdate`: Flies with the joystick, and shoots with the button. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 136.

### `ShipUpdate` in `ship.c`

#### Step 11 of 48, `ship.c` line 71: `Fly();`

```text
> stepWhile pc!=f59a      frame 63  line 228  cycle 74
F56C  jsr Fly
A=00  X=58  Y=57  SP=F7  PC=F59A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9  *6E*F5 46 F3 9A F3 AC F2
```

- **What:** Calls the function `Fly`: Moves the ship one pixel. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 154.

The program runs through lines that you know. Type `stepWhile pc!=f56f` to go on.

#### Step 12 of 48, `ship.c` line 72: `if (!g_burst) {`

```text
> stepWhile pc!=f574      frame 63  line 229  cycle 28
F56F  lda g_burst
F572  bne $f577
A=00  X=58  Y=57  SP=F9  PC=F574
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   6E F5 46 F3 9A F3 AC F2
```

- **What:** Is `!g_burst` true? Then the next part runs. `g_burst`: Frames until the burst of a shot is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 16.

#### Step 13 of 48, `ship.c` line 73: `MoveShot();`

```text
> stepWhile pc!=f5d8      frame 63  line 229  cycle 31
F574  jmp MoveShot
A=00  X=58  Y=57  SP=F9  PC=F5D8
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   6E F5 46 F3 9A F3 AC F2
```

- **What:** Calls the function `MoveShot`: Moves the shot up. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 25.

The program runs through lines that you know. Type `stepWhile pc!=f347` to go on.

#### Step 14 of 48, `main.c` line 81: `SwarmUpdate();`

```text
> stepWhile pc!=f71c      frame 63  line 229  cycle 62
F347  jsr SwarmUpdate
A=80  X=58  Y=57  SP=F9  PC=F71C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   6E F5*49 F3 9A F3 AC F2
```

- **What:** Calls the function `SwarmUpdate`: Moves the swarm when it is time. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 118.

The program runs through lines that you know. Type `stepWhile pc!=f34a` to go on.

#### Step 15 of 48, `main.c` line 82: `if (SwarmHasLanded())`

```text
> stepWhile pc!=f755      frame 63  line 233  cycle 74
F34A  jsr SwarmHasLanded
A=2A  X=00  Y=68  SP=F9  PC=F755
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 2A 00   07 08 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 07   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 05 12 02 0C 07 68   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 CB F7   15 F8*4C F3 9A F3 AC F2
```

- **What:** Is `SwarmHasLanded()` true? Then the next part runs. `SwarmHasLanded`: Checks if the swarm has reached the ground.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 154.

The program runs through lines that you know. Type `stepWhile pc!=f34d` to go on.

#### Step 16 of 48, `main.c` line 82: `if (SwarmHasLanded())`

```text
> stepWhile pc!=f353      frame 63  line 234  cycle 59
F34D  tax
F34E  beq $f353
A=00  X=00  Y=70  SP=FB  PC=F353
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 2A 00   07 08 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 06   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 05 12 02 0C 07 2D   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 CB F7   15 F8 4C F3 9A F3 AC F2
```

- **What:** Is `SwarmHasLanded()` true? Then the next part runs. `SwarmHasLanded`: Checks if the swarm has reached the ground.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 109.

#### Step 17 of 48, `main.c` line 84: `}`

```text
> stepWhile pc!=f39b      frame 63  line 234  cycle 65
F353  rts
A=00  X=00  Y=70  SP=FD  PC=F39B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 2A 00   07 08 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 06   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 05 12 02 0C 07 2D   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 CB F7   15 F8 4C F3 9A F3 AC F2
```

- **What:** The end of the function `Fly`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 127.

---

**Put the shot onto an enemy in the lowest lane.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f304  StartGame
> stepWhile pc!=f0e4  KernelPlace
> joy0Fire 1  button is not held any more
> ram $c9 #0  g_ready = 0
> ram $9a #0  g_sky_gap = 0
> ram $96 #40  g_swarm_x = 40
> ram $d5 #20  g_swarm_wait = 20
> ram $9d #43  g_shot_x = 43
> ram $9e #39  g_shot_y = 39
> ram $9f #0  g_burst = 0
> stepWhile pc!=f33e  here the steps begin
```

#### Step 18 of 48, `main.c` line 71: `SwarmHit();`

```text
> stepWhile pc!=f73a      frame 63  line 228  cycle 65
F33E  jmp SwarmHit
A=00  X=58  Y=57  SP=F9  PC=F73A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2 43 F3 9A F3 AC F2
```

- **What:** Calls the function `SwarmHit`: Removes the enemy that the shot touches. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 127.

### `SwarmHit` in `swarm.c`

#### Step 19 of 48, `swarm.c` line 172: `unsigned char enemy = FindEnemy();`

```text
> stepWhile pc!=f86c      frame 63  line 228  cycle 71
F73A  jsr FindEnemy
A=00  X=58  Y=57  SP=F7  PC=F86C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9  *3C*F7 43 F3 9A F3 AC F2
```

- **What:** Makes a small variable `enemy` for this function only, and puts `FindEnemy()` into it. `FindEnemy`: Finds the enemy in the column of the shot.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 145.

### `FindEnemy` in `swarm.c`

#### Step 20 of 48, `swarm.c` line 154: `g_row = g_shot_x - g_swarm_x + COLUMN_ROOM;`

```text
> stepWhile pc!=f879      frame 63  line 229  cycle 13
F86C  lda g_shot_x
F86F  sec
F870  sbc g_swarm_x
F873  clc
F874  adc #$08
F876  sta g_row
A=0B  X=58  Y=57  SP=F7  PC=F879
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07*0B   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3C F7 43 F3 9A F3 AC F2
```

- **What:** Puts `g_shot_x - g_swarm_x + COLUMN_ROOM` into `g_row`. `g_row`: Row that a function works with. `g_shot_x`: Column of the shot of the ship. `g_swarm_x`: Left edge of the first column of the swarm. `COLUMN_ROOM` is `8`: Pixels to the left of an enemy that still belong to it.
- **RAM:** `g_row` at `$D7` was 0 and is now **11**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 21 of 48, `swarm.c` line 155: `return g_column_bits[g_row >> COLUMN_SHIFT];`

```text
> stepWhile pc!=f88b      frame 63  line 229  cycle 42
F879  lsr a
F87A  lsr a
F87B  lsr a
F87C  lsr a
F87D  lsr a
F87E  sta ptr1
F880  clc
F881  lda #$fb
F883  sta $b0
F885  ldy #$77
F887  ldx #$00
F889  lda (ptr1),y
A=01  X=00  Y=77  SP=F7  PC=F88B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00*00  *FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07 0B   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3C F7 43 F3 9A F3 AC F2
```

- **What:** Leaves the function and gives back `g_column_bits[g_row >> COLUMN_SHIFT]`. `g_column_bits`: Bit of each column in a lane. `g_row`: Row that a function works with. `COLUMN_SHIFT` is `5`: Pixels from one enemy to the next, as a power of two.
- **RAM:** `ptr1` at `$AF` was 139 and is now **0**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 58.

#### Step 22 of 48, `swarm.c` line 156: `}`

```text
> stepWhile pc!=f73d      frame 63  line 229  cycle 48
F88B  rts
A=01  X=00  Y=77  SP=F9  PC=F73D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07 0B   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3C F7 43 F3 9A F3 AC F2
```

- **What:** The end of the function `FindEnemy`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 76.

#### Step 23 of 48, `swarm.c` line 172: `unsigned char enemy = FindEnemy();`

```text
> stepWhile pc!=f740      frame 63  line 229  cycle 52
F73D  sta M0001
A=01  X=00  Y=77  SP=F9  PC=F740
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07 0B  *01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3C F7 43 F3 9A F3 AC F2
```

- **What:** Makes a small variable `enemy` for this function only, and puts `FindEnemy()` into it. `FindEnemy`: Finds the enemy in the column of the shot.
- **RAM:** `M0001` at `$D8` was 0 and is now **1**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 88.

#### Step 24 of 48, `swarm.c` line 173: `FindLane();`

```text
> stepWhile pc!=f837      frame 63  line 229  cycle 58
F740  jsr FindLane
A=01  X=00  Y=77  SP=F7  PC=F837
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 07 0B   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9  *42 F7 43 F3 9A F3 AC F2
```

- **What:** Calls the function `FindLane`: Finds the lane of the shot and puts it into g_lane. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 106.

### `FindLane` in `swarm.c`

#### Step 25 of 48, `swarm.c` line 141: `g_lane = 1;`

```text
> stepWhile pc!=f83c      frame 63  line 229  cycle 64
F837  lda #$01
F839  sta g_lane
A=01  X=00  Y=77  SP=F7  PC=F83C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14*01 0B   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Puts `1` into `g_lane`. `g_lane`: Lane that a function works with.
- **RAM:** `g_lane` at `$D6` was 7 and is now **1**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 124.

#### Step 26 of 48, `swarm.c` line 142: `g_row = g_shot_y - g_sky_gap - LANE_ROWS - 1;`

```text
> stepWhile pc!=f84e      frame 63  line 230  cycle 11
F83C  lda g_shot_y
F83F  sec
F840  sbc g_sky_gap
F843  bcs $f846
F846  sbc #$06
F848  sec
F849  sbc #$01
F84B  sta g_row
A=20  X=00  Y=77  SP=F7  PC=F84E
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 01*20   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Puts `g_shot_y - g_sky_gap - LANE_ROWS - 1` into `g_row`. `g_row`: Row that a function works with. `g_shot_y`: Top row of the shot of the ship. `g_sky_gap`: Empty rows between lane 0 and lane 1. `LANE_ROWS` is `6`: Rows in one lane.
- **RAM:** `g_row` at `$D7` was 11 and is now **32**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 27 of 48, `swarm.c` line 143: `while (g_row >= LANE_ROWS && g_lane != SWARM_LANES) {`

```text
> stepWhile pc!=f851      frame 63  line 230  cycle 31
F84E  jmp $f85d
F85D  lda g_row
F860  cmp #$06
F862  bcc $f86b
F864  lda g_lane
F867  cmp #$06
F869  bne $f851
A=01  X=00  Y=77  SP=F7  PC=F851
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 01 20   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Repeats the next part while `g_row >= LANE_ROWS && g_lane != SWARM_LANES` is true, so not 0. `g_row`: Row that a function works with. `LANE_ROWS` is `6`: Rows in one lane. `g_lane`: Lane that a function works with. `SWARM_LANES` is `6`: Lanes of the swarm.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 25.

#### Step 28 of 48, `swarm.c` line 144: `g_row -= LANE_ROWS;`

```text
> stepWhile pc!=f85a      frame 63  line 230  cycle 43
F851  lda g_row
F854  sec
F855  sbc #$06
F857  sta g_row
A=1A  X=00  Y=77  SP=F7  PC=F85A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 01*1A   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Takes `LANE_ROWS` away from `g_row`. `g_row`: Row that a function works with. `LANE_ROWS` is `6`: Rows in one lane.
- **RAM:** `g_row` at `$D7` was 32 and is now **26**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 61.

#### Step 29 of 48, `swarm.c` line 145: `++g_lane;`

```text
> stepWhile pc!=f85d      frame 63  line 230  cycle 49
F85A  inc g_lane
A=1A  X=00  Y=77  SP=F7  PC=F85D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14*02 1A   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Adds 1 to `g_lane`. `g_lane`: Lane that a function works with.
- **RAM:** `g_lane` at `$D6` was 1 and is now **2**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f743` to go on.

#### Step 30 of 48, `swarm.c` line 174: `if (g_lanes[g_lane] & enemy)`

```text
> stepWhile pc!=f74e      frame 63  line 232  cycle 66
F743  ldy g_lane
F746  lda g_lanes,y
F749  and M0001
F74C  beq $f754
A=01  X=00  Y=06  SP=F9  PC=F74E
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Is `g_lanes[g_lane] & enemy` true? Then the next part runs. `g_lanes`: Things in each lane, one bit for each column. `g_lane`: Lane that a function works with.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 130.

#### Step 31 of 48, `swarm.c` line 175: `TakeEnemy(enemy);`

```text
> stepWhile pc!=f88c      frame 63  line 232  cycle 73
F74E  lda M0001
F751  jmp TakeEnemy
A=01  X=00  Y=06  SP=F9  PC=F88C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 F0   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   42 F7 43 F3 9A F3 AC F2
```

- **What:** Calls the function `TakeEnemy`: Takes one enemy out of the lane g_lane. It gets `enemy`. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 151.

### `TakeEnemy` in `swarm.c`

#### Step 32 of 48, `swarm.c` line 162: `static void __fastcall__ TakeEnemy(unsigned char enemy) {`

```text
> stepWhile pc!=f88f      frame 63  line 233  cycle 27
F88C  jsr pusha
FA7E  ldy c_sp
FA80  beq $fa89
FA82  dec c_sp
FA84  ldy #$00
FA86  sta (c_sp),y
FA88  rts
A=01  X=00  Y=00  SP=F9  PC=F88F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00*EF   00 00 00 00 00 00 00 00   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00*01   C6 F8 C6 F8 C6 F8 71 F9  *8E*F8 43 F3 9A F3 AC F2
```

- **What:** The function `TakeEnemy` begins here. Takes one enemy out of the lane g_lane. It gets the number `enemy`: Bit of the enemy.
- **RAM:** `c_sp` at `$A7` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 13.

#### Step 33 of 48, `swarm.c` line 163: `g_lanes[g_lane] ^= enemy;`

```text
> stepWhile pc!=f8aa      frame 63  line 233  cycle 70
F88F  lda #$8f
F891  ldx #$00
F893  clc
F894  adc g_lane
F897  bcc $f89a
F89A  sta sreg
F89C  stx $aa
F89E  sta ptr1
F8A0  stx $b0
F8A2  ldy #$00
F8A4  lda (ptr1),y
F8A6  eor (c_sp),y
... and 1 more instructions
A=06  X=00  Y=00  SP=F9  PC=F8AA
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07*06 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 EF   00*95 00 00 00 00 00*95  *00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 12 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 71 F9   8E F8 43 F3 9A F3 AC F2
```

- **What:** Switches those bits of `g_lanes[g_lane]` that are 1 in `enemy`. `g_lanes`: Things in each lane, one bit for each column. `g_lane`: Lane that a function works with.
- **RAM:** `g_lanes[6]` at `$95` was 7 and is now **6**. `sreg` at `$A9` was 0 and is now **149**. `ptr1` at `$AF` was 0 and is now **149**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 142.

#### Step 34 of 48, `swarm.c` line 164: `--g_swarm_count;`

```text
> stepWhile pc!=f8ad      frame 63  line 234  cycle 0
F8AA  dec g_swarm_count
A=06  X=00  Y=00  SP=F9  PC=F8AD
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00*11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 71 F9   8E F8 43 F3 9A F3 AC F2
```

- **What:** Takes 1 away from `g_swarm_count`. `g_swarm_count`: Enemies that are left.
- **RAM:** `g_swarm_count` at `$D3` was 18 and is now **17**.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

#### Step 35 of 48, `swarm.c` line 165: `ScoreAdd(g_points[g_lane]);`

```text
> stepWhile pc!=f3d9      frame 63  line 234  cycle 14
F8AD  ldy g_lane
F8B0  lda g_points,y
F8B3  jsr ScoreAdd
A=10  X=00  Y=06  SP=F7  PC=F3D9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 71 F9  *B5 F8 43 F3 9A F3 AC F2
```

- **What:** Calls the function `ScoreAdd`: Adds points. It gets `g_points[g_lane]`. After that, the program goes on here. `g_points`: Points for an enemy of each lane. `g_lane`: Lane that a function works with.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f8b6` to go on.

#### Step 36 of 48, `swarm.c` line 166: `SoundPlay(SOUND_HIT);`

```text
> stepWhile pc!=f605      frame 63  line 235  cycle 55
F8B6  lda #$01
F8B8  jsr SoundPlay
A=01  X=00  Y=00  SP=F7  PC=F605
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 10 01   C6 F8 C6 F8 C6 F8 E8 F3  *BA F8 43 F3 9A F3 AC F2
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_HIT`. After that, the program goes on here. `SOUND_HIT` is `1`: An enemy breaks.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 97.

The program runs through lines that you know. Type `stepWhile pc!=f8bb` to go on.

#### Step 37 of 48, `swarm.c` line 167: `ShipBurst();`

```text
> stepWhile pc!=f582      frame 63  line 237  cycle 23
F8BB  jsr ShipBurst
A=0E  X=00  Y=01  SP=F7  PC=F582
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 2B 27 00
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6  *BD F8 43 F3 9A F3 AC F2
```

- **What:** Calls the function `ShipBurst`: Ends the shot with a small burst. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 1.

### `ShipBurst` in `ship.c`

#### Step 38 of 48, `ship.c` line 82: `g_shot_x = g_shot_x > 3 ? g_shot_x - 3 : 0;`

```text
> stepWhile pc!=f594      frame 63  line 237  cycle 45
F582  lda g_shot_x
F585  cmp #$04
F587  lda #$00
F589  bcc $f591
F58B  lda g_shot_x
F58E  sec
F58F  sbc #$03
F591  sta g_shot_x
A=28  X=00  Y=01  SP=F7  PC=F594
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50*28 27 00
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   BD F8 43 F3 9A F3 AC F2
```

- **What:** Puts `g_shot_x > 3 ? g_shot_x - 3 : 0` into `g_shot_x`. `g_shot_x`: Column of the shot of the ship.
- **RAM:** `g_shot_x` at `$9D` was 43 and is now **40**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 67.

#### Step 39 of 48, `ship.c` line 83: `g_burst = BURST_TIME;`

```text
> stepWhile pc!=f599      frame 63  line 237  cycle 51
F594  lda #$06
F596  sta g_burst
A=06  X=00  Y=01  SP=F7  PC=F599
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27*06
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   BD F8 43 F3 9A F3 AC F2
```

- **What:** Puts `BURST_TIME` into `g_burst`. `g_burst`: Frames until the burst of a shot is gone, or 0. `BURST_TIME` is `6`: Frames of the burst.
- **RAM:** `g_burst` at `$9F` was 0 and is now **6**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 85.

#### Step 40 of 48, `ship.c` line 84: `}`

```text
> stepWhile pc!=f8be      frame 63  line 237  cycle 57
F599  rts
A=06  X=00  Y=01  SP=F9  PC=F8BE
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27 06
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   BD F8 43 F3 9A F3 AC F2
```

- **What:** The end of the function `ShipBurst`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 103.

#### Step 41 of 48, `swarm.c` line 168: `FindEnd();`

```text
> stepWhile pc!=f77b      frame 63  line 237  cycle 63
F8BE  jsr FindEnd
A=06  X=00  Y=01  SP=F7  PC=F77B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27 06
$A0  28 07 07 00 27 00 00 EF   00 95 00 00 00 00 00 95   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6  *C0 F8 43 F3 9A F3 AC F2
```

- **What:** Calls the function `FindEnd`: Finds the lowest lane with an enemy. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 121.

The program runs through lines that you know. Type `stepWhile pc!=f8c1` to go on.

#### Step 42 of 48, `swarm.c` line 169: `}`

```text
> stepWhile pc!=f344      frame 63  line 238  cycle 61
F8C1  jmp incsp1
FA2E  inc c_sp
FA30  bne $fa34
FA34  rts
A=06  X=00  Y=8F  SP=FB  PC=F344
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27 06
$A0  28 07 07 00 27 00 00*F0   00 95 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   C0 F8 43 F3 9A F3 AC F2
```

- **What:** The end of the function `TakeEnemy`.
- **RAM:** `c_sp` at `$A7` was 239 and is now **240**.
- **Picture:** The beam is in line 238 after the vertical sync, at pixel 115.

The program runs through lines that you know. Type `stepWhile pc!=f577` to go on.

#### Step 43 of 48, `ship.c` line 76: `--g_burst;`

```text
> stepWhile pc!=f57a      frame 63  line 239  cycle 34
F577  dec g_burst
A=06  X=00  Y=8F  SP=F9  PC=F57A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27*05
$A0  28 07 07 00 27 00 00 F0   00 95 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   6E F5 46 F3 9A F3 AC F2
```

- **What:** Takes 1 away from `g_burst`. `g_burst`: Frames until the burst of a shot is gone, or 0.
- **RAM:** `g_burst` at `$9F` was 6 and is now **5**.
- **Picture:** The beam is in line 239 after the vertical sync, at pixel 34.

#### Step 44 of 48, `ship.c` line 77: `if (!g_burst)`

```text
> stepWhile pc!=f581      frame 63  line 239  cycle 37
F57A  bne $f581
A=06  X=00  Y=8F  SP=F9  PC=F581
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27 05
$A0  28 07 07 00 27 00 00 F0   00 95 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   6E F5 46 F3 9A F3 AC F2
```

- **What:** Is `!g_burst` true? Then the next part runs. `g_burst`: Frames until the burst of a shot is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 239 after the vertical sync, at pixel 43.

#### Step 45 of 48, `ship.c` line 79: `}`

```text
> stepWhile pc!=f347      frame 63  line 239  cycle 43
F581  rts
A=06  X=00  Y=8F  SP=FB  PC=F347
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28 27 05
$A0  28 07 07 00 27 00 00 F0   00 95 00 00 00 00 00 06   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 10 00 00 00 03   00 00 00 00 C5 00 0E 0A   01 10 00 11 02 14 06 02   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 01 01   C6 F8 C6 F8 C6 F8 07 F6   6E F5 46 F3 9A F3 AC F2
```

- **What:** The end of the function `ShipUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 239 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f57c` to go on.

#### Step 46 of 48, `ship.c` line 78: `g_shot_y = ROW_HIDDEN;`

```text
> stepWhile pc!=f581||a!=$c8      frame 68  line 229  cycle 43
F57C  lda #$c8
F57E  sta g_shot_y
A=C8  X=58  Y=57  SP=F9  PC=F581
$80  00 F0 00 F0 08 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 06 28 00   07 00 00 4C 50 28*C8 00
$A0  48 07 07 00 27 00 00 F0   00 95 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 43 00 10 00 00 00 03   00 00 00 00 C5 00 09 0F   01 10 00 11 02 0F 06 2B   01 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   6E F5 46 F3 9A F3 AC F2
```

- **What:** Puts `ROW_HIDDEN` into `g_shot_y`. `g_shot_y`: Top row of the shot of the ship. `ROW_HIDDEN` is `200`: Row that hides a shot.
- **RAM:** `g_shot_y` at `$9E` was 39 and is now **200**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 61.

---

**All enemies are gone. The next wave begins.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f304  StartGame
> stepWhile pc!=f1b0  KernelDraw
> joy0Fire 1  button is not held any more
> ram $c9 #0  g_ready = 0
> ram $d3 #0  g_swarm_count = 0
> stepWhile pc!=f35c  here the steps begin
```

#### Step 47 of 48, `main.c` line 93: `StartWave();`

```text
> stepWhile pc!=f2f9      frame 63  line 228  cycle 43
F35C  jmp StartWave
A=00  X=58  Y=57  SP=FB  PC=F2F9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 28 00   07 00 02 4C 50 00 C8 00
$A0  28 07 07 00 29 00 00 F0   00 00 00 00 00 00 00 8B   00 C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 00 00 02 00 07 00   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   C6 F8 C6 F8 C6 F8 71 F9   3B F2 86 F3 9A F3 AC F2
```

- **What:** Calls the function `StartWave`: Brings a new swarm. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 61.

---

**Let the swarm reach the ground.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f304  StartGame
> stepWhile pc!=f1b0  KernelDraw
> joy0Fire 1  button is not held any more
> ram $c9 #0  g_ready = 0
> ram $9a #40  g_sky_gap = 40
> stepWhile pc!=f350  here the steps begin
```

#### Step 48 of 48, `main.c` line 83: `StartWave();`

```text
> stepWhile pc!=f2f9      frame 63  line 234  cycle 61
F350  jmp StartWave
A=01  X=01  Y=70  SP=FB  PC=F2F9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   07 07 07 07 07 07 2A 00   07 08 28 4C 50 00 C8 00
$A0  28 07 07 00 4F 00 00 F0   00 00 00 00 00 00 00 06   FB C1 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 3E 00 00 00 00 00 03   00 00 00 00 C5 00 15 17   FF 10 05 12 02 0C 07 53   00 0C 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 01   C6 F8 C6 F8 C6 F8 CB F7   15 F8 4C F3 9A F3 AC F2
```

- **What:** Calls the function `StartWave`: Brings a new swarm. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 115.

### Lines that did not run

These lines never ran in our recordings:

- `swarm.c` line 176: `}`

---

[Back to Week 49](WEEK49.md) | [All weeks](../README.md#syllabus)

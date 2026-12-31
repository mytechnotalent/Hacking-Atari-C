# Week 33a: Every Line and Every Step in Stella

This is the second notebook of [Week 33](WEEK33.md), *Star Catch 6: Stars, Rocks and Lives*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 33 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK33-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$8E` `g_decimal`, `$8F` `g_rock_size`, `$90` `g_twinkle`, `$91` `g_sky_color`, `$92` `g_catcher_x`, `$93` `g_catcher_lane`, `$94` `g_catcher_art`, `$B4` `g_hit`, `$B5` `g_hop_wait`, `$B6` `g_stars`, `$B7` `g_lane_kinds`, `$BF` `g_lane_xs`, `$C7` `g_lane_parts`, `$CF` `g_fill_lane`, `$D0` `g_fill_set`, `$D5` `g_time`, `$D6` `g_random`, `$D7` `g_score`, `$D9` `g_best`, `$DB` `g_lives`, `$DC` `g_level`, `$DD` `g_ready`, `$DE` `g_screen`, `$E2` `g_left`, `$E3` `g_pitch`, `$E4` `g_slide`, `$E5` `g_note`, `$E6` `g_note_left`, `$E7` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 1759 lines, in the folder [`0x0021_hits`](0x0021_hits). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                             | **What it is**                                        | **This week**                                                                            |
| ------------------------------------ | ----------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| [`main.c`](0x0021_hits/main.c)       | The main loop. Here the program begins                | new or changed: `CheckHits`, `Run`, `ShowLoss`, `Play`, `UpdateGame`, `PlayGame`, `main` |
| [`catcher.c`](0x0021_hits/catcher.c) | The catcher: hopping, walking and getting hurt        | new or changed: `CatcherInit`, `CatcherHit`, `CatcherShowHit`                            |
| [`catcher.h`](0x0021_hits/catcher.h) | The names in `catcher.c` that other files may use     | new or changed: some lines                                                               |
| [`kernel.s`](0x0021_hits/kernel.s)   | Draws the picture line by line, in assembly           | new or changed: `KernelDraw`                                                             |
| [`lanes.c`](0x0021_hits/lanes.c)     | The lanes with their stars and rocks                  | new or changed: `LanesInit`, `PutRocks`, `LanesTakeStar`                                 |
| [`lanes.h`](0x0021_hits/lanes.h)     | The names in `lanes.c` that other files may use       | new or changed: some lines                                                               |
| [`score.c`](0x0021_hits/score.c)     | The score and the lives                               | new or changed: `AddLife`, `AddHundred`                                                  |
| [`art.c`](0x0021_hits/art.c)         | The pictures                                          | same as before                                                                           |
| [`art.h`](0x0021_hits/art.h)         | The names in `art.c` that other files may use         | same as before                                                                           |
| [`banner.h`](0x0021_hits/banner.h)   | The names in `banner.s` that other files may use      | same as before                                                                           |
| [`banner.s`](0x0021_hits/banner.s)   | Draws a line of text or the score, in assembly        | same as before                                                                           |
| [`decimal.h`](0x0021_hits/decimal.h) | The names in `decimal.s` that other files may use     | same as before                                                                           |
| [`decimal.s`](0x0021_hits/decimal.s) | Adds decimal numbers, in assembly                     | same as before                                                                           |
| [`font.s`](0x0021_hits/font.s)       | The pictures of the letters and digits                | same as before                                                                           |
| [`frame.c`](0x0021_hits/frame.c)     | Vertical sync, vertical blank, overscan and the timer | same as before                                                                           |
| [`frame.h`](0x0021_hits/frame.h)     | The names in `frame.c` that other files may use       | same as before                                                                           |
| [`kernel.h`](0x0021_hits/kernel.h)   | The names in `kernel.s`                               | same as before                                                                           |
| [`random.c`](0x0021_hits/random.c)   | Random numbers                                        | same as before                                                                           |
| [`random.h`](0x0021_hits/random.h)   | The names in `random.c` that other files may use      | same as before                                                                           |
| [`score.h`](0x0021_hits/score.h)     | The names in `score.c` that other files may use       | same as before                                                                           |
| [`screen.c`](0x0021_hits/screen.c)   | The title and the end                                 | same as before                                                                           |
| [`screen.h`](0x0021_hits/screen.h)   | The names in `screen.c` that other files may use      | same as before                                                                           |
| [`sound.c`](0x0021_hits/sound.c)     | Sound effects and the song                            | same as before                                                                           |
| [`sound.h`](0x0021_hits/sound.h)     | The names in `sound.c` that other files may use       | same as before                                                                           |
| [`text.c`](0x0021_hits/text.c)       | Words on the screen                                   | same as before                                                                           |
| [`text.h`](0x0021_hits/text.h)       | The names in `text.c` that other files may use        | same as before                                                                           |

#### File: [`main.c`](0x0021_hits/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "catcher.h"
#include "frame.h"
#include "kernel.h"
#include "lanes.h"
#include "random.h"
#include "score.h"
#include "screen.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01
/** Bit of CXPPMM: the catcher touches a star or a rock. */
#define THING_TOUCHES 0x80
/** Color of the text. */
#define COLOR_TEXT 0x0E
/** Color of the sky. */
#define COLOR_SKY 0x90

/**
 * @brief Fills the sky, and starts on the ground.
 */
static void StartLevel(void) {
    g_sky_color = COLOR_SKY;
    LanesInit();
    SoundPlay(SOUND_LEVEL);
    CatcherInit();
}

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    SoundInit();
    ScoreInit();
    StartLevel();
}

/**
 * @brief Writes the score and the lives.
 */
static void ShowScore(void) {
    TextDigits(g_score[1]);
    TextDigits(g_score[0]);
    TextLetter(LETTER_CATCHER);
    TextLetter(g_lives);
}

/**
 * @brief Colors the text and writes the score.
 */
static void ShowText(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    g_text_place = 0;
    ShowScore();
}

/**
 * @brief Checks what the catcher has touched in the last picture.
 *
 * The TIA sees each pixel that both sprites share, and keeps a bit
 * for it. The kernel clears this bit before each picture. What it
 * was depends on the lane of the catcher.
 *
 * @return 1 if it has touched something, else 0.
 */
static unsigned char CheckHits(void) {
    if (!(TIA.cxppmm & THING_TOUCHES))
        return 0;
    if (g_lane_kinds[g_catcher_lane] == KIND_STAR)
        LanesTakeStar();
    else
        CatcherHit();
    return 1;
}

/**
 * @brief Moves all who are in the sky.
 */
static void Run(void) {
    /* All stand still for one frame. It makes a hit feel strong. */
    if (CheckHits())
        return;
    CatcherUpdate();
    LanesUpdate();
}

/**
 * @brief Shows the hit catcher, and then starts again.
 */
static void ShowLoss(void) {
    CatcherShowHit();
    if (!g_hit)
        CatcherInit();
}

/**
 * @brief Goes on with the level, or starts the next one.
 */
static void Play(void) {
    if (g_hit)
        ShowLoss();
    else if (g_stars)
        Run();
    else
        StartLevel();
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
    g_twinkle = (g_time >> 1) & 8;
    BannerPlace();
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
    LanesFill();
    UpdateGame();
}

/**
 * @brief Plays until all lives are lost.
 */
static void PlayGame(void) {
    StartGame();
    while (g_lives || g_hit)
        RunFrame();
    ScoreKeep();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    FrameBeginOverscan();
    ScreenShow(SCREEN_TITLE);
    for (;;) {
        PlayGame();
        ScreenShow(SCREEN_OVER);
        ScreenShow(SCREEN_TITLE);
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "banner.h"` | Brings in `banner.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "catcher.h"` | Brings in `catcher.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "lanes.h"` | Brings in `lanes.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 15 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 17 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 20 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 22 | `#define THING_TOUCHES 0x80` | From now on, `THING_TOUCHES` means `0x80`. Bit of CXPPMM: the catcher touches a star or a rock. It needs no memory. |
| 24 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of the text. It needs no memory. |
| 26 | `#define COLOR_SKY 0x90` | From now on, `COLOR_SKY` means `0x90`. Color of the sky. It needs no memory. |
| 31 | `static void StartLevel(void) {` | The function `StartLevel` begins here. Fills the sky, and starts on the ground. |
| 32 | `g_sky_color = COLOR_SKY;` | Puts `COLOR_SKY` into `g_sky_color`. `g_sky_color`: Color of the sky. `COLOR_SKY` is `0x90`: Color of the sky. |
| 33 | `LanesInit();` | Calls the function `LanesInit`: Gets ready to fill the lanes. After that, the program goes on here. |
| 34 | `SoundPlay(SOUND_LEVEL);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_LEVEL`. After that, the program goes on here. `SOUND_LEVEL` is `5`: A new level begins. |
| 35 | `CatcherInit();` | Calls the function `CatcherInit`: Puts the catcher on the ground. After that, the program goes on here. |
| 36 | `}` | The end of the function `StartLevel`. |
| 41 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 42 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 43 | `ScoreInit();` | Calls the function `ScoreInit`: Sets the score to 0 and fills up the lives. After that, the program goes on here. |
| 44 | `StartLevel();` | Calls the function `StartLevel`: Fills the sky, and starts on the ground. After that, the program goes on here. |
| 45 | `}` | The end of the function `StartGame`. |
| 50 | `static void ShowScore(void) {` | The function `ShowScore` begins here. Writes the score and the lives. |
| 51 | `TextDigits(g_score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[1]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 52 | `TextDigits(g_score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[0]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 53 | `TextLetter(LETTER_CATCHER);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `LETTER_CATCHER`. After that, the program goes on here. `LETTER_CATCHER` is `11`: Number of the catcher in the font. |
| 54 | `TextLetter(g_lives);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_lives`. After that, the program goes on here. `g_lives`: Lives that are left. |
| 55 | `}` | The end of the function `ShowScore`. |
| 60 | `static void ShowText(void) {` | The function `ShowText` begins here. Colors the text and writes the score. |
| 61 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 62 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 63 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 64 | `ShowScore();` | Calls the function `ShowScore`: Writes the score and the lives. After that, the program goes on here. |
| 65 | `}` | The end of the function `ShowText`. |
| 76 | `static unsigned char CheckHits(void) {` | The function `CheckHits` begins here. Checks what the catcher has touched in the last picture. It gives back: 1 if it has touched something, else 0. |
| 77 | `if (!(TIA.cxppmm & THING_TOUCHES))` | Is `!(TIA.cxppmm & THING_TOUCHES)` true? Then the next part runs. `TIA.cxppmm` has bit 7 on if both sprites have touched. `THING_TOUCHES` is `0x80`: Bit of CXPPMM: the catcher touches a star or a rock. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 78 | `return 0;` | Leaves the function and gives back `0`. |
| 79 | `if (g_lane_kinds[g_catcher_lane] == KIND_STAR)` | Is `g_lane_kinds[g_catcher_lane] == KIND_STAR` true? Then the next part runs. `g_lane_kinds`: What is in each lane, such as KIND_STAR. `g_catcher_lane`: Lane of the catcher. `KIND_STAR` is `1`: A star is in the lane. `==` asks if both sides are the same. |
| 80 | `LanesTakeStar();` | Calls the function `LanesTakeStar`: Takes the star out of the lane of the catcher. After that, the program goes on here. |
| 81 | `else` | If not, the next part runs. |
| 82 | `CatcherHit();` | Calls the function `CatcherHit`: Hits the catcher and takes one life. After that, the program goes on here. |
| 83 | `return 1;` | Leaves the function and gives back `1`. |
| 84 | `}` | The end of the function `CheckHits`. |
| 89 | `static void Run(void) {` | The function `Run` begins here. Moves all who are in the sky. |
| 91 | `if (CheckHits())` | Is `CheckHits()` true? Then the next part runs. `CheckHits`: Checks what the catcher has touched in the last picture. The comment above it says why: All stand still for one frame. It makes a hit feel strong. |
| 92 | `return;` | Leaves the function now. |
| 93 | `CatcherUpdate();` | Calls the function `CatcherUpdate`: Moves the catcher, as the joystick says. After that, the program goes on here. |
| 94 | `LanesUpdate();` | Calls the function `LanesUpdate`: Moves the stars and the rocks in all lanes. After that, the program goes on here. |
| 95 | `}` | The end of the function `Run`. |
| 100 | `static void ShowLoss(void) {` | The function `ShowLoss` begins here. Shows the hit catcher, and then starts again. |
| 101 | `CatcherShowHit();` | Calls the function `CatcherShowHit`: Shows one frame of the hit catcher. After that, the program goes on here. |
| 102 | `if (!g_hit)` | Is `!g_hit` true? Then the next part runs. `g_hit`: Frames until the hit catcher is gone, or 0. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 103 | `CatcherInit();` | Calls the function `CatcherInit`: Puts the catcher on the ground. After that, the program goes on here. |
| 104 | `}` | The end of the function `ShowLoss`. |
| 109 | `static void Play(void) {` | The function `Play` begins here. Goes on with the level, or starts the next one. |
| 110 | `if (g_hit)` | Is `g_hit` true? Then the next part runs. `g_hit`: Frames until the hit catcher is gone, or 0. |
| 111 | `ShowLoss();` | Calls the function `ShowLoss`: Shows the hit catcher, and then starts again. After that, the program goes on here. |
| 112 | `else if (g_stars)` | If not, one more question: is `g_stars` true? Then the next part runs. `g_stars`: Stars that are left in this level. |
| 113 | `Run();` | Calls the function `Run`: Moves all who are in the sky. After that, the program goes on here. |
| 114 | `else` | If not, the next part runs. |
| 115 | `StartLevel();` | Calls the function `StartLevel`: Fills the sky, and starts on the ground. After that, the program goes on here. |
| 116 | `}` | The end of the function `Play`. |
| 121 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Decides what happens in this frame. |
| 122 | `if (!(RIOT.swchb & SWITCH_RESET))` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 123 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 124 | `else` | If not, the next part runs. |
| 125 | `Play();` | Calls the function `Play`: Goes on with the level, or starts the next one. After that, the program goes on here. |
| 126 | `}` | The end of the function `UpdateGame`. |
| 131 | `static void Prepare(void) {` | The function `Prepare` begins here. Gets the sound and the picture ready. |
| 132 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 133 | `ShowText();` | Calls the function `ShowText`: Colors the text and writes the score. After that, the program goes on here. |
| 134 | `g_twinkle = (g_time >> 1) & 8;` | Puts `(g_time >> 1) & 8` into `g_twinkle`. `g_twinkle`: 0 or 8. `g_time`: Counts all frames. `&` keeps only the bits that are 1 on both sides. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 135 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 136 | `}` | The end of the function `Prepare`. |
| 144 | `static void RunFrame(void) {` | The function `RunFrame` begins here. Runs one frame of the game. |
| 145 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 146 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 147 | `Prepare();` | Calls the function `Prepare`: Gets the sound and the picture ready. After that, the program goes on here. |
| 148 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 149 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the text and all lanes. After that, the program goes on here. |
| 150 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 151 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts all frames. |
| 152 | `LanesFill();` | Calls the function `LanesFill`: Fills the next lane with a star or with rocks. After that, the program goes on here. |
| 153 | `UpdateGame();` | Calls the function `UpdateGame`: Decides what happens in this frame. After that, the program goes on here. |
| 154 | `}` | The end of the function `RunFrame`. |
| 159 | `static void PlayGame(void) {` | The function `PlayGame` begins here. Plays until all lives are lost. |
| 160 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 161 | `while (g_lives \|\| g_hit)` | Repeats the next part while `g_lives \|\| g_hit` is true, so not 0. `g_lives`: Lives that are left. `g_hit`: Frames until the hit catcher is gone, or 0. `\|\|` means “or”: it is enough if one side is true. |
| 162 | `RunFrame();` | Calls the function `RunFrame`: Runs one frame of the game. After that, the program goes on here. |
| 163 | `ScoreKeep();` | Calls the function `ScoreKeep`: Keeps the score if it is the best one. After that, the program goes on here. |
| 164 | `}` | The end of the function `PlayGame`. |
| 169 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 170 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 171 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 172 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 173 | `PlayGame();` | Calls the function `PlayGame`: Plays until all lives are lost. After that, the program goes on here. |
| 174 | `ScreenShow(SCREEN_OVER);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_OVER`. After that, the program goes on here. `SCREEN_OVER` is `1`: The end of a game. |
| 175 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 176 | `}` | The end of the loop, back to its beginning. |
| 177 | `}` | The end of the function `main`. |

#### File: [`catcher.c`](0x0021_hits/catcher.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "catcher.h"
#include "art.h"
#include "kernel.h"
#include "score.h"
#include "sound.h"
#include <atari2600.h>

/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Joystick down bit, 0 while pressed. */
#define JOY_DOWN 0x20
/** Joystick up bit, 0 while pressed. */
#define JOY_UP 0x10
/** Column of the start. */
#define START_X 76
/** Farthest left column. */
#define EDGE_LEFT 4
/** Farthest right column. */
#define EDGE_RIGHT 148
/** Frames from one hop to the next. */
#define HOP_TIME 12
/** Frames in which the hit catcher is shown. */
#define HIT_TIME 80

/** Frames until the hit catcher is gone, or 0. */
unsigned char g_hit;
/** Frames until the next hop. */
static unsigned char g_hop_wait;

void CatcherInit(void) {
    g_catcher_x = START_X;
    g_catcher_lane = LANE_GROUND;
    g_catcher_art = ART_CATCHER;
    g_hop_wait = 0;
    g_hit = 0;
}

/**
 * @brief Walks one pixel to the side.
 */
static void Walk(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_catcher_x != EDGE_LEFT)
        --g_catcher_x;
    if (!(RIOT.swcha & JOY_RIGHT) && g_catcher_x != EDGE_RIGHT)
        ++g_catcher_x;
    g_catcher_art = ART_CATCHER + (g_catcher_x & 4) * 2;
}

/**
 * @brief Hops to a lane.
 * @param lane Number of the lane.
 */
static void __fastcall__ HopTo(unsigned char lane) {
    g_catcher_lane = lane;
    g_hop_wait = HOP_TIME;
    SoundPlay(SOUND_HOP);
}

/**
 * @brief Hops up or down if the player wants that.
 */
static void Hop(void) {
    if (!(RIOT.swcha & JOY_UP) && g_catcher_lane)
        HopTo(g_catcher_lane - 1);
    else if (!(RIOT.swcha & JOY_DOWN) && g_catcher_lane != LANE_GROUND)
        HopTo(g_catcher_lane + 1);
}

void CatcherUpdate(void) {
    Walk();
    if (g_hop_wait)
        --g_hop_wait;
    else
        Hop();
}

void CatcherHit(void) {
    g_hit = HIT_TIME;
    --g_lives;
    SoundPlay(SOUND_HIT);
}

void CatcherShowHit(void) {
    --g_hit;
    g_catcher_art = ART_HIT;
    if (g_hit < HIT_TIME / 2)
        g_catcher_art = ART_HIT + 8;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "catcher.h"` | Brings in `catcher.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 15 | `#define JOY_RIGHT 0x80` | From now on, `JOY_RIGHT` means `0x80`. Joystick right bit, 0 while pressed. It needs no memory. |
| 17 | `#define JOY_LEFT 0x40` | From now on, `JOY_LEFT` means `0x40`. Joystick left bit, 0 while pressed. It needs no memory. |
| 19 | `#define JOY_DOWN 0x20` | From now on, `JOY_DOWN` means `0x20`. Joystick down bit, 0 while pressed. It needs no memory. |
| 21 | `#define JOY_UP 0x10` | From now on, `JOY_UP` means `0x10`. Joystick up bit, 0 while pressed. It needs no memory. |
| 23 | `#define START_X 76` | From now on, `START_X` means `76`. Column of the start. It needs no memory. |
| 25 | `#define EDGE_LEFT 4` | From now on, `EDGE_LEFT` means `4`. Farthest left column. It needs no memory. |
| 27 | `#define EDGE_RIGHT 148` | From now on, `EDGE_RIGHT` means `148`. Farthest right column. It needs no memory. |
| 29 | `#define HOP_TIME 12` | From now on, `HOP_TIME` means `12`. Frames from one hop to the next. It needs no memory. |
| 31 | `#define HIT_TIME 80` | From now on, `HIT_TIME` means `80`. Frames in which the hit catcher is shown. It needs no memory. |
| 34 | `unsigned char g_hit;` | The variable `g_hit`: Frames until the hit catcher is gone, or 0. It lies in the RAM. |
| 36 | `static unsigned char g_hop_wait;` | The variable `g_hop_wait`: Frames until the next hop. It lies in the RAM. Only this file can use it. |
| 38 | `void CatcherInit(void) {` | The function `CatcherInit` begins here. Puts the catcher on the ground. |
| 39 | `g_catcher_x = START_X;` | Puts `START_X` into `g_catcher_x`. `g_catcher_x`: Column of the catcher. `START_X` is `76`: Column of the start. |
| 40 | `g_catcher_lane = LANE_GROUND;` | Puts `LANE_GROUND` into `g_catcher_lane`. `g_catcher_lane`: Lane of the catcher. `LANE_GROUND` is `7`: Number of the ground. |
| 41 | `g_catcher_art = ART_CATCHER;` | Puts `ART_CATCHER` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_CATCHER` is `8`: The catcher. |
| 42 | `g_hop_wait = 0;` | Puts `0` into `g_hop_wait`. `g_hop_wait`: Frames until the next hop. |
| 43 | `g_hit = 0;` | Puts `0` into `g_hit`. `g_hit`: Frames until the hit catcher is gone, or 0. |
| 44 | `}` | The end of the function `CatcherInit`. |
| 49 | `static void Walk(void) {` | The function `Walk` begins here. Walks one pixel to the side. |
| 50 | `if (!(RIOT.swcha & JOY_LEFT) && g_catcher_x != EDGE_LEFT)` | Is `!(RIOT.swcha & JOY_LEFT) && g_catcher_x != EDGE_LEFT` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed. `g_catcher_x`: Column of the catcher. `EDGE_LEFT` is `4`: Farthest left column. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 51 | `--g_catcher_x;` | Takes 1 away from `g_catcher_x`. `g_catcher_x`: Column of the catcher. |
| 52 | `if (!(RIOT.swcha & JOY_RIGHT) && g_catcher_x != EDGE_RIGHT)` | Is `!(RIOT.swcha & JOY_RIGHT) && g_catcher_x != EDGE_RIGHT` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed. `g_catcher_x`: Column of the catcher. `EDGE_RIGHT` is `148`: Farthest right column. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 53 | `++g_catcher_x;` | Adds 1 to `g_catcher_x`. `g_catcher_x`: Column of the catcher. |
| 54 | `g_catcher_art = ART_CATCHER + (g_catcher_x & 4) * 2;` | Puts `ART_CATCHER + (g_catcher_x & 4) * 2` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_CATCHER` is `8`: The catcher. `g_catcher_x`: Column of the catcher. `&` keeps only the bits that are 1 on both sides. |
| 55 | `}` | The end of the function `Walk`. |
| 61 | `static void __fastcall__ HopTo(unsigned char lane) {` | The function `HopTo` begins here. Hops to a lane. It gets the number `lane`: Number of the lane. |
| 62 | `g_catcher_lane = lane;` | Puts `lane` into `g_catcher_lane`. `g_catcher_lane`: Lane of the catcher. |
| 63 | `g_hop_wait = HOP_TIME;` | Puts `HOP_TIME` into `g_hop_wait`. `g_hop_wait`: Frames until the next hop. `HOP_TIME` is `12`: Frames from one hop to the next. |
| 64 | `SoundPlay(SOUND_HOP);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_HOP`. After that, the program goes on here. `SOUND_HOP` is `0`: A hop to the next lane. |
| 65 | `}` | The end of the function `HopTo`. |
| 70 | `static void Hop(void) {` | The function `Hop` begins here. Hops up or down if the player wants that. |
| 71 | `if (!(RIOT.swcha & JOY_UP) && g_catcher_lane)` | Is `!(RIOT.swcha & JOY_UP) && g_catcher_lane` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed. `g_catcher_lane`: Lane of the catcher. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 72 | `HopTo(g_catcher_lane - 1);` | Calls the function `HopTo`: Hops to a lane. It gets `g_catcher_lane - 1`. After that, the program goes on here. `g_catcher_lane`: Lane of the catcher. |
| 73 | `else if (!(RIOT.swcha & JOY_DOWN) && g_catcher_lane != LANE_GROUND)` | If not, one more question: is `!(RIOT.swcha & JOY_DOWN) && g_catcher_lane != LANE_GROUND` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed. `g_catcher_lane`: Lane of the catcher. `LANE_GROUND` is `7`: Number of the ground. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 74 | `HopTo(g_catcher_lane + 1);` | Calls the function `HopTo`: Hops to a lane. It gets `g_catcher_lane + 1`. After that, the program goes on here. `g_catcher_lane`: Lane of the catcher. |
| 75 | `}` | The end of the function `Hop`. |
| 77 | `void CatcherUpdate(void) {` | The function `CatcherUpdate` begins here. Moves the catcher, as the joystick says. |
| 78 | `Walk();` | Calls the function `Walk`: Walks one pixel to the side. After that, the program goes on here. |
| 79 | `if (g_hop_wait)` | Is `g_hop_wait` true? Then the next part runs. `g_hop_wait`: Frames until the next hop. |
| 80 | `--g_hop_wait;` | Takes 1 away from `g_hop_wait`. `g_hop_wait`: Frames until the next hop. |
| 81 | `else` | If not, the next part runs. |
| 82 | `Hop();` | Calls the function `Hop`: Hops up or down if the player wants that. After that, the program goes on here. |
| 83 | `}` | The end of the function `CatcherUpdate`. |
| 85 | `void CatcherHit(void) {` | The function `CatcherHit` begins here. Hits the catcher and takes one life. |
| 86 | `g_hit = HIT_TIME;` | Puts `HIT_TIME` into `g_hit`. `g_hit`: Frames until the hit catcher is gone, or 0. `HIT_TIME` is `80`: Frames in which the hit catcher is shown. |
| 87 | `--g_lives;` | Takes 1 away from `g_lives`. `g_lives`: Lives that are left. |
| 88 | `SoundPlay(SOUND_HIT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_HIT`. After that, the program goes on here. `SOUND_HIT` is `3`: A rock hits the catcher. |
| 89 | `}` | The end of the function `CatcherHit`. |
| 91 | `void CatcherShowHit(void) {` | The function `CatcherShowHit` begins here. Shows one frame of the hit catcher. |
| 92 | `--g_hit;` | Takes 1 away from `g_hit`. `g_hit`: Frames until the hit catcher is gone, or 0. |
| 93 | `g_catcher_art = ART_HIT;` | Puts `ART_HIT` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_HIT` is `24`: The catcher is hit. |
| 94 | `if (g_hit < HIT_TIME / 2)` | Is `g_hit < HIT_TIME / 2` true? Then the next part runs. `g_hit`: Frames until the hit catcher is gone, or 0. `HIT_TIME` is `80`: Frames in which the hit catcher is shown. |
| 95 | `g_catcher_art = ART_HIT + 8;` | Puts `ART_HIT + 8` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_HIT` is `24`: The catcher is hit. |
| 96 | `}` | The end of the function `CatcherShowHit`. |

#### File: [`catcher.h`](0x0021_hits/catcher.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef CATCHER_H
#define CATCHER_H

/** Frames until the hit catcher is gone, or 0. */
extern unsigned char g_hit;

/**
 * @brief Puts the catcher on the ground.
 */
void CatcherInit(void);

/**
 * @brief Moves the catcher, as the joystick says.
 */
void CatcherUpdate(void);

/**
 * @brief Hits the catcher and takes one life.
 */
void CatcherHit(void);

/**
 * @brief Shows one frame of the hit catcher.
 */
void CatcherShowHit(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef CATCHER_H` | Reads the rest of the file only if `CATCHER_H` is not known yet. So nothing is read twice. |
| 8 | `#define CATCHER_H` | Remembers that this file was read. From now on, `CATCHER_H` is known. |
| 11 | `extern unsigned char g_hit;` | The variable `g_hit`: Frames until the hit catcher is gone, or 0. It is made in another file. This line only says that it exists. |
| 16 | `void CatcherInit(void);` | Says that there is a function `CatcherInit`. Its code is in another file. Puts the catcher on the ground. |
| 21 | `void CatcherUpdate(void);` | Says that there is a function `CatcherUpdate`. Its code is in another file. Moves the catcher, as the joystick says. |
| 26 | `void CatcherHit(void);` | Says that there is a function `CatcherHit`. Its code is in another file. Hits the catcher and takes one life. |
| 31 | `void CatcherShowHit(void);` | Says that there is a function `CatcherShowHit`. Its code is in another file. Shows one frame of the hit catcher. |
| 33 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.s`](0x0021_hits/kernel.s)

```nasm
;
; FILE: kernel.s
;
; DESCRIPTION:
; Star Catch Kernel Functions. Draws the text, and below it one lane after
; the other while the beam moves. A scanline is 76 cycles long. Comments
; give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _g_kind_arts                                        ; first picture line of each kind
  .import   _g_kind_colors                                      ; color of each kind
  .import   _g_lane_kinds                                       ; kind of thing in each lane
  .import   _g_lane_xs                                          ; left edge of the thing in each lane
  .import   _BannerDraw                                         ; draws the text
  .export   _g_rock_size: abs                                   ; number of rocks in a lane, for NUSIZ1
  .export   _g_twinkle: abs                                     ; 0 or 8, it moves the pictures
  .export   _g_sky_color: abs                                   ; color of the sky
  .export   _g_catcher_x: abs                                   ; left edge of the catcher
  .export   _g_catcher_lane: abs                                ; lane of the catcher
  .export   _g_catcher_art: abs                                 ; first picture line of the catcher
  .export   PlaceSprite                                         ; places one object
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
LANE_COUNT                    = 8                               ; number of lanes, as in kernel.h
LANE_GROUND                   = 7                               ; number of the ground, as in kernel.h
LAST_LINE                     = 7                               ; last line of a picture
KIND_ROCK                     = 2                               ; kind of a lane with rocks, in kernel.h
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_CATCHER                 = $9C                             ; color of the catcher
COLOR_GROUND                  = $C4                             ; color of the ground

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_rock_size:
  .res      1                                                   ; number of rocks in a lane, for NUSIZ1
_g_twinkle:
  .res      1                                                   ; 0 or 8, it moves the pictures
_g_sky_color:
  .res      1                                                   ; color of the sky
_g_catcher_x:
  .res      1                                                   ; left edge of the catcher
_g_catcher_lane:
  .res      1                                                   ; lane of the catcher
_g_catcher_art:
  .res      1                                                   ; first picture line of the catcher
KERNEL_CATCHER:
  .res      2                                                   ; address of the catcher picture, or empty
KERNEL_THING:
  .res      2                                                   ; address of the picture in the lane
KERNEL_BACK:
  .res      1                                                   ; color behind the lane

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Sets the rough column and fine move of one object.
;
; @details Each turn of the loop is 5 cycles, or 15 pixels. What is left over
;          becomes a fine move of -8 to +7 pixels.
;
; @param   a  left edge in pixels, 0 to 159
; @param   x  0 or 1 sprite, 2 or 3 shot, 4 ball
; @retval  None
;
PlaceSprite:
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_CATCHER                                      ; use up 3 cycles (cycle 3)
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
; @brief   Puts the address of a picture into two bytes.
;
; @details A is the first line of the picture in g_art.
;
; @param   a        first line of the picture in g_art
; @param   address  two bytes that get the address
; @retval  None
;
  .macro    FindPicture address                                 ; begin of the macro
  clc                                                           ; clear carry for the add
  adc       #<_g_art                                            ; add low byte of the table
  sta       address                                             ; store low byte
  lda       #>_g_art                                            ; load high byte of the table
  adc       #0                                                  ; add carry
  sta       address+1                                           ; store high byte
  .endmacro                                                     ; end of the macro

;
; @brief   Draws the text and all lanes, 22 scanlines each.
;
; @details Two scanlines find the pictures. X is the lane. One scanline places
;          the star or the rock, and one moves it. Each line of the pictures
;          is two scanlines high.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear all fine moves
  lda       #COLOR_CATCHER                                      ; load color of the catcher
  sta       COLUP0                                              ; store color of the first sprite
  lda       #0                                                  ; load normal width
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_catcher_x                                        ; load left edge of the catcher
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  sta       CXCLR                                               ; clear touches, forget what has touched
  ldx       #0                                                  ; load first lane
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
KernelDraw_Lane:
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load empty picture
  sta       HMCLR                                               ; clear moves, or the catcher moves, too
  cpx       _g_catcher_lane                                     ; compare with lane of the catcher
  bne       KernelDraw_Catcher_Address                          ; branch if in another lane
  lda       _g_catcher_art                                      ; load first picture line of the catcher
KernelDraw_Catcher_Address:
  FindPicture KERNEL_CATCHER                                    ; store picture address, ART_EMPTY is 0
  ldy       _g_lane_kinds,x                                     ; load kind of thing in the lane
  lda       #0                                                  ; load size for one star
  cpy       #KIND_ROCK                                          ; compare with kind of the rocks
  bne       KernelDraw_Keep_Size                                ; branch if there are no rocks
  lda       _g_rock_size                                        ; load number of rocks
KernelDraw_Keep_Size:
  sta       NUSIZ1                                              ; store size of the second sprite (cycle 53)
  sta       WSYNC                                               ; wait for next scanline
  lda       _g_kind_colors,y                                    ; load color of the thing
  sta       COLUP1                                              ; store color of the second sprite
  lda       _g_kind_arts,y                                      ; load first picture line of the thing
  beq       KernelDraw_Thing_Address                            ; branch if the lane is empty
  ora       _g_twinkle                                          ; add 0 or 8 to twinkle
KernelDraw_Thing_Address:
  FindPicture KERNEL_THING                                      ; store picture address
  lda       _g_lane_xs,x                                        ; load left edge of the thing
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_CATCHER                                      ; use up 3 cycles (cycle 3)
  sec                                                           ; set carry for the subtract (cycle 5)
KernelDraw_Divide:
  sbc       #15                                                 ; subtract 15 pixels
  bcs       KernelDraw_Divide                                   ; branch until below 0
  .assert   >KernelDraw_Divide = >*, lderror, "crosses a page"  ; stop if the loop crosses a page
  eor       #7                                                  ; turn the rest into a fine move
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  sta       a:RESP1                                             ; set rough position (cycle 73 at most)
  sta       WSYNC                                               ; wait for next scanline
  sta       HMP1                                                ; store fine move
  ldy       #LAST_LINE                                          ; load last line of a picture
  lda       _g_sky_color                                        ; load color of the sky
  cpx       #LANE_GROUND                                        ; compare with lane of the ground
  bne       KernelDraw_Keep_Back                                ; branch if above the ground
  lda       #COLOR_GROUND                                       ; load color of the ground
KernelDraw_Keep_Back:
  sta       KERNEL_BACK                                         ; keep color behind the lane
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
KernelDraw_Line:
  sta       WSYNC                                               ; wait for next scanline
  lda       KERNEL_BACK                                         ; load color behind the lane
  sta       COLUBK                                              ; store background color (cycle 6)
  lda       (KERNEL_THING),y                                    ; load picture line of the thing
  sta       GRP1                                                ; store second sprite (cycle 14, before 22)
  lda       (KERNEL_CATCHER),y                                  ; load picture line of the catcher
  sta       GRP0                                                ; store first sprite (cycle 22, before 24)
  sta       WSYNC                                               ; wait for next scanline
  dey                                                           ; decrement picture line
  bpl       KernelDraw_Line                                     ; branch until the last line
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load black
  sta       COLUBK                                              ; store background color
  sta       GRP0                                                ; store first sprite
  sta       GRP1                                                ; store second sprite
  inx                                                           ; increment lane
  cpx       #LANE_COUNT                                         ; compare with number of lanes
  beq       KernelDraw_Done                                     ; branch if all lanes are done
  jmp       KernelDraw_Lane                                     ; jump to the next lane
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import _g_art` | Uses names that are made in other files: `g_art`. The compiler puts `_` in front of every name of C. `g_art`: All pictures, eight lines each, the bottom line first. |
| 17 | `.import _g_kind_arts` | Uses names that are made in other files: `g_kind_arts`. The compiler puts `_` in front of every name of C. `g_kind_arts`: First line of the picture of each kind of lane. |
| 18 | `.import _g_kind_colors` | Uses names that are made in other files: `g_kind_colors`. The compiler puts `_` in front of every name of C. `g_kind_colors`: Color of each kind of lane. |
| 19 | `.import _g_lane_kinds` | Uses names that are made in other files: `g_lane_kinds`. The compiler puts `_` in front of every name of C. `g_lane_kinds`: What is in each lane, such as KIND_STAR. |
| 20 | `.import _g_lane_xs` | Uses names that are made in other files: `g_lane_xs`. The compiler puts `_` in front of every name of C. `g_lane_xs`: Column of the star or the rock in each lane, 0 to 159. |
| 21 | `.import _BannerDraw` | Uses names that are made in other files: `BannerDraw`. The compiler puts `_` in front of every name of C. `BannerDraw`: Draws the text, 8 scanlines high. |
| 22 | `.export _g_rock_size: abs` | Lets the other files use: `g_rock_size`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_rock_size`: Number of rocks in a lane, for NUSIZ1. |
| 23 | `.export _g_twinkle: abs` | Lets the other files use: `g_twinkle`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_twinkle`: 0 or 8, it moves the pictures. |
| 24 | `.export _g_sky_color: abs` | Lets the other files use: `g_sky_color`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_sky_color`: Color of the sky. |
| 25 | `.export _g_catcher_x: abs` | Lets the other files use: `g_catcher_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_catcher_x`: Left edge of the catcher. |
| 26 | `.export _g_catcher_lane: abs` | Lets the other files use: `g_catcher_lane`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_catcher_lane`: Lane of the catcher. |
| 27 | `.export _g_catcher_art: abs` | Lets the other files use: `g_catcher_art`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_catcher_art`: First picture line of the catcher. |
| 28 | `.export PlaceSprite` | Lets the other files use: `PlaceSprite`. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 29 | `.export _KernelDraw` | Lets the other files use: `KernelDraw`. The compiler puts `_` in front of every name of C. `KernelDraw`: Draws the text and all lanes, 22 scanlines each. |
| 34 | `LANE_COUNT = 8` | From now on, `LANE_COUNT` means `8`. Number of lanes, as in kernel.h. It needs no memory. |
| 35 | `LANE_GROUND = 7` | From now on, `LANE_GROUND` means `7`. Number of the ground, as in kernel.h. It needs no memory. |
| 36 | `LAST_LINE = 7` | From now on, `LAST_LINE` means `7`. Last line of a picture. It needs no memory. |
| 37 | `KIND_ROCK = 2` | From now on, `KIND_ROCK` means `2`. Kind of a lane with rocks, in kernel.h. It needs no memory. |
| 38 | `BLANK_ON = 2` | From now on, `BLANK_ON` means `2`. Value that blanks the screen. It needs no memory. |
| 39 | `COLOR_CATCHER = $9C` | From now on, `COLOR_CATCHER` means `$9C`. Color of the catcher. It needs no memory. |
| 40 | `COLOR_GROUND = $C4` | From now on, `COLOR_GROUND` means `$C4`. Color of the ground. It needs no memory. |
| 46 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 47 | `_g_rock_size:` | `g_rock_size` is the name of this place in the memory. Number of rocks in a lane, for NUSIZ1. |
| 48 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 49 | `_g_twinkle:` | `g_twinkle` is the name of this place in the memory. 0 or 8, it moves the pictures. |
| 50 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 51 | `_g_sky_color:` | `g_sky_color` is the name of this place in the memory. Color of the sky. |
| 52 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 53 | `_g_catcher_x:` | `g_catcher_x` is the name of this place in the memory. Left edge of the catcher. |
| 54 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 55 | `_g_catcher_lane:` | `g_catcher_lane` is the name of this place in the memory. Lane of the catcher. |
| 56 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 57 | `_g_catcher_art:` | `g_catcher_art` is the name of this place in the memory. First picture line of the catcher. |
| 58 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 59 | `KERNEL_CATCHER:` | `KERNEL_CATCHER` is the name of this place in the memory. Address of the catcher picture, or empty. |
| 60 | `.res 2` | Keeps 2 bytes of the RAM free for it. |
| 61 | `KERNEL_THING:` | `KERNEL_THING` is the name of this place in the memory. Address of the picture in the lane. |
| 62 | `.res 2` | Keeps 2 bytes of the RAM free for it. |
| 63 | `KERNEL_BACK:` | `KERNEL_BACK` is the name of this place in the memory. Color behind the lane. |
| 64 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 71 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 83 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 84 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 85 | `bit KERNEL_CATCHER` | Reads `KERNEL_CATCHER`, but does nothing with it. `KERNEL_CATCHER`: Address of the catcher picture, or empty. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 86 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 87 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 89. |
| 88 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 89 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 87. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 90 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 91 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 92 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 93 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 94 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 95 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 96 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 97 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 98 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 99 | `rts` | Goes back to the place that has called this function. |
| 110 | `.macro FindPicture address` | A macro with the name `FindPicture` begins here. Puts the address of a picture into two bytes. It gets: `address`. |
| 111 | `clc` | Sets the carry to 0. `adc` needs this, or its result could be 1 too big. |
| 112 | `adc #<_g_art` | Adds the low byte of the address of `g_art` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_art`: All pictures, eight lines each, the bottom line first. |
| 113 | `sta address` | Stores A in `address`. A keeps its number. |
| 114 | `lda #>_g_art` | Loads the high byte of the address of `g_art` into A. `g_art`: All pictures, eight lines each, the bottom line first. |
| 115 | `adc #0` | Adds the number `0` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. There is nothing to add but the carry from the low byte. |
| 116 | `sta address+1` | Stores A in `address+1`. A keeps its number. |
| 117 | `.endmacro` | The end of the macro. |
| 129 | `_KernelDraw:` | The function `KernelDraw` begins here. Draws the text and all lanes, 22 scanlines each. |
| 130 | `lda #0` | Loads the number `0` into A. |
| 131 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 132 | `jsr _BannerDraw` | Calls `BannerDraw`. After that, the program goes on in the next line. `BannerDraw`: Draws the text, 8 scanlines high. |
| 133 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. Old fine moves would be done again with the next `HMOVE`. |
| 134 | `lda #COLOR_CATCHER` | Loads the number `COLOR_CATCHER` into A. `COLOR_CATCHER`: Color of the catcher. |
| 135 | `sta COLUP0` | Stores A in `COLUP0`. A keeps its number. `COLUP0` belongs to the TIA: it is the color of the first sprite and its shot. |
| 136 | `lda #0` | Loads the number `0` into A. |
| 137 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 138 | `lda _g_catcher_x` | Loads `g_catcher_x` into A. `g_catcher_x`: Left edge of the catcher. |
| 139 | `ldx #0` | Loads the number `0` into X. |
| 140 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 141 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 142 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 143 | `sta CXCLR` | Stores A in `CXCLR`. A keeps its number. `CXCLR` belongs to the TIA: it forgets everything that has touched. In short: forget what has touched. From now on, new touches are counted. |
| 144 | `ldx #0` | Loads the number `0` into X. |
| 145 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 146 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 147 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 148 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 149 | `KernelDraw_Lane:` | `KernelDraw_Lane` is a name for this place. The program jumps here from line 217. |
| 150 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 151 | `lda #0` | Loads the number `0` into A. |
| 152 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. In short: or the catcher moves, too. Old fine moves would be done again with the next `HMOVE`. |
| 153 | `cpx _g_catcher_lane` | Compares X with `g_catcher_lane`. X does not change. The chip remembers whether both are the same. `g_catcher_lane`: Lane of the catcher. |
| 154 | `bne KernelDraw_Catcher_Address` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Catcher_Address`. That is line 156. If not, it goes on below. |
| 155 | `lda _g_catcher_art` | Loads `g_catcher_art` into A. `g_catcher_art`: First picture line of the catcher. |
| 156 | `KernelDraw_Catcher_Address:` | `KernelDraw_Catcher_Address` is a name for this place. The program jumps here from line 154. |
| 157 | `FindPicture KERNEL_CATCHER` | Puts all lines of the macro `FindPicture` here, as if they stood in this place. It gets `KERNELCATCHER`. Puts the address of a picture into two bytes. In short: ART_EMPTY is 0. |
| 158 | `ldy _g_lane_kinds,x` | Loads entry number X of the table `g_lane_kinds` into Y. `g_lane_kinds`: What is in each lane, such as KIND_STAR. |
| 159 | `lda #0` | Loads the number `0` into A. |
| 160 | `cpy #KIND_ROCK` | Compares Y with the number `KIND_ROCK`. Y does not change. The chip remembers whether both are the same. `KIND_ROCK`: Kind of a lane with rocks, in kernel.h. |
| 161 | `bne KernelDraw_Keep_Size` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Keep_Size`. That is line 163. If not, it goes on below. |
| 162 | `lda _g_rock_size` | Loads `g_rock_size` into A. `g_rock_size`: Number of rocks in a lane, for NUSIZ1. |
| 163 | `KernelDraw_Keep_Size:` | `KernelDraw_Keep_Size` is a name for this place. The program jumps here from line 161. |
| 164 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. It is done at cycle 53 of the scanline. |
| 165 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 166 | `lda _g_kind_colors,y` | Loads entry number Y of the table `g_kind_colors` into A. `g_kind_colors`: Color of each kind of lane. |
| 167 | `sta COLUP1` | Stores A in `COLUP1`. A keeps its number. `COLUP1` belongs to the TIA: it is the color of the second sprite. |
| 168 | `lda _g_kind_arts,y` | Loads entry number Y of the table `g_kind_arts` into A. `g_kind_arts`: First line of the picture of each kind of lane. |
| 169 | `beq KernelDraw_Thing_Address` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Thing_Address`. That is line 171. If not, it goes on below. |
| 170 | `ora _g_twinkle` | Turns on those bits of A that are 1 in `g_twinkle`. The others stay as they are. `g_twinkle`: 0 or 8, it moves the pictures. |
| 171 | `KernelDraw_Thing_Address:` | `KernelDraw_Thing_Address` is a name for this place. The program jumps here from line 169. |
| 172 | `FindPicture KERNEL_THING` | Puts all lines of the macro `FindPicture` here, as if they stood in this place. It gets `KERNELTHING`. Puts the address of a picture into two bytes. |
| 173 | `lda _g_lane_xs,x` | Loads entry number X of the table `g_lane_xs` into A. `g_lane_xs`: Column of the star or the rock in each lane, 0 to 159. |
| 174 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 175 | `bit KERNEL_CATCHER` | Reads `KERNEL_CATCHER`, but does nothing with it. `KERNEL_CATCHER`: Address of the catcher picture, or empty. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 176 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 177 | `KernelDraw_Divide:` | `KernelDraw_Divide` is a name for this place. The program jumps here from line 179. |
| 178 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 179 | `bcs KernelDraw_Divide` | If the carry is 1, the program jumps to `KernelDraw_Divide`. That is line 177. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 180 | `.assert >KernelDraw_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 181 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 182 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 183 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 184 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 185 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 186 | `sta a:RESP1` | Stores A in `RESP1`. A keeps its number. `RESP1` belongs to the TIA: the second sprite gets the place where the beam is at this moment. It is done at cycle 73 of the scanline. `a:` makes the instruction one byte longer, so it takes 4 cycles, as many as in `PlaceSprite`. Then both place a sprite in the same way. |
| 187 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 188 | `sta HMP1` | Stores A in `HMP1`. A keeps its number. `HMP1` belongs to the TIA: it holds the fine move of the second sprite, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 189 | `ldy #LAST_LINE` | Loads the number `LAST_LINE` into Y. `LAST_LINE`: Last line of a picture. |
| 190 | `lda _g_sky_color` | Loads `g_sky_color` into A. `g_sky_color`: Color of the sky. |
| 191 | `cpx #LANE_GROUND` | Compares X with the number `LANE_GROUND`. X does not change. The chip remembers whether both are the same. `LANE_GROUND`: Number of the ground, as in kernel.h. |
| 192 | `bne KernelDraw_Keep_Back` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Keep_Back`. That is line 194. If not, it goes on below. |
| 193 | `lda #COLOR_GROUND` | Loads the number `COLOR_GROUND` into A. `COLOR_GROUND`: Color of the ground. |
| 194 | `KernelDraw_Keep_Back:` | `KernelDraw_Keep_Back` is a name for this place. The program jumps here from line 192. |
| 195 | `sta KERNEL_BACK` | Stores A in `KERNEL_BACK`. A keeps its number. `KERNEL_BACK`: Color behind the lane. |
| 196 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 197 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 198 | `KernelDraw_Line:` | `KernelDraw_Line` is a name for this place. The program jumps here from line 208. |
| 199 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 200 | `lda KERNEL_BACK` | Loads `KERNEL_BACK` into A. `KERNEL_BACK`: Color behind the lane. |
| 201 | `sta COLUBK` | Stores A in `COLUBK`. A keeps its number. `COLUBK` belongs to the TIA: it is the color of the background. It is done at cycle 6 of the scanline. |
| 202 | `lda (KERNEL_THING),y` | Loads the byte number Y behind the address that stands in `KERNEL_THING` into A. `KERNEL_THING`: Address of the picture in the lane. |
| 203 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 14 of the scanline, and it must be done before cycle 22. |
| 204 | `lda (KERNEL_CATCHER),y` | Loads the byte number Y behind the address that stands in `KERNEL_CATCHER` into A. `KERNEL_CATCHER`: Address of the catcher picture, or empty. |
| 205 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 22 of the scanline, and it must be done before cycle 24. |
| 206 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 207 | `dey` | Takes 1 away from Y. The chip remembers whether the result is 0 or below 0. |
| 208 | `bpl KernelDraw_Line` | If the last result was not below 0, the program jumps to `KernelDraw_Line`. That is line 198. If not, it goes on below. |
| 209 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 210 | `lda #0` | Loads the number `0` into A. |
| 211 | `sta COLUBK` | Stores A in `COLUBK`. A keeps its number. `COLUBK` belongs to the TIA: it is the color of the background. |
| 212 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 213 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 214 | `inx` | Adds 1 to X. |
| 215 | `cpx #LANE_COUNT` | Compares X with the number `LANE_COUNT`. X does not change. The chip remembers whether both are the same. `LANE_COUNT`: Number of lanes, as in kernel.h. |
| 216 | `beq KernelDraw_Done` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Done`. That is line 218. If not, it goes on below. |
| 217 | `jmp KernelDraw_Lane` | The program jumps to `KernelDraw_Lane`, always. That is line 149. |
| 218 | `KernelDraw_Done:` | `KernelDraw_Done` is a name for this place. The program jumps here from line 216. |
| 219 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 220 | `lda #BLANK_ON` | Loads the number `BLANK_ON` into A. `BLANK_ON`: Value that blanks the screen. |
| 221 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 222 | `rts` | Goes back to the place that has called this function. |

#### File: [`lanes.c`](0x0021_hits/lanes.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "lanes.h"
#include "kernel.h"
#include "random.h"
#include "score.h"
#include "sound.h"

/** Lanes with a star, one bit for each. Bit 0 is the top lane. */
#define STAR_LANES 0x2A
/** Number of the stars. */
#define STAR_COUNT 3
/** Width of the screen in pixels. */
#define SCREEN_WIDTH 160
/** Pixels from the catcher to the first of the new rocks. */
#define ROCK_ROOM 48
/** Points for a star. */
#define STAR_POINTS 0x10
/** Points for the last star of a level. */
#define LAST_POINTS 0x50

/** Stars that are left in this level. */
unsigned char g_stars;
/** What is in each lane, such as KIND_STAR. */
unsigned char g_lane_kinds[LANE_COUNT];
/** Column of the star or the rock in each lane. */
unsigned char g_lane_xs[LANE_COUNT];
/** Part of a pixel that each lane has moved, in 1/256. */
static unsigned char g_lane_parts[LANE_COUNT];
/** Lane that is filled next, or LANE_GROUND if all are full. */
static unsigned char g_fill_lane;
/** Lanes that get a star. Bit 0 is for the next lane. */
static unsigned char g_fill_set;

/** Speed of each lane, in 1/256 pixels in a frame. */
static const unsigned char g_speeds[] = {
    135, 70, 110, 55, 120, 85, 45};
/** Pixels to add for one step of each lane. 255 is 1 to the left. */
static const unsigned char g_steps[] = {1, 255, 255, 1, 255, 1, 1};

void LanesFill(void) {
    if (g_fill_lane == LANE_GROUND)
        return;
    g_lane_kinds[g_fill_lane] = KIND_ROCK - (g_fill_set & 1);
    g_lane_xs[g_fill_lane] = Random() >> 1;
    g_fill_set >>= 1;
    ++g_fill_lane;
}

void LanesInit(void) {
    g_stars = STAR_COUNT;
    g_fill_lane = 0;
    g_fill_set = STAR_LANES;
}

/**
 * @brief Moves one lane one pixel. Things that leave the screen on
 *        one side come back on the other side.
 * @param lane Number of the lane.
 */
static void __fastcall__ MoveLane(unsigned char lane) {
    unsigned char x = g_lane_xs[lane] + g_steps[lane];
    if (x == SCREEN_WIDTH)
        x = 0;
    if (x > SCREEN_WIDTH)
        x = SCREEN_WIDTH - 1;
    g_lane_xs[lane] = x;
}

void LanesUpdate(void) {
    unsigned char lane;
    unsigned char before;
    for (lane = 0; lane != LANE_GROUND; ++lane) {
        before = g_lane_parts[lane];
        g_lane_parts[lane] += g_speeds[lane];
        if (g_lane_parts[lane] < before)
            MoveLane(lane);
    }
}

/**
 * @brief Puts rocks into the lane of the catcher, far from it.
 */
static void PutRocks(void) {
    unsigned char x = g_catcher_x + ROCK_ROOM;
    if (x >= SCREEN_WIDTH)
        x -= SCREEN_WIDTH;
    g_lane_xs[g_catcher_lane] = x;
    g_lane_kinds[g_catcher_lane] = KIND_ROCK;
}

void LanesTakeStar(void) {
    PutRocks();
    --g_stars;
    ScoreAdd(g_stars ? STAR_POINTS : LAST_POINTS);
    SoundPlay(g_stars ? SOUND_STAR : SOUND_LAST);
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "lanes.h"` | Brings in `lanes.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#define STAR_LANES 0x2A` | From now on, `STAR_LANES` means `0x2A`. Lanes with a star, one bit for each. It needs no memory. |
| 16 | `#define STAR_COUNT 3` | From now on, `STAR_COUNT` means `3`. Number of the stars. It needs no memory. |
| 18 | `#define SCREEN_WIDTH 160` | From now on, `SCREEN_WIDTH` means `160`. Width of the screen in pixels. It needs no memory. |
| 20 | `#define ROCK_ROOM 48` | From now on, `ROCK_ROOM` means `48`. Pixels from the catcher to the first of the new rocks. It needs no memory. |
| 22 | `#define STAR_POINTS 0x10` | From now on, `STAR_POINTS` means `0x10`. Points for a star. It needs no memory. |
| 24 | `#define LAST_POINTS 0x50` | From now on, `LAST_POINTS` means `0x50`. Points for the last star of a level. It needs no memory. |
| 27 | `unsigned char g_stars;` | The variable `g_stars`: Stars that are left in this level. It lies in the RAM. |
| 29 | `unsigned char g_lane_kinds[LANE_COUNT];` | The table `g_lane_kinds`: What is in each lane, such as KIND_STAR. It lies in the RAM. |
| 31 | `unsigned char g_lane_xs[LANE_COUNT];` | The table `g_lane_xs`: Column of the star or the rock in each lane. It lies in the RAM. |
| 33 | `static unsigned char g_lane_parts[LANE_COUNT];` | The table `g_lane_parts`: Part of a pixel that each lane has moved, in 1/256. It lies in the RAM. Only this file can use it. |
| 35 | `static unsigned char g_fill_lane;` | The variable `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full. It lies in the RAM. Only this file can use it. |
| 37 | `static unsigned char g_fill_set;` | The variable `g_fill_set`: Lanes that get a star. It lies in the RAM. Only this file can use it. |
| 40 | `static const unsigned char g_speeds[] = {` | The table `g_speeds`: Speed of each lane, in 1/256 pixels in a frame. It never changes, so it lies in the ROM. Only this file can use it. |
| 41 | `135, 70, 110, 55, 120, 85, 45};` | The numbers in this line are for lane 0: `135`, lane 1: `70`, lane 2: `110`, lane 3: `55`, lane 4: `120`, lane 5: `85`, lane 6: `45`. |
| 43 | `static const unsigned char g_steps[] = {1, 255, 255, 1, 255, 1, 1};` | The table `g_steps`: Pixels to add for one step of each lane. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for lane 0: `1`, lane 1: `255`, lane 2: `255`, lane 3: `1`, lane 4: `255`, lane 5: `1`, lane 6: `1`. |
| 45 | `void LanesFill(void) {` | The function `LanesFill` begins here. Fills the next lane with a star or with rocks. |
| 46 | `if (g_fill_lane == LANE_GROUND)` | Is `g_fill_lane == LANE_GROUND` true? Then the next part runs. `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full. `LANE_GROUND` is `7`: Number of the ground. `==` asks if both sides are the same. |
| 47 | `return;` | Leaves the function now. |
| 48 | `g_lane_kinds[g_fill_lane] = KIND_ROCK - (g_fill_set & 1);` | Puts `KIND_ROCK - (g_fill_set & 1)` into `g_lane_kinds[g_fill_lane]`. `g_lane_kinds`: What is in each lane, such as KIND_STAR. `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full. `KIND_ROCK` is `2`: Rocks are in the lane. `g_fill_set`: Lanes that get a star. `&` keeps only the bits that are 1 on both sides. |
| 49 | `g_lane_xs[g_fill_lane] = Random() >> 1;` | Puts `Random() >> 1` into `g_lane_xs[g_fill_lane]`. `g_lane_xs`: Column of the star or the rock in each lane. `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full. `Random`: Makes the next random number. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 50 | `g_fill_set >>= 1;` | Moves all bits of `g_fill_set` to the right, `1` places. `g_fill_set`: Lanes that get a star. `>=` means: bigger, or the same. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 51 | `++g_fill_lane;` | Adds 1 to `g_fill_lane`. `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full. |
| 52 | `}` | The end of the function `LanesFill`. |
| 54 | `void LanesInit(void) {` | The function `LanesInit` begins here. Gets ready to fill the lanes. |
| 55 | `g_stars = STAR_COUNT;` | Puts `STAR_COUNT` into `g_stars`. `g_stars`: Stars that are left in this level. `STAR_COUNT` is `3`: Number of the stars. |
| 56 | `g_fill_lane = 0;` | Puts `0` into `g_fill_lane`. `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full. |
| 57 | `g_fill_set = STAR_LANES;` | Puts `STAR_LANES` into `g_fill_set`. `g_fill_set`: Lanes that get a star. `STAR_LANES` is `0x2A`: Lanes with a star, one bit for each. |
| 58 | `}` | The end of the function `LanesInit`. |
| 65 | `static void __fastcall__ MoveLane(unsigned char lane) {` | The function `MoveLane` begins here. Moves one lane one pixel. It gets the number `lane`: Number of the lane. |
| 66 | `unsigned char x = g_lane_xs[lane] + g_steps[lane];` | Makes a small variable `x` for this function only, and puts `g_lane_xs[lane] + g_steps[lane]` into it. `g_lane_xs`: Column of the star or the rock in each lane. `g_steps`: Pixels to add for one step of each lane. |
| 67 | `if (x == SCREEN_WIDTH)` | Is `x == SCREEN_WIDTH` true? Then the next part runs. `SCREEN_WIDTH` is `160`: Width of the screen in pixels. `==` asks if both sides are the same. |
| 68 | `x = 0;` | Puts `0` into `x`. |
| 69 | `if (x > SCREEN_WIDTH)` | Is `x > SCREEN_WIDTH` true? Then the next part runs. `SCREEN_WIDTH` is `160`: Width of the screen in pixels. |
| 70 | `x = SCREEN_WIDTH - 1;` | Puts `SCREEN_WIDTH - 1` into `x`. `SCREEN_WIDTH` is `160`: Width of the screen in pixels. |
| 71 | `g_lane_xs[lane] = x;` | Puts `x` into `g_lane_xs[lane]`. `g_lane_xs`: Column of the star or the rock in each lane. |
| 72 | `}` | The end of the function `MoveLane`. |
| 74 | `void LanesUpdate(void) {` | The function `LanesUpdate` begins here. Moves the stars and the rocks in all lanes. |
| 75 | `unsigned char lane;` | Makes a small variable `lane` for this function only. |
| 76 | `unsigned char before;` | Makes a small variable `before` for this function only. |
| 77 | `for (lane = 0; lane != LANE_GROUND; ++lane) {` | A loop. It begins with `lane = 0`. It goes on while `lane != LANE_GROUND` is true, and does `++lane` after each round. `LANE_GROUND` is `7`: Number of the ground. `!=` asks if both sides are different. |
| 78 | `before = g_lane_parts[lane];` | Puts `g_lane_parts[lane]` into `before`. `g_lane_parts`: Part of a pixel that each lane has moved, in 1/256. |
| 79 | `g_lane_parts[lane] += g_speeds[lane];` | Adds `g_speeds[lane]` to `g_lane_parts[lane]`. `g_lane_parts`: Part of a pixel that each lane has moved, in 1/256. `g_speeds`: Speed of each lane, in 1/256 pixels in a frame. |
| 80 | `if (g_lane_parts[lane] < before)` | Is `g_lane_parts[lane] < before` true? Then the next part runs. `g_lane_parts`: Part of a pixel that each lane has moved, in 1/256. |
| 81 | `MoveLane(lane);` | Calls the function `MoveLane`: Moves one lane one pixel. It gets `lane`. After that, the program goes on here. |
| 82 | `}` | The end of the loop, back to its beginning. |
| 83 | `}` | The end of the function `LanesUpdate`. |
| 88 | `static void PutRocks(void) {` | The function `PutRocks` begins here. Puts rocks into the lane of the catcher, far from it. |
| 89 | `unsigned char x = g_catcher_x + ROCK_ROOM;` | Makes a small variable `x` for this function only, and puts `g_catcher_x + ROCK_ROOM` into it. `g_catcher_x`: Column of the catcher. `ROCK_ROOM` is `48`: Pixels from the catcher to the first of the new rocks. |
| 90 | `if (x >= SCREEN_WIDTH)` | Is `x >= SCREEN_WIDTH` true? Then the next part runs. `SCREEN_WIDTH` is `160`: Width of the screen in pixels. `>=` means: bigger, or the same. |
| 91 | `x -= SCREEN_WIDTH;` | Takes `SCREEN_WIDTH` away from `x`. `SCREEN_WIDTH` is `160`: Width of the screen in pixels. |
| 92 | `g_lane_xs[g_catcher_lane] = x;` | Puts `x` into `g_lane_xs[g_catcher_lane]`. `g_lane_xs`: Column of the star or the rock in each lane. `g_catcher_lane`: Lane of the catcher. |
| 93 | `g_lane_kinds[g_catcher_lane] = KIND_ROCK;` | Puts `KIND_ROCK` into `g_lane_kinds[g_catcher_lane]`. `g_lane_kinds`: What is in each lane, such as KIND_STAR. `g_catcher_lane`: Lane of the catcher. `KIND_ROCK` is `2`: Rocks are in the lane. |
| 94 | `}` | The end of the function `PutRocks`. |
| 96 | `void LanesTakeStar(void) {` | The function `LanesTakeStar` begins here. Takes the star out of the lane of the catcher. |
| 97 | `PutRocks();` | Calls the function `PutRocks`: Puts rocks into the lane of the catcher, far from it. After that, the program goes on here. |
| 98 | `--g_stars;` | Takes 1 away from `g_stars`. `g_stars`: Stars that are left in this level. |
| 99 | `ScoreAdd(g_stars ? STAR_POINTS : LAST_POINTS);` | Calls the function `ScoreAdd`: Adds points. It gets `g_stars ? STAR_POINTS : LAST_POINTS`. After that, the program goes on here. `g_stars`: Stars that are left in this level. `STAR_POINTS` is `0x10`: Points for a star. `LAST_POINTS` is `0x50`: Points for the last star of a level. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 100 | `SoundPlay(g_stars ? SOUND_STAR : SOUND_LAST);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `g_stars ? SOUND_STAR : SOUND_LAST`. After that, the program goes on here. `g_stars`: Stars that are left in this level. `SOUND_STAR` is `1`: A star. `SOUND_LAST` is `2`: The last star of a level. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 101 | `}` | The end of the function `LanesTakeStar`. |

#### File: [`lanes.h`](0x0021_hits/lanes.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef LANES_H
#define LANES_H

/** Stars that are left in this level. */
extern unsigned char g_stars;

/**
 * @brief Gets ready to fill the lanes.
 */
void LanesInit(void);

/**
 * @brief Fills the next lane with a star or with rocks. Call it in
 *        each frame. All at once would take too long.
 */
void LanesFill(void);

/**
 * @brief Moves the stars and the rocks in all lanes.
 */
void LanesUpdate(void);

/**
 * @brief Takes the star out of the lane of the catcher. Rocks come
 *        in its place.
 */
void LanesTakeStar(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef LANES_H` | Reads the rest of the file only if `LANES_H` is not known yet. So nothing is read twice. |
| 8 | `#define LANES_H` | Remembers that this file was read. From now on, `LANES_H` is known. |
| 11 | `extern unsigned char g_stars;` | The variable `g_stars`: Stars that are left in this level. It is made in another file. This line only says that it exists. |
| 16 | `void LanesInit(void);` | Says that there is a function `LanesInit`. Its code is in another file. Gets ready to fill the lanes. |
| 22 | `void LanesFill(void);` | Says that there is a function `LanesFill`. Its code is in another file. Fills the next lane with a star or with rocks. |
| 27 | `void LanesUpdate(void);` | Says that there is a function `LanesUpdate`. Its code is in another file. Moves the stars and the rocks in all lanes. |
| 33 | `void LanesTakeStar(void);` | Says that there is a function `LanesTakeStar`. Its code is in another file. Takes the star out of the lane of the catcher. |
| 35 | `#endif` | The end of `#ifndef`. |

#### File: [`score.c`](0x0021_hits/score.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "decimal.h"
#include "score.h"
#include "sound.h"

/** Most lives, because there is only one digit for them. */
#define LIVES_MOST 9
/** The digit with the thousands. */
#define THOUSANDS 0xF0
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
 * @brief Gives one more life.
 */
static void AddLife(void) {
    if (g_lives != LIVES_MOST)
        ++g_lives;
    SoundPlay(SOUND_LIFE);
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
    if (!(g_score[1] & 0x0F))
        AddLife();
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
| 9 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#define LIVES_MOST 9` | From now on, `LIVES_MOST` means `9`. Most lives, because there is only one digit for them. It needs no memory. |
| 14 | `#define THOUSANDS 0xF0` | From now on, `THOUSANDS` means `0xF0`. The digit with the thousands. It needs no memory. |
| 16 | `#define DIGITS_FULL 0x99` | From now on, `DIGITS_FULL` means `0x99`. Two digits that cannot grow. It needs no memory. |
| 19 | `unsigned char g_score[2];` | The table `g_score`: Last two digits of the score, and first two digits. It lies in the RAM. |
| 21 | `unsigned char g_best[2];` | The table `g_best`: The best score since the console was switched on. It lies in the RAM. |
| 23 | `unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It lies in the RAM. |
| 25 | `unsigned char g_level;` | The variable `g_level`: Number of the level, two digits. It lies in the RAM. |
| 27 | `void ScoreInit(void) {` | The function `ScoreInit` begins here. Sets the score to 0 and fills up the lives. |
| 28 | `g_score[0] = 0;` | Puts `0` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 29 | `g_score[1] = 0;` | Puts `0` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. |
| 30 | `g_level = 0;` | Puts `0` into `g_level`. `g_level`: Number of the level, two digits. |
| 31 | `g_lives = LIVES_START;` | Puts `LIVES_START` into `g_lives`. `g_lives`: Lives that are left. `LIVES_START` is `3`: Lives at the start of a game. |
| 32 | `}` | The end of the function `ScoreInit`. |
| 37 | `static void AddLife(void) {` | The function `AddLife` begins here. Gives one more life. |
| 38 | `if (g_lives != LIVES_MOST)` | Is `g_lives != LIVES_MOST` true? Then the next part runs. `g_lives`: Lives that are left. `LIVES_MOST` is `9`: Most lives, because there is only one digit for them. `!=` asks if both sides are different. |
| 39 | `++g_lives;` | Adds 1 to `g_lives`. `g_lives`: Lives that are left. |
| 40 | `SoundPlay(SOUND_LIFE);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_LIFE`. After that, the program goes on here. `SOUND_LIFE` is `4`: One more life. |
| 41 | `}` | The end of the function `AddLife`. |
| 46 | `static void AddHundred(void) {` | The function `AddHundred` begins here. Adds 1 to the first two digits of the score. |
| 47 | `if (g_score[1] == DIGITS_FULL) {` | Is `g_score[1] == DIGITS_FULL` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. `==` asks if both sides are the same. |
| 48 | `g_score[0] = DIGITS_FULL;` | Puts `DIGITS_FULL` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. |
| 49 | `return;` | Leaves the function now. |
| 50 | `}` | The end of this part. |
| 51 | `g_decimal = g_score[1];` | Puts `g_score[1]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 52 | `g_score[1] = DecimalAdd(1);` | Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 53 | `if (!(g_score[1] & 0x0F))` | Is `!(g_score[1] & 0x0F)` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 54 | `AddLife();` | Calls the function `AddLife`: Gives one more life. After that, the program goes on here. |
| 55 | `}` | The end of the function `AddHundred`. |
| 57 | `void __fastcall__ ScoreAdd(unsigned char points) {` | The function `ScoreAdd` begins here. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 58 | `g_decimal = g_score[0];` | Puts `g_score[0]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 59 | `points = DecimalAdd(points);` | Puts `DecimalAdd(points)` into `points`. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 60 | `if (points < g_score[0]) {` | Is `points < g_score[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. |
| 61 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 62 | `AddHundred();` | Calls the function `AddHundred`: Adds 1 to the first two digits of the score. After that, the program goes on here. |
| 63 | `return;` | Leaves the function now. |
| 64 | `}` | The end of this part. |
| 65 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 66 | `}` | The end of the function `ScoreAdd`. |
| 68 | `void ScoreKeep(void) {` | The function `ScoreKeep` begins here. Keeps the score if it is the best one. |
| 69 | `if (g_score[1] < g_best[1])` | Is `g_score[1] < g_best[1]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `g_best`: The best score since the console was switched on. |
| 70 | `return;` | Leaves the function now. |
| 71 | `if (g_score[1] == g_best[1] && g_score[0] < g_best[0])` | Is `g_score[1] == g_best[1] && g_score[0] < g_best[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `g_best`: The best score since the console was switched on. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 72 | `return;` | Leaves the function now. |
| 73 | `g_best[0] = g_score[0];` | Puts `g_score[0]` into `g_best[0]`. `g_best`: The best score since the console was switched on. `g_score`: Last two digits of the score, and first two digits. |
| 74 | `g_best[1] = g_score[1];` | Puts `g_score[1]` into `g_best[1]`. `g_best`: The best score since the console was switched on. `g_score`: Last two digits of the score, and first two digits. |
| 75 | `}` | The end of the function `ScoreKeep`. |

#### File: [`art.c`](0x0021_hits/art.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "art.h"

/** All pictures, eight lines each, the bottom line first. */
const unsigned char g_art[] = {
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x66, 0x24, 0x3C, 0x18, 0x7E, 0x99, 0x3C, 0x18,
    0x18, 0x3C, 0x3C, 0x18, 0x7E, 0x5A, 0x3C, 0x18,
    0x99, 0x5A, 0x3C, 0x18, 0x18, 0x00, 0x3C, 0x18,
    0xFF, 0x3C, 0x18, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x42, 0x66, 0x3C, 0x7E, 0xFF, 0x18, 0x18, 0x18,
    0x00, 0x24, 0x3C, 0x3C, 0x7E, 0x18, 0x18, 0x00,
    0x38, 0x7E, 0xDF, 0xFF, 0xFB, 0xBF, 0x7E, 0x1C,
    0x1C, 0x7E, 0xFB, 0xBF, 0xFF, 0xDF, 0x7E, 0x38};
/** First line of the picture of each kind: empty, star, rock. */
const unsigned char g_kind_arts[] = {ART_EMPTY, ART_STAR, ART_ROCK};
/** Color of each kind: empty, star, rock. */
const unsigned char g_kind_colors[] = {0x00, 0x1E, 0x2A};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `const unsigned char g_art[] = {` | The table `g_art`: All pictures, eight lines each, the bottom line first. It never changes, so it lies in the ROM. |
| 11 | `0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,` | This line has rows 0 to 7 of nothing. |
| 12 | `0x66, 0x24, 0x3C, 0x18, 0x7E, 0x99, 0x3C, 0x18,` | This line has rows 0 to 7 of the catcher. |
| 13 | `0x18, 0x3C, 0x3C, 0x18, 0x7E, 0x5A, 0x3C, 0x18,` | This line has rows 0 to 7 of the catcher, second picture. |
| 14 | `0x99, 0x5A, 0x3C, 0x18, 0x18, 0x00, 0x3C, 0x18,` | This line has rows 0 to 7 of the catcher that is hit. |
| 15 | `0xFF, 0x3C, 0x18, 0x00, 0x00, 0x00, 0x00, 0x00,` | This line has rows 0 to 7 of the catcher that is hit, second picture. |
| 16 | `0x42, 0x66, 0x3C, 0x7E, 0xFF, 0x18, 0x18, 0x18,` | This line has rows 0 to 7 of the star. |
| 17 | `0x00, 0x24, 0x3C, 0x3C, 0x7E, 0x18, 0x18, 0x00,` | This line has rows 0 to 7 of the star, second picture. |
| 18 | `0x38, 0x7E, 0xDF, 0xFF, 0xFB, 0xBF, 0x7E, 0x1C,` | This line has rows 0 to 7 of the rock. |
| 19 | `0x1C, 0x7E, 0xFB, 0xBF, 0xFF, 0xDF, 0x7E, 0x38};` | This line has rows 0 to 7 of the rock, second picture. |
| 21 | `const unsigned char g_kind_arts[] = {ART_EMPTY, ART_STAR, ART_ROCK};` | The table `g_kind_arts`: First line of the picture of each kind: empty, star, rock. It never changes, so it lies in the ROM. The numbers in this line are for an empty lane: `ART_EMPTY` (0), a star: `ART_STAR` (40), a rock: `ART_ROCK` (56). |
| 23 | `const unsigned char g_kind_colors[] = {0x00, 0x1E, 0x2A};` | The table `g_kind_colors`: Color of each kind: empty, star, rock. It never changes, so it lies in the ROM. The numbers in this line are for an empty lane: `0x00`, a star: `0x1E`, a rock: `0x2A`. |

#### File: [`art.h`](0x0021_hits/art.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ART_H
#define ART_H

/** Nothing. */
#define ART_EMPTY 0
/** The catcher. The second picture follows. */
#define ART_CATCHER 8
/** The catcher is hit. The second picture follows. */
#define ART_HIT 24
/** A star. The second picture follows. */
#define ART_STAR 40
/** A rock. The second picture follows. */
#define ART_ROCK 56

/** All pictures, eight lines each, the bottom line first. */
extern const unsigned char g_art[];
/** First line of the picture of each kind of lane. */
extern const unsigned char g_kind_arts[];
/** Color of each kind of lane. */
extern const unsigned char g_kind_colors[];

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ART_H` | Reads the rest of the file only if `ART_H` is not known yet. So nothing is read twice. |
| 8 | `#define ART_H` | Remembers that this file was read. From now on, `ART_H` is known. |
| 11 | `#define ART_EMPTY 0` | From now on, `ART_EMPTY` means `0`. Nothing. It needs no memory. |
| 13 | `#define ART_CATCHER 8` | From now on, `ART_CATCHER` means `8`. The catcher. It needs no memory. |
| 15 | `#define ART_HIT 24` | From now on, `ART_HIT` means `24`. The catcher is hit. It needs no memory. |
| 17 | `#define ART_STAR 40` | From now on, `ART_STAR` means `40`. A star. It needs no memory. |
| 19 | `#define ART_ROCK 56` | From now on, `ART_ROCK` means `56`. A rock. It needs no memory. |
| 22 | `extern const unsigned char g_art[];` | The table `g_art`: All pictures, eight lines each, the bottom line first. It is made in another file. This line only says that it exists. |
| 24 | `extern const unsigned char g_kind_arts[];` | The table `g_kind_arts`: First line of the picture of each kind of lane. It is made in another file. This line only says that it exists. |
| 26 | `extern const unsigned char g_kind_colors[];` | The table `g_kind_colors`: Color of each kind of lane. It is made in another file. This line only says that it exists. |
| 28 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x0021_hits/banner.h)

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

#### File: [`banner.s`](0x0021_hits/banner.s)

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

#### File: [`decimal.h`](0x0021_hits/decimal.h)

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

#### File: [`decimal.s`](0x0021_hits/decimal.s)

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

#### File: [`font.s`](0x0021_hits/font.s)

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

#### File: [`frame.c`](0x0021_hits/frame.c)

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

#### File: [`frame.h`](0x0021_hits/frame.h)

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

#### File: [`kernel.h`](0x0021_hits/kernel.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Lanes on the screen. The last one is the ground. */
#define LANE_COUNT 8
/** Number of the ground. Nothing moves there. */
#define LANE_GROUND 7

/** Nothing is in the lane. */
#define KIND_EMPTY 0
/** A star is in the lane. */
#define KIND_STAR 1
/** Rocks are in the lane. */
#define KIND_ROCK 2

/** What is in each lane, such as KIND_STAR. */
extern unsigned char g_lane_kinds[];
/** Column of the star or the rock in each lane, 0 to 159. */
extern unsigned char g_lane_xs[];
/** Number of rocks in a lane, a value for NUSIZ1. */
extern unsigned char g_rock_size;
/** 0 or 8. It moves all pictures in the lanes. */
extern unsigned char g_twinkle;
/** Column of the catcher. */
extern unsigned char g_catcher_x;
/** Lane of the catcher. 0 is at the top. */
extern unsigned char g_catcher_lane;
/** First line of the picture of the catcher in g_art. */
extern unsigned char g_catcher_art;
/** Color of the sky. */
extern unsigned char g_sky_color;

/**
 * @brief Draws the text and all lanes. Must follow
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
| 11 | `#define LANE_COUNT 8` | From now on, `LANE_COUNT` means `8`. Lanes on the screen. It needs no memory. |
| 13 | `#define LANE_GROUND 7` | From now on, `LANE_GROUND` means `7`. Number of the ground. It needs no memory. |
| 16 | `#define KIND_EMPTY 0` | From now on, `KIND_EMPTY` means `0`. Nothing is in the lane. It needs no memory. |
| 18 | `#define KIND_STAR 1` | From now on, `KIND_STAR` means `1`. A star is in the lane. It needs no memory. |
| 20 | `#define KIND_ROCK 2` | From now on, `KIND_ROCK` means `2`. Rocks are in the lane. It needs no memory. |
| 23 | `extern unsigned char g_lane_kinds[];` | The table `g_lane_kinds`: What is in each lane, such as KIND_STAR. It is made in another file. This line only says that it exists. |
| 25 | `extern unsigned char g_lane_xs[];` | The table `g_lane_xs`: Column of the star or the rock in each lane, 0 to 159. It is made in another file. This line only says that it exists. |
| 27 | `extern unsigned char g_rock_size;` | The variable `g_rock_size`: Number of rocks in a lane, a value for NUSIZ1. It is made in another file. This line only says that it exists. |
| 29 | `extern unsigned char g_twinkle;` | The variable `g_twinkle`: 0 or 8. It is made in another file. This line only says that it exists. |
| 31 | `extern unsigned char g_catcher_x;` | The variable `g_catcher_x`: Column of the catcher. It is made in another file. This line only says that it exists. |
| 33 | `extern unsigned char g_catcher_lane;` | The variable `g_catcher_lane`: Lane of the catcher. It is made in another file. This line only says that it exists. |
| 35 | `extern unsigned char g_catcher_art;` | The variable `g_catcher_art`: First line of the picture of the catcher in g_art. It is made in another file. This line only says that it exists. |
| 37 | `extern unsigned char g_sky_color;` | The variable `g_sky_color`: Color of the sky. It is made in another file. This line only says that it exists. |
| 43 | `void KernelDraw(void);` | Says that there is a function `KernelDraw`. Its code is in another file. Draws the text and all lanes. |
| 45 | `#endif` | The end of `#ifndef`. |

#### File: [`random.c`](0x0021_hits/random.c)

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

#### File: [`random.h`](0x0021_hits/random.h)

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

#### File: [`score.h`](0x0021_hits/score.h)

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
 * @brief Adds points. Each 1000 points give one more life.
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

#### File: [`screen.c`](0x0021_hits/screen.c)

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

#### File: [`screen.h`](0x0021_hits/screen.h)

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

#### File: [`sound.c`](0x0021_hits/sound.c)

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

#### File: [`sound.h`](0x0021_hits/sound.h)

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

#### File: [`text.c`](0x0021_hits/text.c)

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

#### File: [`text.h`](0x0021_hits/text.h)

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

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f4ca  main
```

### `main` in `main.c`

#### Step 1 of 74, `main.c` line 170: `FrameBeginOverscan();`

```text
> stepWhile pc!=f2a6      frame 0  line 37  cycle 21
F4CA  jsr FrameBeginOverscan
A=F0  X=00  Y=00  SP=FB  PC=F2A6
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 87 FA B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*CC*F4 B6 F1
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f4cd` to go on.

#### Step 2 of 74, `main.c` line 171: `ScreenShow(SCREEN_TITLE);`

```text
> stepWhile pc!=f597      frame 0  line 38  cycle 20
F4CD  lda #$00
F4CF  jsr ScreenShow
A=00  X=00  Y=00  SP=FB  PC=F597
$80  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 87 FA B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*D1 F4 B6 F1
```

- **What:** Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

---

**Press the button on the title screen. The game begins.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> joy0Fire 1  button is not held any more
> stepWhile pc!=f2bb  here the steps begin
```

### `LanesInit` in `lanes.c`

#### Step 3 of 74, `lanes.c` line 55: `g_stars = STAR_COUNT;`

```text
> stepWhile pc!=f2c0      frame 62  line 230  cycle 21
F2BB  lda #$03
F2BD  sta g_stars
A=03  X=01  Y=00  SP=F7  PC=F2C0
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00*03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 00 00 00 10 00 0C   00 00 00 00 00 0A 18 00   80 F7 E0 F7 2B F8 9C F2   F7 F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `STAR_COUNT` into `g_stars`. `g_stars`: Stars that are left in this level. `STAR_COUNT` is `3`: Number of the stars.
- **RAM:** `g_stars` at `$B6` was 0 and is now **3**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 4 of 74, `lanes.c` line 56: `g_fill_lane = 0;`

```text
> stepWhile pc!=f2c5      frame 62  line 230  cycle 27
F2C0  lda #$00
F2C2  sta g_fill_lane
A=00  X=01  Y=00  SP=F7  PC=F2C5
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 00 00 00 10 00 0C   00 00 00 00 00 0A 18 00   80 F7 E0 F7 2B F8 9C F2   F7 F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `0` into `g_fill_lane`. `g_fill_lane`: Lane that is filled next, or LANE_GROUND if all are full.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 13.

#### Step 5 of 74, `lanes.c` line 57: `g_fill_set = STAR_LANES;`

```text
> stepWhile pc!=f2ca      frame 62  line 230  cycle 33
F2C5  lda #$2a
F2C7  sta g_fill_set
A=2A  X=01  Y=00  SP=F7  PC=F2CA
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 00 00 00 10 00 0C   00 00 00 00 00 0A 18 00   80 F7 E0 F7 2B F8 9C F2   F7 F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `STAR_LANES` into `g_fill_set`. `g_fill_set`: Lanes that get a star. `STAR_LANES` is `0x2A`: Lanes with a star, one bit for each.
- **RAM:** `g_fill_set` at `$D0` was 0 and is now **42**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 31.

#### Step 6 of 74, `lanes.c` line 58: `}`

```text
> stepWhile pc!=f3f8      frame 62  line 230  cycle 39
F2CA  rts
A=2A  X=01  Y=00  SP=F9  PC=F3F8
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 00 00 00 10 00 0C   00 00 00 00 00 0A 18 00   80 F7 E0 F7 2B F8 9C F2   F7 F3 B6 F4 D4 F4 B6 F1
```

- **What:** The end of the function `LanesInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 49.

### `CatcherInit` in `catcher.c`

The program runs through lines that you know. Type `stepWhile pc!=f1ba` to go on.

#### Step 7 of 74, `catcher.c` line 39: `g_catcher_x = START_X;`

```text
> stepWhile pc!=f1bf      frame 62  line 232  cycle 18
F1BA  lda #$4c
F1BC  sta g_catcher_x
A=4C  X=01  Y=05  SP=F9  PC=F1BF
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90*4C 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `START_X` into `g_catcher_x`. `g_catcher_x`: Column of the catcher. `START_X` is `76`: Column of the start.
- **RAM:** `g_catcher_x` at `$92` was 0 and is now **76**.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 8 of 74, `catcher.c` line 40: `g_catcher_lane = LANE_GROUND;`

```text
> stepWhile pc!=f1c4      frame 62  line 232  cycle 24
F1BF  lda #$07
F1C1  sta g_catcher_lane
A=07  X=01  Y=05  SP=F9  PC=F1C4
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C*07 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `LANE_GROUND` into `g_catcher_lane`. `g_catcher_lane`: Lane of the catcher. `LANE_GROUND` is `7`: Number of the ground.
- **RAM:** `g_catcher_lane` at `$93` was 0 and is now **7**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 4.

#### Step 9 of 74, `catcher.c` line 41: `g_catcher_art = ART_CATCHER;`

```text
> stepWhile pc!=f1c9      frame 62  line 232  cycle 30
F1C4  lda #$08
F1C6  sta g_catcher_art
A=08  X=01  Y=05  SP=F9  PC=F1C9
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C 07*08 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `ART_CATCHER` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_CATCHER` is `8`: The catcher.
- **RAM:** `g_catcher_art` at `$94` was 0 and is now **8**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 22.

#### Step 10 of 74, `catcher.c` line 42: `g_hop_wait = 0;`

```text
> stepWhile pc!=f1ce      frame 62  line 232  cycle 36
F1C9  lda #$00
F1CB  sta g_hop_wait
A=00  X=01  Y=05  SP=F9  PC=F1CE
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C 07 08 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `0` into `g_hop_wait`. `g_hop_wait`: Frames until the next hop.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 40.

#### Step 11 of 74, `catcher.c` line 43: `g_hit = 0;`

```text
> stepWhile pc!=f1d1      frame 62  line 232  cycle 40
F1CE  sta g_hit
A=00  X=01  Y=05  SP=F9  PC=F1D1
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C 07 08 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** Puts `0` into `g_hit`. `g_hit`: Frames until the hit catcher is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 52.

#### Step 12 of 74, `catcher.c` line 44: `}`

```text
> stepWhile pc!=f4b7      frame 62  line 232  cycle 46
F1D1  rts
A=00  X=01  Y=05  SP=FB  PC=F4B7
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C 07 08 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** The end of the function `CatcherInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 70.

### `PlayGame` in `main.c`

#### Step 13 of 74, `main.c` line 161: `while (g_lives || g_hit)`

```text
> stepWhile pc!=f4ba      frame 62  line 232  cycle 56
F4B7  jmp $f4bd
F4BD  lda g_lives
F4C0  bne $f4ba
A=03  X=01  Y=05  SP=FB  PC=F4BA
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C 07 08 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3 B6 F4 D4 F4 B6 F1
```

- **What:** Repeats the next part while `g_lives || g_hit` is true, so not 0. `g_lives`: Lives that are left. `g_hit`: Frames until the hit catcher is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 100.

#### Step 14 of 74, `main.c` line 162: `RunFrame();`

```text
> stepWhile pc!=f499      frame 62  line 232  cycle 62
F4BA  jsr RunFrame
A=03  X=01  Y=05  SP=F9  PC=F499
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 90 4C 07 08 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   2A 00 00 00 00 3D 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   80 F7 E0 F7 2B F8 BE F6   FC F3*BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `RunFrame`: Runs one frame of the game. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 118.

### `UpdateGame` in `main.c`

The program runs through lines that you know. Type `stepWhile pc!=f47a` to go on.

#### Step 15 of 74, `main.c` line 122: `if (!(RIOT.swchb & SWITCH_RESET))`

```text
> stepWhile pc!=f484      frame 63  line 235  cycle 14
F47A  lda SWCHB
F47D  and #$01
F47F  bne $f484
A=01  X=00  Y=00  SP=F9  PC=F484
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 16 of 74, `main.c` line 125: `Play();`

```text
> stepWhile pc!=f467      frame 63  line 235  cycle 17
F484  jmp Play
A=01  X=00  Y=00  SP=F9  PC=F467
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `Play`: Goes on with the level, or starts the next one. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

### `Play` in `main.c`

#### Step 17 of 74, `main.c` line 110: `if (g_hit)`

```text
> stepWhile pc!=f46f      frame 63  line 235  cycle 24
F467  lda g_hit
F46A  beq $f46f
A=00  X=00  Y=00  SP=F9  PC=F46F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `g_hit` true? Then the next part runs. `g_hit`: Frames until the hit catcher is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 4.

#### Step 18 of 74, `main.c` line 112: `else if (g_stars)`

```text
> stepWhile pc!=f474      frame 63  line 235  cycle 30
F46F  lda g_stars
F472  beq $f477
A=03  X=00  Y=00  SP=F9  PC=F474
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** If not, one more question: is `g_stars` true? Then the next part runs. `g_stars`: Stars that are left in this level.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 22.

#### Step 19 of 74, `main.c` line 113: `Run();`

```text
> stepWhile pc!=f44e      frame 63  line 235  cycle 33
F474  jmp Run
A=03  X=00  Y=00  SP=F9  PC=F44E
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `Run`: Moves all who are in the sky. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 31.

### `Run` in `main.c`

#### Step 20 of 74, `main.c` line 91: `if (CheckHits())`

```text
> stepWhile pc!=f42e      frame 63  line 235  cycle 39
F44E  jsr CheckHits
A=03  X=00  Y=00  SP=F7  PC=F42E
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3  *50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `CheckHits()` true? Then the next part runs. `CheckHits`: Checks what the catcher has touched in the last picture.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 49.

### `CheckHits` in `main.c`

#### Step 21 of 74, `main.c` line 77: `if (!(TIA.cxppmm & THING_TOUCHES))`

```text
> stepWhile pc!=f434      frame 63  line 235  cycle 46
F42E  lda cxppmm
F430  and #$80
F432  bne $f436
A=00  X=00  Y=00  SP=F7  PC=F434
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `!(TIA.cxppmm & THING_TOUCHES)` true? Then the next part runs. `TIA.cxppmm` has bit 7 on if both sprites have touched. `THING_TOUCHES` is `0x80`: Bit of CXPPMM: the catcher touches a star or a rock.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 70.

#### Step 22 of 74, `main.c` line 78: `return 0;`

```text
> stepWhile pc!=f451      frame 63  line 235  cycle 54
F434  tax
F435  rts
A=00  X=00  Y=00  SP=F9  PC=F451
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 94.

#### Step 23 of 74, `main.c` line 91: `if (CheckHits())`

```text
> stepWhile pc!=f452      frame 63  line 235  cycle 56
F451  tax
A=00  X=00  Y=00  SP=F9  PC=F452
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `CheckHits()` true? Then the next part runs. `CheckHits`: Checks what the catcher has touched in the last picture.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 100.

#### Step 24 of 74, `main.c` line 92: `return;`

```text
> stepWhile pc!=f454      frame 63  line 235  cycle 58
F452  bne $f45a
A=00  X=00  Y=00  SP=F9  PC=F454
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 106.

#### Step 25 of 74, `main.c` line 93: `CatcherUpdate();`

```text
> stepWhile pc!=f1d2      frame 63  line 235  cycle 64
F454  jsr CatcherUpdate
A=00  X=00  Y=00  SP=F7  PC=F1D2
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3  *56 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `CatcherUpdate`: Moves the catcher, as the joystick says. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 124.

The program runs through lines that you know. Type `stepWhile pc!=f457` to go on.

#### Step 26 of 74, `main.c` line 94: `LanesUpdate();`

```text
> stepWhile pc!=f316      frame 63  line 236  cycle 71
F457  jmp LanesUpdate
A=20  X=00  Y=00  SP=F9  PC=F316
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 10 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 D4 F1   56 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `LanesUpdate`: Moves the stars and the rocks in all lanes. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 236 after the vertical sync, at pixel 145.

---

**Put the catcher onto a star.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $cf #7  g_fill_lane = 7
> ram $93 #3  g_catcher_lane = 3
> ram $92 #76  g_catcher_x = 76
> ram $ba #1  g_lane_kinds[3] = 1
> ram $c2 #76  g_lane_xs[3] = 76
> stepWhile pc!=f436  here the steps begin
```

#### Step 27 of 74, `main.c` line 79: `if (g_lane_kinds[g_catcher_lane] == KIND_STAR)`

```text
> stepWhile pc!=f440      frame 63  line 229  cycle 21
F436  ldy g_catcher_lane
F439  lda g_lane_kinds,y
F43C  cmp #$01
F43E  bne $f446
A=01  X=08  Y=03  SP=F7  PC=F440
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 01 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8 FD F0   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `g_lane_kinds[g_catcher_lane] == KIND_STAR` true? Then the next part runs. `g_lane_kinds`: What is in each lane, such as KIND_STAR. `g_catcher_lane`: Lane of the catcher. `KIND_STAR` is `1`: A star is in the lane.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 28 of 74, `main.c` line 80: `LanesTakeStar();`

```text
> stepWhile pc!=f369      frame 63  line 229  cycle 27
F440  jsr LanesTakeStar
A=01  X=08  Y=03  SP=F5  PC=F369
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 01 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8*42*F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `LanesTakeStar`: Takes the star out of the lane of the catcher. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 13.

### `LanesTakeStar` in `lanes.c`

#### Step 29 of 74, `lanes.c` line 97: `PutRocks();`

```text
> stepWhile pc!=f3c8      frame 63  line 229  cycle 33
F369  jsr PutRocks
A=01  X=08  Y=03  SP=F3  PC=F3C8
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 01 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7*6B*F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `PutRocks`: Puts rocks into the lane of the catcher, far from it. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 31.

### `PutRocks` in `lanes.c`

#### Step 30 of 74, `lanes.c` line 89: `unsigned char x = g_catcher_x + ROCK_ROOM;`

```text
> stepWhile pc!=f3d1      frame 63  line 229  cycle 45
F3C8  lda g_catcher_x
F3CB  clc
F3CC  adc #$30
F3CE  sta $00d4
A=7C  X=08  Y=03  SP=F3  PC=F3D1
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 01 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00*7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Makes a small variable `x` for this function only, and puts `g_catcher_x + ROCK_ROOM` into it. `g_catcher_x`: Column of the catcher. `ROCK_ROOM` is `48`: Pixels from the catcher to the first of the new rocks.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 67.

#### Step 31 of 74, `lanes.c` line 90: `if (x >= SCREEN_WIDTH)`

```text
> stepWhile pc!=f3de      frame 63  line 229  cycle 50
F3D1  cmp #$a0
F3D3  bcc $f3de
A=7C  X=08  Y=03  SP=F3  PC=F3DE
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 01 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `x >= SCREEN_WIDTH` true? Then the next part runs. `SCREEN_WIDTH` is `160`: Width of the screen in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 82.

#### Step 32 of 74, `lanes.c` line 92: `g_lane_xs[g_catcher_lane] = x;`

```text
> stepWhile pc!=f3e7      frame 63  line 229  cycle 63
F3DE  ldy g_catcher_lane
F3E1  lda $00d4
F3E4  sta g_lane_xs,y
A=7C  X=08  Y=03  SP=F3  PC=F3E7
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 01 00 00 00 00 00
$C0  00 00*7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `x` into `g_lane_xs[g_catcher_lane]`. `g_lane_xs`: Column of the star or the rock in each lane. `g_catcher_lane`: Lane of the catcher.
- **RAM:** `g_lane_xs[3]` at `$C2` was 76 and is now **124**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 121.

#### Step 33 of 74, `lanes.c` line 93: `g_lane_kinds[g_catcher_lane] = KIND_ROCK;`

```text
> stepWhile pc!=f3ef      frame 63  line 229  cycle 74
F3E7  ldy g_catcher_lane
F3EA  lda #$02
F3EC  sta g_lane_kinds,y
A=02  X=08  Y=03  SP=F3  PC=F3EF
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00*02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `KIND_ROCK` into `g_lane_kinds[g_catcher_lane]`. `g_lane_kinds`: What is in each lane, such as KIND_STAR. `g_catcher_lane`: Lane of the catcher. `KIND_ROCK` is `2`: Rocks are in the lane.
- **RAM:** `g_lane_kinds[3]` at `$BA` was 1 and is now **2**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 154.

#### Step 34 of 74, `lanes.c` line 94: `}`

```text
> stepWhile pc!=f36c      frame 63  line 230  cycle 4
F3EF  rts
A=02  X=08  Y=03  SP=F5  PC=F36C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** The end of the function `PutRocks`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 35 of 74, `lanes.c` line 98: `--g_stars;`

```text
> stepWhile pc!=f36f      frame 63  line 230  cycle 10
F36C  dec g_stars
A=02  X=08  Y=03  SP=F5  PC=F36F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00*02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Takes 1 away from `g_stars`. `g_stars`: Stars that are left in this level.
- **RAM:** `g_stars` at `$B6` was 3 and is now **2**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 36 of 74, `lanes.c` line 99: `ScoreAdd(g_stars ? STAR_POINTS : LAST_POINTS);`

```text
> stepWhile pc!=f518      frame 63  line 230  cycle 23
F36F  beq $f376
F371  lda #$10
F373  jmp $f378
F378  jsr ScoreAdd
A=10  X=08  Y=03  SP=F3  PC=F518
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7*7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `ScoreAdd`: Adds points. It gets `g_stars ? STAR_POINTS : LAST_POINTS`. After that, the program goes on here. `g_stars`: Stars that are left in this level. `STAR_POINTS` is `0x10`: Points for a star. `LAST_POINTS` is `0x50`: Points for the last star of a level.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 1.

The program runs through lines that you know. Type `stepWhile pc!=f37b` to go on.

#### Step 37 of 74, `lanes.c` line 100: `SoundPlay(g_stars ? SOUND_STAR : SOUND_LAST);`

```text
> stepWhile pc!=f6bc      frame 63  line 231  cycle 67
F37B  lda g_stars
F37E  beq $f385
F380  lda #$01
F382  jmp SoundPlay
A=01  X=00  Y=00  SP=F5  PC=F6BC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 10   80 F7 27 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `g_stars ? SOUND_STAR : SOUND_LAST`. After that, the program goes on here. `g_stars`: Stars that are left in this level. `SOUND_STAR` is `1`: A star. `SOUND_LAST` is `2`: The last star of a level.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 133.

The program runs through lines that you know. Type `stepWhile pc!=f443` to go on.

#### Step 38 of 74, `main.c` line 81: `else`

```text
> stepWhile pc!=f449      frame 63  line 233  cycle 32
F443  jmp $f449
A=0A  X=00  Y=01  SP=F7  PC=F449
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 0A 0E FF 10 00 0C   00 00 00 00 00 0A 00 01   80 F7 27 F5 BE F6 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 28.

#### Step 39 of 74, `main.c` line 83: `return 1;`

```text
> stepWhile pc!=f44d      frame 63  line 233  cycle 36
F449  ldx #$00
F44B  lda #$01
A=01  X=00  Y=01  SP=F7  PC=F44D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 0A 0E FF 10 00 0C   00 00 00 00 00 0A 00 01   80 F7 27 F5 BE F6 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 40.

#### Step 40 of 74, `main.c` line 84: `}`

```text
> stepWhile pc!=f451      frame 63  line 233  cycle 42
F44D  rts
A=01  X=00  Y=01  SP=F9  PC=F451
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 0A 0E FF 10 00 0C   00 00 00 00 00 0A 00 01   80 F7 27 F5 BE F6 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** The end of the function `CheckHits`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 58.

The program runs through lines that you know. Type `stepWhile pc!=f45a` to go on.

#### Step 41 of 74, `main.c` line 95: `}`

```text
> stepWhile pc!=f4bd      frame 63  line 233  cycle 53
F45A  rts
A=01  X=01  Y=01  SP=FB  PC=F4BD
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 0A 0E FF 10 00 0C   00 00 00 00 00 0A 00 01   80 F7 27 F5 BE F6 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** The end of the function `Run`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 91.

---

**Put the catcher onto the last star.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $cf #7  g_fill_lane = 7
> ram $b6 #1  g_stars = 1
> ram $93 #3  g_catcher_lane = 3
> ram $92 #140  g_catcher_x = 140
> ram $ba #1  g_lane_kinds[3] = 1
> ram $c2 #140  g_lane_xs[3] = 140
> stepWhile pc!=f3d5  here the steps begin
```

#### Step 42 of 74, `lanes.c` line 91: `x -= SCREEN_WIDTH;`

```text
> stepWhile pc!=f3de      frame 63  line 229  cycle 61
F3D5  lda $00d4
F3D8  sec
F3D9  sbc #$a0
F3DB  sta $00d4
A=1C  X=08  Y=03  SP=F3  PC=F3DE
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 8C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 00   00 00 01 00 00 00 00 00
$C0  00 00 8C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00*1C 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 6B F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Takes `SCREEN_WIDTH` away from `x`. `SCREEN_WIDTH` is `160`: Width of the screen in pixels.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 115.

The program runs through lines that you know. Type `stepWhile pc!=f477` to go on.

#### Step 43 of 74, `main.c` line 115: `StartLevel();`

```text
> stepWhile pc!=f3f0      frame 64  line 228  cycle 72
F477  jmp StartLevel
A=00  X=08  Y=FF  SP=F9  PC=F3F0
$80  00 F0 00 F0 28 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 8C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 02 00 00 00 00 00
$C0  00 00 1C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 1C 3F 00 50   00 00 00 03 00 00 00 00
$E0  D9 00 17 19 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8 FD F0   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `StartLevel`: Fills the sky, and starts on the ground. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 148.

---

**Put the catcher onto a rock.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $cf #7  g_fill_lane = 7
> ram $93 #3  g_catcher_lane = 3
> ram $92 #76  g_catcher_x = 76
> ram $ba #2  g_lane_kinds[3] = 2
> ram $c2 #76  g_lane_xs[3] = 76
> stepWhile pc!=f446  here the steps begin
```

#### Step 44 of 74, `main.c` line 82: `CatcherHit();`

```text
> stepWhile pc!=f1e1      frame 63  line 229  cycle 28
F446  jsr CatcherHit
A=02  X=08  Y=03  SP=F5  PC=F1E1
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8*48*F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `CatcherHit`: Hits the catcher and takes one life. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 16.

### `CatcherHit` in `catcher.c`

#### Step 45 of 74, `catcher.c` line 86: `g_hit = HIT_TIME;`

```text
> stepWhile pc!=f1e6      frame 63  line 229  cycle 34
F1E1  lda #$50
F1E3  sta g_hit
A=50  X=08  Y=03  SP=F5  PC=F1E6
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*50 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8 48 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `HIT_TIME` into `g_hit`. `g_hit`: Frames until the hit catcher is gone, or 0. `HIT_TIME` is `80`: Frames in which the hit catcher is shown.
- **RAM:** `g_hit` at `$B4` was 0 and is now **80**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 34.

#### Step 46 of 74, `catcher.c` line 87: `--g_lives;`

```text
> stepWhile pc!=f1e9      frame 63  line 229  cycle 40
F1E6  dec g_lives
A=50  X=08  Y=03  SP=F5  PC=F1E9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 50 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00*02 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8 48 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Takes 1 away from `g_lives`. `g_lives`: Lives that are left.
- **RAM:** `g_lives` at `$DB` was 3 and is now **2**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 52.

#### Step 47 of 74, `catcher.c` line 88: `SoundPlay(SOUND_HIT);`

```text
> stepWhile pc!=f6bc      frame 63  line 229  cycle 45
F1E9  lda #$03
F1EB  jmp SoundPlay
A=03  X=08  Y=03  SP=F5  PC=F6BC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 50 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3E 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   80 F7 80 F7 2B F8 48 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_HIT`. After that, the program goes on here. `SOUND_HIT` is `3`: A rock hits the catcher.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 67.

The program runs through lines that you know. Type `stepWhile pc!=f46c` to go on.

#### Step 48 of 74, `main.c` line 111: `ShowLoss();`

```text
> stepWhile pc!=f45b      frame 64  line 228  cycle 64
F46C  jmp ShowLoss
A=50  X=08  Y=FF  SP=F9  PC=F45B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 50 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `ShowLoss`: Shows the hit catcher, and then starts again. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 124.

### `ShowLoss` in `main.c`

#### Step 49 of 74, `main.c` line 101: `CatcherShowHit();`

```text
> stepWhile pc!=f1ee      frame 64  line 228  cycle 70
F45B  jsr CatcherShowHit
A=50  X=08  Y=FF  SP=F7  PC=F1EE
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 50 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0  *5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `CatcherShowHit`: Shows one frame of the hit catcher. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 142.

### `CatcherShowHit` in `catcher.c`

#### Step 50 of 74, `catcher.c` line 92: `--g_hit;`

```text
> stepWhile pc!=f1f1      frame 64  line 229  cycle 0
F1EE  dec g_hit
A=50  X=08  Y=FF  SP=F7  PC=F1F1
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*4F 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Takes 1 away from `g_hit`. `g_hit`: Frames until the hit catcher is gone, or 0.
- **RAM:** `g_hit` at `$B4` was 80 and is now **79**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 51 of 74, `catcher.c` line 93: `g_catcher_art = ART_HIT;`

```text
> stepWhile pc!=f1f6      frame 64  line 229  cycle 6
F1F1  lda #$18
F1F3  sta g_catcher_art
A=18  X=08  Y=FF  SP=F7  PC=F1F6
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03*18 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4F 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `ART_HIT` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_HIT` is `24`: The catcher is hit.
- **RAM:** `g_catcher_art` at `$94` was 8 and is now **24**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 52 of 74, `catcher.c` line 94: `if (g_hit < HIT_TIME / 2)`

```text
> stepWhile pc!=f202      frame 64  line 229  cycle 16
F1F6  lda g_hit
F1F9  cmp #$28
F1FB  bcs $f202
A=4F  X=08  Y=FF  SP=F7  PC=F202
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 18 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4F 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `g_hit < HIT_TIME / 2` true? Then the next part runs. `g_hit`: Frames until the hit catcher is gone, or 0. `HIT_TIME` is `80`: Frames in which the hit catcher is shown.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 53 of 74, `catcher.c` line 96: `}`

```text
> stepWhile pc!=f45e      frame 64  line 229  cycle 22
F202  rts
A=4F  X=08  Y=FF  SP=F9  PC=F45E
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 18 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4F 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** The end of the function `CatcherShowHit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 54 of 74, `main.c` line 102: `if (!g_hit)`

```text
> stepWhile pc!=f466      frame 64  line 229  cycle 29
F45E  lda g_hit
F461  bne $f466
A=4F  X=08  Y=FF  SP=F9  PC=F466
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 18 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4F 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `!g_hit` true? Then the next part runs. `g_hit`: Frames until the hit catcher is gone, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 19.

#### Step 55 of 74, `main.c` line 104: `}`

```text
> stepWhile pc!=f4bd      frame 64  line 229  cycle 35
F466  rts
A=4F  X=08  Y=FF  SP=FB  PC=F4BD
$80  00 F0 00 F0 00 F0 00 F0   58 F0 10 F0 FF 3C 00 00   08 90 4C 03 18 B3 F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 4F 00 03 00   00 00 02 00 00 00 00 00
$C0  00 00 4C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 00 3F 00 00   00 00 00 02 00 00 00 00
$E0  D9 00 1D 07 01 10 00 0C   00 00 00 00 00 0A 00 02   80 F7 80 F7 2B F8 FD F0   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** The end of the function `ShowLoss`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 37.

---

**The hit catcher is nearly gone.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $b4 #1  g_hit = 1
> stepWhile pc!=f1fd  here the steps begin
```

#### Step 56 of 74, `catcher.c` line 95: `g_catcher_art = ART_HIT + 8;`

```text
> stepWhile pc!=f202      frame 63  line 235  cycle 58
F1FD  lda #$20
F1FF  sta g_catcher_art
A=20  X=00  Y=00  SP=F7  PC=F202
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07*20 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `ART_HIT + 8` into `g_catcher_art`. `g_catcher_art`: First line of the picture of the catcher in g_art. `ART_HIT` is `24`: The catcher is hit.
- **RAM:** `g_catcher_art` at `$94` was 24 and is now **32**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 106.

The program runs through lines that you know. Type `stepWhile pc!=f463` to go on.

#### Step 57 of 74, `main.c` line 103: `CatcherInit();`

```text
> stepWhile pc!=f1ba      frame 63  line 235  cycle 73
F463  jmp CatcherInit
A=00  X=00  Y=00  SP=F9  PC=F1BA
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 20 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `CatcherInit`: Puts the catcher on the ground. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 151.

---

**Take the last star with 990 points. There is one more life.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $cf #7  g_fill_lane = 7
> ram $93 #3  g_catcher_lane = 3
> ram $92 #76  g_catcher_x = 76
> ram $ba #1  g_lane_kinds[3] = 1
> ram $c2 #76  g_lane_xs[3] = 76
> ram $d7 #153  g_score = 153
> stepWhile pc!=f576  here the steps begin
```

### `AddHundred` in `score.c`

#### Step 58 of 74, `score.c` line 47: `if (g_score[1] == DIGITS_FULL) {`

```text
> stepWhile pc!=f581      frame 63  line 231  cycle 53
F576  lda g_score+1
F579  cmp #$99
F57B  bne $f581
A=00  X=00  Y=00  SP=F1  PC=F581
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 99 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 09   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   80 F7 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `g_score[1] == DIGITS_FULL` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 91.

#### Step 59 of 74, `score.c` line 51: `g_decimal = g_score[1];`

```text
> stepWhile pc!=f587      frame 63  line 231  cycle 61
F581  lda g_score+1
F584  sta g_decimal
A=00  X=00  Y=00  SP=F1  PC=F587
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C*00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 09   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   80 F7 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `g_score[1]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** `g_decimal` at `$8E` was 153 and is now **0**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 115.

#### Step 60 of 74, `score.c` line 52: `g_score[1] = DecimalAdd(1);`

```text
> stepWhile pc!=f8a9      frame 63  line 231  cycle 69
F587  lda #$01
F589  jsr DecimalAdd
A=01  X=00  Y=00  SP=EF  PC=F8A9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 09   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09  *8B*F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 139.

The program runs through lines that you know. Type `stepWhile pc!=f58c` to go on.

#### Step 61 of 74, `score.c` line 52: `g_score[1] = DecimalAdd(1);`

```text
> stepWhile pc!=f58f      frame 63  line 232  cycle 14
F58C  sta g_score+1
A=01  X=00  Y=00  SP=F1  PC=F58F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 09  *01 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal.
- **RAM:** `g_score[1]` at `$D8` was 0 and is now **1**.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 62 of 74, `score.c` line 53: `if (!(g_score[1] & 0x0F))`

```text
> stepWhile pc!=f596      frame 63  line 232  cycle 19
F58F  and #$0f
F591  bne $f596
A=01  X=00  Y=00  SP=F1  PC=F596
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 09   01 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `!(g_score[1] & 0x0F)` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 63 of 74, `score.c` line 55: `}`

```text
> stepWhile pc!=f539      frame 63  line 232  cycle 25
F596  rts
A=01  X=00  Y=00  SP=F3  PC=F539
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 09   01 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** The end of the function `AddHundred`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 7.

---

**The last life is gone.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $b4 #1  g_hit = 1
> ram $db #0  g_lives = 0
> stepWhile pc!=f4c7  here the steps begin
```

#### Step 64 of 74, `main.c` line 163: `ScoreKeep();`

```text
> stepWhile pc!=f544      frame 63  line 236  cycle 46
F4C7  jmp ScoreKeep
A=00  X=00  Y=00  SP=FB  PC=F544
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 00 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   5D F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `ScoreKeep`: Keeps the score if it is the best one. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 236 after the vertical sync, at pixel 70.

The program runs through lines that you know. Type `stepWhile pc!=f4d5` to go on.

#### Step 65 of 74, `main.c` line 174: `ScreenShow(SCREEN_OVER);`

```text
> stepWhile pc!=f597      frame 63  line 237  cycle 27
F4D5  lda #$01
F4D7  jsr ScreenShow
A=01  X=00  Y=00  SP=FB  PC=F597
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 00 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   5D F4 BC F4*D9 F4 B6 F1
```

- **What:** Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_OVER`. After that, the program goes on here. `SCREEN_OVER` is `1`: The end of a game.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 13.

---

**The score goes over 1000. There is one more life.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $cf #7  g_fill_lane = 7
> ram $93 #3  g_catcher_lane = 3
> ram $92 #76  g_catcher_x = 76
> ram $ba #1  g_lane_kinds[3] = 1
> ram $c2 #76  g_lane_xs[3] = 76
> ram $d7 #149  g_score = 149
> ram $d8 #9  g_score[1] = 9
> stepWhile pc!=f593  here the steps begin
```

#### Step 66 of 74, `score.c` line 54: `AddLife();`

```text
> stepWhile pc!=f567      frame 63  line 232  cycle 21
F593  jmp AddLife
A=00  X=00  Y=00  SP=F1  PC=F567
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 09 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 05   10 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 05   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `AddLife`: Gives one more life. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

### `AddLife` in `score.c`

#### Step 67 of 74, `score.c` line 38: `if (g_lives != LIVES_MOST)`

```text
> stepWhile pc!=f56e      frame 63  line 232  cycle 29
F567  lda g_lives
F56A  cmp #$09
F56C  beq $f571
A=03  X=00  Y=00  SP=F1  PC=F56E
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 09 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 05   10 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 05   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Is `g_lives != LIVES_MOST` true? Then the next part runs. `g_lives`: Lives that are left. `LIVES_MOST` is `9`: Most lives, because there is only one digit for them.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 19.

#### Step 68 of 74, `score.c` line 39: `++g_lives;`

```text
> stepWhile pc!=f571      frame 63  line 232  cycle 35
F56E  inc g_lives
A=03  X=00  Y=00  SP=F1  PC=F571
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 09 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 05   10 00 00*04 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 05   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Adds 1 to `g_lives`. `g_lives`: Lives that are left.
- **RAM:** `g_lives` at `$DB` was 3 and is now **4**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 37.

#### Step 69 of 74, `score.c` line 40: `SoundPlay(SOUND_LIFE);`

```text
> stepWhile pc!=f6bc      frame 63  line 232  cycle 40
F571  lda #$04
F573  jmp SoundPlay
A=04  X=00  Y=00  SP=F1  PC=F6BC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 09 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 05   10 00 00 04 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 05   8B F5 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_LIFE`. After that, the program goes on here. `SOUND_LIFE` is `4`: One more life.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 52.

---

**Put the catcher onto a star with 9,999 points.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $cf #7  g_fill_lane = 7
> ram $93 #3  g_catcher_lane = 3
> ram $92 #76  g_catcher_x = 76
> ram $ba #1  g_lane_kinds[3] = 1
> ram $c2 #76  g_lane_xs[3] = 76
> ram $d7 #153  g_score = 153
> ram $d8 #153  g_score[1] = 153
> stepWhile pc!=f57d  here the steps begin
```

#### Step 70 of 74, `score.c` line 48: `g_score[0] = DIGITS_FULL;`

```text
> stepWhile pc!=f580      frame 63  line 231  cycle 56
F57D  sta g_score
A=99  X=00  Y=00  SP=F1  PC=F580
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 99 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00*99   99 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   80 F7 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Puts `DIGITS_FULL` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow.
- **RAM:** `g_score` at `$D7` was 9 and is now **153**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 100.

#### Step 71 of 74, `score.c` line 49: `return;`

```text
> stepWhile pc!=f539      frame 63  line 231  cycle 62
F580  rts
A=99  X=00  Y=00  SP=F3  PC=F539
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 99 00   08 90 4C 03 08 B3 F9 B3   F9 C4 EF 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 02 00 00 00 00 00
$C0  00 00 7C 00 00 00 00 00   00 00 00 00 00 00 00 07   2A 00 00 00 7C 3E 00 99   99 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 09   80 F7 38 F5 7A F3 42 F4   50 F4 BC F4 D4 F4 B6 F1
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 118.

---

**Hold the reset switch.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f400  StartGame
> stepWhile pc!=f0e6  KernelDraw
> joy0Fire 1  button is not held any more
> swchb 3e  the reset switch is held
> ram $dd #0  g_ready = 0
> stepWhile pc!=f481  here the steps begin
```

#### Step 72 of 74, `main.c` line 123: `StartGame();`

```text
> stepWhile pc!=f400      frame 63  line 235  cycle 16
F481  jmp StartGame
A=00  X=00  Y=00  SP=F9  PC=F400
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   08 90 4C 07 08 BB F9 B3   F9 C4 F0 00 00 00 00 00
$A0  00 00 BF 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 03 02   00 00 00 00 00 00 00 53
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   15 00 00 00 00 3E A7 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 02 00 BF 00   80 F7 80 F7 2B 53 0A F3   B0 F4 BC F4 D4 F4 B6 F1
```

- **What:** Calls the function `StartGame`: Starts a new game. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

---

**Hold the button on the title screen.** Start the program again, and type:

```text
> stepWhile pc!=f597  ScreenShow
> joy0Fire 0  button is held
> stepWhile pc!=f4d2  here the steps begin
```

#### Step 73 of 74, `main.c` line 173: `PlayGame();`

```text
> stepWhile pc!=f4b4      frame 62  line 229  cycle 8
F4D2  jsr PlayGame
A=01  X=01  Y=00  SP=FB  PC=F4B4
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 00 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 3D 00 00   00 00 00 00 00 00 00 00
$E0  D9 00 00 00 00 04 06 0C   00 00 00 00 00 0A 18 00   80 F7 E0 F7 2B F8 9C F2   94 F6 B4 F5*D4 F4 B6 F1
```

- **What:** Calls the function `PlayGame`: Plays until all lives are lost. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 74 of 74, `main.c` line 160: `StartGame();`

```text
> stepWhile pc!=f400      frame 62  line 229  cycle 14
F4B4  jsr StartGame
A=01  X=01  Y=00  SP=F9  PC=F400
$80  50 F0 90 F0 98 F0 78 F0   A0 F0 50 F0 FF 66 00 00   00 00 00 00 00 00 00 00   00 00 F0 00 00 00 00 00
$A0  00 00 8B 00 B4 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 3D 00 00   00 00 00 00 00 00 00 00
$E0  D9 00 00 00 00 04 06 0C   00 00 00 00 00 0A 18 00   80 F7 E0 F7 2B F8 9C F2   94 F6*B6*F4 D4 F4 B6 F1
```

- **What:** Calls the function `StartGame`: Starts a new game. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

### Lines that did not run

These lines never ran in our recordings:

- `main.c` line 176: `}`

---

[Back to Week 33](WEEK33.md) | [All weeks](../README.md#syllabus)

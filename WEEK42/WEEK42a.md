# Week 42a: Every Line and Every Step in Stella

This is the second notebook of [Week 42](WEEK42.md), *Vault Chase 8: Now You Are the Hunter*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 42 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK42-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$8E` `g_decimal`, `$8F` `g_maze_first`, `$90` `g_runner_x`, `$91` `g_runner_y`, `$92` `g_runner_art`, `$93` `g_runner_side`, `$94` `g_guard_x`, `$95` `g_guard_y`, `$96` `g_guard_art`, `$97` `g_guard_color`, `$98` `g_coin_x`, `$99` `g_coin_y`, `$9A` `g_coin_size`, `$B6` `g_coins`, `$B7` `g_fear`, `$B8` `g_xs`, `$BA` `g_ys`, `$BC` `g_ways`, `$BE` `g_guard`, `$BF` `g_aim_x`, `$C0` `g_aim_y`, `$C1` `g_side`, `$C2` `g_updown`, `$C3` `g_sorted`, `$CC` `g_walk_x`, `$CD` `g_walk_y`, `$CE` `g_walk_way`, `$CF` `g_cell`, `$D0` `g_line`, `$D1` `g_time`, `$D2` `g_random`, `$D3` `g_caught`, `$D4` `g_runner_way`, `$D5` `g_wish`, `$D7` `g_score`, `$D9` `g_best`, `$DB` `g_lives`, `$DC` `g_level`, `$DD` `g_ready`, `$DE` `g_screen`, `$E2` `g_left`, `$E3` `g_pitch`, `$E4` `g_slide`, `$E5` `g_note`, `$E6` `g_note_left`, `$E7` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 2313 lines, in the folder [`0x002a_magic`](0x002a_magic). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                                  | **What it is**                                        | **This week**                                                                                             |
| ----------------------------------------- | ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------- |
| [`main.c`](0x002a_magic/main.c)           | The main loop. Here the program begins                | new or changed: `CheckHits`                                                                               |
| [`coin.c`](0x002a_magic/coin.c)           | The coins, the magic coins and the diamond            | new or changed: `IsMagic`, `CoinShow`, `CoinTake`                                                         |
| [`guard.c`](0x002a_magic/guard.c)         | The two guards                                        | new or changed: `GuardInit`, `FindColor`, `GuardShow`, `IsOdd`, `GuardUpdate`, `GuardScare`, `GuardTouch` |
| [`guard.h`](0x002a_magic/guard.h)         | The names in `guard.c` that other files may use       | new or changed: some lines                                                                                |
| [`art.c`](0x002a_magic/art.c)             | The pictures                                          | same as before                                                                                            |
| [`art.h`](0x002a_magic/art.h)             | The names in `art.c` that other files may use         | same as before                                                                                            |
| [`banner.h`](0x002a_magic/banner.h)       | The names in `banner.s` that other files may use      | same as before                                                                                            |
| [`banner.s`](0x002a_magic/banner.s)       | Draws a line of text or the score, in assembly        | same as before                                                                                            |
| [`coin.h`](0x002a_magic/coin.h)           | The names in `coin.c` that other files may use        | same as before                                                                                            |
| [`decimal.h`](0x002a_magic/decimal.h)     | The names in `decimal.s` that other files may use     | same as before                                                                                            |
| [`decimal.s`](0x002a_magic/decimal.s)     | Adds decimal numbers, in assembly                     | same as before                                                                                            |
| [`font.s`](0x002a_magic/font.s)           | The pictures of the letters and digits                | same as before                                                                                            |
| [`frame.c`](0x002a_magic/frame.c)         | Vertical sync, vertical blank, overscan and the timer | same as before                                                                                            |
| [`frame.h`](0x002a_magic/frame.h)         | The names in `frame.c` that other files may use       | same as before                                                                                            |
| [`kernel.h`](0x002a_magic/kernel.h)       | The names in `kernel.s`                               | same as before                                                                                            |
| [`kernel.s`](0x002a_magic/kernel.s)       | Draws the picture line by line, in assembly           | same as before                                                                                            |
| [`maze.c`](0x002a_magic/maze.c)           | The maze: its walls and its open cells                | same as before                                                                                            |
| [`maze.h`](0x002a_magic/maze.h)           | The names in `maze.c` that other files may use        | same as before                                                                                            |
| [`maze_data.c`](0x002a_magic/maze_data.c) | The walls of the six mazes                            | same as before                                                                                            |
| [`random.c`](0x002a_magic/random.c)       | Random numbers                                        | same as before                                                                                            |
| [`random.h`](0x002a_magic/random.h)       | The names in `random.c` that other files may use      | same as before                                                                                            |
| [`runner.c`](0x002a_magic/runner.c)       | The runner in the maze                                | same as before                                                                                            |
| [`runner.h`](0x002a_magic/runner.h)       | The names in `runner.c` that other files may use      | same as before                                                                                            |
| [`score.c`](0x002a_magic/score.c)         | The score and the lives                               | same as before                                                                                            |
| [`score.h`](0x002a_magic/score.h)         | The names in `score.c` that other files may use       | same as before                                                                                            |
| [`screen.c`](0x002a_magic/screen.c)       | The title and the end                                 | same as before                                                                                            |
| [`screen.h`](0x002a_magic/screen.h)       | The names in `screen.c` that other files may use      | same as before                                                                                            |
| [`sound.c`](0x002a_magic/sound.c)         | Sound effects and the song                            | same as before                                                                                            |
| [`sound.h`](0x002a_magic/sound.h)         | The names in `sound.c` that other files may use       | same as before                                                                                            |
| [`text.c`](0x002a_magic/text.c)           | Words on the screen                                   | same as before                                                                                            |
| [`text.h`](0x002a_magic/text.h)           | The names in `text.c` that other files may use        | same as before                                                                                            |

#### File: [`main.c`](0x002a_magic/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "coin.h"
#include "frame.h"
#include "guard.h"
#include "kernel.h"
#include "maze.h"
#include "random.h"
#include "runner.h"
#include "score.h"
#include "screen.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01
/** Bit of CXPPMM: the runner touches the guard. */
#define GUARD_TOUCHES 0x80
/** Bit of CXM0P: the runner touches the coin. */
#define COIN_TOUCHES 0x40
/** Color of the text. */
#define COLOR_TEXT 0x0E

/**
 * @brief Puts all back to the start.
 */
static void StartRunner(void) {
    RunnerInit();
    GuardInit();
}

/**
 * @brief Opens the maze and gets everything ready.
 */
static void StartLevel(void) {
    MazeInit();
    CoinInit();
    SoundPlay(SOUND_LEVEL);
    StartRunner();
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
    TextLetter(LETTER_RUNNER);
    TextLetter(g_lives);
}

/**
 * @brief Puts the score on the screen.
 */
static void ShowText(void) {
    g_text_place = 0;
    ShowScore();
}

/**
 * @brief Checks what has touched in the last picture.
 *
 * The TIA sees each pixel that two things share, and keeps a bit
 * for it. The kernel clears these bits before each picture.
 *
 * @return 0 if nothing has touched the runner, else another number.
 */
static unsigned char CheckHits(void) {
    if (TIA.cxm0p & COIN_TOUCHES)
        CoinTake();
    if ((TIA.cxppmm & GUARD_TOUCHES) && GuardTouch())
        RunnerCatch();
    return (TIA.cxm0p & COIN_TOUCHES) | (TIA.cxppmm & GUARD_TOUCHES);
}

/**
 * @brief Moves all who run.
 */
static void Run(void) {
    /* All stand still for one frame. It makes a hit feel strong. */
    if (CheckHits())
        return;
    RunnerUpdate();
    GuardUpdate();
}

/**
 * @brief Shows the caught runner, and then starts again.
 */
static void ShowLoss(void) {
    RunnerShowCaught();
    if (!g_caught)
        StartRunner();
}

/**
 * @brief Goes on, or starts again when all coins are taken.
 */
static void Play(void) {
    if (g_caught)
        ShowLoss();
    else if (g_coins)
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
 * @brief Does one half of the work for the picture.
 *
 * There is not enough time for all of it, so the text and the
 * joystick take turns. 30 times in a second is enough for them.
 */
static void TakeTurns(void) {
    if (g_time & 1) {
        ShowText();
    } else {
        RunnerReadStick();
        CoinUpdate();
    }
}

/**
 * @brief Gets the sound and the picture ready.
 */
static void Prepare(void) {
    SoundUpdate();
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    TakeTurns();
    GuardShow();
    CoinShow();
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
 * @brief Plays until all lives are lost.
 */
static void PlayGame(void) {
    StartGame();
    while (g_lives || g_caught)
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
| 7 | `#include "coin.h"` | Brings in `coin.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "guard.h"` | Brings in `guard.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "runner.h"` | Brings in `runner.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 15 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 17 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 18 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 21 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 23 | `#define GUARD_TOUCHES 0x80` | From now on, `GUARD_TOUCHES` means `0x80`. Bit of CXPPMM: the runner touches the guard. It needs no memory. |
| 25 | `#define COIN_TOUCHES 0x40` | From now on, `COIN_TOUCHES` means `0x40`. Bit of CXM0P: the runner touches the coin. It needs no memory. |
| 27 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of the text. It needs no memory. |
| 32 | `static void StartRunner(void) {` | The function `StartRunner` begins here. Puts all back to the start. |
| 33 | `RunnerInit();` | Calls the function `RunnerInit`: Puts the runner at the start. After that, the program goes on here. |
| 34 | `GuardInit();` | Calls the function `GuardInit`: Puts both guards at their start. After that, the program goes on here. |
| 35 | `}` | The end of the function `StartRunner`. |
| 40 | `static void StartLevel(void) {` | The function `StartLevel` begins here. Opens the maze and gets everything ready. |
| 41 | `MazeInit();` | Calls the function `MazeInit`: Opens the maze and gives it its color. After that, the program goes on here. |
| 42 | `CoinInit();` | Calls the function `CoinInit`: Gets the coins of a new level ready. After that, the program goes on here. |
| 43 | `SoundPlay(SOUND_LEVEL);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_LEVEL`. After that, the program goes on here. `SOUND_LEVEL` is `5`: A new level begins. |
| 44 | `StartRunner();` | Calls the function `StartRunner`: Puts all back to the start. After that, the program goes on here. |
| 45 | `}` | The end of the function `StartLevel`. |
| 50 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 51 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 52 | `ScoreInit();` | Calls the function `ScoreInit`: Sets the score to 0 and fills up the lives. After that, the program goes on here. |
| 53 | `StartLevel();` | Calls the function `StartLevel`: Opens the maze and gets everything ready. After that, the program goes on here. |
| 54 | `}` | The end of the function `StartGame`. |
| 59 | `static void ShowScore(void) {` | The function `ShowScore` begins here. Writes the score and the lives. |
| 60 | `TextDigits(g_score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[1]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 61 | `TextDigits(g_score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[0]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 62 | `TextLetter(LETTER_RUNNER);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `LETTER_RUNNER`. After that, the program goes on here. `LETTER_RUNNER` is `11`: Number of the runner in the font. |
| 63 | `TextLetter(g_lives);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_lives`. After that, the program goes on here. `g_lives`: Lives that are left. |
| 64 | `}` | The end of the function `ShowScore`. |
| 69 | `static void ShowText(void) {` | The function `ShowText` begins here. Puts the score on the screen. |
| 70 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 71 | `ShowScore();` | Calls the function `ShowScore`: Writes the score and the lives. After that, the program goes on here. |
| 72 | `}` | The end of the function `ShowText`. |
| 82 | `static unsigned char CheckHits(void) {` | The function `CheckHits` begins here. Checks what has touched in the last picture. It gives back: 0 if nothing has touched the runner, else another number. |
| 83 | `if (TIA.cxm0p & COIN_TOUCHES)` | Is `TIA.cxm0p & COIN_TOUCHES` true? Then the next part runs. `TIA.cxm0p` remembers what the shot of the first sprite has touched. `COIN_TOUCHES` is `0x40`: Bit of CXM0P: the runner touches the coin. `&` keeps only the bits that are 1 on both sides. |
| 84 | `CoinTake();` | Calls the function `CoinTake`: Gives the coin to the runner. After that, the program goes on here. |
| 85 | `if ((TIA.cxppmm & GUARD_TOUCHES) && GuardTouch())` | Is `(TIA.cxppmm & GUARD_TOUCHES) && GuardTouch()` true? Then the next part runs. `TIA.cxppmm` has bit 7 on if both sprites have touched. `GUARD_TOUCHES` is `0x80`: Bit of CXPPMM: the runner touches the guard. `GuardTouch`: Checks what happens when the runner touches the guard that was shown. `&&` means “and”: both sides must be true. `&` keeps only the bits that are 1 on both sides. |
| 86 | `RunnerCatch();` | Calls the function `RunnerCatch`: Catches the runner and takes one life. After that, the program goes on here. |
| 87 | `return (TIA.cxm0p & COIN_TOUCHES) \| (TIA.cxppmm & GUARD_TOUCHES);` | Leaves the function and gives back `(TIA.cxm0p & COIN_TOUCHES) \| (TIA.cxppmm & GUARD_TOUCHES)`. `TIA.cxm0p` remembers what the shot of the first sprite has touched. `TIA.cxppmm` has bit 7 on if both sprites have touched. `COIN_TOUCHES` is `0x40`: Bit of CXM0P: the runner touches the coin. `GUARD_TOUCHES` is `0x80`: Bit of CXPPMM: the runner touches the guard. `&` keeps only the bits that are 1 on both sides. `\|` puts the bits of both sides together. |
| 88 | `}` | The end of the function `CheckHits`. |
| 93 | `static void Run(void) {` | The function `Run` begins here. Moves all who run. |
| 95 | `if (CheckHits())` | Is `CheckHits()` true? Then the next part runs. `CheckHits`: Checks what has touched in the last picture. The comment above it says why: All stand still for one frame. It makes a hit feel strong. |
| 96 | `return;` | Leaves the function now. |
| 97 | `RunnerUpdate();` | Calls the function `RunnerUpdate`: Runs one step. After that, the program goes on here. |
| 98 | `GuardUpdate();` | Calls the function `GuardUpdate`: Moves the guard that was shown. After that, the program goes on here. |
| 99 | `}` | The end of the function `Run`. |
| 104 | `static void ShowLoss(void) {` | The function `ShowLoss` begins here. Shows the caught runner, and then starts again. |
| 105 | `RunnerShowCaught();` | Calls the function `RunnerShowCaught`: Shows one frame of the caught runner. After that, the program goes on here. |
| 106 | `if (!g_caught)` | Is `!g_caught` true? Then the next part runs. `g_caught`: Frames until the caught runner is gone, or 0. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 107 | `StartRunner();` | Calls the function `StartRunner`: Puts all back to the start. After that, the program goes on here. |
| 108 | `}` | The end of the function `ShowLoss`. |
| 113 | `static void Play(void) {` | The function `Play` begins here. Goes on, or starts again when all coins are taken. |
| 114 | `if (g_caught)` | Is `g_caught` true? Then the next part runs. `g_caught`: Frames until the caught runner is gone, or 0. |
| 115 | `ShowLoss();` | Calls the function `ShowLoss`: Shows the caught runner, and then starts again. After that, the program goes on here. |
| 116 | `else if (g_coins)` | If not, one more question: is `g_coins` true? Then the next part runs. `g_coins`: Coins that are left in this level. |
| 117 | `Run();` | Calls the function `Run`: Moves all who run. After that, the program goes on here. |
| 118 | `else` | If not, the next part runs. |
| 119 | `StartLevel();` | Calls the function `StartLevel`: Opens the maze and gets everything ready. After that, the program goes on here. |
| 120 | `}` | The end of the function `Play`. |
| 125 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Decides what happens in this frame. |
| 126 | `if (!(RIOT.swchb & SWITCH_RESET))` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 127 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 128 | `else` | If not, the next part runs. |
| 129 | `Play();` | Calls the function `Play`: Goes on, or starts again when all coins are taken. After that, the program goes on here. |
| 130 | `}` | The end of the function `UpdateGame`. |
| 138 | `static void TakeTurns(void) {` | The function `TakeTurns` begins here. Does one half of the work for the picture. |
| 139 | `if (g_time & 1) {` | Is `g_time & 1` true? Then the next part runs. `g_time`: Counts all frames. `&` keeps only the bits that are 1 on both sides. |
| 140 | `ShowText();` | Calls the function `ShowText`: Puts the score on the screen. After that, the program goes on here. |
| 141 | `} else {` | If not, the next part runs. |
| 142 | `RunnerReadStick();` | Calls the function `RunnerReadStick`: Reads the joystick, and remembers where the player wants to go. After that, the program goes on here. |
| 143 | `CoinUpdate();` | Calls the function `CoinUpdate`: Looks for a place for the next coin, if there is none. After that, the program goes on here. |
| 144 | `}` | The end of this part. |
| 145 | `}` | The end of the function `TakeTurns`. |
| 150 | `static void Prepare(void) {` | The function `Prepare` begins here. Gets the sound and the picture ready. |
| 151 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 152 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 153 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 154 | `TakeTurns();` | Calls the function `TakeTurns`: Does one half of the work for the picture. After that, the program goes on here. |
| 155 | `GuardShow();` | Calls the function `GuardShow`: Shows one of the guards. After that, the program goes on here. |
| 156 | `CoinShow();` | Calls the function `CoinShow`: Shows the coin. After that, the program goes on here. |
| 157 | `KernelPlace();` | Calls the function `KernelPlace`: Moves the text and the coin into place. After that, the program goes on here. |
| 158 | `}` | The end of the function `Prepare`. |
| 166 | `static void RunFrame(void) {` | The function `RunFrame` begins here. Runs one frame of the game. |
| 167 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 168 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 169 | `Prepare();` | Calls the function `Prepare`: Gets the sound and the picture ready. After that, the program goes on here. |
| 170 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 171 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the text and the whole maze. After that, the program goes on here. |
| 172 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 173 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts all frames. |
| 174 | `UpdateGame();` | Calls the function `UpdateGame`: Decides what happens in this frame. After that, the program goes on here. |
| 175 | `}` | The end of the function `RunFrame`. |
| 180 | `static void PlayGame(void) {` | The function `PlayGame` begins here. Plays until all lives are lost. |
| 181 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 182 | `while (g_lives \|\| g_caught)` | Repeats the next part while `g_lives \|\| g_caught` is true, so not 0. `g_lives`: Lives that are left. `g_caught`: Frames until the caught runner is gone, or 0. `\|\|` means “or”: it is enough if one side is true. |
| 183 | `RunFrame();` | Calls the function `RunFrame`: Runs one frame of the game. After that, the program goes on here. |
| 184 | `ScoreKeep();` | Calls the function `ScoreKeep`: Keeps the score if it is the best one. After that, the program goes on here. |
| 185 | `}` | The end of the function `PlayGame`. |
| 190 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 191 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 192 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 193 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 194 | `PlayGame();` | Calls the function `PlayGame`: Plays until all lives are lost. After that, the program goes on here. |
| 195 | `ScreenShow(SCREEN_OVER);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_OVER`. After that, the program goes on here. `SCREEN_OVER` is `1`: The end of a game. |
| 196 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 197 | `}` | The end of the loop, back to its beginning. |
| 198 | `}` | The end of the function `main`. |

#### File: [`coin.c`](0x002a_magic/coin.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "coin.h"
#include "guard.h"
#include "kernel.h"
#include "maze.h"
#include "random.h"
#include "score.h"
#include "sound.h"

/** Coins of one level. */
#define COINS 9
/** The last coin of a level. */
#define COIN_DIAMOND 1
/** Pixels from the cell to the coin. */
#define COIN_ROOM_X 3
/** Pixels from the cell to the diamond, which is as wide as it. */
#define DIAMOND_ROOM_X 1
/** Rows from the cell to the coin. */
#define COIN_ROOM_Y 3
/** Width of a coin, a value for NUSIZ0. */
#define SIZE_COIN 0x20
/** Width of a magic coin, every now and then. */
#define SIZE_MAGIC 0x10
/** Width of the diamond. */
#define SIZE_DIAMOND 0x30
/** Points for a coin. */
#define COIN_POINTS 0x10
/** Points for the diamond. */
#define DIAMOND_POINTS 0x50

/** Coins that are left in this level. */
unsigned char g_coins;

void CoinInit(void) {
    g_coins = COINS;
    g_coin_y = ROW_HIDDEN;
}

/**
 * @brief Checks if the coin is a magic one.
 * @return 1 if it is, else 0.
 */
static unsigned char IsMagic(void) {
    return g_coins == 6 || g_coins == 3;
}

/**
 * @brief Tries one cell. The one to the right of it must be open.
 * @return 1 if it is, else 0.
 */
static unsigned char FindCell(void) {
    g_walk_way = GO_RIGHT;
    g_walk_x = (Random() ^ g_time) & 0x78;
    g_walk_y = Random() & 0x78;
    return g_walk_y < MAZE_LINES * CELL && MazeIsOpen();
}

/**
 * @brief Puts the coin into the open cell that was found, or into
 *        the same cell on the other side of the maze.
 */
static void PutCoin(void) {
    if (g_time & 2)
        g_walk_x = SCREEN_WIDTH - CELL * 3 - g_walk_x;
    g_coin_x = g_walk_x + CELL + DIAMOND_ROOM_X;
    if (g_coins != COIN_DIAMOND)
        g_coin_x += COIN_ROOM_X - DIAMOND_ROOM_X;
    g_coin_y = g_walk_y + COIN_ROOM_Y;
}

void CoinUpdate(void) {
    if (g_coin_y == ROW_HIDDEN && FindCell())
        PutCoin();
}

void CoinShow(void) {
    g_coin_size = SIZE_COIN;
    if (g_coins == COIN_DIAMOND)
        g_coin_size = SIZE_DIAMOND;
    else if (IsMagic())
        g_coin_size = g_time & 4 ? SIZE_COIN : SIZE_MAGIC;
}

void CoinTake(void) {
    ScoreAdd(g_coins == COIN_DIAMOND ? DIAMOND_POINTS : COIN_POINTS);
    SoundPlay(g_coins == COIN_DIAMOND ? SOUND_DIAMOND : SOUND_COIN);
    if (IsMagic())
        GuardScare();
    --g_coins;
    g_coin_y = ROW_HIDDEN;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "coin.h"` | Brings in `coin.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "guard.h"` | Brings in `guard.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#define COINS 9` | From now on, `COINS` means `9`. Coins of one level. It needs no memory. |
| 18 | `#define COIN_DIAMOND 1` | From now on, `COIN_DIAMOND` means `1`. The last coin of a level. It needs no memory. |
| 20 | `#define COIN_ROOM_X 3` | From now on, `COIN_ROOM_X` means `3`. Pixels from the cell to the coin. It needs no memory. |
| 22 | `#define DIAMOND_ROOM_X 1` | From now on, `DIAMOND_ROOM_X` means `1`. Pixels from the cell to the diamond, which is as wide as it. It needs no memory. |
| 24 | `#define COIN_ROOM_Y 3` | From now on, `COIN_ROOM_Y` means `3`. Rows from the cell to the coin. It needs no memory. |
| 26 | `#define SIZE_COIN 0x20` | From now on, `SIZE_COIN` means `0x20`. Width of a coin, a value for NUSIZ0. It needs no memory. |
| 28 | `#define SIZE_MAGIC 0x10` | From now on, `SIZE_MAGIC` means `0x10`. Width of a magic coin, every now and then. It needs no memory. |
| 30 | `#define SIZE_DIAMOND 0x30` | From now on, `SIZE_DIAMOND` means `0x30`. Width of the diamond. It needs no memory. |
| 32 | `#define COIN_POINTS 0x10` | From now on, `COIN_POINTS` means `0x10`. Points for a coin. It needs no memory. |
| 34 | `#define DIAMOND_POINTS 0x50` | From now on, `DIAMOND_POINTS` means `0x50`. Points for the diamond. It needs no memory. |
| 37 | `unsigned char g_coins;` | The variable `g_coins`: Coins that are left in this level. It lies in the RAM. |
| 39 | `void CoinInit(void) {` | The function `CoinInit` begins here. Gets the coins of a new level ready. |
| 40 | `g_coins = COINS;` | Puts `COINS` into `g_coins`. `g_coins`: Coins that are left in this level. `COINS` is `9`: Coins of one level. |
| 41 | `g_coin_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_coin_y`. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. `ROW_HIDDEN` is `200`: Row that hides the coin. |
| 42 | `}` | The end of the function `CoinInit`. |
| 48 | `static unsigned char IsMagic(void) {` | The function `IsMagic` begins here. Checks if the coin is a magic one. It gives back: 1 if it is, else 0. |
| 49 | `return g_coins == 6 \|\| g_coins == 3;` | Leaves the function and gives back `g_coins == 6 \|\| g_coins == 3`. `g_coins`: Coins that are left in this level. `\|\|` means “or”: it is enough if one side is true. `==` asks if both sides are the same. |
| 50 | `}` | The end of the function `IsMagic`. |
| 56 | `static unsigned char FindCell(void) {` | The function `FindCell` begins here. Tries one cell. It gives back: 1 if it is, else 0. |
| 57 | `g_walk_way = GO_RIGHT;` | Puts `GO_RIGHT` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `GO_RIGHT` is `1`: Direction right. |
| 58 | `g_walk_x = (Random() ^ g_time) & 0x78;` | Puts `(Random() ^ g_time) & 0x78` into `g_walk_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `Random`: Makes the next random number. `g_time`: Counts all frames. `&` keeps only the bits that are 1 on both sides. |
| 59 | `g_walk_y = Random() & 0x78;` | Puts `Random() & 0x78` into `g_walk_y`. `g_walk_y`: Row of the one that walks, 0 to 80. `Random`: Makes the next random number. `&` keeps only the bits that are 1 on both sides. |
| 60 | `return g_walk_y < MAZE_LINES * CELL && MazeIsOpen();` | Leaves the function and gives back `g_walk_y < MAZE_LINES * CELL && MazeIsOpen()`. `g_walk_y`: Row of the one that walks, 0 to 80. `MAZE_LINES` is `11`: Lines of one maze. `CELL` is `8`: Width of one cell in pixels, and its height in rows. `MazeIsOpen`: Checks the next cell in the direction g_walk_way. `&&` means “and”: both sides must be true. |
| 61 | `}` | The end of the function `FindCell`. |
| 67 | `static void PutCoin(void) {` | The function `PutCoin` begins here. Puts the coin into the open cell that was found, or into the same cell on the other side of the maze. |
| 68 | `if (g_time & 2)` | Is `g_time & 2` true? Then the next part runs. `g_time`: Counts all frames. `&` keeps only the bits that are 1 on both sides. |
| 69 | `g_walk_x = SCREEN_WIDTH - CELL * 3 - g_walk_x;` | Puts `SCREEN_WIDTH - CELL * 3 - g_walk_x` into `g_walk_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `SCREEN_WIDTH` is `160`: Pixels in one scanline. `CELL` is `8`: Width of one cell in pixels, and its height in rows. |
| 70 | `g_coin_x = g_walk_x + CELL + DIAMOND_ROOM_X;` | Puts `g_walk_x + CELL + DIAMOND_ROOM_X` into `g_coin_x`. `g_coin_x`: Column of the coin. `g_walk_x`: Column of the one that walks, 0 to 159. `CELL` is `8`: Width of one cell in pixels, and its height in rows. `DIAMOND_ROOM_X` is `1`: Pixels from the cell to the diamond, which is as wide as it. |
| 71 | `if (g_coins != COIN_DIAMOND)` | Is `g_coins != COIN_DIAMOND` true? Then the next part runs. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level. `!=` asks if both sides are different. |
| 72 | `g_coin_x += COIN_ROOM_X - DIAMOND_ROOM_X;` | Adds `COIN_ROOM_X - DIAMOND_ROOM_X` to `g_coin_x`. `g_coin_x`: Column of the coin. `COIN_ROOM_X` is `3`: Pixels from the cell to the coin. `DIAMOND_ROOM_X` is `1`: Pixels from the cell to the diamond, which is as wide as it. |
| 73 | `g_coin_y = g_walk_y + COIN_ROOM_Y;` | Puts `g_walk_y + COIN_ROOM_Y` into `g_coin_y`. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. `g_walk_y`: Row of the one that walks, 0 to 80. `COIN_ROOM_Y` is `3`: Rows from the cell to the coin. |
| 74 | `}` | The end of the function `PutCoin`. |
| 76 | `void CoinUpdate(void) {` | The function `CoinUpdate` begins here. Looks for a place for the next coin, if there is none. |
| 77 | `if (g_coin_y == ROW_HIDDEN && FindCell())` | Is `g_coin_y == ROW_HIDDEN && FindCell()` true? Then the next part runs. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. `ROW_HIDDEN` is `200`: Row that hides the coin. `FindCell`: Tries one cell. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 78 | `PutCoin();` | Calls the function `PutCoin`: Puts the coin into the open cell that was found, or into the same cell on the other side of the maze. After that, the program goes on here. |
| 79 | `}` | The end of the function `CoinUpdate`. |
| 81 | `void CoinShow(void) {` | The function `CoinShow` begins here. Shows the coin. |
| 82 | `g_coin_size = SIZE_COIN;` | Puts `SIZE_COIN` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `SIZE_COIN` is `0x20`: Width of a coin, a value for NUSIZ0. |
| 83 | `if (g_coins == COIN_DIAMOND)` | Is `g_coins == COIN_DIAMOND` true? Then the next part runs. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level. `==` asks if both sides are the same. |
| 84 | `g_coin_size = SIZE_DIAMOND;` | Puts `SIZE_DIAMOND` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `SIZE_DIAMOND` is `0x30`: Width of the diamond. |
| 85 | `else if (IsMagic())` | If not, one more question: is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one. |
| 86 | `g_coin_size = g_time & 4 ? SIZE_COIN : SIZE_MAGIC;` | Puts `g_time & 4 ? SIZE_COIN : SIZE_MAGIC` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `g_time`: Counts all frames. `SIZE_COIN` is `0x20`: Width of a coin, a value for NUSIZ0. `SIZE_MAGIC` is `0x10`: Width of a magic coin, every now and then. `&` keeps only the bits that are 1 on both sides. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 87 | `}` | The end of the function `CoinShow`. |
| 89 | `void CoinTake(void) {` | The function `CoinTake` begins here. Gives the coin to the runner. |
| 90 | `ScoreAdd(g_coins == COIN_DIAMOND ? DIAMOND_POINTS : COIN_POINTS);` | Calls the function `ScoreAdd`: Adds points. It gets `g_coins == COIN_DIAMOND ? DIAMOND_POINTS : COIN_POINTS`. After that, the program goes on here. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level. `DIAMOND_POINTS` is `0x50`: Points for the diamond. `COIN_POINTS` is `0x10`: Points for a coin. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 91 | `SoundPlay(g_coins == COIN_DIAMOND ? SOUND_DIAMOND : SOUND_COIN);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `g_coins == COIN_DIAMOND ? SOUND_DIAMOND : SOUND_COIN`. After that, the program goes on here. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level. `SOUND_DIAMOND` is `1`: The diamond. `SOUND_COIN` is `0`: A coin. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 92 | `if (IsMagic())` | Is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one. |
| 93 | `GuardScare();` | Calls the function `GuardScare`: Makes the guards afraid for some seconds. After that, the program goes on here. |
| 94 | `--g_coins;` | Takes 1 away from `g_coins`. `g_coins`: Coins that are left in this level. |
| 95 | `g_coin_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_coin_y`. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. `ROW_HIDDEN` is `200`: Row that hides the coin. |
| 96 | `}` | The end of the function `CoinTake`. |

#### File: [`guard.c`](0x002a_magic/guard.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "guard.h"
#include "art.h"
#include "kernel.h"
#include "maze.h"
#include "random.h"
#include "score.h"
#include "sound.h"
#include <atari2600.h>

/** Row in which both guards start. */
#define START_Y 8
/** Turns in which the guards are afraid. */
#define FEAR_TIME 236
/** Frames in which the fear ends. The guards blink. */
#define FEAR_ENDS 60
/** At one corner of eight, a guard takes a way nobody expects. */
#define SURPRISE 7
/** Points for a guard. */
#define GUARD_POINTS 0x50
/** Color of a guard that is afraid. */
#define COLOR_AFRAID 0x9C
/** Color of a guard when the fear ends. */
#define COLOR_BLINK 0x0E
/** Bit of the time that decides what the second guard wants. */
#define COIN_TIME 0x80

/** Frames in which the guards are afraid, or 0. */
unsigned char g_fear;
/** Column of each guard. */
static unsigned char g_xs[GUARD_COUNT];
/** Row of each guard. */
static unsigned char g_ys[GUARD_COUNT];
/** Where each guard goes. */
static unsigned char g_ways[GUARD_COUNT];
/** Number of the guard whose turn it is. */
static unsigned char g_guard;
/** Column to which the guard wants to go. */
static unsigned char g_aim_x;
/** Row to which the guard wants to go. */
static unsigned char g_aim_y;
/** Way to the aim, to the side. */
static unsigned char g_side;
/** Way to the aim, up or down. */
static unsigned char g_updown;
/** The four ways, the best one first. */
static unsigned char g_sorted[GO_COUNT];

/** Column in which each guard starts. */
static const unsigned char g_start_xs[] = {8, 144};
/** Color of each guard. */
static const unsigned char g_colors[] = {0x46, 0x5A};

/**
 * @brief Sends the guard whose turn it is to its start.
 */
static void GoHome(void) {
    g_xs[g_guard] = g_start_xs[g_guard];
    g_ys[g_guard] = START_Y;
    g_ways[g_guard] = GO_DOWN;
}

void GuardInit(void) {
    g_guard = 1;
    GoHome();
    g_guard = 0;
    GoHome();
    g_fear = 0;
}

/**
 * @brief Finds the color of the guard.
 * @return The color.
 */
static unsigned char FindColor(void) {
    if (!g_fear)
        return g_colors[g_guard];
    if (g_fear < FEAR_ENDS && (g_time & 8))
        return COLOR_BLINK;
    return COLOR_AFRAID;
}

void GuardShow(void) {
    g_guard = g_time & 1;
    g_guard_x = g_xs[g_guard];
    g_guard_y = g_ys[g_guard];
    g_guard_art = g_fear ? ART_AFRAID : ART_GUARD;
    g_guard_art += g_time & 8;
    g_guard_color = FindColor();
}

/**
 * @brief Decides where the guard wants to go.
 *
 * The first one follows the runner. The second one guards the coin
 * half of the time.
 */
static void TakeAim(void) {
    if (g_guard && (g_time & COIN_TIME) && g_coin_y != ROW_HIDDEN) {
        g_aim_x = g_coin_x;
        g_aim_y = g_coin_y;
        return;
    }
    g_aim_x = g_runner_x;
    g_aim_y = g_runner_y;
}

/**
 * @brief Finds the way to the aim, to the side.
 * @return How far it is.
 */
static unsigned char FindSide(void) {
    g_side = GO_RIGHT;
    if (g_aim_x >= g_walk_x)
        return g_aim_x - g_walk_x;
    g_side = GO_LEFT;
    return g_walk_x - g_aim_x;
}

/**
 * @brief Finds the way to the aim, up or down.
 * @return How far it is.
 */
static unsigned char FindUpDown(void) {
    g_updown = GO_DOWN;
    if (g_aim_y >= g_walk_y)
        return g_aim_y - g_walk_y;
    g_updown = GO_UP;
    return g_walk_y - g_aim_y;
}

/**
 * @brief Decides if the guard does the opposite of what it wants.
 *
 * It does so if it is afraid, and now and then without fear. Else a
 * guard could run in a circle forever, and never reach the runner.
 *
 * @return 1 if it does, else 0.
 */
static unsigned char IsOdd(void) {
    return g_fear || !(Random() & SURPRISE);
}

/**
 * @brief Sorts the four ways, the best one first.
 *
 * The longer way to the aim is the best, then comes the shorter one.
 * The other two lead off.
 */
static void SortWays(void) {
    unsigned char far_side = FindSide();
    unsigned char is_updown = FindUpDown() >= far_side;
    g_sorted[is_updown] = g_side;
    g_sorted[is_updown ^ 1] = g_updown;
    g_sorted[2] = g_sorted[1] ^ GO_BACK;
    g_sorted[3] = g_sorted[0] ^ GO_BACK;
}

/**
 * @brief Finds the way at a corner, and puts it into g_walk_way.
 *
 * The guard takes the first way that is open and does not lead back.
 * There always is one, because no maze has a dead end. An odd guard
 * reads the list from its end: with ^ 3, 0 to 3 become 3 to 0.
 */
static void FindWay(void) {
    unsigned char i = 0;
    unsigned char back = g_walk_way ^ GO_BACK;
    unsigned char mirror = IsOdd() ? 3 : 0;
    SortWays();
    do {
        g_walk_way = g_sorted[i ^ mirror];
        ++i;
    } while (g_walk_way == back || !MazeIsOpen());
}

/**
 * @brief Moves the guard one step.
 */
static void Step(void) {
    if (MazeIsOnCell())
        FindWay();
    MazeWalk();
}

/**
 * @brief Gets the place of the guard for its walk.
 */
static void Load(void) {
    g_walk_x = g_xs[g_guard];
    g_walk_y = g_ys[g_guard];
    g_walk_way = g_ways[g_guard];
}

/**
 * @brief Keeps the place of the guard after its walk.
 */
static void Save(void) {
    g_xs[g_guard] = g_walk_x;
    g_ys[g_guard] = g_walk_y;
    g_ways[g_guard] = g_walk_way;
}

void GuardUpdate(void) {
    if (g_fear)
        --g_fear;
    Load();
    TakeAim();
    Step();
    Save();
}

void GuardScare(void) {
    g_fear = FEAR_TIME;
}

unsigned char GuardTouch(void) {
    if (!g_fear)
        return 1;
    GoHome();
    ScoreAdd(GUARD_POINTS);
    SoundPlay(SOUND_GUARD);
    return 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "guard.h"` | Brings in `guard.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 17 | `#define START_Y 8` | From now on, `START_Y` means `8`. Row in which both guards start. It needs no memory. |
| 19 | `#define FEAR_TIME 236` | From now on, `FEAR_TIME` means `236`. Turns in which the guards are afraid. It needs no memory. |
| 21 | `#define FEAR_ENDS 60` | From now on, `FEAR_ENDS` means `60`. Frames in which the fear ends. It needs no memory. |
| 23 | `#define SURPRISE 7` | From now on, `SURPRISE` means `7`. At one corner of eight, a guard takes a way nobody expects. It needs no memory. |
| 25 | `#define GUARD_POINTS 0x50` | From now on, `GUARD_POINTS` means `0x50`. Points for a guard. It needs no memory. |
| 27 | `#define COLOR_AFRAID 0x9C` | From now on, `COLOR_AFRAID` means `0x9C`. Color of a guard that is afraid. It needs no memory. |
| 29 | `#define COLOR_BLINK 0x0E` | From now on, `COLOR_BLINK` means `0x0E`. Color of a guard when the fear ends. It needs no memory. |
| 31 | `#define COIN_TIME 0x80` | From now on, `COIN_TIME` means `0x80`. Bit of the time that decides what the second guard wants. It needs no memory. |
| 34 | `unsigned char g_fear;` | The variable `g_fear`: Frames in which the guards are afraid, or 0. It lies in the RAM. |
| 36 | `static unsigned char g_xs[GUARD_COUNT];` | The table `g_xs`: Column of each guard. It lies in the RAM. Only this file can use it. |
| 38 | `static unsigned char g_ys[GUARD_COUNT];` | The table `g_ys`: Row of each guard. It lies in the RAM. Only this file can use it. |
| 40 | `static unsigned char g_ways[GUARD_COUNT];` | The table `g_ways`: Where each guard goes. It lies in the RAM. Only this file can use it. |
| 42 | `static unsigned char g_guard;` | The variable `g_guard`: Number of the guard whose turn it is. It lies in the RAM. Only this file can use it. |
| 44 | `static unsigned char g_aim_x;` | The variable `g_aim_x`: Column to which the guard wants to go. It lies in the RAM. Only this file can use it. |
| 46 | `static unsigned char g_aim_y;` | The variable `g_aim_y`: Row to which the guard wants to go. It lies in the RAM. Only this file can use it. |
| 48 | `static unsigned char g_side;` | The variable `g_side`: Way to the aim, to the side. It lies in the RAM. Only this file can use it. |
| 50 | `static unsigned char g_updown;` | The variable `g_updown`: Way to the aim, up or down. It lies in the RAM. Only this file can use it. |
| 52 | `static unsigned char g_sorted[GO_COUNT];` | The table `g_sorted`: The four ways, the best one first. It lies in the RAM. Only this file can use it. |
| 55 | `static const unsigned char g_start_xs[] = {8, 144};` | The table `g_start_xs`: Column in which each guard starts. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for guard 0: `8`, guard 1: `144`. |
| 57 | `static const unsigned char g_colors[] = {0x46, 0x5A};` | The table `g_colors`: Color of each guard. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for guard 0: `0x46`, guard 1: `0x5A`. |
| 62 | `static void GoHome(void) {` | The function `GoHome` begins here. Sends the guard whose turn it is to its start. |
| 63 | `g_xs[g_guard] = g_start_xs[g_guard];` | Puts `g_start_xs[g_guard]` into `g_xs[g_guard]`. `g_xs`: Column of each guard. `g_guard`: Number of the guard whose turn it is. `g_start_xs`: Column in which each guard starts. |
| 64 | `g_ys[g_guard] = START_Y;` | Puts `START_Y` into `g_ys[g_guard]`. `g_ys`: Row of each guard. `g_guard`: Number of the guard whose turn it is. `START_Y` is `8`: Row in which both guards start. |
| 65 | `g_ways[g_guard] = GO_DOWN;` | Puts `GO_DOWN` into `g_ways[g_guard]`. `g_ways`: Where each guard goes. `g_guard`: Number of the guard whose turn it is. `GO_DOWN` is `2`: Direction down. |
| 66 | `}` | The end of the function `GoHome`. |
| 68 | `void GuardInit(void) {` | The function `GuardInit` begins here. Puts both guards at their start. |
| 69 | `g_guard = 1;` | Puts `1` into `g_guard`. `g_guard`: Number of the guard whose turn it is. |
| 70 | `GoHome();` | Calls the function `GoHome`: Sends the guard whose turn it is to its start. After that, the program goes on here. |
| 71 | `g_guard = 0;` | Puts `0` into `g_guard`. `g_guard`: Number of the guard whose turn it is. |
| 72 | `GoHome();` | Calls the function `GoHome`: Sends the guard whose turn it is to its start. After that, the program goes on here. |
| 73 | `g_fear = 0;` | Puts `0` into `g_fear`. `g_fear`: Frames in which the guards are afraid, or 0. |
| 74 | `}` | The end of the function `GuardInit`. |
| 80 | `static unsigned char FindColor(void) {` | The function `FindColor` begins here. Finds the color of the guard. It gives back: The color. |
| 81 | `if (!g_fear)` | Is `!g_fear` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 82 | `return g_colors[g_guard];` | Leaves the function and gives back `g_colors[g_guard]`. `g_colors`: Color of each guard. `g_guard`: Number of the guard whose turn it is. |
| 83 | `if (g_fear < FEAR_ENDS && (g_time & 8))` | Is `g_fear < FEAR_ENDS && (g_time & 8)` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0. `FEAR_ENDS` is `60`: Frames in which the fear ends. `g_time`: Counts all frames. `&&` means “and”: both sides must be true. `&` keeps only the bits that are 1 on both sides. |
| 84 | `return COLOR_BLINK;` | Leaves the function and gives back `COLOR_BLINK`. `COLOR_BLINK` is `0x0E`: Color of a guard when the fear ends. |
| 85 | `return COLOR_AFRAID;` | Leaves the function and gives back `COLOR_AFRAID`. `COLOR_AFRAID` is `0x9C`: Color of a guard that is afraid. |
| 86 | `}` | The end of the function `FindColor`. |
| 88 | `void GuardShow(void) {` | The function `GuardShow` begins here. Shows one of the guards. |
| 89 | `g_guard = g_time & 1;` | Puts `g_time & 1` into `g_guard`. `g_guard`: Number of the guard whose turn it is. `g_time`: Counts all frames. `&` keeps only the bits that are 1 on both sides. |
| 90 | `g_guard_x = g_xs[g_guard];` | Puts `g_xs[g_guard]` into `g_guard_x`. `g_guard_x`: Left edge of the guard on screen. `g_xs`: Column of each guard. `g_guard`: Number of the guard whose turn it is. |
| 91 | `g_guard_y = g_ys[g_guard];` | Puts `g_ys[g_guard]` into `g_guard_y`. `g_guard_y`: Top row of the guard on screen. `g_ys`: Row of each guard. `g_guard`: Number of the guard whose turn it is. |
| 92 | `g_guard_art = g_fear ? ART_AFRAID : ART_GUARD;` | Puts `g_fear ? ART_AFRAID : ART_GUARD` into `g_guard_art`. `g_guard_art`: First line of the picture of the guard in g_art. `g_fear`: Frames in which the guards are afraid, or 0. `ART_AFRAID` is `48`: A guard that is afraid. `ART_GUARD` is `32`: A guard. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 93 | `g_guard_art += g_time & 8;` | Adds `g_time & 8` to `g_guard_art`. `g_guard_art`: First line of the picture of the guard in g_art. `g_time`: Counts all frames. `&` keeps only the bits that are 1 on both sides. |
| 94 | `g_guard_color = FindColor();` | Puts `FindColor()` into `g_guard_color`. `g_guard_color`: Color of the guard on screen. `FindColor`: Finds the color of the guard. |
| 95 | `}` | The end of the function `GuardShow`. |
| 103 | `static void TakeAim(void) {` | The function `TakeAim` begins here. Decides where the guard wants to go. |
| 104 | `if (g_guard && (g_time & COIN_TIME) && g_coin_y != ROW_HIDDEN) {` | Is `g_guard && (g_time & COIN_TIME) && g_coin_y != ROW_HIDDEN` true? Then the next part runs. `g_guard`: Number of the guard whose turn it is. `g_time`: Counts all frames. `COIN_TIME` is `0x80`: Bit of the time that decides what the second guard wants. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. `ROW_HIDDEN` is `200`: Row that hides the coin. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. `&` keeps only the bits that are 1 on both sides. |
| 105 | `g_aim_x = g_coin_x;` | Puts `g_coin_x` into `g_aim_x`. `g_aim_x`: Column to which the guard wants to go. `g_coin_x`: Column of the coin. |
| 106 | `g_aim_y = g_coin_y;` | Puts `g_coin_y` into `g_aim_y`. `g_aim_y`: Row to which the guard wants to go. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. |
| 107 | `return;` | Leaves the function now. |
| 108 | `}` | The end of this part. |
| 109 | `g_aim_x = g_runner_x;` | Puts `g_runner_x` into `g_aim_x`. `g_aim_x`: Column to which the guard wants to go. `g_runner_x`: Left edge of the runner, 0 to 159. |
| 110 | `g_aim_y = g_runner_y;` | Puts `g_runner_y` into `g_aim_y`. `g_aim_y`: Row to which the guard wants to go. `g_runner_y`: Top row of the runner, 1 to 80. |
| 111 | `}` | The end of the function `TakeAim`. |
| 117 | `static unsigned char FindSide(void) {` | The function `FindSide` begins here. Finds the way to the aim, to the side. It gives back: How far it is. |
| 118 | `g_side = GO_RIGHT;` | Puts `GO_RIGHT` into `g_side`. `g_side`: Way to the aim, to the side. `GO_RIGHT` is `1`: Direction right. |
| 119 | `if (g_aim_x >= g_walk_x)` | Is `g_aim_x >= g_walk_x` true? Then the next part runs. `g_aim_x`: Column to which the guard wants to go. `g_walk_x`: Column of the one that walks, 0 to 159. `>=` means: bigger, or the same. |
| 120 | `return g_aim_x - g_walk_x;` | Leaves the function and gives back `g_aim_x - g_walk_x`. `g_aim_x`: Column to which the guard wants to go. `g_walk_x`: Column of the one that walks, 0 to 159. |
| 121 | `g_side = GO_LEFT;` | Puts `GO_LEFT` into `g_side`. `g_side`: Way to the aim, to the side. `GO_LEFT` is `3`: Direction left. |
| 122 | `return g_walk_x - g_aim_x;` | Leaves the function and gives back `g_walk_x - g_aim_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `g_aim_x`: Column to which the guard wants to go. |
| 123 | `}` | The end of the function `FindSide`. |
| 129 | `static unsigned char FindUpDown(void) {` | The function `FindUpDown` begins here. Finds the way to the aim, up or down. It gives back: How far it is. |
| 130 | `g_updown = GO_DOWN;` | Puts `GO_DOWN` into `g_updown`. `g_updown`: Way to the aim, up or down. `GO_DOWN` is `2`: Direction down. |
| 131 | `if (g_aim_y >= g_walk_y)` | Is `g_aim_y >= g_walk_y` true? Then the next part runs. `g_aim_y`: Row to which the guard wants to go. `g_walk_y`: Row of the one that walks, 0 to 80. `>=` means: bigger, or the same. |
| 132 | `return g_aim_y - g_walk_y;` | Leaves the function and gives back `g_aim_y - g_walk_y`. `g_aim_y`: Row to which the guard wants to go. `g_walk_y`: Row of the one that walks, 0 to 80. |
| 133 | `g_updown = GO_UP;` | Puts `GO_UP` into `g_updown`. `g_updown`: Way to the aim, up or down. `GO_UP` is `0`: Direction up. |
| 134 | `return g_walk_y - g_aim_y;` | Leaves the function and gives back `g_walk_y - g_aim_y`. `g_walk_y`: Row of the one that walks, 0 to 80. `g_aim_y`: Row to which the guard wants to go. |
| 135 | `}` | The end of the function `FindUpDown`. |
| 145 | `static unsigned char IsOdd(void) {` | The function `IsOdd` begins here. Decides if the guard does the opposite of what it wants. It gives back: 1 if it does, else 0. |
| 146 | `return g_fear \|\| !(Random() & SURPRISE);` | Leaves the function and gives back `g_fear \|\| !(Random() & SURPRISE)`. `g_fear`: Frames in which the guards are afraid, or 0. `Random`: Makes the next random number. `SURPRISE` is `7`: At one corner of eight, a guard takes a way nobody expects. `\|\|` means “or”: it is enough if one side is true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 147 | `}` | The end of the function `IsOdd`. |
| 155 | `static void SortWays(void) {` | The function `SortWays` begins here. Sorts the four ways, the best one first. |
| 156 | `unsigned char far_side = FindSide();` | Makes a small variable `far_side` for this function only, and puts `FindSide()` into it. `FindSide`: Finds the way to the aim, to the side. |
| 157 | `unsigned char is_updown = FindUpDown() >= far_side;` | Makes a small variable `is_updown` for this function only, and puts `FindUpDown() >= far_side` into it. `FindUpDown`: Finds the way to the aim, up or down. `>=` means: bigger, or the same. |
| 158 | `g_sorted[is_updown] = g_side;` | Puts `g_side` into `g_sorted[is_updown]`. `g_sorted`: The four ways, the best one first. `g_side`: Way to the aim, to the side. |
| 159 | `g_sorted[is_updown ^ 1] = g_updown;` | Puts `g_updown` into `g_sorted[is_updown ^ 1]`. `g_sorted`: The four ways, the best one first. `g_updown`: Way to the aim, up or down. |
| 160 | `g_sorted[2] = g_sorted[1] ^ GO_BACK;` | Puts `g_sorted[1] ^ GO_BACK` into `g_sorted[2]`. `g_sorted`: The four ways, the best one first. `GO_BACK` is `2`: Turns a direction around when it is added with ^. |
| 161 | `g_sorted[3] = g_sorted[0] ^ GO_BACK;` | Puts `g_sorted[0] ^ GO_BACK` into `g_sorted[3]`. `g_sorted`: The four ways, the best one first. `GO_BACK` is `2`: Turns a direction around when it is added with ^. |
| 162 | `}` | The end of the function `SortWays`. |
| 171 | `static void FindWay(void) {` | The function `FindWay` begins here. Finds the way at a corner, and puts it into g_walk_way. |
| 172 | `unsigned char i = 0;` | Makes a small variable `i` for this function only, and puts `0` into it. |
| 173 | `unsigned char back = g_walk_way ^ GO_BACK;` | Makes a small variable `back` for this function only, and puts `g_walk_way ^ GO_BACK` into it. `g_walk_way`: Direction of the one that walks, such as GO_UP. `GO_BACK` is `2`: Turns a direction around when it is added with ^. |
| 174 | `unsigned char mirror = IsOdd() ? 3 : 0;` | Makes a small variable `mirror` for this function only, and puts `IsOdd() ? 3 : 0` into it. `IsOdd`: Decides if the guard does the opposite of what it wants. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 175 | `SortWays();` | Calls the function `SortWays`: Sorts the four ways, the best one first. After that, the program goes on here. |
| 176 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 177 | `g_walk_way = g_sorted[i ^ mirror];` | Puts `g_sorted[i ^ mirror]` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_sorted`: The four ways, the best one first. |
| 178 | `++i;` | Adds 1 to `i`. |
| 179 | `} while (g_walk_way == back \|\| !MazeIsOpen());` | The end of the loop. While `g_walk_way == back \|\| !MazeIsOpen()` is true, it goes back to `do`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `MazeIsOpen`: Checks the next cell in the direction g_walk_way. `\|\|` means “or”: it is enough if one side is true. `==` asks if both sides are the same. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 180 | `}` | The end of the function `FindWay`. |
| 185 | `static void Step(void) {` | The function `Step` begins here. Moves the guard one step. |
| 186 | `if (MazeIsOnCell())` | Is `MazeIsOnCell()` true? Then the next part runs. `MazeIsOnCell`: Checks if g_walk_x and g_walk_y are exactly on a cell. |
| 187 | `FindWay();` | Calls the function `FindWay`: Finds the way at a corner, and puts it into g_walk_way. After that, the program goes on here. |
| 188 | `MazeWalk();` | Calls the function `MazeWalk`: Moves g_walk_x and g_walk_y one step. After that, the program goes on here. |
| 189 | `}` | The end of the function `Step`. |
| 194 | `static void Load(void) {` | The function `Load` begins here. Gets the place of the guard for its walk. |
| 195 | `g_walk_x = g_xs[g_guard];` | Puts `g_xs[g_guard]` into `g_walk_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `g_xs`: Column of each guard. `g_guard`: Number of the guard whose turn it is. |
| 196 | `g_walk_y = g_ys[g_guard];` | Puts `g_ys[g_guard]` into `g_walk_y`. `g_walk_y`: Row of the one that walks, 0 to 80. `g_ys`: Row of each guard. `g_guard`: Number of the guard whose turn it is. |
| 197 | `g_walk_way = g_ways[g_guard];` | Puts `g_ways[g_guard]` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_ways`: Where each guard goes. `g_guard`: Number of the guard whose turn it is. |
| 198 | `}` | The end of the function `Load`. |
| 203 | `static void Save(void) {` | The function `Save` begins here. Keeps the place of the guard after its walk. |
| 204 | `g_xs[g_guard] = g_walk_x;` | Puts `g_walk_x` into `g_xs[g_guard]`. `g_xs`: Column of each guard. `g_guard`: Number of the guard whose turn it is. `g_walk_x`: Column of the one that walks, 0 to 159. |
| 205 | `g_ys[g_guard] = g_walk_y;` | Puts `g_walk_y` into `g_ys[g_guard]`. `g_ys`: Row of each guard. `g_guard`: Number of the guard whose turn it is. `g_walk_y`: Row of the one that walks, 0 to 80. |
| 206 | `g_ways[g_guard] = g_walk_way;` | Puts `g_walk_way` into `g_ways[g_guard]`. `g_ways`: Where each guard goes. `g_guard`: Number of the guard whose turn it is. `g_walk_way`: Direction of the one that walks, such as GO_UP. |
| 207 | `}` | The end of the function `Save`. |
| 209 | `void GuardUpdate(void) {` | The function `GuardUpdate` begins here. Moves the guard that was shown. |
| 210 | `if (g_fear)` | Is `g_fear` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0. |
| 211 | `--g_fear;` | Takes 1 away from `g_fear`. `g_fear`: Frames in which the guards are afraid, or 0. |
| 212 | `Load();` | Calls the function `Load`: Gets the place of the guard for its walk. After that, the program goes on here. |
| 213 | `TakeAim();` | Calls the function `TakeAim`: Decides where the guard wants to go. After that, the program goes on here. |
| 214 | `Step();` | Calls the function `Step`: Moves the guard one step. After that, the program goes on here. |
| 215 | `Save();` | Calls the function `Save`: Keeps the place of the guard after its walk. After that, the program goes on here. |
| 216 | `}` | The end of the function `GuardUpdate`. |
| 218 | `void GuardScare(void) {` | The function `GuardScare` begins here. Makes the guards afraid for some seconds. |
| 219 | `g_fear = FEAR_TIME;` | Puts `FEAR_TIME` into `g_fear`. `g_fear`: Frames in which the guards are afraid, or 0. `FEAR_TIME` is `236`: Turns in which the guards are afraid. |
| 220 | `}` | The end of the function `GuardScare`. |
| 222 | `unsigned char GuardTouch(void) {` | The function `GuardTouch` begins here. Checks what happens when the runner touches the guard that was shown. It gives back: 1 if the runner is caught, else 0. |
| 223 | `if (!g_fear)` | Is `!g_fear` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 224 | `return 1;` | Leaves the function and gives back `1`. |
| 225 | `GoHome();` | Calls the function `GoHome`: Sends the guard whose turn it is to its start. After that, the program goes on here. |
| 226 | `ScoreAdd(GUARD_POINTS);` | Calls the function `ScoreAdd`: Adds points. It gets `GUARD_POINTS`. After that, the program goes on here. `GUARD_POINTS` is `0x50`: Points for a guard. |
| 227 | `SoundPlay(SOUND_GUARD);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_GUARD`. After that, the program goes on here. `SOUND_GUARD` is `2`: A guard has to go home. |
| 228 | `return 0;` | Leaves the function and gives back `0`. |
| 229 | `}` | The end of the function `GuardTouch`. |

#### File: [`guard.h`](0x002a_magic/guard.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef GUARD_H
#define GUARD_H

/** Number of guards. */
#define GUARD_COUNT 2

/** Frames in which the guards are afraid, or 0. */
extern unsigned char g_fear;

/**
 * @brief Puts both guards at their start.
 */
void GuardInit(void);

/**
 * @brief Shows one of the guards. They take turns.
 */
void GuardShow(void);

/**
 * @brief Moves the guard that was shown.
 */
void GuardUpdate(void);

/**
 * @brief Makes the guards afraid for some seconds.
 */
void GuardScare(void);

/**
 * @brief Checks what happens when the runner touches the guard
 *        that was shown. A guard that is afraid has to go home.
 * @return 1 if the runner is caught, else 0.
 */
unsigned char GuardTouch(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef GUARD_H` | Reads the rest of the file only if `GUARD_H` is not known yet. So nothing is read twice. |
| 8 | `#define GUARD_H` | Remembers that this file was read. From now on, `GUARD_H` is known. |
| 11 | `#define GUARD_COUNT 2` | From now on, `GUARD_COUNT` means `2`. Number of guards. It needs no memory. |
| 14 | `extern unsigned char g_fear;` | The variable `g_fear`: Frames in which the guards are afraid, or 0. It is made in another file. This line only says that it exists. |
| 19 | `void GuardInit(void);` | Says that there is a function `GuardInit`. Its code is in another file. Puts both guards at their start. |
| 24 | `void GuardShow(void);` | Says that there is a function `GuardShow`. Its code is in another file. Shows one of the guards. |
| 29 | `void GuardUpdate(void);` | Says that there is a function `GuardUpdate`. Its code is in another file. Moves the guard that was shown. |
| 34 | `void GuardScare(void);` | Says that there is a function `GuardScare`. Its code is in another file. Makes the guards afraid for some seconds. |
| 41 | `unsigned char GuardTouch(void);` | Says that there is a function `GuardTouch`. Its code is in another file. Checks what happens when the runner touches the guard that was shown. It gives back: 1 if the runner is caught, else 0. |
| 43 | `#endif` | The end of `#ifndef`. |

#### File: [`art.c`](0x002a_magic/art.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "art.h"

/** All pictures, eight lines each, the top line first. */
const unsigned char g_art[] = {
    0x3C, 0x34, 0x3C, 0x18, 0x7E, 0x18, 0x24, 0x42,
    0x3C, 0x34, 0x3C, 0x18, 0x3C, 0x18, 0x18, 0x18,
    0x00, 0x42, 0x24, 0x18, 0x3C, 0x34, 0x7E, 0x5A,
    0x00, 0x00, 0x00, 0x00, 0x18, 0x3C, 0x34, 0xFF,
    0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x7E, 0x66,
    0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x3C, 0x24,
    0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0xA5, 0x24,
    0x3C, 0x7E, 0xDB, 0xFF, 0xDB, 0xBD, 0x24, 0x66};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `const unsigned char g_art[] = {` | The table `g_art`: All pictures, eight lines each, the top line first. It never changes, so it lies in the ROM. |
| 11 | `0x3C, 0x34, 0x3C, 0x18, 0x7E, 0x18, 0x24, 0x42,` | This line has rows 0 to 7 of the runner. |
| 12 | `0x3C, 0x34, 0x3C, 0x18, 0x3C, 0x18, 0x18, 0x18,` | This line has rows 0 to 7 of the runner, second picture. |
| 13 | `0x00, 0x42, 0x24, 0x18, 0x3C, 0x34, 0x7E, 0x5A,` | This line has rows 0 to 7 of the caught runner. |
| 14 | `0x00, 0x00, 0x00, 0x00, 0x18, 0x3C, 0x34, 0xFF,` | This line has rows 0 to 7 of the caught runner, second picture. |
| 15 | `0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x7E, 0x66,` | This line has rows 0 to 7 of the guard. |
| 16 | `0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x3C, 0x24,` | This line has rows 0 to 7 of the guard, second picture. |
| 17 | `0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0xA5, 0x24,` | This line has rows 0 to 7 of the guard in fear. |
| 18 | `0x3C, 0x7E, 0xDB, 0xFF, 0xDB, 0xBD, 0x24, 0x66};` | This line has rows 0 to 7 of the guard in fear, second picture. |

#### File: [`art.h`](0x002a_magic/art.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ART_H
#define ART_H

/** The runner. The second picture follows. */
#define ART_RUNNER 0
/** The runner is caught. The second picture follows. */
#define ART_CAUGHT 16
/** A guard. The second picture follows. */
#define ART_GUARD 32
/** A guard that is afraid. The second picture follows. */
#define ART_AFRAID 48

/** All pictures, eight lines each. */
extern const unsigned char g_art[];

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ART_H` | Reads the rest of the file only if `ART_H` is not known yet. So nothing is read twice. |
| 8 | `#define ART_H` | Remembers that this file was read. From now on, `ART_H` is known. |
| 11 | `#define ART_RUNNER 0` | From now on, `ART_RUNNER` means `0`. The runner. It needs no memory. |
| 13 | `#define ART_CAUGHT 16` | From now on, `ART_CAUGHT` means `16`. The runner is caught. It needs no memory. |
| 15 | `#define ART_GUARD 32` | From now on, `ART_GUARD` means `32`. A guard. It needs no memory. |
| 17 | `#define ART_AFRAID 48` | From now on, `ART_AFRAID` means `48`. A guard that is afraid. It needs no memory. |
| 20 | `extern const unsigned char g_art[];` | The table `g_art`: All pictures, eight lines each. It is made in another file. This line only says that it exists. |
| 22 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x002a_magic/banner.h)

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

#### File: [`banner.s`](0x002a_magic/banner.s)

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

#### File: [`coin.h`](0x002a_magic/coin.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef COIN_H
#define COIN_H

/** Coins that are left in this level. The last one is the diamond. */
extern unsigned char g_coins;

/**
 * @brief Gets the coins of a new level ready.
 */
void CoinInit(void);

/**
 * @brief Looks for a place for the next coin, if there is none.
 */
void CoinUpdate(void);

/**
 * @brief Shows the coin. A magic coin and the diamond blink.
 */
void CoinShow(void);

/**
 * @brief Gives the coin to the runner.
 */
void CoinTake(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef COIN_H` | Reads the rest of the file only if `COIN_H` is not known yet. So nothing is read twice. |
| 8 | `#define COIN_H` | Remembers that this file was read. From now on, `COIN_H` is known. |
| 11 | `extern unsigned char g_coins;` | The variable `g_coins`: Coins that are left in this level. It is made in another file. This line only says that it exists. |
| 16 | `void CoinInit(void);` | Says that there is a function `CoinInit`. Its code is in another file. Gets the coins of a new level ready. |
| 21 | `void CoinUpdate(void);` | Says that there is a function `CoinUpdate`. Its code is in another file. Looks for a place for the next coin, if there is none. |
| 26 | `void CoinShow(void);` | Says that there is a function `CoinShow`. Its code is in another file. Shows the coin. |
| 31 | `void CoinTake(void);` | Says that there is a function `CoinTake`. Its code is in another file. Gives the coin to the runner. |
| 33 | `#endif` | The end of `#ifndef`. |

#### File: [`decimal.h`](0x002a_magic/decimal.h)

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

#### File: [`decimal.s`](0x002a_magic/decimal.s)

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

#### File: [`font.s`](0x002a_magic/font.s)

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
  .byte     $66, $24, $5A, $3C, $18, $7E, $3C, $3C              ; runner
  .byte     $18, $3C, $3C, $66, $66, $66, $66, $66              ; V
  .byte     $66, $66, $66, $7E, $66, $66, $3C, $18              ; A
  .byte     $3C, $66, $66, $66, $66, $66, $66, $66              ; U
  .byte     $7E, $60, $60, $60, $60, $60, $60, $60              ; L
  .byte     $18, $18, $18, $18, $18, $18, $18, $7E              ; T
  .byte     $3C, $66, $60, $60, $60, $60, $66, $3C              ; C
  .byte     $66, $66, $66, $66, $7E, $66, $66, $66              ; H
  .byte     $3C, $66, $06, $06, $3C, $60, $66, $3C              ; S
  .byte     $7E, $60, $60, $60, $7C, $60, $60, $7E              ; E
  .byte     $60, $60, $60, $60, $7C, $60, $60, $7E              ; F
  .byte     $3C, $18, $18, $18, $18, $18, $18, $3C              ; I
  .byte     $66, $66, $6C, $78, $7C, $66, $66, $7C              ; R
  .byte     $3C, $66, $66, $6E, $60, $60, $66, $3C              ; G
  .byte     $63, $63, $63, $63, $6B, $7F, $77, $63              ; M
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; O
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
| 36 | `.byte $66, $24, $5A, $3C, $18, $7E, $3C, $3C` | These numbers go straight into the ROM: `$66, $24, $5A, $3C, $18, $7E, $3C, $3C`. This is the picture of the sign: runner. The bottom row comes first. |
| 37 | `.byte $18, $3C, $3C, $66, $66, $66, $66, $66` | These numbers go straight into the ROM: `$18, $3C, $3C, $66, $66, $66, $66, $66`. This is the picture of the sign: V. The bottom row comes first. |
| 38 | `.byte $66, $66, $66, $7E, $66, $66, $3C, $18` | These numbers go straight into the ROM: `$66, $66, $66, $7E, $66, $66, $3C, $18`. This is the picture of the sign: A. The bottom row comes first. |
| 39 | `.byte $3C, $66, $66, $66, $66, $66, $66, $66` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $66`. This is the picture of the sign: U. The bottom row comes first. |
| 40 | `.byte $7E, $60, $60, $60, $60, $60, $60, $60` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $60, $60, $60, $60`. This is the picture of the sign: L. The bottom row comes first. |
| 41 | `.byte $18, $18, $18, $18, $18, $18, $18, $7E` | These numbers go straight into the ROM: `$18, $18, $18, $18, $18, $18, $18, $7E`. This is the picture of the sign: T. The bottom row comes first. |
| 42 | `.byte $3C, $66, $60, $60, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $60, $60, $60, $60, $66, $3C`. This is the picture of the sign: C. The bottom row comes first. |
| 43 | `.byte $66, $66, $66, $66, $7E, $66, $66, $66` | These numbers go straight into the ROM: `$66, $66, $66, $66, $7E, $66, $66, $66`. This is the picture of the sign: H. The bottom row comes first. |
| 44 | `.byte $3C, $66, $06, $06, $3C, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $3C, $60, $66, $3C`. This is the picture of the sign: S. The bottom row comes first. |
| 45 | `.byte $7E, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: E. The bottom row comes first. |
| 46 | `.byte $60, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$60, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: F. The bottom row comes first. |
| 47 | `.byte $3C, $18, $18, $18, $18, $18, $18, $3C` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $18, $3C`. This is the picture of the sign: I. The bottom row comes first. |
| 48 | `.byte $66, $66, $6C, $78, $7C, $66, $66, $7C` | These numbers go straight into the ROM: `$66, $66, $6C, $78, $7C, $66, $66, $7C`. This is the picture of the sign: R. The bottom row comes first. |
| 49 | `.byte $3C, $66, $66, $6E, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $6E, $60, $60, $66, $3C`. This is the picture of the sign: G. The bottom row comes first. |
| 50 | `.byte $63, $63, $63, $63, $6B, $7F, $77, $63` | These numbers go straight into the ROM: `$63, $63, $63, $63, $6B, $7F, $77, $63`. This is the picture of the sign: M. The bottom row comes first. |
| 51 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: O. The bottom row comes first. |
| 52 | `.assert <_g_font = 0, lderror, "font is not on a page"` | Stops the build if the table does not begin on a page. Else the text would be drawn too slowly. |

#### File: [`frame.c`](0x002a_magic/frame.c)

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
#define VBLANK_TICKS 38
/** Timer ticks for the overscan, below the picture. */
#define OVERSCAN_TICKS 39
/** Timer ticks for a picture that only has text. */
#define PICTURE_TICKS 226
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
| 19 | `#define VBLANK_TICKS 38` | From now on, `VBLANK_TICKS` means `38`. Timer ticks until the picture starts. It needs no memory. |
| 21 | `#define OVERSCAN_TICKS 39` | From now on, `OVERSCAN_TICKS` means `39`. Timer ticks for the overscan, below the picture. It needs no memory. |
| 23 | `#define PICTURE_TICKS 226` | From now on, `PICTURE_TICKS` means `226`. Timer ticks for a picture that only has text. It needs no memory. |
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
| 45 | `RIOT.tim64t = VBLANK_TICKS;` | Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `38`: Timer ticks until the picture starts. |
| 46 | `}` | The end of the function `FrameBegin`. |
| 48 | `void FrameWaitVisible(void) {` | The function `FrameWaitVisible` begins here. Waits for the last line of vertical blank. |
| 49 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 50 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 51 | `}` | The end of the function `FrameWaitVisible`. |
| 53 | `void FrameBeginPicture(void) {` | The function `FrameBeginPicture` begins here. Starts the time of the picture. |
| 54 | `RIOT.tim64t = PICTURE_TICKS;` | Puts `PICTURE_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `PICTURE_TICKS` is `226`: Timer ticks for a picture that only has text. |
| 55 | `TIA.vblank = 0;` | Puts `0` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. |
| 56 | `}` | The end of the function `FrameBeginPicture`. |
| 58 | `void FrameEndPicture(void) {` | The function `FrameEndPicture` begins here. Waits for the end of the picture, and blanks the screen. |
| 59 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 60 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 61 | `TIA.vblank = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. |
| 62 | `}` | The end of the function `FrameEndPicture`. |
| 64 | `void FrameBeginOverscan(void) {` | The function `FrameBeginOverscan` begins here. Starts the overscan timer after the picture. |
| 66 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. The comment above it says why: The timer always starts at the beginning of a line. |
| 67 | `RIOT.tim64t = OVERSCAN_TICKS;` | Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `39`: Timer ticks for the overscan, below the picture. |
| 68 | `}` | The end of the function `FrameBeginOverscan`. |
| 70 | `void FrameWaitEnd(void) {` | The function `FrameWaitEnd` begins here. Waits for the last line of overscan. |
| 71 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 72 | `}` | The end of the function `FrameWaitEnd`. |

#### File: [`frame.h`](0x002a_magic/frame.h)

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

#### File: [`kernel.h`](0x002a_magic/kernel.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows of the maze. Each row is two scanlines. */
#define KERNEL_ROWS 88
/** Row that hides the coin. */
#define ROW_HIDDEN 200

/** First line of the maze in the tables. */
extern unsigned char g_maze_first;
/** Left edge of the runner, 0 to 159. */
extern unsigned char g_runner_x;
/** Top row of the runner, 1 to 80. */
extern unsigned char g_runner_y;
/** First line of the picture of the runner in g_art. */
extern unsigned char g_runner_art;
/** 0, or 8 to mirror the runner. */
extern unsigned char g_runner_side;
/** Left edge of the guard on screen. */
extern unsigned char g_guard_x;
/** Top row of the guard on screen. */
extern unsigned char g_guard_y;
/** First line of the picture of the guard in g_art. */
extern unsigned char g_guard_art;
/** Color of the guard on screen. */
extern unsigned char g_guard_color;
/** Column of the coin. */
extern unsigned char g_coin_x;
/** Top row of the coin, or ROW_HIDDEN. */
extern unsigned char g_coin_y;
/** Width of the coin, a value for NUSIZ0. */
extern unsigned char g_coin_size;

/**
 * @brief Moves the text and the coin into place.
 */
void KernelPlace(void);

/**
 * @brief Draws the text and the whole maze. Must follow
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
| 11 | `#define KERNEL_ROWS 88` | From now on, `KERNEL_ROWS` means `88`. Rows of the maze. It needs no memory. |
| 13 | `#define ROW_HIDDEN 200` | From now on, `ROW_HIDDEN` means `200`. Row that hides the coin. It needs no memory. |
| 16 | `extern unsigned char g_maze_first;` | The variable `g_maze_first`: First line of the maze in the tables. It is made in another file. This line only says that it exists. |
| 18 | `extern unsigned char g_runner_x;` | The variable `g_runner_x`: Left edge of the runner, 0 to 159. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_runner_y;` | The variable `g_runner_y`: Top row of the runner, 1 to 80. It is made in another file. This line only says that it exists. |
| 22 | `extern unsigned char g_runner_art;` | The variable `g_runner_art`: First line of the picture of the runner in g_art. It is made in another file. This line only says that it exists. |
| 24 | `extern unsigned char g_runner_side;` | The variable `g_runner_side`: 0, or 8 to mirror the runner. It is made in another file. This line only says that it exists. |
| 26 | `extern unsigned char g_guard_x;` | The variable `g_guard_x`: Left edge of the guard on screen. It is made in another file. This line only says that it exists. |
| 28 | `extern unsigned char g_guard_y;` | The variable `g_guard_y`: Top row of the guard on screen. It is made in another file. This line only says that it exists. |
| 30 | `extern unsigned char g_guard_art;` | The variable `g_guard_art`: First line of the picture of the guard in g_art. It is made in another file. This line only says that it exists. |
| 32 | `extern unsigned char g_guard_color;` | The variable `g_guard_color`: Color of the guard on screen. It is made in another file. This line only says that it exists. |
| 34 | `extern unsigned char g_coin_x;` | The variable `g_coin_x`: Column of the coin. It is made in another file. This line only says that it exists. |
| 36 | `extern unsigned char g_coin_y;` | The variable `g_coin_y`: Top row of the coin, or ROW_HIDDEN. It is made in another file. This line only says that it exists. |
| 38 | `extern unsigned char g_coin_size;` | The variable `g_coin_size`: Width of the coin, a value for NUSIZ0. It is made in another file. This line only says that it exists. |
| 43 | `void KernelPlace(void);` | Says that there is a function `KernelPlace`. Its code is in another file. Moves the text and the coin into place. |
| 49 | `void KernelDraw(void);` | Says that there is a function `KernelDraw`. Its code is in another file. Draws the text and the whole maze. |
| 51 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.s`](0x002a_magic/kernel.s)

```nasm
;
; FILE: kernel.s
;
; DESCRIPTION:
; Vault Chase Kernel Functions. Draws the text, and below it the maze, one
; line after the other while the beam moves. A scanline is 76 cycles long.
; Comments give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _g_maze_pf0                                         ; maze, columns 0 to 3
  .import   _g_maze_pf1                                         ; maze, columns 4 to 11
  .import   _g_maze_pf2                                         ; maze, columns 12 to 19
  .import   _BannerPlace                                        ; places the text
  .import   _BannerDraw                                         ; draws the text
  .export   _g_maze_first: abs                                  ; first line of the maze in the tables
  .export   _g_runner_x: abs                                    ; left edge of the runner
  .export   _g_runner_y: abs                                    ; top row of the runner
  .export   _g_runner_art: abs                                  ; first picture line of the runner
  .export   _g_runner_side: abs                                 ; 0, or 8 to mirror the runner
  .export   _g_guard_x: abs                                     ; left edge of the guard
  .export   _g_guard_y: abs                                     ; top row of the guard
  .export   _g_guard_art: abs                                   ; first picture line of the guard
  .export   _g_guard_color: abs                                 ; color of the guard
  .export   _g_coin_x: abs                                      ; column of the coin
  .export   _g_coin_y: abs                                      ; top row of the coin
  .export   _g_coin_size: abs                                   ; width of the coin
  .export   PlaceSprite                                         ; places one object
  .export   _KernelPlace                                        ; places the text and the coin
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 88                              ; rows on the screen, as in kernel.h
SPRITE_ROWS                   = 8                               ; rows of a sprite
COIN_ROWS                     = 3                               ; rows of a coin
COIN_ON                       = 2                               ; value that shows the coin
DELAY_ON                      = 1                               ; value that lets a sprite wait
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_RUNNER                  = $1E                             ; color of the runner and of the coin

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_maze_first:
  .res      1                                                   ; first line of the maze in the tables
_g_runner_x:
  .res      1                                                   ; left edge of the runner
_g_runner_y:
  .res      1                                                   ; top row of the runner
_g_runner_art:
  .res      1                                                   ; first picture line of the runner
_g_runner_side:
  .res      1                                                   ; 0, or 8 to mirror the runner
_g_guard_x:
  .res      1                                                   ; left edge of the guard
_g_guard_y:
  .res      1                                                   ; top row of the guard
_g_guard_art:
  .res      1                                                   ; first picture line of the guard
_g_guard_color:
  .res      1                                                   ; color of the guard
_g_coin_x:
  .res      1                                                   ; column of the coin
_g_coin_y:
  .res      1                                                   ; top row of the coin
_g_coin_size:
  .res      1                                                   ; width of the coin
KERNEL_LINE:
  .res      1                                                   ; keeps the line of the maze

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Places a sprite, always in one scanline.
;
; @details The fine move is kept in A, and must be stored right after this.
;
; @param   a     left edge in pixels
; @param   resp  register for the rough position
; @retval  None
;
  .macro    PlaceFast resp                                      ; begin of the macro
  .local    PlaceFast_Divide                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_LINE                                         ; use up 3 cycles (cycle 3)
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
  sta       a:resp                                              ; set rough position (cycle 73 at most)
  sta       WSYNC                                               ; wait for next scanline
  .endmacro                                                     ; end of the macro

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
  bit       KERNEL_LINE                                         ; use up 3 cycles (cycle 3)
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
; @brief   Moves the text and the coin into place.
;
; @param   None
; @retval  None
;
_KernelPlace:
  sta       HMCLR                                               ; clear all fine moves
  lda       _g_coin_x                                           ; load column of the coin
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  jmp       _BannerPlace                                        ; jump to function

;
; @brief   Draws the text and the whole maze.
;
; @details Each row is two scanlines. The first one shows both sprites and the
;          walls, all of it left of the beam, and works out the coin. The
;          second one shows the coin and works out both sprites.
;
;          A holds the picture of the runner from one row to the next. The
;          picture of the guard waits inside GRP1, because VDELP1 delays it
;          until GRP0 is written.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear moves, or the coin would move twice
  lda       #COLOR_RUNNER                                       ; load color of the runner
  sta       COLUP0                                              ; store color of the first sprite
  lda       _g_runner_side                                      ; load side of the runner
  sta       REFP0                                               ; store mirror of the first sprite
  lda       _g_guard_color                                      ; load color of the guard
  sta       COLUP1                                              ; store color of the second sprite
  lda       _g_coin_size                                        ; load width of the coin
  sta       NUSIZ0                                              ; store size of the first sprite
  lda       _g_runner_x                                         ; load left edge of the runner
  PlaceFast RESP0                                               ; place the first sprite
  sta       HMP0                                                ; store fine move
  lda       _g_guard_x                                          ; load left edge of the guard
  PlaceFast RESP1                                               ; place the second sprite
  sta       HMP1                                                ; store fine move
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  lda       #DELAY_ON                                           ; load delay on value
  sta       VDELP1                                              ; store delay of the second sprite
  ldy       _g_maze_first                                       ; load first line of the maze in the tables
  ldx       #0                                                  ; load first row
  txa                                                           ; clear picture of the first sprite
  sta       CXCLR                                               ; clear touches, forget what has touched
KernelDraw_Row:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  lda       _g_maze_pf0,y                                       ; load maze columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 10, before 22)
  lda       _g_maze_pf1,y                                       ; load maze columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 17, before 28)
  lda       _g_maze_pf2,y                                       ; load maze columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 24, before 38)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  and       #7                                                  ; test for a new line, every 8 rows
  bne       KernelDraw_Same_Line                                ; branch if on the same line
  iny                                                           ; increment line of the maze
KernelDraw_Same_Line:
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_coin_y                                           ; subtract top row of the coin
  cmp       #COIN_ROWS                                          ; compare with rows of a coin
  lda       #0                                                  ; load coin off value
  bcs       KernelDraw_Keep_Coin                                ; branch if above or below
  lda       #COIN_ON                                            ; load coin on value
KernelDraw_Keep_Coin:
  sta       WSYNC                                               ; wait for next scanline (cycle 53)
  sta       ENAM0                                               ; store first shot
  sty       KERNEL_LINE                                         ; keep line of the maze
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_guard_y                                          ; subtract top row of the guard
  cmp       #SPRITE_ROWS                                        ; compare with sprite height
  bcs       KernelDraw_No_Guard                                 ; branch if above or below
  adc       _g_guard_art                                        ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
KernelDraw_Show_Guard:
  sta       GRP1                                                ; store second sprite
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_runner_y                                         ; subtract top row of the runner
  cmp       #SPRITE_ROWS                                        ; compare with sprite height
  bcs       KernelDraw_No_Runner                                ; branch if above or below
  adc       _g_runner_art                                       ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
KernelDraw_Keep_Runner:
  ldy       KERNEL_LINE                                         ; load line of the maze
  cpx       #KERNEL_ROWS                                        ; compare with number of rows
  bne       KernelDraw_Row                                      ; branch if not the last row (cycle 60)
  beq       KernelDraw_Done                                     ; branch always
KernelDraw_No_Guard:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Show_Guard                               ; branch always
KernelDraw_No_Runner:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Keep_Runner                              ; branch always
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load empty walls
  sta       PF0                                                 ; store walls
  sta       PF1                                                 ; store walls
  sta       PF2                                                 ; store walls
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load empty picture
  sta       GRP1                                                ; store second sprite
  sta       GRP0                                                ; store first sprite
  sta       ENAM0                                               ; store first shot
  sta       VDELP1                                              ; store delay of the second sprite
  sta       REFP0                                               ; store 0, or the text would be mirrored
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import _g_art` | Uses names that are made in other files: `g_art`. The compiler puts `_` in front of every name of C. `g_art`: All pictures, eight lines each. |
| 17 | `.import _g_maze_pf0` | Uses names that are made in other files: `g_maze_pf0`. The compiler puts `_` in front of every name of C. `g_maze_pf0`: Walls of the maze. |
| 18 | `.import _g_maze_pf1` | Uses names that are made in other files: `g_maze_pf1`. The compiler puts `_` in front of every name of C. `g_maze_pf1`: Walls of the maze. |
| 19 | `.import _g_maze_pf2` | Uses names that are made in other files: `g_maze_pf2`. The compiler puts `_` in front of every name of C. `g_maze_pf2`: Walls of the maze. |
| 20 | `.import _BannerPlace` | Uses names that are made in other files: `BannerPlace`. The compiler puts `_` in front of every name of C. `BannerPlace`: Places the two sprites that make the text. |
| 21 | `.import _BannerDraw` | Uses names that are made in other files: `BannerDraw`. The compiler puts `_` in front of every name of C. `BannerDraw`: Draws the text, 8 scanlines high. |
| 22 | `.export _g_maze_first: abs` | Lets the other files use: `g_maze_first`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_maze_first`: First line of the maze in the tables. |
| 23 | `.export _g_runner_x: abs` | Lets the other files use: `g_runner_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_x`: Left edge of the runner. |
| 24 | `.export _g_runner_y: abs` | Lets the other files use: `g_runner_y`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_y`: Top row of the runner. |
| 25 | `.export _g_runner_art: abs` | Lets the other files use: `g_runner_art`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_art`: First picture line of the runner. |
| 26 | `.export _g_runner_side: abs` | Lets the other files use: `g_runner_side`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_side`: 0, or 8 to mirror the runner. |
| 27 | `.export _g_guard_x: abs` | Lets the other files use: `g_guard_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_guard_x`: Left edge of the guard. |
| 28 | `.export _g_guard_y: abs` | Lets the other files use: `g_guard_y`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_guard_y`: Top row of the guard. |
| 29 | `.export _g_guard_art: abs` | Lets the other files use: `g_guard_art`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_guard_art`: First picture line of the guard. |
| 30 | `.export _g_guard_color: abs` | Lets the other files use: `g_guard_color`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_guard_color`: Color of the guard. |
| 31 | `.export _g_coin_x: abs` | Lets the other files use: `g_coin_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_coin_x`: Column of the coin. |
| 32 | `.export _g_coin_y: abs` | Lets the other files use: `g_coin_y`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_coin_y`: Top row of the coin. |
| 33 | `.export _g_coin_size: abs` | Lets the other files use: `g_coin_size`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_coin_size`: Width of the coin. |
| 34 | `.export PlaceSprite` | Lets the other files use: `PlaceSprite`. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 35 | `.export _KernelPlace` | Lets the other files use: `KernelPlace`. The compiler puts `_` in front of every name of C. `KernelPlace`: Moves the text and the coin into place. |
| 36 | `.export _KernelDraw` | Lets the other files use: `KernelDraw`. The compiler puts `_` in front of every name of C. `KernelDraw`: Draws the text and the whole maze. |
| 41 | `KERNEL_ROWS = 88` | From now on, `KERNEL_ROWS` means `88`. Rows on the screen, as in kernel.h. It needs no memory. |
| 42 | `SPRITE_ROWS = 8` | From now on, `SPRITE_ROWS` means `8`. Rows of a sprite. It needs no memory. |
| 43 | `COIN_ROWS = 3` | From now on, `COIN_ROWS` means `3`. Rows of a coin. It needs no memory. |
| 44 | `COIN_ON = 2` | From now on, `COIN_ON` means `2`. Value that shows the coin. It needs no memory. |
| 45 | `DELAY_ON = 1` | From now on, `DELAY_ON` means `1`. Value that lets a sprite wait. It needs no memory. |
| 46 | `BLANK_ON = 2` | From now on, `BLANK_ON` means `2`. Value that blanks the screen. It needs no memory. |
| 47 | `COLOR_RUNNER = $1E` | From now on, `COLOR_RUNNER` means `$1E`. Color of the runner and of the coin. It needs no memory. |
| 53 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 54 | `_g_maze_first:` | `g_maze_first` is the name of this place in the memory. First line of the maze in the tables. |
| 55 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 56 | `_g_runner_x:` | `g_runner_x` is the name of this place in the memory. Left edge of the runner. |
| 57 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 58 | `_g_runner_y:` | `g_runner_y` is the name of this place in the memory. Top row of the runner. |
| 59 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 60 | `_g_runner_art:` | `g_runner_art` is the name of this place in the memory. First picture line of the runner. |
| 61 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 62 | `_g_runner_side:` | `g_runner_side` is the name of this place in the memory. 0, or 8 to mirror the runner. |
| 63 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 64 | `_g_guard_x:` | `g_guard_x` is the name of this place in the memory. Left edge of the guard. |
| 65 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 66 | `_g_guard_y:` | `g_guard_y` is the name of this place in the memory. Top row of the guard. |
| 67 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 68 | `_g_guard_art:` | `g_guard_art` is the name of this place in the memory. First picture line of the guard. |
| 69 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 70 | `_g_guard_color:` | `g_guard_color` is the name of this place in the memory. Color of the guard. |
| 71 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 72 | `_g_coin_x:` | `g_coin_x` is the name of this place in the memory. Column of the coin. |
| 73 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 74 | `_g_coin_y:` | `g_coin_y` is the name of this place in the memory. Top row of the coin. |
| 75 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 76 | `_g_coin_size:` | `g_coin_size` is the name of this place in the memory. Width of the coin. |
| 77 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 78 | `KERNEL_LINE:` | `KERNEL_LINE` is the name of this place in the memory. Keeps the line of the maze. |
| 79 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 86 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 97 | `.macro PlaceFast resp` | A macro with the name `PlaceFast` begins here. Places a sprite, always in one scanline. It gets: `resp`. |
| 98 | `.local PlaceFast_Divide` | Makes the names `PlaceFast_Divide` new each time the macro is used. Else they would be there twice. |
| 99 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 100 | `bit KERNEL_LINE` | Reads `KERNEL_LINE`, but does nothing with it. `KERNEL_LINE`: Keeps the line of the maze. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 101 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 102 | `PlaceFast_Divide:` | `PlaceFast_Divide` is a name for this place. The program jumps here from line 104. |
| 103 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 104 | `bcs PlaceFast_Divide` | If the carry is 1, the program jumps to `PlaceFast_Divide`. That is line 102. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 105 | `.assert >PlaceFast_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 106 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 107 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 108 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 109 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 110 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 111 | `sta a:resp` | Stores A in `resp`. A keeps its number. It is done at cycle 73 of the scanline. `a:` makes the instruction one byte longer, so it takes 4 cycles, as many as in `PlaceSprite`. Then both place a sprite in the same way. |
| 112 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 113 | `.endmacro` | The end of the macro. |
| 125 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 126 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 127 | `bit KERNEL_LINE` | Reads `KERNEL_LINE`, but does nothing with it. `KERNEL_LINE`: Keeps the line of the maze. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 128 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 129 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 131. |
| 130 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 131 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 129. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 132 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 133 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 134 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 135 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 136 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 137 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 138 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 139 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 140 | `rts` | Goes back to the place that has called this function. |
| 148 | `_KernelPlace:` | The function `KernelPlace` begins here. Moves the text and the coin into place. |
| 149 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. Old fine moves would be done again with the next `HMOVE`. |
| 150 | `lda _g_coin_x` | Loads `g_coin_x` into A. `g_coin_x`: Column of the coin. |
| 151 | `ldx #2` | Loads the number `2` into X. |
| 152 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 153 | `jmp _BannerPlace` | The program jumps to `BannerPlace`, always. It is in another file. `BannerPlace`: Places the two sprites that make the text. Its `rts` goes back for this function, too. |
| 169 | `_KernelDraw:` | The function `KernelDraw` begins here. Draws the text and the whole maze. |
| 170 | `lda #0` | Loads the number `0` into A. |
| 171 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 172 | `jsr _BannerDraw` | Calls `BannerDraw`. After that, the program goes on in the next line. `BannerDraw`: Draws the text, 8 scanlines high. |
| 173 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. In short: or the coin would move twice. Old fine moves would be done again with the next `HMOVE`. |
| 174 | `lda #COLOR_RUNNER` | Loads the number `COLOR_RUNNER` into A. `COLOR_RUNNER`: Color of the runner and of the coin. |
| 175 | `sta COLUP0` | Stores A in `COLUP0`. A keeps its number. `COLUP0` belongs to the TIA: it is the color of the first sprite and its shot. |
| 176 | `lda _g_runner_side` | Loads `g_runner_side` into A. `g_runner_side`: 0, or 8 to mirror the runner. |
| 177 | `sta REFP0` | Stores A in `REFP0`. A keeps its number. `REFP0` belongs to the TIA: it mirrors the first sprite (8) or not (0). |
| 178 | `lda _g_guard_color` | Loads `g_guard_color` into A. `g_guard_color`: Color of the guard. |
| 179 | `sta COLUP1` | Stores A in `COLUP1`. A keeps its number. `COLUP1` belongs to the TIA: it is the color of the second sprite. |
| 180 | `lda _g_coin_size` | Loads `g_coin_size` into A. `g_coin_size`: Width of the coin. |
| 181 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 182 | `lda _g_runner_x` | Loads `g_runner_x` into A. `g_runner_x`: Left edge of the runner. |
| 183 | `PlaceFast RESP0` | Puts all lines of the macro `PlaceFast` here, as if they stood in this place. It gets `RESP0`. Places a sprite, always in one scanline. |
| 184 | `sta HMP0` | Stores A in `HMP0`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 185 | `lda _g_guard_x` | Loads `g_guard_x` into A. `g_guard_x`: Left edge of the guard. |
| 186 | `PlaceFast RESP1` | Puts all lines of the macro `PlaceFast` here, as if they stood in this place. It gets `RESP1`. Places a sprite, always in one scanline. |
| 187 | `sta HMP1` | Stores A in `HMP1`. A keeps its number. `HMP1` belongs to the TIA: it holds the fine move of the second sprite, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 188 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 189 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 190 | `lda #DELAY_ON` | Loads the number `DELAY_ON` into A. `DELAY_ON`: Value that lets a sprite wait. |
| 191 | `sta VDELP1` | Stores A in `VDELP1`. A keeps its number. `VDELP1` belongs to the TIA: with 1, a new picture for the second sprite waits until the first one gets its own. |
| 192 | `ldy _g_maze_first` | Loads `g_maze_first` into Y. `g_maze_first`: First line of the maze in the tables. |
| 193 | `ldx #0` | Loads the number `0` into X. |
| 194 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 195 | `sta CXCLR` | Stores A in `CXCLR`. A keeps its number. `CXCLR` belongs to the TIA: it forgets everything that has touched. In short: forget what has touched. From now on, new touches are counted. |
| 196 | `KernelDraw_Row:` | `KernelDraw_Row` is a name for this place. The program jumps here from line 243. |
| 197 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 198 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 3 of the scanline. In short: show both sprites. |
| 199 | `lda _g_maze_pf0,y` | Loads entry number Y of the table `g_maze_pf0` into A. `g_maze_pf0`: Walls of the maze. |
| 200 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. It is done at cycle 10 of the scanline, and it must be done before cycle 22. |
| 201 | `lda _g_maze_pf1,y` | Loads entry number Y of the table `g_maze_pf1` into A. `g_maze_pf1`: Walls of the maze. |
| 202 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. It is done at cycle 17 of the scanline, and it must be done before cycle 28. |
| 203 | `lda _g_maze_pf2,y` | Loads entry number Y of the table `g_maze_pf2` into A. `g_maze_pf2`: Walls of the maze. |
| 204 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. It is done at cycle 24 of the scanline, and it must be done before cycle 38. |
| 205 | `inx` | Adds 1 to X. |
| 206 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 207 | `and #7` | Keeps only those bits of A that are 1 in the number `7`. All others become 0. In short: test for a new line, every 8 rows. |
| 208 | `bne KernelDraw_Same_Line` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Same_Line`. That is line 210. If not, it goes on below. |
| 209 | `iny` | Adds 1 to Y. |
| 210 | `KernelDraw_Same_Line:` | `KernelDraw_Same_Line` is a name for this place. The program jumps here from line 208. |
| 211 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 212 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 213 | `sbc _g_coin_y` | Subtracts `g_coin_y` from A. The carry becomes 0 if the result is below 0. `g_coin_y`: Top row of the coin. |
| 214 | `cmp #COIN_ROWS` | Compares A with the number `COIN_ROWS`. A does not change. The carry becomes 1 if A is at least as big. `COIN_ROWS`: Rows of a coin. |
| 215 | `lda #0` | Loads the number `0` into A. |
| 216 | `bcs KernelDraw_Keep_Coin` | If the carry is 1, the program jumps to `KernelDraw_Keep_Coin`. That is line 218. If not, it goes on below. |
| 217 | `lda #COIN_ON` | Loads the number `COIN_ON` into A. `COIN_ON`: Value that shows the coin. |
| 218 | `KernelDraw_Keep_Coin:` | `KernelDraw_Keep_Coin` is a name for this place. The program jumps here from line 216. |
| 219 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. It is done at cycle 53 of the scanline. |
| 220 | `sta ENAM0` | Stores A in `ENAM0`. A keeps its number. `ENAM0` belongs to the TIA: it shows (2) or hides (0) the first shot. |
| 221 | `sty KERNEL_LINE` | Stores Y in `KERNEL_LINE`. Y keeps its number. `KERNEL_LINE`: Keeps the line of the maze. |
| 222 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 223 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 224 | `sbc _g_guard_y` | Subtracts `g_guard_y` from A. The carry becomes 0 if the result is below 0. `g_guard_y`: Top row of the guard. |
| 225 | `cmp #SPRITE_ROWS` | Compares A with the number `SPRITE_ROWS`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_ROWS`: Rows of a sprite. |
| 226 | `bcs KernelDraw_No_Guard` | If the carry is 1, the program jumps to `KernelDraw_No_Guard`. That is line 245. If not, it goes on below. |
| 227 | `adc _g_guard_art` | Adds `g_guard_art` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_guard_art`: First picture line of the guard. In short: the carry is 0 here. |
| 228 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 229 | `lda _g_art,y` | Loads entry number Y of the table `g_art` into A. `g_art`: All pictures, eight lines each. |
| 230 | `KernelDraw_Show_Guard:` | `KernelDraw_Show_Guard` is a name for this place. The program jumps here from line 247. |
| 231 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 232 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 233 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 234 | `sbc _g_runner_y` | Subtracts `g_runner_y` from A. The carry becomes 0 if the result is below 0. `g_runner_y`: Top row of the runner. |
| 235 | `cmp #SPRITE_ROWS` | Compares A with the number `SPRITE_ROWS`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_ROWS`: Rows of a sprite. |
| 236 | `bcs KernelDraw_No_Runner` | If the carry is 1, the program jumps to `KernelDraw_No_Runner`. That is line 248. If not, it goes on below. |
| 237 | `adc _g_runner_art` | Adds `g_runner_art` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_runner_art`: First picture line of the runner. In short: the carry is 0 here. |
| 238 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 239 | `lda _g_art,y` | Loads entry number Y of the table `g_art` into A. `g_art`: All pictures, eight lines each. |
| 240 | `KernelDraw_Keep_Runner:` | `KernelDraw_Keep_Runner` is a name for this place. The program jumps here from line 250. |
| 241 | `ldy KERNEL_LINE` | Loads `KERNEL_LINE` into Y. `KERNEL_LINE`: Keeps the line of the maze. |
| 242 | `cpx #KERNEL_ROWS` | Compares X with the number `KERNEL_ROWS`. X does not change. The chip remembers whether both are the same. `KERNEL_ROWS`: Rows on the screen, as in kernel.h. |
| 243 | `bne KernelDraw_Row` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Row`. That is line 196. If not, it goes on below. It is done at cycle 60 of the scanline. |
| 244 | `beq KernelDraw_Done` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Done`. That is line 251. If not, it goes on below. |
| 245 | `KernelDraw_No_Guard:` | `KernelDraw_No_Guard` is a name for this place. The program jumps here from line 226. |
| 246 | `lda #0` | Loads the number `0` into A. |
| 247 | `beq KernelDraw_Show_Guard` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Show_Guard`. That is line 230. If not, it goes on below. |
| 248 | `KernelDraw_No_Runner:` | `KernelDraw_No_Runner` is a name for this place. The program jumps here from line 236. |
| 249 | `lda #0` | Loads the number `0` into A. |
| 250 | `beq KernelDraw_Keep_Runner` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Keep_Runner`. That is line 240. If not, it goes on below. |
| 251 | `KernelDraw_Done:` | `KernelDraw_Done` is a name for this place. The program jumps here from line 244. |
| 252 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 253 | `lda #0` | Loads the number `0` into A. |
| 254 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. |
| 255 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. |
| 256 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. |
| 257 | `lda #BLANK_ON` | Loads the number `BLANK_ON` into A. `BLANK_ON`: Value that blanks the screen. |
| 258 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 259 | `lda #0` | Loads the number `0` into A. |
| 260 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 261 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 262 | `sta ENAM0` | Stores A in `ENAM0`. A keeps its number. `ENAM0` belongs to the TIA: it shows (2) or hides (0) the first shot. |
| 263 | `sta VDELP1` | Stores A in `VDELP1`. A keeps its number. `VDELP1` belongs to the TIA: with 1, a new picture for the second sprite waits until the first one gets its own. |
| 264 | `sta REFP0` | Stores A in `REFP0`. A keeps its number. `REFP0` belongs to the TIA: it mirrors the first sprite (8) or not (0). In short: or the text would be mirrored. |
| 265 | `rts` | Goes back to the place that has called this function. |

#### File: [`maze.c`](0x002a_magic/maze.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "maze.h"
#include "kernel.h"
#include <atari2600.h>

/** Color of the walls. */
#define COLOR_WALLS 0x84
/** Mirrored playfield. */
#define PLAYFIELD_MODE 0x01
/** Cells in half a line. */
#define HALF_CELLS 10
/** Last cell of a line. */
#define LAST_CELL 19
/** First cell in PF1. */
#define CELL_PF1 2
/** First cell in PF2. */
#define CELL_PF2 6

/** Column of the one that walks. */
unsigned char g_walk_x;
/** Row of the one that walks. */
unsigned char g_walk_y;
/** Direction of the one that walks. */
unsigned char g_walk_way;
/** Cell that MazeIsOpen looks at. */
static unsigned char g_cell;
/** Line of the walls that MazeIsOpen looks at. */
static unsigned char g_line;

/** Pixels to add for one step: up, right, down, left. */
static const unsigned char g_step_xs[] = {0, 1, 0, 255};
/** Rows to add for one step: up, right, down, left. */
static const unsigned char g_step_ys[] = {255, 0, 1, 0};
/** Playfield bits of each cell in the left half. */
static const unsigned char g_cell_bits[] = {
    0x30, 0xC0, 0xC0, 0x30, 0x0C, 0x03, 0x03, 0x0C, 0x30, 0xC0};

void MazeInit(void) {
    g_maze_first = 0;
    TIA.colupf = COLOR_WALLS;
    TIA.ctrlpf = PLAYFIELD_MODE;
}

unsigned char MazeIsOnCell(void) {
    return !((g_walk_x | g_walk_y) & (CELL - 1));
}

/**
 * @brief Looks for a wall in the cell g_cell of the line g_line.
 * @return 0 if it is open, else another number.
 */
static unsigned char FindWall(void) {
    if (g_cell < CELL_PF1)
        return g_maze_pf0[g_line] & g_cell_bits[g_cell];
    if (g_cell < CELL_PF2)
        return g_maze_pf1[g_line] & g_cell_bits[g_cell];
    return g_maze_pf2[g_line] & g_cell_bits[g_cell];
}

/*
 * Left of cell 0 is 255, and right of cell 19 is 20. Both are the
 * other end of a tunnel, which is open as well.
 */
unsigned char MazeIsOpen(void) {
    g_cell = (g_walk_x >> 3) + g_step_xs[g_walk_way];
    g_line = (g_walk_y >> 3) + g_step_ys[g_walk_way];
    g_line += g_maze_first;
    if (g_cell > LAST_CELL)
        g_cell = 0;
    if (g_cell >= HALF_CELLS)
        g_cell = LAST_CELL - g_cell;
    return !FindWall();
}

void MazeWalk(void) {
    g_walk_x += g_step_xs[g_walk_way];
    g_walk_y += g_step_ys[g_walk_way];
    if (g_walk_x < SCREEN_WIDTH)
        return;
    /* A tunnel leads to the other side of the screen. */
    g_walk_x = g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 12 | `#define COLOR_WALLS 0x84` | From now on, `COLOR_WALLS` means `0x84`. Color of the walls. It needs no memory. |
| 14 | `#define PLAYFIELD_MODE 0x01` | From now on, `PLAYFIELD_MODE` means `0x01`. Mirrored playfield. It needs no memory. |
| 16 | `#define HALF_CELLS 10` | From now on, `HALF_CELLS` means `10`. Cells in half a line. It needs no memory. |
| 18 | `#define LAST_CELL 19` | From now on, `LAST_CELL` means `19`. Last cell of a line. It needs no memory. |
| 20 | `#define CELL_PF1 2` | From now on, `CELL_PF1` means `2`. First cell in PF1. It needs no memory. |
| 22 | `#define CELL_PF2 6` | From now on, `CELL_PF2` means `6`. First cell in PF2. It needs no memory. |
| 25 | `unsigned char g_walk_x;` | The variable `g_walk_x`: Column of the one that walks. It lies in the RAM. |
| 27 | `unsigned char g_walk_y;` | The variable `g_walk_y`: Row of the one that walks. It lies in the RAM. |
| 29 | `unsigned char g_walk_way;` | The variable `g_walk_way`: Direction of the one that walks. It lies in the RAM. |
| 31 | `static unsigned char g_cell;` | The variable `g_cell`: Cell that MazeIsOpen looks at. It lies in the RAM. Only this file can use it. |
| 33 | `static unsigned char g_line;` | The variable `g_line`: Line of the walls that MazeIsOpen looks at. It lies in the RAM. Only this file can use it. |
| 36 | `static const unsigned char g_step_xs[] = {0, 1, 0, 255};` | The table `g_step_xs`: Pixels to add for one step: up, right, down, left. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `0`, right: `1`, down: `0`, left: `255`. |
| 38 | `static const unsigned char g_step_ys[] = {255, 0, 1, 0};` | The table `g_step_ys`: Rows to add for one step: up, right, down, left. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `255`, right: `0`, down: `1`, left: `0`. |
| 40 | `static const unsigned char g_cell_bits[] = {` | The table `g_cell_bits`: Playfield bits of each cell in the left half. It never changes, so it lies in the ROM. Only this file can use it. |
| 41 | `0x30, 0xC0, 0xC0, 0x30, 0x0C, 0x03, 0x03, 0x0C, 0x30, 0xC0};` | The numbers in this line are for cell 0: `0x30`, cell 1: `0xC0`, cell 2: `0xC0`, cell 3: `0x30`, cell 4: `0x0C`, cell 5: `0x03`, cell 6: `0x03`, cell 7: `0x0C`, cell 8: `0x30`, cell 9: `0xC0`. |
| 43 | `void MazeInit(void) {` | The function `MazeInit` begins here. Opens the maze and gives it its color. |
| 44 | `g_maze_first = 0;` | Puts `0` into `g_maze_first`. `g_maze_first`: First line of the maze in the tables. |
| 45 | `TIA.colupf = COLOR_WALLS;` | Puts `COLOR_WALLS` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `COLOR_WALLS` is `0x84`: Color of the walls. |
| 46 | `TIA.ctrlpf = PLAYFIELD_MODE;` | Puts `PLAYFIELD_MODE` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `PLAYFIELD_MODE` is `0x01`: Mirrored playfield. |
| 47 | `}` | The end of the function `MazeInit`. |
| 49 | `unsigned char MazeIsOnCell(void) {` | The function `MazeIsOnCell` begins here. Checks if g_walk_x and g_walk_y are exactly on a cell. It gives back: 1 if they are, else 0. Only there one can turn. |
| 50 | `return !((g_walk_x \| g_walk_y) & (CELL - 1));` | Leaves the function and gives back `!((g_walk_x \| g_walk_y) & (CELL - 1))`. `g_walk_x`: Column of the one that walks. `g_walk_y`: Row of the one that walks. `CELL` is `8`: Width of one cell in pixels, and its height in rows. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. `\|` puts the bits of both sides together. |
| 51 | `}` | The end of the function `MazeIsOnCell`. |
| 57 | `static unsigned char FindWall(void) {` | The function `FindWall` begins here. Looks for a wall in the cell g_cell of the line g_line. It gives back: 0 if it is open, else another number. |
| 58 | `if (g_cell < CELL_PF1)` | Is `g_cell < CELL_PF1` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `CELL_PF1` is `2`: First cell in PF1. |
| 59 | `return g_maze_pf0[g_line] & g_cell_bits[g_cell];` | Leaves the function and gives back `g_maze_pf0[g_line] & g_cell_bits[g_cell]`. `g_maze_pf0`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at. `&` keeps only the bits that are 1 on both sides. |
| 60 | `if (g_cell < CELL_PF2)` | Is `g_cell < CELL_PF2` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `CELL_PF2` is `6`: First cell in PF2. |
| 61 | `return g_maze_pf1[g_line] & g_cell_bits[g_cell];` | Leaves the function and gives back `g_maze_pf1[g_line] & g_cell_bits[g_cell]`. `g_maze_pf1`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at. `&` keeps only the bits that are 1 on both sides. |
| 62 | `return g_maze_pf2[g_line] & g_cell_bits[g_cell];` | Leaves the function and gives back `g_maze_pf2[g_line] & g_cell_bits[g_cell]`. `g_maze_pf2`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at. `&` keeps only the bits that are 1 on both sides. |
| 63 | `}` | The end of the function `FindWall`. |
| 69 | `unsigned char MazeIsOpen(void) {` | The function `MazeIsOpen` begins here. Checks the next cell in the direction g_walk_way. It gives back: 1 if it is open, else 0. |
| 70 | `g_cell = (g_walk_x >> 3) + g_step_xs[g_walk_way];` | Puts `(g_walk_x >> 3) + g_step_xs[g_walk_way]` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. `g_walk_x`: Column of the one that walks. `g_step_xs`: Pixels to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. `>> 3` moves all bits 3 to the right. That divides by 8. |
| 71 | `g_line = (g_walk_y >> 3) + g_step_ys[g_walk_way];` | Puts `(g_walk_y >> 3) + g_step_ys[g_walk_way]` into `g_line`. `g_line`: Line of the walls that MazeIsOpen looks at. `g_walk_y`: Row of the one that walks. `g_step_ys`: Rows to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. `>> 3` moves all bits 3 to the right. That divides by 8. |
| 72 | `g_line += g_maze_first;` | Adds `g_maze_first` to `g_line`. `g_line`: Line of the walls that MazeIsOpen looks at. `g_maze_first`: First line of the maze in the tables. |
| 73 | `if (g_cell > LAST_CELL)` | Is `g_cell > LAST_CELL` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `LAST_CELL` is `19`: Last cell of a line. |
| 74 | `g_cell = 0;` | Puts `0` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. |
| 75 | `if (g_cell >= HALF_CELLS)` | Is `g_cell >= HALF_CELLS` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `HALF_CELLS` is `10`: Cells in half a line. `>=` means: bigger, or the same. |
| 76 | `g_cell = LAST_CELL - g_cell;` | Puts `LAST_CELL - g_cell` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. `LAST_CELL` is `19`: Last cell of a line. |
| 77 | `return !FindWall();` | Leaves the function and gives back `!FindWall()`. `FindWall`: Looks for a wall in the cell g_cell of the line g_line. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 78 | `}` | The end of the function `MazeIsOpen`. |
| 80 | `void MazeWalk(void) {` | The function `MazeWalk` begins here. Moves g_walk_x and g_walk_y one step. |
| 81 | `g_walk_x += g_step_xs[g_walk_way];` | Adds `g_step_xs[g_walk_way]` to `g_walk_x`. `g_walk_x`: Column of the one that walks. `g_step_xs`: Pixels to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. |
| 82 | `g_walk_y += g_step_ys[g_walk_way];` | Adds `g_step_ys[g_walk_way]` to `g_walk_y`. `g_walk_y`: Row of the one that walks. `g_step_ys`: Rows to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. |
| 83 | `if (g_walk_x < SCREEN_WIDTH)` | Is `g_walk_x < SCREEN_WIDTH` true? Then the next part runs. `g_walk_x`: Column of the one that walks. `SCREEN_WIDTH` is `160`: Pixels in one scanline. |
| 84 | `return;` | Leaves the function now. |
| 86 | `g_walk_x = g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0;` | Puts `g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0` into `g_walk_x`. `g_walk_x`: Column of the one that walks. `g_walk_way`: Direction of the one that walks. `GO_LEFT` is `3`: Direction left. `SCREEN_WIDTH` is `160`: Pixels in one scanline. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. The comment above it says why: A tunnel leads to the other side of the screen. |
| 87 | `}` | The end of the function `MazeWalk`. |

#### File: [`maze.h`](0x002a_magic/maze.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef MAZE_H
#define MAZE_H

/** Lines of one maze. */
#define MAZE_LINES 11
/** Width of one cell in pixels, and its height in rows. */
#define CELL 8
/** Pixels in one scanline. */
#define SCREEN_WIDTH 160

/** Direction up. The others follow clockwise. */
#define GO_UP 0
/** Direction right. */
#define GO_RIGHT 1
/** Direction down. */
#define GO_DOWN 2
/** Direction left. */
#define GO_LEFT 3
/** Number of directions. */
#define GO_COUNT 4
/** Turns a direction around when it is added with ^. */
#define GO_BACK 2

/** Walls of the maze. */
extern const unsigned char g_maze_pf0[];
/** Walls of the maze. */
extern const unsigned char g_maze_pf1[];
/** Walls of the maze. */
extern const unsigned char g_maze_pf2[];
/** Column of the one that walks, 0 to 159. */
extern unsigned char g_walk_x;
/** Row of the one that walks, 0 to 80. */
extern unsigned char g_walk_y;
/** Direction of the one that walks, such as GO_UP. */
extern unsigned char g_walk_way;

/**
 * @brief Opens the maze and gives it its color.
 */
void MazeInit(void);

/**
 * @brief Checks if g_walk_x and g_walk_y are exactly on a cell.
 * @return 1 if they are, else 0. Only there one can turn.
 */
unsigned char MazeIsOnCell(void);

/**
 * @brief Checks the next cell in the direction g_walk_way.
 * @return 1 if it is open, else 0.
 */
unsigned char MazeIsOpen(void);

/**
 * @brief Moves g_walk_x and g_walk_y one step.
 */
void MazeWalk(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef MAZE_H` | Reads the rest of the file only if `MAZE_H` is not known yet. So nothing is read twice. |
| 8 | `#define MAZE_H` | Remembers that this file was read. From now on, `MAZE_H` is known. |
| 11 | `#define MAZE_LINES 11` | From now on, `MAZE_LINES` means `11`. Lines of one maze. It needs no memory. |
| 13 | `#define CELL 8` | From now on, `CELL` means `8`. Width of one cell in pixels, and its height in rows. It needs no memory. |
| 15 | `#define SCREEN_WIDTH 160` | From now on, `SCREEN_WIDTH` means `160`. Pixels in one scanline. It needs no memory. |
| 18 | `#define GO_UP 0` | From now on, `GO_UP` means `0`. Direction up. It needs no memory. |
| 20 | `#define GO_RIGHT 1` | From now on, `GO_RIGHT` means `1`. Direction right. It needs no memory. |
| 22 | `#define GO_DOWN 2` | From now on, `GO_DOWN` means `2`. Direction down. It needs no memory. |
| 24 | `#define GO_LEFT 3` | From now on, `GO_LEFT` means `3`. Direction left. It needs no memory. |
| 26 | `#define GO_COUNT 4` | From now on, `GO_COUNT` means `4`. Number of directions. It needs no memory. |
| 28 | `#define GO_BACK 2` | From now on, `GO_BACK` means `2`. Turns a direction around when it is added with ^. It needs no memory. |
| 31 | `extern const unsigned char g_maze_pf0[];` | The table `g_maze_pf0`: Walls of the maze. It is made in another file. This line only says that it exists. |
| 33 | `extern const unsigned char g_maze_pf1[];` | The table `g_maze_pf1`: Walls of the maze. It is made in another file. This line only says that it exists. |
| 35 | `extern const unsigned char g_maze_pf2[];` | The table `g_maze_pf2`: Walls of the maze. It is made in another file. This line only says that it exists. |
| 37 | `extern unsigned char g_walk_x;` | The variable `g_walk_x`: Column of the one that walks, 0 to 159. It is made in another file. This line only says that it exists. |
| 39 | `extern unsigned char g_walk_y;` | The variable `g_walk_y`: Row of the one that walks, 0 to 80. It is made in another file. This line only says that it exists. |
| 41 | `extern unsigned char g_walk_way;` | The variable `g_walk_way`: Direction of the one that walks, such as GO_UP. It is made in another file. This line only says that it exists. |
| 46 | `void MazeInit(void);` | Says that there is a function `MazeInit`. Its code is in another file. Opens the maze and gives it its color. |
| 52 | `unsigned char MazeIsOnCell(void);` | Says that there is a function `MazeIsOnCell`. Its code is in another file. Checks if g_walk_x and g_walk_y are exactly on a cell. It gives back: 1 if they are, else 0. Only there one can turn. |
| 58 | `unsigned char MazeIsOpen(void);` | Says that there is a function `MazeIsOpen`. Its code is in another file. Checks the next cell in the direction g_walk_way. It gives back: 1 if it is open, else 0. |
| 63 | `void MazeWalk(void);` | Says that there is a function `MazeWalk`. Its code is in another file. Moves g_walk_x and g_walk_y one step. |
| 65 | `#endif` | The end of `#ifndef`. |

#### File: [`maze_data.c`](0x002a_magic/maze_data.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "maze.h"

/*
 * The left half of the maze. The right half is its mirror image.
 * # is a wall and . is open. Each sign is two playfield bits wide.
 *
 * ##########
 * #.........
 * #.#.#.#.##
 * #.....#...
 * #.#.#.#.##
 * ....#.....
 * #.#.#.#.##
 * #.........
 * #.#.#.#.##
 * #.....#...
 * ##########
 */

/** Walls in columns 0 and 1 of each line. */
const unsigned char g_maze_pf0[] = {
    0xF0, 0x30, 0x30, 0x30, 0x30, 0x00,
    0x30, 0x30, 0x30, 0x30, 0xF0};
/** Walls in columns 2 to 5 of each line. */
const unsigned char g_maze_pf1[] = {
    0xFF, 0x00, 0xCC, 0x00, 0xCC, 0x0C,
    0xCC, 0x00, 0xCC, 0x00, 0xFF};
/** Walls in columns 6 to 9 of each line. */
const unsigned char g_maze_pf2[] = {
    0xFF, 0x00, 0xF3, 0x03, 0xF3, 0x00,
    0xF3, 0x00, 0xF3, 0x03, 0xFF};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 27 | `const unsigned char g_maze_pf0[] = {` | The table `g_maze_pf0`: Walls in columns 0 and 1 of each line. It never changes, so it lies in the ROM. |
| 28 | `0xF0, 0x30, 0x30, 0x30, 0x30, 0x00,` | This line has rows 0 to 5 of the picture. As a picture: `####....`, `..##....`, `..##....`, `..##....`, `..##....`, `........`. |
| 29 | `0x30, 0x30, 0x30, 0x30, 0xF0};` | This line has rows 6 to 10 of the picture. As a picture: `..##....`, `..##....`, `..##....`, `..##....`, `####....`. |
| 31 | `const unsigned char g_maze_pf1[] = {` | The table `g_maze_pf1`: Walls in columns 2 to 5 of each line. It never changes, so it lies in the ROM. |
| 32 | `0xFF, 0x00, 0xCC, 0x00, 0xCC, 0x0C,` | This line has rows 0 to 5 of the picture. As a picture: `########`, `........`, `##..##..`, `........`, `##..##..`, `....##..`. |
| 33 | `0xCC, 0x00, 0xCC, 0x00, 0xFF};` | This line has rows 6 to 10 of the picture. As a picture: `##..##..`, `........`, `##..##..`, `........`, `########`. |
| 35 | `const unsigned char g_maze_pf2[] = {` | The table `g_maze_pf2`: Walls in columns 6 to 9 of each line. It never changes, so it lies in the ROM. |
| 36 | `0xFF, 0x00, 0xF3, 0x03, 0xF3, 0x00,` | This line has rows 0 to 5 of the picture. As a picture: `########`, `........`, `####..##`, `......##`, `####..##`, `........`. |
| 37 | `0xF3, 0x00, 0xF3, 0x03, 0xFF};` | This line has rows 6 to 10 of the picture. As a picture: `####..##`, `........`, `####..##`, `......##`, `########`. |

#### File: [`random.c`](0x002a_magic/random.c)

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

#### File: [`random.h`](0x002a_magic/random.h)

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

#### File: [`runner.c`](0x002a_magic/runner.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "runner.h"
#include "art.h"
#include "kernel.h"
#include "maze.h"
#include "score.h"
#include "sound.h"
#include <atari2600.h>

/** Column of the start. */
#define START_X 72
/** Row of the start. */
#define START_Y 72
/** Value that mirrors a sprite. */
#define MIRROR_ON 0x08

/** Frames until the caught runner is gone, or 0. */
unsigned char g_caught;
/** Where the runner goes. */
unsigned char g_runner_way;
/** Where the player wants to go next. */
static unsigned char g_wish;

/** Joystick bit of each direction: up, right, down, left. */
static const unsigned char g_stick_bits[] = {0x10, 0x80, 0x20, 0x40};

void RunnerInit(void) {
    g_runner_x = START_X;
    g_runner_y = START_Y;
    g_runner_art = ART_RUNNER;
    g_runner_way = GO_LEFT;
    g_wish = GO_LEFT;
    g_runner_side = MIRROR_ON;
    g_caught = 0;
}

/**
 * @brief Reads the joystick. The last wish stays until a new one.
 *
 * On a slant, two directions are pressed. The one that is not the
 * way of the runner wins, so it turns at the next corner.
 */
void RunnerReadStick(void) {
    unsigned char way;
    for (way = 0; way != GO_COUNT; ++way) {
        if (RIOT.swcha & g_stick_bits[way])
            continue;
        g_wish = way;
        if (way != g_runner_way)
            return;
    }
}

/**
 * @brief Decides where the runner goes between two cells. There it
 *        can only turn around.
 * @return 1, because the way is always open.
 */
static unsigned char FindBetween(void) {
    if ((g_wish ^ g_runner_way) != GO_BACK)
        g_walk_way = g_runner_way;
    return 1;
}

/**
 * @brief Decides where the runner goes, and puts it into g_walk_way.
 * @return 1 if the runner can go there, else 0.
 */
static unsigned char FindWay(void) {
    g_walk_way = g_wish;
    if (!MazeIsOnCell())
        return FindBetween();
    if (MazeIsOpen())
        return 1;
    g_walk_way = g_runner_way;
    return MazeIsOpen();
}

/**
 * @brief Looks to the side in which the runner goes.
 */
static void Look(void) {
    if (g_runner_way == GO_LEFT)
        g_runner_side = MIRROR_ON;
    if (g_runner_way == GO_RIGHT)
        g_runner_side = 0;
}

/**
 * @brief Walks one step in the direction g_walk_way.
 */
static void Walk(void) {
    g_runner_way = g_walk_way;
    Look();
    MazeWalk();
    g_runner_x = g_walk_x;
    g_runner_y = g_walk_y;
    g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;
}

void RunnerUpdate(void) {
    g_walk_x = g_runner_x;
    g_walk_y = g_runner_y;
    if (FindWay())
        Walk();
}

void RunnerCatch(void) {
    g_caught = CAUGHT_TIME;
    --g_lives;
    SoundPlay(SOUND_CAUGHT);
}

void RunnerShowCaught(void) {
    --g_caught;
    if (g_caught < CAUGHT_TIME / 2)
        g_runner_art = ART_CAUGHT + 8;
    else
        g_runner_art = ART_CAUGHT;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "runner.h"` | Brings in `runner.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 16 | `#define START_X 72` | From now on, `START_X` means `72`. Column of the start. It needs no memory. |
| 18 | `#define START_Y 72` | From now on, `START_Y` means `72`. Row of the start. It needs no memory. |
| 20 | `#define MIRROR_ON 0x08` | From now on, `MIRROR_ON` means `0x08`. Value that mirrors a sprite. It needs no memory. |
| 23 | `unsigned char g_caught;` | The variable `g_caught`: Frames until the caught runner is gone, or 0. It lies in the RAM. |
| 25 | `unsigned char g_runner_way;` | The variable `g_runner_way`: Where the runner goes. It lies in the RAM. |
| 27 | `static unsigned char g_wish;` | The variable `g_wish`: Where the player wants to go next. It lies in the RAM. Only this file can use it. |
| 30 | `static const unsigned char g_stick_bits[] = {0x10, 0x80, 0x20, 0x40};` | The table `g_stick_bits`: Joystick bit of each direction: up, right, down, left. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `0x10`, right: `0x80`, down: `0x20`, left: `0x40`. |
| 32 | `void RunnerInit(void) {` | The function `RunnerInit` begins here. Puts the runner at the start. |
| 33 | `g_runner_x = START_X;` | Puts `START_X` into `g_runner_x`. `g_runner_x`: Left edge of the runner, 0 to 159. `START_X` is `72`: Column of the start. |
| 34 | `g_runner_y = START_Y;` | Puts `START_Y` into `g_runner_y`. `g_runner_y`: Top row of the runner, 1 to 80. `START_Y` is `72`: Row of the start. |
| 35 | `g_runner_art = ART_RUNNER;` | Puts `ART_RUNNER` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_RUNNER` is `0`: The runner. |
| 36 | `g_runner_way = GO_LEFT;` | Puts `GO_LEFT` into `g_runner_way`. `g_runner_way`: Where the runner goes. `GO_LEFT` is `3`: Direction left. |
| 37 | `g_wish = GO_LEFT;` | Puts `GO_LEFT` into `g_wish`. `g_wish`: Where the player wants to go next. `GO_LEFT` is `3`: Direction left. |
| 38 | `g_runner_side = MIRROR_ON;` | Puts `MIRROR_ON` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. `MIRROR_ON` is `0x08`: Value that mirrors a sprite. |
| 39 | `g_caught = 0;` | Puts `0` into `g_caught`. `g_caught`: Frames until the caught runner is gone, or 0. |
| 40 | `}` | The end of the function `RunnerInit`. |
| 48 | `void RunnerReadStick(void) {` | The function `RunnerReadStick` begins here. Reads the joystick. |
| 49 | `unsigned char way;` | Makes a small variable `way` for this function only. |
| 50 | `for (way = 0; way != GO_COUNT; ++way) {` | A loop. It begins with `way = 0`. It goes on while `way != GO_COUNT` is true, and does `++way` after each round. `GO_COUNT` is `4`: Number of directions. `!=` asks if both sides are different. |
| 51 | `if (RIOT.swcha & g_stick_bits[way])` | Is `RIOT.swcha & g_stick_bits[way]` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `g_stick_bits`: Joystick bit of each direction: up, right, down, left. `&` keeps only the bits that are 1 on both sides. |
| 52 | `continue;` | Skips the rest of this round and goes on with the next one. |
| 53 | `g_wish = way;` | Puts `way` into `g_wish`. `g_wish`: Where the player wants to go next. |
| 54 | `if (way != g_runner_way)` | Is `way != g_runner_way` true? Then the next part runs. `g_runner_way`: Where the runner goes. `!=` asks if both sides are different. |
| 55 | `return;` | Leaves the function now. |
| 56 | `}` | The end of the loop, back to its beginning. |
| 57 | `}` | The end of the function `RunnerReadStick`. |
| 64 | `static unsigned char FindBetween(void) {` | The function `FindBetween` begins here. Decides where the runner goes between two cells. It gives back: 1, because the way is always open. |
| 65 | `if ((g_wish ^ g_runner_way) != GO_BACK)` | Is `(g_wish ^ g_runner_way) != GO_BACK` true? Then the next part runs. `g_wish`: Where the player wants to go next. `g_runner_way`: Where the runner goes. `GO_BACK` is `2`: Turns a direction around when it is added with ^. `!=` asks if both sides are different. |
| 66 | `g_walk_way = g_runner_way;` | Puts `g_runner_way` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_runner_way`: Where the runner goes. |
| 67 | `return 1;` | Leaves the function and gives back `1`. |
| 68 | `}` | The end of the function `FindBetween`. |
| 74 | `static unsigned char FindWay(void) {` | The function `FindWay` begins here. Decides where the runner goes, and puts it into g_walk_way. It gives back: 1 if the runner can go there, else 0. |
| 75 | `g_walk_way = g_wish;` | Puts `g_wish` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_wish`: Where the player wants to go next. |
| 76 | `if (!MazeIsOnCell())` | Is `!MazeIsOnCell()` true? Then the next part runs. `MazeIsOnCell`: Checks if g_walk_x and g_walk_y are exactly on a cell. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 77 | `return FindBetween();` | Leaves the function and gives back `FindBetween()`. `FindBetween`: Decides where the runner goes between two cells. |
| 78 | `if (MazeIsOpen())` | Is `MazeIsOpen()` true? Then the next part runs. `MazeIsOpen`: Checks the next cell in the direction g_walk_way. |
| 79 | `return 1;` | Leaves the function and gives back `1`. |
| 80 | `g_walk_way = g_runner_way;` | Puts `g_runner_way` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_runner_way`: Where the runner goes. |
| 81 | `return MazeIsOpen();` | Leaves the function and gives back `MazeIsOpen()`. `MazeIsOpen`: Checks the next cell in the direction g_walk_way. |
| 82 | `}` | The end of the function `FindWay`. |
| 87 | `static void Look(void) {` | The function `Look` begins here. Looks to the side in which the runner goes. |
| 88 | `if (g_runner_way == GO_LEFT)` | Is `g_runner_way == GO_LEFT` true? Then the next part runs. `g_runner_way`: Where the runner goes. `GO_LEFT` is `3`: Direction left. `==` asks if both sides are the same. |
| 89 | `g_runner_side = MIRROR_ON;` | Puts `MIRROR_ON` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. `MIRROR_ON` is `0x08`: Value that mirrors a sprite. |
| 90 | `if (g_runner_way == GO_RIGHT)` | Is `g_runner_way == GO_RIGHT` true? Then the next part runs. `g_runner_way`: Where the runner goes. `GO_RIGHT` is `1`: Direction right. `==` asks if both sides are the same. |
| 91 | `g_runner_side = 0;` | Puts `0` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. |
| 92 | `}` | The end of the function `Look`. |
| 97 | `static void Walk(void) {` | The function `Walk` begins here. Walks one step in the direction g_walk_way. |
| 98 | `g_runner_way = g_walk_way;` | Puts `g_walk_way` into `g_runner_way`. `g_runner_way`: Where the runner goes. `g_walk_way`: Direction of the one that walks, such as GO_UP. |
| 99 | `Look();` | Calls the function `Look`: Looks to the side in which the runner goes. After that, the program goes on here. |
| 100 | `MazeWalk();` | Calls the function `MazeWalk`: Moves g_walk_x and g_walk_y one step. After that, the program goes on here. |
| 101 | `g_runner_x = g_walk_x;` | Puts `g_walk_x` into `g_runner_x`. `g_runner_x`: Left edge of the runner, 0 to 159. `g_walk_x`: Column of the one that walks, 0 to 159. |
| 102 | `g_runner_y = g_walk_y;` | Puts `g_walk_y` into `g_runner_y`. `g_runner_y`: Top row of the runner, 1 to 80. `g_walk_y`: Row of the one that walks, 0 to 80. |
| 103 | `g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;` | Puts `ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_RUNNER` is `0`: The runner. `g_walk_x`: Column of the one that walks, 0 to 159. `g_walk_y`: Row of the one that walks, 0 to 80. `&` keeps only the bits that are 1 on both sides. |
| 104 | `}` | The end of the function `Walk`. |
| 106 | `void RunnerUpdate(void) {` | The function `RunnerUpdate` begins here. Runs one step. |
| 107 | `g_walk_x = g_runner_x;` | Puts `g_runner_x` into `g_walk_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `g_runner_x`: Left edge of the runner, 0 to 159. |
| 108 | `g_walk_y = g_runner_y;` | Puts `g_runner_y` into `g_walk_y`. `g_walk_y`: Row of the one that walks, 0 to 80. `g_runner_y`: Top row of the runner, 1 to 80. |
| 109 | `if (FindWay())` | Is `FindWay()` true? Then the next part runs. `FindWay`: Decides where the runner goes, and puts it into g_walk_way. |
| 110 | `Walk();` | Calls the function `Walk`: Walks one step in the direction g_walk_way. After that, the program goes on here. |
| 111 | `}` | The end of the function `RunnerUpdate`. |
| 113 | `void RunnerCatch(void) {` | The function `RunnerCatch` begins here. Catches the runner and takes one life. |
| 114 | `g_caught = CAUGHT_TIME;` | Puts `CAUGHT_TIME` into `g_caught`. `g_caught`: Frames until the caught runner is gone, or 0. `CAUGHT_TIME` is `90`: Frames in which the caught runner is shown. |
| 115 | `--g_lives;` | Takes 1 away from `g_lives`. `g_lives`: Lives that are left. |
| 116 | `SoundPlay(SOUND_CAUGHT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_CAUGHT`. After that, the program goes on here. `SOUND_CAUGHT` is `3`: The runner is caught. |
| 117 | `}` | The end of the function `RunnerCatch`. |
| 119 | `void RunnerShowCaught(void) {` | The function `RunnerShowCaught` begins here. Shows one frame of the caught runner. |
| 120 | `--g_caught;` | Takes 1 away from `g_caught`. `g_caught`: Frames until the caught runner is gone, or 0. |
| 121 | `if (g_caught < CAUGHT_TIME / 2)` | Is `g_caught < CAUGHT_TIME / 2` true? Then the next part runs. `g_caught`: Frames until the caught runner is gone, or 0. `CAUGHT_TIME` is `90`: Frames in which the caught runner is shown. |
| 122 | `g_runner_art = ART_CAUGHT + 8;` | Puts `ART_CAUGHT + 8` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_CAUGHT` is `16`: The runner is caught. |
| 123 | `else` | If not, the next part runs. |
| 124 | `g_runner_art = ART_CAUGHT;` | Puts `ART_CAUGHT` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_CAUGHT` is `16`: The runner is caught. |
| 125 | `}` | The end of the function `RunnerShowCaught`. |

#### File: [`runner.h`](0x002a_magic/runner.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef RUNNER_H
#define RUNNER_H

/** Frames in which the caught runner is shown. */
#define CAUGHT_TIME 90

/** Frames until the caught runner is gone, or 0. */
extern unsigned char g_caught;
/** Where the runner goes, such as GO_UP. */
extern unsigned char g_runner_way;

/**
 * @brief Puts the runner at the start.
 */
void RunnerInit(void);

/**
 * @brief Reads the joystick, and remembers where the player wants
 *        to go.
 */
void RunnerReadStick(void);

/**
 * @brief Runs one step.
 */
void RunnerUpdate(void);

/**
 * @brief Catches the runner and takes one life.
 */
void RunnerCatch(void);

/**
 * @brief Shows one frame of the caught runner.
 */
void RunnerShowCaught(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef RUNNER_H` | Reads the rest of the file only if `RUNNER_H` is not known yet. So nothing is read twice. |
| 8 | `#define RUNNER_H` | Remembers that this file was read. From now on, `RUNNER_H` is known. |
| 11 | `#define CAUGHT_TIME 90` | From now on, `CAUGHT_TIME` means `90`. Frames in which the caught runner is shown. It needs no memory. |
| 14 | `extern unsigned char g_caught;` | The variable `g_caught`: Frames until the caught runner is gone, or 0. It is made in another file. This line only says that it exists. |
| 16 | `extern unsigned char g_runner_way;` | The variable `g_runner_way`: Where the runner goes, such as GO_UP. It is made in another file. This line only says that it exists. |
| 21 | `void RunnerInit(void);` | Says that there is a function `RunnerInit`. Its code is in another file. Puts the runner at the start. |
| 27 | `void RunnerReadStick(void);` | Says that there is a function `RunnerReadStick`. Its code is in another file. Reads the joystick, and remembers where the player wants to go. |
| 32 | `void RunnerUpdate(void);` | Says that there is a function `RunnerUpdate`. Its code is in another file. Runs one step. |
| 37 | `void RunnerCatch(void);` | Says that there is a function `RunnerCatch`. Its code is in another file. Catches the runner and takes one life. |
| 42 | `void RunnerShowCaught(void);` | Says that there is a function `RunnerShowCaught`. Its code is in another file. Shows one frame of the caught runner. |
| 44 | `#endif` | The end of `#ifndef`. |

#### File: [`score.c`](0x002a_magic/score.c)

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

#### File: [`score.h`](0x002a_magic/score.h)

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

#### File: [`screen.c`](0x002a_magic/screen.c)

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
#define COLOR_SECOND 0x46
/** Color of all other text. */
#define COLOR_TEXT 0x0E

/** Number of the screen. */
static unsigned char g_screen;
/** Frames until the button works. */
unsigned char g_ready;

/** First word of each screen. */
static const unsigned char g_firsts[] = {TEXT_VAULT, TEXT_GAME};
/** Second word of each screen. */
static const unsigned char g_seconds[] = {TEXT_CHASE, TEXT_OVER};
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
| 27 | `#define COLOR_SECOND 0x46` | From now on, `COLOR_SECOND` means `0x46`. Color of the second word. It needs no memory. |
| 29 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of all other text. It needs no memory. |
| 32 | `static unsigned char g_screen;` | The variable `g_screen`: Number of the screen. It lies in the RAM. Only this file can use it. |
| 34 | `unsigned char g_ready;` | The variable `g_ready`: Frames until the button works. It lies in the RAM. |
| 37 | `static const unsigned char g_firsts[] = {TEXT_VAULT, TEXT_GAME};` | The table `g_firsts`: First word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_VAULT` (6), the end of a game: `TEXT_GAME` (24). |
| 39 | `static const unsigned char g_seconds[] = {TEXT_CHASE, TEXT_OVER};` | The table `g_seconds`: Second word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_CHASE` (12), the end of a game: `TEXT_OVER` (30). |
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
| 69 | `Color(COLOR_SECOND);` | Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x46`: Color of the second word. |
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

#### File: [`screen.h`](0x002a_magic/screen.h)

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

#### File: [`sound.c`](0x002a_magic/sound.c)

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
static const unsigned char g_types[] = {4, 4, 12, 8, 12, 4};
/** First pitch of each sound. */
static const unsigned char g_pitches[] = {10, 26, 6, 6, 20, 24};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] = {255, 255, 1, 1, 255, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] = {8, 24, 20, 26, 18, 22};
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
| 35 | `static const unsigned char g_types[] = {4, 4, 12, 8, 12, 4};` | The table `g_types`: Type of each sound: tone, buzz or noise. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `4`, the diamond: `4`, a guard has to go home: `12`, the runner is caught: `8`, one more life: `12`, a new level begins: `4`. |
| 37 | `static const unsigned char g_pitches[] = {10, 26, 6, 6, 20, 24};` | The table `g_pitches`: First pitch of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `10`, the diamond: `26`, a guard has to go home: `6`, the runner is caught: `6`, one more life: `20`, a new level begins: `24`. |
| 39 | `static const unsigned char g_slides[] = {255, 255, 1, 1, 255, 255};` | The table `g_slides`: Pitch change of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `255`, the diamond: `255`, a guard has to go home: `1`, the runner is caught: `1`, one more life: `255`, a new level begins: `255`. |
| 41 | `static const unsigned char g_lengths[] = {8, 24, 20, 26, 18, 22};` | The table `g_lengths`: Length of each sound in frames. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `8`, the diamond: `24`, a guard has to go home: `20`, the runner is caught: `26`, one more life: `18`, a new level begins: `22`. |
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
| 57 | `void __fastcall__ SoundPlay(unsigned char sound) {` | The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_COIN. |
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

#### File: [`sound.h`](0x002a_magic/sound.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SOUND_H
#define SOUND_H

/** A coin. */
#define SOUND_COIN 0
/** The diamond. */
#define SOUND_DIAMOND 1
/** A guard has to go home. */
#define SOUND_GUARD 2
/** The runner is caught. */
#define SOUND_CAUGHT 3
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
 * @param sound Number of the sound, such as SOUND_COIN.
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
| 11 | `#define SOUND_COIN 0` | From now on, `SOUND_COIN` means `0`. A coin. It needs no memory. |
| 13 | `#define SOUND_DIAMOND 1` | From now on, `SOUND_DIAMOND` means `1`. The diamond. It needs no memory. |
| 15 | `#define SOUND_GUARD 2` | From now on, `SOUND_GUARD` means `2`. A guard has to go home. It needs no memory. |
| 17 | `#define SOUND_CAUGHT 3` | From now on, `SOUND_CAUGHT` means `3`. The runner is caught. It needs no memory. |
| 19 | `#define SOUND_LIFE 4` | From now on, `SOUND_LIFE` means `4`. One more life. It needs no memory. |
| 21 | `#define SOUND_LEVEL 5` | From now on, `SOUND_LEVEL` means `5`. A new level begins. It needs no memory. |
| 24 | `#define SONG_TITLE 0` | From now on, `SONG_TITLE` means `0`. First note of the title song. It needs no memory. |
| 26 | `#define SONG_OVER 17` | From now on, `SONG_OVER` means `17`. First note of the sad song. It needs no memory. |
| 31 | `void SoundInit(void);` | Says that there is a function `SoundInit`. Its code is in another file. Stops all sound. |
| 37 | `void __fastcall__ SoundPlay(unsigned char sound);` | Says that there is a function `SoundPlay`. Its code is in another file. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_COIN. |
| 43 | `void __fastcall__ SoundSong(unsigned char song);` | Says that there is a function `SoundSong`. Its code is in another file. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 48 | `void SoundUpdate(void);` | Says that there is a function `SoundUpdate`. Its code is in another file. Plays one frame of all sounds. |
| 50 | `#endif` | The end of `#ifndef`. |

#### File: [`text.c`](0x002a_magic/text.c)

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
    12, 13, 14, 15, 16, 10,    /* VAULT */
    17, 18, 13, 19, 20, 10,    /* CHASE */
    10, 21, 22, 23, 20, 10,    /* FIRE */
    10, 24, 13, 25, 20, 10,    /* GAME */
    10, 26, 12, 20, 23, 10,    /* OVER */
    15, 20, 12, 10, 10, 10}; /* LEV */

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
| 19 | `12, 13, 14, 15, 16, 10,    /* VAULT */` | The numbers in this line are for entry 6: `12`, entry 7: `13`, entry 8: `14`, entry 9: `15`, entry 10: `16`, entry 11: `10`. The comment says what it is: VAULT. |
| 20 | `17, 18, 13, 19, 20, 10,    /* CHASE */` | The numbers in this line are for entry 12: `17`, entry 13: `18`, entry 14: `13`, entry 15: `19`, entry 16: `20`, entry 17: `10`. The comment says what it is: CHASE. |
| 21 | `10, 21, 22, 23, 20, 10,    /* FIRE */` | The numbers in this line are for entry 18: `10`, entry 19: `21`, entry 20: `22`, entry 21: `23`, entry 22: `20`, entry 23: `10`. The comment says what it is: FIRE. |
| 22 | `10, 24, 13, 25, 20, 10,    /* GAME */` | The numbers in this line are for entry 24: `10`, entry 25: `24`, entry 26: `13`, entry 27: `25`, entry 28: `20`, entry 29: `10`. The comment says what it is: GAME. |
| 23 | `10, 26, 12, 20, 23, 10,    /* OVER */` | The numbers in this line are for entry 30: `10`, entry 31: `26`, entry 32: `12`, entry 33: `20`, entry 34: `23`, entry 35: `10`. The comment says what it is: OVER. |
| 24 | `15, 20, 12, 10, 10, 10}; /* LEV */` | The numbers in this line are for entry 36: `15`, entry 37: `20`, entry 38: `12`, entry 39: `10`, entry 40: `10`, entry 41: `10`. The comment says what it is: LEV. |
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

#### File: [`text.h`](0x002a_magic/text.h)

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
/** Number of the runner in the font. */
#define LETTER_RUNNER 11

/** An empty text. */
#define TEXT_EMPTY 0
/** The word VAULT. */
#define TEXT_VAULT 6
/** The word CHASE. */
#define TEXT_CHASE 12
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
| 13 | `#define LETTER_RUNNER 11` | From now on, `LETTER_RUNNER` means `11`. Number of the runner in the font. It needs no memory. |
| 16 | `#define TEXT_EMPTY 0` | From now on, `TEXT_EMPTY` means `0`. An empty text. It needs no memory. |
| 18 | `#define TEXT_VAULT 6` | From now on, `TEXT_VAULT` means `6`. The word VAULT. It needs no memory. |
| 20 | `#define TEXT_CHASE 12` | From now on, `TEXT_CHASE` means `12`. The word CHASE. It needs no memory. |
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

**Press the button on the title screen. The game begins.** Type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> joy0Fire 1  button is not held any more
> stepWhile pc!=f31a  here the steps begin
```

### `GuardInit` in `guard.c`

#### Step 1 of 64, `guard.c` line 69: `g_guard = 1;`

```text
> stepWhile pc!=f31f      frame 62  line 230  cycle 11
F31A  lda #$01
F31C  sta g_guard
A=01  X=01  Y=05  SP=F9  PC=F31F
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00*01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   BF FA 1F FB 6A FB FD F9   47 F5 20 F6 3E F6 DB F1
```

- **What:** Puts `1` into `g_guard`. `g_guard`: Number of the guard whose turn it is.
- **RAM:** `g_guard` at `$BE` was 0 and is now **1**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 2 of 64, `guard.c` line 70: `GoHome();`

```text
> stepWhile pc!=f3a0      frame 62  line 230  cycle 17
F31F  jsr GoHome
A=01  X=01  Y=05  SP=F7  PC=F3A0
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   BF FA 1F FB 6A FB FD F9  *21*F3 20 F6 3E F6 DB F1
```

- **What:** Calls the function `GoHome`: Sends the guard whose turn it is to its start. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f322` to go on.

#### Step 3 of 64, `guard.c` line 71: `g_guard = 0;`

```text
> stepWhile pc!=f327      frame 62  line 231  cycle 10
F322  lda #$00
F324  sta g_guard
A=00  X=00  Y=01  SP=F9  PC=F327
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 90 00 08 00 02*00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   BF FA 1F FB 6A FB FD F9   21 F3 20 F6 3E F6 DB F1
```

- **What:** Puts `0` into `g_guard`. `g_guard`: Number of the guard whose turn it is.
- **RAM:** `g_guard` at `$BE` was 1 and is now **0**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 4 of 64, `guard.c` line 72: `GoHome();`

```text
> stepWhile pc!=f3a0      frame 62  line 231  cycle 16
F327  jsr GoHome
A=00  X=00  Y=01  SP=F7  PC=F3A0
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 90 00 08 00 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   BF FA 1F FB 6A FB FD F9  *29 F3 20 F6 3E F6 DB F1
```

- **What:** Calls the function `GoHome`: Sends the guard whose turn it is to its start. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f32a` to go on.

#### Step 5 of 64, `guard.c` line 73: `g_fear = 0;`

```text
> stepWhile pc!=f32f      frame 62  line 232  cycle 9
F32A  lda #$00
F32C  sta g_fear
A=00  X=00  Y=00  SP=F9  PC=F32F
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 B8 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   BF FA 1F FB 6A FB FD F9   29 F3 20 F6 3E F6 DB F1
```

- **What:** Puts `0` into `g_fear`. `g_fear`: Frames in which the guards are afraid, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 6 of 64, `guard.c` line 74: `}`

```text
> stepWhile pc!=f621      frame 62  line 232  cycle 15
F32F  rts
A=00  X=00  Y=00  SP=FB  PC=F621
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 B8 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 16 18 FF 10 00 0C   00 00 00 00 00 0A 18 05   BF FA 1F FB 6A FB FD F9   29 F3 20 F6 3E F6 DB F1
```

- **What:** The end of the function `GuardInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

### `GuardShow` in `guard.c`

The program runs through lines that you know. Type `stepWhile pc!=f330` to go on.

#### Step 7 of 64, `guard.c` line 89: `g_guard = g_time & 1;`

```text
> stepWhile pc!=f338      frame 63  line 14  cycle 53
F330  lda g_time
F333  and #$01
F335  sta g_guard
A=01  X=00  Y=00  SP=F5  PC=F338
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 00 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02*01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA BF FA FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `g_time & 1` into `g_guard`. `g_guard`: Number of the guard whose turn it is. `g_time`: Counts all frames.
- **RAM:** `g_guard` at `$BE` was 0 and is now **1**.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 91.

#### Step 8 of 64, `guard.c` line 90: `g_guard_x = g_xs[g_guard];`

```text
> stepWhile pc!=f341      frame 63  line 14  cycle 65
F338  ldy g_guard
F33B  lda g_xs,y
F33E  sta g_guard_x
A=90  X=00  Y=01  SP=F5  PC=F341
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08*90 00 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA BF FA FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `g_xs[g_guard]` into `g_guard_x`. `g_guard_x`: Left edge of the guard on screen. `g_xs`: Column of each guard. `g_guard`: Number of the guard whose turn it is.
- **RAM:** `g_guard_x` at `$94` was 0 and is now **144**.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 127.

#### Step 9 of 64, `guard.c` line 91: `g_guard_y = g_ys[g_guard];`

```text
> stepWhile pc!=f34a      frame 63  line 15  cycle 1
F341  ldy g_guard
F344  lda g_ys,y
F347  sta g_guard_y
A=08  X=00  Y=01  SP=F5  PC=F34A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90*08 00 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA BF FA FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `g_ys[g_guard]` into `g_guard_y`. `g_guard_y`: Top row of the guard on screen. `g_ys`: Row of each guard. `g_guard`: Number of the guard whose turn it is.
- **RAM:** `g_guard_y` at `$95` was 0 and is now **8**.
- **Picture:** The beam is in line 15 after the vertical sync, in the dark part at the left.

#### Step 10 of 64, `guard.c` line 92: `g_guard_art = g_fear ? ART_AFRAID : ART_GUARD;`

```text
> stepWhile pc!=f359      frame 63  line 15  cycle 14
F34A  lda g_fear
F34D  beq $f354
F354  lda #$20
F356  sta g_guard_art
A=20  X=00  Y=01  SP=F5  PC=F359
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08*20 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA BF FA FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `g_fear ? ART_AFRAID : ART_GUARD` into `g_guard_art`. `g_guard_art`: First line of the picture of the guard in g_art. `g_fear`: Frames in which the guards are afraid, or 0. `ART_AFRAID` is `48`: A guard that is afraid. `ART_GUARD` is `32`: A guard.
- **RAM:** `g_guard_art` at `$96` was 0 and is now **32**.
- **Picture:** The beam is in line 15 after the vertical sync, in the dark part at the left.

#### Step 11 of 64, `guard.c` line 93: `g_guard_art += g_time & 8;`

```text
> stepWhile pc!=f365      frame 63  line 15  cycle 30
F359  lda g_time
F35C  and #$08
F35E  clc
F35F  adc g_guard_art
F362  sta g_guard_art
A=28  X=00  Y=01  SP=F5  PC=F365
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08*28 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA BF FA FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Adds `g_time & 8` to `g_guard_art`. `g_guard_art`: First line of the picture of the guard in g_art. `g_time`: Counts all frames.
- **RAM:** `g_guard_art` at `$96` was 32 and is now **40**.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 22.

#### Step 12 of 64, `guard.c` line 94: `g_guard_color = FindColor();`

```text
> stepWhile pc!=f3ca      frame 63  line 15  cycle 36
F365  jsr FindColor
A=28  X=00  Y=01  SP=F3  PC=F3CA
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA*67*F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `FindColor()` into `g_guard_color`. `g_guard_color`: Color of the guard on screen. `FindColor`: Finds the color of the guard.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 40.

### `FindColor` in `guard.c`

#### Step 13 of 64, `guard.c` line 81: `if (!g_fear)`

```text
> stepWhile pc!=f3cf      frame 63  line 15  cycle 42
F3CA  lda g_fear
F3CD  bne $f3d7
A=00  X=00  Y=01  SP=F3  PC=F3CF
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Is `!g_fear` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 58.

#### Step 14 of 64, `guard.c` line 82: `return g_colors[g_guard];`

```text
> stepWhile pc!=f368      frame 63  line 15  cycle 58
F3CF  ldy g_guard
F3D2  tax
F3D3  lda g_colors,y
F3D6  rts
A=5A  X=00  Y=01  SP=F5  PC=F368
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 00   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `g_colors[g_guard]`. `g_colors`: Color of each guard. `g_guard`: Number of the guard whose turn it is.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 106.

#### Step 15 of 64, `guard.c` line 94: `g_guard_color = FindColor();`

```text
> stepWhile pc!=f36b      frame 63  line 15  cycle 62
F368  sta g_guard_color
A=5A  X=00  Y=01  SP=F5  PC=F36B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28*5A   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `FindColor()` into `g_guard_color`. `g_guard_color`: Color of the guard on screen. `FindColor`: Finds the color of the guard.
- **RAM:** `g_guard_color` at `$97` was 0 and is now **90**.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 118.

#### Step 16 of 64, `guard.c` line 95: `}`

```text
> stepWhile pc!=f600      frame 63  line 15  cycle 68
F36B  rts
A=5A  X=00  Y=01  SP=F7  PC=F600
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8 00 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** The end of the function `GuardShow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 136.

### `CoinShow` in `coin.c`

The program runs through lines that you know. Type `stepWhile pc!=f1fb` to go on.

#### Step 17 of 64, `coin.c` line 82: `g_coin_size = SIZE_COIN;`

```text
> stepWhile pc!=f200      frame 63  line 16  cycle 4
F1FB  lda #$20
F1FD  sta g_coin_size
A=20  X=00  Y=01  SP=F5  PC=F200
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8*20 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 67 F3 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `SIZE_COIN` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `SIZE_COIN` is `0x20`: Width of a coin, a value for NUSIZ0.
- **RAM:** `g_coin_size` at `$9A` was 0 and is now **32**.
- **Picture:** The beam is in line 16 after the vertical sync, in the dark part at the left.

#### Step 18 of 64, `coin.c` line 83: `if (g_coins == COIN_DIAMOND)`

```text
> stepWhile pc!=f20c      frame 63  line 16  cycle 13
F200  lda g_coins
F203  cmp #$01
F205  bne $f20c
A=09  X=00  Y=01  SP=F5  PC=F20C
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8 20 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 67 F3 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** Is `g_coins == COIN_DIAMOND` true? Then the next part runs. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 16 after the vertical sync, in the dark part at the left.

#### Step 19 of 64, `coin.c` line 85: `else if (IsMagic())`

```text
> stepWhile pc!=f253      frame 63  line 16  cycle 19
F20C  jsr IsMagic
A=09  X=00  Y=01  SP=F3  PC=F253
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8 20 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA*0E*F2 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** If not, one more question: is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 16 after the vertical sync, in the dark part at the left.

### `IsMagic` in `coin.c`

#### Step 20 of 64, `coin.c` line 49: `return g_coins == 6 || g_coins == 3;`

```text
> stepWhile pc!=f20f      frame 63  line 16  cycle 41
F253  lda g_coins
F256  cmp #$06
F258  beq $f262
F25A  cmp #$03
F25C  beq $f262
F25E  ldx #$00
F260  txa
F261  rts
A=00  X=00  Y=01  SP=F5  PC=F20F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8 20 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 0E F2 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `g_coins == 6 || g_coins == 3`. `g_coins`: Coins that are left in this level.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 16 after the vertical sync, at pixel 55.

#### Step 21 of 64, `coin.c` line 85: `else if (IsMagic())`

```text
> stepWhile pc!=f223      frame 63  line 16  cycle 46
F20F  tax
F210  beq $f223
A=00  X=00  Y=01  SP=F5  PC=F223
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8 20 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 0E F2 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** If not, one more question: is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 16 after the vertical sync, at pixel 70.

#### Step 22 of 64, `coin.c` line 87: `}`

```text
> stepWhile pc!=f603      frame 63  line 16  cycle 52
F223  rts
A=00  X=00  Y=01  SP=F7  PC=F603
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 90 08 28 5A   00 C8 20 00 F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3D 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 0E F2 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** The end of the function `CoinShow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 16 after the vertical sync, at pixel 88.

### `CheckHits` in `main.c`

The program runs through lines that you know. Type `stepWhile pc!=f581` to go on.

#### Step 23 of 64, `main.c` line 83: `if (TIA.cxm0p & COIN_TOUCHES)`

```text
> stepWhile pc!=f58a      frame 63  line 225  cycle 63
F581  lda cxm0p
F583  and #$40
F585  beq $f58a
A=00  X=58  Y=0B  SP=F7  PC=F58A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB FE F0   AA F5 26 F6 3E F6 DB F1
```

- **What:** Is `TIA.cxm0p & COIN_TOUCHES` true? Then the next part runs. `TIA.cxm0p` remembers what the shot of the first sprite has touched. `COIN_TOUCHES` is `0x40`: Bit of CXM0P: the runner touches the coin.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 121.

#### Step 24 of 64, `main.c` line 85: `if ((TIA.cxppmm & GUARD_TOUCHES) && GuardTouch())`

```text
> stepWhile pc!=f599      frame 63  line 225  cycle 71
F58A  lda cxppmm
F58C  and #$80
F58E  beq $f599
A=00  X=58  Y=0B  SP=F7  PC=F599
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB FE F0   AA F5 26 F6 3E F6 DB F1
```

- **What:** Is `(TIA.cxppmm & GUARD_TOUCHES) && GuardTouch()` true? Then the next part runs. `TIA.cxppmm` has bit 7 on if both sprites have touched. `GUARD_TOUCHES` is `0x80`: Bit of CXPPMM: the runner touches the guard. `GuardTouch`: Checks what happens when the runner touches the guard that was shown.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 145.

#### Step 25 of 64, `main.c` line 87: `return (TIA.cxm0p & COIN_TOUCHES) | (TIA.cxppmm & GUARD_TOUCHES);`

```text
> stepWhile pc!=f5a7      frame 63  line 226  cycle 13
F599  lda cxm0p
F59B  and #$40
F59D  sta ptr1
F59F  lda cxppmm
F5A1  ldx #$00
F5A3  and #$80
F5A5  ora ptr1
A=00  X=00  Y=0B  SP=F7  PC=F5A7
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00*00 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB FE F0   AA F5 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `(TIA.cxm0p & COIN_TOUCHES) | (TIA.cxppmm & GUARD_TOUCHES)`. `TIA.cxm0p` remembers what the shot of the first sprite has touched. `TIA.cxppmm` has bit 7 on if both sprites have touched. `COIN_TOUCHES` is `0x40`: Bit of CXM0P: the runner touches the coin. `GUARD_TOUCHES` is `0x80`: Bit of CXPPMM: the runner touches the guard.
- **RAM:** `ptr1` at `$A4` was 139 and is now **0**.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

#### Step 26 of 64, `main.c` line 88: `}`

```text
> stepWhile pc!=f5ab      frame 63  line 226  cycle 19
F5A7  rts
A=00  X=00  Y=0B  SP=F9  PC=F5AB
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 00 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB FE F0   AA F5 26 F6 3E F6 DB F1
```

- **What:** The end of the function `CheckHits`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

### `GuardUpdate` in `guard.c`

The program runs through lines that you know. Type `stepWhile pc!=f36c` to go on.

#### Step 27 of 64, `guard.c` line 210: `if (g_fear)`

```text
> stepWhile pc!=f374      frame 63  line 231  cycle 58
F36C  lda g_fear
F36F  beq $f374
A=00  X=01  Y=03  SP=F9  PC=F374
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 47 48 03 08   09 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA B3 F6 F6 F7 2C F8   B0 F5 26 F6 3E F6 DB F1
```

- **What:** Is `g_fear` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 106.

#### Step 28 of 64, `guard.c` line 212: `Load();`

```text
> stepWhile pc!=f50d      frame 63  line 231  cycle 64
F374  jsr Load
A=00  X=01  Y=03  SP=F7  PC=F50D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 47 48 03 08   09 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA B3 F6 F6 F7 2C F8  *76*F3 26 F6 3E F6 DB F1
```

- **What:** Calls the function `Load`: Gets the place of the guard for its walk. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 124.

The program runs through lines that you know. Type `stepWhile pc!=f377` to go on.

#### Step 29 of 64, `guard.c` line 213: `TakeAim();`

```text
> stepWhile pc!=f3ed      frame 63  line 232  cycle 36
F377  jsr TakeAim
A=02  X=01  Y=01  SP=F7  PC=F3ED
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 90 08 02 08   09 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA B3 F6 F6 F7 2C F8  *79 F3 26 F6 3E F6 DB F1
```

- **What:** Calls the function `TakeAim`: Decides where the guard wants to go. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 40.

The program runs through lines that you know. Type `stepWhile pc!=f37a` to go on.

#### Step 30 of 64, `guard.c` line 214: `Step();`

```text
> stepWhile pc!=f501      frame 63  line 233  cycle 4
F37A  jsr Step
A=48  X=01  Y=01  SP=F7  PC=F501
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 47
$C0  48 00 00 00 00 00 00 00   00 00 00 00 90 08 02 08   09 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA B3 F6 F6 F7 2C F8  *7C F3 26 F6 3E F6 DB F1
```

- **What:** Calls the function `Step`: Moves the guard one step. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

### `IsOdd` in `guard.c`

The program runs through lines that you know. Type `stepWhile pc!=f465` to go on.

#### Step 31 of 64, `guard.c` line 146: `return g_fear || !(Random() & SURPRISE);`

```text
> stepWhile pc!=f725      frame 63  line 234  cycle 3
F465  lda g_fear
F468  bne $f475
F46A  jsr Random
A=00  X=01  Y=01  SP=F1  PC=F725
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 47
$C0  48 00 00 00 00 00 00 00   00 00 00 00 90 08 02 08   09 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA*6C*F4 CF F4 09 F5   7C F3 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `g_fear || !(Random() & SURPRISE)`. `g_fear`: Frames in which the guards are afraid, or 0. `Random`: Makes the next random number. `SURPRISE` is `7`: At one corner of eight, a guard takes a way nobody expects.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f46d` to go on.

#### Step 32 of 64, `guard.c` line 146: `return g_fear || !(Random() & SURPRISE);`

```text
> stepWhile pc!=f4d0      frame 63  line 234  cycle 68
F46D  and #$07
F46F  beq $f475
F471  ldx #$00
F473  txa
F474  rts
A=00  X=00  Y=01  SP=F5  PC=F4D0
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 47
$C0  48 00 00 00 00 00 00 00   00 00 00 00 90 08 02 08   09 3E A7 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA 6C F4 CF F4 09 F5   7C F3 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `g_fear || !(Random() & SURPRISE)`. `g_fear`: Frames in which the guards are afraid, or 0. `Random`: Makes the next random number. `SURPRISE` is `7`: At one corner of eight, a guard takes a way nobody expects.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 136.

The program runs through lines that you know. Type `stepWhile pc!=f37d` to go on.

#### Step 33 of 64, `guard.c` line 215: `Save();`

```text
> stepWhile pc!=f529      frame 63  line 241  cycle 24
F37D  jmp Save
A=8F  X=01  Y=03  SP=F9  PC=F529
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 90 08 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 01 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 47
$C0  48 03 02 03 02 00 01 49   00 01 00 00 8F 08 03 02   01 3E A7 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA B3 F6 FC F4 09 F5   7C F3 26 F6 3E F6 DB F1
```

- **What:** Calls the function `Save`: Keeps the place of the guard after its walk. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 241 after the vertical sync, at pixel 4.

---

**Put a magic coin onto the runner.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> stepWhile pc!=f0ec  KernelPlace
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $98 #75  g_coin_x = 75
> ram $99 #75  g_coin_y = 75
> ram $b6 #6  g_coins = 6
> stepWhile pc!=f587  here the steps begin
```

#### Step 34 of 64, `main.c` line 84: `CoinTake();`

```text
> stepWhile pc!=f224      frame 63  line 225  cycle 68
F587  jsr CoinTake
A=40  X=58  Y=0B  SP=F5  PC=F224
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB*89*F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `CoinTake`: Gives the coin to the runner. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 136.

### `CoinTake` in `coin.c`

#### Step 35 of 64, `coin.c` line 90: `ScoreAdd(g_coins == COIN_DIAMOND ? DIAMOND_POINTS : COIN_POINTS);`

```text
> stepWhile pc!=f857      frame 63  line 226  cycle 9
F224  lda g_coins
F227  cmp #$01
F229  bne $f230
F230  lda #$10
F232  jsr ScoreAdd
A=10  X=58  Y=0B  SP=F3  PC=F857
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA*34*F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `ScoreAdd`: Adds points. It gets `g_coins == COIN_DIAMOND ? DIAMOND_POINTS : COIN_POINTS`. After that, the program goes on here. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level. `DIAMOND_POINTS` is `0x50`: Points for the diamond. `COIN_POINTS` is `0x10`: Points for a coin.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f235` to go on.

#### Step 36 of 64, `coin.c` line 91: `SoundPlay(g_coins == COIN_DIAMOND ? SOUND_DIAMOND : SOUND_COIN);`

```text
> stepWhile pc!=f9fb      frame 63  line 227  cycle 58
F235  lda g_coins
F238  cmp #$01
F23A  beq $f23e
F23C  lda #$00
F23E  jsr SoundPlay
A=00  X=00  Y=00  SP=F3  PC=F9FB
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 10   BF FA 66 F8*40 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `g_coins == COIN_DIAMOND ? SOUND_DIAMOND : SOUND_COIN`. After that, the program goes on here. `g_coins`: Coins that are left in this level. `COIN_DIAMOND` is `1`: The last coin of a level. `SOUND_DIAMOND` is `1`: The diamond. `SOUND_COIN` is `0`: A coin.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 106.

The program runs through lines that you know. Type `stepWhile pc!=f241` to go on.

#### Step 37 of 64, `coin.c` line 92: `if (IsMagic())`

```text
> stepWhile pc!=f253      frame 63  line 229  cycle 26
F241  jsr IsMagic
A=08  X=00  Y=00  SP=F3  PC=F253
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9*43 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 10.

The program runs through lines that you know. Type `stepWhile pc!=f266` to go on.

#### Step 38 of 64, `coin.c` line 50: `}`

```text
> stepWhile pc!=f244      frame 63  line 229  cycle 45
F266  rts
A=01  X=00  Y=00  SP=F5  PC=F244
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 43 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** The end of the function `IsMagic`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 67.

#### Step 39 of 64, `coin.c` line 92: `if (IsMagic())`

```text
> stepWhile pc!=f247      frame 63  line 229  cycle 49
F244  tax
F245  beq $f24a
A=01  X=01  Y=00  SP=F5  PC=F247
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 43 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 79.

#### Step 40 of 64, `coin.c` line 93: `GuardScare();`

```text
> stepWhile pc!=f380      frame 63  line 229  cycle 55
F247  jsr GuardScare
A=01  X=01  Y=00  SP=F3  PC=F380
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9*49 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `GuardScare`: Makes the guards afraid for some seconds. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 97.

### `GuardScare` in `guard.c`

#### Step 41 of 64, `guard.c` line 219: `g_fear = FEAR_TIME;`

```text
> stepWhile pc!=f385      frame 63  line 229  cycle 61
F380  lda #$ec
F382  sta g_fear
A=EC  X=01  Y=00  SP=F3  PC=F385
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06*EC   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 49 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Puts `FEAR_TIME` into `g_fear`. `g_fear`: Frames in which the guards are afraid, or 0. `FEAR_TIME` is `236`: Turns in which the guards are afraid.
- **RAM:** `g_fear` at `$B7` was 0 and is now **236**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 115.

#### Step 42 of 64, `guard.c` line 220: `}`

```text
> stepWhile pc!=f24a      frame 63  line 229  cycle 67
F385  rts
A=EC  X=01  Y=00  SP=F5  PC=F24A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 EC   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 49 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** The end of the function `GuardScare`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 133.

#### Step 43 of 64, `coin.c` line 94: `--g_coins;`

```text
> stepWhile pc!=f24d      frame 63  line 229  cycle 73
F24A  dec g_coins
A=EC  X=01  Y=00  SP=F5  PC=F24D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B 4B 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00*05 EC   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 49 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Takes 1 away from `g_coins`. `g_coins`: Coins that are left in this level.
- **RAM:** `g_coins` at `$B6` was 6 and is now **5**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 151.

#### Step 44 of 64, `coin.c` line 95: `g_coin_y = ROW_HIDDEN;`

```text
> stepWhile pc!=f252      frame 63  line 230  cycle 3
F24D  lda #$c8
F24F  sta g_coin_y
A=C8  X=01  Y=00  SP=F5  PC=F252
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B*C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05 EC   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 49 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Puts `ROW_HIDDEN` into `g_coin_y`. `g_coin_y`: Top row of the coin, or ROW_HIDDEN. `ROW_HIDDEN` is `200`: Row that hides the coin.
- **RAM:** `g_coin_y` at `$99` was 75 and is now **200**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 45 of 64, `coin.c` line 96: `}`

```text
> stepWhile pc!=f58a      frame 63  line 230  cycle 9
F252  rts
A=C8  X=01  Y=00  SP=F7  PC=F58A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 90 08 28 5A   4B C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05 EC   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 10   00 00 00 03 00 00 00 00
$E0  D9 00 08 0A FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA FD F9 49 F2 89 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** The end of the function `CoinTake`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f3d7` to go on.

#### Step 46 of 64, `guard.c` line 83: `if (g_fear < FEAR_ENDS && (g_time & 8))`

```text
> stepWhile pc!=f3ea      frame 64  line 7  cycle 42
F3D7  ldx #$00
F3D9  lda g_fear
F3DC  cmp #$3c
F3DE  bcs $f3ea
A=EC  X=00  Y=00  SP=F3  PC=F3EA
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 08 08 38 5A   4B C8 20 0B F0 00 00 00
$A0  00 00 00 00 A7 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05 EC   08 90 08 08 02 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 18 68 01 00   00 3E EB 00 03 03 04 10   00 00 00 03 00 00 00 00
$E0  D9 00 07 09 FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA 7D F2 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Is `g_fear < FEAR_ENDS && (g_time & 8)` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0. `FEAR_ENDS` is `60`: Frames in which the fear ends. `g_time`: Counts all frames.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 58.

#### Step 47 of 64, `guard.c` line 85: `return COLOR_AFRAID;`

```text
> stepWhile pc!=f3ec      frame 64  line 7  cycle 44
F3EA  lda #$9c
A=9C  X=00  Y=00  SP=F3  PC=F3EC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 08 08 38 5A   4B C8 20 0B F0 00 00 00
$A0  00 00 00 00 A7 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05 EC   08 90 08 08 02 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 18 68 01 00   00 3E EB 00 03 03 04 10   00 00 00 03 00 00 00 00
$E0  D9 00 07 09 FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA 7D F2 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `COLOR_AFRAID`. `COLOR_AFRAID` is `0x9C`: Color of a guard that is afraid.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 64.

#### Step 48 of 64, `guard.c` line 86: `}`

```text
> stepWhile pc!=f368      frame 64  line 7  cycle 50
F3EC  rts
A=9C  X=00  Y=00  SP=F5  PC=F368
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 08 08 38 5A   4B C8 20 0B F0 00 00 00
$A0  00 00 00 00 A7 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05 EC   08 90 08 08 02 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 18 68 01 00   00 3E EB 00 03 03 04 10   00 00 00 03 00 00 00 00
$E0  D9 00 07 09 FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA 7D F2 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** The end of the function `FindColor`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 82.

The program runs through lines that you know. Type `stepWhile pc!=f371` to go on.

#### Step 49 of 64, `guard.c` line 211: `--g_fear;`

```text
> stepWhile pc!=f374      frame 64  line 231  cycle 63
F371  dec g_fear
A=EC  X=01  Y=03  SP=F9  PC=F374
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 38 9C   4B C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05*EB   08 90 08 08 02 02 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 47 48 03 08   09 3F EB 00 03 03 04 10   00 00 00 03 00 00 00 00
$E0  D9 00 07 09 FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA B3 F6 F6 F7 2C F8   B0 F5 26 F6 3E F6 DB F1
```

- **What:** Takes 1 away from `g_fear`. `g_fear`: Frames in which the guards are afraid, or 0.
- **RAM:** `g_fear` at `$B7` was 236 and is now **235**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 121.

The program runs through lines that you know. Type `stepWhile pc!=f479` to go on.

#### Step 50 of 64, `guard.c` line 147: `}`

```text
> stepWhile pc!=f4d0      frame 64  line 234  cycle 5
F479  rts
A=01  X=00  Y=00  SP=F5  PC=F4D0
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 38 9C   4B C8 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 05 EB   08 90 08 08 02 02 00 47
$C0  48 00 00 00 00 00 00 00   00 00 00 00 08 08 02 08   09 3F EB 00 03 03 04 10   00 00 00 03 00 00 00 00
$E0  D9 00 07 09 FF 10 00 0C   00 00 00 00 00 0A 00 00   BF FA B3 F6 CF F4 09 F5   7C F3 26 F6 3E F6 DB F1
```

- **What:** The end of the function `IsOdd`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

---

**Touch a guard that is afraid.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> stepWhile pc!=f2d1  FrameBegin
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $b7 #100  g_fear = 100
> ram $b8 #72  g_xs = 72
> ram $ba #72  g_ys = 72
> ram $b9 #72  g_xs[1] = 72
> ram $bb #72  g_ys[1] = 72
> stepWhile pc!=f386  here the steps begin
```

### `GuardTouch` in `guard.c`

#### Step 51 of 64, `guard.c` line 223: `if (!g_fear)`

```text
> stepWhile pc!=f38f      frame 63  line 226  cycle 7
F386  lda g_fear
F389  bne $f38f
A=64  X=58  Y=0B  SP=F5  PC=F38F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 48 48 48 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Is `!g_fear` true? Then the next part runs. `g_fear`: Frames in which the guards are afraid, or 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

#### Step 52 of 64, `guard.c` line 225: `GoHome();`

```text
> stepWhile pc!=f3a0      frame 63  line 226  cycle 13
F38F  jsr GoHome
A=64  X=58  Y=0B  SP=F3  PC=F3A0
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 48 48 48 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA*91*F3 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `GoHome`: Sends the guard whose turn it is to its start. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f392` to go on.

#### Step 53 of 64, `guard.c` line 226: `ScoreAdd(GUARD_POINTS);`

```text
> stepWhile pc!=f857      frame 63  line 227  cycle 8
F392  lda #$50
F394  jsr ScoreAdd
A=50  X=00  Y=01  SP=F3  PC=F857
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 90 48 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA*96 F3 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `ScoreAdd`: Adds points. It gets `GUARD_POINTS`. After that, the program goes on here. `GUARD_POINTS` is `0x50`: Points for a guard.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f397` to go on.

#### Step 54 of 64, `guard.c` line 227: `SoundPlay(SOUND_GUARD);`

```text
> stepWhile pc!=f9fb      frame 63  line 228  cycle 49
F397  lda #$02
F399  jsr SoundPlay
A=02  X=00  Y=00  SP=F3  PC=F9FB
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 90 48 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 50   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 50   BF FA 66 F8*9B F3 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_GUARD`. After that, the program goes on here. `SOUND_GUARD` is `2`: A guard has to go home.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f39c` to go on.

#### Step 55 of 64, `guard.c` line 228: `return 0;`

```text
> stepWhile pc!=f39f      frame 63  line 230  cycle 15
F39C  ldx #$00
F39E  txa
A=00  X=00  Y=02  SP=F5  PC=F39F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 90 48 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 50   00 00 00 03 00 00 00 00
$E0  D9 00 14 06 01 10 00 0C   00 00 00 00 00 0A 00 02   BF FA FD F9 9B F3 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 56 of 64, `guard.c` line 229: `}`

```text
> stepWhile pc!=f593      frame 63  line 230  cycle 21
F39F  rts
A=00  X=00  Y=02  SP=F7  PC=F593
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 90 48 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 50   00 00 00 03 00 00 00 00
$E0  D9 00 14 06 01 10 00 0C   00 00 00 00 00 0A 00 02   BF FA FD F9 9B F3 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** The end of the function `GuardTouch`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 57 of 64, `main.c` line 85: `if ((TIA.cxppmm & GUARD_TOUCHES) && GuardTouch())`

```text
> stepWhile pc!=f599      frame 63  line 230  cycle 26
F593  tax
F594  beq $f599
A=00  X=00  Y=02  SP=F7  PC=F599
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 38 9C   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 B9 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 64   48 90 48 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 50   00 00 00 03 00 00 00 00
$E0  D9 00 14 06 01 10 00 0C   00 00 00 00 00 0A 00 02   BF FA FD F9 9B F3 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Is `(TIA.cxppmm & GUARD_TOUCHES) && GuardTouch()` true? Then the next part runs. `TIA.cxppmm` has bit 7 on if both sprites have touched. `GUARD_TOUCHES` is `0x80`: Bit of CXPPMM: the runner touches the guard. `GuardTouch`: Checks what happens when the runner touches the guard that was shown.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 10.

---

**Let the fear come to its end.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> stepWhile pc!=f0f8  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $b7 #40  g_fear = 40
> ram $d1 #7  g_time = 7
> stepWhile pc!=f3e7  here the steps begin
```

#### Step 58 of 64, `guard.c` line 84: `return COLOR_BLINK;`

```text
> stepWhile pc!=f368      frame 64  line 7  cycle 53
F3E7  lda #$0e
F3E9  rts
A=0E  X=00  Y=00  SP=F5  PC=F368
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 38 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 BC 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 27   08 90 08 09 02 02 00 47
$C0  48 03 02 03 02 00 01 49   00 03 00 03 30 58 01 01   02 08 5E 00 03 03 04 00   00 00 00 03 00 00 00 00
$E0  D9 00 14 16 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA 7D F2 67 F3 FF F5   0E F6 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `COLOR_BLINK`. `COLOR_BLINK` is `0x0E`: Color of a guard when the fear ends.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 91.

---

**Only the diamond is left.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> stepWhile pc!=f0f8  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $b6 #1  g_coins = 1
> stepWhile pc!=f207  here the steps begin
```

#### Step 59 of 64, `coin.c` line 84: `g_coin_size = SIZE_DIAMOND;`

```text
> stepWhile pc!=f209      frame 64  line 11  cycle 16
F207  lda #$30
A=30  X=00  Y=00  SP=F5  PC=F209
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 28 46   41 4B 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 00   08 8F 08 08 02 03 00 47
$C0  48 03 02 03 02 00 01 49   00 01 00 00 38 48 01 08   09 3E CD 00 03 03 04 00   00 00 00 03 00 00 00 00
$E0  D9 00 14 16 FF 10 00 0C   00 00 00 00 00 0A 00 03   B3 F6 8E F2 67 F3 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `SIZE_DIAMOND` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `SIZE_DIAMOND` is `0x30`: Width of the diamond.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 11 after the vertical sync, in the dark part at the left.

#### Step 60 of 64, `coin.c` line 85: `else if (IsMagic())`

```text
> stepWhile pc!=f220      frame 64  line 11  cycle 19
F209  jmp $f220
A=30  X=00  Y=00  SP=F5  PC=F220
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 28 46   41 4B 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 00   08 8F 08 08 02 03 00 47
$C0  48 03 02 03 02 00 01 49   00 01 00 00 38 48 01 08   09 3E CD 00 03 03 04 00   00 00 00 03 00 00 00 00
$E0  D9 00 14 16 FF 10 00 0C   00 00 00 00 00 0A 00 03   B3 F6 8E F2 67 F3 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** If not, one more question: is `IsMagic()` true? Then the next part runs. `IsMagic`: Checks if the coin is a magic one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 11 after the vertical sync, in the dark part at the left.

#### Step 61 of 64, `coin.c` line 86: `g_coin_size = g_time & 4 ? SIZE_COIN : SIZE_MAGIC;`

```text
> stepWhile pc!=f223      frame 64  line 11  cycle 23
F220  sta g_coin_size
A=30  X=00  Y=00  SP=F5  PC=F223
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 28 46   41 4B*30 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 00   08 8F 08 08 02 03 00 47
$C0  48 03 02 03 02 00 01 49   00 01 00 00 38 48 01 08   09 3E CD 00 03 03 04 00   00 00 00 03 00 00 00 00
$E0  D9 00 14 16 FF 10 00 0C   00 00 00 00 00 0A 00 03   B3 F6 8E F2 67 F3 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `g_time & 4 ? SIZE_COIN : SIZE_MAGIC` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `g_time`: Counts all frames. `SIZE_COIN` is `0x20`: Width of a coin, a value for NUSIZ0. `SIZE_MAGIC` is `0x10`: Width of a magic coin, every now and then.
- **RAM:** `g_coin_size` at `$9A` was 32 and is now **48**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 1.

---

**Six coins are left. The next one is magic.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> stepWhile pc!=f0f8  KernelDraw
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $b6 #6  g_coins = 6
> stepWhile pc!=f212  here the steps begin
```

#### Step 62 of 64, `coin.c` line 86: `g_coin_size = g_time & 4 ? SIZE_COIN : SIZE_MAGIC;`

```text
> stepWhile pc!=f223      frame 64  line 11  cycle 72
F212  lda g_time
F215  and #$04
F217  beq $f21e
F219  lda #$20
F21B  jmp $f220
F220  sta g_coin_size
A=20  X=01  Y=00  SP=F5  PC=F223
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 08 08 28 46   43 4B 20 0B F0 00 00 00
$A0  00 00 00 00 09 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 06 00   08 8F 08 08 02 03 00 47
$C0  48 03 02 03 02 00 01 49   00 01 00 00 38 48 01 08   09 3E CD 00 03 03 04 00   00 00 00 03 00 00 00 00
$E0  D9 00 14 16 FF 10 00 0C   00 00 00 00 00 0A 00 03   B3 F6 8E F2 0E F2 02 F6   0E F6 26 F6 3E F6 DB F1
```

- **What:** Puts `g_time & 4 ? SIZE_COIN : SIZE_MAGIC` into `g_coin_size`. `g_coin_size`: Width of the coin, a value for NUSIZ0. `g_time`: Counts all frames. `SIZE_COIN` is `0x20`: Width of a coin, a value for NUSIZ0. `SIZE_MAGIC` is `0x10`: Width of a magic coin, every now and then.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 148.

---

**Put the guard onto the runner.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f559  StartGame
> stepWhile pc!=f0ec  KernelPlace
> joy0Fire 1  button is not held any more
> ram $dd #0  g_ready = 0
> ram $94 #72  g_guard_x = 72
> ram $95 #72  g_guard_y = 72
> stepWhile pc!=f38b  here the steps begin
```

#### Step 63 of 64, `guard.c` line 224: `return 1;`

```text
> stepWhile pc!=f593      frame 63  line 226  cycle 16
F38B  tax
F38C  lda #$01
F38E  rts
A=01  X=00  Y=0B  SP=F7  PC=F593
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB 92 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f596` to go on.

#### Step 64 of 64, `main.c` line 86: `RunnerCatch();`

```text
> stepWhile pc!=f7ae      frame 63  line 226  cycle 26
F596  jsr RunnerCatch
A=01  X=01  Y=0B  SP=F5  PC=F7AE
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 48 48 28 5A   00 C8 20 0B F0 00 00 00
$A0  00 00 00 00 8B 00 B6 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   08 90 08 08 02 02 01 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 3E 00 00 03 03 00 00   00 00 00 03 00 00 00 00
$E0  D9 00 15 17 FF 10 00 0C   00 00 00 00 00 0A 00 03   BF FA BF FA 6A FB*98 F5   AA F5 26 F6 3E F6 DB F1
```

- **What:** Calls the function `RunnerCatch`: Catches the runner and takes one life. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 10.

---

[Back to Week 42](WEEK42.md) | [All weeks](../README.md#syllabus)

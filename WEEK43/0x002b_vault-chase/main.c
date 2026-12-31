/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "coin.h"
#include "decimal.h"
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
/** Frames in which the number of the level is shown. */
#define LEVEL_TIME 90
/** Highest number of a level. After it, 99 comes again. */
#define LEVEL_LAST 0x99
/** Bit of CXPPMM: the runner touches the guard. */
#define GUARD_TOUCHES 0x80
/** Bit of CXM0P: the runner touches the coin. */
#define COIN_TOUCHES 0x40
/** Color of the text. */
#define COLOR_TEXT 0x0E

/**
 * @brief Puts all back to the start, and lets the player get ready.
 */
static void StartRunner(void) {
    RunnerInit();
    GuardInit();
    g_ready = LEVEL_TIME;
}

/**
 * @brief Starts the next level.
 */
static void StartLevel(void) {
    if (g_level != LEVEL_LAST) {
        g_decimal = g_level;
        g_level = DecimalAdd(1);
    }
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
 * @brief Writes the number of the level.
 */
static void ShowLevel(void) {
    TextWord(TEXT_LEVEL);
    g_text_place = 8;
    TextDigits(g_level);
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
 * @brief Puts the score or the number of the level on the screen.
 */
static void ShowText(void) {
    g_text_place = 0;
    if (g_ready)
        ShowLevel();
    else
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
    if (!(g_time & 15))
        SoundStep(g_time >> 4);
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
 * @brief Goes on with the level, or starts the next one.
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
    else if (g_ready)
        --g_ready;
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

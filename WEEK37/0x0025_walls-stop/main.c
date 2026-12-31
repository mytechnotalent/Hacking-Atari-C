/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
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
/** Color of the text. */
#define COLOR_TEXT 0x0E

/**
 * @brief Opens the maze and gets everything ready.
 */
static void StartLevel(void) {
    MazeInit();
    SoundPlay(SOUND_LEVEL);
    RunnerInit();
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
 * @brief Decides what happens in this frame.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET))
        StartGame();
    else
        RunnerUpdate();
}

/**
 * @brief Gets the sound and the picture ready.
 */
static void Prepare(void) {
    SoundUpdate();
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    ShowText();
    RunnerReadStick();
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

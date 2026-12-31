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
 * @brief Moves all who are in the sky.
 */
static void Run(void) {
    CatcherUpdate();
    LanesUpdate();
}

/**
 * @brief Decides what happens in this frame.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET))
        StartGame();
    else
        Run();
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
 * @brief Program entry point.
 */
void main(void) {
    FrameBeginOverscan();
    ScreenShow(SCREEN_TITLE);
    StartGame();
    for (;;)
        RunFrame();
}

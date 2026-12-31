/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "catcher.h"
#include "decimal.h"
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
/** Frames in which the number of the level is shown. */
#define LEVEL_TIME 90
/** Highest number of a level. After it, 99 comes again. */
#define LEVEL_LAST 0x99
/** Bit of CXPPMM: the catcher touches a star or a rock. */
#define THING_TOUCHES 0x80
/** Color of the text. */
#define COLOR_TEXT 0x0E
/** Color of the sky in the first level. */
#define COLOR_SKY 0x80

/**
 * @brief Puts the catcher back, and lets the player get ready.
 */
static void StartCatcher(void) {
    CatcherInit();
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
    g_sky_color = COLOR_SKY + (g_level << 4);
    LanesInit();
    SoundPlay(SOUND_LEVEL);
    StartCatcher();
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
    TextLetter(LETTER_CATCHER);
    TextLetter(g_lives);
}

/**
 * @brief Puts the score or the number of the level on the screen.
 */
static void ShowText(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    g_text_place = 0;
    if (g_ready)
        ShowLevel();
    else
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
    if (!(g_time & 31))
        SoundStep(g_time >> 5);
}

/**
 * @brief Shows the hit catcher, and then starts again.
 */
static void ShowLoss(void) {
    CatcherShowHit();
    if (!g_hit)
        StartCatcher();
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
 * @brief Runs one frame of the time before the catcher can start.
 */
static void GetReady(void) {
    --g_ready;
    LanesFill();
}

/**
 * @brief Decides what happens in this frame.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET))
        StartGame();
    else if (g_ready)
        GetReady();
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

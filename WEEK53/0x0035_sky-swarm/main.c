/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "bomb.h"
#include "frame.h"
#include "kernel.h"
#include "random.h"
#include "saucer.h"
#include "score.h"
#include "screen.h"
#include "ship.h"
#include "sound.h"
#include "swarm.h"
#include "text.h"
#include "decimal.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01
/** Frames in which the number of the wave is shown. */
#define WAVE_TIME 90
/** Highest number of a wave. After it, 99 comes again. */
#define WAVE_LAST 0x99
/** Bit of CXM0P: the shot touches an enemy or the saucer. */
#define SHOT_TOUCHES 0x80
/** Bit of CXP0FB: a bomb touches the ship. */
#define BOMB_TOUCHES 0x40
/** Last row in which the shot can touch the saucer. */
#define SAUCER_ROWS 6
/** Color of the text. */
#define COLOR_TEXT 0x0E

/**
 * @brief Puts the ship back, and lets the player get ready.
 */
static void StartShip(void) {
    ShipInit();
    BombClear();
    SaucerInit();
    g_ready = WAVE_TIME;
}

/**
 * @brief Starts the next wave.
 */
static void StartWave(void) {
    SwarmInit();
    if (g_wave != WAVE_LAST) {
        g_decimal = g_wave;
        g_wave = DecimalAdd(1);
    }
    SoundPlay(SOUND_WAVE);
    StartShip();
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
 * @brief Writes the number of the wave.
 */
static void ShowWave(void) {
    TextWord(TEXT_WAVE);
    g_text_place = 8;
    TextDigits(g_wave);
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
 * @brief Puts the score or the number of the wave on the screen.
 */
static void ShowText(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    g_text_place = 0;
    if (g_ready)
        ShowWave();
    else
        ShowScore();
}

/**
 * @brief Checks what has touched in the last picture.
 *
 * The TIA sees each pixel that two things share, and keeps a bit
 * for it. The kernel clears these bits before each picture.
 */
static void CheckHits(void) {
    if ((TIA.cxm0p & SHOT_TOUCHES) && !g_burst) {
        if (g_shot_y <= SAUCER_ROWS && g_lanes[0])
            SaucerHit();
        else
            SwarmHit();
    }
    if (TIA.cxp0fb & BOMB_TOUCHES)
        ShipBreak();
}

/**
 * @brief Ends the game when the swarm has reached the ground.
 */
static void CheckGround(void) {
    if (g_ship_broken || !SwarmHasLanded())
        return;
    g_lives = 1;
    ShipBreak();
}

/**
 * @brief Moves everything that flies.
 */
static void Fly(void) {
    CheckHits();
    ShipUpdate();
    SwarmUpdate();
    SaucerUpdate();
    BombUpdate();
    CheckGround();
}

/**
 * @brief Shows the broken ship, and then starts again.
 */
static void ShowLoss(void) {
    ShipShowBroken();
    if (!g_ship_broken)
        StartShip();
}

/**
 * @brief Goes on with the wave, or starts the next one.
 */
static void Play(void) {
    if (g_ship_broken)
        ShowLoss();
    else if (g_swarm_count)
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
    else if (g_ready)
        --g_ready;
    else
        Play();
}

/**
 * @brief Gets the sound and the picture ready.
 */
static void Prepare(void) {
    SoundUpdate();
    ShowText();
    BombShow();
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
    while (g_lives || g_ship_broken)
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

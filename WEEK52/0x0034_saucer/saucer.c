/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "saucer.h"
#include "kernel.h"
#include "score.h"
#include "ship.h"
#include "sound.h"

/** Farthest right column of the saucer. */
#define EDGE_RIGHT 148
/** Points for the saucer. */
#define SAUCER_POINTS 0x50
/** Frames between two saucers, divided by 2. */
#define SAUCER_PAUSE 250

/** Frames until the saucer comes, divided by 2. */
static unsigned char g_pause;

void SaucerInit(void) {
    g_lanes[0] = 0;
    g_saucer_x = 0;
    g_pause = SAUCER_PAUSE;
}

/**
 * @brief Flies one step, until the edge of the screen.
 */
static void Fly(void) {
    ++g_saucer_x;
    if (g_saucer_x == EDGE_RIGHT)
        SaucerInit();
}

void SaucerUpdate(void) {
    if (g_lanes[0]) {
        Fly();
        return;
    }
    if (g_wings & 8)
        --g_pause;
    if (!g_pause)
        g_lanes[0] = 1;
}

void SaucerHit(void) {
    SaucerInit();
    ScoreAdd(SAUCER_POINTS);
    SoundPlay(SOUND_SAUCER);
    ShipBurst();
}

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

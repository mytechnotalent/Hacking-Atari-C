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

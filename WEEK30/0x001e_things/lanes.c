/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "lanes.h"
#include "kernel.h"
#include "random.h"

/** Lanes with a star, one bit for each. Bit 0 is the top lane. */
#define STAR_LANES 0x2A

/** What is in each lane, such as KIND_STAR. */
unsigned char g_lane_kinds[LANE_COUNT];
/** Column of the star or the rock in each lane. */
unsigned char g_lane_xs[LANE_COUNT];
/** Lane that is filled next, or LANE_GROUND if all are full. */
static unsigned char g_fill_lane;
/** Lanes that get a star. Bit 0 is for the next lane. */
static unsigned char g_fill_set;

void LanesFill(void) {
    if (g_fill_lane == LANE_GROUND)
        return;
    g_lane_kinds[g_fill_lane] = KIND_ROCK - (g_fill_set & 1);
    g_lane_xs[g_fill_lane] = Random() >> 1;
    g_fill_set >>= 1;
    ++g_fill_lane;
}

void LanesInit(void) {
    g_fill_lane = 0;
    g_fill_set = STAR_LANES;
}

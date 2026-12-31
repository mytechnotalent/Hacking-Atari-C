/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "swarm.h"
#include "kernel.h"

/** A lane with all three enemies. */
#define LANE_ALL 7
/** Empty rows above a new swarm. */
#define GAP_START 2

/** Enemies that are left. */
unsigned char g_swarm_count;
/** Lane that a function works with. */
static unsigned char g_lane;

/** Way from the first column to the first enemy of a lane. */
const unsigned char g_lane_shifts[] =
    {0, 0, 32, 0, 64, 0, 32, 0};
/** Copies of the sprite for the enemies of a lane. */
const unsigned char g_lane_sizes[] = {0, 0, 0, 2, 0, 4, 2, 6};

/**
 * @brief Finds the lowest lane with an enemy.
 */
static void FindEnd(void) {
    g_lane_end = SWARM_LANES + 1;
    while (g_lane_end != 1 && !g_lanes[g_lane_end - 1])
        --g_lane_end;
}

void SwarmInit(void) {
    for (g_lane = 1; g_lane != LANE_COUNT; ++g_lane)
        g_lanes[g_lane] = LANE_ALL;
    g_swarm_count = SWARM_LANES * 3;
    g_swarm_x = 40;
    g_sky_gap = GAP_START;
    FindEnd();
}

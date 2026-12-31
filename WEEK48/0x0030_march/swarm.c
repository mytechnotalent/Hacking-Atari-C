/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "swarm.h"
#include "kernel.h"
#include "sound.h"

/** A lane with all three enemies. */
#define LANE_ALL 7
/** Farthest left and right for the edge of an enemy. */
#define EDGE_LEFT 6
/** Farthest right for the left edge of an enemy. */
#define EDGE_RIGHT 146
/** Pixels that the swarm moves in one step. */
#define STEP_X 2
/** Rows that the swarm comes down at the side. */
#define STEP_DOWN 3
/** Empty rows above a new swarm. */
#define GAP_START 2
/** The value of g_wings that is added in each step. */
#define WINGS 8

/** Enemies that are left. */
unsigned char g_swarm_count;
/** Pixels to add in each step. 254 goes to the left. */
static unsigned char g_swarm_move;
/** Frames until the next step. */
static unsigned char g_swarm_wait;
/** Lane that a function works with. */
static unsigned char g_lane;
/** Row that a function works with. */
static unsigned char g_row;

/** Way from the first column to the first enemy of a lane. */
const unsigned char g_lane_shifts[] =
    {0, 0, 32, 0, 64, 0, 32, 0};
/** Copies of the sprite for the enemies of a lane. */
const unsigned char g_lane_sizes[] = {0, 0, 0, 2, 0, 4, 2, 6};
/** Way from the first column to the last enemy. */
static const unsigned char g_ends[] =
    {0, 0, 32, 32, 64, 64, 64, 64};
/** Row below each lane, without the gap. */
static const unsigned char g_rows_below[] =
    {7, 13, 19, 25, 31, 37, 43};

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
    g_swarm_move = STEP_X;
    g_sky_gap = GAP_START;
    FindEnd();
}

/**
 * @brief Finds the columns that still have an enemy.
 * @return One bit for each column.
 */
static unsigned char FindColumns(void) {
    return g_lanes[1] | g_lanes[2] | g_lanes[3] | g_lanes[4] |
           g_lanes[5] | g_lanes[6];
}

/**
 * @brief Checks if the next step would leave the screen.
 * @return 1 if the swarm has to turn around, else 0.
 */
static unsigned char IsAtEdge(void) {
    g_row = g_swarm_x;
    if (g_swarm_move == STEP_X) {
        g_row += g_ends[FindColumns()];
        return g_row >= EDGE_RIGHT;
    }
    g_row += g_lane_shifts[FindColumns()];
    return g_row < EDGE_LEFT;
}

/**
 * @brief Works out how long the swarm waits.
 *
 * Few enemies are fast.
 */
static void SetWait(void) {
    g_swarm_wait = (g_swarm_count + 7) >> 1;
}

/**
 * @brief Moves the swarm to the side, or down at the edge.
 */
static void Step(void) {
    if (IsAtEdge()) {
        g_swarm_move = 0 - g_swarm_move;
        g_sky_gap += STEP_DOWN;
        return;
    }
    g_swarm_x += g_swarm_move;
}

void SwarmUpdate(void) {
    if (g_swarm_wait) {
        --g_swarm_wait;
        return;
    }
    SetWait();
    g_wings += WINGS;
    SoundStep(g_wings >> 3);
    Step();
}

unsigned char SwarmHasLanded(void) {
    g_row = g_sky_gap + g_rows_below[g_lane_end - 1];
    return g_row > SHIP_Y - STEP_DOWN;
}

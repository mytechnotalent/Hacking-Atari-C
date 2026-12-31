/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "swarm.h"
#include "kernel.h"
#include "random.h"
#include "score.h"
#include "ship.h"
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
/** Pixels from one enemy to the next, as a power of two. */
#define COLUMN_SHIFT 5
/** Pixels to the left of an enemy that still belong to it. */
#define COLUMN_ROOM 8
/** Wave from which the swarm does not get faster. */
#define WAVE_FAST 6
/** Farthest down that a new swarm begins. */
#define GAP_MOST 16
/** The value of g_wings that is added in each step. */
#define WINGS 8

/** Enemies that are left. */
unsigned char g_swarm_count;
/** Column from which the bomb falls. */
unsigned char g_from_x;
/** Row from which the bomb falls. */
unsigned char g_from_y;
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
/** Bit of each column in a lane. */
static const unsigned char g_column_bits[] = {1, 2, 4, 0, 0, 0, 0, 0};
/** Way from the first column to the middle of each column. */
static const unsigned char g_column_xs[] = {3, 35, 67};
/** Points for an enemy of each lane. */
static const unsigned char g_points[] =
    {0, 0x30, 0x30, 0x20, 0x20, 0x10, 0x10};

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
    g_sky_gap = g_wave < 8 ? g_wave + g_wave : GAP_MOST;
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
 * Few enemies are fast, and so are later waves.
 */
static void SetWait(void) {
    g_swarm_wait = g_swarm_count + 7;
    g_swarm_wait -= g_wave < WAVE_FAST ? g_wave : WAVE_FAST;
    g_swarm_wait >>= 1;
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

/**
 * @brief Finds the lane of the shot and puts it into g_lane.
 *
 * The shot is three rows high, and there are two empty rows between
 * two lanes. So it never touches two enemies.
 */
static void FindLane(void) {
    g_lane = 1;
    g_row = g_shot_y - g_sky_gap - LANE_ROWS - 1;
    while (g_row >= LANE_ROWS && g_lane != SWARM_LANES) {
        g_row -= LANE_ROWS;
        ++g_lane;
    }
}

/**
 * @brief Finds the enemy in the column of the shot.
 * @return The bit of the enemy.
 */
static unsigned char FindEnemy(void) {
    g_row = g_shot_x - g_swarm_x + COLUMN_ROOM;
    return g_column_bits[g_row >> COLUMN_SHIFT];
}

/**
 * @brief Takes one enemy out of the lane g_lane.
 * @param enemy Bit of the enemy.
 */
static void __fastcall__ TakeEnemy(unsigned char enemy) {
    g_lanes[g_lane] ^= enemy;
    --g_swarm_count;
    ScoreAdd(g_points[g_lane]);
    SoundPlay(SOUND_HIT);
    ShipBurst();
    FindEnd();
}

void SwarmHit(void) {
    unsigned char enemy = FindEnemy();
    FindLane();
    if (g_lanes[g_lane] & enemy)
        TakeEnemy(enemy);
}

unsigned char SwarmHasLanded(void) {
    g_row = g_sky_gap + g_rows_below[g_lane_end - 1];
    return g_row > SHIP_Y - STEP_DOWN;
}

/**
 * @brief Finds the lowest lane with an enemy in one column.
 * @param column Bit of the column. g_lane becomes 0 if it is empty.
 */
static void __fastcall__ FindLowest(unsigned char column) {
    g_lane = g_lane_end - 1;
    while (g_lane && !(g_lanes[g_lane] & column))
        --g_lane;
}

unsigned char SwarmFindBomber(void) {
    unsigned char column = Random() & 3;
    if (column == 3)
        return 0;
    g_from_x = g_swarm_x + g_column_xs[column];
    FindLowest(g_column_bits[column]);
    g_from_y = g_sky_gap + g_rows_below[g_lane];
    return g_lane;
}

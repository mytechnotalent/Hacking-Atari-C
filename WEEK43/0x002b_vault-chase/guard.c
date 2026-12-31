/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "guard.h"
#include "art.h"
#include "kernel.h"
#include "maze.h"
#include "random.h"
#include "score.h"
#include "sound.h"
#include <atari2600.h>

/** Row in which both guards start. */
#define START_Y 8
/** Level from which the guards do not get faster. */
#define LEVEL_FAST 9
/** Frames of fear in the last levels. */
#define FEAR_SHORT 110
/** Frames in which the fear ends. The guards blink. */
#define FEAR_ENDS 60
/** At one corner of eight, a guard takes a way nobody expects. */
#define SURPRISE 7
/** Points for a guard. */
#define GUARD_POINTS 0x50
/** Color of a guard that is afraid. */
#define COLOR_AFRAID 0x9C
/** Color of a guard when the fear ends. */
#define COLOR_BLINK 0x0E
/** Bit of the time that decides what the second guard wants. */
#define COIN_TIME 0x80

/** Frames in which the guards are afraid, or 0. */
unsigned char g_fear;
/** Column of each guard. */
static unsigned char g_xs[GUARD_COUNT];
/** Row of each guard. */
static unsigned char g_ys[GUARD_COUNT];
/** Where each guard goes. */
static unsigned char g_ways[GUARD_COUNT];
/** Number of the guard whose turn it is. */
static unsigned char g_guard;
/** Grows in each step. When it is full, there is a second step. */
static unsigned char g_hurry;
/** Column to which the guard wants to go. */
static unsigned char g_aim_x;
/** Row to which the guard wants to go. */
static unsigned char g_aim_y;
/** Way to the aim, to the side. */
static unsigned char g_side;
/** Way to the aim, up or down. */
static unsigned char g_updown;
/** The four ways, the best one first. */
static unsigned char g_sorted[GO_COUNT];

/** Column in which each guard starts. */
static const unsigned char g_start_xs[] = {8, 144};
/** How often there is a second step, for each level. */
static const unsigned char g_hurries[] =
    {0, 40, 65, 90, 110, 130, 150, 170, 190, 215};
/** Color of each guard. */
static const unsigned char g_colors[] = {0x46, 0x5A};

/**
 * @brief Sends the guard whose turn it is to its start.
 */
static void GoHome(void) {
    g_xs[g_guard] = g_start_xs[g_guard];
    g_ys[g_guard] = START_Y;
    g_ways[g_guard] = GO_DOWN;
}

void GuardInit(void) {
    g_guard = 1;
    GoHome();
    g_guard = 0;
    GoHome();
    g_fear = 0;
}

/**
 * @brief Finds the color of the guard.
 * @return The color.
 */
static unsigned char FindColor(void) {
    if (!g_fear)
        return g_colors[g_guard];
    if (g_fear < FEAR_ENDS && (g_time & 8))
        return COLOR_BLINK;
    return COLOR_AFRAID;
}

void GuardShow(void) {
    g_guard = g_time & 1;
    g_guard_x = g_xs[g_guard];
    g_guard_y = g_ys[g_guard];
    g_guard_art = g_fear ? ART_AFRAID : ART_GUARD;
    g_guard_art += g_time & 8;
    g_guard_color = FindColor();
}

/**
 * @brief Decides where the guard wants to go.
 *
 * The first one follows the runner. The second one guards the coin
 * half of the time.
 */
static void TakeAim(void) {
    if (g_guard && (g_time & COIN_TIME) && g_coin_y != ROW_HIDDEN) {
        g_aim_x = g_coin_x;
        g_aim_y = g_coin_y;
        return;
    }
    g_aim_x = g_runner_x;
    g_aim_y = g_runner_y;
}

/**
 * @brief Finds the way to the aim, to the side.
 * @return How far it is.
 */
static unsigned char FindSide(void) {
    g_side = GO_RIGHT;
    if (g_aim_x >= g_walk_x)
        return g_aim_x - g_walk_x;
    g_side = GO_LEFT;
    return g_walk_x - g_aim_x;
}

/**
 * @brief Finds the way to the aim, up or down.
 * @return How far it is.
 */
static unsigned char FindUpDown(void) {
    g_updown = GO_DOWN;
    if (g_aim_y >= g_walk_y)
        return g_aim_y - g_walk_y;
    g_updown = GO_UP;
    return g_walk_y - g_aim_y;
}

/**
 * @brief Decides if the guard does the opposite of what it wants.
 *
 * It does so if it is afraid, and now and then without fear. Else a
 * guard could run in a circle forever, and never reach the runner.
 *
 * @return 1 if it does, else 0.
 */
static unsigned char IsOdd(void) {
    return g_fear || !(Random() & SURPRISE);
}

/**
 * @brief Sorts the four ways, the best one first.
 *
 * The longer way to the aim is the best, then comes the shorter one.
 * The other two lead off.
 */
static void SortWays(void) {
    unsigned char far_side = FindSide();
    unsigned char is_updown = FindUpDown() >= far_side;
    g_sorted[is_updown] = g_side;
    g_sorted[is_updown ^ 1] = g_updown;
    g_sorted[2] = g_sorted[1] ^ GO_BACK;
    g_sorted[3] = g_sorted[0] ^ GO_BACK;
}

/**
 * @brief Finds the way at a corner, and puts it into g_walk_way.
 *
 * The guard takes the first way that is open and does not lead back.
 * There always is one, because no maze has a dead end. An odd guard
 * reads the list from its end: with ^ 3, 0 to 3 become 3 to 0.
 */
static void FindWay(void) {
    unsigned char i = 0;
    unsigned char back = g_walk_way ^ GO_BACK;
    unsigned char mirror = IsOdd() ? 3 : 0;
    SortWays();
    do {
        g_walk_way = g_sorted[i ^ mirror];
        ++i;
    } while (g_walk_way == back || !MazeIsOpen());
}

/**
 * @brief Moves the guard one step.
 */
static void Step(void) {
    if (MazeIsOnCell())
        FindWay();
    MazeWalk();
}

/**
 * @brief Decides if there is a second step in this turn.
 * @return 1 if there is one, else 0.
 */
static unsigned char IsFast(void) {
    unsigned char before = g_hurry;
    if (g_fear)
        return 0;
    g_hurry += g_hurries[g_level < LEVEL_FAST ? g_level : LEVEL_FAST];
    return g_hurry < before;
}

/**
 * @brief Gets the place of the guard for its walk.
 */
static void Load(void) {
    g_walk_x = g_xs[g_guard];
    g_walk_y = g_ys[g_guard];
    g_walk_way = g_ways[g_guard];
}

/**
 * @brief Keeps the place of the guard after its walk.
 */
static void Save(void) {
    g_xs[g_guard] = g_walk_x;
    g_ys[g_guard] = g_walk_y;
    g_ways[g_guard] = g_walk_way;
}

void GuardUpdate(void) {
    if (g_fear)
        --g_fear;
    Load();
    TakeAim();
    Step();
    if (IsFast())
        Step();
    Save();
}

void GuardScare(void) {
    g_fear = FEAR_SHORT;
    if (g_level < LEVEL_FAST)
        g_fear = 250 - g_level * 14;
}

unsigned char GuardTouch(void) {
    if (!g_fear)
        return 1;
    GoHome();
    ScoreAdd(GUARD_POINTS);
    SoundPlay(SOUND_GUARD);
    return 0;
}

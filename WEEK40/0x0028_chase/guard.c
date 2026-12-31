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
#include <atari2600.h>

/** Column in which the guard starts. */
#define START_X 8
/** Row in which the guard starts. */
#define START_Y 8
/** At one corner of eight, a guard takes a way nobody expects. */
#define SURPRISE 7
/** Color of the guard. */
#define COLOR_GUARD 0x46

/** Where the guard goes. */
static unsigned char g_way;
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

void GuardInit(void) {
    g_guard_x = START_X;
    g_guard_y = START_Y;
    g_way = GO_DOWN;
}

void GuardShow(void) {
    g_guard_art = ART_GUARD + (g_time & 8);
    g_guard_color = COLOR_GUARD;
}

/**
 * @brief Decides where the guard wants to go. It follows the runner.
 */
static void TakeAim(void) {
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
 * It does so now and then. Else a guard could run in a circle
 * forever, and never reach the runner.
 *
 * @return 1 if it does, else 0.
 */
static unsigned char IsOdd(void) {
    return !(Random() & SURPRISE);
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
    g_guard_x = g_walk_x;
    g_guard_y = g_walk_y;
    g_way = g_walk_way;
}

void GuardUpdate(void) {
    if (g_time & 1)
        return;
    g_walk_x = g_guard_x;
    g_walk_y = g_guard_y;
    g_walk_way = g_way;
    TakeAim();
    Step();
}

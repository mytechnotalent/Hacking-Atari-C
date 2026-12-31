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
/** Color of the guard. */
#define COLOR_GUARD 0x46

/** Where the guard goes. */
static unsigned char g_way;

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
 * @brief Finds the way at a corner, and puts it into g_walk_way.
 *
 * The guard begins with any way, and tries the next one until it
 * is open and does not lead back. No maze has a dead end.
 */
static void FindWay(void) {
    unsigned char back = g_walk_way ^ GO_BACK;
    g_walk_way = Random() & (GO_COUNT - 1);
    while (g_walk_way == back || !MazeIsOpen())
        g_walk_way = (g_walk_way + 1) & (GO_COUNT - 1);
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
    Step();
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "runner.h"
#include "art.h"
#include "kernel.h"
#include "maze.h"
#include <atari2600.h>

/** Column of the start. */
#define START_X 72
/** Row of the start. */
#define START_Y 72
/** Lowest row of the runner. */
#define LOWEST 80
/** Value that mirrors a sprite. */
#define MIRROR_ON 0x08

/** Where the runner goes. */
unsigned char g_runner_way;

/** Joystick bit of each direction: up, right, down, left. */
static const unsigned char g_stick_bits[] = {0x10, 0x80, 0x20, 0x40};

void RunnerInit(void) {
    g_runner_x = START_X;
    g_runner_y = START_Y;
    g_runner_art = ART_RUNNER;
    g_runner_way = GO_LEFT;
    g_runner_side = MIRROR_ON;
}

void RunnerReadStick(void) {
    unsigned char way;
    for (way = 0; way != GO_COUNT; ++way) {
        if (!(RIOT.swcha & g_stick_bits[way]))
            g_runner_way = way;
    }
}

/**
 * @brief Looks to the side in which the runner goes.
 */
static void Look(void) {
    if (g_runner_way == GO_LEFT)
        g_runner_side = MIRROR_ON;
    if (g_runner_way == GO_RIGHT)
        g_runner_side = 0;
}

/**
 * @brief Keeps the new place, and picks the picture for it.
 */
static void Show(void) {
    Look();
    g_runner_x = g_walk_x;
    g_runner_y = g_walk_y;
    g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;
}

void RunnerUpdate(void) {
    g_walk_x = g_runner_x;
    g_walk_y = g_runner_y;
    g_walk_way = g_runner_way;
    MazeWalk();
    if (g_walk_y > LOWEST)
        g_walk_y = 0;
    Show();
}

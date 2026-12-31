/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "maze.h"
#include "kernel.h"
#include <atari2600.h>

/** Color of the walls. */
#define COLOR_WALLS 0x84
/** Mirrored playfield. */
#define PLAYFIELD_MODE 0x01

/** Column of the one that walks. */
unsigned char g_walk_x;
/** Row of the one that walks. */
unsigned char g_walk_y;
/** Direction of the one that walks. */
unsigned char g_walk_way;

/** Pixels to add for one step: up, right, down, left. */
static const unsigned char g_step_xs[] = {0, 1, 0, 255};
/** Rows to add for one step: up, right, down, left. */
static const unsigned char g_step_ys[] = {255, 0, 1, 0};

void MazeInit(void) {
    g_maze_first = 0;
    TIA.colupf = COLOR_WALLS;
    TIA.ctrlpf = PLAYFIELD_MODE;
}

void MazeWalk(void) {
    g_walk_x += g_step_xs[g_walk_way];
    g_walk_y += g_step_ys[g_walk_way];
    if (g_walk_x < SCREEN_WIDTH)
        return;
    /* A tunnel leads to the other side of the screen. */
    g_walk_x = g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0;
}

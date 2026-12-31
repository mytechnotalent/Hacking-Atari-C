/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "keeper.h"
#include <atari2600.h>

/** Joystick up bit, 0 while pressed. */
#define JOY_UP 0x10
/** Joystick down bit, 0 while pressed. */
#define JOY_DOWN 0x20
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80
/** Sprite mirror bit, which makes the keeper face left. */
#define FACE_LEFT 0x08
/** Normal width, and a shot four pixels wide. */
#define SIZE_KEEPER 0x20
/** Raincoat color, yellow. */
#define COLOR_COAT 0x1E
/** Farthest left column. */
#define LEFT_EDGE 0
/** Farthest right column. */
#define RIGHT_EDGE 152
/** Highest row. The kernel cannot start on row 0. */
#define TOP_EDGE 1
/** Lowest row. */
#define BOTTOM_EDGE 88
/** Start column in pixels. */
#define START_X 76
/** Start row. */
#define START_Y 68

/** Left edge in pixels. */
unsigned char g_keeper_x;
/** Top row. */
unsigned char g_keeper_y;
/** 1 if the keeper faces left, else 0. */
unsigned char g_keeper_faces_left;

/** Keeper in a rain hat, holding a lantern. */
const unsigned char g_keeper_art[KEEPER_HEIGHT] =
    {0x18, 0x3C, 0x18, 0x7E, 0x5B, 0x1B, 0x24, 0x66};

/**
 * @brief Walks left or right.
 */
static void WalkSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT)) {
        TIA.refp0 = FACE_LEFT;
        g_keeper_faces_left = 1;
        if (g_keeper_x != LEFT_EDGE)
            --g_keeper_x;
    } else if (!(RIOT.swcha & JOY_RIGHT)) {
        TIA.refp0 = 0;
        g_keeper_faces_left = 0;
        if (g_keeper_x != RIGHT_EDGE)
            ++g_keeper_x;
    }
}

/**
 * @brief Walks up or down.
 */
static void WalkUpDown(void) {
    if (!(RIOT.swcha & JOY_UP)) {
        if (g_keeper_y != TOP_EDGE)
            --g_keeper_y;
    } else if (!(RIOT.swcha & JOY_DOWN)) {
        if (g_keeper_y != BOTTOM_EDGE)
            ++g_keeper_y;
    }
}

void KeeperInit(void) {
    g_keeper_x = START_X;
    g_keeper_y = START_Y;
    TIA.colup0 = COLOR_COAT;
    TIA.nusiz0 = SIZE_KEEPER;
}

void KeeperUpdate(void) {
    WalkSideways();
    WalkUpDown();
}

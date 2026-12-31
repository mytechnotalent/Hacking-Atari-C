/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "keeper.h"
#include "room.h"
#include "room_data.h"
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
 * @brief Checks a pixel column next to the keeper.
 * @param x Pixel column to check.
 * @return 1 if the keeper can enter it, else 0.
 */
static unsigned char IsColumnFree(unsigned char x) {
    g_room_probe_x = x;
    g_room_probe_y = g_keeper_y;
    if (RoomIsWall())
        return 0;
    g_room_probe_y += KEEPER_HEIGHT - 1;
    return !RoomIsWall();
}

/**
 * @brief Checks a row above or below the keeper.
 * @param y Row to check.
 * @return 1 if the keeper can enter it, else 0.
 */
static unsigned char IsRowFree(unsigned char y) {
    g_room_probe_y = y;
    g_room_probe_x = g_keeper_x;
    if (RoomIsWall())
        return 0;
    g_room_probe_x += KEEPER_WIDTH - 1;
    return !RoomIsWall();
}

/**
 * @brief Walks left or right, also into the next room.
 */
static void WalkSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT)) {
        TIA.refp0 = FACE_LEFT;
        g_keeper_faces_left = 1;
        if (g_keeper_x == LEFT_EDGE) {
            RoomEnter(g_room_left[g_room]);
            g_keeper_x = RIGHT_EDGE;
        } else if (IsColumnFree(g_keeper_x - 1)) {
            --g_keeper_x;
        }
    } else if (!(RIOT.swcha & JOY_RIGHT)) {
        TIA.refp0 = 0;
        g_keeper_faces_left = 0;
        if (g_keeper_x == RIGHT_EDGE) {
            RoomEnter(g_room_right[g_room]);
            g_keeper_x = LEFT_EDGE;
        } else if (IsColumnFree(g_keeper_x + KEEPER_WIDTH)) {
            ++g_keeper_x;
        }
    }
}

/**
 * @brief Walks up or down, also into the next room.
 */
static void WalkUpDown(void) {
    if (!(RIOT.swcha & JOY_UP)) {
        if (g_keeper_y == TOP_EDGE) {
            RoomEnter(g_room_up[g_room]);
            g_keeper_y = BOTTOM_EDGE;
        } else if (IsRowFree(g_keeper_y - 1)) {
            --g_keeper_y;
        }
    } else if (!(RIOT.swcha & JOY_DOWN)) {
        if (g_keeper_y == BOTTOM_EDGE) {
            RoomEnter(g_room_down[g_room]);
            g_keeper_y = TOP_EDGE;
        } else if (IsRowFree(g_keeper_y + KEEPER_HEIGHT)) {
            ++g_keeper_y;
        }
    }
}

void KeeperInit(void) {
    g_keeper_x = START_X;
    g_keeper_y = START_Y;
    TIA.colup0 = COLOR_COAT;
    TIA.nusiz0 = SIZE_KEEPER;
}

void KeeperUpdate(void) {
    /* One axis at a time, so the keeper slides along walls. */
    WalkSideways();
    WalkUpDown();
}

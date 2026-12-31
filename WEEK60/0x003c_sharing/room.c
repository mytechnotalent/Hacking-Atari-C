/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Mirrored playfield, and a ball eight pixels wide. */
#define PLAYFIELD_MODE 0x31
/** Value that shows the ball, which walls off one side. */
#define BALL_ON 0x02
/** Column of the ball when it closes the left side. */
#define BLOCK_LEFT 1
/** Column of the ball when it closes the right side. */
#define BLOCK_RIGHT 153
/** First pixel past the left wall. */
#define LEFT_WALL_END 8
/** First pixel of the right wall. */
#define RIGHT_WALL 152
/** Playfield columns in half a screen. */
#define HALF_COLUMNS 20
/** Last playfield column of the whole screen. */
#define LAST_COLUMN 39

/** Number of the current room. */
unsigned char g_room;
/** First table entry of the current room. */
unsigned char g_room_first;
/** Pixel column that RoomIsWall looks at. */
unsigned char g_room_probe_x;
/** Row that RoomIsWall looks at. */
unsigned char g_room_probe_y;

/** Playfield bit of each column in the left half. */
static const unsigned char g_column_bits[HALF_COLUMNS] = {
    0x10, 0x20, 0x40, 0x80, 0x80, 0x40, 0x20, 0x10, 0x08, 0x04,
    0x02, 0x01, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80};

void RoomInit(void) {
    TIA.ctrlpf = PLAYFIELD_MODE;
    RoomEnter(ROOM_ROCKS);
}

void __fastcall__ RoomEnter(unsigned char room) {
    g_room = room;
    g_room_first = g_room_firsts[g_room];
    TIA.colubk = g_room_ground[g_room];
    TIA.colupf = g_room_walls[g_room];
    TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;
}

unsigned char RoomIsWall(void) {
    unsigned char column = g_room_probe_x >> 2;
    unsigned char band = g_room_probe_y >> 3;
    /* The wall that closes one side is not in the tables. */
    if (g_room_blocks[g_room] == BLOCK_LEFT &&
        g_room_probe_x < LEFT_WALL_END)
        return 1;
    if (g_room_blocks[g_room] == BLOCK_RIGHT &&
        g_room_probe_x >= RIGHT_WALL)
        return 1;
    band += g_room_first;
    if (column >= HALF_COLUMNS)
        column = LAST_COLUMN - column;
    if (column < 4)
        return g_room_pf0[band] & g_column_bits[column];
    if (column < 12)
        return g_room_pf1[band] & g_column_bits[column];
    return g_room_pf2[band] & g_column_bits[column];
}

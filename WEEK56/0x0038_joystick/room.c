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

/** Number of the current room. */
unsigned char g_room;
/** First table entry of the current room. */
unsigned char g_room_first;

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

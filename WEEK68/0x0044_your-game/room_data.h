/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ROOM_DATA_H
#define ROOM_DATA_H

/** Number of the first room, the yard. */
#define ROOM_ROCKS 0

/** Walls in columns 0 to 3 of each band. */
extern const unsigned char g_room_pf0[];
/** Walls in columns 4 to 11 of each band. */
extern const unsigned char g_room_pf1[];
/** Walls in columns 12 to 19 of each band. */
extern const unsigned char g_room_pf2[];
/** First wall table entry of each room. */
extern const unsigned char g_room_firsts[];
/** Column of the wall that closes one side, or 0. */
extern const unsigned char g_room_blocks[];
/** Ground color of each room. */
extern const unsigned char g_room_ground[];
/** Wall color of each room. */
extern const unsigned char g_room_walls[];
/** Room above each room. */
extern const unsigned char g_room_up[];
/** Room below each room. */
extern const unsigned char g_room_down[];
/** Room to the left of each room. */
extern const unsigned char g_room_left[];
/** Room to the right of each room. */
extern const unsigned char g_room_right[];

#endif

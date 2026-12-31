/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ROOM_H
#define ROOM_H

/** Number of the current room, such as ROOM_ROCKS. */
extern unsigned char g_room;
/** First table entry of the current room. */
extern unsigned char g_room_first;
/** Pixel column that RoomIsWall looks at, 0 to 159. */
extern unsigned char g_room_probe_x;
/** Row that RoomIsWall looks at, 0 to 95. */
extern unsigned char g_room_probe_y;
/**
 * @brief Sets up the playfield and enters the first room.
 */
void RoomInit(void);

/**
 * @brief Enters a room and sets its colors.
 *
 * Call while the screen is blank, so the colors do not tear.
 *
 * @param room Number of the room, such as ROOM_ROCKS.
 */
void __fastcall__ RoomEnter(unsigned char room);

/**
 * @brief Checks for a wall at the probe position.
 *
 * Set g_room_probe_x and g_room_probe_y first. They are globals
 * because a second parameter would need the slow C stack.
 *
 * @return Nonzero if there is a wall, else 0.
 */
unsigned char RoomIsWall(void);

#endif

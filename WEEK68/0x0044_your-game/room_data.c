/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "room_data.h"

/** Walls in columns 0 to 3 of each band. */
const unsigned char g_room_pf0[] = {0xF0,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0xF0};
/** Walls in columns 4 to 11 of each band. */
const unsigned char g_room_pf1[] = {0xFF,
                                    0x00,
                                    0x00,
                                    0x0C,
                                    0x0C,
                                    0x00,
                                    0x00,
                                    0x0C,
                                    0x0C,
                                    0x00,
                                    0x00,
                                    0xFF};
/** Walls in columns 12 to 19 of each band. */
const unsigned char g_room_pf2[] = {0xFF,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0xC0,
                                    0xC0,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0xFF};
/** First wall table entry of each room. */
const unsigned char g_room_firsts[] = {0x00};
/** Column of the wall that closes one side, or 0. */
const unsigned char g_room_blocks[] = {0x00};
/** Ground color of each room. */
const unsigned char g_room_ground[] = {0x80};
/** Wall color of each room. */
const unsigned char g_room_walls[] = {0x56};
/** Room above each room. */
const unsigned char g_room_up[] = {0x00};
/** Room below each room. */
const unsigned char g_room_down[] = {0x00};
/** Room to the left of each room. */
const unsigned char g_room_left[] = {0x00};
/** Room to the right of each room. */
const unsigned char g_room_right[] = {0x00};

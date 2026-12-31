/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "keeper.h"
#include <atari2600.h>

/** Normal width, and a shot four pixels wide. */
#define SIZE_KEEPER 0x20
/** Raincoat color, yellow. */
#define COLOR_COAT 0x1E
/** Start column in pixels. */
#define START_X 76
/** Start row. */
#define START_Y 68

/** Left edge in pixels. */
unsigned char g_keeper_x;
/** Top row. */
unsigned char g_keeper_y;

/** Keeper in a rain hat, holding a lantern. */
const unsigned char g_keeper_art[KEEPER_HEIGHT] =
    {0x18, 0x3C, 0x18, 0x7E, 0x5B, 0x1B, 0x24, 0x66};

void KeeperInit(void) {
    g_keeper_x = START_X;
    g_keeper_y = START_Y;
    TIA.colup0 = COLOR_COAT;
    TIA.nusiz0 = SIZE_KEEPER;
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "ship.h"
#include "art.h"
#include "kernel.h"
#include <atari2600.h>

/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Column of a new ship. */
#define START_X 76
/** Farthest left column of the ship. */
#define EDGE_LEFT 4
/** Farthest right column of the ship. */
#define EDGE_RIGHT 148

void ShipInit(void) {
    g_ship_x = START_X;
    g_ship_art = ART_SHIP;
}

void ShipUpdate(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_ship_x != EDGE_LEFT)
        --g_ship_x;
    if (!(RIOT.swcha & JOY_RIGHT) && g_ship_x != EDGE_RIGHT)
        ++g_ship_x;
}

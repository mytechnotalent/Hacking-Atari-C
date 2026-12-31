/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "item.h"
#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Delays the item sprite until the keeper sprite is set. */
#define DELAY_ON 0x01
/** Row that hides the item, because it is off the screen. */
#define ROW_HIDDEN 200

/** Item the keeper carries, or ITEM_NONE. */
unsigned char g_item_held;
/** Color of the item sprite in the floor. */
unsigned char g_item_floor_color;
/** Left edge of the item on screen. */
unsigned char g_item_shown_x;
/** Top row of the item on screen. */
unsigned char g_item_shown_y;
/** First picture row of the item on screen. */
unsigned char g_item_shown_art;

/** Crank, foghorn, lens, key, two of the eel and the crab. */
const unsigned char g_item_art[] = {
    0xC0, 0xC0, 0xFE, 0x06, 0x06, 0x0F, 0x0F, 0x06, 0x03, 0x0F,
    0x3F, 0xFF, 0xFF, 0x3F, 0x0F, 0x03, 0x18, 0x3C, 0x5A, 0xDB,
    0xDB, 0x5A, 0x3C, 0x18, 0x00, 0x60, 0x90, 0x9F, 0x95, 0x65,
    0x00, 0x00, 0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10,
    0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00, 0xC3, 0x81,
    0xA5, 0x7E, 0xDB, 0x7E, 0xA5, 0x42};

void ItemInit(void) {
    g_item_held = ITEM_NONE;
    g_item_shown_y = ROW_HIDDEN;
    TIA.vdelp1 = DELAY_ON;
}

void ItemUpdate(void) {
    /* In the color of the wall, nothing shows. */
    g_item_floor_color = g_room_walls[g_room];
}

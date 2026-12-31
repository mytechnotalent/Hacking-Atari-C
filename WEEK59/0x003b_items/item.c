/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "item.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Normal width, and a shot four pixels wide. */
#define SIZE_ITEM 0x20
/** Delays the item sprite until the keeper sprite is set. */
#define DELAY_ON 0x01
/** Row that hides the item, because it is off the screen. */
#define ROW_HIDDEN 200
/** Lowest row of a sprite above the floor. */
#define LAST_Y 80
/** Farthest that the keeper can reach, in pixels or rows. */
#define REACH 7

/** Color of the carried item in the floor, black. */
#define COLOR_FLOOR_ITEM 0x00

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
/** Room of each item. */
unsigned char g_item_rooms[ITEM_COUNT];
/** Left edge of each item. */
static unsigned char g_xs[ITEM_COUNT];
/** Top row of each item. */
static unsigned char g_ys[ITEM_COUNT];
/** Whether the button was already down. */
static unsigned char g_button_down;

/** Crank, foghorn, lens, key, two of the eel and the crab. */
const unsigned char g_item_art[] = {
    0xC0, 0xC0, 0xFE, 0x06, 0x06, 0x0F, 0x0F, 0x06, 0x03, 0x0F,
    0x3F, 0xFF, 0xFF, 0x3F, 0x0F, 0x03, 0x18, 0x3C, 0x5A, 0xDB,
    0xDB, 0x5A, 0x3C, 0x18, 0x00, 0x60, 0x90, 0x9F, 0x95, 0x65,
    0x00, 0x00, 0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10,
    0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00, 0xC3, 0x81,
    0xA5, 0x7E, 0xDB, 0x7E, 0xA5, 0x42};
/** Iron, red, pale glass and brass. */
static const unsigned char g_colors[] = {0x0C,
                                         0x46,
                                         0xAE,
                                         0x2A};
/** Start room of each item. */
static const unsigned char g_start_rooms[] = {ROOM_BOATHOUSE,
                                              ROOM_CAVE,
                                              ROOM_WRECK,
                                              ROOM_GROTTO};
/** Start column of each item. */
static const unsigned char g_start_xs[] = {76, 32, 36, 120};
/** Start row of each item. */
static const unsigned char g_start_ys[] = {44, 72, 36, 80};

/**
 * @brief Finds an item that touches the keeper.
 * @return Item number, or ITEM_NONE.
 */
static unsigned char FindTouched(void) {
    unsigned char i;
    unsigned char gap;
    for (i = 0; i < ITEM_COUNT; ++i) {
        if (g_item_rooms[i] != g_room)
            continue;
        /* Wraps past 0, so one compare checks both sides. */
        gap = g_xs[i] + REACH;
        gap -= g_keeper_x;
        if (gap > REACH + REACH)
            continue;
        gap = g_ys[i] + REACH;
        gap -= g_keeper_y;
        if (gap <= REACH + REACH)
            break;
    }
    return i;
}

/**
 * @brief Acts once each time the button goes down.
 *
 * It picks up or drops an item.
 */
static void UseButton(void) {
    if (TIA.inpt4 & BUTTON_UP) {
        g_button_down = 0;
        return;
    }
    if (g_button_down)
        return;
    g_button_down = 1;
    if (g_item_held == ITEM_NONE) {
        g_item_held = FindTouched();
    } else {
        g_item_held = ITEM_NONE;
    }
}

/**
 * @brief Keeps the carried item at the keeper's position.
 *
 * The item is always dropped where the keeper stands, so it can
 * never end up inside a wall.
 */
static void CarryHeld(void) {
    if (g_item_held == ITEM_NONE)
        return;
    g_item_rooms[g_item_held] = g_room;
    g_xs[g_item_held] = g_keeper_x;
    g_ys[g_item_held] = g_keeper_y;
}

/**
 * @brief Puts one item on the screen.
 * @param i Item to show.
 */
static void ShowItem(unsigned char i) {
    g_item_shown_x = g_xs[i];
    g_item_shown_y = g_ys[i];
    /* The floor has the sprite for the carried item. */
    if (g_item_shown_y > LAST_Y)
        g_item_shown_y = LAST_Y;
    g_item_shown_art = i << 3;
    TIA.colup1 = g_colors[i];
    TIA.nusiz1 = SIZE_ITEM;
}

/**
 * @brief Shows the first item that lies in this room.
 *
 * The carried item is only in the floor.
 */
static void ShowSprite(void) {
    unsigned char i;
    g_item_shown_y = ROW_HIDDEN;
    for (i = 0; i < ITEM_COUNT; ++i) {
        if (g_item_rooms[i] != g_room || i == g_item_held)
            continue;
        ShowItem(i);
        return;
    }
}

void ItemInit(void) {
    unsigned char i;
    for (i = 0; i < ITEM_COUNT; ++i) {
        g_item_rooms[i] = g_start_rooms[i];
        g_xs[i] = g_start_xs[i];
        g_ys[i] = g_start_ys[i];
    }
    g_item_held = ITEM_NONE;
    TIA.vdelp1 = DELAY_ON;
}

void ItemUpdate(void) {
    UseButton();
    CarryHeld();
    ShowSprite();
    /* In the color of the wall, nothing shows. */
    g_item_floor_color = g_item_held == ITEM_NONE
                             ? g_room_walls[g_room]
                             : COLOR_FLOOR_ITEM;
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ITEM_H
#define ITEM_H

/** Number of the crank, which opens the sluice gate. */
#define ITEM_CRANK 0
/** Number of the foghorn, which hurts the eel. */
#define ITEM_HORN 1
/** Number of the lens, which belongs in the tower. */
#define ITEM_LENS 2
/** Number of the key, which opens the tower door. */
#define ITEM_KEY 3
/** Number of items. */
#define ITEM_COUNT 4
/** Stands for no item. */
#define ITEM_NONE ITEM_COUNT

/** Item the keeper carries, or ITEM_NONE. */
extern unsigned char g_item_held;
/** Room of each item. The held one is in the current room. */
extern unsigned char g_item_rooms[];
/** Left edge of the item on screen, 0 to 152. */
extern unsigned char g_item_shown_x;
/** Top row of the item on screen, or past the last row. */
extern unsigned char g_item_shown_y;
/** First picture row of the item on screen. */
extern unsigned char g_item_shown_art;
/** Color of the item sprite in the floor of the room. */
extern unsigned char g_item_floor_color;
/** Pictures of items and enemies, eight rows each. */
extern const unsigned char g_item_art[];

/**
 * @brief Puts every item at its start position.
 */
void ItemInit(void);

/**
 * @brief Picks up, carries, drops and shows items.
 *
 * Call during vertical blank, after the keeper has moved.
 */
void ItemUpdate(void);

#endif

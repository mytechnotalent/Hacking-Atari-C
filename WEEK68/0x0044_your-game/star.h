/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef STAR_H
#define STAR_H

/** Number of stars to catch. */
#define STAR_COUNT 9

/** Stars that are caught. The kernel shows it in the floor. */
extern unsigned char g_item_held;
/** Left edge of the star on screen, 0 to 152. */
extern unsigned char g_item_shown_x;
/** Top row of the star on screen, or past the last row. */
extern unsigned char g_item_shown_y;
/** First picture row of the star on screen. */
extern unsigned char g_item_shown_art;
/** Color of the score in the floor. */
extern unsigned char g_item_floor_color;
/** Pictures of the digits and the star, eight rows each. */
extern const unsigned char g_item_art[];

/**
 * @brief Starts with a score of 0.
 */
void StarInit(void);

/**
 * @brief Catches the star when the keeper touches it.
 *
 * The last star starts the winning song.
 */
void StarUpdate(void);

/**
 * @brief Shows the next star, if it is in this room.
 *
 * Call during vertical blank.
 */
void StarShow(void);

#endif

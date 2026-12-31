/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows on the screen. Each row is two scanlines. */
#define KERNEL_ROWS 96

/**
 * @brief Moves the sprites, shots and side wall into place.
 *
 * Takes about ten scanlines. Call during vertical blank.
 */
void KernelPlaceSprites(void);

/**
 * @brief Draws the room, sprites, shots and carried item.
 *
 * Call during the last vertical blank line. It turns the screen
 * on for the picture and off again after it. Returns with the
 * beam at the start of the first overscan line.
 */
void KernelDraw(void);

#endif

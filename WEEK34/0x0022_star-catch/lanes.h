/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef LANES_H
#define LANES_H

/** Stars that are left in this level. */
extern unsigned char g_stars;

/**
 * @brief Gets the lanes of the level g_level ready.
 */
void LanesInit(void);

/**
 * @brief Fills the next lane with a star or with rocks. Call it in
 *        each frame before a level begins. All at once would take
 *        too long.
 */
void LanesFill(void);

/**
 * @brief Moves the stars and the rocks in all lanes.
 */
void LanesUpdate(void);

/**
 * @brief Takes the star out of the lane of the catcher. Rocks come
 *        in its place.
 */
void LanesTakeStar(void);

#endif

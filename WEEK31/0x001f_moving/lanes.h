/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef LANES_H
#define LANES_H

/**
 * @brief Gets ready to fill the lanes.
 */
void LanesInit(void);

/**
 * @brief Fills the next lane with a star or with rocks. Call it in
 *        each frame. All at once would take too long.
 */
void LanesFill(void);

/**
 * @brief Moves the stars and the rocks in all lanes.
 */
void LanesUpdate(void);

#endif

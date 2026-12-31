/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef CRAB_H
#define CRAB_H

/**
 * @brief Walks the crab and pinches the keeper.
 *
 * The crab guards the way down from the Pier. It cannot be
 * killed, only dodged. Call while the screen is blank, after
 * the keeper has moved.
 */
void CrabUpdate(void);

/**
 * @brief Gives the item sprite to the crab for this frame.
 */
void CrabShow(void);

#endif

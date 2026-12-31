/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SHIP_H
#define SHIP_H

/**
 * @brief Puts the ship into the middle, without a shot.
 */
void ShipInit(void);

/**
 * @brief Flies with the joystick, and shoots with the button.
 */
void ShipUpdate(void);

/**
 * @brief Ends the shot with a small burst.
 */
void ShipBurst(void);

#endif

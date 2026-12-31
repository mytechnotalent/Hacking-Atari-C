/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SHIP_H
#define SHIP_H

/** Frames in which the broken ship is shown. */
#define SHIP_BREAK_TIME 90

/** Frames until the broken ship is gone, or 0. */
extern unsigned char g_ship_broken;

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

/**
 * @brief Breaks the ship and takes one life.
 */
void ShipBreak(void);

/**
 * @brief Shows one frame of the broken ship.
 */
void ShipShowBroken(void);

#endif

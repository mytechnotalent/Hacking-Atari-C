/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef GUARD_H
#define GUARD_H

/**
 * @brief Puts the guard at its start.
 */
void GuardInit(void);

/**
 * @brief Shows the guard with its picture and color.
 */
void GuardShow(void);

/**
 * @brief Moves the guard in every second frame.
 */
void GuardUpdate(void);

#endif

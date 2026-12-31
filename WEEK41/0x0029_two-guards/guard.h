/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef GUARD_H
#define GUARD_H

/** Number of guards. */
#define GUARD_COUNT 2

/**
 * @brief Puts both guards at their start.
 */
void GuardInit(void);

/**
 * @brief Shows one of the guards. They take turns.
 */
void GuardShow(void);

/**
 * @brief Moves the guard that was shown.
 */
void GuardUpdate(void);

#endif

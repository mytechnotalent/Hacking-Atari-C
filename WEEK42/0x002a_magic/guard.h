/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef GUARD_H
#define GUARD_H

/** Number of guards. */
#define GUARD_COUNT 2

/** Frames in which the guards are afraid, or 0. */
extern unsigned char g_fear;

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

/**
 * @brief Makes the guards afraid for some seconds.
 */
void GuardScare(void);

/**
 * @brief Checks what happens when the runner touches the guard
 *        that was shown. A guard that is afraid has to go home.
 * @return 1 if the runner is caught, else 0.
 */
unsigned char GuardTouch(void);

#endif

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef CATCHER_H
#define CATCHER_H

/** Frames until the hit catcher is gone, or 0. */
extern unsigned char g_hit;

/**
 * @brief Puts the catcher on the ground.
 */
void CatcherInit(void);

/**
 * @brief Moves the catcher, as the joystick says.
 */
void CatcherUpdate(void);

/**
 * @brief Hits the catcher and takes one life.
 */
void CatcherHit(void);

/**
 * @brief Shows one frame of the hit catcher.
 */
void CatcherShowHit(void);

#endif

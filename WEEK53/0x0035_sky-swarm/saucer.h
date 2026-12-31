/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SAUCER_H
#define SAUCER_H

/**
 * @brief Sends the saucer away.
 */
void SaucerInit(void);

/**
 * @brief Flies the saucer. It comes now and then.
 */
void SaucerUpdate(void);

/**
 * @brief Removes the saucer that the shot touches.
 */
void SaucerHit(void);

#endif

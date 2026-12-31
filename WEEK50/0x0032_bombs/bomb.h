/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef BOMB_H
#define BOMB_H

/**
 * @brief Removes all bombs, and gets their color ready.
 */
void BombClear(void);

/**
 * @brief Moves all bombs, and drops new ones.
 */
void BombUpdate(void);

/**
 * @brief Shows one of the bombs. They take turns.
 */
void BombShow(void);

#endif

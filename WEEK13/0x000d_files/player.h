/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef PLAYER_H
#define PLAYER_H

/** Lives at the start of a game. */
#define LIVES_START 3

/** Lives that are left. */
extern unsigned char g_lives;

/**
 * @brief Gets the player ready for a new game.
 */
void PlayerInit(void);

/**
 * @brief Takes one life away.
 * @return 1 if the player can go on, else 0.
 */
unsigned char PlayerLose(void);

#endif

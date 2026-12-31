/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SWARM_H
#define SWARM_H

/** Lanes of the swarm. */
#define SWARM_LANES 6

/** Enemies that are left. */
extern unsigned char g_swarm_count;

/**
 * @brief Brings a new swarm, for the wave g_wave.
 */
void SwarmInit(void);

/**
 * @brief Moves the swarm when it is time.
 */
void SwarmUpdate(void);

/**
 * @brief Removes the enemy that the shot touches.
 */
void SwarmHit(void);

/**
 * @brief Checks if the swarm has reached the ground.
 * @return 1 if it has landed, else 0.
 */
unsigned char SwarmHasLanded(void);

/**
 * @brief Finds a place from which an enemy drops a bomb.
 *
 * It puts the column into g_from_x and the row into g_from_y.
 *
 * @return 1 if there is an enemy, else 0.
 */
unsigned char SwarmFindBomber(void);

/** Column from which the bomb falls. */
extern unsigned char g_from_x;
/** Row from which the bomb falls. */
extern unsigned char g_from_y;

#endif

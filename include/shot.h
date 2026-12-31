/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SHOT_H
#define SHOT_H

/** Number of the keeper's shot, a blast from the foghorn. */
#define SHOT_BLAST 0
/** Number of the eel's shot. */
#define SHOT_SPIT 1
/** Number of shots. */
#define SHOT_COUNT 2

/** Column of each shot. */
extern unsigned char g_shot_xs[];
/** Row of each shot, or past the last row if there is none. */
extern unsigned char g_shot_ys[];

/**
 * @brief Removes both shots.
 */
void ShotClear(void);

/**
 * @brief Fires a shot, unless that one is still flying.
 * @param shot SHOT_BLAST or SHOT_SPIT.
 */
void __fastcall__ ShotFire(unsigned char shot);

/**
 * @brief Moves both shots and checks what they hit.
 *
 * Call before the picture, where there is time to spare. Does
 * nothing when no shot flies.
 */
void ShotUpdate(void);

#endif

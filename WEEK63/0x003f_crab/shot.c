/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "shot.h"

/** Row that means there is no shot. */
#define ROW_NONE 200

/** Column of each shot. */
unsigned char g_shot_xs[SHOT_COUNT];
/** Row of each shot. */
unsigned char g_shot_ys[SHOT_COUNT];

void ShotClear(void) {
    g_shot_ys[SHOT_BLAST] = ROW_NONE;
    g_shot_ys[SHOT_SPIT] = ROW_NONE;
}

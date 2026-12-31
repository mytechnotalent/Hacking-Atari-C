/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "player.h"

/** Lives that are left. */
unsigned char g_lives;
/** Lives that are lost in all games. */
static unsigned char g_lost;

void PlayerInit(void) {
    g_lives = LIVES_START;
}

unsigned char PlayerLose(void) {
    --g_lives;
    ++g_lost;
    return g_lives != 0;
}

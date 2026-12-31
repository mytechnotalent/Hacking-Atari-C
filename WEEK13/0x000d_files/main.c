/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "player.h"

/** Rounds that the player could play. */
static unsigned char g_rounds;

/**
 * @brief Program entry point.
 */
void main(void) {
    PlayerInit();
    g_rounds = 1;
    while (PlayerLose()) {
        ++g_rounds;
    }
    for (;;) {
    }
}

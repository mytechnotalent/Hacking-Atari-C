/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Number of levels. */
#define LEVEL_COUNT 5

/** Coins in each level. They never change. */
static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};
/** Coins that the player has found in each level. */
static unsigned char g_found[LEVEL_COUNT];
/** Number of the level. */
static unsigned char g_level;
/** Coins of all levels together. */
static unsigned char g_all;
/** The most coins in one level. */
static unsigned char g_most;

/**
 * @brief Program entry point.
 */
void main(void) {
    for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {
        g_found[g_level] = g_coins[g_level] - 1;
        g_all += g_coins[g_level];
        if (g_coins[g_level] > g_most)
            g_most = g_coins[g_level];
    }
    for (;;) {
    }
}

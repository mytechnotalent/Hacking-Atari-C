/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Lives of the player. */
static unsigned char g_lives;
/** Coins of the player. */
static unsigned char g_coins;
/** Coins that the player had before. */
static unsigned char g_before;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 3;
    g_coins = 10;
    g_before = g_coins;
    g_coins = 25;
    for (;;) {
    }
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Lives of the player. */
static unsigned char g_lives;
/** Points of the player. */
static unsigned char g_score;
/** The best points so far. */
static unsigned char g_best;
/** 1 if the game is over, else 0. */
static unsigned char g_is_over;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 0;
    g_score = 70;
    g_best = 50;
    if (g_lives == 0)
        g_is_over = 1;
    else
        g_is_over = 0;
    if (g_score > g_best) {
        g_best = g_score;
        g_score = 0;
    }
    for (;;) {
    }
}

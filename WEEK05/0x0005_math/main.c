/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Points of the player. */
static unsigned char g_score;
/** Lives of the player. */
static unsigned char g_lives;
/** A number that gets too big. */
static unsigned char g_over;
/** A number that gets too small. */
static unsigned char g_under;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_score = 5 + 3;
    g_score = g_score + 10;
    g_score += 10;
    g_lives = 3;
    --g_lives;
    g_over = 250;
    g_over += 10;
    g_under = 3;
    g_under -= 5;
    for (;;) {
    }
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Counts the rounds. */
static unsigned char g_round;
/** All numbers from 1 to 10 together. */
static unsigned char g_sum;
/** A number that doubles in each round. */
static unsigned char g_double;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_sum = 0;
    for (g_round = 1; g_round <= 10; ++g_round) {
        g_sum += g_round;
    }
    g_double = 1;
    while (g_double < 100) {
        g_double += g_double;
    }
    for (;;) {
    }
}

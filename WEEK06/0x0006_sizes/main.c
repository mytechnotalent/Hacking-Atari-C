/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** A number with two bytes. */
static unsigned int g_big;
/** The lower byte of the big number. */
static unsigned char g_low;
/** The upper byte of the big number. */
static unsigned char g_high;
/** A number that can be below zero. */
static signed char g_cold;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_big = 250;
    g_big += 50;
    g_low = g_big;
    g_high = g_big >> 8;
    g_cold = 2;
    g_cold -= 5;
    for (;;) {
    }
}

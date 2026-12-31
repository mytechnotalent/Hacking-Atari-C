/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include <atari2600.h>

/** Number that is multiplied. */
unsigned char g_number;
/** The result of the slow way. */
unsigned char g_slow;
/** The result of the fast way. */
unsigned char g_fast;
/** Time of the slow way. 1 is 8 cycles. */
unsigned char g_slow_time;
/** Time of the fast way. 1 is 8 cycles. */
unsigned char g_fast_time;

/**
 * @brief Multiplies with the sign for times.
 */
void SlowWay(void) {
    RIOT.tim8t = 255;
    g_slow = g_number * g_number;
    g_slow_time = 255 - RIOT.intim;
}

/**
 * @brief Moves the bits and adds. This only works for 9.
 */
void FastWay(void) {
    RIOT.tim8t = 255;
    g_fast = (g_number << 3) + g_number;
    g_fast_time = 255 - RIOT.intim;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_number = 9;
    SlowWay();
    FastWay();
    for (;;) {
    }
}

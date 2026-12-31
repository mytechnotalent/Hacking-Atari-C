/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** A number with normal digits. */
static unsigned char g_normal;
/** The same number with hex digits. */
static unsigned char g_hex;
/** The biggest number that fits into one byte. */
static unsigned char g_biggest;
/** A number with only one bit that is 1. */
static unsigned char g_one_bit;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_normal = 42;
    g_hex = 0x2A;
    g_biggest = 255;
    g_one_bit = 128;
    for (;;) {
    }
}

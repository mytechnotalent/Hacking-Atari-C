/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Bit 0: the player has the key. */
#define HAS_KEY 0x01
/** Bit 3: the player has the lamp. */
#define HAS_LAMP 0x08

/** Things of the player, one bit for each. */
static unsigned char g_things;
/** Not 0 if the player has the lamp. */
static unsigned char g_lamp;
/** Not 0 if the player has the key. */
static unsigned char g_key;
/** A number that moves to the left. */
static unsigned char g_left;
/** A number that moves to the right. */
static unsigned char g_right;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_things = 0;
    g_things |= HAS_KEY;
    g_things |= HAS_LAMP;
    g_things &= ~HAS_KEY;
    g_lamp = g_things & HAS_LAMP;
    g_key = g_things & HAS_KEY;
    g_left = 5 << 2;
    g_right = g_left >> 1;
    g_right ^= 0xFF;
    for (;;) {
    }
}

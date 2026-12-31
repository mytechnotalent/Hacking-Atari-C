/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** 1 if the player has the key, else 0. */
static unsigned char g_has_key;
/** Column of the player. */
static unsigned char g_x;
/** 1 if the door is open, else 0. */
static unsigned char g_is_open;
/** 0 at the left, 1 in the middle, 2 at the right. */
static unsigned char g_side;
/** 1 if the player stands in the dark, else 0. */
static unsigned char g_is_dark;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_has_key = 1;
    g_x = 80;
    if (g_has_key && g_x == 80)
        g_is_open = 1;
    if (g_x < 50)
        g_side = 0;
    else if (g_x < 110)
        g_side = 1;
    else
        g_side = 2;
    if (!g_is_open || g_side == 2)
        g_is_dark = 1;
    for (;;) {
    }
}

/* FILE: main.c */
/** Row of the key. */
static unsigned char g_key_y;

/**
 * @brief Shows a key that falls, and both shots.
 */
static void SetScene(void) {
    if (++g_key_y > 80)
        g_key_y = 1;
    g_item_shown_x = 100;
    g_item_shown_y = g_key_y;
    g_item_shown_art = ITEM_KEY << 3;
    TIA.colup1 = COLOR_KEY;
    TIA.nusiz1 = SIZE_KEY;
    g_shot_xs[SHOT_BLAST] = 92;
    g_shot_ys[SHOT_BLAST] = 71;
    g_shot_xs[SHOT_SPIT] = 60;
    g_shot_ys[SHOT_SPIT] = 71;
}

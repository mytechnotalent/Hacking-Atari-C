/* FILE: main.c */
/* REMOVE: g_found g_all g_most */
/** The fewest coins in one level. */
static unsigned char g_least;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_least = 255;
    for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {
        if (g_coins[g_level] < g_least)
            g_least = g_coins[g_level];
    }
    for (;;) {
    }
}

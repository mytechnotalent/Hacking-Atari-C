/* FILE: main.c */
/** Keys of the player. */
static unsigned char g_keys;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 3;
    g_coins = 10;
    g_before = g_coins;
    g_coins = 25;
    g_keys = 7;
    for (;;) {
    }
}

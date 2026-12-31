/* FILE: main.c */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_coins = 10;
    g_before = 25;
    g_lives = g_coins;
    g_coins = g_before;
    g_before = g_lives;
    for (;;) {
    }
}

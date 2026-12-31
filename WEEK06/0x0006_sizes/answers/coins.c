/* FILE: main.c */
/* REMOVE: g_cold */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_big = 200;
    g_big += 100;
    g_big -= 20;
    g_low = g_big;
    g_high = g_big >> 8;
    for (;;) {
    }
}

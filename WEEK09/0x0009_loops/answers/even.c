/* FILE: main.c */
/* REMOVE: g_double */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_sum = 0;
    for (g_round = 2; g_round <= 20; g_round += 2) {
        g_sum += g_round;
    }
    for (;;) {
    }
}

/* FILE: main.c */
/* REMOVE: g_side g_is_dark */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_has_key = 1;
    g_x = 75;
    if (g_has_key && g_x > 70 && g_x < 90)
        g_is_open = 1;
    for (;;) {
    }
}

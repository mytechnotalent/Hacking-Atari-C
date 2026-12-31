/* FILE: main.c */
/**
 * @brief Counts the frames, and goes back one digit after one
 *        second.
 */
static void Count(void) {
    if (g_wait) {
        --g_wait;
        return;
    }
    g_wait = SECOND - 1;
    if (!g_digit)
        g_digit = 10;
    --g_digit;
}

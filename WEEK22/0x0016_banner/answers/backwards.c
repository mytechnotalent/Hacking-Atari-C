/* FILE: main.c */
/**
 * @brief Puts the digits 5 to 0 into the banner.
 */
static void WriteDigits(void) {
    g_place = 0;
    for (g_digit = 0; g_digit != BANNER_LETTERS; ++g_digit) {
        g_banner[g_place] = (5 - g_digit) << 3;
        ++g_place;
        g_banner[g_place] = (unsigned)g_font >> 8;
        ++g_place;
    }
}

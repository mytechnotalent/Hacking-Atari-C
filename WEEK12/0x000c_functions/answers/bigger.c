/* FILE: main.c */
/* REMOVE: SCORE_MOST g_stars PointsFor AddPoints */
/**
 * @brief Finds the bigger one of two numbers.
 *
 * @param a First number.
 * @param b Second number.
 * @return The bigger one.
 */
static unsigned char __fastcall__ Bigger(unsigned char a, unsigned char b) {
    if (a > b)
        return a;
    return b;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_score = Bigger(12, 40);
    for (;;) {
    }
}

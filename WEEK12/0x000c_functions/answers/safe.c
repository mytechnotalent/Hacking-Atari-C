/* FILE: main.c */
/* REMOVE: g_stars PointsFor */
/**
 * @brief Adds points to the score, but never more than fit.
 *
 * @param points Points to add.
 */
static void __fastcall__ AddPoints(unsigned char points) {
    if (points > SCORE_MOST - g_score)
        g_score = SCORE_MOST;
    else
        g_score += points;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    AddPoints(90);
    AddPoints(200);
    for (;;) {
    }
}

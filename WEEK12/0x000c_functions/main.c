/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Most points that fit on the screen. */
#define SCORE_MOST 99

/** Points of the player. */
static unsigned char g_score;
/** Points for two stars. */
static unsigned char g_stars;

/**
 * @brief Works out the points for some stars.
 * @param count Number of stars.
 * @return 10 points for each star.
 */
static unsigned char __fastcall__ PointsFor(unsigned char count) {
    unsigned char points = 0;
    while (count) {
        points += 10;
        --count;
    }
    return points;
}

/**
 * @brief Adds points to the score, but never more than fit.
 * @param points Points to add.
 */
static void __fastcall__ AddPoints(unsigned char points) {
    g_score += points;
    if (g_score > SCORE_MOST)
        g_score = SCORE_MOST;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_stars = PointsFor(2);
    AddPoints(g_stars);
    AddPoints(PointsFor(3));
    AddPoints(60);
    for (;;) {
    }
}

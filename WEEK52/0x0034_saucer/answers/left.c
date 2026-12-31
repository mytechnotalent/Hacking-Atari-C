/* FILE: saucer.c */
/**
 * @brief Sends the saucer away. The next one comes from the right.
 */
void SaucerInit(void) {
    g_lanes[0] = 0;
    g_saucer_x = EDGE_RIGHT;
    g_pause = SAUCER_PAUSE;
}
/**
 * @brief Flies one step to the left, until the edge of the screen.
 */
static void Fly(void) {
    --g_saucer_x;
    if (!g_saucer_x)
        SaucerInit();
}

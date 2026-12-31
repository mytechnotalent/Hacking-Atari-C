/* FILE: catcher.c */
/**
 * @brief Walks two pixels to the side.
 */
static void Walk(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_catcher_x != EDGE_LEFT)
        g_catcher_x -= 2;
    if (!(RIOT.swcha & JOY_RIGHT) && g_catcher_x != EDGE_RIGHT)
        g_catcher_x += 2;
    g_catcher_art = ART_CATCHER + (g_catcher_x & 4) * 2;
}

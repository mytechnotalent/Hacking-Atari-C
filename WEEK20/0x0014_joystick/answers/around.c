/* FILE: main.c */
/**
 * @brief Moves the sprite left or right. At the edge it comes back
 *        on the other side.
 */
static void MoveSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT))
        --g_x;
    if (!(RIOT.swcha & JOY_RIGHT))
        ++g_x;
    if (g_x == 255)
        g_x = EDGE_RIGHT;
    if (g_x > EDGE_RIGHT)
        g_x = 0;
}

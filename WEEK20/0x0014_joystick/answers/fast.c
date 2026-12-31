/* FILE: main.c */
/**
 * @brief Moves the sprite two pixels left or right.
 */
static void MoveSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_x >= 2)
        g_x -= 2;
    if (!(RIOT.swcha & JOY_RIGHT) && g_x < EDGE_RIGHT)
        g_x += 2;
}

/* FILE: keeper.c */
/**
 * @brief Walks left or right, and around the screen.
 */
static void WalkSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT)) {
        TIA.refp0 = FACE_LEFT;
        g_keeper_faces_left = 1;
        if (g_keeper_x == LEFT_EDGE)
            g_keeper_x = RIGHT_EDGE;
        else
            --g_keeper_x;
    } else if (!(RIOT.swcha & JOY_RIGHT)) {
        TIA.refp0 = 0;
        g_keeper_faces_left = 0;
        if (g_keeper_x == RIGHT_EDGE)
            g_keeper_x = LEFT_EDGE;
        else
            ++g_keeper_x;
    }
}

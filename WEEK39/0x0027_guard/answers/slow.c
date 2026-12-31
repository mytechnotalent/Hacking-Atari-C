/* FILE: guard.c */
/**
 * @brief Moves the guard in every fourth frame.
 */
void GuardUpdate(void) {
    if (g_time & 3)
        return;
    g_walk_x = g_guard_x;
    g_walk_y = g_guard_y;
    g_walk_way = g_way;
    Step();
}

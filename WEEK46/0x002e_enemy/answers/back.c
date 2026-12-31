/* FILE: swarm.c */
/**
 * @brief Flies the enemy to the left. At the end it begins again.
 */
void SwarmUpdate(void) {
    if (g_swarm_x == 0)
        g_swarm_x = EDGE_RIGHT;
    --g_swarm_x;
}

/* FILE: swarm.c */
/**
 * @brief Brings a new swarm, with a hole next to each enemy.
 */
void SwarmInit(void) {
    for (g_lane = 1; g_lane != LANE_COUNT; ++g_lane)
        g_lanes[g_lane] = g_lane & 1 ? 5 : 2;
    g_swarm_count = 9;
    g_swarm_x = 40;
    g_sky_gap = GAP_START;
    FindEnd();
}

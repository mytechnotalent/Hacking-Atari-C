/* FILE: swarm.c */
/**
 * @brief Works out how long the swarm waits.
 * Few enemies are fast.
 */
static void SetWait(void) {
    g_swarm_wait = g_swarm_count >> 1;
}

/* FILE: main.c */
/**
 * @brief Takes one life when the swarm has reached the ground. After
 *        that, a new swarm comes.
 */
static void CheckGround(void) {
    if (g_ship_broken || !SwarmHasLanded())
        return;
    SwarmInit();
    ShipBreak();
}

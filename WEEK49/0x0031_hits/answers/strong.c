/* FILE: swarm.c */
/**
 * @brief Takes one enemy out of the lane g_lane. The shot flies on.
 * @param enemy Bit of the enemy.
 */
static void __fastcall__ TakeEnemy(unsigned char enemy) {
    g_lanes[g_lane] ^= enemy;
    --g_swarm_count;
    ScoreAdd(g_points[g_lane]);
    SoundPlay(SOUND_HIT);
    FindEnd();
}

/* FILE: lanes.c */
/** Lanes with a star, one bit for each. Bit 0 is the top lane. */
#define STAR_LANES 0x01

/**
 * @brief Gets ready to fill the lanes, with two rocks in each.
 */
void LanesInit(void) {
    g_rock_size = 2;
    g_fill_lane = 0;
    g_fill_set = STAR_LANES;
}

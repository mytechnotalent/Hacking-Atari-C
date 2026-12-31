/* FILE: lanes.c */
/** Lanes with a star, one bit for each. Bit 0 is the top lane. */
static const unsigned char g_star_sets[SET_COUNT] = {
    0x08, 0x41, 0x2A, 0x5B, 0x6D, 0x3E, 0x77, 0x7F};
/** Rocks in one lane, a value for NUSIZ1, for each level. */
static const unsigned char g_rock_sizes[LEVEL_FAST + 1] = {
    0, 0, 1, 1, 2, 2, 4, 3, 2, 4, 6};

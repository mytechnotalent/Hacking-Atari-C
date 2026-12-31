/* FILE: main.c */
/* REMOVE: g_lamp g_key g_left g_right */
/** Bit 2: the player has the map. */
#define HAS_MAP 0x04

/**
 * @brief Program entry point.
 */
void main(void) {
    g_things = 0;
    g_things |= HAS_KEY;
    g_things |= HAS_LAMP;
    g_things |= HAS_MAP;
    g_things &= ~HAS_LAMP;
    for (;;) {
    }
}

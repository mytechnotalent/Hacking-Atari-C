/* FILE: main.c */
/* REMOVE: HAS_KEY HAS_LAMP g_lamp g_key g_right */
/** Number of bits that are 1. */
static unsigned char g_things;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_left = 0xB6;
    while (g_left) {
        g_things += g_left & 0x01;
        g_left >>= 1;
    }
    for (;;) {
    }
}

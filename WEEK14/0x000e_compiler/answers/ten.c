/* FILE: main.c */
/**
 * @brief Multiplies with the sign for times.
 */
void SlowWay(void) {
    RIOT.tim8t = 255;
    g_slow = g_number * 10;
    g_slow_time = 255 - RIOT.intim;
}

/**
 * @brief Moves the bits and adds. This only works for 10.
 */
void FastWay(void) {
    RIOT.tim8t = 255;
    g_fast = (g_number << 3) + (g_number << 1);
    g_fast_time = 255 - RIOT.intim;
}

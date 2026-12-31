/* FILE: eel.c */
/** Row in which the shy eel waits. */
#define SHY_Y 24

/** Hits that kill the eel. */
#define HEALTH 3

/**
 * @brief Swims for one frame.
 *
 * The eel is afraid of the foghorn and swims home.
 */
static void Swim(void) {
    if (g_item_held == ITEM_HORN) {
        SwimSideways(HOME_X);
        SwimUpDown(SHY_Y);
    } else if ((g_time & 1) || IsKeeperNear()) {
        Chase();
    }
}

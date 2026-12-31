/* FILE: guard.c */
/**
 * @brief Decides where the guard wants to go.
 * The first one follows the runner. The second one always guards
 * the coin.
 */
static void TakeAim(void) {
    if (g_guard && g_coin_y != ROW_HIDDEN) {
        g_aim_x = g_coin_x;
        g_aim_y = g_coin_y;
        return;
    }
    g_aim_x = g_runner_x;
    g_aim_y = g_runner_y;
}

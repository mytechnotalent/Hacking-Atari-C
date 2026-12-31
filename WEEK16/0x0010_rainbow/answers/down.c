/* FILE: main.c */
/**
 * @brief Gives each line another color.
 */
static void DrawRainbow(void) {
    for (g_line = 0; g_line != LINES; ++g_line) {
        TIA.wsync = 0;
        TIA.colubk = g_line - g_time;
    }
    TIA.wsync = 0;
    TIA.colubk = 0;
}

/* FILE: main.c */
/**
 * @brief Gives 16 lines the same color.
 */
static void DrawRainbow(void) {
    for (g_line = 0; g_line != LINES; ++g_line) {
        TIA.wsync = 0;
        TIA.colubk = (g_line & 0xF0) | 0x06;
    }
    TIA.wsync = 0;
    TIA.colubk = 0;
}

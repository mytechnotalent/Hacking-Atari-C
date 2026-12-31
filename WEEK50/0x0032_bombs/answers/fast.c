/* FILE: bomb.c */
/**
 * @brief Moves one bomb down, two rows at a time.
 * @param bomb Number of the bomb.
 */
static void __fastcall__ Move(unsigned char bomb) {
    if (g_ys[bomb] == ROW_HIDDEN)
        return;
    g_ys[bomb] += 2;
    if (g_ys[bomb] >= KERNEL_ROWS)
        g_ys[bomb] = ROW_HIDDEN;
}

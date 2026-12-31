/* FILE: main.c */
/* REMOVE: SIDES */
/**
 * @brief Tosses a coin. The result is 1 or 2.
 */
static void Roll(void) {
    g_dice = (Random() & 1) + 1;
}

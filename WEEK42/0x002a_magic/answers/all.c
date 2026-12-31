/* FILE: coin.c */
/**
 * @brief Checks if the coin is a magic one. All are, but the diamond.
 * @return 1 if it is, else 0.
 */
static unsigned char IsMagic(void) {
    return g_coins != COIN_DIAMOND;
}

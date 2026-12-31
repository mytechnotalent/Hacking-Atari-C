/* FILE: main.c */
/* REMOVE: g_lives g_score g_best g_is_over */
/** Coins of the player. */
static unsigned char g_coins;

/** Coins that the player has to pay. */
static unsigned char g_price;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_coins = 3;
    g_price = 5;
    if (g_coins >= g_price)
        g_coins -= g_price;
    for (;;) {
    }
}

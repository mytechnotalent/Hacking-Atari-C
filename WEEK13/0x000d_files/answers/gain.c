/* FILE: player.h */
/** Most lives that a player can have. */
#define LIVES_MOST 5

/**
 * @brief Gives the player one more life, if there is room.
 */
void PlayerGain(void);
/* FILE: player.c */
void PlayerGain(void) {
    if (g_lives < LIVES_MOST)
        ++g_lives;
}
/* FILE: main.c */
/**
 * @brief Program entry point.
 */
void main(void) {
    PlayerInit();
    PlayerGain();
    g_rounds = 1;
    while (PlayerLose()) {
        ++g_rounds;
    }
    for (;;) {
    }
}

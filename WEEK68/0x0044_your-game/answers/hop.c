/* FILE: star.c */
/* REMOVE: g_star_rooms */
/** Frames before the star hops to another place. */
#define HOP_TIME 180

/** Normal width of the star. */
#define SIZE_STAR 0x20

/** Stars that are caught. */
unsigned char g_item_held;

/** Which place of the table the star has. */
static unsigned char g_place;

/** Frames until the star hops. */
static unsigned char g_wait;

/**
 * @brief Sends the star to the next place of the table.
 */
static void Hop(void) {
    g_wait = HOP_TIME;
    if (++g_place == STAR_COUNT)
        g_place = 0;
}

/**
 * @brief Checks if the keeper touches the star.
 *
 * @return 1 if the star is touched, else 0.
 */
static unsigned char IsTouched(void) {
    unsigned char gap = g_star_xs[g_place] + REACH;
    gap -= g_keeper_x;
    if (gap > REACH + REACH)
        return 0;
    gap = g_star_ys[g_place] + REACH;
    gap -= g_keeper_y;
    return gap <= REACH + REACH;
}

void StarInit(void) {
    g_item_held = 0;
    g_place = 0;
    g_wait = HOP_TIME;
    g_item_floor_color = COLOR_SCORE;
    TIA.vdelp1 = DELAY_ON;
}

void StarUpdate(void) {
    if (g_item_held == STAR_COUNT)
        return;
    if (!--g_wait)
        Hop();
    if (!IsTouched())
        return;
    ++g_item_held;
    Hop();
    SoundPlay(SOUND_PICK_UP);
    if (g_item_held == STAR_COUNT)
        SoundPlaySong();
}

void StarShow(void) {
    g_item_shown_y = ROW_HIDDEN;
    if (g_item_held == STAR_COUNT)
        return;
    g_item_shown_x = g_star_xs[g_place];
    g_item_shown_y = g_star_ys[g_place];
    g_item_shown_art = ART_STAR;
    TIA.colup1 = COLOR_STAR;
    TIA.nusiz1 = SIZE_STAR;
}

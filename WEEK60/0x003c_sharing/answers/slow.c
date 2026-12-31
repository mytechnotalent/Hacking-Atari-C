/* FILE: item.c */
/** Counts frames. */
static unsigned char g_time;

/** Whether the button was already down. */
static unsigned char g_button_down;

/**
 * @brief Shows the next item that is in this room.
 *
 * Only every 16th frame it is the turn of another item.
 *
 * @return 1 if there is one, else 0.
 */
static unsigned char ShowNextItem(void) {
    unsigned char tries;
    if (!(++g_time & 0x0F))
        ++g_shown;
    for (tries = ITEM_COUNT; tries; --tries) {
        if (g_shown >= ITEM_COUNT)
            g_shown = 0;
        if (g_item_rooms[g_shown] != g_room) {
            ++g_shown;
            continue;
        }
        g_item_shown_x = g_xs[g_shown];
        g_item_shown_y = g_ys[g_shown];
        /* The floor has the sprite for the carried item. */
        if (g_item_shown_y > LAST_Y)
            g_item_shown_y = LAST_Y;
        g_item_shown_art = g_shown << 3;
        TIA.colup1 = g_colors[g_shown];
        TIA.refp1 = 0;
        TIA.nusiz1 = SIZE_ITEM;
        if (g_shown == g_item_held)
            HoldOut();
        return 1;
    }
    return 0;
}

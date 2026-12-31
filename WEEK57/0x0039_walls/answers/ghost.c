/* FILE: keeper.c */
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80

/** Sprite mirror bit, which makes the keeper face left. */
#define FACE_LEFT 0x08

/**
 * @brief Checks a pixel column next to the keeper.
 *
 * With the button down, every column is free.
 *
 * @param x Pixel column to check.
 * @return 1 if the keeper fits there, else 0.
 */
static unsigned char IsColumnFree(unsigned char x) {
    if (!(TIA.inpt4 & BUTTON_UP))
        return 1;
    g_room_probe_x = x;
    g_room_probe_y = g_keeper_y;
    if (RoomIsWall())
        return 0;
    g_room_probe_y += KEEPER_HEIGHT - 1;
    return !RoomIsWall();
}

/**
 * @brief Checks a row above or below the keeper.
 *
 * With the button down, every row is free.
 *
 * @param y Row to check.
 * @return 1 if the keeper fits there, else 0.
 */
static unsigned char IsRowFree(unsigned char y) {
    if (!(TIA.inpt4 & BUTTON_UP))
        return 1;
    g_room_probe_y = y;
    g_room_probe_x = g_keeper_x;
    if (RoomIsWall())
        return 0;
    g_room_probe_x += KEEPER_WIDTH - 1;
    return !RoomIsWall();
}

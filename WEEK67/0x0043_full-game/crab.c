/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "crab.h"
#include "item.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include "sound.h"
#include <atari2600.h>

/** Farthest left column of the crab. */
#define MIN_X 40
/** Farthest right column, as the crab is 16 pixels wide. */
#define MAX_X 104
/** Row of the crab, below the way in from the Rocks. */
#define CRAB_Y 56
/** Pixels left of the crab where it can pinch. */
#define PINCH_LEFT 5
/** Width of the whole pinch, in pixels. */
#define PINCH_WIDTH 18
/** Rows above or below the crab where it can pinch. */
#define PINCH_ROWS 5
/** Double width. */
#define SIZE_CRAB 0x25
/** Crab color, red. */
#define COLOR_CRAB 0x46
/** First picture row of the crab in g_item_art. */
#define ART_CRAB 48

/** Left edge in pixels. */
static unsigned char g_x;
/** Whether the crab walks left. */
static unsigned char g_left;

/**
 * @brief Walks back and forth.
 */
static void Walk(void) {
    /* Also brings it back from 0 at the start of the game. */
    if (g_x <= MIN_X)
        g_left = 0;
    else if (g_x == MAX_X)
        g_left = 1;
    if (g_left)
        --g_x;
    else
        ++g_x;
}

/**
 * @brief Checks if the crab touches the keeper.
 * @return 1 if the keeper is pinched, else 0.
 */
static unsigned char IsKeeperPinched(void) {
    unsigned char gap = g_keeper_x + PINCH_LEFT;
    gap -= g_x;
    if (gap > PINCH_WIDTH)
        return 0;
    gap = g_keeper_y + PINCH_ROWS;
    gap -= CRAB_Y;
    return gap <= PINCH_ROWS + PINCH_ROWS;
}

void CrabUpdate(void) {
    if (g_room != ROOM_PIER)
        return;
    Walk();
    if (IsKeeperPinched()) {
        RoomEnter(ROOM_ROCKS);
        KeeperInit();
        SoundPlay(SOUND_KEEPER_HIT);
    }
}

void CrabShow(void) {
    g_item_shown_x = g_x;
    g_item_shown_y = CRAB_Y;
    g_item_shown_art = ART_CRAB;
    TIA.colup1 = COLOR_CRAB;
    TIA.nusiz1 = SIZE_CRAB;
    /* The picture flips now and then, so the legs move. */
    TIA.refp1 = g_x;
}

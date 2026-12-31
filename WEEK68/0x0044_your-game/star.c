/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "star.h"
#include "keeper.h"
#include "room.h"
#include "sound.h"
#include <atari2600.h>

/** Normal width of the star. */
#define SIZE_STAR 0x20
/** Color of the star, white. */
#define COLOR_STAR 0x0E
/** Color of the score in the floor, black. */
#define COLOR_SCORE 0x00
/** Delays the star sprite until the keeper sprite is set. */
#define DELAY_ON 0x01
/** Row that hides the star, because it is off the screen. */
#define ROW_HIDDEN 200
/** Farthest that the keeper can reach, in pixels or rows. */
#define REACH 7
/** First picture row of the star in g_item_art. */
#define ART_STAR 80

/** Stars that are caught. */
unsigned char g_item_held;
/** Color of the score in the floor. */
unsigned char g_item_floor_color;
/** Left edge of the star on screen. */
unsigned char g_item_shown_x;
/** Top row of the star on screen. */
unsigned char g_item_shown_y;
/** First picture row of the star on screen. */
unsigned char g_item_shown_art;

/** Digits from 0 to 9 and the star. The first row is empty. */
const unsigned char g_item_art[] = {
    0x00, 0x3C, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x18,
    0x38, 0x18, 0x18, 0x18, 0x18, 0x3C, 0x00, 0x3C, 0x66, 0x06,
    0x0C, 0x18, 0x30, 0x7E, 0x00, 0x3C, 0x66, 0x06, 0x1C, 0x06,
    0x66, 0x3C, 0x00, 0x0C, 0x1C, 0x3C, 0x6C, 0x7E, 0x0C, 0x0C,
    0x00, 0x7E, 0x60, 0x7C, 0x06, 0x06, 0x66, 0x3C, 0x00, 0x3C,
    0x60, 0x7C, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x7E, 0x06, 0x0C,
    0x18, 0x18, 0x30, 0x30, 0x00, 0x3C, 0x66, 0x66, 0x3C, 0x66,
    0x66, 0x3C, 0x00, 0x3C, 0x66, 0x66, 0x3E, 0x06, 0x0C, 0x38,
    0x18, 0x18, 0xFF, 0x7E, 0x3C, 0x7E, 0x66, 0x00};
/** Room of each star. */
static const unsigned char g_star_rooms[] =
    {0, 0, 0, 0, 0, 0, 0, 0, 0};
/** Left edge of each star. */
static const unsigned char g_star_xs[] =
    {20, 132, 20, 132, 76, 52, 100, 76, 140};
/** Top row of each star. */
static const unsigned char g_star_ys[] =
    {12, 12, 76, 76, 28, 60, 60, 76, 48};

/**
 * @brief Checks if the keeper touches the next star.
 * @return 1 if it is touched, else 0.
 */
static unsigned char IsTouched(void) {
    unsigned char gap;
    if (g_star_rooms[g_item_held] != g_room)
        return 0;
    gap = g_star_xs[g_item_held] + REACH;
    gap -= g_keeper_x;
    if (gap > REACH + REACH)
        return 0;
    gap = g_star_ys[g_item_held] + REACH;
    gap -= g_keeper_y;
    return gap <= REACH + REACH;
}

void StarInit(void) {
    g_item_held = 0;
    g_item_floor_color = COLOR_SCORE;
    TIA.vdelp1 = DELAY_ON;
}

void StarUpdate(void) {
    if (g_item_held == STAR_COUNT || !IsTouched())
        return;
    ++g_item_held;
    SoundPlay(SOUND_PICK_UP);
    if (g_item_held == STAR_COUNT)
        SoundPlaySong();
}

void StarShow(void) {
    g_item_shown_y = ROW_HIDDEN;
    if (g_item_held == STAR_COUNT ||
        g_star_rooms[g_item_held] != g_room)
        return;
    g_item_shown_x = g_star_xs[g_item_held];
    g_item_shown_y = g_star_ys[g_item_held];
    g_item_shown_art = ART_STAR;
    TIA.colup1 = COLOR_STAR;
    TIA.nusiz1 = SIZE_STAR;
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "place.h"
#include <atari2600.h>

/** Rows of the sprite. */
#define SPRITE_ROWS 8
/** Scanlines above the sprite. */
#define LINES_ABOVE 90
/** Color of the sprite, yellow. */
#define COLOR_SPRITE 0x1E
/** Farthest right column of the sprite. */
#define EDGE_RIGHT 152

/** Column of the sprite. */
static unsigned char g_x;
/** Row of the sprite that is drawn. */
static unsigned char g_row;

/** Picture of the sprite, one byte for each row. */
static const unsigned char g_art[SPRITE_ROWS] = {
    0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C};

/**
 * @brief Waits for some scanlines.
 * @param lines Number of the scanlines.
 */
static void __fastcall__ Skip(unsigned char lines) {
    while (lines) {
        TIA.wsync = 0;
        --lines;
    }
}

/**
 * @brief Draws the sprite, two scanlines for each row.
 */
static void DrawSprite(void) {
    for (g_row = 0; g_row != SPRITE_ROWS; ++g_row) {
        TIA.wsync = 0;
        TIA.grp0 = g_art[g_row];
        TIA.wsync = 0;
    }
    TIA.wsync = 0;
    TIA.grp0 = 0;
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    DrawSprite();
    FrameEndPicture();
}

/**
 * @brief Moves the sprite one pixel, and back to the left at the
 *        end.
 */
static void Move(void) {
    ++g_x;
    if (g_x > EDGE_RIGHT)
        g_x = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_SPRITE;
    for (;;) {
        FrameBegin();
        PlaceFirst(g_x);
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        Move();
        FrameWaitEnd();
    }
}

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
/** Color of the sprite, yellow. */
#define COLOR_SPRITE 0x1E
/** Farthest right column of the sprite. */
#define EDGE_RIGHT 152
/** Lowest place of the sprite. */
#define EDGE_LOW 160
/** Joystick up bit, 0 while pressed. */
#define JOY_UP 0x10
/** Joystick down bit, 0 while pressed. */
#define JOY_DOWN 0x20
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80

/** Column of the sprite. */
static unsigned char g_x;
/** Scanlines above the sprite. */
static unsigned char g_y;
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
    Skip(g_y);
    DrawSprite();
    FrameEndPicture();
}

/**
 * @brief Moves the sprite left or right.
 */
static void MoveSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_x)
        --g_x;
    if (!(RIOT.swcha & JOY_RIGHT) && g_x != EDGE_RIGHT)
        ++g_x;
}

/**
 * @brief Moves the sprite up or down.
 */
static void MoveUpDown(void) {
    if (!(RIOT.swcha & JOY_UP) && g_y)
        --g_y;
    if (!(RIOT.swcha & JOY_DOWN) && g_y != EDGE_LOW)
        ++g_y;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_SPRITE;
    g_x = 76;
    g_y = 90;
    for (;;) {
        FrameBegin();
        PlaceFirst(g_x);
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        MoveSideways();
        MoveUpDown();
        FrameWaitEnd();
    }
}

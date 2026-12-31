/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Rows of the drawing. */
#define ROWS 11
/** Scanlines in one row. */
#define ROW_LINES 16
/** Color of the walls, orange. */
#define COLOR_WALLS 0x38
/** Value that mirrors the right half. */
#define MIRROR 0x01

/** Row that is drawn. */
static unsigned char g_row;
/** Scanlines that are left in the row. */
static unsigned char g_lines;

/** Walls in columns 0 to 3 of each row. */
static const unsigned char g_pf0[ROWS] = {
    0xF0, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0xF0};
/** Walls in columns 4 to 11 of each row. */
static const unsigned char g_pf1[ROWS] = {
    0xFF, 0x00, 0x18, 0x18, 0x18, 0x00, 0x20, 0x10, 0x0F, 0x00, 0xFF};
/** Walls in columns 12 to 19 of each row. */
static const unsigned char g_pf2[ROWS] = {
    0xFF, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x00, 0xFF};

/**
 * @brief Draws one row. All walls must be ready before the beam
 *        comes to them.
 */
static void DrawRow(void) {
    TIA.wsync = 0;
    TIA.pf0 = g_pf0[g_row];
    TIA.pf1 = g_pf1[g_row];
    TIA.pf2 = g_pf2[g_row];
    for (g_lines = ROW_LINES - 1; g_lines; --g_lines)
        TIA.wsync = 0;
}

/**
 * @brief Draws all rows.
 */
static void DrawWalls(void) {
    for (g_row = 0; g_row != ROWS; ++g_row)
        DrawRow();
    TIA.wsync = 0;
    TIA.pf0 = 0;
    TIA.pf1 = 0;
    TIA.pf2 = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colupf = COLOR_WALLS;
    TIA.ctrlpf = MIRROR;
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        FrameBeginPicture();
        DrawWalls();
        FrameEndPicture();
        FrameBeginOverscan();
        FrameWaitEnd();
    }
}

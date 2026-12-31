/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "picture.h"
#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Bands of a room. */
#define BANDS 12
/** Scanlines of a band. */
#define BAND_LINES 16
/** Value that makes the screen dark. */
#define BLANK_ON 0x02

/** Table entry of the band that is drawn. */
static unsigned char g_entry;
/** Bands that are left. */
static unsigned char g_bands;
/** Lines of the band that are left. */
static unsigned char g_lines;

/**
 * @brief Draws one band of the room.
 *
 * The stores come first, because the beam is fast.
 */
static void DrawBand(void) {
    TIA.wsync = 0;
    TIA.vblank = 0;
    TIA.pf0 = g_room_pf0[g_entry];
    TIA.pf1 = g_room_pf1[g_entry];
    TIA.pf2 = g_room_pf2[g_entry];
    for (g_lines = BAND_LINES - 1; g_lines; --g_lines)
        TIA.wsync = 0;
}

void PictureDraw(void) {
    g_entry = g_room_first;
    for (g_bands = BANDS; g_bands; --g_bands) {
        DrawBand();
        ++g_entry;
    }
    TIA.wsync = 0;
    TIA.vblank = BLANK_ON;
}

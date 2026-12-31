/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Lines with a color of their own. */
#define LINES 180

/** Counts the frames. */
static unsigned char g_time;
/** Counts the lines of the picture. */
static unsigned char g_line;

/**
 * @brief Gives each line another color.
 */
static void DrawRainbow(void) {
    for (g_line = 0; g_line != LINES; ++g_line) {
        TIA.wsync = 0;
        TIA.colubk = g_line + g_time;
    }
    TIA.wsync = 0;
    TIA.colubk = 0;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        FrameBeginPicture();
        DrawRainbow();
        FrameEndPicture();
        FrameBeginOverscan();
        ++g_time;
        FrameWaitEnd();
    }
}

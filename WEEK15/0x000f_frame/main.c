/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Color of the picture, blue. */
#define MY_COLOR 0x94

/** Counts the frames. */
static unsigned char g_time;

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        TIA.colubk = MY_COLOR;
        FrameBeginPicture();
        FrameEndPicture();
        FrameBeginOverscan();
        ++g_time;
        FrameWaitEnd();
    }
}

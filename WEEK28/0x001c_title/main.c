/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "screen.h"

/**
 * @brief Program entry point.
 */
void main(void) {
    FrameBeginOverscan();
    for (;;) {
        ScreenShow(SCREEN_TITLE);
        ScreenShow(SCREEN_OVER);
    }
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "picture.h"
#include "room.h"

/**
 * @brief Program entry point.
 */
void main(void) {
    RoomInit();
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        PictureDraw();
        FrameBeginOverscan();
        FrameWaitEnd();
    }
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "keeper.h"
#include "kernel.h"
#include "room.h"
#include "shot.h"
#include "sound.h"
#include "star.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    RoomInit();
    KeeperInit();
    StarInit();
    ShotClear();
    SoundInit();
}

/**
 * @brief Runs the game logic that fits in overscan.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET)) {
        StartGame();
        return;
    }
    KeeperUpdate();
    StarUpdate();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    StartGame();
    for (;;) {
        FrameBegin();
        SoundUpdate();
        StarShow();
        KernelPlaceSprites();
        FrameWaitVisible();
        KernelDraw();
        FrameBeginOverscan();
        UpdateGame();
        FrameWaitEnd();
    }
}

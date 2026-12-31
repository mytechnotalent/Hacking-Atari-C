/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "crab.h"
#include "eel.h"
#include "frame.h"
#include "gate.h"
#include "item.h"
#include "keeper.h"
#include "kernel.h"
#include "lamp.h"
#include "room.h"
#include "shot.h"
#include "sound.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    RoomInit();
    KeeperInit();
    ItemInit();
    GateInit();
    LampInit();
    EelInit();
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
    if (g_lamp_lit) {
        LampShine();
        return;
    }
    KeeperUpdate();
    CrabUpdate();
    EelUpdate();
    LampUpdate();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    StartGame();
    for (;;) {
        FrameBegin();
        SoundUpdate();
        ShotUpdate();
        GateUpdate();
        ItemUpdate();
        KernelPlaceSprites();
        FrameWaitVisible();
        KernelDraw();
        FrameBeginOverscan();
        UpdateGame();
        FrameWaitEnd();
    }
}

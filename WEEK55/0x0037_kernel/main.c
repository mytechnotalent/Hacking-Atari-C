/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "item.h"
#include "keeper.h"
#include "kernel.h"
#include "room.h"
#include "shot.h"
#include <atari2600.h>

/** Color of the key, brass. */
#define COLOR_KEY 0x2A
/** Normal width, and a shot four pixels wide. */
#define SIZE_KEY 0x20

/**
 * @brief Shows a key and both shots, to try the kernel.
 *
 * Call it in every frame. The kernel needs the color of the
 * key for the floor, so it must be set again.
 */
static void SetScene(void) {
    g_item_shown_x = 100;
    g_item_shown_y = 60;
    g_item_shown_art = ITEM_KEY << 3;
    TIA.colup1 = COLOR_KEY;
    TIA.nusiz1 = SIZE_KEY;
    g_shot_xs[SHOT_BLAST] = 92;
    g_shot_ys[SHOT_BLAST] = 71;
    g_shot_xs[SHOT_SPIT] = 60;
    g_shot_ys[SHOT_SPIT] = 71;
}

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    RoomInit();
    KeeperInit();
    ItemInit();
    ShotClear();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    StartGame();
    for (;;) {
        FrameBegin();
        ItemUpdate();
        SetScene();
        KernelPlaceSprites();
        FrameWaitVisible();
        KernelDraw();
        FrameBeginOverscan();
        FrameWaitEnd();
    }
}

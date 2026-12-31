/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "runner.h"
#include "art.h"
#include "kernel.h"
#include "maze.h"
#include "score.h"
#include "sound.h"
#include <atari2600.h>

/** Column of the start. */
#define START_X 72
/** Row of the start. */
#define START_Y 72
/** Value that mirrors a sprite. */
#define MIRROR_ON 0x08

/** Frames until the caught runner is gone, or 0. */
unsigned char g_caught;
/** Where the runner goes. */
unsigned char g_runner_way;
/** Where the player wants to go next. */
static unsigned char g_wish;

/** Joystick bit of each direction: up, right, down, left. */
static const unsigned char g_stick_bits[] = {0x10, 0x80, 0x20, 0x40};

void RunnerInit(void) {
    g_runner_x = START_X;
    g_runner_y = START_Y;
    g_runner_art = ART_RUNNER;
    g_runner_way = GO_LEFT;
    g_wish = GO_LEFT;
    g_runner_side = MIRROR_ON;
    g_caught = 0;
}

/**
 * @brief Reads the joystick. The last wish stays until a new one.
 *
 * On a slant, two directions are pressed. The one that is not the
 * way of the runner wins, so it turns at the next corner.
 */
void RunnerReadStick(void) {
    unsigned char way;
    for (way = 0; way != GO_COUNT; ++way) {
        if (RIOT.swcha & g_stick_bits[way])
            continue;
        g_wish = way;
        if (way != g_runner_way)
            return;
    }
}

/**
 * @brief Decides where the runner goes between two cells. There it
 *        can only turn around.
 * @return 1, because the way is always open.
 */
static unsigned char FindBetween(void) {
    if ((g_wish ^ g_runner_way) != GO_BACK)
        g_walk_way = g_runner_way;
    return 1;
}

/**
 * @brief Decides where the runner goes, and puts it into g_walk_way.
 * @return 1 if the runner can go there, else 0.
 */
static unsigned char FindWay(void) {
    g_walk_way = g_wish;
    if (!MazeIsOnCell())
        return FindBetween();
    if (MazeIsOpen())
        return 1;
    g_walk_way = g_runner_way;
    return MazeIsOpen();
}

/**
 * @brief Looks to the side in which the runner goes.
 */
static void Look(void) {
    if (g_runner_way == GO_LEFT)
        g_runner_side = MIRROR_ON;
    if (g_runner_way == GO_RIGHT)
        g_runner_side = 0;
}

/**
 * @brief Walks one step in the direction g_walk_way.
 */
static void Walk(void) {
    g_runner_way = g_walk_way;
    Look();
    MazeWalk();
    g_runner_x = g_walk_x;
    g_runner_y = g_walk_y;
    g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;
}

void RunnerUpdate(void) {
    g_walk_x = g_runner_x;
    g_walk_y = g_runner_y;
    if (FindWay())
        Walk();
}

void RunnerCatch(void) {
    g_caught = CAUGHT_TIME;
    --g_lives;
    SoundPlay(SOUND_CAUGHT);
}

void RunnerShowCaught(void) {
    --g_caught;
    if (g_caught < CAUGHT_TIME / 2)
        g_runner_art = ART_CAUGHT + 8;
    else
        g_runner_art = ART_CAUGHT;
}

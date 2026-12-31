/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "ship.h"
#include "art.h"
#include "bomb.h"
#include "kernel.h"
#include "score.h"
#include "sound.h"
#include <atari2600.h>

/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Column of a new ship. */
#define START_X 76
/** Farthest left column of the ship. */
#define EDGE_LEFT 4
/** Farthest right column of the ship. */
#define EDGE_RIGHT 148
/** Rows that the shot flies in one frame. */
#define SHOT_SPEED 3
/** Frames of the burst. */
#define BURST_TIME 6

/** Frames until the broken ship is gone, or 0. */
unsigned char g_ship_broken;

void ShipInit(void) {
    g_ship_x = START_X;
    g_ship_art = ART_SHIP;
    g_ship_broken = 0;
    g_burst = 0;
    g_shot_y = ROW_HIDDEN;
}

/**
 * @brief Moves the ship one pixel.
 */
static void Fly(void) {
    if (!(RIOT.swcha & JOY_LEFT) && g_ship_x != EDGE_LEFT)
        --g_ship_x;
    if (!(RIOT.swcha & JOY_RIGHT) && g_ship_x != EDGE_RIGHT)
        ++g_ship_x;
}

/**
 * @brief Starts a shot if the button is pressed.
 */
static void Shoot(void) {
    if (TIA.inpt4 & BUTTON_UP)
        return;
    g_shot_x = g_ship_x + 3;
    g_shot_y = SHIP_Y - SHOT_SPEED;
    SoundPlay(SOUND_SHOT);
}

/**
 * @brief Moves the shot up. There is only one at a time.
 */
static void MoveShot(void) {
    if (g_shot_y == ROW_HIDDEN)
        Shoot();
    else if (g_shot_y > SHOT_SPEED)
        g_shot_y -= SHOT_SPEED;
    else
        g_shot_y = ROW_HIDDEN;
}

void ShipUpdate(void) {
    Fly();
    if (!g_burst) {
        MoveShot();
        return;
    }
    --g_burst;
    if (!g_burst)
        g_shot_y = ROW_HIDDEN;
}

void ShipBurst(void) {
    g_shot_x = g_shot_x > 3 ? g_shot_x - 3 : 0;
    g_burst = BURST_TIME;
}

void ShipBreak(void) {
    BombClear();
    g_ship_broken = SHIP_BREAK_TIME;
    --g_lives;
    SoundPlay(SOUND_SHIP);
}

void ShipShowBroken(void) {
    --g_ship_broken;
    g_ship_art = ART_BROKEN + (g_ship_broken & 8);
    if (g_ship_broken < SHIP_BREAK_TIME / 3)
        g_ship_art = ART_EMPTY;
}

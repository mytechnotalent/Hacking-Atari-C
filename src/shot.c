/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "shot.h"
#include "eel.h"
#include "keeper.h"
#include "room.h"
#include "sound.h"

/** Row that means there is no shot. */
#define ROW_NONE 200
/** Farthest right column of a shot. */
#define LAST_X 156
/** Pixels a shot flies each frame. */
#define SPEED 3
/** Rows from the top of the shooter to its shot. */
#define MUZZLE_ROW 3
/** Pixels a shot may touch left of its target. */
#define HIT_LEFT 3
/** Width in which a shot hits the eel. */
#define HIT_EEL 18
/** Width in which a shot hits the keeper. */
#define HIT_KEEPER 9
/** Last row of a target that can be hit. */
#define HIT_ROWS 7

/** Column of each shot. */
unsigned char g_shot_xs[SHOT_COUNT];
/** Row of each shot. */
unsigned char g_shot_ys[SHOT_COUNT];
/** Whether each shot flies left. */
static unsigned char g_lefts[SHOT_COUNT];

void ShotClear(void) {
    g_shot_ys[SHOT_BLAST] = ROW_NONE;
    g_shot_ys[SHOT_SPIT] = ROW_NONE;
}

void __fastcall__ ShotFire(unsigned char shot) {
    if (g_shot_ys[shot] != ROW_NONE)
        return;
    if (shot == SHOT_BLAST) {
        g_shot_xs[SHOT_BLAST] = g_keeper_x;
        g_shot_ys[SHOT_BLAST] = g_keeper_y + MUZZLE_ROW;
        g_lefts[SHOT_BLAST] = g_keeper_faces_left;
        SoundPlay(SOUND_BLAST);
        return;
    }
    g_shot_xs[SHOT_SPIT] = g_eel_x;
    g_shot_ys[SHOT_SPIT] = g_eel_y + MUZZLE_ROW;
    g_lefts[SHOT_SPIT] = g_eel_left;
    SoundPlay(SOUND_SPIT);
}

/**
 * @brief Moves one shot and removes it at the screen edge.
 * @param i Shot to move.
 */
static void Fly(unsigned char i) {
    if (g_shot_ys[i] == ROW_NONE)
        return;
    if (g_lefts[i])
        g_shot_xs[i] -= SPEED;
    else
        g_shot_xs[i] += SPEED;
    /* Past the left edge wraps to a high number. */
    if (g_shot_xs[i] > LAST_X)
        g_shot_ys[i] = ROW_NONE;
}

/**
 * @brief Checks if the blast hits the eel.
 */
static void CheckBlast(void) {
    unsigned char gap = g_shot_ys[SHOT_BLAST] - g_eel_y;
    if (gap > HIT_ROWS)
        return;
    gap = g_shot_xs[SHOT_BLAST] + HIT_LEFT;
    gap -= g_eel_x;
    if (gap > HIT_EEL)
        return;
    g_shot_ys[SHOT_BLAST] = ROW_NONE;
    EelHit();
}

/**
 * @brief Checks if the spit hits a rock or the keeper.
 *
 * The blast goes through rocks, because the eel hides in them.
 */
static void CheckSpit(void) {
    unsigned char gap;
    if (g_shot_ys[SHOT_SPIT] == ROW_NONE)
        return;
    gap = g_shot_ys[SHOT_SPIT] - g_keeper_y;
    if (gap <= HIT_ROWS) {
        gap = g_shot_xs[SHOT_SPIT] + HIT_LEFT;
        gap -= g_keeper_x;
        if (gap <= HIT_KEEPER) {
            EelCatchKeeper();
            return;
        }
    }
    g_room_probe_x = g_shot_xs[SHOT_SPIT];
    g_room_probe_y = g_shot_ys[SHOT_SPIT];
    if (RoomIsWall())
        g_shot_ys[SHOT_SPIT] = ROW_NONE;
}

void ShotUpdate(void) {
    Fly(SHOT_BLAST);
    Fly(SHOT_SPIT);
    CheckSpit();
    CheckBlast();
}

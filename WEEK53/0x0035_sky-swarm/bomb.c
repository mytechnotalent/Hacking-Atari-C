/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "bomb.h"
#include "kernel.h"
#include "random.h"
#include "score.h"
#include "swarm.h"
#include <atari2600.h>

/** Most bombs at the same time. */
#define BOMB_COUNT 2
/** Waves after which both bombs fall. */
#define WAVE_TWO_BOMBS 2
/** Bits of the random number that must be 0 for a bomb. */
#define BOMB_CHANCE 0x1F
/** Color of the bombs. */
#define COLOR_BOMB 0x1E
/** Width of a bomb, a value for CTRLPF. */
#define SIZE_BOMB 0x10

/** Column of each bomb. */
static unsigned char g_xs[BOMB_COUNT];
/** Top row of each bomb. */
static unsigned char g_ys[BOMB_COUNT];
/** Number of the bomb whose turn it is. */
static unsigned char g_turn;

void BombClear(void) {
    g_ys[0] = ROW_HIDDEN;
    g_ys[1] = ROW_HIDDEN;
    /* The bomb is the ball. It has the color of the playfield. */
    TIA.colupf = COLOR_BOMB;
    TIA.ctrlpf = SIZE_BOMB;
}

/**
 * @brief Drops a bomb now and then.
 * @param bomb Number of the bomb.
 */
static void __fastcall__ TryDrop(unsigned char bomb) {
    if (g_ys[bomb] != ROW_HIDDEN || (Random() & BOMB_CHANCE) ||
        !SwarmFindBomber())
        return;
    g_xs[bomb] = g_from_x;
    g_ys[bomb] = g_from_y;
}

/**
 * @brief Moves one bomb down.
 * @param bomb Number of the bomb.
 */
static void __fastcall__ Move(unsigned char bomb) {
    if (g_ys[bomb] == ROW_HIDDEN)
        return;
    ++g_ys[bomb];
    if (g_ys[bomb] >= KERNEL_ROWS)
        g_ys[bomb] = ROW_HIDDEN;
}

void BombUpdate(void) {
    /* Only one of them can fall in each frame. */
    if ((g_time & 1) && g_wave >= WAVE_TWO_BOMBS)
        TryDrop(1);
    else
        TryDrop(0);
    Move(0);
    Move(1);
}

void BombShow(void) {
    g_turn = g_time & 1;
    if (g_ys[g_turn] == ROW_HIDDEN)
        g_turn ^= 1;
    g_bomb_x = g_xs[g_turn];
    g_bomb_y = g_ys[g_turn];
}

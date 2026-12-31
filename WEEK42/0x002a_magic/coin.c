/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "coin.h"
#include "guard.h"
#include "kernel.h"
#include "maze.h"
#include "random.h"
#include "score.h"
#include "sound.h"

/** Coins of one level. */
#define COINS 9
/** The last coin of a level. */
#define COIN_DIAMOND 1
/** Pixels from the cell to the coin. */
#define COIN_ROOM_X 3
/** Pixels from the cell to the diamond, which is as wide as it. */
#define DIAMOND_ROOM_X 1
/** Rows from the cell to the coin. */
#define COIN_ROOM_Y 3
/** Width of a coin, a value for NUSIZ0. */
#define SIZE_COIN 0x20
/** Width of a magic coin, every now and then. */
#define SIZE_MAGIC 0x10
/** Width of the diamond. */
#define SIZE_DIAMOND 0x30
/** Points for a coin. */
#define COIN_POINTS 0x10
/** Points for the diamond. */
#define DIAMOND_POINTS 0x50

/** Coins that are left in this level. */
unsigned char g_coins;

void CoinInit(void) {
    g_coins = COINS;
    g_coin_y = ROW_HIDDEN;
}

/**
 * @brief Checks if the coin is a magic one.
 * @return 1 if it is, else 0.
 */
static unsigned char IsMagic(void) {
    return g_coins == 6 || g_coins == 3;
}

/**
 * @brief Tries one cell. The one to the right of it must be open.
 * @return 1 if it is, else 0.
 */
static unsigned char FindCell(void) {
    g_walk_way = GO_RIGHT;
    g_walk_x = (Random() ^ g_time) & 0x78;
    g_walk_y = Random() & 0x78;
    return g_walk_y < MAZE_LINES * CELL && MazeIsOpen();
}

/**
 * @brief Puts the coin into the open cell that was found, or into
 *        the same cell on the other side of the maze.
 */
static void PutCoin(void) {
    if (g_time & 2)
        g_walk_x = SCREEN_WIDTH - CELL * 3 - g_walk_x;
    g_coin_x = g_walk_x + CELL + DIAMOND_ROOM_X;
    if (g_coins != COIN_DIAMOND)
        g_coin_x += COIN_ROOM_X - DIAMOND_ROOM_X;
    g_coin_y = g_walk_y + COIN_ROOM_Y;
}

void CoinUpdate(void) {
    if (g_coin_y == ROW_HIDDEN && FindCell())
        PutCoin();
}

void CoinShow(void) {
    g_coin_size = SIZE_COIN;
    if (g_coins == COIN_DIAMOND)
        g_coin_size = SIZE_DIAMOND;
    else if (IsMagic())
        g_coin_size = g_time & 4 ? SIZE_COIN : SIZE_MAGIC;
}

void CoinTake(void) {
    ScoreAdd(g_coins == COIN_DIAMOND ? DIAMOND_POINTS : COIN_POINTS);
    SoundPlay(g_coins == COIN_DIAMOND ? SOUND_DIAMOND : SOUND_COIN);
    if (IsMagic())
        GuardScare();
    --g_coins;
    g_coin_y = ROW_HIDDEN;
}

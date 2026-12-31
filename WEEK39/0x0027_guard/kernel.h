/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows of the maze. Each row is two scanlines. */
#define KERNEL_ROWS 88
/** Row that hides the coin. */
#define ROW_HIDDEN 200

/** First line of the maze in the tables. */
extern unsigned char g_maze_first;
/** Left edge of the runner, 0 to 159. */
extern unsigned char g_runner_x;
/** Top row of the runner, 1 to 80. */
extern unsigned char g_runner_y;
/** First line of the picture of the runner in g_art. */
extern unsigned char g_runner_art;
/** 0, or 8 to mirror the runner. */
extern unsigned char g_runner_side;
/** Left edge of the guard on screen. */
extern unsigned char g_guard_x;
/** Top row of the guard on screen. */
extern unsigned char g_guard_y;
/** First line of the picture of the guard in g_art. */
extern unsigned char g_guard_art;
/** Color of the guard on screen. */
extern unsigned char g_guard_color;
/** Column of the coin. */
extern unsigned char g_coin_x;
/** Top row of the coin, or ROW_HIDDEN. */
extern unsigned char g_coin_y;
/** Width of the coin, a value for NUSIZ0. */
extern unsigned char g_coin_size;

/**
 * @brief Moves the text and the coin into place.
 */
void KernelPlace(void);

/**
 * @brief Draws the text and the whole maze. Must follow
 *        FrameWaitVisible.
 */
void KernelDraw(void);

#endif

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows of the maze. Each row is two scanlines. */
#define KERNEL_ROWS 88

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

/**
 * @brief Moves the text into place.
 */
void KernelPlace(void);

/**
 * @brief Draws the text and the whole maze. Must follow
 *        FrameWaitVisible.
 */
void KernelDraw(void);

#endif

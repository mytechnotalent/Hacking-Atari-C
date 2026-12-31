/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef MAZE_H
#define MAZE_H

/** Number of mazes. */
#define MAZE_COUNT 6
/** Lines of one maze. */
#define MAZE_LINES 11
/** Width of one cell in pixels, and its height in rows. */
#define CELL 8
/** Pixels in one scanline. */
#define SCREEN_WIDTH 160

/** Direction up. The others follow clockwise. */
#define GO_UP 0
/** Direction right. */
#define GO_RIGHT 1
/** Direction down. */
#define GO_DOWN 2
/** Direction left. */
#define GO_LEFT 3
/** Number of directions. */
#define GO_COUNT 4
/** Turns a direction around when it is added with ^. */
#define GO_BACK 2

/** Walls of all mazes. */
extern const unsigned char g_maze_pf0[];
/** Walls of all mazes. */
extern const unsigned char g_maze_pf1[];
/** Walls of all mazes. */
extern const unsigned char g_maze_pf2[];
/** Column of the one that walks, 0 to 159. */
extern unsigned char g_walk_x;
/** Row of the one that walks, 0 to 80. */
extern unsigned char g_walk_y;
/** Direction of the one that walks, such as GO_UP. */
extern unsigned char g_walk_way;

/**
 * @brief Opens the maze for the level g_level.
 */
void MazeInit(void);

/**
 * @brief Checks if g_walk_x and g_walk_y are exactly on a cell.
 * @return 1 if they are, else 0. Only there one can turn.
 */
unsigned char MazeIsOnCell(void);

/**
 * @brief Checks the next cell in the direction g_walk_way.
 * @return 1 if it is open, else 0.
 */
unsigned char MazeIsOpen(void);

/**
 * @brief Moves g_walk_x and g_walk_y one step.
 */
void MazeWalk(void);

#endif

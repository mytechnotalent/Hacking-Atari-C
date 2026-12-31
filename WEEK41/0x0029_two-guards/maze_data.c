/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "maze.h"

/*
 * The left half of the maze. The right half is its mirror image.
 * # is a wall and . is open. Each sign is two playfield bits wide.
 *
 * ##########
 * #.........
 * #.#.#.#.##
 * #.....#...
 * #.#.#.#.##
 * ....#.....
 * #.#.#.#.##
 * #.........
 * #.#.#.#.##
 * #.....#...
 * ##########
 */

/** Walls in columns 0 and 1 of each line. */
const unsigned char g_maze_pf0[] = {
    0xF0, 0x30, 0x30, 0x30, 0x30, 0x00,
    0x30, 0x30, 0x30, 0x30, 0xF0};
/** Walls in columns 2 to 5 of each line. */
const unsigned char g_maze_pf1[] = {
    0xFF, 0x00, 0xCC, 0x00, 0xCC, 0x0C,
    0xCC, 0x00, 0xCC, 0x00, 0xFF};
/** Walls in columns 6 to 9 of each line. */
const unsigned char g_maze_pf2[] = {
    0xFF, 0x00, 0xF3, 0x03, 0xF3, 0x00,
    0xF3, 0x00, 0xF3, 0x03, 0xFF};

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KEEPER_H
#define KEEPER_H

/** Keeper width in pixels. */
#define KEEPER_WIDTH 8
/** Keeper height in rows, SPRITE_HEIGHT in kernel.s. */
#define KEEPER_HEIGHT 8

/** Left edge in pixels, 0 to 152. */
extern unsigned char g_keeper_x;
/** Top row, 1 to 88. The kernel cannot start on row 0. */
extern unsigned char g_keeper_y;
/** 1 if the keeper faces left, else 0. */
extern unsigned char g_keeper_faces_left;
/** Keeper picture, top row first. */
extern const unsigned char g_keeper_art[];

/**
 * @brief Puts the keeper at the start position.
 */
void KeeperInit(void);

/**
 * @brief Walks with the joystick and stops at walls.
 *
 * Walking off an edge leads to the next room. Call while the
 * screen is blank.
 */
void KeeperUpdate(void);

#endif

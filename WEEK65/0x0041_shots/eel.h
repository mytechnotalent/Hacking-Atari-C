/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef EEL_H
#define EEL_H

/** Left edge in pixels. */
extern unsigned char g_eel_x;
/** Top row. */
extern unsigned char g_eel_y;
/** 1 if the eel faces left, else 0. */
extern unsigned char g_eel_left;
/** Hits the eel can still take, 0 once it is dead. */
extern unsigned char g_eel_health;

/**
 * @brief Brings the eel to life.
 */
void EelInit(void);

/**
 * @brief Moves the eel and its fight with the keeper.
 *
 * The eel lives in the Grotto and guards the way to the lens.
 * It hunts and spits at the keeper, but slows down for one who
 * has the foghorn. Call while the screen is
 * blank, after the keeper has moved.
 */
void EelUpdate(void);

/**
 * @brief Hurts the eel once.
 */
void EelHit(void);

/**
 * @brief Sends the keeper back to the start and heals the eel.
 *
 * The keeper keeps the carried item, so the foghorn can never
 * be lost behind the eel.
 */
void EelCatchKeeper(void);

/**
 * @brief Gives the item sprite to the eel for this frame.
 */
void EelShow(void);

#endif

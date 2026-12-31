/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef COIN_H
#define COIN_H

/** Coins that are left in this level. The last one is the diamond. */
extern unsigned char g_coins;

/**
 * @brief Gets the coins of a new level ready.
 */
void CoinInit(void);

/**
 * @brief Looks for a place for the next coin, if there is none.
 */
void CoinUpdate(void);

/**
 * @brief Shows the coin. A magic coin and the diamond blink.
 */
void CoinShow(void);

/**
 * @brief Gives the coin to the runner.
 */
void CoinTake(void);

#endif

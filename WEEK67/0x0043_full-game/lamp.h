/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef LAMP_H
#define LAMP_H

/** 1 once the lamp is lit and the game is won, else 0. */
extern unsigned char g_lamp_lit;

/**
 * @brief Puts the lamp out.
 */
void LampInit(void);

/**
 * @brief Lights the lamp when the keeper brings the lens.
 *
 * Call while the screen is blank, after the keeper has moved.
 */
void LampUpdate(void);

/**
 * @brief Makes the lit lamp glow slowly.
 */
void LampShine(void);

#endif

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef GATE_H
#define GATE_H

/**
 * @brief Shuts the sluice, the tower door and the lair.
 */
void GateInit(void);

/**
 * @brief Opens a gate when the keeper has earned it.
 *
 * The crank opens the sluice gate and the key the tower door.
 * The way from the eel's lair to the Wreck opens once the eel
 * is dead. Call while the screen is blank, after everything
 * that can change the room.
 */
void GateUpdate(void);

#endif

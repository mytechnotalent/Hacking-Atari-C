/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef RUNNER_H
#define RUNNER_H

/** Frames in which the caught runner is shown. */
#define CAUGHT_TIME 90

/** Frames until the caught runner is gone, or 0. */
extern unsigned char g_caught;
/** Where the runner goes, such as GO_UP. */
extern unsigned char g_runner_way;

/**
 * @brief Puts the runner at the start.
 */
void RunnerInit(void);

/**
 * @brief Reads the joystick, and remembers where the player wants
 *        to go.
 */
void RunnerReadStick(void);

/**
 * @brief Runs one step.
 */
void RunnerUpdate(void);

/**
 * @brief Catches the runner and takes one life.
 */
void RunnerCatch(void);

/**
 * @brief Shows one frame of the caught runner.
 */
void RunnerShowCaught(void);

#endif

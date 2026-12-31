/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef RUNNER_H
#define RUNNER_H

/** Where the runner goes, such as GO_UP. */
extern unsigned char g_runner_way;

/**
 * @brief Puts the runner at the start.
 */
void RunnerInit(void);

/**
 * @brief Reads the joystick, and turns the runner.
 */
void RunnerReadStick(void);

/**
 * @brief Runs one step.
 */
void RunnerUpdate(void);

#endif

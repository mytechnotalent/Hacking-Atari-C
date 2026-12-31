/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include <atari2600.h>

/** Color of the screen, blue. */
#define MY_COLOR 0x92

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        TIA.colubk = MY_COLOR;
    }
}

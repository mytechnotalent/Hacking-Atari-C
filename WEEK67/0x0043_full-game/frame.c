/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/**
 * Timer ticks for 36 vertical blank lines (36 * 76 / 64).
 *
 * The kernel uses up line 37 while it waits for the picture.
 */
#define VBLANK_TICKS 42
/**
 * Timer ticks for 30 overscan lines (30 * 76 / 64).
 *
 * One less than the exact 35, because the timer starts part way
 * into the first line. With 35 it can run out too late, which
 * adds a scanline and makes the picture roll.
 */
#define OVERSCAN_TICKS 34
/** Value that turns on vertical sync. */
#define SIGNAL_ON 0x02
/** Timer flag bit that is set once time has run out. */
#define TIMER_DONE 0x80

/**
 * @brief Waits until the timer has run out.
 */
static void WaitTimer(void) {
    while (!(RIOT.timint & TIMER_DONE)) {
    }
}

void FrameBegin(void) {
    /* Same value twice, so sync starts early in the line. */
    TIA.wsync = SIGNAL_ON;
    TIA.vsync = SIGNAL_ON;
    TIA.wsync = 0;
    TIA.wsync = 0;
    TIA.wsync = 0;
    TIA.vsync = 0;
    RIOT.tim64t = VBLANK_TICKS;
}

void FrameWaitVisible(void) {
    WaitTimer();
    TIA.wsync = 0;
}

void FrameBeginOverscan(void) {
    RIOT.tim64t = OVERSCAN_TICKS;
}

void FrameWaitEnd(void) {
    WaitTimer();
}

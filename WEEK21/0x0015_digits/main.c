/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/** Rows of one digit. */
#define DIGIT_ROWS 8
/** Scanlines above the digit. */
#define LINES_ABOVE 60
/** Scanlines of one row. */
#define ROW_LINES 8
/** Color of the digit, white. */
#define COLOR_DIGIT 0x0E
/** Value that makes the sprite four times as wide. */
#define SIZE_WIDE 0x07
/** Frames in one second. */
#define SECOND 60

/** Table of the digits, from the file font.s. */
extern const unsigned char g_font[];

/** Digit that is shown. */
static unsigned char g_digit;
/** Frames until the next second. */
static unsigned char g_wait;
/** Place in the table that is drawn. */
static unsigned char g_place;
/** Rows that are left. */
static unsigned char g_rows;

/**
 * @brief Waits for some scanlines.
 * @param lines Number of the scanlines.
 */
static void __fastcall__ Skip(unsigned char lines) {
    while (lines) {
        TIA.wsync = 0;
        --lines;
    }
}

/**
 * @brief Draws the digit. The top row is the last one in the table.
 */
static void DrawDigit(void) {
    g_place = (g_digit << 3) + DIGIT_ROWS;
    for (g_rows = DIGIT_ROWS; g_rows; --g_rows) {
        --g_place;
        TIA.wsync = 0;
        TIA.grp0 = g_font[g_place];
        Skip(ROW_LINES - 1);
    }
    TIA.wsync = 0;
    TIA.grp0 = 0;
}

/**
 * @brief Counts the frames, and goes to the next digit after one
 *        second.
 */
static void Count(void) {
    if (g_wait) {
        --g_wait;
        return;
    }
    g_wait = SECOND - 1;
    ++g_digit;
    if (g_digit == 10)
        g_digit = 0;
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    DrawDigit();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_DIGIT;
    TIA.nusiz0 = SIZE_WIDE;
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        Count();
        FrameWaitEnd();
    }
}

/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include <atari2600.h>

/** Scanlines above the digits. */
#define LINES_ABOVE 90
/** Color of the digits, white. */
#define COLOR_DIGITS 0x0E

/** Table of the digits, from the file font.s. */
extern const unsigned char g_font[];

/** Digit that is written. */
static unsigned char g_digit;
/** Place in the banner, two bytes for each digit. */
static unsigned char g_place;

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
 * @brief Puts the digits 0 to 5 into the banner.
 */
static void WriteDigits(void) {
    g_place = 0;
    for (g_digit = 0; g_digit != BANNER_LETTERS; ++g_digit) {
        g_banner[g_place] = g_digit << 3;
        ++g_place;
        g_banner[g_place] = (unsigned)g_font >> 8;
        ++g_place;
    }
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    BannerDraw();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_DIGITS;
    TIA.colup1 = COLOR_DIGITS;
    WriteDigits();
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        FrameWaitEnd();
    }
}

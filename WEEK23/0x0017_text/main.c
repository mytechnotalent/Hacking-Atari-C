/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the first word. */
#define LINES_ABOVE 60
/** Scanlines between the words. */
#define LINES_BETWEEN 20
/** Color of the first word, yellow. */
#define COLOR_FIRST 0x1E
/** Color of the second word, blue. */
#define COLOR_SECOND 0x9C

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
 * @brief Colors the text. Both sprites get the same color.
 * @param color The color.
 */
static void __fastcall__ Color(unsigned char color) {
    TIA.colup0 = color;
    TIA.colup1 = color;
}

/**
 * @brief Draws the two words.
 */
static void DrawWords(void) {
    Color(COLOR_FIRST);
    TextWord(TEXT_HELLO);
    BannerDrawTall();
    Skip(LINES_BETWEEN);
    Color(COLOR_SECOND);
    TextWord(TEXT_ATARI);
    BannerDrawTall();
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    DrawWords();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        FrameWaitEnd();
    }
}

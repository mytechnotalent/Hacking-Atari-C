/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "random.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the number. */
#define LINES_ABOVE 90
/** Color of the number, white. */
#define COLOR_DICE 0x0E
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Sides of the dice. */
#define SIDES 6

/** Number that the dice shows. */
static unsigned char g_dice;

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
 * @brief Rolls the dice. Numbers that it does not have are thrown
 *        away.
 */
static void Roll(void) {
    do {
        g_dice = Random() & 7;
    } while (!g_dice || g_dice > SIDES);
}

/**
 * @brief Rolls the dice in each frame while the button is pressed.
 */
static void Update(void) {
    ++g_time;
    if (!(TIA.inpt4 & BUTTON_UP))
        Roll();
    TextWord(TEXT_EMPTY);
    g_text_place = 4;
    TextDigits(g_dice);
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    BannerDrawTall();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_DICE;
    TIA.colup1 = COLOR_DICE;
    TextWord(TEXT_EMPTY);
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        Update();
        FrameWaitEnd();
    }
}

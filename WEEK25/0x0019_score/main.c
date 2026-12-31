/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "score.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the word. */
#define LINES_ABOVE 70
/** Scanlines between the word and the score. */
#define LINES_BETWEEN 20
/** Color of the text, white. */
#define COLOR_TEXT 0x0E
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Points for one press of the button. */
#define PRESS_POINTS 0x25

/** The button in the frame before. */
static unsigned char g_button;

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
 * @brief Gives points once for each press of the button.
 */
static void CheckButton(void) {
    unsigned char button = TIA.inpt4 & BUTTON_UP;
    if (!button && g_button)
        ScoreAdd(PRESS_POINTS);
    g_button = button;
}

/**
 * @brief Draws the four digits of the score.
 */
static void DrawScore(void) {
    TextWord(TEXT_EMPTY);
    g_text_place = 2;
    TextDigits(g_score[1]);
    TextDigits(g_score[0]);
    BannerDrawTall();
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    TextWord(TEXT_SCORE);
    BannerDraw();
    Skip(LINES_BETWEEN);
    DrawScore();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        CheckButton();
        FrameWaitEnd();
    }
}

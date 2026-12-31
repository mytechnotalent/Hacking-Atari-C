/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "banner.h"
#include "frame.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Scanlines above the word. */
#define LINES_ABOVE 90
/** Color of the word, white. */
#define COLOR_TEXT 0x0E
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80

/** The button in the frame before. */
static unsigned char g_button;
/** First note of the song that comes next. */
static unsigned char g_next;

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
 * @brief Starts a song at each press of the button. It is the
 *        other one each time.
 */
static void CheckButton(void) {
    unsigned char button = TIA.inpt4 & BUTTON_UP;
    if (!button && g_button) {
        SoundPlay(SOUND_STAR);
        SoundSong(g_next);
        g_next = SONG_OVER - g_next;
    }
    g_button = button;
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    TextWord(TEXT_SONG);
    BannerDrawTall();
    FrameEndPicture();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    SoundInit();
    for (;;) {
        FrameBegin();
        BannerPlace();
        FrameWaitVisible();
        DrawPicture();
        FrameBeginOverscan();
        CheckButton();
        SoundUpdate();
        FrameWaitEnd();
    }
}

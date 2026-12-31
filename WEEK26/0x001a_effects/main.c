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
/** Directions of the joystick. */
#define WAYS 4

/** Word that is shown. */
static unsigned char g_word;

/** Joystick bit of each direction, 0 while pressed. */
static const unsigned char g_bits[WAYS] = {0x10, 0x20, 0x40, 0x80};
/** Sound of each direction. */
static const unsigned char g_sounds[WAYS] = {
    SOUND_STAR, SOUND_LAST, SOUND_HIT, SOUND_LIFE};
/** Word of each direction. */
static const unsigned char g_names[WAYS] = {
    TEXT_STAR, TEXT_LAST, TEXT_HIT, TEXT_LIFE};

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
 * @brief Plays the sound of the direction that is held.
 */
static void CheckJoystick(void) {
    unsigned char way;
    for (way = 0; way != WAYS; ++way) {
        if (!(RIOT.swcha & g_bits[way])) {
            SoundPlay(g_sounds[way]);
            g_word = g_names[way];
        }
    }
}

/**
 * @brief Draws the whole picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Skip(LINES_ABOVE);
    TextWord(g_word);
    BannerDrawTall();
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
        CheckJoystick();
        SoundUpdate();
        FrameWaitEnd();
    }
}

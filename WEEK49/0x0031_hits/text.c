/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "text.h"
#include "banner.h"

/** Table of the letters, on a page of its own. */
extern const unsigned char g_font[];

/** Place of the next letter in the banner. */
unsigned char g_text_place;

/** All words, six letters each. */
static const unsigned char g_words[] = {
    10, 10, 10, 10, 10, 10,  /* empty */
    10, 12, 13, 14, 10, 10,  /* SKY */
    12, 15, 16, 17, 18, 10,  /* SWARM */
    10, 23, 24, 17, 20, 10,  /* FIRE */
    10, 19, 16, 18, 20, 10,  /* GAME */
    10, 21, 22, 20, 17, 10,  /* OVER */
    15, 16, 22, 20, 10, 10}; /* WAVE */

void __fastcall__ TextLetter(unsigned char letter) {
    g_banner[g_text_place] = letter << 3;
    ++g_text_place;
    g_banner[g_text_place] = (unsigned)g_font >> 8;
    ++g_text_place;
}

void __fastcall__ TextDigits(unsigned char digits) {
    TextLetter(digits >> 4);
    TextLetter(digits & 0x0F);
}

void __fastcall__ TextWord(unsigned char word) {
    g_text_place = 0;
    do {
        TextLetter(g_words[word]);
        ++word;
    } while (g_text_place != BANNER_LETTERS * 2);
}

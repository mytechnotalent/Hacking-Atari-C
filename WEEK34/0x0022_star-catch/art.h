/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ART_H
#define ART_H

/** Nothing. */
#define ART_EMPTY 0
/** The catcher. The second picture follows. */
#define ART_CATCHER 8
/** The catcher is hit. The second picture follows. */
#define ART_HIT 24
/** A star. The second picture follows. */
#define ART_STAR 40
/** A rock. The second picture follows. */
#define ART_ROCK 56

/** All pictures, eight lines each, the bottom line first. */
extern const unsigned char g_art[];
/** First line of the picture of each kind of lane. */
extern const unsigned char g_kind_arts[];
/** Color of each kind of lane. */
extern const unsigned char g_kind_colors[];

#endif

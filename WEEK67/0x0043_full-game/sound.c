/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "sound.h"
#include <atari2600.h>

/** Sound type of a pure tone. */
#define TONE_PURE 4
/** Loudest volume. */
#define VOLUME_MAX 15
/** Loudness of the song. */
#define VOLUME_SONG 10
/** Frames in the shortest note. */
#define BEAT 8
/** Notes in the song. */
#define SONG_NOTES 15

/** Frames until the sound ends. */
static unsigned char g_left;
/** Pitch of the sound. Higher numbers sound lower. */
static unsigned char g_pitch;
/** Added to the pitch every frame. */
static unsigned char g_slide;
/** Next note of the song. */
static unsigned char g_note;
/** Frames until the next note. */
static unsigned char g_note_left;

/** Type of each sound: tone, buzz or noise. */
static const unsigned char g_types[] = {1, 8, 6, 8, 7, 4, 4, 3};
/** First pitch of each sound. */
static const unsigned char g_pitches[] =
    {20, 2, 8, 4, 6, 30, 8, 30};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] =
    {0, 1, 1, 0, 1, 255, 1, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] =
    {16, 12, 16, 45, 24, 26, 18, 28};
/** Pitch of each note in the winning song. */
static const unsigned char g_notes[SONG_NOTES] = {29,
                                                  23,
                                                  19,
                                                  17,
                                                  19,
                                                  23,
                                                  22,
                                                  17,
                                                  19,
                                                  26,
                                                  23,
                                                  19,
                                                  15,
                                                  17,
                                                  14};
/** Length of each note in beats. */
static const unsigned char g_beats[SONG_NOTES] =
    {2, 1, 1, 3, 1, 2, 1, 1, 4, 1, 1, 2, 1, 1, 8};

void SoundInit(void) {
    g_left = 0;
    g_note = SONG_NOTES;
    g_note_left = 0;
}

void __fastcall__ SoundPlay(unsigned char sound) {
    TIA.audc0 = g_types[sound];
    g_pitch = g_pitches[sound];
    g_slide = g_slides[sound];
    g_left = g_lengths[sound];
}

void SoundPlaySong(void) {
    TIA.audc1 = TONE_PURE;
    g_note = 0;
    g_note_left = 0;
}

/**
 * @brief Plays one frame of the winning song.
 */
static void UpdateSong(void) {
    if (g_note_left) {
        --g_note_left;
        /* A short gap keeps equal notes apart. */
        if (g_note_left == 1)
            TIA.audv1 = 0;
        return;
    }
    if (g_note == SONG_NOTES) {
        TIA.audv1 = 0;
        return;
    }
    TIA.audf1 = g_notes[g_note];
    TIA.audv1 = VOLUME_SONG;
    g_note_left = g_beats[g_note] * BEAT;
    ++g_note;
}

void SoundUpdate(void) {
    UpdateSong();
    /* The volume is the time left, so sounds fade out. */
    TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;
    if (g_left) {
        --g_left;
        TIA.audf0 = g_pitch;
        g_pitch += g_slide;
    }
}

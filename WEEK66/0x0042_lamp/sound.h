/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SOUND_H
#define SOUND_H

/** Foghorn blast. */
#define SOUND_BLAST 0
/** Eel spitting. */
#define SOUND_SPIT 1
/** Eel hit by a blast. */
#define SOUND_EEL_HIT 2
/** Eel dying. */
#define SOUND_EEL_DIES 3
/** Keeper hit or bitten. */
#define SOUND_KEEPER_HIT 4
/** Item picked up. */
#define SOUND_PICK_UP 5
/** Item dropped. */
#define SOUND_DROP 6
/** Gate opening. */
#define SOUND_GATE 7

/**
 * @brief Stops all sound.
 */
void SoundInit(void);

/**
 * @brief Starts a sound, in place of the one playing.
 * @param sound Number of the sound, such as SOUND_BLAST.
 */
void __fastcall__ SoundPlay(unsigned char sound);

/**
 * @brief Starts the winning song.
 */
void SoundPlaySong(void);

/**
 * @brief Plays one frame of the sound and the song.
 */
void SoundUpdate(void);

#endif

/* FILE: sound.c */
/** Pitch of each note in the winning song. */
static const unsigned char g_notes[SONG_NOTES] = {
    29, 29, 19, 19, 17, 17, 19, 22,
    22, 23, 23, 26, 26, 29, 29};

/** Length of each note in beats. */
static const unsigned char g_beats[SONG_NOTES] =
    {2, 2, 2, 2, 2, 2, 4, 2, 2, 2, 2, 2, 2, 2, 4};

void SoundInit(void) {
    g_left = 0;
    SoundPlaySong();
}

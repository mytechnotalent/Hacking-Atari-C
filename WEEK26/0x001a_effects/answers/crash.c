/* FILE: sound.c */
/** First pitch of each sound. */
static const unsigned char g_pitches[] = {14, 14, 26, 18, 20, 24};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] = {255, 255, 255, 0, 255, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] = {4, 10, 24, 60, 18, 22};

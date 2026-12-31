/* FILE: lamp.c */
/** Darkest color of the light, red. */
#define COLOR_LIGHT 0x40

void LampShine(void) {
    /* About one glow every two seconds. */
    ++g_time;
    TIA.colubk = ((g_time >> 3) & BRIGHTNESS) | COLOR_LIGHT;
}

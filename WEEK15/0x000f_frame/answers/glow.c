/* FILE: main.c */
/* REMOVE: MY_COLOR */
/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        TIA.colubk = g_time >> 1;
        FrameBeginPicture();
        FrameEndPicture();
        FrameBeginOverscan();
        ++g_time;
        FrameWaitEnd();
    }
}

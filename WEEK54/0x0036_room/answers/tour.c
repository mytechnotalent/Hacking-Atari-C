/* FILE: main.c */
/** Counts frames. */
static unsigned char g_time;

/**
 * @brief Goes to the next room about once a second.
 */
static void Travel(void) {
    ++g_time;
    if (!(g_time & 0x3F))
        RoomEnter((g_room + 1) & 7);
}

/**
 * @brief Program entry point.
 */
void main(void) {
    RoomInit();
    for (;;) {
        FrameBegin();
        FrameWaitVisible();
        PictureDraw();
        FrameBeginOverscan();
        Travel();
        FrameWaitEnd();
    }
}

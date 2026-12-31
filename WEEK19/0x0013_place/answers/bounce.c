/* FILE: main.c */
/** Direction of the sprite: 0 is right, 1 is left. */
static unsigned char g_is_left;

/**
 * @brief Moves the sprite one pixel, and turns around at both
 *        edges.
 */
static void Move(void) {
    if (g_is_left)
        --g_x;
    else
        ++g_x;
    if (g_x == EDGE_RIGHT)
        g_is_left = 1;
    if (!g_x)
        g_is_left = 0;
}

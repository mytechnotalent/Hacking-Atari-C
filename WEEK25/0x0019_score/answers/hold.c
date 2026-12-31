/* FILE: main.c */
/* REMOVE: g_button */
/**
 * @brief Gives points in each frame while the button is pressed.
 */
static void CheckButton(void) {
    if (!(TIA.inpt4 & BUTTON_UP))
        ScoreAdd(PRESS_POINTS);
}

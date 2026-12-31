/* FILE: guard.c */
/**
 * @brief Decides if the guard does the opposite of what it wants.
 * @return 0 at one corner of eight, else another number.
 */
static unsigned char IsOdd(void) {
    return Random() & SURPRISE;
}

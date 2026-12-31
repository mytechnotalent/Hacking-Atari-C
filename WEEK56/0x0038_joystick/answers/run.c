/* FILE: keeper.c */
/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80

/** Sprite mirror bit, which makes the keeper face left. */
#define FACE_LEFT 0x08

void KeeperUpdate(void) {
    WalkSideways();
    WalkUpDown();
    /* With the button down, everything happens twice. */
    if (!(TIA.inpt4 & BUTTON_UP)) {
        WalkSideways();
        WalkUpDown();
    }
}

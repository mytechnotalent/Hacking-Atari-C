/* FILE: room.c */
void RoomInit(void) {
    TIA.ctrlpf = PLAYFIELD_MODE;
    RoomEnter(ROOM_CAVE);
}
/* FILE: keeper.c */
/** Start row. */
#define START_Y 40

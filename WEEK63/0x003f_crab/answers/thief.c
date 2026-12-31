/* FILE: crab.c */
void CrabUpdate(void) {
    if (g_room != ROOM_PIER)
        return;
    Walk();
    if (IsKeeperPinched()) {
        g_item_held = ITEM_NONE;
        RoomEnter(ROOM_ROCKS);
        KeeperInit();
        SoundPlay(SOUND_KEEPER_HIT);
    }
}

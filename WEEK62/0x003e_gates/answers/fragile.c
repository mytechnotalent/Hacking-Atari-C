/* FILE: gate.c */
/** Number that no room has. */
#define ROOM_NONE 255

/** Farthest left column that still touches a gate. */
#define GATE_LEFT 57

void GateUpdate(void) {
    unsigned char i;
    for (i = 0; i < GATE_COUNT; ++i) {
        if (g_open[i] || g_room != g_gate_rooms[i])
            continue;
        if (IsOpenerAtGate(i)) {
            g_open[i] = 1;
            /* The lair opens to the sound of the eel dying. */
            if (i != GATE_LAIR) {
                SoundPlay(SOUND_GATE);
                g_item_rooms[g_item_held] = ROOM_NONE;
                g_item_held = ITEM_NONE;
            }
        }
        /* RoomEnter picks the open walls, so swap them here. */
        g_room_first = g_open[i] ? g_room_firsts[g_room]
                                 : g_shut_firsts[i];
    }
}

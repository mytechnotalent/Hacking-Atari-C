/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "gate.h"
#include "eel.h"
#include "item.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include "sound.h"

/** Number of gates. */
#define GATE_COUNT 3
/** Number of the eel's lair, which no item opens. */
#define GATE_LAIR 2
/** Farthest left column that still touches a gate. */
#define GATE_LEFT 57
/** Columns from there to the farthest right one. */
#define GATE_SPAN 38

/** Whether each gate has been opened. */
static unsigned char g_open[GATE_COUNT];

/** Room of each gate: sluice, tower door, eel's lair. */
static const unsigned char g_gate_rooms[] = {ROOM_SLUICE,
                                             ROOM_ROCKS,
                                             ROOM_GROTTO};
/** Item that opens each gate. */
static const unsigned char g_openers[] = {ITEM_CRANK, ITEM_KEY};
/** Keeper's row while touching each gate. */
static const unsigned char g_touch_rows[] = {48, 8};
/** First wall entry of each room with its gate shut. */
static const unsigned char g_shut_firsts[] = {
    FIRST_SLUICE_SHUT,
    FIRST_ROCKS_SHUT,
    FIRST_GROTTO_SHUT};

/**
 * @brief Checks if a gate opens now.
 * @param i Gate in the current room.
 * @return 1 if the keeper touches it with its item, or if it
 * is the lair and the eel is dead. Else 0.
 */
static unsigned char IsOpenerAtGate(unsigned char i) {
    unsigned char gap = g_keeper_x - GATE_LEFT;
    if (i == GATE_LAIR)
        return !g_eel_health;
    return g_item_held == g_openers[i] &&
           g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN;
}

void GateInit(void) {
    g_open[0] = 0;
    g_open[1] = 0;
    g_open[GATE_LAIR] = 0;
}

void GateUpdate(void) {
    unsigned char i;
    for (i = 0; i < GATE_COUNT; ++i) {
        if (g_open[i] || g_room != g_gate_rooms[i])
            continue;
        if (IsOpenerAtGate(i)) {
            g_open[i] = 1;
            /* The lair opens to the sound of the eel dying. */
            if (i != GATE_LAIR)
                SoundPlay(SOUND_GATE);
        }
        /* RoomEnter picks the open walls, so swap them here. */
        g_room_first = g_open[i] ? g_room_firsts[g_room]
                                 : g_shut_firsts[i];
    }
}

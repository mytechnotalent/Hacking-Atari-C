/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "lamp.h"
#include "item.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include "sound.h"
#include <atari2600.h>

/** Keeper's row just below the lamp. */
#define LAMP_ROW 40
/** Darkest color of the light, yellow. */
#define COLOR_LIGHT 0x10
/** Brightness bits of a color. */
#define BRIGHTNESS 0x0E

/** 1 once the lamp is lit and the game is won, else 0. */
unsigned char g_lamp_lit;
/** Counts frames while the lamp is lit. */
static unsigned char g_time;

void LampInit(void) {
    g_lamp_lit = 0;
    g_time = 0;
}

void LampUpdate(void) {
    if (g_room == ROOM_TOWER && g_item_held == ITEM_LENS &&
        g_keeper_y <= LAMP_ROW) {
        g_lamp_lit = 1;
        SoundPlaySong();
    }
}

void LampShine(void) {
    /* About one glow a second. Fast flashing is unsafe. */
    ++g_time;
    TIA.colubk = ((g_time >> 2) & BRIGHTNESS) | COLOR_LIGHT;
}

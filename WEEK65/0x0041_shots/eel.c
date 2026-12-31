/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "eel.h"
#include "item.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include "shot.h"
#include "sound.h"
#include <atari2600.h>

/** Farthest left column of the eel. */
#define MIN_X 8
/** Farthest right column, as the eel is 16 pixels wide. */
#define MAX_X 136
/** Start column, above the way down to the Wreck. */
#define HOME_X 72
/** Start row. */
#define HOME_Y 64
/** Columns at which the eel notices the keeper. */
#define NEAR_X 48
/** Rows at which the eel notices the keeper. */
#define NEAR_Y 32
/** Pixels left of the eel where it can bite. */
#define BITE_LEFT 5
/** Width of the whole bite, in pixels. */
#define BITE_WIDTH 18
/** Rows above or below the eel where it can bite. */
#define BITE_ROWS 5
/** Sprite mirror bit, which makes the eel face left. */
#define FACE_LEFT 0x08
/** Double width, and a shot four pixels wide. */
#define SIZE_EEL 0x25
/** Eel color, orange. */
#define COLOR_EEL 0x3A
/** Eel color while it flashes, white. */
#define COLOR_HURT 0x0E
/** Hits that kill the eel. */
#define HEALTH 3
/** Frames that the eel flashes and recoils after a hit. */
#define FLASH_TIME 24
/** Time bits that are 0 once every 32 frames. */
#define SPIT_WAIT 0x1F
/** First picture row of the eel in g_item_art. */
#define ART_EEL 32
/** Time bit that switches between the two pictures. */
#define ART_SWITCH 0x08

/** Left edge in pixels. */
unsigned char g_eel_x;
/** Top row. */
unsigned char g_eel_y;
/** 1 if the eel faces left, else 0. */
unsigned char g_eel_left;
/** Hits the eel can still take, 0 once it is dead. */
unsigned char g_eel_health;
/** Counts frames. */
static unsigned char g_time;
/** Frames that the eel still flashes after a hit. */
static unsigned char g_flash;

/**
 * @brief Swims one pixel toward a column.
 * @param x Column to reach.
 */
static void SwimSideways(unsigned char x) {
    if (g_eel_x < x) {
        ++g_eel_x;
        g_eel_left = 0;
    } else if (g_eel_x > x) {
        --g_eel_x;
        g_eel_left = 1;
    }
}

/**
 * @brief Swims one row toward another row.
 * @param y Row to reach.
 */
static void SwimUpDown(unsigned char y) {
    if (g_eel_y < y)
        ++g_eel_y;
    else if (g_eel_y > y)
        --g_eel_y;
}

/**
 * @brief Swims away from the keeper after a hit.
 */
static void Recoil(void) {
    SwimSideways(g_keeper_x < g_eel_x ? MAX_X : MIN_X);
}

/**
 * @brief Swims toward the keeper.
 */
static void Chase(void) {
    SwimSideways(g_keeper_x > MAX_X ? MAX_X : g_keeper_x);
    SwimUpDown(g_keeper_y);
}

/**
 * @brief Checks if the eel notices the keeper.
 * @return 1 if the keeper is near, else 0.
 */
static unsigned char IsKeeperNear(void) {
    unsigned char gap = g_keeper_x + NEAR_X;
    gap -= g_eel_x;
    if (gap > NEAR_X + NEAR_X)
        return 0;
    gap = g_keeper_y + NEAR_Y;
    gap -= g_eel_y;
    return gap <= NEAR_Y + NEAR_Y;
}

/**
 * @brief Checks if the eel touches the keeper.
 * @return 1 if the keeper is caught, else 0.
 */
static unsigned char IsKeeperCaught(void) {
    unsigned char gap = g_keeper_x + BITE_LEFT;
    gap -= g_eel_x;
    if (gap > BITE_WIDTH)
        return 0;
    gap = g_keeper_y + BITE_ROWS;
    gap -= g_eel_y;
    return gap <= BITE_ROWS + BITE_ROWS;
}

/**
 * @brief Swims for one frame.
 *
 * It always hunts the keeper. It is as fast as the keeper when
 * near, but half as fast when far away or facing the foghorn.
 */
static void Swim(void) {
    if (g_flash)
        Recoil();
    else if ((g_time & 1) ||
             (g_item_held != ITEM_HORN && IsKeeperNear()))
        Chase();
}

/**
 * @brief Spits now and then, if it faces the keeper.
 */
static void Spit(void) {
    unsigned char left = g_keeper_x < g_eel_x;
    if (!(g_time & SPIT_WAIT) && left == g_eel_left)
        ShotFire(SHOT_SPIT);
}

void EelInit(void) {
    g_eel_health = HEALTH;
    g_flash = 0;
    ShotClear();
}

void EelHit(void) {
    g_flash = FLASH_TIME;
    if (--g_eel_health) {
        SoundPlay(SOUND_EEL_HIT);
        return;
    }
    ShotClear();
    SoundPlay(SOUND_EEL_DIES);
}

void EelCatchKeeper(void) {
    EelInit();
    RoomEnter(ROOM_ROCKS);
    KeeperInit();
    SoundPlay(SOUND_KEEPER_HIT);
}

void EelUpdate(void) {
    if (g_room != ROOM_GROTTO) {
        /* Always starts at home, away from the entrances. */
        g_eel_x = HOME_X;
        g_eel_y = HOME_Y;
        ShotClear();
        return;
    }
    if (!g_eel_health)
        return;
    ++g_time;
    if (g_flash)
        --g_flash;
    Swim();
    if (IsKeeperCaught()) {
        EelCatchKeeper();
        return;
    }
    Spit();
}

void EelShow(void) {
    g_item_shown_x = g_eel_x;
    g_item_shown_y = g_eel_y;
    g_item_shown_art = (g_time & ART_SWITCH) + ART_EEL;
    TIA.colup1 = g_flash ? COLOR_HURT : COLOR_EEL;
    TIA.nusiz1 = SIZE_EEL;
    TIA.refp1 = g_eel_left ? FACE_LEFT : 0;
}

# Week 65a: Every Line and Every Step in Stella

This is the second notebook of [Week 65](WEEK65.md), *Shots: Blast, Spit and Three Hits*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 65 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK65-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9C` `g_x`, `$9F` `g_eel_x`, `$A0` `g_eel_y`, `$A1` `g_eel_left`, `$A2` `g_eel_health`, `$A3` `g_time`, `$A4` `g_flash`, `$A8` `g_open`, `$AD` `g_item_held`, `$AE` `g_item_rooms`, `$B2` `g_item_shown_x`, `$B3` `g_item_shown_y`, `$B4` `g_item_shown_art`, `$B5` `g_item_floor_color`, `$B6` `g_xs`, `$BA` `g_ys`, `$BE` `g_shown`, `$BF` `g_enemy_turn`, `$C0` `g_button_down`, `$C5` `g_keeper_x`, `$C6` `g_keeper_y`, `$C7` `g_keeper_faces_left`, `$C8` `g_room`, `$C9` `g_room_first`, `$CA` `g_room_probe_x`, `$CB` `g_room_probe_y`, `$CE` `g_shot_xs`, `$D0` `g_shot_ys`, `$D2` `g_lefts`, `$D6` `g_left`, `$D7` `g_pitch`, `$D8` `g_slide`, `$D9` `g_note`, `$DA` `g_note_left`.

## All the code, and every line explained

Here is the **complete** program: 1950 lines, in the folder [`0x0041_shots`](0x0041_shots). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                                  | **What it is**                                              | **This week**                                                                         |
| ----------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------------------------------------- |
| [`main.c`](0x0041_shots/main.c)           | The main loop. Here the program begins                      | new or changed: `StartGame`, `main`                                                   |
| [`eel.c`](0x0041_shots/eel.c)             | The eel                                                     | new or changed: `Recoil`, `Swim`, `Spit`, `EelInit`, `EelHit`, `EelUpdate`, `EelShow` |
| [`eel.h`](0x0041_shots/eel.h)             | The names in `eel.c` that other files may use               | new or changed: some lines                                                            |
| [`item.c`](0x0041_shots/item.c)           | The items, the button and the shared sprite                 | new or changed: `UseButton`                                                           |
| [`shot.c`](0x0041_shots/shot.c)           | The blast of the horn and the spit of the eel               | new or changed: `ShotFire`, `Fly`, `CheckBlast`, `CheckSpit`, `ShotUpdate`            |
| [`shot.h`](0x0041_shots/shot.h)           | The names in `shot.c` that other files may use              | new or changed: some lines                                                            |
| [`crab.c`](0x0041_shots/crab.c)           | The crab                                                    | same as before                                                                        |
| [`crab.h`](0x0041_shots/crab.h)           | The names in `crab.c` that other files may use              | same as before                                                                        |
| [`frame.c`](0x0041_shots/frame.c)         | Vertical sync, vertical blank, overscan and the timer       | same as before                                                                        |
| [`frame.h`](0x0041_shots/frame.h)         | The names in `frame.c` that other files may use             | same as before                                                                        |
| [`gate.c`](0x0041_shots/gate.c)           | The three gates                                             | same as before                                                                        |
| [`gate.h`](0x0041_shots/gate.h)           | The names in `gate.c` that other files may use              | same as before                                                                        |
| [`item.h`](0x0041_shots/item.h)           | The names in `item.c` that other files may use              | same as before                                                                        |
| [`keeper.c`](0x0041_shots/keeper.c)       | The keeper: walking, the edges and the walls                | same as before                                                                        |
| [`keeper.h`](0x0041_shots/keeper.h)       | The names in `keeper.c` that other files may use            | same as before                                                                        |
| [`kernel.h`](0x0041_shots/kernel.h)       | The names in `kernel.s`                                     | same as before                                                                        |
| [`kernel.s`](0x0041_shots/kernel.s)       | Draws the picture line by line, in assembly                 | same as before                                                                        |
| [`room.c`](0x0041_shots/room.c)           | The rooms, the walls and the way from room to room          | same as before                                                                        |
| [`room.h`](0x0041_shots/room.h)           | The names in `room.c` that other files may use              | same as before                                                                        |
| [`room_data.c`](0x0041_shots/room_data.c) | Tables with the walls of all rooms, made by `pack_rooms.py` | same as before                                                                        |
| [`room_data.h`](0x0041_shots/room_data.h) | The names in `room_data.c` that other files may use         | same as before                                                                        |
| [`sound.c`](0x0041_shots/sound.c)         | Sound effects and the song                                  | same as before                                                                        |
| [`sound.h`](0x0041_shots/sound.h)         | The names in `sound.c` that other files may use             | same as before                                                                        |

#### File: [`main.c`](0x0041_shots/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "crab.h"
#include "eel.h"
#include "frame.h"
#include "gate.h"
#include "item.h"
#include "keeper.h"
#include "kernel.h"
#include "room.h"
#include "shot.h"
#include "sound.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    RoomInit();
    KeeperInit();
    ItemInit();
    GateInit();
    EelInit();
    SoundInit();
}

/**
 * @brief Runs the game logic that fits in overscan.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET)) {
        StartGame();
        return;
    }
    KeeperUpdate();
    CrabUpdate();
    EelUpdate();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    StartGame();
    for (;;) {
        FrameBegin();
        SoundUpdate();
        ShotUpdate();
        GateUpdate();
        ItemUpdate();
        KernelPlaceSprites();
        FrameWaitVisible();
        KernelDraw();
        FrameBeginOverscan();
        UpdateGame();
        FrameWaitEnd();
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "crab.h"` | Brings in `crab.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "eel.h"` | Brings in `eel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "gate.h"` | Brings in `gate.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 15 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 17 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 20 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 25 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 26 | `RoomInit();` | Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here. |
| 27 | `KeeperInit();` | Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here. |
| 28 | `ItemInit();` | Calls the function `ItemInit`: Puts every item at its start position. After that, the program goes on here. |
| 29 | `GateInit();` | Calls the function `GateInit`: Shuts the sluice, the tower door and the lair. After that, the program goes on here. |
| 30 | `EelInit();` | Calls the function `EelInit`: Brings the eel to life. After that, the program goes on here. |
| 31 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 32 | `}` | The end of the function `StartGame`. |
| 37 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Runs the game logic that fits in overscan. |
| 38 | `if (!(RIOT.swchb & SWITCH_RESET)) {` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 39 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 40 | `return;` | Leaves the function now. |
| 41 | `}` | The end of this part. |
| 42 | `KeeperUpdate();` | Calls the function `KeeperUpdate`: Walks with the joystick and stops at walls. After that, the program goes on here. |
| 43 | `CrabUpdate();` | Calls the function `CrabUpdate`: Walks the crab and pinches the keeper. After that, the program goes on here. |
| 44 | `EelUpdate();` | Calls the function `EelUpdate`: Moves the eel and its fight with the keeper. After that, the program goes on here. |
| 45 | `}` | The end of the function `UpdateGame`. |
| 50 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 51 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 52 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 53 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 54 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of the sound and the song. After that, the program goes on here. |
| 55 | `ShotUpdate();` | Calls the function `ShotUpdate`: Moves both shots and checks what they hit. After that, the program goes on here. |
| 56 | `GateUpdate();` | Calls the function `GateUpdate`: Opens a gate when the keeper has earned it. After that, the program goes on here. |
| 57 | `ItemUpdate();` | Calls the function `ItemUpdate`: Picks up, carries, drops and shows items. After that, the program goes on here. |
| 58 | `KernelPlaceSprites();` | Calls the function `KernelPlaceSprites`: Moves the sprites, shots and side wall into place. After that, the program goes on here. |
| 59 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 60 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the room, sprites, shots and carried item. After that, the program goes on here. |
| 61 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 62 | `UpdateGame();` | Calls the function `UpdateGame`: Runs the game logic that fits in overscan. After that, the program goes on here. |
| 63 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 64 | `}` | The end of the loop, back to its beginning. |
| 65 | `}` | The end of the function `main`. |

#### File: [`eel.c`](0x0041_shots/eel.c)

```c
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
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "eel.h"` | Brings in `eel.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 17 | `#define MIN_X 8` | From now on, `MIN_X` means `8`. Farthest left column of the eel. It needs no memory. |
| 19 | `#define MAX_X 136` | From now on, `MAX_X` means `136`. Farthest right column, as the eel is 16 pixels wide. It needs no memory. |
| 21 | `#define HOME_X 72` | From now on, `HOME_X` means `72`. Start column, above the way down to the Wreck. It needs no memory. |
| 23 | `#define HOME_Y 64` | From now on, `HOME_Y` means `64`. Start row. It needs no memory. |
| 25 | `#define NEAR_X 48` | From now on, `NEAR_X` means `48`. Columns at which the eel notices the keeper. It needs no memory. |
| 27 | `#define NEAR_Y 32` | From now on, `NEAR_Y` means `32`. Rows at which the eel notices the keeper. It needs no memory. |
| 29 | `#define BITE_LEFT 5` | From now on, `BITE_LEFT` means `5`. Pixels left of the eel where it can bite. It needs no memory. |
| 31 | `#define BITE_WIDTH 18` | From now on, `BITE_WIDTH` means `18`. Width of the whole bite, in pixels. It needs no memory. |
| 33 | `#define BITE_ROWS 5` | From now on, `BITE_ROWS` means `5`. Rows above or below the eel where it can bite. It needs no memory. |
| 35 | `#define FACE_LEFT 0x08` | From now on, `FACE_LEFT` means `0x08`. Sprite mirror bit, which makes the eel face left. It needs no memory. |
| 37 | `#define SIZE_EEL 0x25` | From now on, `SIZE_EEL` means `0x25`. Double width, and a shot four pixels wide. It needs no memory. |
| 39 | `#define COLOR_EEL 0x3A` | From now on, `COLOR_EEL` means `0x3A`. Eel color, orange. It needs no memory. |
| 41 | `#define COLOR_HURT 0x0E` | From now on, `COLOR_HURT` means `0x0E`. Eel color while it flashes, white. It needs no memory. |
| 43 | `#define HEALTH 3` | From now on, `HEALTH` means `3`. Hits that kill the eel. It needs no memory. |
| 45 | `#define FLASH_TIME 24` | From now on, `FLASH_TIME` means `24`. Frames that the eel flashes and recoils after a hit. It needs no memory. |
| 47 | `#define SPIT_WAIT 0x1F` | From now on, `SPIT_WAIT` means `0x1F`. Time bits that are 0 once every 32 frames. It needs no memory. |
| 49 | `#define ART_EEL 32` | From now on, `ART_EEL` means `32`. First picture row of the eel in g_item_art. It needs no memory. |
| 51 | `#define ART_SWITCH 0x08` | From now on, `ART_SWITCH` means `0x08`. Time bit that switches between the two pictures. It needs no memory. |
| 54 | `unsigned char g_eel_x;` | The variable `g_eel_x`: Left edge in pixels. It lies in the RAM. |
| 56 | `unsigned char g_eel_y;` | The variable `g_eel_y`: Top row. It lies in the RAM. |
| 58 | `unsigned char g_eel_left;` | The variable `g_eel_left`: 1 if the eel faces left, else 0. It lies in the RAM. |
| 60 | `unsigned char g_eel_health;` | The variable `g_eel_health`: Hits the eel can still take, 0 once it is dead. It lies in the RAM. |
| 62 | `static unsigned char g_time;` | The variable `g_time`: Counts frames. It lies in the RAM. Only this file can use it. |
| 64 | `static unsigned char g_flash;` | The variable `g_flash`: Frames that the eel still flashes after a hit. It lies in the RAM. Only this file can use it. |
| 70 | `static void SwimSideways(unsigned char x) {` | The function `SwimSideways` begins here. Swims one pixel toward a column. It gets the number `x`: Column to reach. |
| 71 | `if (g_eel_x < x) {` | Is `g_eel_x < x` true? Then the next part runs. `g_eel_x`: Left edge in pixels. |
| 72 | `++g_eel_x;` | Adds 1 to `g_eel_x`. `g_eel_x`: Left edge in pixels. |
| 73 | `g_eel_left = 0;` | Puts `0` into `g_eel_left`. `g_eel_left`: 1 if the eel faces left, else 0. |
| 74 | `} else if (g_eel_x > x) {` | If not, one more question: is `g_eel_x > x` true? Then the next part runs. `g_eel_x`: Left edge in pixels. |
| 75 | `--g_eel_x;` | Takes 1 away from `g_eel_x`. `g_eel_x`: Left edge in pixels. |
| 76 | `g_eel_left = 1;` | Puts `1` into `g_eel_left`. `g_eel_left`: 1 if the eel faces left, else 0. |
| 77 | `}` | The end of this part. |
| 78 | `}` | The end of the function `SwimSideways`. |
| 84 | `static void SwimUpDown(unsigned char y) {` | The function `SwimUpDown` begins here. Swims one row toward another row. It gets the number `y`: Row to reach. |
| 85 | `if (g_eel_y < y)` | Is `g_eel_y < y` true? Then the next part runs. `g_eel_y`: Top row. |
| 86 | `++g_eel_y;` | Adds 1 to `g_eel_y`. `g_eel_y`: Top row. |
| 87 | `else if (g_eel_y > y)` | If not, one more question: is `g_eel_y > y` true? Then the next part runs. `g_eel_y`: Top row. |
| 88 | `--g_eel_y;` | Takes 1 away from `g_eel_y`. `g_eel_y`: Top row. |
| 89 | `}` | The end of the function `SwimUpDown`. |
| 94 | `static void Recoil(void) {` | The function `Recoil` begins here. Swims away from the keeper after a hit. |
| 95 | `SwimSideways(g_keeper_x < g_eel_x ? MAX_X : MIN_X);` | Calls the function `SwimSideways`: Swims one pixel toward a column. It gets `g_keeper_x < g_eel_x ? MAX_X : MIN_X`. After that, the program goes on here. `g_keeper_x`: Left edge in pixels, 0 to 152. `g_eel_x`: Left edge in pixels. `MAX_X` is `136`: Farthest right column, as the eel is 16 pixels wide. `MIN_X` is `8`: Farthest left column of the eel. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 96 | `}` | The end of the function `Recoil`. |
| 101 | `static void Chase(void) {` | The function `Chase` begins here. Swims toward the keeper. |
| 102 | `SwimSideways(g_keeper_x > MAX_X ? MAX_X : g_keeper_x);` | Calls the function `SwimSideways`: Swims one pixel toward a column. It gets `g_keeper_x > MAX_X ? MAX_X : g_keeper_x`. After that, the program goes on here. `g_keeper_x`: Left edge in pixels, 0 to 152. `MAX_X` is `136`: Farthest right column, as the eel is 16 pixels wide. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 103 | `SwimUpDown(g_keeper_y);` | Calls the function `SwimUpDown`: Swims one row toward another row. It gets `g_keeper_y`. After that, the program goes on here. `g_keeper_y`: Top row, 1 to 88. |
| 104 | `}` | The end of the function `Chase`. |
| 110 | `static unsigned char IsKeeperNear(void) {` | The function `IsKeeperNear` begins here. Checks if the eel notices the keeper. It gives back: 1 if the keeper is near, else 0. |
| 111 | `unsigned char gap = g_keeper_x + NEAR_X;` | Makes a small variable `gap` for this function only, and puts `g_keeper_x + NEAR_X` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `NEAR_X` is `48`: Columns at which the eel notices the keeper. |
| 112 | `gap -= g_eel_x;` | Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels. |
| 113 | `if (gap > NEAR_X + NEAR_X)` | Is `gap > NEAR_X + NEAR_X` true? Then the next part runs. `NEAR_X` is `48`: Columns at which the eel notices the keeper. |
| 114 | `return 0;` | Leaves the function and gives back `0`. |
| 115 | `gap = g_keeper_y + NEAR_Y;` | Puts `g_keeper_y + NEAR_Y` into `gap`. `g_keeper_y`: Top row, 1 to 88. `NEAR_Y` is `32`: Rows at which the eel notices the keeper. |
| 116 | `gap -= g_eel_y;` | Takes `g_eel_y` away from `gap`. `g_eel_y`: Top row. |
| 117 | `return gap <= NEAR_Y + NEAR_Y;` | Leaves the function and gives back `gap <= NEAR_Y + NEAR_Y`. `NEAR_Y` is `32`: Rows at which the eel notices the keeper. `<=` means: smaller, or the same. |
| 118 | `}` | The end of the function `IsKeeperNear`. |
| 124 | `static unsigned char IsKeeperCaught(void) {` | The function `IsKeeperCaught` begins here. Checks if the eel touches the keeper. It gives back: 1 if the keeper is caught, else 0. |
| 125 | `unsigned char gap = g_keeper_x + BITE_LEFT;` | Makes a small variable `gap` for this function only, and puts `g_keeper_x + BITE_LEFT` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `BITE_LEFT` is `5`: Pixels left of the eel where it can bite. |
| 126 | `gap -= g_eel_x;` | Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels. |
| 127 | `if (gap > BITE_WIDTH)` | Is `gap > BITE_WIDTH` true? Then the next part runs. `BITE_WIDTH` is `18`: Width of the whole bite, in pixels. |
| 128 | `return 0;` | Leaves the function and gives back `0`. |
| 129 | `gap = g_keeper_y + BITE_ROWS;` | Puts `g_keeper_y + BITE_ROWS` into `gap`. `g_keeper_y`: Top row, 1 to 88. `BITE_ROWS` is `5`: Rows above or below the eel where it can bite. |
| 130 | `gap -= g_eel_y;` | Takes `g_eel_y` away from `gap`. `g_eel_y`: Top row. |
| 131 | `return gap <= BITE_ROWS + BITE_ROWS;` | Leaves the function and gives back `gap <= BITE_ROWS + BITE_ROWS`. `BITE_ROWS` is `5`: Rows above or below the eel where it can bite. `<=` means: smaller, or the same. |
| 132 | `}` | The end of the function `IsKeeperCaught`. |
| 140 | `static void Swim(void) {` | The function `Swim` begins here. Swims for one frame. |
| 141 | `if (g_flash)` | Is `g_flash` true? Then the next part runs. `g_flash`: Frames that the eel still flashes after a hit. |
| 142 | `Recoil();` | Calls the function `Recoil`: Swims away from the keeper after a hit. After that, the program goes on here. |
| 143 | `else if ((g_time & 1) \|\|` | If not, one more question: is `(g_time & 1) \|\| (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper. `&&` means “and”: both sides must be true. `\|\|` means “or”: it is enough if one side is true. `!=` asks if both sides are different. `&` keeps only the bits that are 1 on both sides. |
| 144 | `(g_item_held != ITEM_HORN && IsKeeperNear()))` | The question goes on. `\|\|` means “or”: it is enough if one of the parts is true. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper. |
| 145 | `Chase();` | Calls the function `Chase`: Swims toward the keeper. After that, the program goes on here. |
| 146 | `}` | The end of the function `Swim`. |
| 151 | `static void Spit(void) {` | The function `Spit` begins here. Spits now and then, if it faces the keeper. |
| 152 | `unsigned char left = g_keeper_x < g_eel_x;` | Makes a small variable `left` for this function only, and puts `g_keeper_x < g_eel_x` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `g_eel_x`: Left edge in pixels. |
| 153 | `if (!(g_time & SPIT_WAIT) && left == g_eel_left)` | Is `!(g_time & SPIT_WAIT) && left == g_eel_left` true? Then the next part runs. `g_time`: Counts frames. `SPIT_WAIT` is `0x1F`: Time bits that are 0 once every 32 frames. `g_eel_left`: 1 if the eel faces left, else 0. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 154 | `ShotFire(SHOT_SPIT);` | Calls the function `ShotFire`: Fires a shot, unless that one is still flying. It gets `SHOT_SPIT`. After that, the program goes on here. `SHOT_SPIT` is `1`: Number of the eel's shot. |
| 155 | `}` | The end of the function `Spit`. |
| 157 | `void EelInit(void) {` | The function `EelInit` begins here. Brings the eel to life. |
| 158 | `g_eel_health = HEALTH;` | Puts `HEALTH` into `g_eel_health`. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `HEALTH` is `3`: Hits that kill the eel. |
| 159 | `g_flash = 0;` | Puts `0` into `g_flash`. `g_flash`: Frames that the eel still flashes after a hit. |
| 160 | `ShotClear();` | Calls the function `ShotClear`: Removes both shots. After that, the program goes on here. |
| 161 | `}` | The end of the function `EelInit`. |
| 163 | `void EelHit(void) {` | The function `EelHit` begins here. Hurts the eel once. |
| 164 | `g_flash = FLASH_TIME;` | Puts `FLASH_TIME` into `g_flash`. `g_flash`: Frames that the eel still flashes after a hit. `FLASH_TIME` is `24`: Frames that the eel flashes and recoils after a hit. |
| 165 | `if (--g_eel_health) {` | Is `--g_eel_health` true? Then the next part runs. `g_eel_health`: Hits the eel can still take, 0 once it is dead. |
| 166 | `SoundPlay(SOUND_EEL_HIT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_EEL_HIT`. After that, the program goes on here. `SOUND_EEL_HIT` is `2`: Eel hit by a blast. |
| 167 | `return;` | Leaves the function now. |
| 168 | `}` | The end of this part. |
| 169 | `ShotClear();` | Calls the function `ShotClear`: Removes both shots. After that, the program goes on here. |
| 170 | `SoundPlay(SOUND_EEL_DIES);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_EEL_DIES`. After that, the program goes on here. `SOUND_EEL_DIES` is `3`: Eel dying. |
| 171 | `}` | The end of the function `EelHit`. |
| 173 | `void EelCatchKeeper(void) {` | The function `EelCatchKeeper` begins here. Sends the keeper back to the start and heals the eel. |
| 174 | `EelInit();` | Calls the function `EelInit`: Brings the eel to life. After that, the program goes on here. |
| 175 | `RoomEnter(ROOM_ROCKS);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room. |
| 176 | `KeeperInit();` | Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here. |
| 177 | `SoundPlay(SOUND_KEEPER_HIT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_KEEPER_HIT`. After that, the program goes on here. `SOUND_KEEPER_HIT` is `4`: Keeper hit or bitten. |
| 178 | `}` | The end of the function `EelCatchKeeper`. |
| 180 | `void EelUpdate(void) {` | The function `EelUpdate` begins here. Moves the eel and its fight with the keeper. |
| 181 | `if (g_room != ROOM_GROTTO) {` | Is `g_room != ROOM_GROTTO` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `!=` asks if both sides are different. |
| 183 | `g_eel_x = HOME_X;` | Puts `HOME_X` into `g_eel_x`. `g_eel_x`: Left edge in pixels. `HOME_X` is `72`: Start column, above the way down to the Wreck. The comment above it says why: Always starts at home, away from the entrances. |
| 184 | `g_eel_y = HOME_Y;` | Puts `HOME_Y` into `g_eel_y`. `g_eel_y`: Top row. `HOME_Y` is `64`: Start row. |
| 185 | `ShotClear();` | Calls the function `ShotClear`: Removes both shots. After that, the program goes on here. |
| 186 | `return;` | Leaves the function now. |
| 187 | `}` | The end of this part. |
| 188 | `if (!g_eel_health)` | Is `!g_eel_health` true? Then the next part runs. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 189 | `return;` | Leaves the function now. |
| 190 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts frames. |
| 191 | `if (g_flash)` | Is `g_flash` true? Then the next part runs. `g_flash`: Frames that the eel still flashes after a hit. |
| 192 | `--g_flash;` | Takes 1 away from `g_flash`. `g_flash`: Frames that the eel still flashes after a hit. |
| 193 | `Swim();` | Calls the function `Swim`: Swims for one frame. After that, the program goes on here. |
| 194 | `if (IsKeeperCaught()) {` | Is `IsKeeperCaught()` true? Then the next part runs. `IsKeeperCaught`: Checks if the eel touches the keeper. |
| 195 | `EelCatchKeeper();` | Calls the function `EelCatchKeeper`: Sends the keeper back to the start and heals the eel. After that, the program goes on here. |
| 196 | `return;` | Leaves the function now. |
| 197 | `}` | The end of this part. |
| 198 | `Spit();` | Calls the function `Spit`: Spits now and then, if it faces the keeper. After that, the program goes on here. |
| 199 | `}` | The end of the function `EelUpdate`. |
| 201 | `void EelShow(void) {` | The function `EelShow` begins here. Gives the item sprite to the eel for this frame. |
| 202 | `g_item_shown_x = g_eel_x;` | Puts `g_eel_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. `g_eel_x`: Left edge in pixels. |
| 203 | `g_item_shown_y = g_eel_y;` | Puts `g_eel_y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen, or past the last row. `g_eel_y`: Top row. |
| 204 | `g_item_shown_art = (g_time & ART_SWITCH) + ART_EEL;` | Puts `(g_time & ART_SWITCH) + ART_EEL` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `g_time`: Counts frames. `ART_SWITCH` is `0x08`: Time bit that switches between the two pictures. `ART_EEL` is `32`: First picture row of the eel in g_item_art. `&` keeps only the bits that are 1 on both sides. |
| 205 | `TIA.colup1 = g_flash ? COLOR_HURT : COLOR_EEL;` | Puts `g_flash ? COLOR_HURT : COLOR_EEL` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `g_flash`: Frames that the eel still flashes after a hit. `COLOR_HURT` is `0x0E`: Eel color while it flashes, white. `COLOR_EEL` is `0x3A`: Eel color, orange. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 206 | `TIA.nusiz1 = SIZE_EEL;` | Puts `SIZE_EEL` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_EEL` is `0x25`: Double width, and a shot four pixels wide. |
| 207 | `TIA.refp1 = g_eel_left ? FACE_LEFT : 0;` | Puts `g_eel_left ? FACE_LEFT : 0` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `g_eel_left`: 1 if the eel faces left, else 0. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the eel face left. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 208 | `}` | The end of the function `EelShow`. |

#### File: [`eel.h`](0x0041_shots/eel.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef EEL_H
#define EEL_H

/** Left edge in pixels. */
extern unsigned char g_eel_x;
/** Top row. */
extern unsigned char g_eel_y;
/** 1 if the eel faces left, else 0. */
extern unsigned char g_eel_left;
/** Hits the eel can still take, 0 once it is dead. */
extern unsigned char g_eel_health;

/**
 * @brief Brings the eel to life.
 */
void EelInit(void);

/**
 * @brief Moves the eel and its fight with the keeper.
 *
 * The eel lives in the Grotto and guards the way to the lens.
 * It hunts and spits at the keeper, but slows down for one who
 * has the foghorn. Call while the screen is
 * blank, after the keeper has moved.
 */
void EelUpdate(void);

/**
 * @brief Hurts the eel once.
 */
void EelHit(void);

/**
 * @brief Sends the keeper back to the start and heals the eel.
 *
 * The keeper keeps the carried item, so the foghorn can never
 * be lost behind the eel.
 */
void EelCatchKeeper(void);

/**
 * @brief Gives the item sprite to the eel for this frame.
 */
void EelShow(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef EEL_H` | Reads the rest of the file only if `EEL_H` is not known yet. So nothing is read twice. |
| 8 | `#define EEL_H` | Remembers that this file was read. From now on, `EEL_H` is known. |
| 11 | `extern unsigned char g_eel_x;` | The variable `g_eel_x`: Left edge in pixels. It is made in another file. This line only says that it exists. |
| 13 | `extern unsigned char g_eel_y;` | The variable `g_eel_y`: Top row. It is made in another file. This line only says that it exists. |
| 15 | `extern unsigned char g_eel_left;` | The variable `g_eel_left`: 1 if the eel faces left, else 0. It is made in another file. This line only says that it exists. |
| 17 | `extern unsigned char g_eel_health;` | The variable `g_eel_health`: Hits the eel can still take, 0 once it is dead. It is made in another file. This line only says that it exists. |
| 22 | `void EelInit(void);` | Says that there is a function `EelInit`. Its code is in another file. Brings the eel to life. |
| 32 | `void EelUpdate(void);` | Says that there is a function `EelUpdate`. Its code is in another file. Moves the eel and its fight with the keeper. |
| 37 | `void EelHit(void);` | Says that there is a function `EelHit`. Its code is in another file. Hurts the eel once. |
| 45 | `void EelCatchKeeper(void);` | Says that there is a function `EelCatchKeeper`. Its code is in another file. Sends the keeper back to the start and heals the eel. |
| 50 | `void EelShow(void);` | Says that there is a function `EelShow`. Its code is in another file. Gives the item sprite to the eel for this frame. |
| 52 | `#endif` | The end of `#ifndef`. |

#### File: [`item.c`](0x0041_shots/item.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "item.h"
#include "crab.h"
#include "eel.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include "shot.h"
#include "sound.h"
#include <atari2600.h>

/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Sprite mirror bit, which makes a held item face left. */
#define FACE_LEFT 0x08
/** Normal width, and a shot four pixels wide. */
#define SIZE_ITEM 0x20
/** Delays the item sprite until the keeper sprite is set. */
#define DELAY_ON 0x01
/** Row that hides the item, because it is off the screen. */
#define ROW_HIDDEN 200
/** Farthest right column of a sprite. */
#define LAST_X 152
/** Lowest row of a sprite above the floor. */
#define LAST_Y 80
/** Farthest that the keeper can reach, in pixels or rows. */
#define REACH 7

/** Color of the carried item in the floor, black. */
#define COLOR_FLOOR_ITEM 0x00

/** Item the keeper carries, or ITEM_NONE. */
unsigned char g_item_held;
/** Color of the item sprite in the floor. */
unsigned char g_item_floor_color;
/** Left edge of the item on screen. */
unsigned char g_item_shown_x;
/** Top row of the item on screen. */
unsigned char g_item_shown_y;
/** First picture row of the item on screen. */
unsigned char g_item_shown_art;
/** Room of each item. */
unsigned char g_item_rooms[ITEM_COUNT];
/** Left edge of each item. */
static unsigned char g_xs[ITEM_COUNT];
/** Top row of each item. */
static unsigned char g_ys[ITEM_COUNT];
/** Item that was last on screen. */
static unsigned char g_shown;
/** Whether an enemy has the sprite in this frame. */
static unsigned char g_enemy_turn;
/** Whether the button was already down. */
static unsigned char g_button_down;

/** Crank, foghorn, lens, key, two of the eel and the crab. */
const unsigned char g_item_art[] = {
    0xC0, 0xC0, 0xFE, 0x06, 0x06, 0x0F, 0x0F, 0x06, 0x03, 0x0F,
    0x3F, 0xFF, 0xFF, 0x3F, 0x0F, 0x03, 0x18, 0x3C, 0x5A, 0xDB,
    0xDB, 0x5A, 0x3C, 0x18, 0x00, 0x60, 0x90, 0x9F, 0x95, 0x65,
    0x00, 0x00, 0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10,
    0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00, 0xC3, 0x81,
    0xA5, 0x7E, 0xDB, 0x7E, 0xA5, 0x42};
/** Iron, red, pale glass and brass. */
static const unsigned char g_colors[] = {0x0C,
                                         0x46,
                                         0xAE,
                                         0x2A};
/** Start room of each item. */
static const unsigned char g_start_rooms[] = {ROOM_BOATHOUSE,
                                              ROOM_CAVE,
                                              ROOM_WRECK,
                                              ROOM_GROTTO};
/** Start column of each item. */
static const unsigned char g_start_xs[] = {76, 32, 36, 120};
/** Start row of each item. */
static const unsigned char g_start_ys[] = {44, 72, 36, 80};

/**
 * @brief Finds an item that touches the keeper.
 * @return Item number, or ITEM_NONE.
 */
static unsigned char FindTouched(void) {
    unsigned char i;
    unsigned char gap;
    for (i = 0; i < ITEM_COUNT; ++i) {
        if (g_item_rooms[i] != g_room)
            continue;
        /* Wraps past 0, so one compare checks both sides. */
        gap = g_xs[i] + REACH;
        gap -= g_keeper_x;
        if (gap > REACH + REACH)
            continue;
        gap = g_ys[i] + REACH;
        gap -= g_keeper_y;
        if (gap <= REACH + REACH)
            break;
    }
    return i;
}

/**
 * @brief Acts once each time the button goes down.
 *
 * It picks up or drops an item, or blows the foghorn at the
 * eel.
 */
static void UseButton(void) {
    if (TIA.inpt4 & BUTTON_UP) {
        g_button_down = 0;
        return;
    }
    if (g_button_down)
        return;
    g_button_down = 1;
    if (g_item_held == ITEM_NONE) {
        g_item_held = FindTouched();
        if (g_item_held != ITEM_NONE)
            SoundPlay(SOUND_PICK_UP);
    } else if (g_item_held == ITEM_HORN &&
               g_room == ROOM_GROTTO && g_eel_health) {
        ShotFire(SHOT_BLAST);
    } else {
        g_item_held = ITEM_NONE;
        SoundPlay(SOUND_DROP);
    }
}

/**
 * @brief Keeps the carried item at the keeper's position.
 *
 * The item is always dropped where the keeper stands, so it can
 * never end up inside a wall.
 */
static void CarryHeld(void) {
    if (g_item_held == ITEM_NONE)
        return;
    g_item_rooms[g_item_held] = g_room;
    g_xs[g_item_held] = g_keeper_x;
    g_ys[g_item_held] = g_keeper_y;
}

/**
 * @brief Moves the shown item in front of the keeper.
 *
 * It also turns to face the same way.
 */
static void HoldOut(void) {
    if (g_keeper_faces_left) {
        TIA.refp1 = FACE_LEFT;
        g_item_shown_x -= KEEPER_WIDTH;
    } else {
        g_item_shown_x += KEEPER_WIDTH;
    }
    /* Off either side of the screen is past LAST_X. */
    if (g_item_shown_x > LAST_X)
        g_item_shown_x = g_keeper_x;
}

/**
 * @brief Shows the next item that is in this room.
 * @return 1 if there is one, else 0.
 */
static unsigned char ShowNextItem(void) {
    unsigned char tries;
    for (tries = ITEM_COUNT; tries; --tries) {
        if (++g_shown >= ITEM_COUNT)
            g_shown = 0;
        if (g_item_rooms[g_shown] != g_room)
            continue;
        g_item_shown_x = g_xs[g_shown];
        g_item_shown_y = g_ys[g_shown];
        /* The floor has the sprite for the carried item. */
        if (g_item_shown_y > LAST_Y)
            g_item_shown_y = LAST_Y;
        g_item_shown_art = g_shown << 3;
        TIA.colup1 = g_colors[g_shown];
        TIA.refp1 = 0;
        TIA.nusiz1 = SIZE_ITEM;
        if (g_shown == g_item_held)
            HoldOut();
        return 1;
    }
    return 0;
}

/**
 * @brief Shows the enemy of this room, if there is one.
 * @return 1 if there is one, else 0.
 */
static unsigned char ShowEnemy(void) {
    if (g_room == ROOM_PIER) {
        CrabShow();
        return 1;
    }
    if (g_room == ROOM_GROTTO && g_eel_health) {
        EelShow();
        return 1;
    }
    return 0;
}

/**
 * @brief Picks what the shared sprite shows in this frame.
 *
 * Items in the same room take turns and flicker. An enemy gets
 * every second frame, so it stays easy to see.
 */
static void ShowSprite(void) {
    g_enemy_turn = !g_enemy_turn;
    if (g_enemy_turn && ShowEnemy())
        return;
    if (ShowNextItem() || ShowEnemy())
        return;
    g_item_shown_y = ROW_HIDDEN;
}

void ItemInit(void) {
    unsigned char i;
    for (i = 0; i < ITEM_COUNT; ++i) {
        g_item_rooms[i] = g_start_rooms[i];
        g_xs[i] = g_start_xs[i];
        g_ys[i] = g_start_ys[i];
    }
    g_item_held = ITEM_NONE;
    TIA.vdelp1 = DELAY_ON;
}

void ItemUpdate(void) {
    UseButton();
    CarryHeld();
    ShowSprite();
    /* In the color of the wall, nothing shows. */
    g_item_floor_color = g_item_held == ITEM_NONE
                             ? g_room_walls[g_room]
                             : COLOR_FLOOR_ITEM;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "crab.h"` | Brings in `crab.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "eel.h"` | Brings in `eel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 15 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 18 | `#define BUTTON_UP 0x80` | From now on, `BUTTON_UP` means `0x80`. Button bit, 0 while pressed. It needs no memory. |
| 20 | `#define FACE_LEFT 0x08` | From now on, `FACE_LEFT` means `0x08`. Sprite mirror bit, which makes a held item face left. It needs no memory. |
| 22 | `#define SIZE_ITEM 0x20` | From now on, `SIZE_ITEM` means `0x20`. Normal width, and a shot four pixels wide. It needs no memory. |
| 24 | `#define DELAY_ON 0x01` | From now on, `DELAY_ON` means `0x01`. Delays the item sprite until the keeper sprite is set. It needs no memory. |
| 26 | `#define ROW_HIDDEN 200` | From now on, `ROW_HIDDEN` means `200`. Row that hides the item, because it is off the screen. It needs no memory. |
| 28 | `#define LAST_X 152` | From now on, `LAST_X` means `152`. Farthest right column of a sprite. It needs no memory. |
| 30 | `#define LAST_Y 80` | From now on, `LAST_Y` means `80`. Lowest row of a sprite above the floor. It needs no memory. |
| 32 | `#define REACH 7` | From now on, `REACH` means `7`. Farthest that the keeper can reach, in pixels or rows. It needs no memory. |
| 35 | `#define COLOR_FLOOR_ITEM 0x00` | From now on, `COLOR_FLOOR_ITEM` means `0x00`. Color of the carried item in the floor, black. It needs no memory. |
| 38 | `unsigned char g_item_held;` | The variable `g_item_held`: Item the keeper carries, or ITEM_NONE. It lies in the RAM. |
| 40 | `unsigned char g_item_floor_color;` | The variable `g_item_floor_color`: Color of the item sprite in the floor. It lies in the RAM. |
| 42 | `unsigned char g_item_shown_x;` | The variable `g_item_shown_x`: Left edge of the item on screen. It lies in the RAM. |
| 44 | `unsigned char g_item_shown_y;` | The variable `g_item_shown_y`: Top row of the item on screen. It lies in the RAM. |
| 46 | `unsigned char g_item_shown_art;` | The variable `g_item_shown_art`: First picture row of the item on screen. It lies in the RAM. |
| 48 | `unsigned char g_item_rooms[ITEM_COUNT];` | The table `g_item_rooms`: Room of each item. It lies in the RAM. |
| 50 | `static unsigned char g_xs[ITEM_COUNT];` | The table `g_xs`: Left edge of each item. It lies in the RAM. Only this file can use it. |
| 52 | `static unsigned char g_ys[ITEM_COUNT];` | The table `g_ys`: Top row of each item. It lies in the RAM. Only this file can use it. |
| 54 | `static unsigned char g_shown;` | The variable `g_shown`: Item that was last on screen. It lies in the RAM. Only this file can use it. |
| 56 | `static unsigned char g_enemy_turn;` | The variable `g_enemy_turn`: Whether an enemy has the sprite in this frame. It lies in the RAM. Only this file can use it. |
| 58 | `static unsigned char g_button_down;` | The variable `g_button_down`: Whether the button was already down. It lies in the RAM. Only this file can use it. |
| 61 | `const unsigned char g_item_art[] = {` | The table `g_item_art`: Crank, foghorn, lens, key, two of the eel and the crab. It never changes, so it lies in the ROM. |
| 62 | `0xC0, 0xC0, 0xFE, 0x06, 0x06, 0x0F, 0x0F, 0x06, 0x03, 0x0F,` | This line has rows 0 to 7 of the crank and rows 0 and 1 of the foghorn. |
| 63 | `0x3F, 0xFF, 0xFF, 0x3F, 0x0F, 0x03, 0x18, 0x3C, 0x5A, 0xDB,` | This line has rows 2 to 7 of the foghorn and rows 0 to 3 of the lens. |
| 64 | `0xDB, 0x5A, 0x3C, 0x18, 0x00, 0x60, 0x90, 0x9F, 0x95, 0x65,` | This line has rows 4 to 7 of the lens and rows 0 to 5 of the key. |
| 65 | `0x00, 0x00, 0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10,` | This line has rows 6 and 7 of the key and rows 0 to 7 of the eel. |
| 66 | `0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00, 0xC3, 0x81,` | This line has rows 0 to 7 of the eel, second picture and rows 0 and 1 of the crab. |
| 67 | `0xA5, 0x7E, 0xDB, 0x7E, 0xA5, 0x42};` | This line has rows 2 to 7 of the crab. |
| 69 | `static const unsigned char g_colors[] = {0x0C,` | The table `g_colors`: Iron, red, pale glass and brass. It never changes, so it lies in the ROM. Only this file can use it. This is the number for the crank: `0x0C`. |
| 70 | `0x46,` | This is the number for the foghorn: `0x46`. |
| 71 | `0xAE,` | This is the number for the lens: `0xAE`. |
| 72 | `0x2A};` | This is the number for the key: `0x2A`. |
| 74 | `static const unsigned char g_start_rooms[] = {ROOM_BOATHOUSE,` | The table `g_start_rooms`: Start room of each item. It never changes, so it lies in the ROM. Only this file can use it. This is the number for the crank: `ROOM_BOATHOUSE` (2). |
| 75 | `ROOM_CAVE,` | This is the number for the foghorn: `ROOM_CAVE` (5). |
| 76 | `ROOM_WRECK,` | This is the number for the lens: `ROOM_WRECK` (7). |
| 77 | `ROOM_GROTTO};` | This is the number for the key: `ROOM_GROTTO` (6). |
| 79 | `static const unsigned char g_start_xs[] = {76, 32, 36, 120};` | The table `g_start_xs`: Start column of each item. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the crank: `76`, the foghorn: `32`, the lens: `36`, the key: `120`. |
| 81 | `static const unsigned char g_start_ys[] = {44, 72, 36, 80};` | The table `g_start_ys`: Start row of each item. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the crank: `44`, the foghorn: `72`, the lens: `36`, the key: `80`. |
| 87 | `static unsigned char FindTouched(void) {` | The function `FindTouched` begins here. Finds an item that touches the keeper. It gives back: Item number, or ITEM_NONE. |
| 88 | `unsigned char i;` | Makes a small variable `i` for this function only. |
| 89 | `unsigned char gap;` | Makes a small variable `gap` for this function only. |
| 90 | `for (i = 0; i < ITEM_COUNT; ++i) {` | A loop. It begins with `i = 0`. It goes on while `i < ITEM_COUNT` is true, and does `++i` after each round. `ITEM_COUNT` is `4`: Number of items. |
| 91 | `if (g_item_rooms[i] != g_room)` | Is `g_item_rooms[i] != g_room` true? Then the next part runs. `g_item_rooms`: Room of each item. `g_room`: Number of the current room, such as ROOM_ROCKS. `!=` asks if both sides are different. |
| 92 | `continue;` | Skips the rest of this round and goes on with the next one. |
| 94 | `gap = g_xs[i] + REACH;` | Puts `g_xs[i] + REACH` into `gap`. `g_xs`: Left edge of each item. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. The comment above it says why: Wraps past 0, so one compare checks both sides. |
| 95 | `gap -= g_keeper_x;` | Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 96 | `if (gap > REACH + REACH)` | Is `gap > REACH + REACH` true? Then the next part runs. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 97 | `continue;` | Skips the rest of this round and goes on with the next one. |
| 98 | `gap = g_ys[i] + REACH;` | Puts `g_ys[i] + REACH` into `gap`. `g_ys`: Top row of each item. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 99 | `gap -= g_keeper_y;` | Takes `g_keeper_y` away from `gap`. `g_keeper_y`: Top row, 1 to 88. |
| 100 | `if (gap <= REACH + REACH)` | Is `gap <= REACH + REACH` true? Then the next part runs. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. `<=` means: smaller, or the same. |
| 101 | `break;` | Leaves the loop now. |
| 102 | `}` | The end of the loop, back to its beginning. |
| 103 | `return i;` | Leaves the function and gives back `i`. |
| 104 | `}` | The end of the function `FindTouched`. |
| 112 | `static void UseButton(void) {` | The function `UseButton` begins here. Acts once each time the button goes down. |
| 113 | `if (TIA.inpt4 & BUTTON_UP) {` | Is `TIA.inpt4 & BUTTON_UP` true? Then the next part runs. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed. `&` keeps only the bits that are 1 on both sides. |
| 114 | `g_button_down = 0;` | Puts `0` into `g_button_down`. `g_button_down`: Whether the button was already down. |
| 115 | `return;` | Leaves the function now. |
| 116 | `}` | The end of this part. |
| 117 | `if (g_button_down)` | Is `g_button_down` true? Then the next part runs. `g_button_down`: Whether the button was already down. |
| 118 | `return;` | Leaves the function now. |
| 119 | `g_button_down = 1;` | Puts `1` into `g_button_down`. `g_button_down`: Whether the button was already down. |
| 120 | `if (g_item_held == ITEM_NONE) {` | Is `g_item_held == ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `==` asks if both sides are the same. |
| 121 | `g_item_held = FindTouched();` | Puts `FindTouched()` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `FindTouched`: Finds an item that touches the keeper. |
| 122 | `if (g_item_held != ITEM_NONE)` | Is `g_item_held != ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `!=` asks if both sides are different. |
| 123 | `SoundPlay(SOUND_PICK_UP);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_PICK_UP`. After that, the program goes on here. `SOUND_PICK_UP` is `5`: Item picked up. |
| 124 | `} else if (g_item_held == ITEM_HORN &&` | If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 125 | `g_room == ROOM_GROTTO && g_eel_health) {` | The question goes on. `&&` means “and”: this part must be true as well. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead. |
| 126 | `ShotFire(SHOT_BLAST);` | Calls the function `ShotFire`: Fires a shot, unless that one is still flying. It gets `SHOT_BLAST`. After that, the program goes on here. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. |
| 127 | `} else {` | If not, the next part runs. |
| 128 | `g_item_held = ITEM_NONE;` | Puts `ITEM_NONE` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. |
| 129 | `SoundPlay(SOUND_DROP);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_DROP`. After that, the program goes on here. `SOUND_DROP` is `6`: Item dropped. |
| 130 | `}` | The end of this part. |
| 131 | `}` | The end of the function `UseButton`. |
| 139 | `static void CarryHeld(void) {` | The function `CarryHeld` begins here. Keeps the carried item at the keeper's position. |
| 140 | `if (g_item_held == ITEM_NONE)` | Is `g_item_held == ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `==` asks if both sides are the same. |
| 141 | `return;` | Leaves the function now. |
| 142 | `g_item_rooms[g_item_held] = g_room;` | Puts `g_room` into `g_item_rooms[g_item_held]`. `g_item_rooms`: Room of each item. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 143 | `g_xs[g_item_held] = g_keeper_x;` | Puts `g_keeper_x` into `g_xs[g_item_held]`. `g_xs`: Left edge of each item. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 144 | `g_ys[g_item_held] = g_keeper_y;` | Puts `g_keeper_y` into `g_ys[g_item_held]`. `g_ys`: Top row of each item. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_keeper_y`: Top row, 1 to 88. |
| 145 | `}` | The end of the function `CarryHeld`. |
| 152 | `static void HoldOut(void) {` | The function `HoldOut` begins here. Moves the shown item in front of the keeper. |
| 153 | `if (g_keeper_faces_left) {` | Is `g_keeper_faces_left` true? Then the next part runs. `g_keeper_faces_left`: 1 if the keeper faces left, else 0. |
| 154 | `TIA.refp1 = FACE_LEFT;` | Puts `FACE_LEFT` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes a held item face left. |
| 155 | `g_item_shown_x -= KEEPER_WIDTH;` | Takes `KEEPER_WIDTH` away from `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `KEEPER_WIDTH` is `8`: Keeper width in pixels. |
| 156 | `} else {` | If not, the next part runs. |
| 157 | `g_item_shown_x += KEEPER_WIDTH;` | Adds `KEEPER_WIDTH` to `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `KEEPER_WIDTH` is `8`: Keeper width in pixels. |
| 158 | `}` | The end of this part. |
| 160 | `if (g_item_shown_x > LAST_X)` | Is `g_item_shown_x > LAST_X` true? Then the next part runs. `g_item_shown_x`: Left edge of the item on screen. `LAST_X` is `152`: Farthest right column of a sprite. The comment above it says why: Off either side of the screen is past LAST_X. |
| 161 | `g_item_shown_x = g_keeper_x;` | Puts `g_keeper_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 162 | `}` | The end of the function `HoldOut`. |
| 168 | `static unsigned char ShowNextItem(void) {` | The function `ShowNextItem` begins here. Shows the next item that is in this room. It gives back: 1 if there is one, else 0. |
| 169 | `unsigned char tries;` | Makes a small variable `tries` for this function only. |
| 170 | `for (tries = ITEM_COUNT; tries; --tries) {` | A loop. It begins with `tries = ITEM_COUNT`. It goes on while `tries` is true, and does `--tries` after each round. `ITEM_COUNT` is `4`: Number of items. |
| 171 | `if (++g_shown >= ITEM_COUNT)` | Is `++g_shown >= ITEM_COUNT` true? Then the next part runs. `g_shown`: Item that was last on screen. `ITEM_COUNT` is `4`: Number of items. `>=` means: bigger, or the same. |
| 172 | `g_shown = 0;` | Puts `0` into `g_shown`. `g_shown`: Item that was last on screen. |
| 173 | `if (g_item_rooms[g_shown] != g_room)` | Is `g_item_rooms[g_shown] != g_room` true? Then the next part runs. `g_item_rooms`: Room of each item. `g_shown`: Item that was last on screen. `g_room`: Number of the current room, such as ROOM_ROCKS. `!=` asks if both sides are different. |
| 174 | `continue;` | Skips the rest of this round and goes on with the next one. |
| 175 | `g_item_shown_x = g_xs[g_shown];` | Puts `g_xs[g_shown]` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `g_xs`: Left edge of each item. `g_shown`: Item that was last on screen. |
| 176 | `g_item_shown_y = g_ys[g_shown];` | Puts `g_ys[g_shown]` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `g_ys`: Top row of each item. `g_shown`: Item that was last on screen. |
| 178 | `if (g_item_shown_y > LAST_Y)` | Is `g_item_shown_y > LAST_Y` true? Then the next part runs. `g_item_shown_y`: Top row of the item on screen. `LAST_Y` is `80`: Lowest row of a sprite above the floor. The comment above it says why: The floor has the sprite for the carried item. |
| 179 | `g_item_shown_y = LAST_Y;` | Puts `LAST_Y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `LAST_Y` is `80`: Lowest row of a sprite above the floor. |
| 180 | `g_item_shown_art = g_shown << 3;` | Puts `g_shown << 3` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `g_shown`: Item that was last on screen. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 181 | `TIA.colup1 = g_colors[g_shown];` | Puts `g_colors[g_shown]` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `g_colors`: Iron, red, pale glass and brass. `g_shown`: Item that was last on screen. |
| 182 | `TIA.refp1 = 0;` | Puts `0` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. |
| 183 | `TIA.nusiz1 = SIZE_ITEM;` | Puts `SIZE_ITEM` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_ITEM` is `0x20`: Normal width, and a shot four pixels wide. |
| 184 | `if (g_shown == g_item_held)` | Is `g_shown == g_item_held` true? Then the next part runs. `g_shown`: Item that was last on screen. `g_item_held`: Item the keeper carries, or ITEM_NONE. `==` asks if both sides are the same. |
| 185 | `HoldOut();` | Calls the function `HoldOut`: Moves the shown item in front of the keeper. After that, the program goes on here. |
| 186 | `return 1;` | Leaves the function and gives back `1`. |
| 187 | `}` | The end of the loop, back to its beginning. |
| 188 | `return 0;` | Leaves the function and gives back `0`. |
| 189 | `}` | The end of the function `ShowNextItem`. |
| 195 | `static unsigned char ShowEnemy(void) {` | The function `ShowEnemy` begins here. Shows the enemy of this room, if there is one. It gives back: 1 if there is one, else 0. |
| 196 | `if (g_room == ROOM_PIER) {` | Is `g_room == ROOM_PIER` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_PIER` is `1`: Number of the Pier room. `==` asks if both sides are the same. |
| 197 | `CrabShow();` | Calls the function `CrabShow`: Gives the item sprite to the crab for this frame. After that, the program goes on here. |
| 198 | `return 1;` | Leaves the function and gives back `1`. |
| 199 | `}` | The end of this part. |
| 200 | `if (g_room == ROOM_GROTTO && g_eel_health) {` | Is `g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 201 | `EelShow();` | Calls the function `EelShow`: Gives the item sprite to the eel for this frame. After that, the program goes on here. |
| 202 | `return 1;` | Leaves the function and gives back `1`. |
| 203 | `}` | The end of this part. |
| 204 | `return 0;` | Leaves the function and gives back `0`. |
| 205 | `}` | The end of the function `ShowEnemy`. |
| 213 | `static void ShowSprite(void) {` | The function `ShowSprite` begins here. Picks what the shared sprite shows in this frame. |
| 214 | `g_enemy_turn = !g_enemy_turn;` | Puts `!g_enemy_turn` into `g_enemy_turn`. `g_enemy_turn`: Whether an enemy has the sprite in this frame. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 215 | `if (g_enemy_turn && ShowEnemy())` | Is `g_enemy_turn && ShowEnemy()` true? Then the next part runs. `g_enemy_turn`: Whether an enemy has the sprite in this frame. `ShowEnemy`: Shows the enemy of this room, if there is one. `&&` means “and”: both sides must be true. |
| 216 | `return;` | Leaves the function now. |
| 217 | `if (ShowNextItem() \|\| ShowEnemy())` | Is `ShowNextItem() \|\| ShowEnemy()` true? Then the next part runs. `ShowNextItem`: Shows the next item that is in this room. `ShowEnemy`: Shows the enemy of this room, if there is one. `\|\|` means “or”: it is enough if one side is true. |
| 218 | `return;` | Leaves the function now. |
| 219 | `g_item_shown_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `ROW_HIDDEN` is `200`: Row that hides the item, because it is off the screen. |
| 220 | `}` | The end of the function `ShowSprite`. |
| 222 | `void ItemInit(void) {` | The function `ItemInit` begins here. Puts every item at its start position. |
| 223 | `unsigned char i;` | Makes a small variable `i` for this function only. |
| 224 | `for (i = 0; i < ITEM_COUNT; ++i) {` | A loop. It begins with `i = 0`. It goes on while `i < ITEM_COUNT` is true, and does `++i` after each round. `ITEM_COUNT` is `4`: Number of items. |
| 225 | `g_item_rooms[i] = g_start_rooms[i];` | Puts `g_start_rooms[i]` into `g_item_rooms[i]`. `g_item_rooms`: Room of each item. `g_start_rooms`: Start room of each item. |
| 226 | `g_xs[i] = g_start_xs[i];` | Puts `g_start_xs[i]` into `g_xs[i]`. `g_xs`: Left edge of each item. `g_start_xs`: Start column of each item. |
| 227 | `g_ys[i] = g_start_ys[i];` | Puts `g_start_ys[i]` into `g_ys[i]`. `g_ys`: Top row of each item. `g_start_ys`: Start row of each item. |
| 228 | `}` | The end of the loop, back to its beginning. |
| 229 | `g_item_held = ITEM_NONE;` | Puts `ITEM_NONE` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. |
| 230 | `TIA.vdelp1 = DELAY_ON;` | Puts `DELAY_ON` into `TIA.vdelp1`. `TIA.vdelp1` makes the second sprite wait for the first. `DELAY_ON` is `0x01`: Delays the item sprite until the keeper sprite is set. |
| 231 | `}` | The end of the function `ItemInit`. |
| 233 | `void ItemUpdate(void) {` | The function `ItemUpdate` begins here. Picks up, carries, drops and shows items. |
| 234 | `UseButton();` | Calls the function `UseButton`: Acts once each time the button goes down. After that, the program goes on here. |
| 235 | `CarryHeld();` | Calls the function `CarryHeld`: Keeps the carried item at the keeper's position. After that, the program goes on here. |
| 236 | `ShowSprite();` | Calls the function `ShowSprite`: Picks what the shared sprite shows in this frame. After that, the program goes on here. |
| 238 | `g_item_floor_color = g_item_held == ITEM_NONE` | Puts `g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM` into `g_item_floor_color`. `g_item_floor_color`: Color of the item sprite in the floor. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `COLOR_FLOOR_ITEM` is `0x00`: Color of the carried item in the floor, black. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. The comment above it says why: In the color of the wall, nothing shows. |
| 239 | `? g_room_walls[g_room]` | This belongs to the line above. If the answer is yes, this is taken. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 240 | `: COLOR_FLOOR_ITEM;` | This belongs to the line above. If the answer is no, this is taken. `COLOR_FLOOR_ITEM` is `0x00`: Color of the carried item in the floor, black. |
| 241 | `}` | The end of the function `ItemUpdate`. |

#### File: [`shot.c`](0x0041_shots/shot.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "shot.h"
#include "eel.h"
#include "keeper.h"
#include "room.h"
#include "sound.h"

/** Row that means there is no shot. */
#define ROW_NONE 200
/** Farthest right column of a shot. */
#define LAST_X 156
/** Pixels a shot flies each frame. */
#define SPEED 3
/** Rows from the top of the shooter to its shot. */
#define MUZZLE_ROW 3
/** Pixels a shot may touch left of its target. */
#define HIT_LEFT 3
/** Width in which a shot hits the eel. */
#define HIT_EEL 18
/** Width in which a shot hits the keeper. */
#define HIT_KEEPER 9
/** Last row of a target that can be hit. */
#define HIT_ROWS 7

/** Column of each shot. */
unsigned char g_shot_xs[SHOT_COUNT];
/** Row of each shot. */
unsigned char g_shot_ys[SHOT_COUNT];
/** Whether each shot flies left. */
static unsigned char g_lefts[SHOT_COUNT];

void ShotClear(void) {
    g_shot_ys[SHOT_BLAST] = ROW_NONE;
    g_shot_ys[SHOT_SPIT] = ROW_NONE;
}

void __fastcall__ ShotFire(unsigned char shot) {
    if (g_shot_ys[shot] != ROW_NONE)
        return;
    if (shot == SHOT_BLAST) {
        g_shot_xs[SHOT_BLAST] = g_keeper_x;
        g_shot_ys[SHOT_BLAST] = g_keeper_y + MUZZLE_ROW;
        g_lefts[SHOT_BLAST] = g_keeper_faces_left;
        SoundPlay(SOUND_BLAST);
        return;
    }
    g_shot_xs[SHOT_SPIT] = g_eel_x;
    g_shot_ys[SHOT_SPIT] = g_eel_y + MUZZLE_ROW;
    g_lefts[SHOT_SPIT] = g_eel_left;
    SoundPlay(SOUND_SPIT);
}

/**
 * @brief Moves one shot and removes it at the screen edge.
 * @param i Shot to move.
 */
static void Fly(unsigned char i) {
    if (g_shot_ys[i] == ROW_NONE)
        return;
    if (g_lefts[i])
        g_shot_xs[i] -= SPEED;
    else
        g_shot_xs[i] += SPEED;
    /* Past the left edge wraps to a high number. */
    if (g_shot_xs[i] > LAST_X)
        g_shot_ys[i] = ROW_NONE;
}

/**
 * @brief Checks if the blast hits the eel.
 */
static void CheckBlast(void) {
    unsigned char gap = g_shot_ys[SHOT_BLAST] - g_eel_y;
    if (gap > HIT_ROWS)
        return;
    gap = g_shot_xs[SHOT_BLAST] + HIT_LEFT;
    gap -= g_eel_x;
    if (gap > HIT_EEL)
        return;
    g_shot_ys[SHOT_BLAST] = ROW_NONE;
    EelHit();
}

/**
 * @brief Checks if the spit hits a rock or the keeper.
 *
 * The blast goes through rocks, because the eel hides in them.
 */
static void CheckSpit(void) {
    unsigned char gap;
    if (g_shot_ys[SHOT_SPIT] == ROW_NONE)
        return;
    gap = g_shot_ys[SHOT_SPIT] - g_keeper_y;
    if (gap <= HIT_ROWS) {
        gap = g_shot_xs[SHOT_SPIT] + HIT_LEFT;
        gap -= g_keeper_x;
        if (gap <= HIT_KEEPER) {
            EelCatchKeeper();
            return;
        }
    }
    g_room_probe_x = g_shot_xs[SHOT_SPIT];
    g_room_probe_y = g_shot_ys[SHOT_SPIT];
    if (RoomIsWall())
        g_shot_ys[SHOT_SPIT] = ROW_NONE;
}

void ShotUpdate(void) {
    Fly(SHOT_BLAST);
    Fly(SHOT_SPIT);
    CheckSpit();
    CheckBlast();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "eel.h"` | Brings in `eel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#define ROW_NONE 200` | From now on, `ROW_NONE` means `200`. Row that means there is no shot. It needs no memory. |
| 16 | `#define LAST_X 156` | From now on, `LAST_X` means `156`. Farthest right column of a shot. It needs no memory. |
| 18 | `#define SPEED 3` | From now on, `SPEED` means `3`. Pixels a shot flies each frame. It needs no memory. |
| 20 | `#define MUZZLE_ROW 3` | From now on, `MUZZLE_ROW` means `3`. Rows from the top of the shooter to its shot. It needs no memory. |
| 22 | `#define HIT_LEFT 3` | From now on, `HIT_LEFT` means `3`. Pixels a shot may touch left of its target. It needs no memory. |
| 24 | `#define HIT_EEL 18` | From now on, `HIT_EEL` means `18`. Width in which a shot hits the eel. It needs no memory. |
| 26 | `#define HIT_KEEPER 9` | From now on, `HIT_KEEPER` means `9`. Width in which a shot hits the keeper. It needs no memory. |
| 28 | `#define HIT_ROWS 7` | From now on, `HIT_ROWS` means `7`. Last row of a target that can be hit. It needs no memory. |
| 31 | `unsigned char g_shot_xs[SHOT_COUNT];` | The table `g_shot_xs`: Column of each shot. It lies in the RAM. |
| 33 | `unsigned char g_shot_ys[SHOT_COUNT];` | The table `g_shot_ys`: Row of each shot. It lies in the RAM. |
| 35 | `static unsigned char g_lefts[SHOT_COUNT];` | The table `g_lefts`: Whether each shot flies left. It lies in the RAM. Only this file can use it. |
| 37 | `void ShotClear(void) {` | The function `ShotClear` begins here. Removes both shots. |
| 38 | `g_shot_ys[SHOT_BLAST] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `ROW_NONE` is `200`: Row that means there is no shot. |
| 39 | `g_shot_ys[SHOT_SPIT] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot. |
| 40 | `}` | The end of the function `ShotClear`. |
| 42 | `void __fastcall__ ShotFire(unsigned char shot) {` | The function `ShotFire` begins here. Fires a shot, unless that one is still flying. It gets the number `shot`: SHOT_BLAST or SHOT_SPIT. |
| 43 | `if (g_shot_ys[shot] != ROW_NONE)` | Is `g_shot_ys[shot] != ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot. `!=` asks if both sides are different. |
| 44 | `return;` | Leaves the function now. |
| 45 | `if (shot == SHOT_BLAST) {` | Is `shot == SHOT_BLAST` true? Then the next part runs. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `==` asks if both sides are the same. |
| 46 | `g_shot_xs[SHOT_BLAST] = g_keeper_x;` | Puts `g_keeper_x` into `g_shot_xs[SHOT_BLAST]`. `g_shot_xs`: Column of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 47 | `g_shot_ys[SHOT_BLAST] = g_keeper_y + MUZZLE_ROW;` | Puts `g_keeper_y + MUZZLE_ROW` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_y`: Top row, 1 to 88. `MUZZLE_ROW` is `3`: Rows from the top of the shooter to its shot. |
| 48 | `g_lefts[SHOT_BLAST] = g_keeper_faces_left;` | Puts `g_keeper_faces_left` into `g_lefts[SHOT_BLAST]`. `g_lefts`: Whether each shot flies left. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_faces_left`: 1 if the keeper faces left, else 0. |
| 49 | `SoundPlay(SOUND_BLAST);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_BLAST`. After that, the program goes on here. `SOUND_BLAST` is `0`: Foghorn blast. |
| 50 | `return;` | Leaves the function now. |
| 51 | `}` | The end of this part. |
| 52 | `g_shot_xs[SHOT_SPIT] = g_eel_x;` | Puts `g_eel_x` into `g_shot_xs[SHOT_SPIT]`. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_x`: Left edge in pixels. |
| 53 | `g_shot_ys[SHOT_SPIT] = g_eel_y + MUZZLE_ROW;` | Puts `g_eel_y + MUZZLE_ROW` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_y`: Top row. `MUZZLE_ROW` is `3`: Rows from the top of the shooter to its shot. |
| 54 | `g_lefts[SHOT_SPIT] = g_eel_left;` | Puts `g_eel_left` into `g_lefts[SHOT_SPIT]`. `g_lefts`: Whether each shot flies left. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_left`: 1 if the eel faces left, else 0. |
| 55 | `SoundPlay(SOUND_SPIT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_SPIT`. After that, the program goes on here. `SOUND_SPIT` is `1`: Eel spitting. |
| 56 | `}` | The end of the function `ShotFire`. |
| 62 | `static void Fly(unsigned char i) {` | The function `Fly` begins here. Moves one shot and removes it at the screen edge. It gets the number `i`: Shot to move. |
| 63 | `if (g_shot_ys[i] == ROW_NONE)` | Is `g_shot_ys[i] == ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot. `==` asks if both sides are the same. |
| 64 | `return;` | Leaves the function now. |
| 65 | `if (g_lefts[i])` | Is `g_lefts[i]` true? Then the next part runs. `g_lefts`: Whether each shot flies left. |
| 66 | `g_shot_xs[i] -= SPEED;` | Takes `SPEED` away from `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame. |
| 67 | `else` | If not, the next part runs. |
| 68 | `g_shot_xs[i] += SPEED;` | Adds `SPEED` to `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame. |
| 70 | `if (g_shot_xs[i] > LAST_X)` | Is `g_shot_xs[i] > LAST_X` true? Then the next part runs. `g_shot_xs`: Column of each shot. `LAST_X` is `156`: Farthest right column of a shot. The comment above it says why: Past the left edge wraps to a high number. |
| 71 | `g_shot_ys[i] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[i]`. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot. |
| 72 | `}` | The end of the function `Fly`. |
| 77 | `static void CheckBlast(void) {` | The function `CheckBlast` begins here. Checks if the blast hits the eel. |
| 78 | `unsigned char gap = g_shot_ys[SHOT_BLAST] - g_eel_y;` | Makes a small variable `gap` for this function only, and puts `g_shot_ys[SHOT_BLAST] - g_eel_y` into it. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_eel_y`: Top row. |
| 79 | `if (gap > HIT_ROWS)` | Is `gap > HIT_ROWS` true? Then the next part runs. `HIT_ROWS` is `7`: Last row of a target that can be hit. |
| 80 | `return;` | Leaves the function now. |
| 81 | `gap = g_shot_xs[SHOT_BLAST] + HIT_LEFT;` | Puts `g_shot_xs[SHOT_BLAST] + HIT_LEFT` into `gap`. `g_shot_xs`: Column of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `HIT_LEFT` is `3`: Pixels a shot may touch left of its target. |
| 82 | `gap -= g_eel_x;` | Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels. |
| 83 | `if (gap > HIT_EEL)` | Is `gap > HIT_EEL` true? Then the next part runs. `HIT_EEL` is `18`: Width in which a shot hits the eel. |
| 84 | `return;` | Leaves the function now. |
| 85 | `g_shot_ys[SHOT_BLAST] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `ROW_NONE` is `200`: Row that means there is no shot. |
| 86 | `EelHit();` | Calls the function `EelHit`: Hurts the eel once. After that, the program goes on here. |
| 87 | `}` | The end of the function `CheckBlast`. |
| 94 | `static void CheckSpit(void) {` | The function `CheckSpit` begins here. Checks if the spit hits a rock or the keeper. |
| 95 | `unsigned char gap;` | Makes a small variable `gap` for this function only. |
| 96 | `if (g_shot_ys[SHOT_SPIT] == ROW_NONE)` | Is `g_shot_ys[SHOT_SPIT] == ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot. `==` asks if both sides are the same. |
| 97 | `return;` | Leaves the function now. |
| 98 | `gap = g_shot_ys[SHOT_SPIT] - g_keeper_y;` | Puts `g_shot_ys[SHOT_SPIT] - g_keeper_y` into `gap`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_keeper_y`: Top row, 1 to 88. |
| 99 | `if (gap <= HIT_ROWS) {` | Is `gap <= HIT_ROWS` true? Then the next part runs. `HIT_ROWS` is `7`: Last row of a target that can be hit. `<=` means: smaller, or the same. |
| 100 | `gap = g_shot_xs[SHOT_SPIT] + HIT_LEFT;` | Puts `g_shot_xs[SHOT_SPIT] + HIT_LEFT` into `gap`. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `HIT_LEFT` is `3`: Pixels a shot may touch left of its target. |
| 101 | `gap -= g_keeper_x;` | Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 102 | `if (gap <= HIT_KEEPER) {` | Is `gap <= HIT_KEEPER` true? Then the next part runs. `HIT_KEEPER` is `9`: Width in which a shot hits the keeper. `<=` means: smaller, or the same. |
| 103 | `EelCatchKeeper();` | Calls the function `EelCatchKeeper`: Sends the keeper back to the start and heals the eel. After that, the program goes on here. |
| 104 | `return;` | Leaves the function now. |
| 105 | `}` | The end of this part. |
| 106 | `}` | The end of this part. |
| 107 | `g_room_probe_x = g_shot_xs[SHOT_SPIT];` | Puts `g_shot_xs[SHOT_SPIT]` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. |
| 108 | `g_room_probe_y = g_shot_ys[SHOT_SPIT];` | Puts `g_shot_ys[SHOT_SPIT]` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. |
| 109 | `if (RoomIsWall())` | Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position. |
| 110 | `g_shot_ys[SHOT_SPIT] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot. |
| 111 | `}` | The end of the function `CheckSpit`. |
| 113 | `void ShotUpdate(void) {` | The function `ShotUpdate` begins here. Moves both shots and checks what they hit. |
| 114 | `Fly(SHOT_BLAST);` | Calls the function `Fly`: Moves one shot and removes it at the screen edge. It gets `SHOT_BLAST`. After that, the program goes on here. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. |
| 115 | `Fly(SHOT_SPIT);` | Calls the function `Fly`: Moves one shot and removes it at the screen edge. It gets `SHOT_SPIT`. After that, the program goes on here. `SHOT_SPIT` is `1`: Number of the eel's shot. |
| 116 | `CheckSpit();` | Calls the function `CheckSpit`: Checks if the spit hits a rock or the keeper. After that, the program goes on here. |
| 117 | `CheckBlast();` | Calls the function `CheckBlast`: Checks if the blast hits the eel. After that, the program goes on here. |
| 118 | `}` | The end of the function `ShotUpdate`. |

#### File: [`shot.h`](0x0041_shots/shot.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SHOT_H
#define SHOT_H

/** Number of the keeper's shot, a blast from the foghorn. */
#define SHOT_BLAST 0
/** Number of the eel's shot. */
#define SHOT_SPIT 1
/** Number of shots. */
#define SHOT_COUNT 2

/** Column of each shot. */
extern unsigned char g_shot_xs[];
/** Row of each shot, or past the last row if there is none. */
extern unsigned char g_shot_ys[];

/**
 * @brief Removes both shots.
 */
void ShotClear(void);

/**
 * @brief Fires a shot, unless that one is still flying.
 * @param shot SHOT_BLAST or SHOT_SPIT.
 */
void __fastcall__ ShotFire(unsigned char shot);

/**
 * @brief Moves both shots and checks what they hit.
 *
 * Call before the picture, where there is time to spare. Does
 * nothing when no shot flies.
 */
void ShotUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SHOT_H` | Reads the rest of the file only if `SHOT_H` is not known yet. So nothing is read twice. |
| 8 | `#define SHOT_H` | Remembers that this file was read. From now on, `SHOT_H` is known. |
| 11 | `#define SHOT_BLAST 0` | From now on, `SHOT_BLAST` means `0`. Number of the keeper's shot, a blast from the foghorn. It needs no memory. |
| 13 | `#define SHOT_SPIT 1` | From now on, `SHOT_SPIT` means `1`. Number of the eel's shot. It needs no memory. |
| 15 | `#define SHOT_COUNT 2` | From now on, `SHOT_COUNT` means `2`. Number of shots. It needs no memory. |
| 18 | `extern unsigned char g_shot_xs[];` | The table `g_shot_xs`: Column of each shot. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_shot_ys[];` | The table `g_shot_ys`: Row of each shot, or past the last row if there is none. It is made in another file. This line only says that it exists. |
| 25 | `void ShotClear(void);` | Says that there is a function `ShotClear`. Its code is in another file. Removes both shots. |
| 31 | `void __fastcall__ ShotFire(unsigned char shot);` | Says that there is a function `ShotFire`. Its code is in another file. Fires a shot, unless that one is still flying. It gets the number `shot`: SHOT_BLAST or SHOT_SPIT. |
| 39 | `void ShotUpdate(void);` | Says that there is a function `ShotUpdate`. Its code is in another file. Moves both shots and checks what they hit. |
| 41 | `#endif` | The end of `#ifndef`. |

#### File: [`crab.c`](0x0041_shots/crab.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "crab.h"
#include "item.h"
#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include "sound.h"
#include <atari2600.h>

/** Farthest left column of the crab. */
#define MIN_X 40
/** Farthest right column, as the crab is 16 pixels wide. */
#define MAX_X 104
/** Row of the crab, below the way in from the Rocks. */
#define CRAB_Y 56
/** Pixels left of the crab where it can pinch. */
#define PINCH_LEFT 5
/** Width of the whole pinch, in pixels. */
#define PINCH_WIDTH 18
/** Rows above or below the crab where it can pinch. */
#define PINCH_ROWS 5
/** Double width. */
#define SIZE_CRAB 0x25
/** Crab color, red. */
#define COLOR_CRAB 0x46
/** First picture row of the crab in g_item_art. */
#define ART_CRAB 48

/** Left edge in pixels. */
static unsigned char g_x;
/** Whether the crab walks left. */
static unsigned char g_left;

/**
 * @brief Walks back and forth.
 */
static void Walk(void) {
    /* Also brings it back from 0 at the start of the game. */
    if (g_x <= MIN_X)
        g_left = 0;
    else if (g_x == MAX_X)
        g_left = 1;
    if (g_left)
        --g_x;
    else
        ++g_x;
}

/**
 * @brief Checks if the crab touches the keeper.
 * @return 1 if the keeper is pinched, else 0.
 */
static unsigned char IsKeeperPinched(void) {
    unsigned char gap = g_keeper_x + PINCH_LEFT;
    gap -= g_x;
    if (gap > PINCH_WIDTH)
        return 0;
    gap = g_keeper_y + PINCH_ROWS;
    gap -= CRAB_Y;
    return gap <= PINCH_ROWS + PINCH_ROWS;
}

void CrabUpdate(void) {
    if (g_room != ROOM_PIER)
        return;
    Walk();
    if (IsKeeperPinched()) {
        RoomEnter(ROOM_ROCKS);
        KeeperInit();
        SoundPlay(SOUND_KEEPER_HIT);
    }
}

void CrabShow(void) {
    g_item_shown_x = g_x;
    g_item_shown_y = CRAB_Y;
    g_item_shown_art = ART_CRAB;
    TIA.colup1 = COLOR_CRAB;
    TIA.nusiz1 = SIZE_CRAB;
    /* The picture flips now and then, so the legs move. */
    TIA.refp1 = g_x;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "crab.h"` | Brings in `crab.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 16 | `#define MIN_X 40` | From now on, `MIN_X` means `40`. Farthest left column of the crab. It needs no memory. |
| 18 | `#define MAX_X 104` | From now on, `MAX_X` means `104`. Farthest right column, as the crab is 16 pixels wide. It needs no memory. |
| 20 | `#define CRAB_Y 56` | From now on, `CRAB_Y` means `56`. Row of the crab, below the way in from the Rocks. It needs no memory. |
| 22 | `#define PINCH_LEFT 5` | From now on, `PINCH_LEFT` means `5`. Pixels left of the crab where it can pinch. It needs no memory. |
| 24 | `#define PINCH_WIDTH 18` | From now on, `PINCH_WIDTH` means `18`. Width of the whole pinch, in pixels. It needs no memory. |
| 26 | `#define PINCH_ROWS 5` | From now on, `PINCH_ROWS` means `5`. Rows above or below the crab where it can pinch. It needs no memory. |
| 28 | `#define SIZE_CRAB 0x25` | From now on, `SIZE_CRAB` means `0x25`. Double width. It needs no memory. |
| 30 | `#define COLOR_CRAB 0x46` | From now on, `COLOR_CRAB` means `0x46`. Crab color, red. It needs no memory. |
| 32 | `#define ART_CRAB 48` | From now on, `ART_CRAB` means `48`. First picture row of the crab in g_item_art. It needs no memory. |
| 35 | `static unsigned char g_x;` | The variable `g_x`: Left edge in pixels. It lies in the RAM. Only this file can use it. |
| 37 | `static unsigned char g_left;` | The variable `g_left`: Whether the crab walks left. It lies in the RAM. Only this file can use it. |
| 42 | `static void Walk(void) {` | The function `Walk` begins here. Walks back and forth. |
| 44 | `if (g_x <= MIN_X)` | Is `g_x <= MIN_X` true? Then the next part runs. `g_x`: Left edge in pixels. `MIN_X` is `40`: Farthest left column of the crab. `<=` means: smaller, or the same. The comment above it says why: Also brings it back from 0 at the start of the game. |
| 45 | `g_left = 0;` | Puts `0` into `g_left`. `g_left`: Whether the crab walks left. |
| 46 | `else if (g_x == MAX_X)` | If not, one more question: is `g_x == MAX_X` true? Then the next part runs. `g_x`: Left edge in pixels. `MAX_X` is `104`: Farthest right column, as the crab is 16 pixels wide. `==` asks if both sides are the same. |
| 47 | `g_left = 1;` | Puts `1` into `g_left`. `g_left`: Whether the crab walks left. |
| 48 | `if (g_left)` | Is `g_left` true? Then the next part runs. `g_left`: Whether the crab walks left. |
| 49 | `--g_x;` | Takes 1 away from `g_x`. `g_x`: Left edge in pixels. |
| 50 | `else` | If not, the next part runs. |
| 51 | `++g_x;` | Adds 1 to `g_x`. `g_x`: Left edge in pixels. |
| 52 | `}` | The end of the function `Walk`. |
| 58 | `static unsigned char IsKeeperPinched(void) {` | The function `IsKeeperPinched` begins here. Checks if the crab touches the keeper. It gives back: 1 if the keeper is pinched, else 0. |
| 59 | `unsigned char gap = g_keeper_x + PINCH_LEFT;` | Makes a small variable `gap` for this function only, and puts `g_keeper_x + PINCH_LEFT` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `PINCH_LEFT` is `5`: Pixels left of the crab where it can pinch. |
| 60 | `gap -= g_x;` | Takes `g_x` away from `gap`. `g_x`: Left edge in pixels. |
| 61 | `if (gap > PINCH_WIDTH)` | Is `gap > PINCH_WIDTH` true? Then the next part runs. `PINCH_WIDTH` is `18`: Width of the whole pinch, in pixels. |
| 62 | `return 0;` | Leaves the function and gives back `0`. |
| 63 | `gap = g_keeper_y + PINCH_ROWS;` | Puts `g_keeper_y + PINCH_ROWS` into `gap`. `g_keeper_y`: Top row, 1 to 88. `PINCH_ROWS` is `5`: Rows above or below the crab where it can pinch. |
| 64 | `gap -= CRAB_Y;` | Takes `CRAB_Y` away from `gap`. `CRAB_Y` is `56`: Row of the crab, below the way in from the Rocks. |
| 65 | `return gap <= PINCH_ROWS + PINCH_ROWS;` | Leaves the function and gives back `gap <= PINCH_ROWS + PINCH_ROWS`. `PINCH_ROWS` is `5`: Rows above or below the crab where it can pinch. `<=` means: smaller, or the same. |
| 66 | `}` | The end of the function `IsKeeperPinched`. |
| 68 | `void CrabUpdate(void) {` | The function `CrabUpdate` begins here. Walks the crab and pinches the keeper. |
| 69 | `if (g_room != ROOM_PIER)` | Is `g_room != ROOM_PIER` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_PIER` is `1`: Number of the Pier room. `!=` asks if both sides are different. |
| 70 | `return;` | Leaves the function now. |
| 71 | `Walk();` | Calls the function `Walk`: Walks back and forth. After that, the program goes on here. |
| 72 | `if (IsKeeperPinched()) {` | Is `IsKeeperPinched()` true? Then the next part runs. `IsKeeperPinched`: Checks if the crab touches the keeper. |
| 73 | `RoomEnter(ROOM_ROCKS);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room. |
| 74 | `KeeperInit();` | Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here. |
| 75 | `SoundPlay(SOUND_KEEPER_HIT);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_KEEPER_HIT`. After that, the program goes on here. `SOUND_KEEPER_HIT` is `4`: Keeper hit or bitten. |
| 76 | `}` | The end of this part. |
| 77 | `}` | The end of the function `CrabUpdate`. |
| 79 | `void CrabShow(void) {` | The function `CrabShow` begins here. Gives the item sprite to the crab for this frame. |
| 80 | `g_item_shown_x = g_x;` | Puts `g_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. `g_x`: Left edge in pixels. |
| 81 | `g_item_shown_y = CRAB_Y;` | Puts `CRAB_Y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen, or past the last row. `CRAB_Y` is `56`: Row of the crab, below the way in from the Rocks. |
| 82 | `g_item_shown_art = ART_CRAB;` | Puts `ART_CRAB` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `ART_CRAB` is `48`: First picture row of the crab in g_item_art. |
| 83 | `TIA.colup1 = COLOR_CRAB;` | Puts `COLOR_CRAB` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_CRAB` is `0x46`: Crab color, red. |
| 84 | `TIA.nusiz1 = SIZE_CRAB;` | Puts `SIZE_CRAB` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_CRAB` is `0x25`: Double width. |
| 86 | `TIA.refp1 = g_x;` | Puts `g_x` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `g_x`: Left edge in pixels. The comment above it says why: The picture flips now and then, so the legs move. |
| 87 | `}` | The end of the function `CrabShow`. |

#### File: [`crab.h`](0x0041_shots/crab.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef CRAB_H
#define CRAB_H

/**
 * @brief Walks the crab and pinches the keeper.
 *
 * The crab guards the way down from the Pier. It cannot be
 * killed, only dodged. Call while the screen is blank, after
 * the keeper has moved.
 */
void CrabUpdate(void);

/**
 * @brief Gives the item sprite to the crab for this frame.
 */
void CrabShow(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef CRAB_H` | Reads the rest of the file only if `CRAB_H` is not known yet. So nothing is read twice. |
| 8 | `#define CRAB_H` | Remembers that this file was read. From now on, `CRAB_H` is known. |
| 17 | `void CrabUpdate(void);` | Says that there is a function `CrabUpdate`. Its code is in another file. Walks the crab and pinches the keeper. |
| 22 | `void CrabShow(void);` | Says that there is a function `CrabShow`. Its code is in another file. Gives the item sprite to the crab for this frame. |
| 24 | `#endif` | The end of `#ifndef`. |

#### File: [`frame.c`](0x0041_shots/frame.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/**
 * Timer ticks for 36 vertical blank lines (36 * 76 / 64).
 *
 * The kernel uses up line 37 while it waits for the picture.
 */
#define VBLANK_TICKS 42
/**
 * Timer ticks for 30 overscan lines (30 * 76 / 64).
 *
 * One less than the exact 35, because the timer starts part way
 * into the first line. With 35 it can run out too late, which
 * adds a scanline and makes the picture roll.
 */
#define OVERSCAN_TICKS 34
/** Value that turns on vertical sync. */
#define SIGNAL_ON 0x02
/** Timer flag bit that is set once time has run out. */
#define TIMER_DONE 0x80

/**
 * @brief Waits until the timer has run out.
 */
static void WaitTimer(void) {
    while (!(RIOT.timint & TIMER_DONE)) {
    }
}

void FrameBegin(void) {
    /* Same value twice, so sync starts early in the line. */
    TIA.wsync = SIGNAL_ON;
    TIA.vsync = SIGNAL_ON;
    TIA.wsync = 0;
    TIA.wsync = 0;
    TIA.wsync = 0;
    TIA.vsync = 0;
    RIOT.tim64t = VBLANK_TICKS;
}

void FrameWaitVisible(void) {
    WaitTimer();
    TIA.wsync = 0;
}

void FrameBeginOverscan(void) {
    RIOT.tim64t = OVERSCAN_TICKS;
}

void FrameWaitEnd(void) {
    WaitTimer();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 15 | `#define VBLANK_TICKS 42` | From now on, `VBLANK_TICKS` means `42`. Timer ticks for 36 vertical blank lines (36 * 76 / 64). It needs no memory. |
| 23 | `#define OVERSCAN_TICKS 34` | From now on, `OVERSCAN_TICKS` means `34`. Timer ticks for 30 overscan lines (30 * 76 / 64). It needs no memory. |
| 25 | `#define SIGNAL_ON 0x02` | From now on, `SIGNAL_ON` means `0x02`. Value that turns on vertical sync. It needs no memory. |
| 27 | `#define TIMER_DONE 0x80` | From now on, `TIMER_DONE` means `0x80`. Timer flag bit that is set once time has run out. It needs no memory. |
| 32 | `static void WaitTimer(void) {` | The function `WaitTimer` begins here. Waits until the timer has run out. |
| 33 | `while (!(RIOT.timint & TIMER_DONE)) {` | Repeats the next part while `!(RIOT.timint & TIMER_DONE)` is true, so not 0. `RIOT.timint` has bit 7 on when the time is over. `TIMER_DONE` is `0x80`: Timer flag bit that is set once time has run out. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 34 | `}` | The end of the loop, back to its beginning. |
| 35 | `}` | The end of the function `WaitTimer`. |
| 37 | `void FrameBegin(void) {` | The function `FrameBegin` begins here. Sends vertical sync and starts vertical blank. |
| 39 | `TIA.wsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync. The comment above it says why: Same value twice, so sync starts early in the line. |
| 40 | `TIA.vsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync. |
| 41 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 42 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 43 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 44 | `TIA.vsync = 0;` | Puts `0` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. |
| 45 | `RIOT.tim64t = VBLANK_TICKS;` | Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `42`: Timer ticks for 36 vertical blank lines (36 * 76 / 64). |
| 46 | `}` | The end of the function `FrameBegin`. |
| 48 | `void FrameWaitVisible(void) {` | The function `FrameWaitVisible` begins here. Waits for the last line of vertical blank. |
| 49 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 50 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 51 | `}` | The end of the function `FrameWaitVisible`. |
| 53 | `void FrameBeginOverscan(void) {` | The function `FrameBeginOverscan` begins here. Starts the overscan timer after the picture. |
| 54 | `RIOT.tim64t = OVERSCAN_TICKS;` | Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `34`: Timer ticks for 30 overscan lines (30 * 76 / 64). |
| 55 | `}` | The end of the function `FrameBeginOverscan`. |
| 57 | `void FrameWaitEnd(void) {` | The function `FrameWaitEnd` begins here. Waits for the last line of overscan. |
| 58 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 59 | `}` | The end of the function `FrameWaitEnd`. |

#### File: [`frame.h`](0x0041_shots/frame.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef FRAME_H
#define FRAME_H

/**
 * @brief Sends vertical sync and starts vertical blank.
 *
 * Finishes the current scanline first, so sync always covers
 * three whole lines.
 */
void FrameBegin(void);

/**
 * @brief Waits for the last line of vertical blank.
 */
void FrameWaitVisible(void);

/**
 * @brief Starts the overscan timer after the picture.
 */
void FrameBeginOverscan(void);

/**
 * @brief Waits for the last line of overscan.
 */
void FrameWaitEnd(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef FRAME_H` | Reads the rest of the file only if `FRAME_H` is not known yet. So nothing is read twice. |
| 8 | `#define FRAME_H` | Remembers that this file was read. From now on, `FRAME_H` is known. |
| 16 | `void FrameBegin(void);` | Says that there is a function `FrameBegin`. Its code is in another file. Sends vertical sync and starts vertical blank. |
| 21 | `void FrameWaitVisible(void);` | Says that there is a function `FrameWaitVisible`. Its code is in another file. Waits for the last line of vertical blank. |
| 26 | `void FrameBeginOverscan(void);` | Says that there is a function `FrameBeginOverscan`. Its code is in another file. Starts the overscan timer after the picture. |
| 31 | `void FrameWaitEnd(void);` | Says that there is a function `FrameWaitEnd`. Its code is in another file. Waits for the last line of overscan. |
| 33 | `#endif` | The end of `#ifndef`. |

#### File: [`gate.c`](0x0041_shots/gate.c)

```c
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
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "gate.h"` | Brings in `gate.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "eel.h"` | Brings in `eel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#define GATE_COUNT 3` | From now on, `GATE_COUNT` means `3`. Number of gates. It needs no memory. |
| 18 | `#define GATE_LAIR 2` | From now on, `GATE_LAIR` means `2`. Number of the eel's lair, which no item opens. It needs no memory. |
| 20 | `#define GATE_LEFT 57` | From now on, `GATE_LEFT` means `57`. Farthest left column that still touches a gate. It needs no memory. |
| 22 | `#define GATE_SPAN 38` | From now on, `GATE_SPAN` means `38`. Columns from there to the farthest right one. It needs no memory. |
| 25 | `static unsigned char g_open[GATE_COUNT];` | The table `g_open`: Whether each gate has been opened. It lies in the RAM. Only this file can use it. |
| 28 | `static const unsigned char g_gate_rooms[] = {ROOM_SLUICE,` | The table `g_gate_rooms`: Room of each gate: sluice, tower door, eel's lair. It never changes, so it lies in the ROM. Only this file can use it. This is the number for the sluice: `ROOM_SLUICE` (4). |
| 29 | `ROOM_ROCKS,` | This is the number for the tower door: `ROOM_ROCKS` (0). |
| 30 | `ROOM_GROTTO};` | This is the number for the lair of the eel: `ROOM_GROTTO` (6). |
| 32 | `static const unsigned char g_openers[] = {ITEM_CRANK, ITEM_KEY};` | The table `g_openers`: Item that opens each gate. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the sluice: `ITEM_CRANK` (0), the tower door: `ITEM_KEY` (3). |
| 34 | `static const unsigned char g_touch_rows[] = {48, 8};` | The table `g_touch_rows`: Keeper's row while touching each gate. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the sluice: `48`, the tower door: `8`. |
| 36 | `static const unsigned char g_shut_firsts[] = {` | The table `g_shut_firsts`: First wall entry of each room with its gate shut. It never changes, so it lies in the ROM. Only this file can use it. |
| 37 | `FIRST_SLUICE_SHUT,` | This is the number for the sluice: `FIRST_SLUICE_SHUT` (108). |
| 38 | `FIRST_ROCKS_SHUT,` | This is the number for the tower door: `FIRST_ROCKS_SHUT` (96). |
| 39 | `FIRST_GROTTO_SHUT};` | This is the number for the lair of the eel: `FIRST_GROTTO_SHUT` (120). |
| 47 | `static unsigned char IsOpenerAtGate(unsigned char i) {` | The function `IsOpenerAtGate` begins here. Checks if a gate opens now. It gets the number `i`: Gate in the current room. It gives back: 1 if the keeper touches it with its item, or if it is the lair and the eel is dead. Else 0. |
| 48 | `unsigned char gap = g_keeper_x - GATE_LEFT;` | Makes a small variable `gap` for this function only, and puts `g_keeper_x - GATE_LEFT` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `GATE_LEFT` is `57`: Farthest left column that still touches a gate. |
| 49 | `if (i == GATE_LAIR)` | Is `i == GATE_LAIR` true? Then the next part runs. `GATE_LAIR` is `2`: Number of the eel's lair, which no item opens. `==` asks if both sides are the same. |
| 50 | `return !g_eel_health;` | Leaves the function and gives back `!g_eel_health`. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 51 | `return g_item_held == g_openers[i] &&` | Leaves the function and gives back `g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_openers`: Item that opens each gate. `g_keeper_y`: Top row, 1 to 88. `g_touch_rows`: Keeper's row while touching each gate. `GATE_SPAN` is `38`: Columns from there to the farthest right one. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. `<=` means: smaller, or the same. |
| 52 | `g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN;` | The question goes on. `&&` means “and”: this part must be true as well. `g_keeper_y`: Top row, 1 to 88. `g_touch_rows`: Keeper's row while touching each gate. `GATE_SPAN` is `38`: Columns from there to the farthest right one. |
| 53 | `}` | The end of the function `IsOpenerAtGate`. |
| 55 | `void GateInit(void) {` | The function `GateInit` begins here. Shuts the sluice, the tower door and the lair. |
| 56 | `g_open[0] = 0;` | Puts `0` into `g_open[0]`. `g_open`: Whether each gate has been opened. |
| 57 | `g_open[1] = 0;` | Puts `0` into `g_open[1]`. `g_open`: Whether each gate has been opened. |
| 58 | `g_open[GATE_LAIR] = 0;` | Puts `0` into `g_open[GATE_LAIR]`. `g_open`: Whether each gate has been opened. `GATE_LAIR` is `2`: Number of the eel's lair, which no item opens. |
| 59 | `}` | The end of the function `GateInit`. |
| 61 | `void GateUpdate(void) {` | The function `GateUpdate` begins here. Opens a gate when the keeper has earned it. |
| 62 | `unsigned char i;` | Makes a small variable `i` for this function only. |
| 63 | `for (i = 0; i < GATE_COUNT; ++i) {` | A loop. It begins with `i = 0`. It goes on while `i < GATE_COUNT` is true, and does `++i` after each round. `GATE_COUNT` is `3`: Number of gates. |
| 64 | `if (g_open[i] \|\| g_room != g_gate_rooms[i])` | Is `g_open[i] \|\| g_room != g_gate_rooms[i]` true? Then the next part runs. `g_open`: Whether each gate has been opened. `g_room`: Number of the current room, such as ROOM_ROCKS. `g_gate_rooms`: Room of each gate: sluice, tower door, eel's lair. `\|\|` means “or”: it is enough if one side is true. `!=` asks if both sides are different. |
| 65 | `continue;` | Skips the rest of this round and goes on with the next one. |
| 66 | `if (IsOpenerAtGate(i)) {` | Is `IsOpenerAtGate(i)` true? Then the next part runs. `IsOpenerAtGate`: Checks if a gate opens now. |
| 67 | `g_open[i] = 1;` | Puts `1` into `g_open[i]`. `g_open`: Whether each gate has been opened. |
| 69 | `if (i != GATE_LAIR)` | Is `i != GATE_LAIR` true? Then the next part runs. `GATE_LAIR` is `2`: Number of the eel's lair, which no item opens. `!=` asks if both sides are different. The comment above it says why: The lair opens to the sound of the eel dying. |
| 70 | `SoundPlay(SOUND_GATE);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_GATE`. After that, the program goes on here. `SOUND_GATE` is `7`: Gate opening. |
| 71 | `}` | The end of this part. |
| 73 | `g_room_first = g_open[i] ? g_room_firsts[g_room]` | Puts `g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_open`: Whether each gate has been opened. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `g_shut_firsts`: First wall entry of each room with its gate shut. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. The comment above it says why: RoomEnter picks the open walls, so swap them here. |
| 74 | `: g_shut_firsts[i];` | This belongs to the line above. If the answer is no, this is taken. `g_shut_firsts`: First wall entry of each room with its gate shut. |
| 75 | `}` | The end of the loop, back to its beginning. |
| 76 | `}` | The end of the function `GateUpdate`. |

#### File: [`gate.h`](0x0041_shots/gate.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef GATE_H
#define GATE_H

/**
 * @brief Shuts the sluice, the tower door and the lair.
 */
void GateInit(void);

/**
 * @brief Opens a gate when the keeper has earned it.
 *
 * The crank opens the sluice gate and the key the tower door.
 * The way from the eel's lair to the Wreck opens once the eel
 * is dead. Call while the screen is blank, after everything
 * that can change the room.
 */
void GateUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef GATE_H` | Reads the rest of the file only if `GATE_H` is not known yet. So nothing is read twice. |
| 8 | `#define GATE_H` | Remembers that this file was read. From now on, `GATE_H` is known. |
| 13 | `void GateInit(void);` | Says that there is a function `GateInit`. Its code is in another file. Shuts the sluice, the tower door and the lair. |
| 23 | `void GateUpdate(void);` | Says that there is a function `GateUpdate`. Its code is in another file. Opens a gate when the keeper has earned it. |
| 25 | `#endif` | The end of `#ifndef`. |

#### File: [`item.h`](0x0041_shots/item.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ITEM_H
#define ITEM_H

/** Number of the crank, which opens the sluice gate. */
#define ITEM_CRANK 0
/** Number of the foghorn, which hurts the eel. */
#define ITEM_HORN 1
/** Number of the lens, which belongs in the tower. */
#define ITEM_LENS 2
/** Number of the key, which opens the tower door. */
#define ITEM_KEY 3
/** Number of items. */
#define ITEM_COUNT 4
/** Stands for no item. */
#define ITEM_NONE ITEM_COUNT

/** Item the keeper carries, or ITEM_NONE. */
extern unsigned char g_item_held;
/** Room of each item. The held one is in the current room. */
extern unsigned char g_item_rooms[];
/** Left edge of the item on screen, 0 to 152. */
extern unsigned char g_item_shown_x;
/** Top row of the item on screen, or past the last row. */
extern unsigned char g_item_shown_y;
/** First picture row of the item on screen. */
extern unsigned char g_item_shown_art;
/** Color of the item sprite in the floor of the room. */
extern unsigned char g_item_floor_color;
/** Pictures of items and enemies, eight rows each. */
extern const unsigned char g_item_art[];

/**
 * @brief Puts every item at its start position.
 */
void ItemInit(void);

/**
 * @brief Picks up, carries, drops and shows items.
 *
 * Call during vertical blank, after the keeper has moved.
 */
void ItemUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ITEM_H` | Reads the rest of the file only if `ITEM_H` is not known yet. So nothing is read twice. |
| 8 | `#define ITEM_H` | Remembers that this file was read. From now on, `ITEM_H` is known. |
| 11 | `#define ITEM_CRANK 0` | From now on, `ITEM_CRANK` means `0`. Number of the crank, which opens the sluice gate. It needs no memory. |
| 13 | `#define ITEM_HORN 1` | From now on, `ITEM_HORN` means `1`. Number of the foghorn, which hurts the eel. It needs no memory. |
| 15 | `#define ITEM_LENS 2` | From now on, `ITEM_LENS` means `2`. Number of the lens, which belongs in the tower. It needs no memory. |
| 17 | `#define ITEM_KEY 3` | From now on, `ITEM_KEY` means `3`. Number of the key, which opens the tower door. It needs no memory. |
| 19 | `#define ITEM_COUNT 4` | From now on, `ITEM_COUNT` means `4`. Number of items. It needs no memory. |
| 21 | `#define ITEM_NONE ITEM_COUNT` | From now on, `ITEM_NONE` means `ITEM_COUNT`. Stands for no item. It needs no memory. |
| 24 | `extern unsigned char g_item_held;` | The variable `g_item_held`: Item the keeper carries, or ITEM_NONE. It is made in another file. This line only says that it exists. |
| 26 | `extern unsigned char g_item_rooms[];` | The table `g_item_rooms`: Room of each item. It is made in another file. This line only says that it exists. |
| 28 | `extern unsigned char g_item_shown_x;` | The variable `g_item_shown_x`: Left edge of the item on screen, 0 to 152. It is made in another file. This line only says that it exists. |
| 30 | `extern unsigned char g_item_shown_y;` | The variable `g_item_shown_y`: Top row of the item on screen, or past the last row. It is made in another file. This line only says that it exists. |
| 32 | `extern unsigned char g_item_shown_art;` | The variable `g_item_shown_art`: First picture row of the item on screen. It is made in another file. This line only says that it exists. |
| 34 | `extern unsigned char g_item_floor_color;` | The variable `g_item_floor_color`: Color of the item sprite in the floor of the room. It is made in another file. This line only says that it exists. |
| 36 | `extern const unsigned char g_item_art[];` | The table `g_item_art`: Pictures of items and enemies, eight rows each. It is made in another file. This line only says that it exists. |
| 41 | `void ItemInit(void);` | Says that there is a function `ItemInit`. Its code is in another file. Puts every item at its start position. |
| 48 | `void ItemUpdate(void);` | Says that there is a function `ItemUpdate`. Its code is in another file. Picks up, carries, drops and shows items. |
| 50 | `#endif` | The end of `#ifndef`. |

#### File: [`keeper.c`](0x0041_shots/keeper.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "keeper.h"
#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Joystick up bit, 0 while pressed. */
#define JOY_UP 0x10
/** Joystick down bit, 0 while pressed. */
#define JOY_DOWN 0x20
/** Joystick left bit, 0 while pressed. */
#define JOY_LEFT 0x40
/** Joystick right bit, 0 while pressed. */
#define JOY_RIGHT 0x80
/** Sprite mirror bit, which makes the keeper face left. */
#define FACE_LEFT 0x08
/** Normal width, and a shot four pixels wide. */
#define SIZE_KEEPER 0x20
/** Raincoat color, yellow. */
#define COLOR_COAT 0x1E
/** Farthest left column. */
#define LEFT_EDGE 0
/** Farthest right column. */
#define RIGHT_EDGE 152
/** Highest row. The kernel cannot start on row 0. */
#define TOP_EDGE 1
/** Lowest row. */
#define BOTTOM_EDGE 88
/** Start column in pixels. */
#define START_X 76
/** Start row. */
#define START_Y 68

/** Left edge in pixels. */
unsigned char g_keeper_x;
/** Top row. */
unsigned char g_keeper_y;
/** 1 if the keeper faces left, else 0. */
unsigned char g_keeper_faces_left;

/** Keeper in a rain hat, holding a lantern. */
const unsigned char g_keeper_art[KEEPER_HEIGHT] =
    {0x18, 0x3C, 0x18, 0x7E, 0x5B, 0x1B, 0x24, 0x66};

/**
 * @brief Checks a pixel column next to the keeper.
 * @param x Pixel column to check.
 * @return 1 if the keeper can enter it, else 0.
 */
static unsigned char IsColumnFree(unsigned char x) {
    g_room_probe_x = x;
    g_room_probe_y = g_keeper_y;
    if (RoomIsWall())
        return 0;
    g_room_probe_y += KEEPER_HEIGHT - 1;
    return !RoomIsWall();
}

/**
 * @brief Checks a row above or below the keeper.
 * @param y Row to check.
 * @return 1 if the keeper can enter it, else 0.
 */
static unsigned char IsRowFree(unsigned char y) {
    g_room_probe_y = y;
    g_room_probe_x = g_keeper_x;
    if (RoomIsWall())
        return 0;
    g_room_probe_x += KEEPER_WIDTH - 1;
    return !RoomIsWall();
}

/**
 * @brief Walks left or right, also into the next room.
 */
static void WalkSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT)) {
        TIA.refp0 = FACE_LEFT;
        g_keeper_faces_left = 1;
        if (g_keeper_x == LEFT_EDGE) {
            RoomEnter(g_room_left[g_room]);
            g_keeper_x = RIGHT_EDGE;
        } else if (IsColumnFree(g_keeper_x - 1)) {
            --g_keeper_x;
        }
    } else if (!(RIOT.swcha & JOY_RIGHT)) {
        TIA.refp0 = 0;
        g_keeper_faces_left = 0;
        if (g_keeper_x == RIGHT_EDGE) {
            RoomEnter(g_room_right[g_room]);
            g_keeper_x = LEFT_EDGE;
        } else if (IsColumnFree(g_keeper_x + KEEPER_WIDTH)) {
            ++g_keeper_x;
        }
    }
}

/**
 * @brief Walks up or down, also into the next room.
 */
static void WalkUpDown(void) {
    if (!(RIOT.swcha & JOY_UP)) {
        if (g_keeper_y == TOP_EDGE) {
            RoomEnter(g_room_up[g_room]);
            g_keeper_y = BOTTOM_EDGE;
        } else if (IsRowFree(g_keeper_y - 1)) {
            --g_keeper_y;
        }
    } else if (!(RIOT.swcha & JOY_DOWN)) {
        if (g_keeper_y == BOTTOM_EDGE) {
            RoomEnter(g_room_down[g_room]);
            g_keeper_y = TOP_EDGE;
        } else if (IsRowFree(g_keeper_y + KEEPER_HEIGHT)) {
            ++g_keeper_y;
        }
    }
}

void KeeperInit(void) {
    g_keeper_x = START_X;
    g_keeper_y = START_Y;
    TIA.colup0 = COLOR_COAT;
    TIA.nusiz0 = SIZE_KEEPER;
}

void KeeperUpdate(void) {
    /* One axis at a time, so the keeper slides along walls. */
    WalkSideways();
    WalkUpDown();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 13 | `#define JOY_UP 0x10` | From now on, `JOY_UP` means `0x10`. Joystick up bit, 0 while pressed. It needs no memory. |
| 15 | `#define JOY_DOWN 0x20` | From now on, `JOY_DOWN` means `0x20`. Joystick down bit, 0 while pressed. It needs no memory. |
| 17 | `#define JOY_LEFT 0x40` | From now on, `JOY_LEFT` means `0x40`. Joystick left bit, 0 while pressed. It needs no memory. |
| 19 | `#define JOY_RIGHT 0x80` | From now on, `JOY_RIGHT` means `0x80`. Joystick right bit, 0 while pressed. It needs no memory. |
| 21 | `#define FACE_LEFT 0x08` | From now on, `FACE_LEFT` means `0x08`. Sprite mirror bit, which makes the keeper face left. It needs no memory. |
| 23 | `#define SIZE_KEEPER 0x20` | From now on, `SIZE_KEEPER` means `0x20`. Normal width, and a shot four pixels wide. It needs no memory. |
| 25 | `#define COLOR_COAT 0x1E` | From now on, `COLOR_COAT` means `0x1E`. Raincoat color, yellow. It needs no memory. |
| 27 | `#define LEFT_EDGE 0` | From now on, `LEFT_EDGE` means `0`. Farthest left column. It needs no memory. |
| 29 | `#define RIGHT_EDGE 152` | From now on, `RIGHT_EDGE` means `152`. Farthest right column. It needs no memory. |
| 31 | `#define TOP_EDGE 1` | From now on, `TOP_EDGE` means `1`. Highest row. It needs no memory. |
| 33 | `#define BOTTOM_EDGE 88` | From now on, `BOTTOM_EDGE` means `88`. Lowest row. It needs no memory. |
| 35 | `#define START_X 76` | From now on, `START_X` means `76`. Start column in pixels. It needs no memory. |
| 37 | `#define START_Y 68` | From now on, `START_Y` means `68`. Start row. It needs no memory. |
| 40 | `unsigned char g_keeper_x;` | The variable `g_keeper_x`: Left edge in pixels. It lies in the RAM. |
| 42 | `unsigned char g_keeper_y;` | The variable `g_keeper_y`: Top row. It lies in the RAM. |
| 44 | `unsigned char g_keeper_faces_left;` | The variable `g_keeper_faces_left`: 1 if the keeper faces left, else 0. It lies in the RAM. |
| 47 | `const unsigned char g_keeper_art[KEEPER_HEIGHT] =` | The table `g_keeper_art`: Keeper in a rain hat, holding a lantern. It never changes, so it lies in the ROM. |
| 48 | `{0x18, 0x3C, 0x18, 0x7E, 0x5B, 0x1B, 0x24, 0x66};` | This line has rows 0 to 7 of the keeper. As a picture: `...##...`, `..####..`, `...##...`, `.######.`, `.#.##.##`, `...##.##`, `..#..#..`, `.##..##.`. |
| 55 | `static unsigned char IsColumnFree(unsigned char x) {` | The function `IsColumnFree` begins here. Checks a pixel column next to the keeper. It gets the number `x`: Pixel column to check. It gives back: 1 if the keeper can enter it, else 0. |
| 56 | `g_room_probe_x = x;` | Puts `x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. |
| 57 | `g_room_probe_y = g_keeper_y;` | Puts `g_keeper_y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_keeper_y`: Top row. |
| 58 | `if (RoomIsWall())` | Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position. |
| 59 | `return 0;` | Leaves the function and gives back `0`. |
| 60 | `g_room_probe_y += KEEPER_HEIGHT - 1;` | Adds `KEEPER_HEIGHT - 1` to `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s. |
| 61 | `return !RoomIsWall();` | Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 62 | `}` | The end of the function `IsColumnFree`. |
| 69 | `static unsigned char IsRowFree(unsigned char y) {` | The function `IsRowFree` begins here. Checks a row above or below the keeper. It gets the number `y`: Row to check. It gives back: 1 if the keeper can enter it, else 0. |
| 70 | `g_room_probe_y = y;` | Puts `y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. |
| 71 | `g_room_probe_x = g_keeper_x;` | Puts `g_keeper_x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_keeper_x`: Left edge in pixels. |
| 72 | `if (RoomIsWall())` | Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position. |
| 73 | `return 0;` | Leaves the function and gives back `0`. |
| 74 | `g_room_probe_x += KEEPER_WIDTH - 1;` | Adds `KEEPER_WIDTH - 1` to `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `KEEPER_WIDTH` is `8`: Keeper width in pixels. |
| 75 | `return !RoomIsWall();` | Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 76 | `}` | The end of the function `IsRowFree`. |
| 81 | `static void WalkSideways(void) {` | The function `WalkSideways` begins here. Walks left or right, also into the next room. |
| 82 | `if (!(RIOT.swcha & JOY_LEFT)) {` | Is `!(RIOT.swcha & JOY_LEFT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 83 | `TIA.refp0 = FACE_LEFT;` | Puts `FACE_LEFT` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the keeper face left. |
| 84 | `g_keeper_faces_left = 1;` | Puts `1` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0. |
| 85 | `if (g_keeper_x == LEFT_EDGE) {` | Is `g_keeper_x == LEFT_EDGE` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column. `==` asks if both sides are the same. |
| 86 | `RoomEnter(g_room_left[g_room]);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_left[g_room]`. After that, the program goes on here. `g_room_left`: Room to the left of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 87 | `g_keeper_x = RIGHT_EDGE;` | Puts `RIGHT_EDGE` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column. |
| 88 | `} else if (IsColumnFree(g_keeper_x - 1)) {` | If not, one more question: is `IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. |
| 89 | `--g_keeper_x;` | Takes 1 away from `g_keeper_x`. `g_keeper_x`: Left edge in pixels. |
| 90 | `}` | The end of this part. |
| 91 | `} else if (!(RIOT.swcha & JOY_RIGHT)) {` | If not, one more question: is `!(RIOT.swcha & JOY_RIGHT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 92 | `TIA.refp0 = 0;` | Puts `0` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite. |
| 93 | `g_keeper_faces_left = 0;` | Puts `0` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0. |
| 94 | `if (g_keeper_x == RIGHT_EDGE) {` | Is `g_keeper_x == RIGHT_EDGE` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column. `==` asks if both sides are the same. |
| 95 | `RoomEnter(g_room_right[g_room]);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_right[g_room]`. After that, the program goes on here. `g_room_right`: Room to the right of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 96 | `g_keeper_x = LEFT_EDGE;` | Puts `LEFT_EDGE` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column. |
| 97 | `} else if (IsColumnFree(g_keeper_x + KEEPER_WIDTH)) {` | If not, one more question: is `IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. `KEEPER_WIDTH` is `8`: Keeper width in pixels. |
| 98 | `++g_keeper_x;` | Adds 1 to `g_keeper_x`. `g_keeper_x`: Left edge in pixels. |
| 99 | `}` | The end of this part. |
| 100 | `}` | The end of this part. |
| 101 | `}` | The end of the function `WalkSideways`. |
| 106 | `static void WalkUpDown(void) {` | The function `WalkUpDown` begins here. Walks up or down, also into the next room. |
| 107 | `if (!(RIOT.swcha & JOY_UP)) {` | Is `!(RIOT.swcha & JOY_UP)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 108 | `if (g_keeper_y == TOP_EDGE) {` | Is `g_keeper_y == TOP_EDGE` true? Then the next part runs. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row. `==` asks if both sides are the same. |
| 109 | `RoomEnter(g_room_up[g_room]);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_up[g_room]`. After that, the program goes on here. `g_room_up`: Room above each room. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 110 | `g_keeper_y = BOTTOM_EDGE;` | Puts `BOTTOM_EDGE` into `g_keeper_y`. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row. |
| 111 | `} else if (IsRowFree(g_keeper_y - 1)) {` | If not, one more question: is `IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row. |
| 112 | `--g_keeper_y;` | Takes 1 away from `g_keeper_y`. `g_keeper_y`: Top row. |
| 113 | `}` | The end of this part. |
| 114 | `} else if (!(RIOT.swcha & JOY_DOWN)) {` | If not, one more question: is `!(RIOT.swcha & JOY_DOWN)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 115 | `if (g_keeper_y == BOTTOM_EDGE) {` | Is `g_keeper_y == BOTTOM_EDGE` true? Then the next part runs. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row. `==` asks if both sides are the same. |
| 116 | `RoomEnter(g_room_down[g_room]);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_down[g_room]`. After that, the program goes on here. `g_room_down`: Room below each room. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 117 | `g_keeper_y = TOP_EDGE;` | Puts `TOP_EDGE` into `g_keeper_y`. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row. |
| 118 | `} else if (IsRowFree(g_keeper_y + KEEPER_HEIGHT)) {` | If not, one more question: is `IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s. |
| 119 | `++g_keeper_y;` | Adds 1 to `g_keeper_y`. `g_keeper_y`: Top row. |
| 120 | `}` | The end of this part. |
| 121 | `}` | The end of this part. |
| 122 | `}` | The end of the function `WalkUpDown`. |
| 124 | `void KeeperInit(void) {` | The function `KeeperInit` begins here. Puts the keeper at the start position. |
| 125 | `g_keeper_x = START_X;` | Puts `START_X` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `START_X` is `76`: Start column in pixels. |
| 126 | `g_keeper_y = START_Y;` | Puts `START_Y` into `g_keeper_y`. `g_keeper_y`: Top row. `START_Y` is `68`: Start row. |
| 127 | `TIA.colup0 = COLOR_COAT;` | Puts `COLOR_COAT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_COAT` is `0x1E`: Raincoat color, yellow. |
| 128 | `TIA.nusiz0 = SIZE_KEEPER;` | Puts `SIZE_KEEPER` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_KEEPER` is `0x20`: Normal width, and a shot four pixels wide. |
| 129 | `}` | The end of the function `KeeperInit`. |
| 131 | `void KeeperUpdate(void) {` | The function `KeeperUpdate` begins here. Walks with the joystick and stops at walls. |
| 133 | `WalkSideways();` | Calls the function `WalkSideways`: Walks left or right, also into the next room. After that, the program goes on here. The comment above it says why: One axis at a time, so the keeper slides along walls. |
| 134 | `WalkUpDown();` | Calls the function `WalkUpDown`: Walks up or down, also into the next room. After that, the program goes on here. |
| 135 | `}` | The end of the function `KeeperUpdate`. |

#### File: [`keeper.h`](0x0041_shots/keeper.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KEEPER_H
#define KEEPER_H

/** Keeper width in pixels. */
#define KEEPER_WIDTH 8
/** Keeper height in rows, SPRITE_HEIGHT in kernel.s. */
#define KEEPER_HEIGHT 8

/** Left edge in pixels, 0 to 152. */
extern unsigned char g_keeper_x;
/** Top row, 1 to 88. The kernel cannot start on row 0. */
extern unsigned char g_keeper_y;
/** 1 if the keeper faces left, else 0. */
extern unsigned char g_keeper_faces_left;
/** Keeper picture, top row first. */
extern const unsigned char g_keeper_art[];

/**
 * @brief Puts the keeper at the start position.
 */
void KeeperInit(void);

/**
 * @brief Walks with the joystick and stops at walls.
 *
 * Walking off an edge leads to the next room. Call while the
 * screen is blank.
 */
void KeeperUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef KEEPER_H` | Reads the rest of the file only if `KEEPER_H` is not known yet. So nothing is read twice. |
| 8 | `#define KEEPER_H` | Remembers that this file was read. From now on, `KEEPER_H` is known. |
| 11 | `#define KEEPER_WIDTH 8` | From now on, `KEEPER_WIDTH` means `8`. Keeper width in pixels. It needs no memory. |
| 13 | `#define KEEPER_HEIGHT 8` | From now on, `KEEPER_HEIGHT` means `8`. Keeper height in rows, SPRITE_HEIGHT in kernel.s. It needs no memory. |
| 16 | `extern unsigned char g_keeper_x;` | The variable `g_keeper_x`: Left edge in pixels, 0 to 152. It is made in another file. This line only says that it exists. |
| 18 | `extern unsigned char g_keeper_y;` | The variable `g_keeper_y`: Top row, 1 to 88. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_keeper_faces_left;` | The variable `g_keeper_faces_left`: 1 if the keeper faces left, else 0. It is made in another file. This line only says that it exists. |
| 22 | `extern const unsigned char g_keeper_art[];` | The table `g_keeper_art`: Keeper picture, top row first. It is made in another file. This line only says that it exists. |
| 27 | `void KeeperInit(void);` | Says that there is a function `KeeperInit`. Its code is in another file. Puts the keeper at the start position. |
| 35 | `void KeeperUpdate(void);` | Says that there is a function `KeeperUpdate`. Its code is in another file. Walks with the joystick and stops at walls. |
| 37 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.h`](0x0041_shots/kernel.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows on the screen. Each row is two scanlines. */
#define KERNEL_ROWS 96

/**
 * @brief Moves the sprites, shots and side wall into place.
 *
 * Takes about ten scanlines. Call during vertical blank.
 */
void KernelPlaceSprites(void);

/**
 * @brief Draws the room, sprites, shots and carried item.
 *
 * Call during the last vertical blank line. It turns the screen
 * on for the picture and off again after it. Returns with the
 * beam at the start of the first overscan line.
 */
void KernelDraw(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef KERNEL_H` | Reads the rest of the file only if `KERNEL_H` is not known yet. So nothing is read twice. |
| 8 | `#define KERNEL_H` | Remembers that this file was read. From now on, `KERNEL_H` is known. |
| 11 | `#define KERNEL_ROWS 96` | From now on, `KERNEL_ROWS` means `96`. Rows on the screen. It needs no memory. |
| 18 | `void KernelPlaceSprites(void);` | Says that there is a function `KernelPlaceSprites`. Its code is in another file. Moves the sprites, shots and side wall into place. |
| 27 | `void KernelDraw(void);` | Says that there is a function `KernelDraw`. Its code is in another file. Draws the room, sprites, shots and carried item. |
| 29 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.s`](0x0041_shots/kernel.s)

```nasm
;
; FILE: kernel.s
;
; DESCRIPTION:
; Lampkeeper Kernel Functions. Draws the picture scanline by scanline while
; the beam moves. A scanline is 76 cycles long. Comments give the cycle at
; which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_keeper_x                                         ; keeper left edge
  .import   _g_keeper_y                                         ; keeper top row
  .import   _g_keeper_art                                       ; keeper picture
  .import   _g_item_shown_x                                     ; shown item left edge
  .import   _g_item_shown_y                                     ; shown item top row
  .import   _g_item_shown_art                                   ; first picture row of the item
  .import   _g_item_art                                         ; item pictures
  .import   _g_item_held                                        ; carried item
  .import   _g_item_floor_color                                 ; item color in the floor
  .import   _g_shot_xs                                          ; columns of both shots
  .import   _g_shot_ys                                          ; top rows of both shots
  .import   _g_room                                             ; current room
  .import   _g_room_blocks                                      ; column of the side wall in each room
  .import   _g_room_first                                       ; first wall table entry
  .import   _g_room_pf0                                         ; walls, columns 0 to 3
  .import   _g_room_pf1                                         ; walls, columns 4 to 11
  .import   _g_room_pf2                                         ; walls, columns 12 to 19
  .export   _KernelPlaceSprites                                 ; places all objects
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 96                              ; rows on the screen, as in kernel.h
ROOM_ROWS                     = 88                              ; rows above the floor, the last band
SIZE_ITEM                     = $20                             ; normal width, as in item.c
SPRITE_HEIGHT                 = 8                               ; sprite height in rows, as in keeper.h
BLANK_ON                      = 2                               ; value that blanks the screen
SHOT_ON                       = 2                               ; value that shows a shot

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
KERNEL_BAND:
  .res      1                                                   ; keeps the band while Y counts in a picture
KERNEL_SPIT:
  .res      1                                                   ; keeps the spit until the next scanline

;
; Initialize the CODE segment. The CODE segment holds the functions in the
; ROM.
;
  .segment  "CODE"                                              ; functions

;
; @brief   Moves the sprites, shots and side wall into place.
;
; @param   None
; @retval  None
;
_KernelPlaceSprites:
  ldy       _g_room                                             ; load current room
  lda       _g_room_blocks,y                                    ; load side wall column
  ldx       #4                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_shot_xs+1                                        ; load column of the spit
  ldx       #3                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_shot_xs                                          ; load column of the blast
  ldx       #2                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_item_shown_x                                     ; load shown item left edge
  ldx       #1                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       _g_keeper_x                                         ; load keeper left edge
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  rts                                                           ; return to caller

;
; @brief   Sets the rough column and fine move of one object.
;
; @details A sprite appears where the beam is when RESP0 is written. Each turn
;          of the loop is 5 cycles, or 15 pixels. What is left over becomes a
;          fine move of -8 to +7 pixels.
;
; @param   a  left edge in pixels, 0 to 152
; @param   x  0 keeper, 1 item, 2 blast, 3 spit, 4 side wall
; @retval  None
;
PlaceSprite:
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_BAND                                         ; use up 3 cycles (cycle 3)
  sec                                                           ; set carry for the subtract (cycle 5)
PlaceSprite_Divide:
  sbc       #15                                                 ; subtract 15 pixels
  bcs       PlaceSprite_Divide                                  ; branch until below 0
  .assert   >PlaceSprite_Divide = >*, lderror, "crosses a page" ; stop if the loop crosses a page
  eor       #7                                                  ; turn the rest into a fine move
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  sta       RESP0,x                                             ; set rough position to the beam
  sta       HMP0,x                                              ; store fine move
  rts                                                           ; return to caller

;
; @brief   Draws the room, both sprites and both shots.
;
; @details Each row is two scanlines. The first changes the picture, all of it
;          left of the beam, and works out the shots. The second shows the
;          shots and works out the sprites. A holds the keeper picture from
;          one row to the next. The item picture waits inside GRP1, because
;          VDELP1 delays it until GRP0 is written.
;
;          The last band is the floor. Its walls never change, so there is
;          time to show the carried item in it.
;
;          The screen is also blanked here, because C cannot do it on the
;          exact line.
;
; @param   None
; @retval  None
;
_KernelDraw:
  ldy       _g_room_first                                       ; load first wall table entry
  ldx       #0                                                  ; load first row
  txa                                                           ; clear picture of the first sprite
KernelDraw_Row:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store 0, it only counts on row 0 (cycle 8)
  lda       _g_room_pf0,y                                       ; load wall columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 15, before 22)
  lda       _g_room_pf1,y                                       ; load wall columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 22, before 28)
  lda       _g_room_pf2,y                                       ; load wall columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 29, before 38)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  and       #7                                                  ; test for a new band, every 8 rows
  bne       KernelDraw_Same_Band                                ; branch if in the same band
  iny                                                           ; increment wall table entry
KernelDraw_Same_Band:
  sty       KERNEL_BAND                                         ; keep wall table entry (cycle 42)
  lda       #0                                                  ; load shot off value
  cpx       _g_shot_ys+1                                        ; compare with row of the spit
  bne       KernelDraw_Keep_Spit                                ; branch if in another row
  lda       #SHOT_ON                                            ; load shot on value
KernelDraw_Keep_Spit:
  sta       KERNEL_SPIT                                         ; keep spit for the next scanline
  lda       #0                                                  ; load shot off value
  cpx       _g_shot_ys                                          ; compare with row of the blast
  bne       KernelDraw_Second_Line                              ; branch if in another row
  lda       #SHOT_ON                                            ; load shot on value
KernelDraw_Second_Line:
  sta       WSYNC                                               ; wait for next line (cycle 65, before 73)
  sta       ENAM0                                               ; store first shot (cycle 3)
  lda       KERNEL_SPIT                                         ; load spit
  sta       ENAM1                                               ; store second shot (cycle 9)
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_item_shown_y                                     ; subtract top row of the item
  cmp       #SPRITE_HEIGHT                                      ; compare with sprite height
  bcs       KernelDraw_No_Item                                  ; branch if above or below
  ora       _g_item_shown_art                                   ; add first picture row
  tay                                                           ; move picture row into index
  lda       _g_item_art,y                                       ; load picture row
KernelDraw_Show_Item:
  sta       GRP1                                                ; store second sprite (cycle 34)
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_keeper_y                                         ; subtract top row of the keeper
  cmp       #SPRITE_HEIGHT                                      ; compare with sprite height
  bcs       KernelDraw_No_Keeper                                ; branch if above or below
  tay                                                           ; move picture row into index
  lda       _g_keeper_art,y                                     ; load picture row
KernelDraw_Keep_Keeper:
  ldy       KERNEL_BAND                                         ; load wall table entry (cycle 55)
  cpx       #ROOM_ROWS                                          ; compare with first row of the floor
  bne       KernelDraw_Row                                      ; branch if not the last row (cycle 60)
  beq       KernelDraw_Floor                                    ; branch always (cycle 62, before 73)
KernelDraw_No_Item:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Show_Item                                ; branch always
KernelDraw_No_Keeper:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Keep_Keeper                              ; branch always
KernelDraw_Floor:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  lda       _g_room_pf0,y                                       ; load wall columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 10, before 22)
  lda       _g_room_pf1,y                                       ; load wall columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 17, before 28)
  lda       _g_room_pf2,y                                       ; load wall columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 24, before 38)
  sta       RESP1                                               ; place item, the floor is solid (cycle 27)
  lda       #0                                                  ; load mirror off value
  sta       REFP1                                               ; store mirror of the second sprite
  lda       #SIZE_ITEM                                          ; load normal width
  sta       NUSIZ1                                              ; store size of the second sprite
  lda       _g_item_floor_color                                 ; load item color in the floor
  sta       COLUP1                                              ; store color of the second sprite
  lda       _g_item_held                                        ; load carried item
  asl       a                                                   ; multiply by 2
  asl       a                                                   ; multiply by 2
  asl       a                                                   ; multiply by 2
  sta       KERNEL_BAND                                         ; keep picture row, not the band any more
  sta       WSYNC                                               ; wait for next line (cycle 59, before 73)
KernelDraw_Floor_Row:
  inx                                                           ; increment row
  inc       KERNEL_BAND                                         ; increment picture row
  ldy       KERNEL_BAND                                         ; load picture row
  lda       _g_item_art,y                                       ; load picture row
  sta       GRP1                                                ; store second sprite
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_keeper_y                                         ; subtract top row of the keeper
  cmp       #SPRITE_HEIGHT                                      ; compare with sprite height
  bcs       KernelDraw_Floor_Empty                              ; branch if above or below
  tay                                                           ; move picture row into index
  lda       _g_keeper_art,y                                     ; load picture row
KernelDraw_Floor_Show:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show both sprites (cycle 3)
  sta       WSYNC                                               ; wait for next scanline
  cpx       #KERNEL_ROWS-1                                      ; compare with last row
  bne       KernelDraw_Floor_Row                                ; branch if not the last row
  beq       KernelDraw_Done                                     ; branch always
KernelDraw_Floor_Empty:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Floor_Show                               ; branch always
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load empty picture
  sta       GRP1                                                ; store second sprite
  sta       GRP0                                                ; store first sprite
  sta       PF0                                                 ; store walls
  sta       PF1                                                 ; store walls
  sta       PF2                                                 ; store walls
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import _g_keeper_x` | Uses names that are made in other files: `g_keeper_x`. The compiler puts `_` in front of every name of C. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 17 | `.import _g_keeper_y` | Uses names that are made in other files: `g_keeper_y`. The compiler puts `_` in front of every name of C. `g_keeper_y`: Top row, 1 to 88. |
| 18 | `.import _g_keeper_art` | Uses names that are made in other files: `g_keeper_art`. The compiler puts `_` in front of every name of C. `g_keeper_art`: Keeper picture, top row first. |
| 19 | `.import _g_item_shown_x` | Uses names that are made in other files: `g_item_shown_x`. The compiler puts `_` in front of every name of C. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. |
| 20 | `.import _g_item_shown_y` | Uses names that are made in other files: `g_item_shown_y`. The compiler puts `_` in front of every name of C. `g_item_shown_y`: Top row of the item on screen, or past the last row. |
| 21 | `.import _g_item_shown_art` | Uses names that are made in other files: `g_item_shown_art`. The compiler puts `_` in front of every name of C. `g_item_shown_art`: First picture row of the item on screen. |
| 22 | `.import _g_item_art` | Uses names that are made in other files: `g_item_art`. The compiler puts `_` in front of every name of C. `g_item_art`: Pictures of items and enemies, eight rows each. |
| 23 | `.import _g_item_held` | Uses names that are made in other files: `g_item_held`. The compiler puts `_` in front of every name of C. `g_item_held`: Item the keeper carries, or ITEM_NONE. |
| 24 | `.import _g_item_floor_color` | Uses names that are made in other files: `g_item_floor_color`. The compiler puts `_` in front of every name of C. `g_item_floor_color`: Color of the item sprite in the floor of the room. |
| 25 | `.import _g_shot_xs` | Uses names that are made in other files: `g_shot_xs`. The compiler puts `_` in front of every name of C. `g_shot_xs`: Column of each shot. |
| 26 | `.import _g_shot_ys` | Uses names that are made in other files: `g_shot_ys`. The compiler puts `_` in front of every name of C. `g_shot_ys`: Row of each shot, or past the last row if there is none. |
| 27 | `.import _g_room` | Uses names that are made in other files: `g_room`. The compiler puts `_` in front of every name of C. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 28 | `.import _g_room_blocks` | Uses names that are made in other files: `g_room_blocks`. The compiler puts `_` in front of every name of C. `g_room_blocks`: Column of the wall that closes one side, or 0. |
| 29 | `.import _g_room_first` | Uses names that are made in other files: `g_room_first`. The compiler puts `_` in front of every name of C. `g_room_first`: First table entry of the current room. |
| 30 | `.import _g_room_pf0` | Uses names that are made in other files: `g_room_pf0`. The compiler puts `_` in front of every name of C. `g_room_pf0`: Walls in columns 0 to 3 of each band. |
| 31 | `.import _g_room_pf1` | Uses names that are made in other files: `g_room_pf1`. The compiler puts `_` in front of every name of C. `g_room_pf1`: Walls in columns 4 to 11 of each band. |
| 32 | `.import _g_room_pf2` | Uses names that are made in other files: `g_room_pf2`. The compiler puts `_` in front of every name of C. `g_room_pf2`: Walls in columns 12 to 19 of each band. |
| 33 | `.export _KernelPlaceSprites` | Lets the other files use: `KernelPlaceSprites`. The compiler puts `_` in front of every name of C. `KernelPlaceSprites`: Moves the sprites, shots and side wall into place. |
| 34 | `.export _KernelDraw` | Lets the other files use: `KernelDraw`. The compiler puts `_` in front of every name of C. `KernelDraw`: Draws the room, both sprites and both shots. |
| 39 | `KERNEL_ROWS = 96` | From now on, `KERNEL_ROWS` means `96`. Rows on the screen, as in kernel.h. It needs no memory. |
| 40 | `ROOM_ROWS = 88` | From now on, `ROOM_ROWS` means `88`. Rows above the floor, the last band. It needs no memory. |
| 41 | `SIZE_ITEM = $20` | From now on, `SIZE_ITEM` means `$20`. Normal width, as in item.c. It needs no memory. |
| 42 | `SPRITE_HEIGHT = 8` | From now on, `SPRITE_HEIGHT` means `8`. Sprite height in rows, as in keeper.h. It needs no memory. |
| 43 | `BLANK_ON = 2` | From now on, `BLANK_ON` means `2`. Value that blanks the screen. It needs no memory. |
| 44 | `SHOT_ON = 2` | From now on, `SHOT_ON` means `2`. Value that shows a shot. It needs no memory. |
| 50 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 51 | `KERNEL_BAND:` | `KERNEL_BAND` is the name of this place in the memory. Keeps the band while Y counts in a picture. |
| 52 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 53 | `KERNEL_SPIT:` | `KERNEL_SPIT` is the name of this place in the memory. Keeps the spit until the next scanline. |
| 54 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 60 | `.segment "CODE"` | Now the program itself begins. It lies in the ROM. |
| 68 | `_KernelPlaceSprites:` | The function `KernelPlaceSprites` begins here. Moves the sprites, shots and side wall into place. |
| 69 | `ldy _g_room` | Loads `g_room` into Y. `g_room`: Number of the current room, such as ROOM_ROCKS. The five objects of the TIA get their places one after the other. The wall that closes one side is the first. Its column depends on the room. |
| 70 | `lda _g_room_blocks,y` | Loads entry number Y of the table `g_room_blocks` into A. `g_room_blocks`: Column of the wall that closes one side, or 0. |
| 71 | `ldx #4` | Loads the number `4` into X. 4 is the number of the ball. The game draws this side wall with it. |
| 72 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 73 | `lda _g_shot_xs+1` | Loads `g_shot_xs+1` into A. `g_shot_xs`: Column of each shot. `+1` is the second entry: the spit of the eel. |
| 74 | `ldx #3` | Loads the number `3` into X. 3 is the number of the second shot. |
| 75 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 76 | `lda _g_shot_xs` | Loads `g_shot_xs` into A. `g_shot_xs`: Column of each shot. This is the first entry: the blast of the keeper. |
| 77 | `ldx #2` | Loads the number `2` into X. 2 is the number of the first shot. |
| 78 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 79 | `lda _g_item_shown_x` | Loads `g_item_shown_x` into A. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. |
| 80 | `ldx #1` | Loads the number `1` into X. 1 is the number of the second sprite, which shows an item or an enemy. |
| 81 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 82 | `lda _g_keeper_x` | Loads `g_keeper_x` into A. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 83 | `ldx #0` | Loads the number `0` into X. 0 is the number of the first sprite, the keeper. |
| 84 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 85 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. The next line only works at the very beginning of a scanline. |
| 86 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. |
| 87 | `rts` | Goes back to the place that has called this function. |
| 100 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 101 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. Now the beam is at the left edge. From here on, time is the same as place. |
| 102 | `bit KERNEL_BAND` | Reads `KERNEL_BAND`, but does nothing with it. `KERNEL_BAND`: Keeps the band while Y counts in a picture. It is done at cycle 3 of the scanline. |
| 103 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 104 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 106. |
| 105 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round of the loop takes 15 away and lets the beam run 15 pixels. |
| 106 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 104. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 107 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 108 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line turns it into the number that the TIA wants. |
| 109 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places. This is the first. |
| 110 | `asl a` | Moves all bits of A one place to the left, so A doubles. The second place. |
| 111 | `asl a` | Moves all bits of A one place to the left, so A doubles. The third place. |
| 112 | `asl a` | Moves all bits of A one place to the left, so A doubles. The fourth place. Now the fine move is ready. |
| 113 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 114 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 115 | `rts` | Goes back to the place that has called this function. |
| 135 | `_KernelDraw:` | The function `KernelDraw` begins here. Draws the room, both sprites and both shots. |
| 136 | `ldy _g_room_first` | Loads `g_room_first` into Y. `g_room_first`: First table entry of the current room. Y shows which walls are drawn now. |
| 137 | `ldx #0` | Loads the number `0` into X. X counts the rows, from 0 at the top to 95 at the bottom. |
| 138 | `txa` | Copies X to A, because only A can calculate. X keeps its number. So A is 0. The first row has no picture of the keeper. |
| 139 | `KernelDraw_Row:` | `KernelDraw_Row` is a name for this place. The program jumps here from line 192. |
| 140 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. Here the first scanline of a row begins. |
| 141 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 3 of the scanline. In short: show both sprites. A still has the picture from the end of the last round. This line also lets the picture of the item appear, because it waits for `GRP0`. |
| 142 | `lda #0` | Loads the number `0` into A. |
| 143 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). It is done at cycle 8 of the scanline. In short: it only counts on row 0. |
| 144 | `lda _g_room_pf0,y` | Loads entry number Y of the table `g_room_pf0` into A. `g_room_pf0`: Walls in columns 0 to 3 of each band. The beam is already on its way, so all three parts of the walls must be loaded quickly. |
| 145 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. It is done at cycle 15 of the scanline, and it must be done before cycle 22. After that, the beam paints these walls. |
| 146 | `lda _g_room_pf1,y` | Loads entry number Y of the table `g_room_pf1` into A. `g_room_pf1`: Walls in columns 4 to 11 of each band. |
| 147 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. It is done at cycle 22 of the scanline, and it must be done before cycle 28. After that, the beam paints these walls. |
| 148 | `lda _g_room_pf2,y` | Loads entry number Y of the table `g_room_pf2` into A. `g_room_pf2`: Walls in columns 12 to 19 of each band. |
| 149 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. It is done at cycle 29 of the scanline, and it must be done before cycle 38. After that, the beam paints these walls. The TIA draws the right half by itself, as a mirror image. |
| 150 | `inx` | Adds 1 to X. So X is already the number of the next row, and everything below gets it ready. |
| 151 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 152 | `and #7` | Keeps only those bits of A that are 1 in the number `7`. All others become 0. In short: test for a new band, every 8 rows. The result is 0 for the rows 0, 8, 16 and so on. |
| 153 | `bne KernelDraw_Same_Band` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Same_Band`. That is line 155. If not, it goes on below. Most of the time, the band stays the same. |
| 154 | `iny` | Adds 1 to Y. Now Y shows the walls of the next band. |
| 155 | `KernelDraw_Same_Band:` | `KernelDraw_Same_Band` is a name for this place. The program jumps here from line 153. |
| 156 | `sty KERNEL_BAND` | Stores Y in `KERNEL_BAND`. Y keeps its number. `KERNEL_BAND`: Keeps the band while Y counts in a picture. It is done at cycle 42 of the scanline. Y is needed for the pictures soon, so its number must be kept. |
| 157 | `lda #0` | Loads the number `0` into A. 0 means: no shot in this row. |
| 158 | `cpx _g_shot_ys+1` | Compares X with `g_shot_ys+1`. X does not change. The chip remembers whether both are the same. `g_shot_ys`: Row of each shot, or past the last row if there is none. The question is: is the spit of the eel in this row? |
| 159 | `bne KernelDraw_Keep_Spit` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Keep_Spit`. That is line 161. If not, it goes on below. |
| 160 | `lda #SHOT_ON` | Loads the number `SHOT_ON` into A. `SHOT_ON`: Value that shows a shot. This line only runs if the spit is in this row. |
| 161 | `KernelDraw_Keep_Spit:` | `KernelDraw_Keep_Spit` is a name for this place. The program jumps here from line 159. |
| 162 | `sta KERNEL_SPIT` | Stores A in `KERNEL_SPIT`. A keeps its number. `KERNEL_SPIT`: Keeps the spit until the next scanline. It is shown a little later, when the beam is at the left edge again. |
| 163 | `lda #0` | Loads the number `0` into A. The same again for the blast of the keeper. 0 means: no shot. |
| 164 | `cpx _g_shot_ys` | Compares X with `g_shot_ys`. X does not change. The chip remembers whether both are the same. `g_shot_ys`: Row of each shot, or past the last row if there is none. The question is: is the blast in this row? |
| 165 | `bne KernelDraw_Second_Line` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Second_Line`. That is line 167. If not, it goes on below. |
| 166 | `lda #SHOT_ON` | Loads the number `SHOT_ON` into A. `SHOT_ON`: Value that shows a shot. This line only runs if the blast is in this row. |
| 167 | `KernelDraw_Second_Line:` | `KernelDraw_Second_Line` is a name for this place. The program jumps here from line 165. |
| 168 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. It is done at cycle 65 of the scanline, and it must be done before cycle 73. Here the second scanline of the row begins. If this came too late, a whole scanline would be lost, and the picture would jump. |
| 169 | `sta ENAM0` | Stores A in `ENAM0`. A keeps its number. `ENAM0` belongs to the TIA: it shows (2) or hides (0) the first shot. It is done at cycle 3 of the scanline. |
| 170 | `lda KERNEL_SPIT` | Loads `KERNEL_SPIT` into A. `KERNEL_SPIT`: Keeps the spit until the next scanline. This is the answer from line 162. |
| 171 | `sta ENAM1` | Stores A in `ENAM1`. A keeps its number. `ENAM1` belongs to the TIA: it shows (2) or hides (0) the second shot. It is done at cycle 9 of the scanline. |
| 172 | `txa` | Copies X to A, because only A can calculate. X keeps its number. Now the question is: does the item have a part in this row? |
| 173 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 174 | `sbc _g_item_shown_y` | Subtracts `g_item_shown_y` from A. The carry becomes 0 if the result is below 0. `g_item_shown_y`: Top row of the item on screen, or past the last row. Now A says how far this row is below the top of the item. Above the item, the result is below 0, which looks like a very big number. |
| 175 | `cmp #SPRITE_HEIGHT` | Compares A with the number `SPRITE_HEIGHT`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_HEIGHT`: Sprite height in rows, as in keeper.h. Only 0 to 7 are rows of the item. |
| 176 | `bcs KernelDraw_No_Item` | If the carry is 1, the program jumps to `KernelDraw_No_Item`. That is line 194. If not, it goes on below. So this row has nothing of the item. |
| 177 | `ora _g_item_shown_art` | Turns on those bits of A that are 1 in `g_item_shown_art`. The others stay as they are. `g_item_shown_art`: First picture row of the item on screen. The variable says where the picture begins in the table, always a multiple of 8. Together with the row from 0 to 7 it is the right entry. |
| 178 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 179 | `lda _g_item_art,y` | Loads entry number Y of the table `g_item_art` into A. `g_item_art`: Pictures of items and enemies, eight rows each. |
| 180 | `KernelDraw_Show_Item:` | `KernelDraw_Show_Item` is a name for this place. The program jumps here from line 196. |
| 181 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 34 of the scanline. The TIA does not show it yet. It waits until `GRP0` is written in line 141. |
| 182 | `txa` | Copies X to A, because only A can calculate. X keeps its number. Now the same for the keeper. |
| 183 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 184 | `sbc _g_keeper_y` | Subtracts `g_keeper_y` from A. The carry becomes 0 if the result is below 0. `g_keeper_y`: Top row, 1 to 88. Now A says how far this row is below the hat of the keeper. |
| 185 | `cmp #SPRITE_HEIGHT` | Compares A with the number `SPRITE_HEIGHT`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_HEIGHT`: Sprite height in rows, as in keeper.h. Only 0 to 7 are rows of the keeper. |
| 186 | `bcs KernelDraw_No_Keeper` | If the carry is 1, the program jumps to `KernelDraw_No_Keeper`. That is line 197. If not, it goes on below. So this row has nothing of the keeper. |
| 187 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 188 | `lda _g_keeper_art,y` | Loads entry number Y of the table `g_keeper_art` into A. `g_keeper_art`: Keeper picture, top row first. A keeps this picture until line 141. |
| 189 | `KernelDraw_Keep_Keeper:` | `KernelDraw_Keep_Keeper` is a name for this place. The program jumps here from line 199. |
| 190 | `ldy KERNEL_BAND` | Loads `KERNEL_BAND` into Y. `KERNEL_BAND`: Keeps the band while Y counts in a picture. It is done at cycle 55 of the scanline. Now Y shows the walls again. |
| 191 | `cpx #ROOM_ROWS` | Compares X with the number `ROOM_ROWS`. X does not change. The chip remembers whether both are the same. `ROOM_ROWS`: Rows above the floor, the last band. The question is: is the room finished, and does the floor begin? |
| 192 | `bne KernelDraw_Row` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Row`. That is line 139. If not, it goes on below. It is done at cycle 60 of the scanline. So the loop goes on until row 88. |
| 193 | `beq KernelDraw_Floor` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Floor`. That is line 200. If not, it goes on below. It is done at cycle 62 of the scanline, and it must be done before cycle 73. Here this is always true, because line 192 did not jump. `beq` is one byte shorter than `jmp`. |
| 194 | `KernelDraw_No_Item:` | `KernelDraw_No_Item` is a name for this place. The program jumps here from line 176. |
| 195 | `lda #0` | Loads the number `0` into A. 0 is an empty picture. |
| 196 | `beq KernelDraw_Show_Item` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Show_Item`. That is line 180. If not, it goes on below. 0 was just loaded, so it always jumps. |
| 197 | `KernelDraw_No_Keeper:` | `KernelDraw_No_Keeper` is a name for this place. The program jumps here from line 186. |
| 198 | `lda #0` | Loads the number `0` into A. 0 is an empty picture. |
| 199 | `beq KernelDraw_Keep_Keeper` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Keep_Keeper`. That is line 189. If not, it goes on below. 0 was just loaded, so it always jumps. |
| 200 | `KernelDraw_Floor:` | `KernelDraw_Floor` is a name for this place. The program jumps here from line 193. |
| 201 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. The floor is the last band. Its walls never change, so there is more time in each line. |
| 202 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 3 of the scanline. In short: show both sprites. A still has the picture from the last round. |
| 203 | `lda _g_room_pf0,y` | Loads entry number Y of the table `g_room_pf0` into A. `g_room_pf0`: Walls in columns 0 to 3 of each band. |
| 204 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. It is done at cycle 10 of the scanline, and it must be done before cycle 22. These walls stay until the end of the picture. |
| 205 | `lda _g_room_pf1,y` | Loads entry number Y of the table `g_room_pf1` into A. `g_room_pf1`: Walls in columns 4 to 11 of each band. |
| 206 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. It is done at cycle 17 of the scanline, and it must be done before cycle 28. These walls stay until the end of the picture. |
| 207 | `lda _g_room_pf2,y` | Loads entry number Y of the table `g_room_pf2` into A. `g_room_pf2`: Walls in columns 12 to 19 of each band. |
| 208 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. It is done at cycle 24 of the scanline, and it must be done before cycle 38. These walls stay until the end of the picture. |
| 209 | `sta RESP1` | Stores A in `RESP1`. A keeps its number. `RESP1` belongs to the TIA: the second sprite gets the place where the beam is at this moment. It is done at cycle 27 of the scanline. In short: the floor is solid. From now on, the second sprite is at the left side of the floor. There it shows what the keeper carries. The number in A does not matter. |
| 210 | `lda #0` | Loads the number `0` into A. |
| 211 | `sta REFP1` | Stores A in `REFP1`. A keeps its number. `REFP1` belongs to the TIA: it mirrors the second sprite (8) or not (0). The item in the floor always looks to the right. |
| 212 | `lda #SIZE_ITEM` | Loads the number `SIZE_ITEM` into A. `SIZE_ITEM`: Normal width, as in item.c. |
| 213 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. An enemy may have been wider. |
| 214 | `lda _g_item_floor_color` | Loads `g_item_floor_color` into A. `g_item_floor_color`: Color of the item sprite in the floor of the room. With empty hands, this is the color of the floor, so nobody sees the sprite. |
| 215 | `sta COLUP1` | Stores A in `COLUP1`. A keeps its number. `COLUP1` belongs to the TIA: it is the color of the second sprite. |
| 216 | `lda _g_item_held` | Loads `g_item_held` into A. `g_item_held`: Item the keeper carries, or ITEM_NONE. Now the program works out where its picture begins. |
| 217 | `asl a` | Moves all bits of A one place to the left, so A doubles. Each picture has 8 bytes, so the number must be multiplied by 8. This is times 2. |
| 218 | `asl a` | Moves all bits of A one place to the left, so A doubles. This is times 4. |
| 219 | `asl a` | Moves all bits of A one place to the left, so A doubles. This is times 8. |
| 220 | `sta KERNEL_BAND` | Stores A in `KERNEL_BAND`. A keeps its number. `KERNEL_BAND`: Keeps the band while Y counts in a picture. In short: not the band any more. The band is not needed any more, so the same byte of the RAM gets a new job. |
| 221 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. It is done at cycle 59 of the scanline, and it must be done before cycle 73. |
| 222 | `KernelDraw_Floor_Row:` | `KernelDraw_Floor_Row` is a name for this place. The program jumps here from line 240. |
| 223 | `inx` | Adds 1 to X. X is the row, as before. |
| 224 | `inc KERNEL_BAND` | Adds 1 to `KERNEL_BAND`. `KERNEL_BAND`: Keeps the band while Y counts in a picture. The next row of the item picture. |
| 225 | `ldy KERNEL_BAND` | Loads `KERNEL_BAND` into Y. `KERNEL_BAND`: Keeps the band while Y counts in a picture. Y is needed to read from the table. |
| 226 | `lda _g_item_art,y` | Loads entry number Y of the table `g_item_art` into A. `g_item_art`: Pictures of items and enemies, eight rows each. |
| 227 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It appears with the next `GRP0`. |
| 228 | `txa` | Copies X to A, because only A can calculate. X keeps its number. The keeper can stand on the floor, too. So the same question comes again. |
| 229 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 230 | `sbc _g_keeper_y` | Subtracts `g_keeper_y` from A. The carry becomes 0 if the result is below 0. `g_keeper_y`: Top row, 1 to 88. Now A says how far this row is below the hat of the keeper. |
| 231 | `cmp #SPRITE_HEIGHT` | Compares A with the number `SPRITE_HEIGHT`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_HEIGHT`: Sprite height in rows, as in keeper.h. Only 0 to 7 are rows of the keeper. |
| 232 | `bcs KernelDraw_Floor_Empty` | If the carry is 1, the program jumps to `KernelDraw_Floor_Empty`. That is line 242. If not, it goes on below. So this row has nothing of the keeper. |
| 233 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 234 | `lda _g_keeper_art,y` | Loads entry number Y of the table `g_keeper_art` into A. `g_keeper_art`: Keeper picture, top row first. |
| 235 | `KernelDraw_Floor_Show:` | `KernelDraw_Floor_Show` is a name for this place. The program jumps here from line 244. |
| 236 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. Each row has two scanlines. This is the first. |
| 237 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 3 of the scanline. In short: show both sprites. |
| 238 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. This is the second scanline of the row. |
| 239 | `cpx #KERNEL_ROWS-1` | Compares X with the number `KERNEL_ROWS-1`. X does not change. The chip remembers whether both are the same. `KERNEL_ROWS`: Rows on the screen, as in kernel.h. 95 is the last row. |
| 240 | `bne KernelDraw_Floor_Row` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Floor_Row`. That is line 222. If not, it goes on below. |
| 241 | `beq KernelDraw_Done` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Done`. That is line 245. If not, it goes on below. Line 198 did not jump, so this is always true. |
| 242 | `KernelDraw_Floor_Empty:` | `KernelDraw_Floor_Empty` is a name for this place. The program jumps here from line 232. |
| 243 | `lda #0` | Loads the number `0` into A. 0 is an empty picture. |
| 244 | `beq KernelDraw_Floor_Show` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Floor_Show`. That is line 235. If not, it goes on below. 0 was just loaded, so it always jumps. |
| 245 | `KernelDraw_Done:` | `KernelDraw_Done` is a name for this place. The program jumps here from line 241. |
| 246 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. The picture is complete. |
| 247 | `lda #BLANK_ON` | Loads the number `BLANK_ON` into A. `BLANK_ON`: Value that blanks the screen. |
| 248 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). Now the screen is dark, and the overscan can begin. |
| 249 | `lda #0` | Loads the number `0` into A. Everything must be empty, or it would appear again at the top of the next frame. |
| 250 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 251 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 252 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. |
| 253 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. |
| 254 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. |
| 255 | `rts` | Goes back to the place that has called this function. In our game, this is the loop in `main.c`. |

#### File: [`room.c`](0x0041_shots/room.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Mirrored playfield, and a ball eight pixels wide. */
#define PLAYFIELD_MODE 0x31
/** Value that shows the ball, which walls off one side. */
#define BALL_ON 0x02
/** Column of the ball when it closes the left side. */
#define BLOCK_LEFT 1
/** Column of the ball when it closes the right side. */
#define BLOCK_RIGHT 153
/** First pixel past the left wall. */
#define LEFT_WALL_END 8
/** First pixel of the right wall. */
#define RIGHT_WALL 152
/** Playfield columns in half a screen. */
#define HALF_COLUMNS 20
/** Last playfield column of the whole screen. */
#define LAST_COLUMN 39

/** Number of the current room. */
unsigned char g_room;
/** First table entry of the current room. */
unsigned char g_room_first;
/** Pixel column that RoomIsWall looks at. */
unsigned char g_room_probe_x;
/** Row that RoomIsWall looks at. */
unsigned char g_room_probe_y;

/** Playfield bit of each column in the left half. */
static const unsigned char g_column_bits[HALF_COLUMNS] = {
    0x10, 0x20, 0x40, 0x80, 0x80, 0x40, 0x20, 0x10, 0x08, 0x04,
    0x02, 0x01, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80};

void RoomInit(void) {
    TIA.ctrlpf = PLAYFIELD_MODE;
    RoomEnter(ROOM_ROCKS);
}

void __fastcall__ RoomEnter(unsigned char room) {
    g_room = room;
    g_room_first = g_room_firsts[g_room];
    TIA.colubk = g_room_ground[g_room];
    TIA.colupf = g_room_walls[g_room];
    TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;
}

unsigned char RoomIsWall(void) {
    unsigned char column = g_room_probe_x >> 2;
    unsigned char band = g_room_probe_y >> 3;
    /* The wall that closes one side is not in the tables. */
    if (g_room_blocks[g_room] == BLOCK_LEFT &&
        g_room_probe_x < LEFT_WALL_END)
        return 1;
    if (g_room_blocks[g_room] == BLOCK_RIGHT &&
        g_room_probe_x >= RIGHT_WALL)
        return 1;
    band += g_room_first;
    if (column >= HALF_COLUMNS)
        column = LAST_COLUMN - column;
    if (column < 4)
        return g_room_pf0[band] & g_column_bits[column];
    if (column < 12)
        return g_room_pf1[band] & g_column_bits[column];
    return g_room_pf2[band] & g_column_bits[column];
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 12 | `#define PLAYFIELD_MODE 0x31` | From now on, `PLAYFIELD_MODE` means `0x31`. Mirrored playfield, and a ball eight pixels wide. It needs no memory. |
| 14 | `#define BALL_ON 0x02` | From now on, `BALL_ON` means `0x02`. Value that shows the ball, which walls off one side. It needs no memory. |
| 16 | `#define BLOCK_LEFT 1` | From now on, `BLOCK_LEFT` means `1`. Column of the ball when it closes the left side. It needs no memory. |
| 18 | `#define BLOCK_RIGHT 153` | From now on, `BLOCK_RIGHT` means `153`. Column of the ball when it closes the right side. It needs no memory. |
| 20 | `#define LEFT_WALL_END 8` | From now on, `LEFT_WALL_END` means `8`. First pixel past the left wall. It needs no memory. |
| 22 | `#define RIGHT_WALL 152` | From now on, `RIGHT_WALL` means `152`. First pixel of the right wall. It needs no memory. |
| 24 | `#define HALF_COLUMNS 20` | From now on, `HALF_COLUMNS` means `20`. Playfield columns in half a screen. It needs no memory. |
| 26 | `#define LAST_COLUMN 39` | From now on, `LAST_COLUMN` means `39`. Last playfield column of the whole screen. It needs no memory. |
| 29 | `unsigned char g_room;` | The variable `g_room`: Number of the current room. It lies in the RAM. |
| 31 | `unsigned char g_room_first;` | The variable `g_room_first`: First table entry of the current room. It lies in the RAM. |
| 33 | `unsigned char g_room_probe_x;` | The variable `g_room_probe_x`: Pixel column that RoomIsWall looks at. It lies in the RAM. |
| 35 | `unsigned char g_room_probe_y;` | The variable `g_room_probe_y`: Row that RoomIsWall looks at. It lies in the RAM. |
| 38 | `static const unsigned char g_column_bits[HALF_COLUMNS] = {` | The table `g_column_bits`: Playfield bit of each column in the left half. It never changes, so it lies in the ROM. Only this file can use it. |
| 39 | `0x10, 0x20, 0x40, 0x80, 0x80, 0x40, 0x20, 0x10, 0x08, 0x04,` | The numbers in this line are for entry 0: `0x10`, entry 1: `0x20`, entry 2: `0x40`, entry 3: `0x80`, entry 4: `0x80`, entry 5: `0x40`, entry 6: `0x20`, entry 7: `0x10`, entry 8: `0x08`, entry 9: `0x04`. |
| 40 | `0x02, 0x01, 0x01, 0x02, 0x04, 0x08, 0x10, 0x20, 0x40, 0x80};` | The numbers in this line are for entry 10: `0x02`, entry 11: `0x01`, entry 12: `0x01`, entry 13: `0x02`, entry 14: `0x04`, entry 15: `0x08`, entry 16: `0x10`, entry 17: `0x20`, entry 18: `0x40`, entry 19: `0x80`. |
| 42 | `void RoomInit(void) {` | The function `RoomInit` begins here. Sets up the playfield and enters the first room. |
| 43 | `TIA.ctrlpf = PLAYFIELD_MODE;` | Puts `PLAYFIELD_MODE` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `PLAYFIELD_MODE` is `0x31`: Mirrored playfield, and a ball eight pixels wide. |
| 44 | `RoomEnter(ROOM_ROCKS);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room. |
| 45 | `}` | The end of the function `RoomInit`. |
| 47 | `void __fastcall__ RoomEnter(unsigned char room) {` | The function `RoomEnter` begins here. Enters a room and sets its colors. It gets the number `room`: Number of the room, such as ROOM_ROCKS. |
| 48 | `g_room = room;` | Puts `room` into `g_room`. `g_room`: Number of the current room. |
| 49 | `g_room_first = g_room_firsts[g_room];` | Puts `g_room_firsts[g_room]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room. |
| 50 | `TIA.colubk = g_room_ground[g_room];` | Puts `g_room_ground[g_room]` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_room_ground`: Ground color of each room. `g_room`: Number of the current room. |
| 51 | `TIA.colupf = g_room_walls[g_room];` | Puts `g_room_walls[g_room]` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room. |
| 52 | `TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;` | Puts `g_room_blocks[g_room] ? BALL_ON : 0` into `TIA.enabl`. `TIA.enabl` shows or hides the ball. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BALL_ON` is `0x02`: Value that shows the ball, which walls off one side. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 53 | `}` | The end of the function `RoomEnter`. |
| 55 | `unsigned char RoomIsWall(void) {` | The function `RoomIsWall` begins here. Checks for a wall at the probe position. It gives back: Nonzero if there is a wall, else 0. |
| 56 | `unsigned char column = g_room_probe_x >> 2;` | Makes a small variable `column` for this function only, and puts `g_room_probe_x >> 2` into it. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `>> 2` moves all bits 2 to the right. That divides by 4. |
| 57 | `unsigned char band = g_room_probe_y >> 3;` | Makes a small variable `band` for this function only, and puts `g_room_probe_y >> 3` into it. `g_room_probe_y`: Row that RoomIsWall looks at. `>> 3` moves all bits 3 to the right. That divides by 8. |
| 59 | `if (g_room_blocks[g_room] == BLOCK_LEFT &&` | Is `g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_LEFT` is `1`: Column of the ball when it closes the left side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `LEFT_WALL_END` is `8`: First pixel past the left wall. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. The comment above it says why: The wall that closes one side is not in the tables. |
| 60 | `g_room_probe_x < LEFT_WALL_END)` | The question goes on. `&&` means “and”: this part must be true as well. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `LEFT_WALL_END` is `8`: First pixel past the left wall. |
| 61 | `return 1;` | Leaves the function and gives back `1`. |
| 62 | `if (g_room_blocks[g_room] == BLOCK_RIGHT &&` | Is `g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_RIGHT` is `153`: Column of the ball when it closes the right side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `RIGHT_WALL` is `152`: First pixel of the right wall. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. `>=` means: bigger, or the same. |
| 63 | `g_room_probe_x >= RIGHT_WALL)` | The question goes on. `&&` means “and”: this part must be true as well. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `RIGHT_WALL` is `152`: First pixel of the right wall. |
| 64 | `return 1;` | Leaves the function and gives back `1`. |
| 65 | `band += g_room_first;` | Adds `g_room_first` to `band`. `g_room_first`: First table entry of the current room. |
| 66 | `if (column >= HALF_COLUMNS)` | Is `column >= HALF_COLUMNS` true? Then the next part runs. `HALF_COLUMNS` is `20`: Playfield columns in half a screen. `>=` means: bigger, or the same. |
| 67 | `column = LAST_COLUMN - column;` | Puts `LAST_COLUMN - column` into `column`. `LAST_COLUMN` is `39`: Last playfield column of the whole screen. |
| 68 | `if (column < 4)` | Is `column < 4` true? Then the next part runs. |
| 69 | `return g_room_pf0[band] & g_column_bits[column];` | Leaves the function and gives back `g_room_pf0[band] & g_column_bits[column]`. `g_room_pf0`: Walls in columns 0 to 3 of each band. `g_column_bits`: Playfield bit of each column in the left half. `&` keeps only the bits that are 1 on both sides. |
| 70 | `if (column < 12)` | Is `column < 12` true? Then the next part runs. |
| 71 | `return g_room_pf1[band] & g_column_bits[column];` | Leaves the function and gives back `g_room_pf1[band] & g_column_bits[column]`. `g_room_pf1`: Walls in columns 4 to 11 of each band. `g_column_bits`: Playfield bit of each column in the left half. `&` keeps only the bits that are 1 on both sides. |
| 72 | `return g_room_pf2[band] & g_column_bits[column];` | Leaves the function and gives back `g_room_pf2[band] & g_column_bits[column]`. `g_room_pf2`: Walls in columns 12 to 19 of each band. `g_column_bits`: Playfield bit of each column in the left half. `&` keeps only the bits that are 1 on both sides. |
| 73 | `}` | The end of the function `RoomIsWall`. |

#### File: [`room.h`](0x0041_shots/room.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ROOM_H
#define ROOM_H

/** Number of the current room, such as ROOM_ROCKS. */
extern unsigned char g_room;
/** First table entry of the current room. */
extern unsigned char g_room_first;
/** Pixel column that RoomIsWall looks at, 0 to 159. */
extern unsigned char g_room_probe_x;
/** Row that RoomIsWall looks at, 0 to 95. */
extern unsigned char g_room_probe_y;
/**
 * @brief Sets up the playfield and enters the first room.
 */
void RoomInit(void);

/**
 * @brief Enters a room and sets its colors.
 *
 * Call while the screen is blank, so the colors do not tear.
 *
 * @param room Number of the room, such as ROOM_ROCKS.
 */
void __fastcall__ RoomEnter(unsigned char room);

/**
 * @brief Checks for a wall at the probe position.
 *
 * Set g_room_probe_x and g_room_probe_y first. They are globals
 * because a second parameter would need the slow C stack.
 *
 * @return Nonzero if there is a wall, else 0.
 */
unsigned char RoomIsWall(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ROOM_H` | Reads the rest of the file only if `ROOM_H` is not known yet. So nothing is read twice. |
| 8 | `#define ROOM_H` | Remembers that this file was read. From now on, `ROOM_H` is known. |
| 11 | `extern unsigned char g_room;` | The variable `g_room`: Number of the current room, such as ROOM_ROCKS. It is made in another file. This line only says that it exists. |
| 13 | `extern unsigned char g_room_first;` | The variable `g_room_first`: First table entry of the current room. It is made in another file. This line only says that it exists. |
| 15 | `extern unsigned char g_room_probe_x;` | The variable `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. It is made in another file. This line only says that it exists. |
| 17 | `extern unsigned char g_room_probe_y;` | The variable `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. It is made in another file. This line only says that it exists. |
| 21 | `void RoomInit(void);` | Says that there is a function `RoomInit`. Its code is in another file. Sets up the playfield and enters the first room. |
| 30 | `void __fastcall__ RoomEnter(unsigned char room);` | Says that there is a function `RoomEnter`. Its code is in another file. Enters a room and sets its colors. It gets the number `room`: Number of the room, such as ROOM_ROCKS. |
| 40 | `unsigned char RoomIsWall(void);` | Says that there is a function `RoomIsWall`. Its code is in another file. Checks for a wall at the probe position. It gives back: Nonzero if there is a wall, else 0. |
| 42 | `#endif` | The end of `#ifndef`. |

#### File: [`room_data.c`](0x0041_shots/room_data.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/* Made by pack_rooms.py from rooms.txt. Do not edit. */

#include "room_data.h"

/** Walls in columns 0 to 3 of each band. */
const unsigned char g_room_pf0[] = {
    0xF0, 0x30, 0x30, 0x30, 0x30, 0x00, 0x00, 0x30, 0x30, 0x30,
    0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00, 0x00, 0x30,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00,
    0x00, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x00, 0x00, 0x30, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30,
    0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30, 0x30,
    0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30,
    0x30, 0x00, 0x00, 0x30, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,
    0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30, 0x30, 0xF0,
    0xF0, 0xF0};
/** Walls in columns 4 to 11 of each band. */
const unsigned char g_room_pf1[] = {
    0xFF, 0x00, 0x00, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30,
    0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,
    0xF0, 0xF0, 0xF0, 0xFF, 0xFF, 0xFF, 0x00, 0x0F, 0x0C, 0x0C,
    0x0C, 0x0C, 0x0F, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFC, 0xFC,
    0xFC, 0xFC, 0xFC, 0xF0, 0xF0, 0xC0, 0xC0, 0xFF, 0xFF, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,
    0xFF, 0xF0, 0xC0, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x03, 0xC0,
    0xF0, 0xFF, 0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F,
    0x30, 0x00, 0xC0, 0xFF, 0xFF, 0x00, 0x00, 0x3F, 0x30, 0x30,
    0x3F, 0x00, 0x00, 0xC0, 0xF0, 0xFF, 0xFF, 0x00, 0x00, 0x3C,
    0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30, 0x00, 0xFF, 0xFF, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,
    0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F, 0x30, 0x00,
    0xC0, 0xFF};
/** Walls in columns 12 to 19 of each band. */
const unsigned char g_room_pf2[] = {
    0x0F, 0x0C, 0x00, 0x00, 0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00,
    0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,
    0x30, 0x30, 0x00, 0x0F, 0xFF, 0xFF, 0x00, 0xFF, 0x00, 0x00,
    0x00, 0x00, 0x03, 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00, 0xF0,
    0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0F, 0x0F, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F,
    0x0F, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x03, 0xF0,
    0xFC, 0xFF, 0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00,
    0x00, 0x30, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x03, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x3F, 0x00, 0xFF, 0xFF, 0x0C, 0x00, 0x00,
    0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x0F, 0x00,
    0x00, 0x0F, 0x0F, 0x00, 0x00, 0xFF, 0x5F, 0x00, 0x00, 0x0F,
    0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00, 0x00, 0x30,
    0x00, 0xFF};
/** First wall table entry of each room. */
const unsigned char g_room_firsts[] =
    {0x00, 0x0C, 0x18, 0x24, 0x30, 0x3C, 0x48, 0x54};
/** Column of the wall that closes one side, or 0. */
const unsigned char g_room_blocks[] =
    {0x00, 0x99, 0x01, 0x00, 0x00, 0x01, 0x99, 0x00};
/** Ground color of each room. */
const unsigned char g_room_ground[] =
    {0xA0, 0x90, 0x20, 0x00, 0xB0, 0x00, 0x60, 0x80};
/** Wall color of each room. */
const unsigned char g_room_walls[] =
    {0x06, 0x24, 0x36, 0x0A, 0x08, 0x62, 0xC6, 0xF4};
/** Room above each room. */
const unsigned char g_room_up[] =
    {0x03, 0x00, 0x00, 0x00, 0x01, 0x04, 0x00, 0x06};
/** Room below each room. */
const unsigned char g_room_down[] =
    {0x00, 0x04, 0x00, 0x00, 0x05, 0x00, 0x07, 0x00};
/** Room to the left of each room. */
const unsigned char g_room_left[] =
    {0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x00};
/** Room to the right of each room. */
const unsigned char g_room_right[] =
    {0x01, 0x00, 0x00, 0x00, 0x00, 0x06, 0x00, 0x00};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 9 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `const unsigned char g_room_pf0[] = {` | The table `g_room_pf0`: Walls in columns 0 to 3 of each band. It never changes, so it lies in the ROM. |
| 13 | `0xF0, 0x30, 0x30, 0x30, 0x30, 0x00, 0x00, 0x30, 0x30, 0x30,` | This line has bands 0 to 9 of the Rocks. |
| 14 | `0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00, 0x00, 0x30,` | This line has bands 10 and 11 of the Rocks and bands 0 to 7 of the Pier. |
| 15 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x00,` | This line has bands 8 to 11 of the Pier and bands 0 to 5 of the Boathouse. |
| 16 | `0x00, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 6 to 11 of the Boathouse and bands 0 to 3 of the Tower. |
| 17 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 4 to 11 of the Tower and bands 0 and 1 of the Sluice. |
| 18 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 2 to 11 of the Sluice. |
| 19 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x00, 0x00, 0x30, 0xF0, 0xF0,` | This line has bands 0 to 9 of the Cave. |
| 20 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30,` | This line has bands 10 and 11 of the Cave and bands 0 to 7 of the Grotto. |
| 21 | `0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30, 0x30,` | This line has bands 8 to 11 of the Grotto and bands 0 to 5 of the Wreck. |
| 22 | `0x30, 0x30, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x30, 0x30,` | This line has bands 6 to 11 of the Wreck and bands 0 to 3 of the Rocks with a shut door. |
| 23 | `0x30, 0x00, 0x00, 0x30, 0x30, 0x30, 0x30, 0xF0, 0xF0, 0xF0,` | This line has bands 4 to 11 of the Rocks with a shut door and bands 0 and 1 of the Sluice with a shut gate. |
| 24 | `0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0, 0xF0,` | This line has bands 2 to 11 of the Sluice with a shut gate. |
| 25 | `0xF0, 0xF0, 0xF0, 0xF0, 0x30, 0x00, 0x00, 0x30, 0x30, 0xF0,` | This line has bands 0 to 9 of the Grotto with a shut lair. |
| 26 | `0xF0, 0xF0};` | This line has bands 10 and 11 of the Grotto with a shut lair. |
| 28 | `const unsigned char g_room_pf1[] = {` | The table `g_room_pf1`: Walls in columns 4 to 11 of each band. It never changes, so it lies in the ROM. |
| 29 | `0xFF, 0x00, 0x00, 0x3C, 0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30,` | This line has bands 0 to 9 of the Rocks. |
| 30 | `0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,` | This line has bands 10 and 11 of the Rocks and bands 0 to 7 of the Pier. |
| 31 | `0xF0, 0xF0, 0xF0, 0xFF, 0xFF, 0xFF, 0x00, 0x0F, 0x0C, 0x0C,` | This line has bands 8 to 11 of the Pier and bands 0 to 5 of the Boathouse. |
| 32 | `0x0C, 0x0C, 0x0F, 0x00, 0x00, 0xFF, 0xFF, 0xFF, 0xFC, 0xFC,` | This line has bands 6 to 11 of the Boathouse and bands 0 to 3 of the Tower. |
| 33 | `0xFC, 0xFC, 0xFC, 0xF0, 0xF0, 0xC0, 0xC0, 0xFF, 0xFF, 0x00,` | This line has bands 4 to 11 of the Tower and bands 0 and 1 of the Sluice. |
| 34 | `0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,` | This line has bands 2 to 11 of the Sluice. |
| 35 | `0xFF, 0xF0, 0xC0, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x03, 0xC0,` | This line has bands 0 to 9 of the Cave. |
| 36 | `0xF0, 0xFF, 0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F,` | This line has bands 10 and 11 of the Cave and bands 0 to 7 of the Grotto. |
| 37 | `0x30, 0x00, 0xC0, 0xFF, 0xFF, 0x00, 0x00, 0x3F, 0x30, 0x30,` | This line has bands 8 to 11 of the Grotto and bands 0 to 5 of the Wreck. |
| 38 | `0x3F, 0x00, 0x00, 0xC0, 0xF0, 0xFF, 0xFF, 0x00, 0x00, 0x3C,` | This line has bands 6 to 11 of the Wreck and bands 0 to 3 of the Rocks with a shut door. |
| 39 | `0x3C, 0x00, 0x00, 0x00, 0x3C, 0x30, 0x00, 0xFF, 0xFF, 0x00,` | This line has bands 4 to 11 of the Rocks with a shut door and bands 0 and 1 of the Sluice with a shut gate. |
| 40 | `0x00, 0x0F, 0x0F, 0x00, 0xF0, 0xFF, 0xFF, 0xC0, 0xC0, 0xFF,` | This line has bands 2 to 11 of the Sluice with a shut gate. |
| 41 | `0xFF, 0xC3, 0x00, 0x03, 0x03, 0x00, 0x00, 0x3F, 0x30, 0x00,` | This line has bands 0 to 9 of the Grotto with a shut lair. |
| 42 | `0xC0, 0xFF};` | This line has bands 10 and 11 of the Grotto with a shut lair. |
| 44 | `const unsigned char g_room_pf2[] = {` | The table `g_room_pf2`: Walls in columns 12 to 19 of each band. It never changes, so it lies in the ROM. |
| 45 | `0x0F, 0x0C, 0x00, 0x00, 0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00,` | This line has bands 0 to 9 of the Rocks. |
| 46 | `0x00, 0xFF, 0xFF, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00,` | This line has bands 10 and 11 of the Rocks and bands 0 to 7 of the Pier. |
| 47 | `0x30, 0x30, 0x00, 0x0F, 0xFF, 0xFF, 0x00, 0xFF, 0x00, 0x00,` | This line has bands 8 to 11 of the Pier and bands 0 to 5 of the Boathouse. |
| 48 | `0x00, 0x00, 0x03, 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00, 0xF0,` | This line has bands 6 to 11 of the Boathouse and bands 0 to 3 of the Tower. |
| 49 | `0xF0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x0F, 0x0F, 0x00,` | This line has bands 4 to 11 of the Tower and bands 0 and 1 of the Sluice. |
| 50 | `0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x0F,` | This line has bands 2 to 11 of the Sluice. |
| 51 | `0x0F, 0x00, 0x0C, 0x0C, 0x00, 0x00, 0x00, 0x00, 0x03, 0xF0,` | This line has bands 0 to 9 of the Cave. |
| 52 | `0xFC, 0xFF, 0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00,` | This line has bands 10 and 11 of the Cave and bands 0 to 7 of the Grotto. |
| 53 | `0x00, 0x30, 0x00, 0x0F, 0x0F, 0x00, 0x00, 0x03, 0x00, 0x00,` | This line has bands 8 to 11 of the Grotto and bands 0 to 5 of the Wreck. |
| 54 | `0x00, 0x00, 0x00, 0x3F, 0x00, 0xFF, 0xFF, 0x0C, 0x00, 0x00,` | This line has bands 6 to 11 of the Wreck and bands 0 to 3 of the Rocks with a shut door. |
| 55 | `0x00, 0xF0, 0xF0, 0x00, 0x00, 0x00, 0x00, 0xFF, 0x0F, 0x00,` | This line has bands 4 to 11 of the Rocks with a shut door and bands 0 and 1 of the Sluice with a shut gate. |
| 56 | `0x00, 0x0F, 0x0F, 0x00, 0x00, 0xFF, 0x5F, 0x00, 0x00, 0x0F,` | This line has bands 2 to 11 of the Sluice with a shut gate. |
| 57 | `0xFF, 0x03, 0x00, 0xC0, 0xC0, 0xC0, 0x00, 0x00, 0x00, 0x30,` | This line has bands 0 to 9 of the Grotto with a shut lair. |
| 58 | `0x00, 0xFF};` | This line has bands 10 and 11 of the Grotto with a shut lair. |
| 60 | `const unsigned char g_room_firsts[] =` | The table `g_room_firsts`: First wall table entry of each room. It never changes, so it lies in the ROM. |
| 61 | `{0x00, 0x0C, 0x18, 0x24, 0x30, 0x3C, 0x48, 0x54};` | The numbers in this line are for the Rocks: `0x00`, the Pier: `0x0C`, the Boathouse: `0x18`, the Tower: `0x24`, the Sluice: `0x30`, the Cave: `0x3C`, the Grotto: `0x48`, the Wreck: `0x54`. |
| 63 | `const unsigned char g_room_blocks[] =` | The table `g_room_blocks`: Column of the wall that closes one side, or 0. It never changes, so it lies in the ROM. |
| 64 | `{0x00, 0x99, 0x01, 0x00, 0x00, 0x01, 0x99, 0x00};` | The numbers in this line are for the Rocks: `0x00`, the Pier: `0x99`, the Boathouse: `0x01`, the Tower: `0x00`, the Sluice: `0x00`, the Cave: `0x01`, the Grotto: `0x99`, the Wreck: `0x00`. |
| 66 | `const unsigned char g_room_ground[] =` | The table `g_room_ground`: Ground color of each room. It never changes, so it lies in the ROM. |
| 67 | `{0xA0, 0x90, 0x20, 0x00, 0xB0, 0x00, 0x60, 0x80};` | The numbers in this line are for the Rocks: `0xA0`, the Pier: `0x90`, the Boathouse: `0x20`, the Tower: `0x00`, the Sluice: `0xB0`, the Cave: `0x00`, the Grotto: `0x60`, the Wreck: `0x80`. |
| 69 | `const unsigned char g_room_walls[] =` | The table `g_room_walls`: Wall color of each room. It never changes, so it lies in the ROM. |
| 70 | `{0x06, 0x24, 0x36, 0x0A, 0x08, 0x62, 0xC6, 0xF4};` | The numbers in this line are for the Rocks: `0x06`, the Pier: `0x24`, the Boathouse: `0x36`, the Tower: `0x0A`, the Sluice: `0x08`, the Cave: `0x62`, the Grotto: `0xC6`, the Wreck: `0xF4`. |
| 72 | `const unsigned char g_room_up[] =` | The table `g_room_up`: Room above each room. It never changes, so it lies in the ROM. |
| 73 | `{0x03, 0x00, 0x00, 0x00, 0x01, 0x04, 0x00, 0x06};` | The numbers in this line are for the Rocks: `0x03`, the Pier: `0x00`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x01`, the Cave: `0x04`, the Grotto: `0x00`, the Wreck: `0x06`. |
| 75 | `const unsigned char g_room_down[] =` | The table `g_room_down`: Room below each room. It never changes, so it lies in the ROM. |
| 76 | `{0x00, 0x04, 0x00, 0x00, 0x05, 0x00, 0x07, 0x00};` | The numbers in this line are for the Rocks: `0x00`, the Pier: `0x04`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x05`, the Cave: `0x00`, the Grotto: `0x07`, the Wreck: `0x00`. |
| 78 | `const unsigned char g_room_left[] =` | The table `g_room_left`: Room to the left of each room. It never changes, so it lies in the ROM. |
| 79 | `{0x02, 0x00, 0x00, 0x00, 0x00, 0x00, 0x05, 0x00};` | The numbers in this line are for the Rocks: `0x02`, the Pier: `0x00`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x00`, the Cave: `0x00`, the Grotto: `0x05`, the Wreck: `0x00`. |
| 81 | `const unsigned char g_room_right[] =` | The table `g_room_right`: Room to the right of each room. It never changes, so it lies in the ROM. |
| 82 | `{0x01, 0x00, 0x00, 0x00, 0x00, 0x06, 0x00, 0x00};` | The numbers in this line are for the Rocks: `0x01`, the Pier: `0x00`, the Boathouse: `0x00`, the Tower: `0x00`, the Sluice: `0x00`, the Cave: `0x06`, the Grotto: `0x00`, the Wreck: `0x00`. |

#### File: [`room_data.h`](0x0041_shots/room_data.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/* Made by pack_rooms.py from rooms.txt. Do not edit. */

#ifndef ROOM_DATA_H
#define ROOM_DATA_H

/** Number of the Rocks room. */
#define ROOM_ROCKS 0
/** Number of the Pier room. */
#define ROOM_PIER 1
/** Number of the Boathouse room. */
#define ROOM_BOATHOUSE 2
/** Number of the Tower room. */
#define ROOM_TOWER 3
/** Number of the Sluice room. */
#define ROOM_SLUICE 4
/** Number of the Cave room. */
#define ROOM_CAVE 5
/** Number of the Grotto room. */
#define ROOM_GROTTO 6
/** Number of the Wreck room. */
#define ROOM_WRECK 7
/** First wall entry of Rocks, gate shut. */
#define FIRST_ROCKS_SHUT 96
/** First wall entry of Sluice, gate shut. */
#define FIRST_SLUICE_SHUT 108
/** First wall entry of Grotto, gate shut. */
#define FIRST_GROTTO_SHUT 120

/** Walls in columns 0 to 3 of each band. */
extern const unsigned char g_room_pf0[];
/** Walls in columns 4 to 11 of each band. */
extern const unsigned char g_room_pf1[];
/** Walls in columns 12 to 19 of each band. */
extern const unsigned char g_room_pf2[];
/** First wall table entry of each room. */
extern const unsigned char g_room_firsts[];
/** Column of the wall that closes one side, or 0. */
extern const unsigned char g_room_blocks[];
/** Ground color of each room. */
extern const unsigned char g_room_ground[];
/** Wall color of each room. */
extern const unsigned char g_room_walls[];
/** Room above each room. */
extern const unsigned char g_room_up[];
/** Room below each room. */
extern const unsigned char g_room_down[];
/** Room to the left of each room. */
extern const unsigned char g_room_left[];
/** Room to the right of each room. */
extern const unsigned char g_room_right[];

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 9 | `#ifndef ROOM_DATA_H` | Reads the rest of the file only if `ROOM_DATA_H` is not known yet. So nothing is read twice. |
| 10 | `#define ROOM_DATA_H` | Remembers that this file was read. From now on, `ROOM_DATA_H` is known. |
| 13 | `#define ROOM_ROCKS 0` | From now on, `ROOM_ROCKS` means `0`. Number of the Rocks room. It needs no memory. |
| 15 | `#define ROOM_PIER 1` | From now on, `ROOM_PIER` means `1`. Number of the Pier room. It needs no memory. |
| 17 | `#define ROOM_BOATHOUSE 2` | From now on, `ROOM_BOATHOUSE` means `2`. Number of the Boathouse room. It needs no memory. |
| 19 | `#define ROOM_TOWER 3` | From now on, `ROOM_TOWER` means `3`. Number of the Tower room. It needs no memory. |
| 21 | `#define ROOM_SLUICE 4` | From now on, `ROOM_SLUICE` means `4`. Number of the Sluice room. It needs no memory. |
| 23 | `#define ROOM_CAVE 5` | From now on, `ROOM_CAVE` means `5`. Number of the Cave room. It needs no memory. |
| 25 | `#define ROOM_GROTTO 6` | From now on, `ROOM_GROTTO` means `6`. Number of the Grotto room. It needs no memory. |
| 27 | `#define ROOM_WRECK 7` | From now on, `ROOM_WRECK` means `7`. Number of the Wreck room. It needs no memory. |
| 29 | `#define FIRST_ROCKS_SHUT 96` | From now on, `FIRST_ROCKS_SHUT` means `96`. First wall entry of Rocks, gate shut. It needs no memory. |
| 31 | `#define FIRST_SLUICE_SHUT 108` | From now on, `FIRST_SLUICE_SHUT` means `108`. First wall entry of Sluice, gate shut. It needs no memory. |
| 33 | `#define FIRST_GROTTO_SHUT 120` | From now on, `FIRST_GROTTO_SHUT` means `120`. First wall entry of Grotto, gate shut. It needs no memory. |
| 36 | `extern const unsigned char g_room_pf0[];` | The table `g_room_pf0`: Walls in columns 0 to 3 of each band. It is made in another file. This line only says that it exists. |
| 38 | `extern const unsigned char g_room_pf1[];` | The table `g_room_pf1`: Walls in columns 4 to 11 of each band. It is made in another file. This line only says that it exists. |
| 40 | `extern const unsigned char g_room_pf2[];` | The table `g_room_pf2`: Walls in columns 12 to 19 of each band. It is made in another file. This line only says that it exists. |
| 42 | `extern const unsigned char g_room_firsts[];` | The table `g_room_firsts`: First wall table entry of each room. It is made in another file. This line only says that it exists. |
| 44 | `extern const unsigned char g_room_blocks[];` | The table `g_room_blocks`: Column of the wall that closes one side, or 0. It is made in another file. This line only says that it exists. |
| 46 | `extern const unsigned char g_room_ground[];` | The table `g_room_ground`: Ground color of each room. It is made in another file. This line only says that it exists. |
| 48 | `extern const unsigned char g_room_walls[];` | The table `g_room_walls`: Wall color of each room. It is made in another file. This line only says that it exists. |
| 50 | `extern const unsigned char g_room_up[];` | The table `g_room_up`: Room above each room. It is made in another file. This line only says that it exists. |
| 52 | `extern const unsigned char g_room_down[];` | The table `g_room_down`: Room below each room. It is made in another file. This line only says that it exists. |
| 54 | `extern const unsigned char g_room_left[];` | The table `g_room_left`: Room to the left of each room. It is made in another file. This line only says that it exists. |
| 56 | `extern const unsigned char g_room_right[];` | The table `g_room_right`: Room to the right of each room. It is made in another file. This line only says that it exists. |
| 58 | `#endif` | The end of `#ifndef`. |

#### File: [`sound.c`](0x0041_shots/sound.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "sound.h"
#include <atari2600.h>

/** Sound type of a pure tone. */
#define TONE_PURE 4
/** Loudest volume. */
#define VOLUME_MAX 15
/** Loudness of the song. */
#define VOLUME_SONG 10
/** Frames in the shortest note. */
#define BEAT 8
/** Notes in the song. */
#define SONG_NOTES 15

/** Frames until the sound ends. */
static unsigned char g_left;
/** Pitch of the sound. Higher numbers sound lower. */
static unsigned char g_pitch;
/** Added to the pitch every frame. */
static unsigned char g_slide;
/** Next note of the song. */
static unsigned char g_note;
/** Frames until the next note. */
static unsigned char g_note_left;

/** Type of each sound: tone, buzz or noise. */
static const unsigned char g_types[] = {1, 8, 6, 8, 7, 4, 4, 3};
/** First pitch of each sound. */
static const unsigned char g_pitches[] =
    {20, 2, 8, 4, 6, 30, 8, 30};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] =
    {0, 1, 1, 0, 1, 255, 1, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] =
    {16, 12, 16, 45, 24, 26, 18, 28};
/** Pitch of each note in the winning song. */
static const unsigned char g_notes[SONG_NOTES] = {29,
                                                  23,
                                                  19,
                                                  17,
                                                  19,
                                                  23,
                                                  22,
                                                  17,
                                                  19,
                                                  26,
                                                  23,
                                                  19,
                                                  15,
                                                  17,
                                                  14};
/** Length of each note in beats. */
static const unsigned char g_beats[SONG_NOTES] =
    {2, 1, 1, 3, 1, 2, 1, 1, 4, 1, 1, 2, 1, 1, 8};

void SoundInit(void) {
    g_left = 0;
    g_note = SONG_NOTES;
    g_note_left = 0;
}

void __fastcall__ SoundPlay(unsigned char sound) {
    TIA.audc0 = g_types[sound];
    g_pitch = g_pitches[sound];
    g_slide = g_slides[sound];
    g_left = g_lengths[sound];
}

void SoundPlaySong(void) {
    TIA.audc1 = TONE_PURE;
    g_note = 0;
    g_note_left = 0;
}

/**
 * @brief Plays one frame of the winning song.
 */
static void UpdateSong(void) {
    if (g_note_left) {
        --g_note_left;
        /* A short gap keeps equal notes apart. */
        if (g_note_left == 1)
            TIA.audv1 = 0;
        return;
    }
    if (g_note == SONG_NOTES) {
        TIA.audv1 = 0;
        return;
    }
    TIA.audf1 = g_notes[g_note];
    TIA.audv1 = VOLUME_SONG;
    g_note_left = g_beats[g_note] * BEAT;
    ++g_note;
}

void SoundUpdate(void) {
    UpdateSong();
    /* The volume is the time left, so sounds fade out. */
    TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;
    if (g_left) {
        --g_left;
        TIA.audf0 = g_pitch;
        g_pitch += g_slide;
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 11 | `#define TONE_PURE 4` | From now on, `TONE_PURE` means `4`. Sound type of a pure tone. It needs no memory. |
| 13 | `#define VOLUME_MAX 15` | From now on, `VOLUME_MAX` means `15`. Loudest volume. It needs no memory. |
| 15 | `#define VOLUME_SONG 10` | From now on, `VOLUME_SONG` means `10`. Loudness of the song. It needs no memory. |
| 17 | `#define BEAT 8` | From now on, `BEAT` means `8`. Frames in the shortest note. It needs no memory. |
| 19 | `#define SONG_NOTES 15` | From now on, `SONG_NOTES` means `15`. Notes in the song. It needs no memory. |
| 22 | `static unsigned char g_left;` | The variable `g_left`: Frames until the sound ends. It lies in the RAM. Only this file can use it. |
| 24 | `static unsigned char g_pitch;` | The variable `g_pitch`: Pitch of the sound. It lies in the RAM. Only this file can use it. |
| 26 | `static unsigned char g_slide;` | The variable `g_slide`: Added to the pitch every frame. It lies in the RAM. Only this file can use it. |
| 28 | `static unsigned char g_note;` | The variable `g_note`: Next note of the song. It lies in the RAM. Only this file can use it. |
| 30 | `static unsigned char g_note_left;` | The variable `g_note_left`: Frames until the next note. It lies in the RAM. Only this file can use it. |
| 33 | `static const unsigned char g_types[] = {1, 8, 6, 8, 7, 4, 4, 3};` | The table `g_types`: Type of each sound: tone, buzz or noise. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the blast: `1`, the spit: `8`, a hit eel: `6`, a dying eel: `8`, a hit keeper: `7`, picking up: `4`, dropping: `4`, a gate: `3`. |
| 35 | `static const unsigned char g_pitches[] =` | The table `g_pitches`: First pitch of each sound. It never changes, so it lies in the ROM. Only this file can use it. |
| 36 | `{20, 2, 8, 4, 6, 30, 8, 30};` | The numbers in this line are for the blast: `20`, the spit: `2`, a hit eel: `8`, a dying eel: `4`, a hit keeper: `6`, picking up: `30`, dropping: `8`, a gate: `30`. |
| 38 | `static const unsigned char g_slides[] =` | The table `g_slides`: Pitch change of each sound. It never changes, so it lies in the ROM. Only this file can use it. |
| 39 | `{0, 1, 1, 0, 1, 255, 1, 255};` | The numbers in this line are for the blast: `0`, the spit: `1`, a hit eel: `1`, a dying eel: `0`, a hit keeper: `1`, picking up: `255`, dropping: `1`, a gate: `255`. |
| 41 | `static const unsigned char g_lengths[] =` | The table `g_lengths`: Length of each sound in frames. It never changes, so it lies in the ROM. Only this file can use it. |
| 42 | `{16, 12, 16, 45, 24, 26, 18, 28};` | The numbers in this line are for the blast: `16`, the spit: `12`, a hit eel: `16`, a dying eel: `45`, a hit keeper: `24`, picking up: `26`, dropping: `18`, a gate: `28`. |
| 44 | `static const unsigned char g_notes[SONG_NOTES] = {29,` | The table `g_notes`: Pitch of each note in the winning song. It never changes, so it lies in the ROM. Only this file can use it. This is the number for note 1: `29`. |
| 45 | `23,` | This is the number for note 2: `23`. |
| 46 | `19,` | This is the number for note 3: `19`. |
| 47 | `17,` | This is the number for note 4: `17`. |
| 48 | `19,` | This is the number for note 5: `19`. |
| 49 | `23,` | This is the number for note 6: `23`. |
| 50 | `22,` | This is the number for note 7: `22`. |
| 51 | `17,` | This is the number for note 8: `17`. |
| 52 | `19,` | This is the number for note 9: `19`. |
| 53 | `26,` | This is the number for note 10: `26`. |
| 54 | `23,` | This is the number for note 11: `23`. |
| 55 | `19,` | This is the number for note 12: `19`. |
| 56 | `15,` | This is the number for note 13: `15`. |
| 57 | `17,` | This is the number for note 14: `17`. |
| 58 | `14};` | This is the number for note 15: `14`. |
| 60 | `static const unsigned char g_beats[SONG_NOTES] =` | The table `g_beats`: Length of each note in beats. It never changes, so it lies in the ROM. Only this file can use it. |
| 61 | `{2, 1, 1, 3, 1, 2, 1, 1, 4, 1, 1, 2, 1, 1, 8};` | The numbers in this line are for note 1: `2`, note 2: `1`, note 3: `1`, note 4: `3`, note 5: `1`, note 6: `2`, note 7: `1`, note 8: `1`, note 9: `4`, note 10: `1`, note 11: `1`, note 12: `2`, note 13: `1`, note 14: `1`, note 15: `8`. |
| 63 | `void SoundInit(void) {` | The function `SoundInit` begins here. Stops all sound. |
| 64 | `g_left = 0;` | Puts `0` into `g_left`. `g_left`: Frames until the sound ends. |
| 65 | `g_note = SONG_NOTES;` | Puts `SONG_NOTES` into `g_note`. `g_note`: Next note of the song. `SONG_NOTES` is `15`: Notes in the song. |
| 66 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note. |
| 67 | `}` | The end of the function `SoundInit`. |
| 69 | `void __fastcall__ SoundPlay(unsigned char sound) {` | The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_BLAST. |
| 70 | `TIA.audc0 = g_types[sound];` | Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise. |
| 71 | `g_pitch = g_pitches[sound];` | Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound. |
| 72 | `g_slide = g_slides[sound];` | Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound. |
| 73 | `g_left = g_lengths[sound];` | Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames. |
| 74 | `}` | The end of the function `SoundPlay`. |
| 76 | `void SoundPlaySong(void) {` | The function `SoundPlaySong` begins here. Starts the winning song. |
| 77 | `TIA.audc1 = TONE_PURE;` | Puts `TONE_PURE` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_PURE` is `4`: Sound type of a pure tone. |
| 78 | `g_note = 0;` | Puts `0` into `g_note`. `g_note`: Next note of the song. |
| 79 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note. |
| 80 | `}` | The end of the function `SoundPlaySong`. |
| 85 | `static void UpdateSong(void) {` | The function `UpdateSong` begins here. Plays one frame of the winning song. |
| 86 | `if (g_note_left) {` | Is `g_note_left` true? Then the next part runs. `g_note_left`: Frames until the next note. |
| 87 | `--g_note_left;` | Takes 1 away from `g_note_left`. `g_note_left`: Frames until the next note. |
| 89 | `if (g_note_left == 1)` | Is `g_note_left == 1` true? Then the next part runs. `g_note_left`: Frames until the next note. `==` asks if both sides are the same. The comment above it says why: A short gap keeps equal notes apart. |
| 90 | `TIA.audv1 = 0;` | Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. |
| 91 | `return;` | Leaves the function now. |
| 92 | `}` | The end of this part. |
| 93 | `if (g_note == SONG_NOTES) {` | Is `g_note == SONG_NOTES` true? Then the next part runs. `g_note`: Next note of the song. `SONG_NOTES` is `15`: Notes in the song. `==` asks if both sides are the same. |
| 94 | `TIA.audv1 = 0;` | Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. |
| 95 | `return;` | Leaves the function now. |
| 96 | `}` | The end of this part. |
| 97 | `TIA.audf1 = g_notes[g_note];` | Puts `g_notes[g_note]` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice. `g_notes`: Pitch of each note in the winning song. `g_note`: Next note of the song. |
| 98 | `TIA.audv1 = VOLUME_SONG;` | Puts `VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `VOLUME_SONG` is `10`: Loudness of the song. |
| 99 | `g_note_left = g_beats[g_note] * BEAT;` | Puts `g_beats[g_note] * BEAT` into `g_note_left`. `g_note_left`: Frames until the next note. `g_beats`: Length of each note in beats. `g_note`: Next note of the song. `BEAT` is `8`: Frames in the shortest note. |
| 100 | `++g_note;` | Adds 1 to `g_note`. `g_note`: Next note of the song. |
| 101 | `}` | The end of the function `UpdateSong`. |
| 103 | `void SoundUpdate(void) {` | The function `SoundUpdate` begins here. Plays one frame of the sound and the song. |
| 104 | `UpdateSong();` | Calls the function `UpdateSong`: Plays one frame of the winning song. After that, the program goes on here. |
| 106 | `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;` | Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. The comment above it says why: The volume is the time left, so sounds fade out. |
| 107 | `if (g_left) {` | Is `g_left` true? Then the next part runs. `g_left`: Frames until the sound ends. |
| 108 | `--g_left;` | Takes 1 away from `g_left`. `g_left`: Frames until the sound ends. |
| 109 | `TIA.audf0 = g_pitch;` | Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound. |
| 110 | `g_pitch += g_slide;` | Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame. |
| 111 | `}` | The end of this part. |
| 112 | `}` | The end of the function `SoundUpdate`. |

#### File: [`sound.h`](0x0041_shots/sound.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SOUND_H
#define SOUND_H

/** Foghorn blast. */
#define SOUND_BLAST 0
/** Eel spitting. */
#define SOUND_SPIT 1
/** Eel hit by a blast. */
#define SOUND_EEL_HIT 2
/** Eel dying. */
#define SOUND_EEL_DIES 3
/** Keeper hit or bitten. */
#define SOUND_KEEPER_HIT 4
/** Item picked up. */
#define SOUND_PICK_UP 5
/** Item dropped. */
#define SOUND_DROP 6
/** Gate opening. */
#define SOUND_GATE 7

/**
 * @brief Stops all sound.
 */
void SoundInit(void);

/**
 * @brief Starts a sound, in place of the one playing.
 * @param sound Number of the sound, such as SOUND_BLAST.
 */
void __fastcall__ SoundPlay(unsigned char sound);

/**
 * @brief Starts the winning song.
 */
void SoundPlaySong(void);

/**
 * @brief Plays one frame of the sound and the song.
 */
void SoundUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SOUND_H` | Reads the rest of the file only if `SOUND_H` is not known yet. So nothing is read twice. |
| 8 | `#define SOUND_H` | Remembers that this file was read. From now on, `SOUND_H` is known. |
| 11 | `#define SOUND_BLAST 0` | From now on, `SOUND_BLAST` means `0`. Foghorn blast. It needs no memory. |
| 13 | `#define SOUND_SPIT 1` | From now on, `SOUND_SPIT` means `1`. Eel spitting. It needs no memory. |
| 15 | `#define SOUND_EEL_HIT 2` | From now on, `SOUND_EEL_HIT` means `2`. Eel hit by a blast. It needs no memory. |
| 17 | `#define SOUND_EEL_DIES 3` | From now on, `SOUND_EEL_DIES` means `3`. Eel dying. It needs no memory. |
| 19 | `#define SOUND_KEEPER_HIT 4` | From now on, `SOUND_KEEPER_HIT` means `4`. Keeper hit or bitten. It needs no memory. |
| 21 | `#define SOUND_PICK_UP 5` | From now on, `SOUND_PICK_UP` means `5`. Item picked up. It needs no memory. |
| 23 | `#define SOUND_DROP 6` | From now on, `SOUND_DROP` means `6`. Item dropped. It needs no memory. |
| 25 | `#define SOUND_GATE 7` | From now on, `SOUND_GATE` means `7`. Gate opening. It needs no memory. |
| 30 | `void SoundInit(void);` | Says that there is a function `SoundInit`. Its code is in another file. Stops all sound. |
| 36 | `void __fastcall__ SoundPlay(unsigned char sound);` | Says that there is a function `SoundPlay`. Its code is in another file. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_BLAST. |
| 41 | `void SoundPlaySong(void);` | Says that there is a function `SoundPlaySong`. Its code is in another file. Starts the winning song. |
| 46 | `void SoundUpdate(void);` | Says that there is a function `SoundUpdate`. Its code is in another file. Plays one frame of the sound and the song. |
| 48 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f6de  main
```

### `main` in `main.c`

#### Step 1 of 132, `main.c` line 51: `StartGame();`

```text
> stepWhile pc!=f6b9      frame 0  line 37  cycle 21
F6DE  jsr StartGame
A=F0  X=00  Y=00  SP=FB  PC=F6B9
$80  00 00 F0 00 00 00 00 00   00 00 D8 FD 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*E0*F6 16 F0
```

- **What:** Calls the function `StartGame`: Starts a new game. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `StartGame` in `main.c`

#### Step 2 of 132, `main.c` line 26: `RoomInit();`

```text
> stepWhile pc!=f705      frame 0  line 37  cycle 27
F6B9  jsr RoomInit
A=F0  X=00  Y=00  SP=F9  PC=F705
$80  00 00 F0 00 00 00 00 00   00 00 D8 FD 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*BB*F6 E0 F6 16 F0
```

- **What:** Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6bc` to go on.

#### Step 3 of 132, `main.c` line 27: `KeeperInit();`

```text
> stepWhile pc!=f580      frame 0  line 38  cycle 73
F6BC  jsr KeeperInit
A=00  X=00  Y=00  SP=F9  PC=F580
$80  00 00 F0 00 00 00 00 00   00 00 D8 FD 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7*BE F6 E0 F6 16 F0
```

- **What:** Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6bf` to go on.

#### Step 4 of 132, `main.c` line 28: `ItemInit();`

```text
> stepWhile pc!=f348      frame 0  line 39  cycle 31
F6BF  jsr ItemInit
A=20  X=00  Y=00  SP=F9  PC=F348
$80  00 00 F0 00 00 00 00 00   00 00 D8 FD 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7*C1 F6 E0 F6 16 F0
```

- **What:** Calls the function `ItemInit`: Puts every item at its start position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6c2` to go on.

#### Step 5 of 132, `main.c` line 29: `GateInit();`

```text
> stepWhile pc!=f298      frame 0  line 46  cycle 25
F6C2  jsr GateInit
A=01  X=00  Y=00  SP=F9  PC=F298
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7*C4 F6 E0 F6 16 F0
```

- **What:** Calls the function `GateInit`: Shuts the sluice, the tower door and the lair. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6c5` to go on.

#### Step 6 of 132, `main.c` line 30: `EelInit();`

```text
> stepWhile pc!=f0ac      frame 0  line 46  cycle 51
F6C5  jsr EelInit
A=00  X=00  Y=00  SP=F9  PC=F0AC
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7*C7 F6 E0 F6 16 F0
```

- **What:** Calls the function `EelInit`: Brings the eel to life. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `EelInit` in `eel.c`

#### Step 7 of 132, `eel.c` line 158: `g_eel_health = HEALTH;`

```text
> stepWhile pc!=f0b1      frame 0  line 46  cycle 57
F0AC  lda #$03
F0AE  sta g_eel_health
A=03  X=00  Y=00  SP=F9  PC=F0B1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00*03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 C7 F6 E0 F6 16 F0
```

- **What:** Puts `HEALTH` into `g_eel_health`. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `HEALTH` is `3`: Hits that kill the eel.
- **RAM:** `g_eel_health` at `$A2` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 8 of 132, `eel.c` line 159: `g_flash = 0;`

```text
> stepWhile pc!=f0b6      frame 0  line 46  cycle 63
F0B1  lda #$00
F0B3  sta g_flash
A=00  X=00  Y=00  SP=F9  PC=F0B6
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 C7 F6 E0 F6 16 F0
```

- **What:** Puts `0` into `g_flash`. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 9 of 132, `eel.c` line 160: `ShotClear();`

```text
> stepWhile pc!=f7d2      frame 0  line 46  cycle 66
F0B6  jmp ShotClear
A=00  X=00  Y=00  SP=F9  PC=F7D2
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 C7 F6 E0 F6 16 F0
```

- **What:** Calls the function `ShotClear`: Removes both shots. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6c8` to go on.

#### Step 10 of 132, `main.c` line 31: `SoundInit();`

```text
> stepWhile pc!=f90b      frame 0  line 47  cycle 9
F6C8  jmp SoundInit
A=C8  X=00  Y=00  SP=FB  PC=F90B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 C7 F6 E0 F6 16 F0
```

- **What:** Calls the function `SoundInit`: Stops all sound. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6e1` to go on.

#### Step 11 of 132, `main.c` line 53: `FrameBegin();`

```text
> stepWhile pc!=f269      frame 0  line 47  cycle 39
F6E1  jsr FrameBegin
A=00  X=00  Y=00  SP=FB  PC=F269
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 C7 F6*E3 F6 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f6e4` to go on.

#### Step 12 of 132, `main.c` line 54: `SoundUpdate();`

```text
> stepWhile pc!=f959      frame 1  line 0  cycle 21
F6E4  jsr SoundUpdate
A=2A  X=00  Y=00  SP=FB  PC=F959
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 C7 F6*E6 F6 16 F0
```

- **What:** Calls the function `SoundUpdate`: Plays one frame of the sound and the song. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f6e7` to go on.

#### Step 13 of 132, `main.c` line 55: `ShotUpdate();`

```text
> stepWhile pc!=f826      frame 1  line 1  cycle 12
F6E7  jsr ShotUpdate
A=00  X=00  Y=00  SP=FB  PC=F826
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7 5B F9*E9 F6 16 F0
```

- **What:** Calls the function `ShotUpdate`: Moves both shots and checks what they hit. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

### `ShotUpdate` in `shot.c`

#### Step 14 of 132, `shot.c` line 114: `Fly(SHOT_BLAST);`

```text
> stepWhile pc!=f836      frame 1  line 1  cycle 20
F826  lda #$00
F828  jsr Fly
A=00  X=00  Y=00  SP=F9  PC=F836
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   10 F7*2A*F8 E9 F6 16 F0
```

- **What:** Calls the function `Fly`: Moves one shot and removes it at the screen edge. It gets `SHOT_BLAST`. After that, the program goes on here. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

### `Fly` in `shot.c`

#### Step 15 of 132, `shot.c` line 62: `static void Fly(unsigned char i) {`

```text
> stepWhile pc!=f839      frame 1  line 1  cycle 50
F836  jsr pusha
FB4E  ldy c_sp
FB50  beq $fb59
FB52  dec c_sp
FB54  ldy #$00
FB56  sta (c_sp),y
FB58  rts
A=00  X=00  Y=00  SP=F9  PC=F839
$80  00 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *38*F8 2A F8 E9 F6 16 F0
```

- **What:** The function `Fly` begins here. Moves one shot and removes it at the screen edge. It gets the number `i`: Shot to move.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 82.

#### Step 16 of 132, `shot.c` line 63: `if (g_shot_ys[i] == ROW_NONE)`

```text
> stepWhile pc!=f843      frame 1  line 1  cycle 65
F839  ldy #$00
F83B  lda (c_sp),y
F83D  tay
F83E  lda g_shot_ys,y
F841  cmp #$c8
A=C8  X=00  Y=00  SP=F9  PC=F843
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   38 F8 2A F8 E9 F6 16 F0
```

- **What:** Is `g_shot_ys[i] == ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 127.

#### Step 17 of 132, `shot.c` line 64: `return;`

```text
> stepWhile pc!=f892      frame 1  line 1  cycle 68
F843  beq $f892
A=C8  X=00  Y=00  SP=F9  PC=F892
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   38 F8 2A F8 E9 F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 136.

#### Step 18 of 132, `shot.c` line 72: `}`

```text
> stepWhile pc!=f82b      frame 1  line 2  cycle 9
F892  jmp incsp1
FB17  inc c_sp
FB19  bne $fb1d
FB1D  rts
A=C8  X=00  Y=00  SP=FB  PC=F82B
$80  00 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   38 F8 2A F8 E9 F6 16 F0
```

- **What:** The end of the function `Fly`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 2 after the vertical sync, in the dark part at the left.

#### Step 19 of 132, `shot.c` line 115: `Fly(SHOT_SPIT);`

```text
> stepWhile pc!=f836      frame 1  line 2  cycle 17
F82B  lda #$01
F82D  jsr Fly
A=01  X=00  Y=00  SP=F9  PC=F836
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   38 F8*2F F8 E9 F6 16 F0
```

- **What:** Calls the function `Fly`: Moves one shot and removes it at the screen edge. It gets `SHOT_SPIT`. After that, the program goes on here. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 2 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f830` to go on.

#### Step 20 of 132, `shot.c` line 116: `CheckSpit();`

```text
> stepWhile pc!=f8c5      frame 1  line 3  cycle 12
F830  jsr CheckSpit
A=C8  X=00  Y=01  SP=F9  PC=F8C5
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8*32 F8 E9 F6 16 F0
```

- **What:** Calls the function `CheckSpit`: Checks if the spit hits a rock or the keeper. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

### `CheckSpit` in `shot.c`

#### Step 21 of 132, `shot.c` line 96: `if (g_shot_ys[SHOT_SPIT] == ROW_NONE)`

```text
> stepWhile pc!=f8ca      frame 1  line 3  cycle 18
F8C5  lda g_shot_ys+1
F8C8  cmp #$c8
A=C8  X=00  Y=01  SP=F9  PC=F8CA
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Is `g_shot_ys[SHOT_SPIT] == ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

#### Step 22 of 132, `shot.c` line 97: `return;`

```text
> stepWhile pc!=f90a      frame 1  line 3  cycle 22
F8CA  beq $f90a
A=C8  X=00  Y=01  SP=F9  PC=F90A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

#### Step 23 of 132, `shot.c` line 111: `}`

```text
> stepWhile pc!=f833      frame 1  line 3  cycle 28
F90A  rts
A=C8  X=00  Y=01  SP=FB  PC=F833
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** The end of the function `CheckSpit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 16.

#### Step 24 of 132, `shot.c` line 117: `CheckBlast();`

```text
> stepWhile pc!=f895      frame 1  line 3  cycle 31
F833  jmp CheckBlast
A=C8  X=00  Y=01  SP=FB  PC=F895
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 00 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Calls the function `CheckBlast`: Checks if the blast hits the eel. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 25.

### `CheckBlast` in `shot.c`

#### Step 25 of 132, `shot.c` line 78: `unsigned char gap = g_shot_ys[SHOT_BLAST] - g_eel_y;`

```text
> stepWhile pc!=f89f      frame 1  line 3  cycle 45
F895  lda g_shot_ys
F898  sec
F899  sbc g_eel_y
F89C  sta M0001
A=C8  X=00  Y=01  SP=FB  PC=F89F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00*C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Makes a small variable `gap` for this function only, and puts `g_shot_ys[SHOT_BLAST] - g_eel_y` into it. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_eel_y`: Top row.
- **RAM:** `M0001` at `$D4` was 0 and is now **200**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 67.

#### Step 26 of 132, `shot.c` line 79: `if (gap > HIT_ROWS)`

```text
> stepWhile pc!=f8a1      frame 1  line 3  cycle 47
F89F  cmp #$08
A=C8  X=00  Y=01  SP=FB  PC=F8A1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Is `gap > HIT_ROWS` true? Then the next part runs. `HIT_ROWS` is `7`: Last row of a target that can be hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 73.

#### Step 27 of 132, `shot.c` line 80: `return;`

```text
> stepWhile pc!=f8c4      frame 1  line 3  cycle 50
F8A1  bcs $f8c4
A=C8  X=00  Y=01  SP=FB  PC=F8C4
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 82.

#### Step 28 of 132, `shot.c` line 87: `}`

```text
> stepWhile pc!=f6ea      frame 1  line 3  cycle 56
F8C4  rts
A=C8  X=00  Y=01  SP=FD  PC=F6EA
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** The end of the function `CheckBlast`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 100.

#### Step 29 of 132, `main.c` line 56: `GateUpdate();`

```text
> stepWhile pc!=f2a4      frame 1  line 3  cycle 62
F6EA  jsr GateUpdate
A=C8  X=00  Y=01  SP=FB  PC=F2A4
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8*EC F6 16 F0
```

- **What:** Calls the function `GateUpdate`: Opens a gate when the keeper has earned it. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 118.

The program runs through lines that you know. Type `stepWhile pc!=f6ed` to go on.

#### Step 30 of 132, `main.c` line 57: `ItemUpdate();`

```text
> stepWhile pc!=f3af      frame 1  line 7  cycle 42
F6ED  jsr ItemUpdate
A=03  X=00  Y=02  SP=FB  PC=F3AF
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2*EF F6 16 F0
```

- **What:** Calls the function `ItemUpdate`: Picks up, carries, drops and shows items. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 58.

### `UseButton` in `item.c`

The program runs through lines that you know. Type `stepWhile pc!=f428` to go on.

#### Step 31 of 132, `item.c` line 113: `if (TIA.inpt4 & BUTTON_UP) {`

```text
> stepWhile pc!=f42e      frame 1  line 7  cycle 55
F428  lda inpt4
F42A  and #$80
F42C  beq $f434
A=80  X=00  Y=02  SP=F9  PC=F42E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 EF F6 16 F0
```

- **What:** Is `TIA.inpt4 & BUTTON_UP` true? Then the next part runs. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 97.

#### Step 32 of 132, `item.c` line 114: `g_button_down = 0;`

```text
> stepWhile pc!=f433      frame 1  line 7  cycle 61
F42E  lda #$00
F430  sta g_button_down
A=00  X=00  Y=02  SP=F9  PC=F433
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 EF F6 16 F0
```

- **What:** Puts `0` into `g_button_down`. `g_button_down`: Whether the button was already down.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 115.

#### Step 33 of 132, `item.c` line 115: `return;`

```text
> stepWhile pc!=f3b2      frame 1  line 7  cycle 67
F433  rts
A=00  X=00  Y=02  SP=FB  PC=F3B2
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 EF F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 133.

The program runs through lines that you know. Type `stepWhile pc!=f6f0` to go on.

#### Step 34 of 132, `main.c` line 58: `KernelPlaceSprites();`

```text
> stepWhile pc!=f9c1      frame 1  line 13  cycle 16
F6F0  jsr KernelPlaceSprites
A=06  X=00  Y=00  SP=FB  PC=F9C1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3*F2 F6 16 F0
```

- **What:** Calls the function `KernelPlaceSprites`: Moves the sprites, shots and side wall into place. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 13 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f6f3` to go on.

#### Step 35 of 132, `main.c` line 59: `FrameWaitVisible();`

```text
> stepWhile pc!=f27f      frame 1  line 19  cycle 15
F6F3  jsr FrameWaitVisible
A=50  X=00  Y=00  SP=FB  PC=F27F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 EB F9*F5 F6 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 19 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f6f6` to go on.

#### Step 36 of 132, `main.c` line 60: `KernelDraw();`

```text
> stepWhile pc!=fa05      frame 1  line 36  cycle 12
F6F6  jsr KernelDraw
A=00  X=00  Y=00  SP=FB  PC=FA05
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2*F8 F6 16 F0
```

- **What:** Calls the function `KernelDraw`: Draws the room, sprites, shots and carried item. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f6f9` to go on.

#### Step 37 of 132, `main.c` line 61: `FrameBeginOverscan();`

```text
> stepWhile pc!=f287      frame 2  line 178  cycle 34
F6F9  jsr FrameBeginOverscan
A=00  X=5F  Y=27  SP=FB  PC=F287
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2*FB F6 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 34.

The program runs through lines that you know. Type `stepWhile pc!=f6fc` to go on.

#### Step 38 of 132, `main.c` line 62: `UpdateGame();`

```text
> stepWhile pc!=f6cb      frame 2  line 178  cycle 52
F6FC  jsr UpdateGame
A=22  X=5F  Y=27  SP=FB  PC=F6CB
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2*FE F6 16 F0
```

- **What:** Calls the function `UpdateGame`: Runs the game logic that fits in overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 88.

### `EelUpdate` in `eel.c`

The program runs through lines that you know. Type `stepWhile pc!=f0b9` to go on.

#### Step 39 of 132, `eel.c` line 181: `if (g_room != ROOM_GROTTO) {`

```text
> stepWhile pc!=f0c0      frame 2  line 180  cycle 4
F0B9  lda g_room
F0BC  cmp #$06
F0BE  beq $f0cd
A=00  X=5F  Y=27  SP=FB  PC=F0C0
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 DA F6 FE F6 16 F0
```

- **What:** Is `g_room != ROOM_GROTTO` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 40 of 132, `eel.c` line 183: `g_eel_x = HOME_X;`

```text
> stepWhile pc!=f0c5      frame 2  line 180  cycle 10
F0C0  lda #$48
F0C2  sta g_eel_x
A=48  X=5F  Y=27  SP=FB  PC=F0C5
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*48
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 DA F6 FE F6 16 F0
```

- **What:** Puts `HOME_X` into `g_eel_x`. `g_eel_x`: Left edge in pixels. `HOME_X` is `72`: Start column, above the way down to the Wreck.
- **RAM:** `g_eel_x` at `$9F` was 0 and is now **72**.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 41 of 132, `eel.c` line 184: `g_eel_y = HOME_Y;`

```text
> stepWhile pc!=f0ca      frame 2  line 180  cycle 16
F0C5  lda #$40
F0C7  sta g_eel_y
A=40  X=5F  Y=27  SP=FB  PC=F0CA
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0 *40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 DA F6 FE F6 16 F0
```

- **What:** Puts `HOME_Y` into `g_eel_y`. `g_eel_y`: Top row. `HOME_Y` is `64`: Start row.
- **RAM:** `g_eel_y` at `$A0` was 0 and is now **64**.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 42 of 132, `eel.c` line 185: `ShotClear();`

```text
> stepWhile pc!=f7d2      frame 2  line 180  cycle 19
F0CA  jmp ShotClear
A=40  X=5F  Y=27  SP=FB  PC=F7D2
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 DA F6 FE F6 16 F0
```

- **What:** Calls the function `ShotClear`: Removes both shots. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f6ff` to go on.

#### Step 43 of 132, `main.c` line 63: `FrameWaitEnd();`

```text
> stepWhile pc!=f28d      frame 2  line 180  cycle 41
F6FF  jsr FrameWaitEnd
A=C8  X=5F  Y=27  SP=FB  PC=F28D
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 DA F6*01*F7 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 55.

The program runs through lines that you know. Type `stepWhile pc!=f702` to go on.

#### Step 44 of 132, `main.c` line 64: `}`

```text
> stepWhile pc!=f6e1      frame 2  line 207  cycle 34
F702  jmp $f6e1
A=80  X=5F  Y=27  SP=FD  PC=F6E1
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 DA F6 01 F7 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 207 after the vertical sync, at pixel 34.

---

**Stand in the Grotto with the foghorn, to the left of the eel, and press the button.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> joy0Fire 0  button is held
> ram $c8 #6  g_room = 6
> ram $c9 #72  g_room_first = 72
> ram $ad #1  g_item_held = 1
> ram $c5 #30  g_keeper_x = 30
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f434  here the steps begin
```

#### Step 45 of 132, `item.c` line 117: `if (g_button_down)`

```text
> stepWhile pc!=f437      frame 3  line 7  cycle 67
F434  lda g_button_down
A=00  X=00  Y=02  SP=F9  PC=F437
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** Is `g_button_down` true? Then the next part runs. `g_button_down`: Whether the button was already down.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 133.

#### Step 46 of 132, `item.c` line 118: `return;`

```text
> stepWhile pc!=f439      frame 3  line 7  cycle 69
F437  bne $f476
A=00  X=00  Y=02  SP=F9  PC=F439
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 139.

#### Step 47 of 132, `item.c` line 119: `g_button_down = 1;`

```text
> stepWhile pc!=f43e      frame 3  line 7  cycle 75
F439  lda #$01
F43B  sta g_button_down
A=01  X=00  Y=02  SP=F9  PC=F43E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0 *01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** Puts `1` into `g_button_down`. `g_button_down`: Whether the button was already down.
- **RAM:** `g_button_down` at `$C0` was 0 and is now **1**.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 157.

#### Step 48 of 132, `item.c` line 120: `if (g_item_held == ITEM_NONE) {`

```text
> stepWhile pc!=f454      frame 3  line 8  cycle 8
F43E  lda g_item_held
F441  cmp #$04
F443  bne $f454
A=01  X=00  Y=02  SP=F9  PC=F454
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** Is `g_item_held == ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 49 of 132, `item.c` line 124: `} else if (g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f45b      frame 3  line 8  cycle 16
F454  lda g_item_held
F457  cmp #$01
F459  bne $f46c
A=01  X=00  Y=02  SP=F9  PC=F45B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 50 of 132, `item.c` line 125: `} else if (g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f467      frame 3  line 8  cycle 30
F45B  lda g_room
F45E  cmp #$06
F460  bne $f46c
F462  lda g_eel_health
F465  beq $f46c
A=03  X=00  Y=02  SP=F9  PC=F467
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 22.

#### Step 51 of 132, `item.c` line 126: `ShotFire(SHOT_BLAST);`

```text
> stepWhile pc!=f7db      frame 3  line 8  cycle 35
F467  lda #$00
F469  jmp ShotFire
A=00  X=00  Y=02  SP=F9  PC=F7DB
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 EF F6 16 F0
```

- **What:** Calls the function `ShotFire`: Fires a shot, unless that one is still flying. It gets `SHOT_BLAST`. After that, the program goes on here. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 37.

### `ShotFire` in `shot.c`

#### Step 52 of 132, `shot.c` line 42: `void __fastcall__ ShotFire(unsigned char shot) {`

```text
> stepWhile pc!=f7de      frame 3  line 8  cycle 65
F7DB  jsr pusha
FB4E  ldy c_sp
FB50  beq $fb59
FB52  dec c_sp
FB54  ldy #$00
FB56  sta (c_sp),y
FB58  rts
A=00  X=00  Y=00  SP=F9  PC=F7DE
$80  27 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*00   00 00 00 00 00 00 00 00  *DD*F7 B1 F3 EF F6 16 F0
```

- **What:** The function `ShotFire` begins here. Fires a shot, unless that one is still flying. It gets the number `shot`: SHOT_BLAST or SHOT_SPIT.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 127.

#### Step 53 of 132, `shot.c` line 43: `if (g_shot_ys[shot] != ROW_NONE)`

```text
> stepWhile pc!=f7e8      frame 3  line 9  cycle 4
F7DE  ldy #$00
F7E0  lda (c_sp),y
F7E2  tay
F7E3  lda g_shot_ys,y
F7E6  cmp #$c8
A=C8  X=00  Y=00  SP=F9  PC=F7E8
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Is `g_shot_ys[shot] != ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 54 of 132, `shot.c` line 44: `return;`

```text
> stepWhile pc!=f7ea      frame 3  line 9  cycle 6
F7E8  bne $f823
A=C8  X=00  Y=00  SP=F9  PC=F7EA
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 55 of 132, `shot.c` line 45: `if (shot == SHOT_BLAST) {`

```text
> stepWhile pc!=f7f0      frame 3  line 9  cycle 15
F7EA  ldy #$00
F7EC  lda (c_sp),y
F7EE  bne $f809
A=00  X=00  Y=00  SP=F9  PC=F7F0
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Is `shot == SHOT_BLAST` true? Then the next part runs. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 56 of 132, `shot.c` line 46: `g_shot_xs[SHOT_BLAST] = g_keeper_x;`

```text
> stepWhile pc!=f7f6      frame 3  line 9  cycle 23
F7F0  lda g_keeper_x
F7F3  sta g_shot_xs
A=1E  X=00  Y=00  SP=F9  PC=F7F6
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00*1E 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Puts `g_keeper_x` into `g_shot_xs[SHOT_BLAST]`. `g_shot_xs`: Column of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** `g_shot_xs` at `$CE` was 0 and is now **30**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 1.

#### Step 57 of 132, `shot.c` line 47: `g_shot_ys[SHOT_BLAST] = g_keeper_y + MUZZLE_ROW;`

```text
> stepWhile pc!=f7ff      frame 3  line 9  cycle 35
F7F6  lda g_keeper_y
F7F9  clc
F7FA  adc #$03
F7FC  sta g_shot_ys
A=41  X=00  Y=00  SP=F9  PC=F7FF
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 1E 00  *41 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Puts `g_keeper_y + MUZZLE_ROW` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_y`: Top row, 1 to 88. `MUZZLE_ROW` is `3`: Rows from the top of the shooter to its shot.
- **RAM:** `g_shot_ys` at `$D0` was 200 and is now **65**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 37.

#### Step 58 of 132, `shot.c` line 48: `g_lefts[SHOT_BLAST] = g_keeper_faces_left;`

```text
> stepWhile pc!=f805      frame 3  line 9  cycle 43
F7FF  lda g_keeper_faces_left
F802  sta g_lefts
A=00  X=00  Y=00  SP=F9  PC=F805
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Puts `g_keeper_faces_left` into `g_lefts[SHOT_BLAST]`. `g_lefts`: Whether each shot flies left. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 61.

#### Step 59 of 132, `shot.c` line 49: `SoundPlay(SOUND_BLAST);`

```text
> stepWhile pc!=f806      frame 3  line 9  cycle 45
F805  tya
A=00  X=00  Y=00  SP=F9  PC=F806
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_BLAST`. After that, the program goes on here. `SOUND_BLAST` is `0`: Foghorn blast.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 67.

#### Step 60 of 132, `shot.c` line 50: `return;`

```text
> stepWhile pc!=f820      frame 3  line 9  cycle 48
F806  jmp $f820
A=00  X=00  Y=00  SP=F9  PC=F820
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   DD F7 B1 F3 EF F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 76.

#### Step 61 of 132, `shot.c` line 55: `SoundPlay(SOUND_SPIT);`

```text
> stepWhile pc!=f91b      frame 3  line 9  cycle 54
F820  jsr SoundPlay
A=00  X=00  Y=00  SP=F7  PC=F91B
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *22*F8 B1 F3 EF F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_SPIT`. After that, the program goes on here. `SOUND_SPIT` is `1`: Eel spitting.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 94.

The program runs through lines that you know. Type `stepWhile pc!=f823` to go on.

#### Step 62 of 132, `shot.c` line 56: `}`

```text
> stepWhile pc!=f3b2      frame 3  line 11  cycle 33
F823  jmp incsp1
FB17  inc c_sp
FB19  bne $fb1d
FB1D  rts
A=10  X=00  Y=00  SP=FB  PC=F3B2
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 1D F9   22 F8 B1 F3 EF F6 16 F0
```

- **What:** The end of the function `ShotFire`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 31.

The program runs through lines that you know. Type `stepWhile pc!=f0cd` to go on.

#### Step 63 of 132, `eel.c` line 188: `if (!g_eel_health)`

```text
> stepWhile pc!=f0d0      frame 3  line 231  cycle 9
F0CD  lda g_eel_health
A=03  X=5F  Y=0F  SP=FB  PC=F0D0
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DA F6 FE F6 16 F0
```

- **What:** Is `!g_eel_health` true? Then the next part runs. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 64 of 132, `eel.c` line 189: `return;`

```text
> stepWhile pc!=f0d2      frame 3  line 231  cycle 11
F0D0  beq $f0ec
A=03  X=5F  Y=0F  SP=FB  PC=F0D2
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DA F6 FE F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 65 of 132, `eel.c` line 190: `++g_time;`

```text
> stepWhile pc!=f0d5      frame 3  line 231  cycle 17
F0D2  inc g_time
A=03  X=5F  Y=0F  SP=FB  PC=F0D5
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03*01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DA F6 FE F6 16 F0
```

- **What:** Adds 1 to `g_time`. `g_time`: Counts frames.
- **RAM:** `g_time` at `$A3` was 0 and is now **1**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 66 of 132, `eel.c` line 191: `if (g_flash)`

```text
> stepWhile pc!=f0dd      frame 3  line 231  cycle 24
F0D5  lda g_flash
F0D8  beq $f0dd
A=00  X=5F  Y=0F  SP=FB  PC=F0DD
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DA F6 FE F6 16 F0
```

- **What:** Is `g_flash` true? Then the next part runs. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 4.

#### Step 67 of 132, `eel.c` line 193: `Swim();`

```text
> stepWhile pc!=f227      frame 3  line 231  cycle 30
F0DD  jsr Swim
A=00  X=5F  Y=0F  SP=F9  PC=F227
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5*DF*F0 FE F6 16 F0
```

- **What:** Calls the function `Swim`: Swims for one frame. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 22.

### `Swim` in `eel.c`

#### Step 68 of 132, `eel.c` line 141: `if (g_flash)`

```text
> stepWhile pc!=f22f      frame 3  line 231  cycle 37
F227  lda g_flash
F22A  beq $f22f
A=00  X=5F  Y=0F  SP=F9  PC=F22F
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DF F0 FE F6 16 F0
```

- **What:** Is `g_flash` true? Then the next part runs. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 43.

#### Step 69 of 132, `eel.c` line 143: `else if ((g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear()))`

```text
> stepWhile pc!=f245      frame 3  line 231  cycle 46
F22F  lda g_time
F232  and #$01
F234  bne $f245
A=01  X=5F  Y=0F  SP=F9  PC=F245
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DF F0 FE F6 16 F0
```

- **What:** If not, one more question: is `(g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 70.

#### Step 70 of 132, `eel.c` line 145: `Chase();`

```text
> stepWhile pc!=f1a1      frame 3  line 231  cycle 49
F245  jmp Chase
A=01  X=5F  Y=0F  SP=F9  PC=F1A1
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 DF F0 FE F6 16 F0
```

- **What:** Calls the function `Chase`: Swims toward the keeper. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f0e0` to go on.

#### Step 71 of 132, `eel.c` line 194: `if (IsKeeperCaught()) {`

```text
> stepWhile pc!=f1f0      frame 3  line 234  cycle 19
F0E0  jsr IsKeeperCaught
A=40  X=5F  Y=00  SP=F9  PC=F1F0
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1*E2 F0 FE F6 16 F0
```

- **What:** Is `IsKeeperCaught()` true? Then the next part runs. `IsKeeperCaught`: Checks if the eel touches the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0e3` to go on.

#### Step 72 of 132, `eel.c` line 194: `if (IsKeeperCaught()) {`

```text
> stepWhile pc!=f0e9      frame 3  line 234  cycle 66
F0E3  tax
F0E4  beq $f0e9
A=00  X=00  Y=00  SP=FB  PC=F0E9
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1 E2 F0 FE F6 16 F0
```

- **What:** Is `IsKeeperCaught()` true? Then the next part runs. `IsKeeperCaught`: Checks if the eel touches the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 130.

#### Step 73 of 132, `eel.c` line 198: `Spit();`

```text
> stepWhile pc!=f248      frame 3  line 234  cycle 69
F0E9  jmp Spit
A=00  X=00  Y=00  SP=FB  PC=F248
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1 E2 F0 FE F6 16 F0
```

- **What:** Calls the function `Spit`: Spits now and then, if it faces the keeper. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 139.

### `Spit` in `eel.c`

#### Step 74 of 132, `eel.c` line 152: `unsigned char left = g_keeper_x < g_eel_x;`

```text
> stepWhile pc!=f254      frame 3  line 235  cycle 24
F248  lda g_keeper_x
F24B  cmp g_eel_x
F24E  jsr boolult
FB3D  bcc ret1
FB26  ldx #$00
FB28  lda #$01
FB2A  rts
F251  sta g_flash+3
A=01  X=00  Y=00  SP=FB  PC=F254
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC*01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1*50*F2 FE F6 16 F0
```

- **What:** Makes a small variable `left` for this function only, and puts `g_keeper_x < g_eel_x` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_flash[3]` at `$A7` was 0 and is now **1**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 4.

#### Step 75 of 132, `eel.c` line 153: `if (!(g_time & SPIT_WAIT) && left == g_eel_left)`

```text
> stepWhile pc!=f6ff      frame 3  line 235  cycle 39
F254  lda g_time
F257  and #$1f
F259  bne $f263
F263  rts
A=01  X=00  Y=00  SP=FD  PC=F6FF
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 10 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1 50 F2 FE F6 16 F0
```

- **What:** Is `!(g_time & SPIT_WAIT) && left == g_eel_left` true? Then the next part runs. `g_time`: Counts frames. `SPIT_WAIT` is `0x1F`: Time bits that are 0 once every 32 frames. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 49.

The program runs through lines that you know. Type `stepWhile pc!=f845` to go on.

#### Step 76 of 132, `shot.c` line 65: `if (g_lefts[i])`

```text
> stepWhile pc!=f867      frame 4  line 2  cycle 33
F845  ldy #$00
F847  lda (c_sp),y
F849  tay
F84A  lda g_lefts,y
F84D  beq $f867
A=00  X=00  Y=00  SP=F9  PC=F867
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 1E 00   41 C8 00 00 88 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 49 F1   38 F8 2A F8 E9 F6 16 F0
```

- **What:** Is `g_lefts[i]` true? Then the next part runs. `g_lefts`: Whether each shot flies left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 2 after the vertical sync, at pixel 31.

#### Step 77 of 132, `shot.c` line 68: `g_shot_xs[i] += SPEED;`

```text
> stepWhile pc!=f87e      frame 4  line 2  cycle 70
F867  lda #$ce
F869  ldx #$00
F86B  ldy #$00
F86D  clc
F86E  adc (c_sp),y
F870  bcc $f873
F873  sta ptr1
F875  stx $8b
F877  lda (ptr1),y
F879  clc
F87A  adc #$03
F87C  sta (ptr1),y
A=21  X=00  Y=00  SP=F9  PC=F87E
$80  0F 00 EF 00 00 00 00 00   00 00*CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00*21 00   41 C8 00 00 88 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 49 F1   38 F8 2A F8 E9 F6 16 F0
```

- **What:** Adds `SPEED` to `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame.
- **RAM:** `ptr1` at `$8A` was 189 and is now **206**. `g_shot_xs` at `$CE` was 30 and is now **33**.
- **Picture:** The beam is in line 2 after the vertical sync, at pixel 142.

#### Step 78 of 132, `shot.c` line 70: `if (g_shot_xs[i] > LAST_X)`

```text
> stepWhile pc!=f892      frame 4  line 3  cycle 10
F87E  lda (c_sp),y
F880  tay
F881  lda g_shot_xs,y
F884  cmp #$9d
F886  bcc $f892
A=21  X=00  Y=00  SP=F9  PC=F892
$80  0F 00 EF 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 88 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 49 F1   38 F8 2A F8 E9 F6 16 F0
```

- **What:** Is `g_shot_xs[i] > LAST_X` true? Then the next part runs. `g_shot_xs`: Column of each shot. `LAST_X` is `156`: Farthest right column of a shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f8a3` to go on.

#### Step 79 of 132, `shot.c` line 81: `gap = g_shot_xs[SHOT_BLAST] + HIT_LEFT;`

```text
> stepWhile pc!=f8ac      frame 4  line 5  cycle 3
F8A3  lda g_shot_xs
F8A6  clc
F8A7  adc #$03
F8A9  sta M0001
A=24  X=00  Y=01  SP=FB  PC=F8AC
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00*24 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `g_shot_xs[SHOT_BLAST] + HIT_LEFT` into `gap`. `g_shot_xs`: Column of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `HIT_LEFT` is `3`: Pixels a shot may touch left of its target.
- **RAM:** `M0001` at `$D4` was 2 and is now **36**.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 80 of 132, `shot.c` line 82: `gap -= g_eel_x;`

```text
> stepWhile pc!=f8b8      frame 4  line 5  cycle 19
F8AC  lda g_eel_x
F8AF  eor #$ff
F8B1  sec
F8B2  adc M0001
F8B5  sta M0001
A=DD  X=00  Y=01  SP=FB  PC=F8B8
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00*DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels.
- **RAM:** `M0001` at `$D4` was 36 and is now **221**.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 81 of 132, `shot.c` line 83: `if (gap > HIT_EEL)`

```text
> stepWhile pc!=f8ba      frame 4  line 5  cycle 21
F8B8  cmp #$13
A=DD  X=00  Y=01  SP=FB  PC=F8BA
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Is `gap > HIT_EEL` true? Then the next part runs. `HIT_EEL` is `18`: Width in which a shot hits the eel.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 82 of 132, `shot.c` line 84: `return;`

```text
> stepWhile pc!=f8c4      frame 4  line 5  cycle 24
F8BA  bcs $f8c4
A=DD  X=00  Y=01  SP=FB  PC=F8C4
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f476` to go on.

#### Step 83 of 132, `item.c` line 131: `}`

```text
> stepWhile pc!=f3b2      frame 4  line 9  cycle 50
F476  rts
A=01  X=00  Y=02  SP=FB  PC=F3B2
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 49 F1   1A F3 B1 F3 EF F6 16 F0
```

- **What:** The end of the function `UseButton`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 82.

### `EelShow` in `eel.c`

The program runs through lines that you know. Type `stepWhile pc!=f114` to go on.

#### Step 84 of 132, `eel.c` line 202: `g_item_shown_x = g_eel_x;`

```text
> stepWhile pc!=f11a      frame 4  line 11  cycle 41
F114  lda g_eel_x
F117  sta g_item_shown_x
A=47  X=00  Y=01  SP=F5  PC=F11A
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06*47 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** Puts `g_eel_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_item_shown_x` at `$B2` was 38 and is now **71**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 55.

#### Step 85 of 132, `eel.c` line 203: `g_item_shown_y = g_eel_y;`

```text
> stepWhile pc!=f120      frame 4  line 11  cycle 49
F11A  lda g_eel_y
F11D  sta g_item_shown_y
A=3F  X=00  Y=01  SP=F5  PC=F120
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47*3F 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** Puts `g_eel_y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen, or past the last row. `g_eel_y`: Top row.
- **RAM:** `g_item_shown_y` at `$B3` was 62 and is now **63**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 79.

#### Step 86 of 132, `eel.c` line 204: `g_item_shown_art = (g_time & ART_SWITCH) + ART_EEL;`

```text
> stepWhile pc!=f12b      frame 4  line 11  cycle 63
F120  lda g_time
F123  and #$08
F125  clc
F126  adc #$20
F128  sta g_item_shown_art
A=20  X=00  Y=01  SP=F5  PC=F12B
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F*20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** Puts `(g_time & ART_SWITCH) + ART_EEL` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `g_time`: Counts frames. `ART_SWITCH` is `0x08`: Time bit that switches between the two pictures. `ART_EEL` is `32`: First picture row of the eel in g_item_art.
- **RAM:** `g_item_shown_art` at `$B4` was 8 and is now **32**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 121.

#### Step 87 of 132, `eel.c` line 205: `TIA.colup1 = g_flash ? COLOR_HURT : COLOR_EEL;`

```text
> stepWhile pc!=f139      frame 4  line 11  cycle 75
F12B  lda g_flash
F12E  beq $f135
F135  lda #$3a
F137  sta colup1
A=3A  X=00  Y=01  SP=F5  PC=F139
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** Puts `g_flash ? COLOR_HURT : COLOR_EEL` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `g_flash`: Frames that the eel still flashes after a hit. `COLOR_HURT` is `0x0E`: Eel color while it flashes, white. `COLOR_EEL` is `0x3A`: Eel color, orange.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$3A`.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 157.

#### Step 88 of 132, `eel.c` line 206: `TIA.nusiz1 = SIZE_EEL;`

```text
> stepWhile pc!=f13d      frame 4  line 12  cycle 4
F139  lda #$25
F13B  sta nusiz1
A=25  X=00  Y=01  SP=F5  PC=F13D
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** Puts `SIZE_EEL` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_EEL` is `0x25`: Double width, and a shot four pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ1` gets `$25`.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

#### Step 89 of 132, `eel.c` line 207: `TIA.refp1 = g_eel_left ? FACE_LEFT : 0;`

```text
> stepWhile pc!=f146      frame 4  line 12  cycle 15
F13D  lda g_eel_left
F140  beq $f144
F142  lda #$08
F144  sta refp1
A=08  X=00  Y=01  SP=F5  PC=F146
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** Puts `g_eel_left ? FACE_LEFT : 0` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `g_eel_left`: 1 if the eel faces left, else 0. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the eel face left.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP1` gets `$08`.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

#### Step 90 of 132, `eel.c` line 208: `}`

```text
> stepWhile pc!=f553      frame 4  line 12  cycle 21
F146  rts
A=08  X=00  Y=01  SP=F7  PC=F553
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   68 F5 B7 F3 EF F6 16 F0
```

- **What:** The end of the function `EelShow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f236` to go on.

#### Step 91 of 132, `eel.c` line 144: `else if ((g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear()))`

```text
> stepWhile pc!=f0e0      frame 4  line 231  cycle 60
F236  lda g_item_held
F239  cmp #$01
F23B  beq $f244
F244  rts
A=01  X=5F  Y=0F  SP=FB  PC=F0E0
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   06 78 00 00 00 00 21 00   41 C8 00 00 DD 00 0F 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   95 F5 DF F0 FE F6 16 F0
```

- **What:** If not, one more question: is `(g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 112.

The program runs through lines that you know. Type `stepWhile pc!=f8bc` to go on.

#### Step 92 of 132, `shot.c` line 85: `g_shot_ys[SHOT_BLAST] = ROW_NONE;`

```text
> stepWhile pc!=f8c1      frame 14  line 5  cycle 29
F8BC  lda #$c8
F8BE  sta g_shot_ys
A=C8  X=00  Y=01  SP=FB  PC=F8C1
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 03 0B 00 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00  *C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys` at `$D0` was 65 and is now **200**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 19.

#### Step 93 of 132, `shot.c` line 86: `EelHit();`

```text
> stepWhile pc!=f0ed      frame 14  line 5  cycle 32
F8C1  jmp EelHit
A=C8  X=00  Y=01  SP=FB  PC=F0ED
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 03 0B 00 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Calls the function `EelHit`: Hurts the eel once. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 28.

### `EelHit` in `eel.c`

#### Step 94 of 132, `eel.c` line 164: `g_flash = FLASH_TIME;`

```text
> stepWhile pc!=f0f2      frame 14  line 5  cycle 38
F0ED  lda #$18
F0EF  sta g_flash
A=18  X=00  Y=01  SP=FB  PC=F0F2
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 03 0B*18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `FLASH_TIME` into `g_flash`. `g_flash`: Frames that the eel still flashes after a hit. `FLASH_TIME` is `24`: Frames that the eel flashes and recoils after a hit.
- **RAM:** `g_flash` at `$A4` was 0 and is now **24**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 46.

#### Step 95 of 132, `eel.c` line 165: `if (--g_eel_health) {`

```text
> stepWhile pc!=f0f7      frame 14  line 5  cycle 46
F0F2  dec g_eel_health
F0F5  beq $f0fc
A=18  X=00  Y=01  SP=FB  PC=F0F7
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01*02 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Is `--g_eel_health` true? Then the next part runs. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** `g_eel_health` at `$A2` was 3 and is now **2**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 70.

#### Step 96 of 132, `eel.c` line 166: `SoundPlay(SOUND_EEL_HIT);`

```text
> stepWhile pc!=f0f9      frame 14  line 5  cycle 48
F0F7  lda #$02
A=02  X=00  Y=01  SP=FB  PC=F0F9
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_EEL_HIT`. After that, the program goes on here. `SOUND_EEL_HIT` is `2`: Eel hit by a blast.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 76.

#### Step 97 of 132, `eel.c` line 167: `return;`

```text
> stepWhile pc!=f91b      frame 14  line 5  cycle 51
F0F9  jmp SoundPlay
A=02  X=00  Y=01  SP=FB  PC=F91B
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 85.

The program runs through lines that you know. Type `stepWhile pc!=f0da` to go on.

#### Step 98 of 132, `eel.c` line 192: `--g_flash;`

```text
> stepWhile pc!=f0dd      frame 14  line 231  cycle 29
F0DA  dec g_flash
A=18  X=5F  Y=0F  SP=FB  PC=F0DD
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0C*17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 10 08   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   95 F5 DA F6 FE F6 16 F0
```

- **What:** Takes 1 away from `g_flash`. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** `g_flash` at `$A4` was 24 and is now **23**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 19.

The program runs through lines that you know. Type `stepWhile pc!=f22c` to go on.

#### Step 99 of 132, `eel.c` line 142: `Recoil();`

```text
> stepWhile pc!=f18f      frame 14  line 231  cycle 44
F22C  jmp Recoil
A=17  X=5F  Y=0F  SP=F9  PC=F18F
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 10 08   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   95 F5 DF F0 FE F6 16 F0
```

- **What:** Calls the function `Recoil`: Swims away from the keeper after a hit. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 64.

### `Recoil` in `eel.c`

#### Step 100 of 132, `eel.c` line 95: `SwimSideways(g_keeper_x < g_eel_x ? MAX_X : MIN_X);`

```text
> stepWhile pc!=f147      frame 14  line 231  cycle 59
F18F  lda g_keeper_x
F192  cmp g_eel_x
F195  bcs $f19c
F197  lda #$88
F199  jmp SwimSideways
A=88  X=5F  Y=0F  SP=F9  PC=F147
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 10 08   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   95 F5 DF F0 FE F6 16 F0
```

- **What:** Calls the function `SwimSideways`: Swims one pixel toward a column. It gets `g_keeper_x < g_eel_x ? MAX_X : MIN_X`. After that, the program goes on here. `g_keeper_x`: Left edge in pixels, 0 to 152. `g_eel_x`: Left edge in pixels. `MAX_X` is `136`: Farthest right column, as the eel is 16 pixels wide. `MIN_X` is `8`: Farthest left column of the eel.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 109.

---

**The same, but the eel can take only one more hit.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> joy0Fire 0  button is held
> ram $c8 #6  g_room = 6
> ram $c9 #72  g_room_first = 72
> ram $ad #1  g_item_held = 1
> ram $a2 #1  g_eel_health = 1
> ram $c5 #30  g_keeper_x = 30
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f0fc  here the steps begin
```

#### Step 101 of 132, `eel.c` line 169: `ShotClear();`

```text
> stepWhile pc!=f7d2      frame 14  line 5  cycle 53
F0FC  jsr ShotClear
A=18  X=00  Y=01  SP=F9  PC=F7D2
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8*FE*F0 E9 F6 16 F0
```

- **What:** Calls the function `ShotClear`: Removes both shots. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 91.

The program runs through lines that you know. Type `stepWhile pc!=f0ff` to go on.

#### Step 102 of 132, `eel.c` line 170: `SoundPlay(SOUND_EEL_DIES);`

```text
> stepWhile pc!=f91b      frame 14  line 5  cycle 74
F0FF  lda #$03
F101  jmp SoundPlay
A=03  X=00  Y=01  SP=FB  PC=F91B
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   06 78 00 00 00 00 3F 00   C8 C8 00 00 00 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   38 F8 FE F0 E9 F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_EEL_DIES`. After that, the program goes on here. `SOUND_EEL_DIES` is `3`: Eel dying.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 154.

The program runs through lines that you know. Type `stepWhile pc!=f0ec` to go on.

#### Step 103 of 132, `eel.c` line 199: `}`

```text
> stepWhile pc!=f6ff      frame 14  line 231  cycle 18
F0EC  rts
A=00  X=5F  Y=0F  SP=FD  PC=F6FF
$80  0F 00 F0 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 01 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 03 1E 3E 00   06 48 00 00 00 00 3F 00   C8 C8 00 00 00 00 2D 04   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 24 F5   95 F5 DA F6 FE F6 16 F0
```

- **What:** The end of the function `EelUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

---

**Stand in the Grotto without the foghorn, and wait for the spit.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> ram $c8 #6  g_room = 6
> ram $c9 #72  g_room_first = 72
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f240  here the steps begin
```

#### Step 104 of 132, `eel.c` line 144: `else if ((g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear()))`

```text
> stepWhile pc!=f0e0      frame 4  line 232  cycle 35
F240  tax
F241  bne $f245
F243  rts
A=00  X=00  Y=27  SP=FB  PC=F0E0
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00 FD D2 01   00 00 00 03 DB 04 02 05   07 06 47 3F 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 02 14 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 89 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 52 F5   3F F2 DF F0 FE F6 16 F0
```

- **What:** If not, one more question: is `(g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 37.

The program runs through lines that you know. Type `stepWhile pc!=f264` to go on.

#### Step 105 of 132, `eel.c` line 154: `ShotFire(SHOT_SPIT);`

```text
> stepWhile pc!=f7db      frame 34  line 236  cycle 64
F264  lda #$01
F266  jmp ShotFire
A=01  X=00  Y=00  SP=FB  PC=F7DB
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 8A 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1 50 F2 FE F6 16 F0
```

- **What:** Calls the function `ShotFire`: Fires a shot, unless that one is still flying. It gets `SHOT_SPIT`. After that, the program goes on here. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 236 after the vertical sync, at pixel 124.

The program runs through lines that you know. Type `stepWhile pc!=f809` to go on.

#### Step 106 of 132, `shot.c` line 52: `g_shot_xs[SHOT_SPIT] = g_eel_x;`

```text
> stepWhile pc!=f80f      frame 34  line 237  cycle 54
F809  lda g_eel_x
F80C  sta g_shot_xs+1
A=2B  X=00  Y=00  SP=FB  PC=F80F
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00*2B   C8 C8 00 00 8A 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   70 F1 DD F7 FE F6 16 F0
```

- **What:** Puts `g_eel_x` into `g_shot_xs[SHOT_SPIT]`. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_shot_xs[1]` at `$CF` was 0 and is now **43**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 94.

#### Step 107 of 132, `shot.c` line 53: `g_shot_ys[SHOT_SPIT] = g_eel_y + MUZZLE_ROW;`

```text
> stepWhile pc!=f818      frame 34  line 237  cycle 66
F80F  lda g_eel_y
F812  clc
F813  adc #$03
F815  sta g_shot_ys+1
A=41  X=00  Y=00  SP=FB  PC=F818
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 2B   C8*41 00 00 8A 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   70 F1 DD F7 FE F6 16 F0
```

- **What:** Puts `g_eel_y + MUZZLE_ROW` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_y`: Top row. `MUZZLE_ROW` is `3`: Rows from the top of the shooter to its shot.
- **RAM:** `g_shot_ys[1]` at `$D1` was 200 and is now **65**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 130.

#### Step 108 of 132, `shot.c` line 54: `g_lefts[SHOT_SPIT] = g_eel_left;`

```text
> stepWhile pc!=f81e      frame 34  line 237  cycle 74
F818  lda g_eel_left
F81B  sta g_lefts+1
A=01  X=00  Y=00  SP=FB  PC=F81E
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 2B   C8 41 00*01 8A 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   70 F1 DD F7 FE F6 16 F0
```

- **What:** Puts `g_eel_left` into `g_lefts[SHOT_SPIT]`. `g_lefts`: Whether each shot flies left. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** `g_lefts[1]` at `$D3` was 0 and is now **1**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 154.

#### Step 109 of 132, `shot.c` line 55: `SoundPlay(SOUND_SPIT);`

```text
> stepWhile pc!=f91b      frame 34  line 238  cycle 6
F81E  lda #$01
F820  jsr SoundPlay
A=01  X=00  Y=00  SP=F9  PC=F91B
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 2B   C8 41 00 01 8A 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 49 F1   70 F1*22*F8 FE F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_SPIT`. After that, the program goes on here. `SOUND_SPIT` is `1`: Eel spitting.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 238 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f84f` to go on.

#### Step 110 of 132, `shot.c` line 66: `g_shot_xs[i] -= SPEED;`

```text
> stepWhile pc!=f864      frame 35  line 3  cycle 60
F84F  lda #$ce
F851  ldx #$00
F853  ldy #$00
F855  clc
F856  adc (c_sp),y
F858  bcc $f85b
F85B  sta ptr1
F85D  stx $8b
F85F  lda (ptr1),y
F861  sec
F862  sbc #$03
A=28  X=00  Y=00  SP=F9  PC=F864
$80  27 00 EF 00 00 00 00 00   00 00*CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 2B   C8 41 00 01 8A 00 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 2F F8 E9 F6 16 F0
```

- **What:** Takes `SPEED` away from `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame.
- **RAM:** `ptr1` at `$8A` was 189 and is now **207**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 112.

#### Step 111 of 132, `shot.c` line 67: `else`

```text
> stepWhile pc!=f87c      frame 35  line 3  cycle 63
F864  jmp $f87c
A=28  X=00  Y=00  SP=F9  PC=F87C
$80  27 00 EF 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 2B   C8 41 00 01 8A 00 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 2F F8 E9 F6 16 F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 121.

#### Step 112 of 132, `shot.c` line 68: `g_shot_xs[i] += SPEED;`

```text
> stepWhile pc!=f87e      frame 35  line 3  cycle 69
F87C  sta (ptr1),y
A=28  X=00  Y=00  SP=F9  PC=F87E
$80  27 00 EF 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00*28   C8 41 00 01 8A 00 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 2F F8 E9 F6 16 F0
```

- **What:** Adds `SPEED` to `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame.
- **RAM:** `g_shot_xs[1]` at `$CF` was 43 and is now **40**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 139.

The program runs through lines that you know. Type `stepWhile pc!=f8cc` to go on.

#### Step 113 of 132, `shot.c` line 98: `gap = g_shot_ys[SHOT_SPIT] - g_keeper_y;`

```text
> stepWhile pc!=f8d3      frame 35  line 4  cycle 50
F8CC  sec
F8CD  sbc g_keeper_y
F8D0  sta $00d5
A=03  X=00  Y=01  SP=F9  PC=F8D3
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 28   C8 41 00 01 8A*03 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `g_shot_ys[SHOT_SPIT] - g_keeper_y` into `gap`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_keeper_y`: Top row, 1 to 88.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 82.

#### Step 114 of 132, `shot.c` line 99: `if (gap <= HIT_ROWS) {`

```text
> stepWhile pc!=f8d7      frame 35  line 4  cycle 54
F8D3  cmp #$08
F8D5  bcs $f8f3
A=03  X=00  Y=01  SP=F9  PC=F8D7
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 28   C8 41 00 01 8A 03 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Is `gap <= HIT_ROWS` true? Then the next part runs. `HIT_ROWS` is `7`: Last row of a target that can be hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 94.

#### Step 115 of 132, `shot.c` line 100: `gap = g_shot_xs[SHOT_SPIT] + HIT_LEFT;`

```text
> stepWhile pc!=f8e0      frame 35  line 4  cycle 66
F8D7  lda g_shot_xs+1
F8DA  clc
F8DB  adc #$03
F8DD  sta $00d5
A=2B  X=00  Y=01  SP=F9  PC=F8E0
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 28   C8 41 00 01 8A*2B 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `g_shot_xs[SHOT_SPIT] + HIT_LEFT` into `gap`. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `HIT_LEFT` is `3`: Pixels a shot may touch left of its target.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 130.

#### Step 116 of 132, `shot.c` line 101: `gap -= g_keeper_x;`

```text
> stepWhile pc!=f8ec      frame 35  line 5  cycle 6
F8E0  lda g_keeper_x
F8E3  eor #$ff
F8E5  sec
F8E6  adc $00d5
F8E9  sta $00d5
A=17  X=00  Y=01  SP=F9  PC=F8EC
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 28   C8 41 00 01 8A*17 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 117 of 132, `shot.c` line 102: `if (gap <= HIT_KEEPER) {`

```text
> stepWhile pc!=f8f3      frame 35  line 5  cycle 11
F8EC  cmp #$0a
F8EE  bcs $f8f3
A=17  X=00  Y=01  SP=F9  PC=F8F3
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 00 00 00 00 00 28   C8 41 00 01 8A 17 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Is `gap <= HIT_KEEPER` true? Then the next part runs. `HIT_KEEPER` is `9`: Width in which a shot hits the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 118 of 132, `shot.c` line 107: `g_room_probe_x = g_shot_xs[SHOT_SPIT];`

```text
> stepWhile pc!=f8f9      frame 35  line 5  cycle 19
F8F3  lda g_shot_xs+1
F8F6  sta g_room_probe_x
A=28  X=00  Y=01  SP=F9  PC=F8F9
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78*28 00 00 00 00 28   C8 41 00 01 8A 17 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `g_shot_xs[SHOT_SPIT]` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** `g_room_probe_x` at `$CA` was 0 and is now **40**.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 119 of 132, `shot.c` line 108: `g_room_probe_y = g_shot_ys[SHOT_SPIT];`

```text
> stepWhile pc!=f8ff      frame 35  line 5  cycle 27
F8F9  lda g_shot_ys+1
F8FC  sta g_room_probe_y
A=41  X=00  Y=01  SP=F9  PC=F8FF
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 28*41 00 00 00 28   C8 41 00 01 8A 17 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Puts `g_shot_ys[SHOT_SPIT]` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** `g_room_probe_y` at `$CB` was 0 and is now **65**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 13.

#### Step 120 of 132, `shot.c` line 109: `if (RoomIsWall())`

```text
> stepWhile pc!=f740      frame 35  line 5  cycle 33
F8FF  jsr RoomIsWall
A=41  X=00  Y=01  SP=F7  PC=F740
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 28 41 00 00 00 28   C8 41 00 01 8A 17 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1  *01*F9 32 F8 E9 F6 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 31.

The program runs through lines that you know. Type `stepWhile pc!=f902` to go on.

#### Step 121 of 132, `shot.c` line 109: `if (RoomIsWall())`

```text
> stepWhile pc!=f90a      frame 35  line 7  cycle 10
F902  tax
F903  beq $f90a
A=00  X=00  Y=0A  SP=F9  PC=F90A
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   06 78 28 41 0A 80 00 28   C8 41 00 01 8A 17 0B 03   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   01 F9 32 F8 E9 F6 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f905` to go on.

#### Step 122 of 132, `shot.c` line 110: `g_shot_ys[SHOT_SPIT] = ROW_NONE;`

```text
> stepWhile pc!=f90a||a!=$c8      frame 38  line 7  cycle 15
F905  lda #$c8
F907  sta g_shot_ys+1
A=C8  X=10  Y=07  SP=F9  PC=F90A
$80  27 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 28
$A0  3E 01 03 23 00 20 F1 01   00 00 00 03 DB 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 01 14 3E 00   06 78 1F 41 07 80 00 1F   C8*C8 00 01 8A 0E 08 06   01 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 00 00 49 F1   01 F9 32 F8 E9 F6 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys[1]` at `$D1` was 65 and is now **200**.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

---

**Look to the left and blow the foghorn, away from the eel.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> joy0Fire 0  button is held
> ram $c8 #6  g_room = 6
> ram $c9 #72  g_room_first = 72
> ram $ad #1  g_item_held = 1
> ram $c5 #30  g_keeper_x = 30
> ram $c6 #40  g_keeper_y = 40
> ram $c7 #1  g_keeper_faces_left = 1
> stepWhile pc!=f888  here the steps begin
```

#### Step 123 of 132, `shot.c` line 71: `g_shot_ys[i] = ROW_NONE;`

```text
> stepWhile pc!=f892      frame 14  line 3  cycle 27
F888  ldy #$00
F88A  lda (c_sp),y
F88C  tay
F88D  lda #$c8
F88F  sta g_shot_ys,y
A=C8  X=00  Y=00  SP=F9  PC=F892
$80  0F 00 EF 00 00 00 00 00   00 00 CE 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3A 01 03 0B 00 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 28 24 50 03 00
$C0  01 04 00 00 03 1E 28 01   06 78 00 00 00 00 FD 00  *C8 C8 01 00 F0 00 05 14   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 49 F1   38 F8 2A F8 E9 F6 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[i]`. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys` at `$D0` was 43 and is now **200**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 13.

---

**Put a spit in front of the keeper.** Start the program again, and type:

```text
> stepWhile pc!=f826  ShotUpdate
> ram $c8 #6  g_room = 6
> ram $c9 #72  g_room_first = 72
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #40  g_keeper_y = 40
> ram $cf #24  g_shot_xs[1] = 24
> ram $d1 #43  g_shot_ys[1] = 43
> ram $d3 #1  g_lefts[1] = 1
> stepWhile pc!=f8f0  here the steps begin
```

#### Step 124 of 132, `shot.c` line 103: `EelCatchKeeper();`

```text
> stepWhile pc!=f104      frame 1  line 4  cycle 63
F8F0  jmp EelCatchKeeper
A=04  X=00  Y=01  SP=F9  PC=F104
$80  00 00 F0 00 00 00 00 00   00 00 CF 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   06 48 00 00 00 00 00 15   C8 2B 00 01 00 04 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   38 F8 32 F8 E9 F6 16 F0
```

- **What:** Calls the function `EelCatchKeeper`: Sends the keeper back to the start and heals the eel. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 121.

---

**Let the eel catch the keeper.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> ram $c8 #6  g_room = 6
> ram $c9 #72  g_room_first = 72
> ram $c5 #70  g_keeper_x = 70
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f0e6  here the steps begin
```

#### Step 125 of 132, `eel.c` line 195: `EelCatchKeeper();`

```text
> stepWhile pc!=f104      frame 3  line 235  cycle 29
F0E6  jmp EelCatchKeeper
A=01  X=01  Y=00  SP=FB  PC=F104
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 04 00   00 00 00 03 0D 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 46 3E 00   06 78 00 00 00 00 00 00   C8 C8 00 00 88 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 00 00 49 F1   70 F1 E2 F0 FE F6 16 F0
```

- **What:** Calls the function `EelCatchKeeper`: Sends the keeper back to the start and heals the eel. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 19.

---

**Stand on the crank in the Boathouse, and press the button.** Start the program again, and type:

```text
> stepWhile pc!=f3af  ItemUpdate
> joy0Fire 0  button is held
> ram $c8 #2  g_room = 2
> ram $c9 #24  g_room_first = 24
> ram $c5 #76  g_keeper_x = 76
> ram $c6 #44  g_keeper_y = 44
> stepWhile pc!=f445  here the steps begin
```

#### Step 126 of 132, `item.c` line 121: `g_item_held = FindTouched();`

```text
> stepWhile pc!=f3ce      frame 1  line 8  cycle 6
F445  jsr FindTouched
A=04  X=00  Y=02  SP=F7  PC=F3CE
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 2C 00   02 18 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *47*F4 B1 F3 EF F6 16 F0
```

- **What:** Puts `FindTouched()` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `FindTouched`: Finds an item that touches the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f448` to go on.

#### Step 127 of 132, `item.c` line 121: `g_item_held = FindTouched();`

```text
> stepWhile pc!=f44b      frame 1  line 9  cycle 47
F448  sta g_item_held
A=00  X=00  Y=00  SP=F9  PC=F44B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13*00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   02 18 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 EF F6 16 F0
```

- **What:** Puts `FindTouched()` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `FindTouched`: Finds an item that touches the keeper.
- **RAM:** `g_item_held` at `$AD` was 4 and is now **0**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 73.

#### Step 128 of 132, `item.c` line 122: `if (g_item_held != ITEM_NONE)`

```text
> stepWhile pc!=f44f      frame 1  line 9  cycle 51
F44B  cmp #$04
F44D  beq $f476
A=00  X=00  Y=00  SP=F9  PC=F44F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   02 18 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 EF F6 16 F0
```

- **What:** Is `g_item_held != ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 85.

#### Step 129 of 132, `item.c` line 123: `SoundPlay(SOUND_PICK_UP);`

```text
> stepWhile pc!=f451      frame 1  line 9  cycle 53
F44F  lda #$05
A=05  X=00  Y=00  SP=F9  PC=F451
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   02 18 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 EF F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_PICK_UP`. After that, the program goes on here. `SOUND_PICK_UP` is `5`: Item picked up.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 91.

#### Step 130 of 132, `item.c` line 124: `} else if (g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f91b      frame 1  line 9  cycle 56
F451  jmp SoundPlay
A=05  X=00  Y=00  SP=F9  PC=F91B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   02 18 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 EF F6 16 F0
```

- **What:** If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 100.

---

**Carry the crank, and press the button.** Start the program again, and type:

```text
> stepWhile pc!=f3af  ItemUpdate
> joy0Fire 0  button is held
> ram $ad #0  g_item_held = 0
> stepWhile pc!=f46c  here the steps begin
```

#### Step 131 of 132, `item.c` line 128: `g_item_held = ITEM_NONE;`

```text
> stepWhile pc!=f471      frame 1  line 8  cycle 16
F46C  lda #$04
F46E  sta g_item_held
A=04  X=00  Y=02  SP=F9  PC=F471
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13*04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 EF F6 16 F0
```

- **What:** Puts `ITEM_NONE` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** `g_item_held` at `$AD` was 0 and is now **4**.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 132 of 132, `item.c` line 129: `SoundPlay(SOUND_DROP);`

```text
> stepWhile pc!=f91b      frame 1  line 8  cycle 21
F471  lda #$06
F473  jmp SoundPlay
A=06  X=00  Y=02  SP=F9  PC=F91B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 44 00   00 60 00 00 00 00 00 00   C8 C8 00 00 C8 00 00 00   00 0F 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 EF F6 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_DROP`. After that, the program goes on here. `SOUND_DROP` is `6`: Item dropped.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

---

[Back to Week 65](WEEK65.md) | [All weeks](../README.md#syllabus)

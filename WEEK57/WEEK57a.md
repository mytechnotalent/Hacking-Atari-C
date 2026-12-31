# Week 57a: Every Line and Every Step in Stella

This is the second notebook of [Week 57](WEEK57.md), *Walls: Ask Before You Walk*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 57 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK57-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9C` `g_item_held`, `$9D` `g_item_shown_x`, `$9E` `g_item_shown_y`, `$9F` `g_item_shown_art`, `$A0` `g_item_floor_color`, `$A1` `g_keeper_x`, `$A2` `g_keeper_y`, `$A3` `g_keeper_faces_left`, `$A4` `g_room`, `$A5` `g_room_first`, `$A6` `g_room_probe_x`, `$A7` `g_room_probe_y`, `$AA` `g_shot_xs`, `$AC` `g_shot_ys`.

## All the code, and every line explained

Here is the **complete** program: 981 lines, in the folder [`0x0039_walls`](0x0039_walls). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                                  | **What it is**                                              | **This week**                                                             |
| ----------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------------------------- |
| [`keeper.c`](0x0039_walls/keeper.c)       | The keeper: walking, the edges and the walls                | new or changed: `IsColumnFree`, `IsRowFree`, `WalkSideways`, `WalkUpDown` |
| [`room.c`](0x0039_walls/room.c)           | The rooms, the walls and the way from room to room          | new or changed: `RoomIsWall`                                              |
| [`room.h`](0x0039_walls/room.h)           | The names in `room.c` that other files may use              | new or changed: some lines                                                |
| [`main.c`](0x0039_walls/main.c)           | The main loop. Here the program begins                      | same as before                                                            |
| [`frame.c`](0x0039_walls/frame.c)         | Vertical sync, vertical blank, overscan and the timer       | same as before                                                            |
| [`frame.h`](0x0039_walls/frame.h)         | The names in `frame.c` that other files may use             | same as before                                                            |
| [`item.c`](0x0039_walls/item.c)           | The items, the button and the shared sprite                 | same as before                                                            |
| [`item.h`](0x0039_walls/item.h)           | The names in `item.c` that other files may use              | same as before                                                            |
| [`keeper.h`](0x0039_walls/keeper.h)       | The names in `keeper.c` that other files may use            | same as before                                                            |
| [`kernel.h`](0x0039_walls/kernel.h)       | The names in `kernel.s`                                     | same as before                                                            |
| [`kernel.s`](0x0039_walls/kernel.s)       | Draws the picture line by line, in assembly                 | same as before                                                            |
| [`room_data.c`](0x0039_walls/room_data.c) | Tables with the walls of all rooms, made by `pack_rooms.py` | same as before                                                            |
| [`room_data.h`](0x0039_walls/room_data.h) | The names in `room_data.c` that other files may use         | same as before                                                            |
| [`shot.c`](0x0039_walls/shot.c)           | The blast of the horn and the spit of the eel               | same as before                                                            |
| [`shot.h`](0x0039_walls/shot.h)           | The names in `shot.c` that other files may use              | same as before                                                            |

#### File: [`keeper.c`](0x0039_walls/keeper.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "keeper.h"
#include "room.h"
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
 * @brief Walks left or right.
 */
static void WalkSideways(void) {
    if (!(RIOT.swcha & JOY_LEFT)) {
        TIA.refp0 = FACE_LEFT;
        g_keeper_faces_left = 1;
        if (g_keeper_x != LEFT_EDGE &&
            IsColumnFree(g_keeper_x - 1))
            --g_keeper_x;
    } else if (!(RIOT.swcha & JOY_RIGHT)) {
        TIA.refp0 = 0;
        g_keeper_faces_left = 0;
        if (g_keeper_x != RIGHT_EDGE &&
            IsColumnFree(g_keeper_x + KEEPER_WIDTH))
            ++g_keeper_x;
    }
}

/**
 * @brief Walks up or down.
 */
static void WalkUpDown(void) {
    if (!(RIOT.swcha & JOY_UP)) {
        if (g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1))
            --g_keeper_y;
    } else if (!(RIOT.swcha & JOY_DOWN)) {
        if (g_keeper_y != BOTTOM_EDGE &&
            IsRowFree(g_keeper_y + KEEPER_HEIGHT))
            ++g_keeper_y;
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
| 9 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 12 | `#define JOY_UP 0x10` | From now on, `JOY_UP` means `0x10`. Joystick up bit, 0 while pressed. It needs no memory. |
| 14 | `#define JOY_DOWN 0x20` | From now on, `JOY_DOWN` means `0x20`. Joystick down bit, 0 while pressed. It needs no memory. |
| 16 | `#define JOY_LEFT 0x40` | From now on, `JOY_LEFT` means `0x40`. Joystick left bit, 0 while pressed. It needs no memory. |
| 18 | `#define JOY_RIGHT 0x80` | From now on, `JOY_RIGHT` means `0x80`. Joystick right bit, 0 while pressed. It needs no memory. |
| 20 | `#define FACE_LEFT 0x08` | From now on, `FACE_LEFT` means `0x08`. Sprite mirror bit, which makes the keeper face left. It needs no memory. |
| 22 | `#define SIZE_KEEPER 0x20` | From now on, `SIZE_KEEPER` means `0x20`. Normal width, and a shot four pixels wide. It needs no memory. |
| 24 | `#define COLOR_COAT 0x1E` | From now on, `COLOR_COAT` means `0x1E`. Raincoat color, yellow. It needs no memory. |
| 26 | `#define LEFT_EDGE 0` | From now on, `LEFT_EDGE` means `0`. Farthest left column. It needs no memory. |
| 28 | `#define RIGHT_EDGE 152` | From now on, `RIGHT_EDGE` means `152`. Farthest right column. It needs no memory. |
| 30 | `#define TOP_EDGE 1` | From now on, `TOP_EDGE` means `1`. Highest row. It needs no memory. |
| 32 | `#define BOTTOM_EDGE 88` | From now on, `BOTTOM_EDGE` means `88`. Lowest row. It needs no memory. |
| 34 | `#define START_X 76` | From now on, `START_X` means `76`. Start column in pixels. It needs no memory. |
| 36 | `#define START_Y 68` | From now on, `START_Y` means `68`. Start row. It needs no memory. |
| 39 | `unsigned char g_keeper_x;` | The variable `g_keeper_x`: Left edge in pixels. It lies in the RAM. |
| 41 | `unsigned char g_keeper_y;` | The variable `g_keeper_y`: Top row. It lies in the RAM. |
| 43 | `unsigned char g_keeper_faces_left;` | The variable `g_keeper_faces_left`: 1 if the keeper faces left, else 0. It lies in the RAM. |
| 46 | `const unsigned char g_keeper_art[KEEPER_HEIGHT] =` | The table `g_keeper_art`: Keeper in a rain hat, holding a lantern. It never changes, so it lies in the ROM. |
| 47 | `{0x18, 0x3C, 0x18, 0x7E, 0x5B, 0x1B, 0x24, 0x66};` | This line has rows 0 to 7 of the keeper. As a picture: `...##...`, `..####..`, `...##...`, `.######.`, `.#.##.##`, `...##.##`, `..#..#..`, `.##..##.`. |
| 54 | `static unsigned char IsColumnFree(unsigned char x) {` | The function `IsColumnFree` begins here. Checks a pixel column next to the keeper. It gets the number `x`: Pixel column to check. It gives back: 1 if the keeper can enter it, else 0. |
| 55 | `g_room_probe_x = x;` | Puts `x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. |
| 56 | `g_room_probe_y = g_keeper_y;` | Puts `g_keeper_y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_keeper_y`: Top row. |
| 57 | `if (RoomIsWall())` | Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position. |
| 58 | `return 0;` | Leaves the function and gives back `0`. |
| 59 | `g_room_probe_y += KEEPER_HEIGHT - 1;` | Adds `KEEPER_HEIGHT - 1` to `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s. |
| 60 | `return !RoomIsWall();` | Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 61 | `}` | The end of the function `IsColumnFree`. |
| 68 | `static unsigned char IsRowFree(unsigned char y) {` | The function `IsRowFree` begins here. Checks a row above or below the keeper. It gets the number `y`: Row to check. It gives back: 1 if the keeper can enter it, else 0. |
| 69 | `g_room_probe_y = y;` | Puts `y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. |
| 70 | `g_room_probe_x = g_keeper_x;` | Puts `g_keeper_x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_keeper_x`: Left edge in pixels. |
| 71 | `if (RoomIsWall())` | Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position. |
| 72 | `return 0;` | Leaves the function and gives back `0`. |
| 73 | `g_room_probe_x += KEEPER_WIDTH - 1;` | Adds `KEEPER_WIDTH - 1` to `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `KEEPER_WIDTH` is `8`: Keeper width in pixels. |
| 74 | `return !RoomIsWall();` | Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 75 | `}` | The end of the function `IsRowFree`. |
| 80 | `static void WalkSideways(void) {` | The function `WalkSideways` begins here. Walks left or right. |
| 81 | `if (!(RIOT.swcha & JOY_LEFT)) {` | Is `!(RIOT.swcha & JOY_LEFT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 82 | `TIA.refp0 = FACE_LEFT;` | Puts `FACE_LEFT` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the keeper face left. |
| 83 | `g_keeper_faces_left = 1;` | Puts `1` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0. |
| 84 | `if (g_keeper_x != LEFT_EDGE &&` | Is `g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column. `IsColumnFree`: Checks a pixel column next to the keeper. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. |
| 85 | `IsColumnFree(g_keeper_x - 1))` | The question goes on. `&&` means “and”: this part must be true as well. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. |
| 86 | `--g_keeper_x;` | Takes 1 away from `g_keeper_x`. `g_keeper_x`: Left edge in pixels. |
| 87 | `} else if (!(RIOT.swcha & JOY_RIGHT)) {` | If not, one more question: is `!(RIOT.swcha & JOY_RIGHT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 88 | `TIA.refp0 = 0;` | Puts `0` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite. |
| 89 | `g_keeper_faces_left = 0;` | Puts `0` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0. |
| 90 | `if (g_keeper_x != RIGHT_EDGE &&` | Is `g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column. `IsColumnFree`: Checks a pixel column next to the keeper. `KEEPER_WIDTH` is `8`: Keeper width in pixels. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. |
| 91 | `IsColumnFree(g_keeper_x + KEEPER_WIDTH))` | The question goes on. `&&` means “and”: this part must be true as well. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. `KEEPER_WIDTH` is `8`: Keeper width in pixels. |
| 92 | `++g_keeper_x;` | Adds 1 to `g_keeper_x`. `g_keeper_x`: Left edge in pixels. |
| 93 | `}` | The end of this part. |
| 94 | `}` | The end of the function `WalkSideways`. |
| 99 | `static void WalkUpDown(void) {` | The function `WalkUpDown` begins here. Walks up or down. |
| 100 | `if (!(RIOT.swcha & JOY_UP)) {` | Is `!(RIOT.swcha & JOY_UP)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 101 | `if (g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1))` | Is `g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row. `IsRowFree`: Checks a row above or below the keeper. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. |
| 102 | `--g_keeper_y;` | Takes 1 away from `g_keeper_y`. `g_keeper_y`: Top row. |
| 103 | `} else if (!(RIOT.swcha & JOY_DOWN)) {` | If not, one more question: is `!(RIOT.swcha & JOY_DOWN)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 104 | `if (g_keeper_y != BOTTOM_EDGE &&` | Is `g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row. `IsRowFree`: Checks a row above or below the keeper. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s. `&&` means “and”: both sides must be true. `!=` asks if both sides are different. |
| 105 | `IsRowFree(g_keeper_y + KEEPER_HEIGHT))` | The question goes on. `&&` means “and”: this part must be true as well. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s. |
| 106 | `++g_keeper_y;` | Adds 1 to `g_keeper_y`. `g_keeper_y`: Top row. |
| 107 | `}` | The end of this part. |
| 108 | `}` | The end of the function `WalkUpDown`. |
| 110 | `void KeeperInit(void) {` | The function `KeeperInit` begins here. Puts the keeper at the start position. |
| 111 | `g_keeper_x = START_X;` | Puts `START_X` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `START_X` is `76`: Start column in pixels. |
| 112 | `g_keeper_y = START_Y;` | Puts `START_Y` into `g_keeper_y`. `g_keeper_y`: Top row. `START_Y` is `68`: Start row. |
| 113 | `TIA.colup0 = COLOR_COAT;` | Puts `COLOR_COAT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_COAT` is `0x1E`: Raincoat color, yellow. |
| 114 | `TIA.nusiz0 = SIZE_KEEPER;` | Puts `SIZE_KEEPER` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_KEEPER` is `0x20`: Normal width, and a shot four pixels wide. |
| 115 | `}` | The end of the function `KeeperInit`. |
| 117 | `void KeeperUpdate(void) {` | The function `KeeperUpdate` begins here. Walks with the joystick and stops at walls. |
| 119 | `WalkSideways();` | Calls the function `WalkSideways`: Walks left or right. After that, the program goes on here. The comment above it says why: One axis at a time, so the keeper slides along walls. |
| 120 | `WalkUpDown();` | Calls the function `WalkUpDown`: Walks up or down. After that, the program goes on here. |
| 121 | `}` | The end of the function `KeeperUpdate`. |

#### File: [`room.c`](0x0039_walls/room.c)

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

#### File: [`room.h`](0x0039_walls/room.h)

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

#### File: [`main.c`](0x0039_walls/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "item.h"
#include "keeper.h"
#include "kernel.h"
#include "room.h"
#include "shot.h"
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
    ShotClear();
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
}

/**
 * @brief Program entry point.
 */
void main(void) {
    StartGame();
    for (;;) {
        FrameBegin();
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
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 16 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 21 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 22 | `RoomInit();` | Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here. |
| 23 | `KeeperInit();` | Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here. |
| 24 | `ItemInit();` | Calls the function `ItemInit`: Hides the item sprite. After that, the program goes on here. |
| 25 | `ShotClear();` | Calls the function `ShotClear`: Removes both shots. After that, the program goes on here. |
| 26 | `}` | The end of the function `StartGame`. |
| 31 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Runs the game logic that fits in overscan. |
| 32 | `if (!(RIOT.swchb & SWITCH_RESET)) {` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 33 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 34 | `return;` | Leaves the function now. |
| 35 | `}` | The end of this part. |
| 36 | `KeeperUpdate();` | Calls the function `KeeperUpdate`: Walks with the joystick and stops at walls. After that, the program goes on here. |
| 37 | `}` | The end of the function `UpdateGame`. |
| 42 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 43 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 44 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 45 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 46 | `ItemUpdate();` | Calls the function `ItemUpdate`: Hides the floor item in the color of the wall. After that, the program goes on here. |
| 47 | `KernelPlaceSprites();` | Calls the function `KernelPlaceSprites`: Moves the sprites, shots and side wall into place. After that, the program goes on here. |
| 48 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 49 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the room, sprites, shots and carried item. After that, the program goes on here. |
| 50 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 51 | `UpdateGame();` | Calls the function `UpdateGame`: Runs the game logic that fits in overscan. After that, the program goes on here. |
| 52 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 53 | `}` | The end of the loop, back to its beginning. |
| 54 | `}` | The end of the function `main`. |

#### File: [`frame.c`](0x0039_walls/frame.c)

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

#### File: [`frame.h`](0x0039_walls/frame.h)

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

#### File: [`item.c`](0x0039_walls/item.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "item.h"
#include "room.h"
#include "room_data.h"
#include <atari2600.h>

/** Delays the item sprite until the keeper sprite is set. */
#define DELAY_ON 0x01
/** Row that hides the item, because it is off the screen. */
#define ROW_HIDDEN 200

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

/** Crank, foghorn, lens, key, two of the eel and the crab. */
const unsigned char g_item_art[] = {
    0xC0, 0xC0, 0xFE, 0x06, 0x06, 0x0F, 0x0F, 0x06, 0x03, 0x0F,
    0x3F, 0xFF, 0xFF, 0x3F, 0x0F, 0x03, 0x18, 0x3C, 0x5A, 0xDB,
    0xDB, 0x5A, 0x3C, 0x18, 0x00, 0x60, 0x90, 0x9F, 0x95, 0x65,
    0x00, 0x00, 0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10,
    0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00, 0xC3, 0x81,
    0xA5, 0x7E, 0xDB, 0x7E, 0xA5, 0x42};

void ItemInit(void) {
    g_item_held = ITEM_NONE;
    g_item_shown_y = ROW_HIDDEN;
    TIA.vdelp1 = DELAY_ON;
}

void ItemUpdate(void) {
    /* In the color of the wall, nothing shows. */
    g_item_floor_color = g_room_walls[g_room];
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "item.h"` | Brings in `item.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 13 | `#define DELAY_ON 0x01` | From now on, `DELAY_ON` means `0x01`. Delays the item sprite until the keeper sprite is set. It needs no memory. |
| 15 | `#define ROW_HIDDEN 200` | From now on, `ROW_HIDDEN` means `200`. Row that hides the item, because it is off the screen. It needs no memory. |
| 18 | `unsigned char g_item_held;` | The variable `g_item_held`: Item the keeper carries, or ITEM_NONE. It lies in the RAM. |
| 20 | `unsigned char g_item_floor_color;` | The variable `g_item_floor_color`: Color of the item sprite in the floor. It lies in the RAM. |
| 22 | `unsigned char g_item_shown_x;` | The variable `g_item_shown_x`: Left edge of the item on screen. It lies in the RAM. |
| 24 | `unsigned char g_item_shown_y;` | The variable `g_item_shown_y`: Top row of the item on screen. It lies in the RAM. |
| 26 | `unsigned char g_item_shown_art;` | The variable `g_item_shown_art`: First picture row of the item on screen. It lies in the RAM. |
| 29 | `const unsigned char g_item_art[] = {` | The table `g_item_art`: Crank, foghorn, lens, key, two of the eel and the crab. It never changes, so it lies in the ROM. |
| 30 | `0xC0, 0xC0, 0xFE, 0x06, 0x06, 0x0F, 0x0F, 0x06, 0x03, 0x0F,` | This line has rows 0 to 7 of the crank and rows 0 and 1 of the foghorn. |
| 31 | `0x3F, 0xFF, 0xFF, 0x3F, 0x0F, 0x03, 0x18, 0x3C, 0x5A, 0xDB,` | This line has rows 2 to 7 of the foghorn and rows 0 to 3 of the lens. |
| 32 | `0xDB, 0x5A, 0x3C, 0x18, 0x00, 0x60, 0x90, 0x9F, 0x95, 0x65,` | This line has rows 4 to 7 of the lens and rows 0 to 5 of the key. |
| 33 | `0x00, 0x00, 0x00, 0x06, 0x0B, 0x0F, 0x4C, 0xEC, 0xB8, 0x10,` | This line has rows 6 and 7 of the key and rows 0 to 7 of the eel. |
| 34 | `0x06, 0x0B, 0x0F, 0x0C, 0x9C, 0xF8, 0x60, 0x00, 0xC3, 0x81,` | This line has rows 0 to 7 of the eel, second picture and rows 0 and 1 of the crab. |
| 35 | `0xA5, 0x7E, 0xDB, 0x7E, 0xA5, 0x42};` | This line has rows 2 to 7 of the crab. |
| 37 | `void ItemInit(void) {` | The function `ItemInit` begins here. Hides the item sprite. |
| 38 | `g_item_held = ITEM_NONE;` | Puts `ITEM_NONE` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. |
| 39 | `g_item_shown_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `ROW_HIDDEN` is `200`: Row that hides the item, because it is off the screen. |
| 40 | `TIA.vdelp1 = DELAY_ON;` | Puts `DELAY_ON` into `TIA.vdelp1`. `TIA.vdelp1` makes the second sprite wait for the first. `DELAY_ON` is `0x01`: Delays the item sprite until the keeper sprite is set. |
| 41 | `}` | The end of the function `ItemInit`. |
| 43 | `void ItemUpdate(void) {` | The function `ItemUpdate` begins here. Hides the floor item in the color of the wall. |
| 45 | `g_item_floor_color = g_room_walls[g_room];` | Puts `g_room_walls[g_room]` into `g_item_floor_color`. `g_item_floor_color`: Color of the item sprite in the floor. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. The comment above it says why: In the color of the wall, nothing shows. |
| 46 | `}` | The end of the function `ItemUpdate`. |

#### File: [`item.h`](0x0039_walls/item.h)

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
 * @brief Hides the item sprite.
 */
void ItemInit(void);

/**
 * @brief Hides the floor item in the color of the wall.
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
| 26 | `extern unsigned char g_item_shown_x;` | The variable `g_item_shown_x`: Left edge of the item on screen, 0 to 152. It is made in another file. This line only says that it exists. |
| 28 | `extern unsigned char g_item_shown_y;` | The variable `g_item_shown_y`: Top row of the item on screen, or past the last row. It is made in another file. This line only says that it exists. |
| 30 | `extern unsigned char g_item_shown_art;` | The variable `g_item_shown_art`: First picture row of the item on screen. It is made in another file. This line only says that it exists. |
| 32 | `extern unsigned char g_item_floor_color;` | The variable `g_item_floor_color`: Color of the item sprite in the floor of the room. It is made in another file. This line only says that it exists. |
| 34 | `extern const unsigned char g_item_art[];` | The table `g_item_art`: Pictures of items and enemies, eight rows each. It is made in another file. This line only says that it exists. |
| 39 | `void ItemInit(void);` | Says that there is a function `ItemInit`. Its code is in another file. Hides the item sprite. |
| 44 | `void ItemUpdate(void);` | Says that there is a function `ItemUpdate`. Its code is in another file. Hides the floor item in the color of the wall. |
| 46 | `#endif` | The end of `#ifndef`. |

#### File: [`keeper.h`](0x0039_walls/keeper.h)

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
 * Call while the screen is blank.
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
| 34 | `void KeeperUpdate(void);` | Says that there is a function `KeeperUpdate`. Its code is in another file. Walks with the joystick and stops at walls. |
| 36 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.h`](0x0039_walls/kernel.h)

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

#### File: [`kernel.s`](0x0039_walls/kernel.s)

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

#### File: [`room_data.c`](0x0039_walls/room_data.c)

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

#### File: [`room_data.h`](0x0039_walls/room_data.h)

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

#### File: [`shot.c`](0x0039_walls/shot.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "shot.h"

/** Row that means there is no shot. */
#define ROW_NONE 200

/** Column of each shot. */
unsigned char g_shot_xs[SHOT_COUNT];
/** Row of each shot. */
unsigned char g_shot_ys[SHOT_COUNT];

void ShotClear(void) {
    g_shot_ys[SHOT_BLAST] = ROW_NONE;
    g_shot_ys[SHOT_SPIT] = ROW_NONE;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#define ROW_NONE 200` | From now on, `ROW_NONE` means `200`. Row that means there is no shot. It needs no memory. |
| 13 | `unsigned char g_shot_xs[SHOT_COUNT];` | The table `g_shot_xs`: Column of each shot. It lies in the RAM. |
| 15 | `unsigned char g_shot_ys[SHOT_COUNT];` | The table `g_shot_ys`: Row of each shot. It lies in the RAM. |
| 17 | `void ShotClear(void) {` | The function `ShotClear` begins here. Removes both shots. |
| 18 | `g_shot_ys[SHOT_BLAST] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `ROW_NONE` is `200`: Row that means there is no shot. |
| 19 | `g_shot_ys[SHOT_SPIT] = ROW_NONE;` | Puts `ROW_NONE` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot. |
| 20 | `}` | The end of the function `ShotClear`. |

#### File: [`shot.h`](0x0039_walls/shot.h)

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
| 27 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f16e  main
> stepWhile pc!=f0db  here the steps begin
```

### `WalkSideways` in `keeper.c`

#### Step 1 of 63, `keeper.c` line 81: `if (!(RIOT.swcha & JOY_LEFT)) {`

```text
> stepWhile pc!=f0fd      frame 1  line 230  cycle 3
F0DB  lda SWCHA
F0DE  and #$40
F0E0  bne $f0fd
A=40  X=5F  Y=27  SP=F9  PC=F0FD
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Is `!(RIOT.swcha & JOY_LEFT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 2 of 63, `keeper.c` line 87: `} else if (!(RIOT.swcha & JOY_RIGHT)) {`

```text
> stepWhile pc!=f11d      frame 1  line 230  cycle 12
F0FD  lda SWCHA
F100  and #$80
F102  bne $f11d
A=80  X=5F  Y=27  SP=F9  PC=F11D
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_RIGHT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 3 of 63, `keeper.c` line 94: `}`

```text
> stepWhile pc!=f078      frame 1  line 230  cycle 18
F11D  rts
A=80  X=5F  Y=27  SP=FB  PC=F078
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** The end of the function `WalkSideways`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

### `WalkUpDown` in `keeper.c`

The program runs through lines that you know. Type `stepWhile pc!=f11e` to go on.

#### Step 4 of 63, `keeper.c` line 100: `if (!(RIOT.swcha & JOY_UP)) {`

```text
> stepWhile pc!=f139      frame 1  line 230  cycle 30
F11E  lda SWCHA
F121  and #$10
F123  bne $f139
A=10  X=5F  Y=27  SP=FB  PC=F139
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Is `!(RIOT.swcha & JOY_UP)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 22.

#### Step 5 of 63, `keeper.c` line 103: `} else if (!(RIOT.swcha & JOY_DOWN)) {`

```text
> stepWhile pc!=f154      frame 1  line 230  cycle 39
F139  lda SWCHA
F13C  and #$20
F13E  bne $f154
A=20  X=5F  Y=27  SP=FB  PC=F154
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_DOWN)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 49.

#### Step 6 of 63, `keeper.c` line 108: `}`

```text
> stepWhile pc!=f186      frame 1  line 230  cycle 45
F154  rts
A=20  X=5F  Y=27  SP=FD  PC=F186
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** The end of the function `WalkUpDown`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 67.

---

**Hold the joystick to the left and up.** Start the program again, and type:

```text
> stepWhile pc!=f075  KeeperUpdate
> joy0Up 0  up is held
> joy0Left 0  left is held
> stepWhile pc!=f0e2  here the steps begin
```

#### Step 7 of 63, `keeper.c` line 82: `TIA.refp0 = FACE_LEFT;`

```text
> stepWhile pc!=f0e6      frame 1  line 230  cycle 7
F0E2  lda #$08
F0E4  sta refp0
A=08  X=5F  Y=27  SP=F9  PC=F0E6
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Puts `FACE_LEFT` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the keeper face left.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP0` gets `$08`.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 8 of 63, `keeper.c` line 83: `g_keeper_faces_left = 1;`

```text
> stepWhile pc!=f0eb      frame 1  line 230  cycle 13
F0E6  lda #$01
F0E8  sta g_keeper_faces_left
A=01  X=5F  Y=27  SP=F9  PC=F0EB
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44*01 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Puts `1` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** `g_keeper_faces_left` at `$A3` was 0 and is now **1**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 9 of 63, `keeper.c` line 84: `if (g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1))`

```text
> stepWhile pc!=f0f0      frame 1  line 230  cycle 19
F0EB  lda g_keeper_x
F0EE  beq $f0fc
A=4C  X=5F  Y=27  SP=F9  PC=F0F0
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column. `IsColumnFree`: Checks a pixel column next to the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 10 of 63, `keeper.c` line 85: `if (g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1))`

```text
> stepWhile pc!=f07b      frame 1  line 230  cycle 29
F0F0  sec
F0F1  sbc #$01
F0F3  jsr IsColumnFree
A=4B  X=5F  Y=27  SP=F7  PC=F07B
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *F5*F0 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column. `IsColumnFree`: Checks a pixel column next to the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 19.

### `IsColumnFree` in `keeper.c`

#### Step 11 of 63, `keeper.c` line 54: `static unsigned char IsColumnFree(unsigned char x) {`

```text
> stepWhile pc!=f07e      frame 1  line 230  cycle 59
F07B  jsr pusha
F3C3  ldy c_sp
F3C5  beq $f3ce
F3C7  dec c_sp
F3C9  ldy #$00
F3CB  sta (c_sp),y
F3CD  rts
A=4B  X=5F  Y=00  SP=F7  PC=F07E
$80  27 00*EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*4B   00 00 00 00 00 00*7D*F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** The function `IsColumnFree` begins here. Checks a pixel column next to the keeper. It gets the number `x`: Pixel column to check. It gives back: 1 if the keeper can enter it, else 0.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 109.

#### Step 12 of 63, `keeper.c` line 55: `g_room_probe_x = x;`

```text
> stepWhile pc!=f085      frame 1  line 230  cycle 70
F07E  ldy #$00
F080  lda (c_sp),y
F082  sta g_room_probe_x
A=4B  X=5F  Y=00  SP=F7  PC=F085
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00*4B 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 7D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Puts `x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159.
- **RAM:** `g_room_probe_x` at `$A6` was 0 and is now **75**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 142.

#### Step 13 of 63, `keeper.c` line 56: `g_room_probe_y = g_keeper_y;`

```text
> stepWhile pc!=f08b      frame 1  line 231  cycle 2
F085  lda g_keeper_y
F088  sta g_room_probe_y
A=44  X=5F  Y=00  SP=F7  PC=F08B
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B*44   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 7D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Puts `g_keeper_y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_keeper_y`: Top row.
- **RAM:** `g_room_probe_y` at `$A7` was 0 and is now **68**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 14 of 63, `keeper.c` line 57: `if (RoomIsWall())`

```text
> stepWhile pc!=f1c7      frame 1  line 231  cycle 8
F08B  jsr RoomIsWall
A=44  X=5F  Y=00  SP=F5  PC=F1C7
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00*8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

### `RoomIsWall` in `room.c`

#### Step 15 of 63, `room.c` line 56: `unsigned char column = g_room_probe_x >> 2;`

```text
> stepWhile pc!=f1cf      frame 1  line 231  cycle 20
F1C7  lda g_room_probe_x
F1CA  lsr a
F1CB  lsr a
F1CC  sta M0001
A=12  X=5F  Y=00  SP=F5  PC=F1CF
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44  *12 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Makes a small variable `column` for this function only, and puts `g_room_probe_x >> 2` into it. `g_room_probe_x`: Pixel column that RoomIsWall looks at.
- **RAM:** `M0001` at `$A8` was 0 and is now **18**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 16 of 63, `room.c` line 57: `unsigned char band = g_room_probe_y >> 3;`

```text
> stepWhile pc!=f1d8      frame 1  line 231  cycle 34
F1CF  lda g_room_probe_y
F1D2  lsr a
F1D3  lsr a
F1D4  lsr a
F1D5  sta M0002
A=08  X=5F  Y=00  SP=F5  PC=F1D8
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12*08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Makes a small variable `band` for this function only, and puts `g_room_probe_y >> 3` into it. `g_room_probe_y`: Row that RoomIsWall looks at.
- **RAM:** `M0002` at `$A9` was 0 and is now **8**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 34.

#### Step 17 of 63, `room.c` line 59: `if (g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END)`

```text
> stepWhile pc!=f1ee      frame 1  line 231  cycle 47
F1D8  ldy g_room
F1DB  lda g_room_blocks,y
F1DE  cmp #$01
F1E0  bne $f1ee
A=00  X=5F  Y=00  SP=F5  PC=F1EE
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_LEFT` is `1`: Column of the ball when it closes the left side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `LEFT_WALL_END` is `8`: First pixel past the left wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 73.

#### Step 18 of 63, `room.c` line 62: `if (g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL)`

```text
> stepWhile pc!=f204      frame 1  line 231  cycle 61
F1EE  ldy g_room
F1F1  lda g_room_blocks,y
F1F4  cmp #$99
F1F6  bne $f204
A=00  X=5F  Y=00  SP=F5  PC=F204
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_RIGHT` is `153`: Column of the ball when it closes the right side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `RIGHT_WALL` is `152`: First pixel of the right wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 115.

#### Step 19 of 63, `room.c` line 65: `band += g_room_first;`

```text
> stepWhile pc!=f20e      frame 1  line 231  cycle 75
F204  lda g_room_first
F207  clc
F208  adc M0002
F20B  sta M0002
A=08  X=5F  Y=00  SP=F5  PC=F20E
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Adds `g_room_first` to `band`. `g_room_first`: First table entry of the current room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 157.

#### Step 20 of 63, `room.c` line 66: `if (column >= HALF_COLUMNS)`

```text
> stepWhile pc!=f21e      frame 1  line 232  cycle 8
F20E  lda M0001
F211  cmp #$14
F213  bcc $f21e
A=12  X=5F  Y=00  SP=F5  PC=F21E
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `column >= HALF_COLUMNS` true? Then the next part runs. `HALF_COLUMNS` is `20`: Playfield columns in half a screen.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 21 of 63, `room.c` line 68: `if (column < 4)`

```text
> stepWhile pc!=f234      frame 1  line 232  cycle 17
F21E  lda M0001
F221  cmp #$04
F223  bcs $f234
A=12  X=5F  Y=00  SP=F5  PC=F234
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `column < 4` true? Then the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 22 of 63, `room.c` line 70: `if (column < 12)`

```text
> stepWhile pc!=f24a      frame 1  line 232  cycle 26
F234  lda M0001
F237  cmp #$0c
F239  bcs $f24a
A=12  X=5F  Y=00  SP=F5  PC=F24A
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `column < 12` true? Then the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 10.

#### Step 23 of 63, `room.c` line 72: `return g_room_pf2[band] & g_column_bits[column];`

```text
> stepWhile pc!=f258      frame 1  line 232  cycle 44
F24A  ldy M0002
F24D  lda g_room_pf2,y
F250  ldy M0001
F253  and g_column_bits,y
F256  ldx #$00
A=00  X=00  Y=12  SP=F5  PC=F258
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Leaves the function and gives back `g_room_pf2[band] & g_column_bits[column]`. `g_room_pf2`: Walls in columns 12 to 19 of each band. `g_column_bits`: Playfield bit of each column in the left half.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 64.

#### Step 24 of 63, `room.c` line 73: `}`

```text
> stepWhile pc!=f08e      frame 1  line 232  cycle 50
F258  rts
A=00  X=00  Y=12  SP=F7  PC=F08E
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** The end of the function `RoomIsWall`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 82.

#### Step 25 of 63, `keeper.c` line 57: `if (RoomIsWall())`

```text
> stepWhile pc!=f097      frame 1  line 232  cycle 55
F08E  tax
F08F  beq $f097
A=00  X=00  Y=12  SP=F7  PC=F097
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 44   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 97.

#### Step 26 of 63, `keeper.c` line 59: `g_room_probe_y += KEEPER_HEIGHT - 1;`

```text
> stepWhile pc!=f0a0      frame 1  line 232  cycle 67
F097  lda #$07
F099  clc
F09A  adc g_room_probe_y
F09D  sta g_room_probe_y
A=4B  X=00  Y=12  SP=F7  PC=F0A0
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B*4B   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Adds `KEEPER_HEIGHT - 1` to `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** `g_room_probe_y` at `$A7` was 68 and is now **75**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 133.

#### Step 27 of 63, `keeper.c` line 60: `return !RoomIsWall();`

```text
> stepWhile pc!=f1c7      frame 1  line 232  cycle 73
F0A0  jsr RoomIsWall
A=4B  X=00  Y=12  SP=F5  PC=F1C7
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 4B   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00*A2 F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 151.

The program runs through lines that you know. Type `stepWhile pc!=f0a3` to go on.

#### Step 28 of 63, `keeper.c` line 60: `return !RoomIsWall();`

```text
> stepWhile pc!=f0a8      frame 1  line 234  cycle 59
F0A3  jsr bnega
F381  tax
F382  bne L0
F384  lda #$01
F386  rts
F0A6  ldx #$00
A=01  X=00  Y=12  SP=F7  PC=F0A8
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00*A5 F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 109.

#### Step 29 of 63, `keeper.c` line 61: `}`

```text
> stepWhile pc!=f0f6      frame 1  line 235  cycle 0
F0A8  jmp incsp1
F3B8  inc c_sp
F3BA  bne $f3be
F3BE  rts
A=01  X=00  Y=12  SP=F9  PC=F0F6
$80  27 00*F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 A5 F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** The end of the function `IsColumnFree`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 30 of 63, `keeper.c` line 85: `if (g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1))`

```text
> stepWhile pc!=f0f9      frame 1  line 235  cycle 4
F0F6  tax
F0F7  beq $f0fc
A=01  X=01  Y=12  SP=F9  PC=F0F9
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 A5 F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_x != LEFT_EDGE && IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column. `IsColumnFree`: Checks a pixel column next to the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 31 of 63, `keeper.c` line 86: `--g_keeper_x;`

```text
> stepWhile pc!=f0fc      frame 1  line 235  cycle 10
F0F9  dec g_keeper_x
A=01  X=01  Y=12  SP=F9  PC=F0FC
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06*4B 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 A5 F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Takes 1 away from `g_keeper_x`. `g_keeper_x`: Left edge in pixels.
- **RAM:** `g_keeper_x` at `$A1` was 76 and is now **75**.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 32 of 63, `keeper.c` line 87: `} else if (!(RIOT.swcha & JOY_RIGHT)) {`

```text
> stepWhile pc!=f078      frame 1  line 235  cycle 16
F0FC  rts
A=01  X=01  Y=12  SP=FB  PC=F078
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 A5 F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_RIGHT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f125` to go on.

#### Step 33 of 63, `keeper.c` line 101: `if (g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1))`

```text
> stepWhile pc!=f0ab      frame 1  line 235  cycle 45
F125  lda g_keeper_y
F128  cmp #$01
F12A  beq $f138
F12C  sec
F12D  sbc #$01
F12F  jsr IsRowFree
A=43  X=01  Y=12  SP=F9  PC=F0AB
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4B   00 00 00 00 00 00 A5 F0   F5 F0*31*F1 85 F1 16 F0
```

- **What:** Is `g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row. `IsRowFree`: Checks a row above or below the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 67.

### `IsRowFree` in `keeper.c`

#### Step 34 of 63, `keeper.c` line 68: `static unsigned char IsRowFree(unsigned char y) {`

```text
> stepWhile pc!=f0ae      frame 1  line 235  cycle 75
F0AB  jsr pusha
F3C3  ldy c_sp
F3C5  beq $f3ce
F3C7  dec c_sp
F3C9  ldy #$00
F3CB  sta (c_sp),y
F3CD  rts
A=43  X=01  Y=00  SP=F9  PC=F0AE
$80  27 00*EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*43   00 00 00 00 00 00 A5 F0  *AD F0 31 F1 85 F1 16 F0
```

- **What:** The function `IsRowFree` begins here. Checks a row above or below the keeper. It gets the number `y`: Row to check. It gives back: 1 if the keeper can enter it, else 0.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 157.

#### Step 35 of 63, `keeper.c` line 69: `g_room_probe_y = y;`

```text
> stepWhile pc!=f0b5      frame 1  line 236  cycle 10
F0AE  ldy #$00
F0B0  lda (c_sp),y
F0B2  sta g_room_probe_y
A=43  X=01  Y=00  SP=F9  PC=F0B5
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B*43   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   AD F0 31 F1 85 F1 16 F0
```

- **What:** Puts `y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95.
- **RAM:** `g_room_probe_y` at `$A7` was 75 and is now **67**.
- **Picture:** The beam is in line 236 after the vertical sync, in the dark part at the left.

#### Step 36 of 63, `keeper.c` line 70: `g_room_probe_x = g_keeper_x;`

```text
> stepWhile pc!=f0bb      frame 1  line 236  cycle 18
F0B5  lda g_keeper_x
F0B8  sta g_room_probe_x
A=4B  X=01  Y=00  SP=F9  PC=F0BB
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B 43   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   AD F0 31 F1 85 F1 16 F0
```

- **What:** Puts `g_keeper_x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_keeper_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 236 after the vertical sync, in the dark part at the left.

#### Step 37 of 63, `keeper.c` line 71: `if (RoomIsWall())`

```text
> stepWhile pc!=f1c7      frame 1  line 236  cycle 24
F0BB  jsr RoomIsWall
A=4B  X=01  Y=00  SP=F7  PC=F1C7
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B 43   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0  *BD F0 31 F1 85 F1 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 236 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f0be` to go on.

#### Step 38 of 63, `keeper.c` line 71: `if (RoomIsWall())`

```text
> stepWhile pc!=f0c7      frame 1  line 237  cycle 71
F0BE  tax
F0BF  beq $f0c7
A=00  X=00  Y=12  SP=F9  PC=F0C7
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 4B 43   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   BD F0 31 F1 85 F1 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 145.

#### Step 39 of 63, `keeper.c` line 73: `g_room_probe_x += KEEPER_WIDTH - 1;`

```text
> stepWhile pc!=f0d0      frame 1  line 238  cycle 7
F0C7  lda #$07
F0C9  clc
F0CA  adc g_room_probe_x
F0CD  sta g_room_probe_x
A=52  X=00  Y=12  SP=F9  PC=F0D0
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00*52 43   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   BD F0 31 F1 85 F1 16 F0
```

- **What:** Adds `KEEPER_WIDTH - 1` to `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** `g_room_probe_x` at `$A6` was 75 and is now **82**.
- **Picture:** The beam is in line 238 after the vertical sync, in the dark part at the left.

#### Step 40 of 63, `keeper.c` line 74: `return !RoomIsWall();`

```text
> stepWhile pc!=f1c7      frame 1  line 238  cycle 13
F0D0  jsr RoomIsWall
A=52  X=00  Y=12  SP=F7  PC=F1C7
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 52 43   12 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0  *D2 F0 31 F1 85 F1 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 238 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f215` to go on.

#### Step 41 of 63, `room.c` line 67: `column = LAST_COLUMN - column;`

```text
> stepWhile pc!=f21e      frame 1  line 239  cycle 24
F215  lda #$27
F217  sec
F218  sbc M0001
F21B  sta M0001
A=13  X=00  Y=00  SP=F7  PC=F21E
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 52 43  *13 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   D2 F0 31 F1 85 F1 16 F0
```

- **What:** Puts `LAST_COLUMN - column` into `column`. `LAST_COLUMN` is `39`: Last playfield column of the whole screen.
- **RAM:** `M0001` at `$A8` was 20 and is now **19**.
- **Picture:** The beam is in line 239 after the vertical sync, at pixel 4.

The program runs through lines that you know. Type `stepWhile pc!=f0d3` to go on.

#### Step 42 of 63, `keeper.c` line 74: `return !RoomIsWall();`

```text
> stepWhile pc!=f0d8      frame 1  line 240  cycle 10
F0D3  jsr bnega
F381  tax
F382  bne L0
F384  lda #$01
F386  rts
F0D6  ldx #$00
A=01  X=00  Y=13  SP=F9  PC=F0D8
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 52 43   13 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0  *D5 F0 31 F1 85 F1 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 240 after the vertical sync, in the dark part at the left.

#### Step 43 of 63, `keeper.c` line 75: `}`

```text
> stepWhile pc!=f132      frame 1  line 240  cycle 27
F0D8  jmp incsp1
F3B8  inc c_sp
F3BA  bne $f3be
F3BE  rts
A=01  X=00  Y=13  SP=FB  PC=F132
$80  27 00*F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 52 43   13 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   D5 F0 31 F1 85 F1 16 F0
```

- **What:** The end of the function `IsRowFree`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 240 after the vertical sync, at pixel 13.

#### Step 44 of 63, `keeper.c` line 101: `if (g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1))`

```text
> stepWhile pc!=f135      frame 1  line 240  cycle 31
F132  tax
F133  beq $f138
A=01  X=01  Y=13  SP=FB  PC=F135
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 44 01 00 00 52 43   13 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   D5 F0 31 F1 85 F1 16 F0
```

- **What:** Is `g_keeper_y != TOP_EDGE && IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row. `IsRowFree`: Checks a row above or below the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 240 after the vertical sync, at pixel 25.

#### Step 45 of 63, `keeper.c` line 102: `--g_keeper_y;`

```text
> stepWhile pc!=f138      frame 1  line 240  cycle 37
F135  dec g_keeper_y
A=01  X=01  Y=13  SP=FB  PC=F138
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B*43 01 00 00 52 43   13 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   D5 F0 31 F1 85 F1 16 F0
```

- **What:** Takes 1 away from `g_keeper_y`. `g_keeper_y`: Top row.
- **RAM:** `g_keeper_y` at `$A2` was 68 and is now **67**.
- **Picture:** The beam is in line 240 after the vertical sync, at pixel 43.

#### Step 46 of 63, `keeper.c` line 103: `} else if (!(RIOT.swcha & JOY_DOWN)) {`

```text
> stepWhile pc!=f186      frame 1  line 240  cycle 43
F138  rts
A=01  X=01  Y=13  SP=FD  PC=F186
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4B 43 01 00 00 52 43   13 08 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43   00 00 00 00 00 00 A5 F0   D5 F0 31 F1 85 F1 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_DOWN)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 240 after the vertical sync, at pixel 61.

---

**Hold the joystick to the right and down.** Start the program again, and type:

```text
> stepWhile pc!=f075  KeeperUpdate
> joy0Down 0  down is held
> joy0Right 0  right is held
> stepWhile pc!=f104  here the steps begin
```

#### Step 47 of 63, `keeper.c` line 88: `TIA.refp0 = 0;`

```text
> stepWhile pc!=f106      frame 1  line 230  cycle 14
F104  sta refp0
A=00  X=5F  Y=27  SP=F9  PC=F106
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Puts `0` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP0` gets `$00`.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 48 of 63, `keeper.c` line 89: `g_keeper_faces_left = 0;`

```text
> stepWhile pc!=f109      frame 1  line 230  cycle 18
F106  sta g_keeper_faces_left
A=00  X=5F  Y=27  SP=F9  PC=F109
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Puts `0` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 49 of 63, `keeper.c` line 90: `if (g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH))`

```text
> stepWhile pc!=f110      frame 1  line 230  cycle 26
F109  lda g_keeper_x
F10C  cmp #$98
F10E  beq $f119
A=4C  X=5F  Y=27  SP=F9  PC=F110
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   97 F1 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column. `IsColumnFree`: Checks a pixel column next to the keeper. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 10.

#### Step 50 of 63, `keeper.c` line 91: `if (g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH))`

```text
> stepWhile pc!=f07b      frame 1  line 230  cycle 36
F110  clc
F111  adc #$08
F113  jsr IsColumnFree
A=54  X=5F  Y=27  SP=F7  PC=F07B
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 00 00   00 00 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *15 F1 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column. `IsColumnFree`: Checks a pixel column next to the keeper. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 40.

The program runs through lines that you know. Type `stepWhile pc!=f116` to go on.

#### Step 51 of 63, `keeper.c` line 91: `if (g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH))`

```text
> stepWhile pc!=f11a      frame 1  line 235  cycle 34
F116  tax
F117  bne $f11a
A=01  X=01  Y=12  SP=F9  PC=F11A
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4C 44 00 00 00 54 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 54   00 00 00 00 00 00 A5 F0   15 F1 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_x != RIGHT_EDGE && IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column. `IsColumnFree`: Checks a pixel column next to the keeper. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 34.

#### Step 52 of 63, `keeper.c` line 92: `++g_keeper_x;`

```text
> stepWhile pc!=f11d      frame 1  line 235  cycle 40
F11A  inc g_keeper_x
A=01  X=01  Y=12  SP=F9  PC=F11D
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06*4D 44 00 00 00 54 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 54   00 00 00 00 00 00 A5 F0   15 F1 77 F0 85 F1 16 F0
```

- **What:** Adds 1 to `g_keeper_x`. `g_keeper_x`: Left edge in pixels.
- **RAM:** `g_keeper_x` at `$A1` was 76 and is now **77**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 52.

The program runs through lines that you know. Type `stepWhile pc!=f140` to go on.

#### Step 53 of 63, `keeper.c` line 104: `if (g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT))`

```text
> stepWhile pc!=f147      frame 1  line 235  cycle 74
F140  lda g_keeper_y
F143  cmp #$58
F145  beq $f150
A=44  X=01  Y=12  SP=FB  PC=F147
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4D 44 00 00 00 54 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 54   00 00 00 00 00 00 A5 F0   15 F1 77 F0 85 F1 16 F0
```

- **What:** Is `g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row. `IsRowFree`: Checks a row above or below the keeper. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 154.

#### Step 54 of 63, `keeper.c` line 105: `if (g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT))`

```text
> stepWhile pc!=f0ab      frame 1  line 236  cycle 8
F147  clc
F148  adc #$08
F14A  jsr IsRowFree
A=4C  X=01  Y=12  SP=F9  PC=F0AB
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4D 44 00 00 00 54 4B   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 54   00 00 00 00 00 00 A5 F0   15 F1*4C*F1 85 F1 16 F0
```

- **What:** Is `g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row. `IsRowFree`: Checks a row above or below the keeper. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 236 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f14d` to go on.

#### Step 55 of 63, `keeper.c` line 105: `if (g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT))`

```text
> stepWhile pc!=f151      frame 1  line 240  cycle 71
F14D  tax
F14E  bne $f151
A=01  X=01  Y=12  SP=FB  PC=F151
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4D 44 00 00 00 54 4C   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4C   00 00 00 00 00 00 A5 F0   D5 F0 4C F1 85 F1 16 F0
```

- **What:** Is `g_keeper_y != BOTTOM_EDGE && IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row. `IsRowFree`: Checks a row above or below the keeper. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 240 after the vertical sync, at pixel 145.

#### Step 56 of 63, `keeper.c` line 106: `++g_keeper_y;`

```text
> stepWhile pc!=f154      frame 1  line 241  cycle 1
F151  inc g_keeper_y
A=01  X=01  Y=12  SP=FB  PC=F154
$80  27 00 F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 4D*45 00 00 00 54 4C   12 09 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 4C   00 00 00 00 00 00 A5 F0   D5 F0 4C F1 85 F1 16 F0
```

- **What:** Adds 1 to `g_keeper_y`. `g_keeper_y`: Top row.
- **RAM:** `g_keeper_y` at `$A2` was 68 and is now **69**.
- **Picture:** The beam is in line 241 after the vertical sync, in the dark part at the left.

---

**Stand below a rock, and walk up.** Start the program again, and type:

```text
> stepWhile pc!=f075  KeeperUpdate
> joy0Up 0  up is held
> ram $a1 #28  g_keeper_x = 28
> ram $a2 #40  g_keeper_y = 40
> stepWhile pc!=f23b  here the steps begin
```

#### Step 57 of 63, `room.c` line 71: `return g_room_pf1[band] & g_column_bits[column];`

```text
> stepWhile pc!=f0be      frame 1  line 232  cycle 67
F23B  ldy M0002
F23E  ldx #$00
F240  lda g_room_pf1,y
F243  ldy M0001
F246  and g_column_bits,y
F249  rts
A=10  X=00  Y=07  SP=F9  PC=F0BE
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 1C 28 00 00 00 1C 27   07 04 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 27   00 00 00 00 00 00 00 00   BD F0 31 F1 85 F1 16 F0
```

- **What:** Leaves the function and gives back `g_room_pf1[band] & g_column_bits[column]`. `g_room_pf1`: Walls in columns 4 to 11 of each band. `g_column_bits`: Playfield bit of each column in the left half.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 133.

The program runs through lines that you know. Type `stepWhile pc!=f0c1` to go on.

#### Step 58 of 63, `keeper.c` line 72: `return 0;`

```text
> stepWhile pc!=f132      frame 1  line 233  cycle 16
F0C1  ldx #$00
F0C3  txa
F0C4  jmp incsp1
F3B8  inc c_sp
F3BA  bne $f3be
F3BE  rts
A=00  X=00  Y=07  SP=FB  PC=F132
$80  27 00*F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 1C 28 00 00 00 1C 27   07 04 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 27   00 00 00 00 00 00 00 00   BD F0 31 F1 85 F1 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

---

**Put the keeper to the left of a rock, and walk to the right.** Start the program again, and type:

```text
> stepWhile pc!=f075  KeeperUpdate
> joy0Right 0  right is held
> ram $a1 #16  g_keeper_x = 16
> ram $a2 #24  g_keeper_y = 24
> stepWhile pc!=f091  here the steps begin
```

#### Step 59 of 63, `keeper.c` line 58: `return 0;`

```text
> stepWhile pc!=f116      frame 1  line 233  cycle 5
F091  ldx #$00
F093  txa
F094  jmp incsp1
F3B8  inc c_sp
F3BA  bne $f3be
F3BE  rts
A=00  X=00  Y=06  SP=F9  PC=F116
$80  27 00*F0 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 10 18 00 00 00 18 18   06 03 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 18   00 00 00 00 00 00 8D F0   15 F1 77 F0 85 F1 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

---

**Put the keeper onto the Pier, at its closed right side, and walk to the right.** Start the program again, and type:

```text
> stepWhile pc!=f075  KeeperUpdate
> joy0Right 0  right is held
> ram $a4 #1  g_room = 1
> ram $a5 #12  g_room_first = 12
> ram $a1 #144  g_keeper_x = 144
> ram $a2 #40  g_keeper_y = 40
> stepWhile pc!=f1f8  here the steps begin
```

#### Step 60 of 63, `room.c` line 63: `if (g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL)`

```text
> stepWhile pc!=f1ff      frame 1  line 231  cycle 74
F1F8  lda g_room_probe_x
F1FB  cmp #$98
F1FD  bcc $f204
A=98  X=5F  Y=01  SP=F5  PC=F1FF
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 90 28 00 01 0C 98 28   26 05 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 98   00 00 00 00 00 00 8D F0   15 F1 77 F0 85 F1 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_RIGHT` is `153`: Column of the ball when it closes the right side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `RIGHT_WALL` is `152`: First pixel of the right wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 154.

#### Step 61 of 63, `room.c` line 64: `return 1;`

```text
> stepWhile pc!=f08e      frame 1  line 232  cycle 8
F1FF  ldx #$00
F201  lda #$01
F203  rts
A=01  X=00  Y=01  SP=F7  PC=F08E
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 90 28 00 01 0C 98 28   26 05 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 98   00 00 00 00 00 00 8D F0   15 F1 77 F0 85 F1 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

---

**Put the keeper into the Boathouse, at its closed left side, and walk to the left.** Start the program again, and type:

```text
> stepWhile pc!=f075  KeeperUpdate
> joy0Left 0  left is held
> ram $a4 #2  g_room = 2
> ram $a5 #24  g_room_first = 24
> ram $a1 #8  g_keeper_x = 8
> ram $a2 #40  g_keeper_y = 40
> stepWhile pc!=f1e2  here the steps begin
```

#### Step 62 of 63, `room.c` line 60: `if (g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END)`

```text
> stepWhile pc!=f1e9      frame 1  line 231  cycle 54
F1E2  lda g_room_probe_x
F1E5  cmp #$08
F1E7  bcs $f1ee
A=07  X=5F  Y=02  SP=F5  PC=F1E9
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 08 28 01 02 18 07 28   01 05 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 07   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_LEFT` is `1`: Column of the ball when it closes the left side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `LEFT_WALL_END` is `8`: First pixel past the left wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 94.

#### Step 63 of 63, `room.c` line 61: `return 1;`

```text
> stepWhile pc!=f08e      frame 1  line 231  cycle 64
F1E9  ldx #$00
F1EB  lda #$01
F1ED  rts
A=01  X=00  Y=02  SP=F7  PC=F08E
$80  27 00 EF 00 00 00 00 00   00 00 F5 F5 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 04 00 C8 00
$A0  06 08 28 01 02 18 07 28   01 05 00 00 C8 C8 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 07   00 00 00 00 00 00 8D F0   F5 F0 77 F0 85 F1 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 124.

### Lines that did not run

These lines never ran in our recordings:

- `room.c` line 69: `return g_room_pf0[band] & g_column_bits[column];`

---

[Back to Week 57](WEEK57.md) | [All weeks](../README.md#syllabus)

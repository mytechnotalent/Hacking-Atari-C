# Week 68: Your Own Game: A Starter and a Plan

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Start a new game from tested parts
- Draw your own rooms and sprites
- Change a game in small steps
- Know where to go from here

This week belongs to **Chapter 68: Your own game** of the [FREE book, Part 6: Game 4: Lampkeeper](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 67

Last week was about *The Full Game: Where Every Byte Went*. You should be able to explain these sentences in your own words:

- The game has 12 C files and one assembly file, and each has one job.
- It uses 3,618 bytes of ROM and 93 bytes of RAM, plus the stack.
- The order of the calls in the main loop is a decision, not an accident.
- C needs more space than assembly, but less of your time.
- Small steps and tests keep a program healthy.

---

| ![Stella](img/WEEK68-FIG01.png) | ![Stella](img/WEEK68-FIG02.png) |
| :---: | :---: |
| *A starter: catch nine stars.* | *On the way to the first star.* |

| ![Stella](img/WEEK68-FIG03.png) |
| :---: |
| *Caught! The floor shows a 1, and the next star is there.* |

---

## Part 1: Do not begin with nothing

No professional begins with an empty file. You have four complete games, and each one can be the start of yours: Star Catch for something with lanes, Vault Chase for a maze, Sky Swarm for a shooter, and Lampkeeper for an adventure. We take the last one, because it has the most parts that work: frame, kernel, keeper, room and sound. This week puts them together into a very small game. Nine stars appear one after the other, and the floor shows how many you have. After the ninth the song plays.

Seven files are the same as in *Lampkeeper*. New are only `star.c`, a room with a new drawing, and other pictures.

Make a copy for yourself, and work there:

```powershell
PS> Copy-Item -Recurse WEEK68\0x0044_your-game mygame
PS> .\book\build_chapter.ps1 -Folder mygame -Run
```

---

## Part 2: The new part

**A look into [`star.c`](0x0044_your-game/star.c):**

```c
void StarUpdate(void) {
    if (g_item_held == STAR_COUNT || !IsTouched())
        return;
    ++g_item_held;
    SoundPlay(SOUND_PICK_UP);
    if (g_item_held == STAR_COUNT)
        SoundPlaySong();
}
```

The number of the next star is the same as the number of stars that you have. So one box is enough for both. And the kernel shows the picture with this number in the floor. In *Lampkeeper* it is the item in the hand. Here the first ten pictures are the digits from 0 to 9, and so the same kernel shows a **score**. It never knew the difference.

**A look into [`star.c`](0x0044_your-game/star.c):**

```c
void StarShow(void) {
    g_item_shown_y = ROW_HIDDEN;
    if (g_item_held == STAR_COUNT ||
        g_star_rooms[g_item_held] != g_room)
        return;
    g_item_shown_x = g_star_xs[g_item_held];
    g_item_shown_y = g_star_ys[g_item_held];
    g_item_shown_art = ART_STAR;
    TIA.colup1 = COLOR_STAR;
    TIA.nusiz1 = SIZE_STAR;
}
```

---

## Part 3: Five small changes

Change one thing at a time, and run it after each one:

| **Change**                | **Where**                               |
| ------------------------- | --------------------------------------- |
| The color of the keeper   | `COLOR_COAT` in `keeper.c`              |
| The picture of the keeper | `g_keeper_art` in `keeper.c`            |
| The places of the stars   | `g_star_xs` and `g_star_ys` in `star.c` |
| The drawing of the room   | `room_data.c`, or with `pack_rooms.py`  |
| The song                  | `g_notes` and `g_beats` in `sound.c`    |

---

## Part 4: Five bigger changes

You have seen all of this in this book:

1. **More rooms.** Draw them in a text file, and let `pack_rooms.py` make the tables. The stars already have a table with their room.
2. **An enemy.** Take `crab.c` from [chapter 63](../WEEK63/WEEK63.md). The sprite must take turns, as in [chapter 60](../WEEK60/WEEK60.md).
3. **A clock.** Give the player 30 seconds. A counter for frames and one for seconds are enough.
4. **Something to shoot at.** Take `shot.c` from [chapter 65](../WEEK65/WEEK65.md).
5. **States.** A title at the beginning and an end, as in [chapter 66](../WEEK66/WEEK66.md).

---

## Part 5: How to make a game that gets finished

Most games are never finished. It is not because they are too hard. It is because they are too big. Here is a plan that works:

1. **Say it in one sentence.** "You catch stars, but a crab steals them." If you need three sentences, make it smaller.
2. **Make it playable on the first day.** Ugly is fine. A square can be the hero.
3. **Ask every day: is it fun?** If not, change the rule, not the colors.
4. **Let somebody else play.** Do not explain anything, and do not help. Only watch. It hurts, and you learn everything.
5. **Stop.** Finished is better than perfect.

---

## Part 6: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0044_your-game`](0x0044_your-game)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK68/
|   +-- 0x0044_your-game/
|   |   +-- frame.c
|   |   +-- frame.h
|   |   +-- keeper.c
|   |   +-- keeper.h
|   |   +-- kernel.h
|   |   +-- kernel.s
|   |   +-- main.c
|   |   +-- room.c
|   |   +-- room.h
|   |   +-- room_data.c
|   |   +-- room_data.h
|   |   +-- shot.c
|   |   +-- shot.h
|   |   +-- sound.c
|   |   +-- sound.h
|   |   +-- star.c
|   |   +-- star.h
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK68.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 7: Hands-On Tutorial - Your own game

### Step 1: Review the Source Code

Here is the **complete** program: 1174 lines, in the folder [`0x0044_your-game`](0x0044_your-game). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                                      | **What it is**                                              | **This week**                                     |
| --------------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------- |
| [`main.c`](0x0044_your-game/main.c)           | The main loop. Here the program begins                      | new or changed: `StartGame`, `UpdateGame`, `main` |
| [`room_data.c`](0x0044_your-game/room_data.c) | Tables with the walls of all rooms, made by `pack_rooms.py` | new or changed: some lines                        |
| [`star.c`](0x0044_your-game/star.c)           | The stars and the score                                     | new                                               |
| [`star.h`](0x0044_your-game/star.h)           | The names in `star.c` that other files may use              | new                                               |
| [`frame.c`](0x0044_your-game/frame.c)         | Vertical sync, vertical blank, overscan and the timer       | same as before                                    |
| [`frame.h`](0x0044_your-game/frame.h)         | The names in `frame.c` that other files may use             | same as before                                    |
| [`keeper.c`](0x0044_your-game/keeper.c)       | The keeper: walking, the edges and the walls                | same as before                                    |
| [`keeper.h`](0x0044_your-game/keeper.h)       | The names in `keeper.c` that other files may use            | same as before                                    |
| [`kernel.h`](0x0044_your-game/kernel.h)       | The names in `kernel.s`                                     | same as before                                    |
| [`kernel.s`](0x0044_your-game/kernel.s)       | Draws the picture line by line, in assembly                 | same as before                                    |
| [`room.c`](0x0044_your-game/room.c)           | The rooms, the walls and the way from room to room          | same as before                                    |
| [`room.h`](0x0044_your-game/room.h)           | The names in `room.c` that other files may use              | same as before                                    |
| [`room_data.h`](0x0044_your-game/room_data.h) | The names in `room_data.c` that other files may use         | same as before                                    |
| [`shot.c`](0x0044_your-game/shot.c)           | The blast of the horn and the spit of the eel               | same as before                                    |
| [`shot.h`](0x0044_your-game/shot.h)           | The names in `shot.c` that other files may use              | same as before                                    |
| [`sound.c`](0x0044_your-game/sound.c)         | Sound effects and the song                                  | same as before                                    |
| [`sound.h`](0x0044_your-game/sound.h)         | The names in `sound.c` that other files may use             | same as before                                    |

#### File: [`main.c`](0x0044_your-game/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "keeper.h"
#include "kernel.h"
#include "room.h"
#include "shot.h"
#include "sound.h"
#include "star.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    RoomInit();
    KeeperInit();
    StarInit();
    ShotClear();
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
    StarUpdate();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    StartGame();
    for (;;) {
        FrameBegin();
        SoundUpdate();
        StarShow();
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
| 8 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "shot.h"` | Brings in `shot.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "star.h"` | Brings in `star.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 17 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 22 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 23 | `RoomInit();` | Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here. |
| 24 | `KeeperInit();` | Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here. |
| 25 | `StarInit();` | Calls the function `StarInit`: Starts with a score of 0. After that, the program goes on here. |
| 26 | `ShotClear();` | Calls the function `ShotClear`: Removes both shots. After that, the program goes on here. |
| 27 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 28 | `}` | The end of the function `StartGame`. |
| 33 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Runs the game logic that fits in overscan. |
| 34 | `if (!(RIOT.swchb & SWITCH_RESET)) {` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 35 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 36 | `return;` | Leaves the function now. |
| 37 | `}` | The end of this part. |
| 38 | `KeeperUpdate();` | Calls the function `KeeperUpdate`: Walks with the joystick and stops at walls. After that, the program goes on here. |
| 39 | `StarUpdate();` | Calls the function `StarUpdate`: Catches the star when the keeper touches it. After that, the program goes on here. |
| 40 | `}` | The end of the function `UpdateGame`. |
| 45 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 46 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 47 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 48 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 49 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of the sound and the song. After that, the program goes on here. |
| 50 | `StarShow();` | Calls the function `StarShow`: Shows the next star, if it is in this room. After that, the program goes on here. |
| 51 | `KernelPlaceSprites();` | Calls the function `KernelPlaceSprites`: Moves the sprites, shots and side wall into place. After that, the program goes on here. |
| 52 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 53 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the room, sprites, shots and carried item. After that, the program goes on here. |
| 54 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 55 | `UpdateGame();` | Calls the function `UpdateGame`: Runs the game logic that fits in overscan. After that, the program goes on here. |
| 56 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 57 | `}` | The end of the loop, back to its beginning. |
| 58 | `}` | The end of the function `main`. |

#### File: [`room_data.c`](0x0044_your-game/room_data.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "room_data.h"

/** Walls in columns 0 to 3 of each band. */
const unsigned char g_room_pf0[] = {0xF0,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0x30,
                                    0xF0};
/** Walls in columns 4 to 11 of each band. */
const unsigned char g_room_pf1[] = {0xFF,
                                    0x00,
                                    0x00,
                                    0x0C,
                                    0x0C,
                                    0x00,
                                    0x00,
                                    0x0C,
                                    0x0C,
                                    0x00,
                                    0x00,
                                    0xFF};
/** Walls in columns 12 to 19 of each band. */
const unsigned char g_room_pf2[] = {0xFF,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0xC0,
                                    0xC0,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0x00,
                                    0xFF};
/** First wall table entry of each room. */
const unsigned char g_room_firsts[] = {0x00};
/** Column of the wall that closes one side, or 0. */
const unsigned char g_room_blocks[] = {0x00};
/** Ground color of each room. */
const unsigned char g_room_ground[] = {0x80};
/** Wall color of each room. */
const unsigned char g_room_walls[] = {0x56};
/** Room above each room. */
const unsigned char g_room_up[] = {0x00};
/** Room below each room. */
const unsigned char g_room_down[] = {0x00};
/** Room to the left of each room. */
const unsigned char g_room_left[] = {0x00};
/** Room to the right of each room. */
const unsigned char g_room_right[] = {0x00};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "room_data.h"` | Brings in `room_data.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `const unsigned char g_room_pf0[] = {0xF0,` | The table `g_room_pf0`: Walls in columns 0 to 3 of each band. It never changes, so it lies in the ROM. This line has band 0 of the room. |
| 11 | `0x30,` | This line has band 1 of the room. |
| 12 | `0x30,` | This line has band 2 of the room. |
| 13 | `0x30,` | This line has band 3 of the room. |
| 14 | `0x30,` | This line has band 4 of the room. |
| 15 | `0x30,` | This line has band 5 of the room. |
| 16 | `0x30,` | This line has band 6 of the room. |
| 17 | `0x30,` | This line has band 7 of the room. |
| 18 | `0x30,` | This line has band 8 of the room. |
| 19 | `0x30,` | This line has band 9 of the room. |
| 20 | `0x30,` | This line has band 10 of the room. |
| 21 | `0xF0};` | This line has band 11 of the room. |
| 23 | `const unsigned char g_room_pf1[] = {0xFF,` | The table `g_room_pf1`: Walls in columns 4 to 11 of each band. It never changes, so it lies in the ROM. This line has band 0 of the room. |
| 24 | `0x00,` | This line has band 1 of the room. |
| 25 | `0x00,` | This line has band 2 of the room. |
| 26 | `0x0C,` | This line has band 3 of the room. |
| 27 | `0x0C,` | This line has band 4 of the room. |
| 28 | `0x00,` | This line has band 5 of the room. |
| 29 | `0x00,` | This line has band 6 of the room. |
| 30 | `0x0C,` | This line has band 7 of the room. |
| 31 | `0x0C,` | This line has band 8 of the room. |
| 32 | `0x00,` | This line has band 9 of the room. |
| 33 | `0x00,` | This line has band 10 of the room. |
| 34 | `0xFF};` | This line has band 11 of the room. |
| 36 | `const unsigned char g_room_pf2[] = {0xFF,` | The table `g_room_pf2`: Walls in columns 12 to 19 of each band. It never changes, so it lies in the ROM. This line has band 0 of the room. |
| 37 | `0x00,` | This line has band 1 of the room. |
| 38 | `0x00,` | This line has band 2 of the room. |
| 39 | `0x00,` | This line has band 3 of the room. |
| 40 | `0x00,` | This line has band 4 of the room. |
| 41 | `0xC0,` | This line has band 5 of the room. |
| 42 | `0xC0,` | This line has band 6 of the room. |
| 43 | `0x00,` | This line has band 7 of the room. |
| 44 | `0x00,` | This line has band 8 of the room. |
| 45 | `0x00,` | This line has band 9 of the room. |
| 46 | `0x00,` | This line has band 10 of the room. |
| 47 | `0xFF};` | This line has band 11 of the room. |
| 49 | `const unsigned char g_room_firsts[] = {0x00};` | The table `g_room_firsts`: First wall table entry of each room. It never changes, so it lies in the ROM. |
| 51 | `const unsigned char g_room_blocks[] = {0x00};` | The table `g_room_blocks`: Column of the wall that closes one side, or 0. It never changes, so it lies in the ROM. |
| 53 | `const unsigned char g_room_ground[] = {0x80};` | The table `g_room_ground`: Ground color of each room. It never changes, so it lies in the ROM. |
| 55 | `const unsigned char g_room_walls[] = {0x56};` | The table `g_room_walls`: Wall color of each room. It never changes, so it lies in the ROM. |
| 57 | `const unsigned char g_room_up[] = {0x00};` | The table `g_room_up`: Room above each room. It never changes, so it lies in the ROM. |
| 59 | `const unsigned char g_room_down[] = {0x00};` | The table `g_room_down`: Room below each room. It never changes, so it lies in the ROM. |
| 61 | `const unsigned char g_room_left[] = {0x00};` | The table `g_room_left`: Room to the left of each room. It never changes, so it lies in the ROM. |
| 63 | `const unsigned char g_room_right[] = {0x00};` | The table `g_room_right`: Room to the right of each room. It never changes, so it lies in the ROM. |

#### File: [`star.c`](0x0044_your-game/star.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "star.h"
#include "keeper.h"
#include "room.h"
#include "sound.h"
#include <atari2600.h>

/** Normal width of the star. */
#define SIZE_STAR 0x20
/** Color of the star, white. */
#define COLOR_STAR 0x0E
/** Color of the score in the floor, black. */
#define COLOR_SCORE 0x00
/** Delays the star sprite until the keeper sprite is set. */
#define DELAY_ON 0x01
/** Row that hides the star, because it is off the screen. */
#define ROW_HIDDEN 200
/** Farthest that the keeper can reach, in pixels or rows. */
#define REACH 7
/** First picture row of the star in g_item_art. */
#define ART_STAR 80

/** Stars that are caught. */
unsigned char g_item_held;
/** Color of the score in the floor. */
unsigned char g_item_floor_color;
/** Left edge of the star on screen. */
unsigned char g_item_shown_x;
/** Top row of the star on screen. */
unsigned char g_item_shown_y;
/** First picture row of the star on screen. */
unsigned char g_item_shown_art;

/** Digits from 0 to 9 and the star. The first row is empty. */
const unsigned char g_item_art[] = {
    0x00, 0x3C, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x18,
    0x38, 0x18, 0x18, 0x18, 0x18, 0x3C, 0x00, 0x3C, 0x66, 0x06,
    0x0C, 0x18, 0x30, 0x7E, 0x00, 0x3C, 0x66, 0x06, 0x1C, 0x06,
    0x66, 0x3C, 0x00, 0x0C, 0x1C, 0x3C, 0x6C, 0x7E, 0x0C, 0x0C,
    0x00, 0x7E, 0x60, 0x7C, 0x06, 0x06, 0x66, 0x3C, 0x00, 0x3C,
    0x60, 0x7C, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x7E, 0x06, 0x0C,
    0x18, 0x18, 0x30, 0x30, 0x00, 0x3C, 0x66, 0x66, 0x3C, 0x66,
    0x66, 0x3C, 0x00, 0x3C, 0x66, 0x66, 0x3E, 0x06, 0x0C, 0x38,
    0x18, 0x18, 0xFF, 0x7E, 0x3C, 0x7E, 0x66, 0x00};
/** Room of each star. */
static const unsigned char g_star_rooms[] =
    {0, 0, 0, 0, 0, 0, 0, 0, 0};
/** Left edge of each star. */
static const unsigned char g_star_xs[] =
    {20, 132, 20, 132, 76, 52, 100, 76, 140};
/** Top row of each star. */
static const unsigned char g_star_ys[] =
    {12, 12, 76, 76, 28, 60, 60, 76, 48};

/**
 * @brief Checks if the keeper touches the next star.
 * @return 1 if it is touched, else 0.
 */
static unsigned char IsTouched(void) {
    unsigned char gap;
    if (g_star_rooms[g_item_held] != g_room)
        return 0;
    gap = g_star_xs[g_item_held] + REACH;
    gap -= g_keeper_x;
    if (gap > REACH + REACH)
        return 0;
    gap = g_star_ys[g_item_held] + REACH;
    gap -= g_keeper_y;
    return gap <= REACH + REACH;
}

void StarInit(void) {
    g_item_held = 0;
    g_item_floor_color = COLOR_SCORE;
    TIA.vdelp1 = DELAY_ON;
}

void StarUpdate(void) {
    if (g_item_held == STAR_COUNT || !IsTouched())
        return;
    ++g_item_held;
    SoundPlay(SOUND_PICK_UP);
    if (g_item_held == STAR_COUNT)
        SoundPlaySong();
}

void StarShow(void) {
    g_item_shown_y = ROW_HIDDEN;
    if (g_item_held == STAR_COUNT ||
        g_star_rooms[g_item_held] != g_room)
        return;
    g_item_shown_x = g_star_xs[g_item_held];
    g_item_shown_y = g_star_ys[g_item_held];
    g_item_shown_art = ART_STAR;
    TIA.colup1 = COLOR_STAR;
    TIA.nusiz1 = SIZE_STAR;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "star.h"` | Brings in `star.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "keeper.h"` | Brings in `keeper.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "room.h"` | Brings in `room.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 14 | `#define SIZE_STAR 0x20` | From now on, `SIZE_STAR` means `0x20`. Normal width of the star. It needs no memory. |
| 16 | `#define COLOR_STAR 0x0E` | From now on, `COLOR_STAR` means `0x0E`. Color of the star, white. It needs no memory. |
| 18 | `#define COLOR_SCORE 0x00` | From now on, `COLOR_SCORE` means `0x00`. Color of the score in the floor, black. It needs no memory. |
| 20 | `#define DELAY_ON 0x01` | From now on, `DELAY_ON` means `0x01`. Delays the star sprite until the keeper sprite is set. It needs no memory. |
| 22 | `#define ROW_HIDDEN 200` | From now on, `ROW_HIDDEN` means `200`. Row that hides the star, because it is off the screen. It needs no memory. |
| 24 | `#define REACH 7` | From now on, `REACH` means `7`. Farthest that the keeper can reach, in pixels or rows. It needs no memory. |
| 26 | `#define ART_STAR 80` | From now on, `ART_STAR` means `80`. First picture row of the star in g_item_art. It needs no memory. |
| 29 | `unsigned char g_item_held;` | The variable `g_item_held`: Stars that are caught. It lies in the RAM. |
| 31 | `unsigned char g_item_floor_color;` | The variable `g_item_floor_color`: Color of the score in the floor. It lies in the RAM. |
| 33 | `unsigned char g_item_shown_x;` | The variable `g_item_shown_x`: Left edge of the star on screen. It lies in the RAM. |
| 35 | `unsigned char g_item_shown_y;` | The variable `g_item_shown_y`: Top row of the star on screen. It lies in the RAM. |
| 37 | `unsigned char g_item_shown_art;` | The variable `g_item_shown_art`: First picture row of the star on screen. It lies in the RAM. |
| 40 | `const unsigned char g_item_art[] = {` | The table `g_item_art`: Digits from 0 to 9 and the star. It never changes, so it lies in the ROM. |
| 41 | `0x00, 0x3C, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x18,` | This line has rows 0 to 7 of the digit 0 and rows 0 and 1 of the digit 1. |
| 42 | `0x38, 0x18, 0x18, 0x18, 0x18, 0x3C, 0x00, 0x3C, 0x66, 0x06,` | This line has rows 2 to 7 of the digit 1 and rows 0 to 3 of the digit 2. |
| 43 | `0x0C, 0x18, 0x30, 0x7E, 0x00, 0x3C, 0x66, 0x06, 0x1C, 0x06,` | This line has rows 4 to 7 of the digit 2 and rows 0 to 5 of the digit 3. |
| 44 | `0x66, 0x3C, 0x00, 0x0C, 0x1C, 0x3C, 0x6C, 0x7E, 0x0C, 0x0C,` | This line has rows 6 and 7 of the digit 3 and rows 0 to 7 of the digit 4. |
| 45 | `0x00, 0x7E, 0x60, 0x7C, 0x06, 0x06, 0x66, 0x3C, 0x00, 0x3C,` | This line has rows 0 to 7 of the digit 5 and rows 0 and 1 of the digit 6. |
| 46 | `0x60, 0x7C, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x7E, 0x06, 0x0C,` | This line has rows 2 to 7 of the digit 6 and rows 0 to 3 of the digit 7. |
| 47 | `0x18, 0x18, 0x30, 0x30, 0x00, 0x3C, 0x66, 0x66, 0x3C, 0x66,` | This line has rows 4 to 7 of the digit 7 and rows 0 to 5 of the digit 8. |
| 48 | `0x66, 0x3C, 0x00, 0x3C, 0x66, 0x66, 0x3E, 0x06, 0x0C, 0x38,` | This line has rows 6 and 7 of the digit 8 and rows 0 to 7 of the digit 9. |
| 49 | `0x18, 0x18, 0xFF, 0x7E, 0x3C, 0x7E, 0x66, 0x00};` | This line has rows 0 to 7 of the star. |
| 51 | `static const unsigned char g_star_rooms[] =` | The table `g_star_rooms`: Room of each star. It never changes, so it lies in the ROM. Only this file can use it. |
| 52 | `{0, 0, 0, 0, 0, 0, 0, 0, 0};` | The numbers in this line are for star 1: `0`, star 2: `0`, star 3: `0`, star 4: `0`, star 5: `0`, star 6: `0`, star 7: `0`, star 8: `0`, star 9: `0`. |
| 54 | `static const unsigned char g_star_xs[] =` | The table `g_star_xs`: Left edge of each star. It never changes, so it lies in the ROM. Only this file can use it. |
| 55 | `{20, 132, 20, 132, 76, 52, 100, 76, 140};` | The numbers in this line are for star 1: `20`, star 2: `132`, star 3: `20`, star 4: `132`, star 5: `76`, star 6: `52`, star 7: `100`, star 8: `76`, star 9: `140`. |
| 57 | `static const unsigned char g_star_ys[] =` | The table `g_star_ys`: Top row of each star. It never changes, so it lies in the ROM. Only this file can use it. |
| 58 | `{12, 12, 76, 76, 28, 60, 60, 76, 48};` | The numbers in this line are for star 1: `12`, star 2: `12`, star 3: `76`, star 4: `76`, star 5: `28`, star 6: `60`, star 7: `60`, star 8: `76`, star 9: `48`. |
| 64 | `static unsigned char IsTouched(void) {` | The function `IsTouched` begins here. Checks if the keeper touches the next star. It gives back: 1 if it is touched, else 0. |
| 65 | `unsigned char gap;` | Makes a small variable `gap` for this function only. |
| 66 | `if (g_star_rooms[g_item_held] != g_room)` | Is `g_star_rooms[g_item_held] != g_room` true? Then the next part runs. `g_star_rooms`: Room of each star. `g_item_held`: Stars that are caught. `g_room`: Number of the current room, such as ROOM_ROCKS. `!=` asks if both sides are different. |
| 67 | `return 0;` | Leaves the function and gives back `0`. |
| 68 | `gap = g_star_xs[g_item_held] + REACH;` | Puts `g_star_xs[g_item_held] + REACH` into `gap`. `g_star_xs`: Left edge of each star. `g_item_held`: Stars that are caught. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 69 | `gap -= g_keeper_x;` | Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 70 | `if (gap > REACH + REACH)` | Is `gap > REACH + REACH` true? Then the next part runs. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 71 | `return 0;` | Leaves the function and gives back `0`. |
| 72 | `gap = g_star_ys[g_item_held] + REACH;` | Puts `g_star_ys[g_item_held] + REACH` into `gap`. `g_star_ys`: Top row of each star. `g_item_held`: Stars that are caught. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 73 | `gap -= g_keeper_y;` | Takes `g_keeper_y` away from `gap`. `g_keeper_y`: Top row, 1 to 88. |
| 74 | `return gap <= REACH + REACH;` | Leaves the function and gives back `gap <= REACH + REACH`. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. `<=` means: smaller, or the same. |
| 75 | `}` | The end of the function `IsTouched`. |
| 77 | `void StarInit(void) {` | The function `StarInit` begins here. Starts with a score of 0. |
| 78 | `g_item_held = 0;` | Puts `0` into `g_item_held`. `g_item_held`: Stars that are caught. |
| 79 | `g_item_floor_color = COLOR_SCORE;` | Puts `COLOR_SCORE` into `g_item_floor_color`. `g_item_floor_color`: Color of the score in the floor. `COLOR_SCORE` is `0x00`: Color of the score in the floor, black. |
| 80 | `TIA.vdelp1 = DELAY_ON;` | Puts `DELAY_ON` into `TIA.vdelp1`. `TIA.vdelp1` makes the second sprite wait for the first. `DELAY_ON` is `0x01`: Delays the star sprite until the keeper sprite is set. |
| 81 | `}` | The end of the function `StarInit`. |
| 83 | `void StarUpdate(void) {` | The function `StarUpdate` begins here. Catches the star when the keeper touches it. |
| 84 | `if (g_item_held == STAR_COUNT \|\| !IsTouched())` | Is `g_item_held == STAR_COUNT \|\| !IsTouched()` true? Then the next part runs. `g_item_held`: Stars that are caught. `STAR_COUNT` is `9`: Number of stars to catch. `IsTouched`: Checks if the keeper touches the next star. `\|\|` means “or”: it is enough if one side is true. `==` asks if both sides are the same. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 85 | `return;` | Leaves the function now. |
| 86 | `++g_item_held;` | Adds 1 to `g_item_held`. `g_item_held`: Stars that are caught. |
| 87 | `SoundPlay(SOUND_PICK_UP);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_PICK_UP`. After that, the program goes on here. `SOUND_PICK_UP` is `5`: Item picked up. |
| 88 | `if (g_item_held == STAR_COUNT)` | Is `g_item_held == STAR_COUNT` true? Then the next part runs. `g_item_held`: Stars that are caught. `STAR_COUNT` is `9`: Number of stars to catch. `==` asks if both sides are the same. |
| 89 | `SoundPlaySong();` | Calls the function `SoundPlaySong`: Starts the winning song. After that, the program goes on here. |
| 90 | `}` | The end of the function `StarUpdate`. |
| 92 | `void StarShow(void) {` | The function `StarShow` begins here. Shows the next star, if it is in this room. |
| 93 | `g_item_shown_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_item_shown_y`. `g_item_shown_y`: Top row of the star on screen. `ROW_HIDDEN` is `200`: Row that hides the star, because it is off the screen. |
| 94 | `if (g_item_held == STAR_COUNT \|\|` | Is `g_item_held == STAR_COUNT \|\| g_star_rooms[g_item_held] != g_room` true? Then the next part runs. `g_item_held`: Stars that are caught. `STAR_COUNT` is `9`: Number of stars to catch. `g_star_rooms`: Room of each star. `g_room`: Number of the current room, such as ROOM_ROCKS. `\|\|` means “or”: it is enough if one side is true. `==` asks if both sides are the same. `!=` asks if both sides are different. |
| 95 | `g_star_rooms[g_item_held] != g_room)` | The question goes on. `\|\|` means “or”: it is enough if one of the parts is true. `g_star_rooms`: Room of each star. `g_item_held`: Stars that are caught. `g_room`: Number of the current room, such as ROOM_ROCKS. |
| 96 | `return;` | Leaves the function now. |
| 97 | `g_item_shown_x = g_star_xs[g_item_held];` | Puts `g_star_xs[g_item_held]` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the star on screen. `g_star_xs`: Left edge of each star. `g_item_held`: Stars that are caught. |
| 98 | `g_item_shown_y = g_star_ys[g_item_held];` | Puts `g_star_ys[g_item_held]` into `g_item_shown_y`. `g_item_shown_y`: Top row of the star on screen. `g_star_ys`: Top row of each star. `g_item_held`: Stars that are caught. |
| 99 | `g_item_shown_art = ART_STAR;` | Puts `ART_STAR` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the star on screen. `ART_STAR` is `80`: First picture row of the star in g_item_art. |
| 100 | `TIA.colup1 = COLOR_STAR;` | Puts `COLOR_STAR` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_STAR` is `0x0E`: Color of the star, white. |
| 101 | `TIA.nusiz1 = SIZE_STAR;` | Puts `SIZE_STAR` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_STAR` is `0x20`: Normal width of the star. |
| 102 | `}` | The end of the function `StarShow`. |

#### File: [`star.h`](0x0044_your-game/star.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef STAR_H
#define STAR_H

/** Number of stars to catch. */
#define STAR_COUNT 9

/** Stars that are caught. The kernel shows it in the floor. */
extern unsigned char g_item_held;
/** Left edge of the star on screen, 0 to 152. */
extern unsigned char g_item_shown_x;
/** Top row of the star on screen, or past the last row. */
extern unsigned char g_item_shown_y;
/** First picture row of the star on screen. */
extern unsigned char g_item_shown_art;
/** Color of the score in the floor. */
extern unsigned char g_item_floor_color;
/** Pictures of the digits and the star, eight rows each. */
extern const unsigned char g_item_art[];

/**
 * @brief Starts with a score of 0.
 */
void StarInit(void);

/**
 * @brief Catches the star when the keeper touches it.
 *
 * The last star starts the winning song.
 */
void StarUpdate(void);

/**
 * @brief Shows the next star, if it is in this room.
 *
 * Call during vertical blank.
 */
void StarShow(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef STAR_H` | Reads the rest of the file only if `STAR_H` is not known yet. So nothing is read twice. |
| 8 | `#define STAR_H` | Remembers that this file was read. From now on, `STAR_H` is known. |
| 11 | `#define STAR_COUNT 9` | From now on, `STAR_COUNT` means `9`. Number of stars to catch. It needs no memory. |
| 14 | `extern unsigned char g_item_held;` | The variable `g_item_held`: Stars that are caught. It is made in another file. This line only says that it exists. |
| 16 | `extern unsigned char g_item_shown_x;` | The variable `g_item_shown_x`: Left edge of the star on screen, 0 to 152. It is made in another file. This line only says that it exists. |
| 18 | `extern unsigned char g_item_shown_y;` | The variable `g_item_shown_y`: Top row of the star on screen, or past the last row. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_item_shown_art;` | The variable `g_item_shown_art`: First picture row of the star on screen. It is made in another file. This line only says that it exists. |
| 22 | `extern unsigned char g_item_floor_color;` | The variable `g_item_floor_color`: Color of the score in the floor. It is made in another file. This line only says that it exists. |
| 24 | `extern const unsigned char g_item_art[];` | The table `g_item_art`: Pictures of the digits and the star, eight rows each. It is made in another file. This line only says that it exists. |
| 29 | `void StarInit(void);` | Says that there is a function `StarInit`. Its code is in another file. Starts with a score of 0. |
| 36 | `void StarUpdate(void);` | Says that there is a function `StarUpdate`. Its code is in another file. Catches the star when the keeper touches it. |
| 43 | `void StarShow(void);` | Says that there is a function `StarShow`. Its code is in another file. Shows the next star, if it is in this room. |
| 45 | `#endif` | The end of `#ifndef`. |

#### File: [`frame.c`](0x0044_your-game/frame.c)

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

#### File: [`frame.h`](0x0044_your-game/frame.h)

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

#### File: [`keeper.c`](0x0044_your-game/keeper.c)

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

#### File: [`keeper.h`](0x0044_your-game/keeper.h)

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

#### File: [`kernel.h`](0x0044_your-game/kernel.h)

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

#### File: [`kernel.s`](0x0044_your-game/kernel.s)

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
| 19 | `.import _g_item_shown_x` | Uses names that are made in other files: `g_item_shown_x`. The compiler puts `_` in front of every name of C. `g_item_shown_x`: Left edge of the star on screen, 0 to 152. |
| 20 | `.import _g_item_shown_y` | Uses names that are made in other files: `g_item_shown_y`. The compiler puts `_` in front of every name of C. `g_item_shown_y`: Top row of the star on screen, or past the last row. |
| 21 | `.import _g_item_shown_art` | Uses names that are made in other files: `g_item_shown_art`. The compiler puts `_` in front of every name of C. `g_item_shown_art`: First picture row of the star on screen. |
| 22 | `.import _g_item_art` | Uses names that are made in other files: `g_item_art`. The compiler puts `_` in front of every name of C. `g_item_art`: Pictures of the digits and the star, eight rows each. |
| 23 | `.import _g_item_held` | Uses names that are made in other files: `g_item_held`. The compiler puts `_` in front of every name of C. `g_item_held`: Stars that are caught. |
| 24 | `.import _g_item_floor_color` | Uses names that are made in other files: `g_item_floor_color`. The compiler puts `_` in front of every name of C. `g_item_floor_color`: Color of the score in the floor. |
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
| 79 | `lda _g_item_shown_x` | Loads `g_item_shown_x` into A. `g_item_shown_x`: Left edge of the star on screen, 0 to 152. |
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
| 174 | `sbc _g_item_shown_y` | Subtracts `g_item_shown_y` from A. The carry becomes 0 if the result is below 0. `g_item_shown_y`: Top row of the star on screen, or past the last row. Now A says how far this row is below the top of the item. Above the item, the result is below 0, which looks like a very big number. |
| 175 | `cmp #SPRITE_HEIGHT` | Compares A with the number `SPRITE_HEIGHT`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_HEIGHT`: Sprite height in rows, as in keeper.h. Only 0 to 7 are rows of the item. |
| 176 | `bcs KernelDraw_No_Item` | If the carry is 1, the program jumps to `KernelDraw_No_Item`. That is line 194. If not, it goes on below. So this row has nothing of the item. |
| 177 | `ora _g_item_shown_art` | Turns on those bits of A that are 1 in `g_item_shown_art`. The others stay as they are. `g_item_shown_art`: First picture row of the star on screen. The variable says where the picture begins in the table, always a multiple of 8. Together with the row from 0 to 7 it is the right entry. |
| 178 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 179 | `lda _g_item_art,y` | Loads entry number Y of the table `g_item_art` into A. `g_item_art`: Pictures of the digits and the star, eight rows each. |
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
| 214 | `lda _g_item_floor_color` | Loads `g_item_floor_color` into A. `g_item_floor_color`: Color of the score in the floor. With empty hands, this is the color of the floor, so nobody sees the sprite. |
| 215 | `sta COLUP1` | Stores A in `COLUP1`. A keeps its number. `COLUP1` belongs to the TIA: it is the color of the second sprite. |
| 216 | `lda _g_item_held` | Loads `g_item_held` into A. `g_item_held`: Stars that are caught. Now the program works out where its picture begins. |
| 217 | `asl a` | Moves all bits of A one place to the left, so A doubles. Each picture has 8 bytes, so the number must be multiplied by 8. This is times 2. |
| 218 | `asl a` | Moves all bits of A one place to the left, so A doubles. This is times 4. |
| 219 | `asl a` | Moves all bits of A one place to the left, so A doubles. This is times 8. |
| 220 | `sta KERNEL_BAND` | Stores A in `KERNEL_BAND`. A keeps its number. `KERNEL_BAND`: Keeps the band while Y counts in a picture. In short: not the band any more. The band is not needed any more, so the same byte of the RAM gets a new job. |
| 221 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. It is done at cycle 59 of the scanline, and it must be done before cycle 73. |
| 222 | `KernelDraw_Floor_Row:` | `KernelDraw_Floor_Row` is a name for this place. The program jumps here from line 240. |
| 223 | `inx` | Adds 1 to X. X is the row, as before. |
| 224 | `inc KERNEL_BAND` | Adds 1 to `KERNEL_BAND`. `KERNEL_BAND`: Keeps the band while Y counts in a picture. The next row of the item picture. |
| 225 | `ldy KERNEL_BAND` | Loads `KERNEL_BAND` into Y. `KERNEL_BAND`: Keeps the band while Y counts in a picture. Y is needed to read from the table. |
| 226 | `lda _g_item_art,y` | Loads entry number Y of the table `g_item_art` into A. `g_item_art`: Pictures of the digits and the star, eight rows each. |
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

#### File: [`room.c`](0x0044_your-game/room.c)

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
| 44 | `RoomEnter(ROOM_ROCKS);` | Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the first room, the yard. |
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

#### File: [`room.h`](0x0044_your-game/room.h)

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

#### File: [`room_data.h`](0x0044_your-game/room_data.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ROOM_DATA_H
#define ROOM_DATA_H

/** Number of the first room, the yard. */
#define ROOM_ROCKS 0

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
| 7 | `#ifndef ROOM_DATA_H` | Reads the rest of the file only if `ROOM_DATA_H` is not known yet. So nothing is read twice. |
| 8 | `#define ROOM_DATA_H` | Remembers that this file was read. From now on, `ROOM_DATA_H` is known. |
| 11 | `#define ROOM_ROCKS 0` | From now on, `ROOM_ROCKS` means `0`. Number of the first room, the yard. It needs no memory. |
| 14 | `extern const unsigned char g_room_pf0[];` | The table `g_room_pf0`: Walls in columns 0 to 3 of each band. It is made in another file. This line only says that it exists. |
| 16 | `extern const unsigned char g_room_pf1[];` | The table `g_room_pf1`: Walls in columns 4 to 11 of each band. It is made in another file. This line only says that it exists. |
| 18 | `extern const unsigned char g_room_pf2[];` | The table `g_room_pf2`: Walls in columns 12 to 19 of each band. It is made in another file. This line only says that it exists. |
| 20 | `extern const unsigned char g_room_firsts[];` | The table `g_room_firsts`: First wall table entry of each room. It is made in another file. This line only says that it exists. |
| 22 | `extern const unsigned char g_room_blocks[];` | The table `g_room_blocks`: Column of the wall that closes one side, or 0. It is made in another file. This line only says that it exists. |
| 24 | `extern const unsigned char g_room_ground[];` | The table `g_room_ground`: Ground color of each room. It is made in another file. This line only says that it exists. |
| 26 | `extern const unsigned char g_room_walls[];` | The table `g_room_walls`: Wall color of each room. It is made in another file. This line only says that it exists. |
| 28 | `extern const unsigned char g_room_up[];` | The table `g_room_up`: Room above each room. It is made in another file. This line only says that it exists. |
| 30 | `extern const unsigned char g_room_down[];` | The table `g_room_down`: Room below each room. It is made in another file. This line only says that it exists. |
| 32 | `extern const unsigned char g_room_left[];` | The table `g_room_left`: Room to the left of each room. It is made in another file. This line only says that it exists. |
| 34 | `extern const unsigned char g_room_right[];` | The table `g_room_right`: Room to the right of each room. It is made in another file. This line only says that it exists. |
| 36 | `#endif` | The end of `#ifndef`. |

#### File: [`shot.c`](0x0044_your-game/shot.c)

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

#### File: [`shot.h`](0x0044_your-game/shot.h)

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

#### File: [`sound.c`](0x0044_your-game/sound.c)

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

#### File: [`sound.h`](0x0044_your-game/sound.h)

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

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 68 -Run
```

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK68\0x0044_your-game
PS> .\build.ps1 -Run
```

### Step 3: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 68 -Step
```

![The debugger](img/WEEK68-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK68a.md](WEEK68a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 8: Breaking It on Purpose

### Step 4: Make a Mistake, and Look What Happens

Write 10 instead of 9 for `STAR_COUNT` in `star.h`, and catch them all.

### What happened

It builds, and nine stars work as before. But the tables have only 9 places. For the tenth star the game reads behind the end of them, and gets the column, the row and the room from numbers that belong to something else. Maybe the star is in a wall or in a room that does not exist, and then you can never win. And the picture number 10 for the score is not a digit. It is the star itself.

If you want ten stars, three tables must grow, and the score needs an idea. One change often needs another one. Now you see it before you try it.

---

## Part 9: Hacking the Cartridge

### Step 5: Change the Finished Cartridge

A star is 8 pixels wide. With `27` it is four times as wide:

The address is `$F3AF`. In the cartridge this is byte `0x3AF`.

```text
before
$F3AF  A9 20     lda #$20

after
$F3AF  A9 27     lda #$27
```

```powershell
PS> .\book\build_chapter.ps1 68 -At 0x3AF -Old "A9 20" -New "A9 27" -Run
```

It looks easier now. But is it? The program still asks for the first 8 pixels.

---

## Part 10: What comes next?

You can now read and write C, you know what a CPU, an address and a stack are, and you have seen the machine from inside. Very few programmers can say that. Some ideas:

- **Assembly for the Atari.** The book _Hacking Atari_ builds the same game in 6507 assembly. You already know the plan of it, so now you can look only at the language.
- **C on your computer.** Everything in this book works there, too. You have more memory than you will ever need, and `printf` to write text.
- **Small computers.** An Arduino or a Raspberry Pi Pico costs only a few dollars, and you program it in C. Its chips have addresses for lamps and motors, just like the TIA.
- **Other consoles.** cc65 can also make programs for the NES, the Commodore 64 and the Apple II.
- **Other people.** The forum _AtariAge_ is full of people who still make new games for the Atari. Some of them sell real cartridges.

---

## Part 11: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: One sentence

Write down the idea of your game in one sentence. Then cross out the half that you do not need for the first version.

### Exercise 2: A heart

Change the star into a red heart.

### Exercise 3: Hop!

If you are too slow, the star hops to its next place. Give the player 180 frames for each star.

### Exercise 4: Your game

Make it. Give it a name. Show it to somebody.

---

## Part 12: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. Why is it good to start with parts that already work?
2. How does the kernel show the score?
3. Which tables must change for a tenth star?
4. What should you do before you add a second new thing?
5. What is your next project?

---

## Part 13: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 68 -Answer heart -Run
```

### File: [`answers/heart.c`](0x0044_your-game/answers/heart.c)

```c
/* FILE: star.c */
/** Color of the heart, red. */
#define COLOR_STAR 0x46

/** Digits from 0 to 9 and a heart. The first row is empty. */
const unsigned char g_item_art[] = {
    0x00, 0x3C, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x18,
    0x38, 0x18, 0x18, 0x18, 0x18, 0x3C, 0x00, 0x3C, 0x66, 0x06,
    0x0C, 0x18, 0x30, 0x7E, 0x00, 0x3C, 0x66, 0x06, 0x1C, 0x06,
    0x66, 0x3C, 0x00, 0x0C, 0x1C, 0x3C, 0x6C, 0x7E, 0x0C, 0x0C,
    0x00, 0x7E, 0x60, 0x7C, 0x06, 0x06, 0x66, 0x3C, 0x00, 0x3C,
    0x60, 0x7C, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x7E, 0x06, 0x0C,
    0x18, 0x18, 0x30, 0x30, 0x00, 0x3C, 0x66, 0x66, 0x3C, 0x66,
    0x66, 0x3C, 0x00, 0x3C, 0x66, 0x66, 0x3E, 0x06, 0x0C, 0x38,
    0x66, 0xFF, 0xFF, 0xFF, 0x7E, 0x3C, 0x18, 0x00};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `#define COLOR_STAR 0x46` | From now on, `COLOR_STAR` means `0x46`. Color of the heart, red. It needs no memory. |
| 6 | `const unsigned char g_item_art[] = {` | The table `g_item_art`: Digits from 0 to 9 and a heart. It never changes, so it lies in the ROM. |
| 7 | `0x00, 0x3C, 0x66, 0x66, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x18,` | This line has rows 0 to 7 of the digit 0 and rows 0 and 1 of the digit 1. |
| 8 | `0x38, 0x18, 0x18, 0x18, 0x18, 0x3C, 0x00, 0x3C, 0x66, 0x06,` | This line has rows 2 to 7 of the digit 1 and rows 0 to 3 of the digit 2. |
| 9 | `0x0C, 0x18, 0x30, 0x7E, 0x00, 0x3C, 0x66, 0x06, 0x1C, 0x06,` | This line has rows 4 to 7 of the digit 2 and rows 0 to 5 of the digit 3. |
| 10 | `0x66, 0x3C, 0x00, 0x0C, 0x1C, 0x3C, 0x6C, 0x7E, 0x0C, 0x0C,` | This line has rows 6 and 7 of the digit 3 and rows 0 to 7 of the digit 4. |
| 11 | `0x00, 0x7E, 0x60, 0x7C, 0x06, 0x06, 0x66, 0x3C, 0x00, 0x3C,` | This line has rows 0 to 7 of the digit 5 and rows 0 and 1 of the digit 6. |
| 12 | `0x60, 0x7C, 0x66, 0x66, 0x66, 0x3C, 0x00, 0x7E, 0x06, 0x0C,` | This line has rows 2 to 7 of the digit 6 and rows 0 to 3 of the digit 7. |
| 13 | `0x18, 0x18, 0x30, 0x30, 0x00, 0x3C, 0x66, 0x66, 0x3C, 0x66,` | This line has rows 4 to 7 of the digit 7 and rows 0 to 5 of the digit 8. |
| 14 | `0x66, 0x3C, 0x00, 0x3C, 0x66, 0x66, 0x3E, 0x06, 0x0C, 0x38,` | This line has rows 6 and 7 of the digit 8 and rows 0 to 7 of the digit 9. |
| 15 | `0x66, 0xFF, 0xFF, 0xFF, 0x7E, 0x3C, 0x18, 0x00};` | This line has rows 0 to 7 of the star. |

### File: [`answers/hop.c`](0x0044_your-game/answers/hop.c)

```c
/* FILE: star.c */
/* REMOVE: g_star_rooms */
/** Frames before the star hops to another place. */
#define HOP_TIME 180

/** Normal width of the star. */
#define SIZE_STAR 0x20

/** Stars that are caught. */
unsigned char g_item_held;

/** Which place of the table the star has. */
static unsigned char g_place;

/** Frames until the star hops. */
static unsigned char g_wait;
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 4 | `#define HOP_TIME 180` | From now on, `HOP_TIME` means `180`. Frames before the star hops to another place. It needs no memory. |
| 7 | `#define SIZE_STAR 0x20` | From now on, `SIZE_STAR` means `0x20`. Normal width of the star. It needs no memory. |
| 10 | `unsigned char g_item_held;` | The variable `g_item_held`: Stars that are caught. It lies in the RAM. |
| 13 | `static unsigned char g_place;` | The variable `g_place`: Which place of the table the star has. It lies in the RAM. Only this file can use it. |
| 16 | `static unsigned char g_wait;` | The variable `g_wait`: Frames until the star hops. It lies in the RAM. Only this file can use it. |

```c
/**
 * @brief Sends the star to the next place of the table.
 */
static void Hop(void) {
    g_wait = HOP_TIME;
    if (++g_place == STAR_COUNT)
        g_place = 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 21 | `static void Hop(void) {` | The function `Hop` begins here. Sends the star to the next place of the table. |
| 22 | `g_wait = HOP_TIME;` | Puts `HOP_TIME` into `g_wait`. `g_wait`: Frames until the star hops. `HOP_TIME` is `180`: Frames before the star hops to another place. |
| 23 | `if (++g_place == STAR_COUNT)` | Is `++g_place == STAR_COUNT` true? Then the next part runs. `g_place`: Which place of the table the star has. `STAR_COUNT` is `9`: Number of stars to catch. `==` asks if both sides are the same. |
| 24 | `g_place = 0;` | Puts `0` into `g_place`. `g_place`: Which place of the table the star has. |
| 25 | `}` | The end of the function `Hop`. |

```c
/**
 * @brief Checks if the keeper touches the star.
 *
 * @return 1 if the star is touched, else 0.
 */
static unsigned char IsTouched(void) {
    unsigned char gap = g_star_xs[g_place] + REACH;
    gap -= g_keeper_x;
    if (gap > REACH + REACH)
        return 0;
    gap = g_star_ys[g_place] + REACH;
    gap -= g_keeper_y;
    return gap <= REACH + REACH;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 32 | `static unsigned char IsTouched(void) {` | The function `IsTouched` begins here. Checks if the keeper touches the star. It gives back: 1 if the star is touched, else 0. |
| 33 | `unsigned char gap = g_star_xs[g_place] + REACH;` | Makes a small variable `gap` for this function only, and puts `g_star_xs[g_place] + REACH` into it. `g_star_xs`: Left edge of each star. `g_place`: Which place of the table the star has. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 34 | `gap -= g_keeper_x;` | Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152. |
| 35 | `if (gap > REACH + REACH)` | Is `gap > REACH + REACH` true? Then the next part runs. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 36 | `return 0;` | Leaves the function and gives back `0`. |
| 37 | `gap = g_star_ys[g_place] + REACH;` | Puts `g_star_ys[g_place] + REACH` into `gap`. `g_star_ys`: Top row of each star. `g_place`: Which place of the table the star has. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. |
| 38 | `gap -= g_keeper_y;` | Takes `g_keeper_y` away from `gap`. `g_keeper_y`: Top row, 1 to 88. |
| 39 | `return gap <= REACH + REACH;` | Leaves the function and gives back `gap <= REACH + REACH`. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows. `<=` means: smaller, or the same. |
| 40 | `}` | The end of the function `IsTouched`. |

```c
void StarInit(void) {
    g_item_held = 0;
    g_place = 0;
    g_wait = HOP_TIME;
    g_item_floor_color = COLOR_SCORE;
    TIA.vdelp1 = DELAY_ON;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 42 | `void StarInit(void) {` | The function `StarInit` begins here. Starts with a score of 0. |
| 43 | `g_item_held = 0;` | Puts `0` into `g_item_held`. `g_item_held`: Stars that are caught. |
| 44 | `g_place = 0;` | Puts `0` into `g_place`. `g_place`: Which place of the table the star has. |
| 45 | `g_wait = HOP_TIME;` | Puts `HOP_TIME` into `g_wait`. `g_wait`: Frames until the star hops. `HOP_TIME` is `180`: Frames before the star hops to another place. |
| 46 | `g_item_floor_color = COLOR_SCORE;` | Puts `COLOR_SCORE` into `g_item_floor_color`. `g_item_floor_color`: Color of the score in the floor. `COLOR_SCORE` is `0x00`: Color of the score in the floor, black. |
| 47 | `TIA.vdelp1 = DELAY_ON;` | Puts `DELAY_ON` into `TIA.vdelp1`. `TIA.vdelp1` makes the second sprite wait for the first. `DELAY_ON` is `0x01`: Delays the star sprite until the keeper sprite is set. |
| 48 | `}` | The end of the function `StarInit`. |

```c
void StarUpdate(void) {
    if (g_item_held == STAR_COUNT)
        return;
    if (!--g_wait)
        Hop();
    if (!IsTouched())
        return;
    ++g_item_held;
    Hop();
    SoundPlay(SOUND_PICK_UP);
    if (g_item_held == STAR_COUNT)
        SoundPlaySong();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 50 | `void StarUpdate(void) {` | The function `StarUpdate` begins here. Catches the star when the keeper touches it. |
| 51 | `if (g_item_held == STAR_COUNT)` | Is `g_item_held == STAR_COUNT` true? Then the next part runs. `g_item_held`: Stars that are caught. `STAR_COUNT` is `9`: Number of stars to catch. `==` asks if both sides are the same. |
| 52 | `return;` | Leaves the function now. |
| 53 | `if (!--g_wait)` | Is `!--g_wait` true? Then the next part runs. `g_wait`: Frames until the star hops. |
| 54 | `Hop();` | Calls the function `Hop`: Sends the star to the next place of the table. After that, the program goes on here. |
| 55 | `if (!IsTouched())` | Is `!IsTouched()` true? Then the next part runs. `IsTouched`: Checks if the keeper touches the star. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 56 | `return;` | Leaves the function now. |
| 57 | `++g_item_held;` | Adds 1 to `g_item_held`. `g_item_held`: Stars that are caught. |
| 58 | `Hop();` | Calls the function `Hop`: Sends the star to the next place of the table. After that, the program goes on here. |
| 59 | `SoundPlay(SOUND_PICK_UP);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_PICK_UP`. After that, the program goes on here. `SOUND_PICK_UP` is `5`: Item picked up. |
| 60 | `if (g_item_held == STAR_COUNT)` | Is `g_item_held == STAR_COUNT` true? Then the next part runs. `g_item_held`: Stars that are caught. `STAR_COUNT` is `9`: Number of stars to catch. `==` asks if both sides are the same. |
| 61 | `SoundPlaySong();` | Calls the function `SoundPlaySong`: Starts the winning song. After that, the program goes on here. |
| 62 | `}` | The end of the function `StarUpdate`. |

```c
void StarShow(void) {
    g_item_shown_y = ROW_HIDDEN;
    if (g_item_held == STAR_COUNT)
        return;
    g_item_shown_x = g_star_xs[g_place];
    g_item_shown_y = g_star_ys[g_place];
    g_item_shown_art = ART_STAR;
    TIA.colup1 = COLOR_STAR;
    TIA.nusiz1 = SIZE_STAR;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 64 | `void StarShow(void) {` | The function `StarShow` begins here. Shows the next star, if it is in this room. |
| 65 | `g_item_shown_y = ROW_HIDDEN;` | Puts `ROW_HIDDEN` into `g_item_shown_y`. `g_item_shown_y`: Top row of the star on screen, or past the last row. `ROW_HIDDEN` is `200`: Row that hides the star, because it is off the screen. |
| 66 | `if (g_item_held == STAR_COUNT)` | Is `g_item_held == STAR_COUNT` true? Then the next part runs. `g_item_held`: Stars that are caught. `STAR_COUNT` is `9`: Number of stars to catch. `==` asks if both sides are the same. |
| 67 | `return;` | Leaves the function now. |
| 68 | `g_item_shown_x = g_star_xs[g_place];` | Puts `g_star_xs[g_place]` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the star on screen, 0 to 152. `g_star_xs`: Left edge of each star. `g_place`: Which place of the table the star has. |
| 69 | `g_item_shown_y = g_star_ys[g_place];` | Puts `g_star_ys[g_place]` into `g_item_shown_y`. `g_item_shown_y`: Top row of the star on screen, or past the last row. `g_star_ys`: Top row of each star. `g_place`: Which place of the table the star has. |
| 70 | `g_item_shown_art = ART_STAR;` | Puts `ART_STAR` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the star on screen. `ART_STAR` is `80`: First picture row of the star in g_item_art. |
| 71 | `TIA.colup1 = COLOR_STAR;` | Puts `COLOR_STAR` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_STAR` is `0x0E`: Color of the star, white. |
| 72 | `TIA.nusiz1 = SIZE_STAR;` | Puts `SIZE_STAR` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_STAR` is `0x20`: Normal width of the star. |
| 73 | `}` | The end of the function `StarShow`. |

---

## Part 14: Summary and Review

### What We Accomplished

Now you can:

1. Start a new game from tested parts
2. Draw your own rooms and sprites
3. Change a game in small steps
4. Know where to go from here

---

## Key Takeaways

1. Tested parts are the best beginning.
2. The same kernel can show other pictures and even a score.
3. Change one thing, run it, then change the next.
4. A small game that is finished is worth more than a big one that is not.

---

## Additional Resources

- [Slides of this week](WEEK68-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK68a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 67](../WEEK67/WEEK67.md) | [All weeks](../README.md#syllabus)

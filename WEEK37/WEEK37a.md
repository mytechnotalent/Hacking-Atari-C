# Week 37a: Every Line and Every Step in Stella

This is the second notebook of [Week 37](WEEK37.md), *Vault Chase 3: Walls and Wishes*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 37 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK37-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$80` `g_banner`, `$8E` `g_decimal`, `$8F` `g_maze_first`, `$90` `g_runner_x`, `$91` `g_runner_y`, `$92` `g_runner_art`, `$93` `g_runner_side`, `$AF` `g_walk_x`, `$B0` `g_walk_y`, `$B1` `g_walk_way`, `$B2` `g_cell`, `$B3` `g_line`, `$B4` `g_time`, `$B5` `g_random`, `$B6` `g_runner_way`, `$B7` `g_wish`, `$B9` `g_score`, `$BB` `g_best`, `$BD` `g_lives`, `$BE` `g_level`, `$BF` `g_ready`, `$C0` `g_screen`, `$C4` `g_left`, `$C5` `g_pitch`, `$C6` `g_slide`, `$C7` `g_note`, `$C8` `g_note_left`, `$C9` `g_text_place`.

## All the code, and every line explained

Here is the **complete** program: 1693 lines, in the folder [`0x0025_walls-stop`](0x0025_walls-stop). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                                       | **What it is**                                        | **This week**                                                                                     |
| ---------------------------------------------- | ----------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| [`maze.c`](0x0025_walls-stop/maze.c)           | The maze: its walls and its open cells                | new or changed: `MazeIsOnCell`, `FindWall`, `MazeIsOpen`                                          |
| [`maze.h`](0x0025_walls-stop/maze.h)           | The names in `maze.c` that other files may use        | new or changed: some lines                                                                        |
| [`runner.c`](0x0025_walls-stop/runner.c)       | The runner in the maze                                | new or changed: `RunnerInit`, `RunnerReadStick`, `FindBetween`, `FindWay`, `Walk`, `RunnerUpdate` |
| [`main.c`](0x0025_walls-stop/main.c)           | The main loop. Here the program begins                | same as before                                                                                    |
| [`art.c`](0x0025_walls-stop/art.c)             | The pictures                                          | same as before                                                                                    |
| [`art.h`](0x0025_walls-stop/art.h)             | The names in `art.c` that other files may use         | same as before                                                                                    |
| [`banner.h`](0x0025_walls-stop/banner.h)       | The names in `banner.s` that other files may use      | same as before                                                                                    |
| [`banner.s`](0x0025_walls-stop/banner.s)       | Draws a line of text or the score, in assembly        | same as before                                                                                    |
| [`decimal.h`](0x0025_walls-stop/decimal.h)     | The names in `decimal.s` that other files may use     | same as before                                                                                    |
| [`decimal.s`](0x0025_walls-stop/decimal.s)     | Adds decimal numbers, in assembly                     | same as before                                                                                    |
| [`font.s`](0x0025_walls-stop/font.s)           | The pictures of the letters and digits                | same as before                                                                                    |
| [`frame.c`](0x0025_walls-stop/frame.c)         | Vertical sync, vertical blank, overscan and the timer | same as before                                                                                    |
| [`frame.h`](0x0025_walls-stop/frame.h)         | The names in `frame.c` that other files may use       | same as before                                                                                    |
| [`kernel.h`](0x0025_walls-stop/kernel.h)       | The names in `kernel.s`                               | same as before                                                                                    |
| [`kernel.s`](0x0025_walls-stop/kernel.s)       | Draws the picture line by line, in assembly           | same as before                                                                                    |
| [`maze_data.c`](0x0025_walls-stop/maze_data.c) | The walls of the six mazes                            | same as before                                                                                    |
| [`random.c`](0x0025_walls-stop/random.c)       | Random numbers                                        | same as before                                                                                    |
| [`random.h`](0x0025_walls-stop/random.h)       | The names in `random.c` that other files may use      | same as before                                                                                    |
| [`runner.h`](0x0025_walls-stop/runner.h)       | The names in `runner.c` that other files may use      | same as before                                                                                    |
| [`score.c`](0x0025_walls-stop/score.c)         | The score and the lives                               | same as before                                                                                    |
| [`score.h`](0x0025_walls-stop/score.h)         | The names in `score.c` that other files may use       | same as before                                                                                    |
| [`screen.c`](0x0025_walls-stop/screen.c)       | The title and the end                                 | same as before                                                                                    |
| [`screen.h`](0x0025_walls-stop/screen.h)       | The names in `screen.c` that other files may use      | same as before                                                                                    |
| [`sound.c`](0x0025_walls-stop/sound.c)         | Sound effects and the song                            | same as before                                                                                    |
| [`sound.h`](0x0025_walls-stop/sound.h)         | The names in `sound.c` that other files may use       | same as before                                                                                    |
| [`text.c`](0x0025_walls-stop/text.c)           | Words on the screen                                   | same as before                                                                                    |
| [`text.h`](0x0025_walls-stop/text.h)           | The names in `text.c` that other files may use        | same as before                                                                                    |

#### File: [`maze.c`](0x0025_walls-stop/maze.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "maze.h"
#include "kernel.h"
#include <atari2600.h>

/** Color of the walls. */
#define COLOR_WALLS 0x84
/** Mirrored playfield. */
#define PLAYFIELD_MODE 0x01
/** Cells in half a line. */
#define HALF_CELLS 10
/** Last cell of a line. */
#define LAST_CELL 19
/** First cell in PF1. */
#define CELL_PF1 2
/** First cell in PF2. */
#define CELL_PF2 6

/** Column of the one that walks. */
unsigned char g_walk_x;
/** Row of the one that walks. */
unsigned char g_walk_y;
/** Direction of the one that walks. */
unsigned char g_walk_way;
/** Cell that MazeIsOpen looks at. */
static unsigned char g_cell;
/** Line of the walls that MazeIsOpen looks at. */
static unsigned char g_line;

/** Pixels to add for one step: up, right, down, left. */
static const unsigned char g_step_xs[] = {0, 1, 0, 255};
/** Rows to add for one step: up, right, down, left. */
static const unsigned char g_step_ys[] = {255, 0, 1, 0};
/** Playfield bits of each cell in the left half. */
static const unsigned char g_cell_bits[] = {
    0x30, 0xC0, 0xC0, 0x30, 0x0C, 0x03, 0x03, 0x0C, 0x30, 0xC0};

void MazeInit(void) {
    g_maze_first = 0;
    TIA.colupf = COLOR_WALLS;
    TIA.ctrlpf = PLAYFIELD_MODE;
}

unsigned char MazeIsOnCell(void) {
    return !((g_walk_x | g_walk_y) & (CELL - 1));
}

/**
 * @brief Looks for a wall in the cell g_cell of the line g_line.
 * @return 0 if it is open, else another number.
 */
static unsigned char FindWall(void) {
    if (g_cell < CELL_PF1)
        return g_maze_pf0[g_line] & g_cell_bits[g_cell];
    if (g_cell < CELL_PF2)
        return g_maze_pf1[g_line] & g_cell_bits[g_cell];
    return g_maze_pf2[g_line] & g_cell_bits[g_cell];
}

/*
 * Left of cell 0 is 255, and right of cell 19 is 20. Both are the
 * other end of a tunnel, which is open as well.
 */
unsigned char MazeIsOpen(void) {
    g_cell = (g_walk_x >> 3) + g_step_xs[g_walk_way];
    g_line = (g_walk_y >> 3) + g_step_ys[g_walk_way];
    g_line += g_maze_first;
    if (g_cell > LAST_CELL)
        g_cell = 0;
    if (g_cell >= HALF_CELLS)
        g_cell = LAST_CELL - g_cell;
    return !FindWall();
}

void MazeWalk(void) {
    g_walk_x += g_step_xs[g_walk_way];
    g_walk_y += g_step_ys[g_walk_way];
    if (g_walk_x < SCREEN_WIDTH)
        return;
    /* A tunnel leads to the other side of the screen. */
    g_walk_x = g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 12 | `#define COLOR_WALLS 0x84` | From now on, `COLOR_WALLS` means `0x84`. Color of the walls. It needs no memory. |
| 14 | `#define PLAYFIELD_MODE 0x01` | From now on, `PLAYFIELD_MODE` means `0x01`. Mirrored playfield. It needs no memory. |
| 16 | `#define HALF_CELLS 10` | From now on, `HALF_CELLS` means `10`. Cells in half a line. It needs no memory. |
| 18 | `#define LAST_CELL 19` | From now on, `LAST_CELL` means `19`. Last cell of a line. It needs no memory. |
| 20 | `#define CELL_PF1 2` | From now on, `CELL_PF1` means `2`. First cell in PF1. It needs no memory. |
| 22 | `#define CELL_PF2 6` | From now on, `CELL_PF2` means `6`. First cell in PF2. It needs no memory. |
| 25 | `unsigned char g_walk_x;` | The variable `g_walk_x`: Column of the one that walks. It lies in the RAM. |
| 27 | `unsigned char g_walk_y;` | The variable `g_walk_y`: Row of the one that walks. It lies in the RAM. |
| 29 | `unsigned char g_walk_way;` | The variable `g_walk_way`: Direction of the one that walks. It lies in the RAM. |
| 31 | `static unsigned char g_cell;` | The variable `g_cell`: Cell that MazeIsOpen looks at. It lies in the RAM. Only this file can use it. |
| 33 | `static unsigned char g_line;` | The variable `g_line`: Line of the walls that MazeIsOpen looks at. It lies in the RAM. Only this file can use it. |
| 36 | `static const unsigned char g_step_xs[] = {0, 1, 0, 255};` | The table `g_step_xs`: Pixels to add for one step: up, right, down, left. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `0`, right: `1`, down: `0`, left: `255`. |
| 38 | `static const unsigned char g_step_ys[] = {255, 0, 1, 0};` | The table `g_step_ys`: Rows to add for one step: up, right, down, left. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `255`, right: `0`, down: `1`, left: `0`. |
| 40 | `static const unsigned char g_cell_bits[] = {` | The table `g_cell_bits`: Playfield bits of each cell in the left half. It never changes, so it lies in the ROM. Only this file can use it. |
| 41 | `0x30, 0xC0, 0xC0, 0x30, 0x0C, 0x03, 0x03, 0x0C, 0x30, 0xC0};` | The numbers in this line are for cell 0: `0x30`, cell 1: `0xC0`, cell 2: `0xC0`, cell 3: `0x30`, cell 4: `0x0C`, cell 5: `0x03`, cell 6: `0x03`, cell 7: `0x0C`, cell 8: `0x30`, cell 9: `0xC0`. |
| 43 | `void MazeInit(void) {` | The function `MazeInit` begins here. Opens the maze and gives it its color. |
| 44 | `g_maze_first = 0;` | Puts `0` into `g_maze_first`. `g_maze_first`: First line of the maze in the tables. |
| 45 | `TIA.colupf = COLOR_WALLS;` | Puts `COLOR_WALLS` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `COLOR_WALLS` is `0x84`: Color of the walls. |
| 46 | `TIA.ctrlpf = PLAYFIELD_MODE;` | Puts `PLAYFIELD_MODE` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `PLAYFIELD_MODE` is `0x01`: Mirrored playfield. |
| 47 | `}` | The end of the function `MazeInit`. |
| 49 | `unsigned char MazeIsOnCell(void) {` | The function `MazeIsOnCell` begins here. Checks if g_walk_x and g_walk_y are exactly on a cell. It gives back: 1 if they are, else 0. Only there one can turn. |
| 50 | `return !((g_walk_x \| g_walk_y) & (CELL - 1));` | Leaves the function and gives back `!((g_walk_x \| g_walk_y) & (CELL - 1))`. `g_walk_x`: Column of the one that walks. `g_walk_y`: Row of the one that walks. `CELL` is `8`: Width of one cell in pixels, and its height in rows. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. `\|` puts the bits of both sides together. |
| 51 | `}` | The end of the function `MazeIsOnCell`. |
| 57 | `static unsigned char FindWall(void) {` | The function `FindWall` begins here. Looks for a wall in the cell g_cell of the line g_line. It gives back: 0 if it is open, else another number. |
| 58 | `if (g_cell < CELL_PF1)` | Is `g_cell < CELL_PF1` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `CELL_PF1` is `2`: First cell in PF1. |
| 59 | `return g_maze_pf0[g_line] & g_cell_bits[g_cell];` | Leaves the function and gives back `g_maze_pf0[g_line] & g_cell_bits[g_cell]`. `g_maze_pf0`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at. `&` keeps only the bits that are 1 on both sides. |
| 60 | `if (g_cell < CELL_PF2)` | Is `g_cell < CELL_PF2` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `CELL_PF2` is `6`: First cell in PF2. |
| 61 | `return g_maze_pf1[g_line] & g_cell_bits[g_cell];` | Leaves the function and gives back `g_maze_pf1[g_line] & g_cell_bits[g_cell]`. `g_maze_pf1`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at. `&` keeps only the bits that are 1 on both sides. |
| 62 | `return g_maze_pf2[g_line] & g_cell_bits[g_cell];` | Leaves the function and gives back `g_maze_pf2[g_line] & g_cell_bits[g_cell]`. `g_maze_pf2`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at. `&` keeps only the bits that are 1 on both sides. |
| 63 | `}` | The end of the function `FindWall`. |
| 69 | `unsigned char MazeIsOpen(void) {` | The function `MazeIsOpen` begins here. Checks the next cell in the direction g_walk_way. It gives back: 1 if it is open, else 0. |
| 70 | `g_cell = (g_walk_x >> 3) + g_step_xs[g_walk_way];` | Puts `(g_walk_x >> 3) + g_step_xs[g_walk_way]` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. `g_walk_x`: Column of the one that walks. `g_step_xs`: Pixels to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. `>> 3` moves all bits 3 to the right. That divides by 8. |
| 71 | `g_line = (g_walk_y >> 3) + g_step_ys[g_walk_way];` | Puts `(g_walk_y >> 3) + g_step_ys[g_walk_way]` into `g_line`. `g_line`: Line of the walls that MazeIsOpen looks at. `g_walk_y`: Row of the one that walks. `g_step_ys`: Rows to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. `>> 3` moves all bits 3 to the right. That divides by 8. |
| 72 | `g_line += g_maze_first;` | Adds `g_maze_first` to `g_line`. `g_line`: Line of the walls that MazeIsOpen looks at. `g_maze_first`: First line of the maze in the tables. |
| 73 | `if (g_cell > LAST_CELL)` | Is `g_cell > LAST_CELL` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `LAST_CELL` is `19`: Last cell of a line. |
| 74 | `g_cell = 0;` | Puts `0` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. |
| 75 | `if (g_cell >= HALF_CELLS)` | Is `g_cell >= HALF_CELLS` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `HALF_CELLS` is `10`: Cells in half a line. `>=` means: bigger, or the same. |
| 76 | `g_cell = LAST_CELL - g_cell;` | Puts `LAST_CELL - g_cell` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. `LAST_CELL` is `19`: Last cell of a line. |
| 77 | `return !FindWall();` | Leaves the function and gives back `!FindWall()`. `FindWall`: Looks for a wall in the cell g_cell of the line g_line. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 78 | `}` | The end of the function `MazeIsOpen`. |
| 80 | `void MazeWalk(void) {` | The function `MazeWalk` begins here. Moves g_walk_x and g_walk_y one step. |
| 81 | `g_walk_x += g_step_xs[g_walk_way];` | Adds `g_step_xs[g_walk_way]` to `g_walk_x`. `g_walk_x`: Column of the one that walks. `g_step_xs`: Pixels to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. |
| 82 | `g_walk_y += g_step_ys[g_walk_way];` | Adds `g_step_ys[g_walk_way]` to `g_walk_y`. `g_walk_y`: Row of the one that walks. `g_step_ys`: Rows to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks. |
| 83 | `if (g_walk_x < SCREEN_WIDTH)` | Is `g_walk_x < SCREEN_WIDTH` true? Then the next part runs. `g_walk_x`: Column of the one that walks. `SCREEN_WIDTH` is `160`: Pixels in one scanline. |
| 84 | `return;` | Leaves the function now. |
| 86 | `g_walk_x = g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0;` | Puts `g_walk_way == GO_LEFT ? SCREEN_WIDTH - 1 : 0` into `g_walk_x`. `g_walk_x`: Column of the one that walks. `g_walk_way`: Direction of the one that walks. `GO_LEFT` is `3`: Direction left. `SCREEN_WIDTH` is `160`: Pixels in one scanline. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. The comment above it says why: A tunnel leads to the other side of the screen. |
| 87 | `}` | The end of the function `MazeWalk`. |

#### File: [`maze.h`](0x0025_walls-stop/maze.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef MAZE_H
#define MAZE_H

/** Lines of one maze. */
#define MAZE_LINES 11
/** Width of one cell in pixels, and its height in rows. */
#define CELL 8
/** Pixels in one scanline. */
#define SCREEN_WIDTH 160

/** Direction up. The others follow clockwise. */
#define GO_UP 0
/** Direction right. */
#define GO_RIGHT 1
/** Direction down. */
#define GO_DOWN 2
/** Direction left. */
#define GO_LEFT 3
/** Number of directions. */
#define GO_COUNT 4
/** Turns a direction around when it is added with ^. */
#define GO_BACK 2

/** Walls of the maze. */
extern const unsigned char g_maze_pf0[];
/** Walls of the maze. */
extern const unsigned char g_maze_pf1[];
/** Walls of the maze. */
extern const unsigned char g_maze_pf2[];
/** Column of the one that walks, 0 to 159. */
extern unsigned char g_walk_x;
/** Row of the one that walks, 0 to 80. */
extern unsigned char g_walk_y;
/** Direction of the one that walks, such as GO_UP. */
extern unsigned char g_walk_way;

/**
 * @brief Opens the maze and gives it its color.
 */
void MazeInit(void);

/**
 * @brief Checks if g_walk_x and g_walk_y are exactly on a cell.
 * @return 1 if they are, else 0. Only there one can turn.
 */
unsigned char MazeIsOnCell(void);

/**
 * @brief Checks the next cell in the direction g_walk_way.
 * @return 1 if it is open, else 0.
 */
unsigned char MazeIsOpen(void);

/**
 * @brief Moves g_walk_x and g_walk_y one step.
 */
void MazeWalk(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef MAZE_H` | Reads the rest of the file only if `MAZE_H` is not known yet. So nothing is read twice. |
| 8 | `#define MAZE_H` | Remembers that this file was read. From now on, `MAZE_H` is known. |
| 11 | `#define MAZE_LINES 11` | From now on, `MAZE_LINES` means `11`. Lines of one maze. It needs no memory. |
| 13 | `#define CELL 8` | From now on, `CELL` means `8`. Width of one cell in pixels, and its height in rows. It needs no memory. |
| 15 | `#define SCREEN_WIDTH 160` | From now on, `SCREEN_WIDTH` means `160`. Pixels in one scanline. It needs no memory. |
| 18 | `#define GO_UP 0` | From now on, `GO_UP` means `0`. Direction up. It needs no memory. |
| 20 | `#define GO_RIGHT 1` | From now on, `GO_RIGHT` means `1`. Direction right. It needs no memory. |
| 22 | `#define GO_DOWN 2` | From now on, `GO_DOWN` means `2`. Direction down. It needs no memory. |
| 24 | `#define GO_LEFT 3` | From now on, `GO_LEFT` means `3`. Direction left. It needs no memory. |
| 26 | `#define GO_COUNT 4` | From now on, `GO_COUNT` means `4`. Number of directions. It needs no memory. |
| 28 | `#define GO_BACK 2` | From now on, `GO_BACK` means `2`. Turns a direction around when it is added with ^. It needs no memory. |
| 31 | `extern const unsigned char g_maze_pf0[];` | The table `g_maze_pf0`: Walls of the maze. It is made in another file. This line only says that it exists. |
| 33 | `extern const unsigned char g_maze_pf1[];` | The table `g_maze_pf1`: Walls of the maze. It is made in another file. This line only says that it exists. |
| 35 | `extern const unsigned char g_maze_pf2[];` | The table `g_maze_pf2`: Walls of the maze. It is made in another file. This line only says that it exists. |
| 37 | `extern unsigned char g_walk_x;` | The variable `g_walk_x`: Column of the one that walks, 0 to 159. It is made in another file. This line only says that it exists. |
| 39 | `extern unsigned char g_walk_y;` | The variable `g_walk_y`: Row of the one that walks, 0 to 80. It is made in another file. This line only says that it exists. |
| 41 | `extern unsigned char g_walk_way;` | The variable `g_walk_way`: Direction of the one that walks, such as GO_UP. It is made in another file. This line only says that it exists. |
| 46 | `void MazeInit(void);` | Says that there is a function `MazeInit`. Its code is in another file. Opens the maze and gives it its color. |
| 52 | `unsigned char MazeIsOnCell(void);` | Says that there is a function `MazeIsOnCell`. Its code is in another file. Checks if g_walk_x and g_walk_y are exactly on a cell. It gives back: 1 if they are, else 0. Only there one can turn. |
| 58 | `unsigned char MazeIsOpen(void);` | Says that there is a function `MazeIsOpen`. Its code is in another file. Checks the next cell in the direction g_walk_way. It gives back: 1 if it is open, else 0. |
| 63 | `void MazeWalk(void);` | Says that there is a function `MazeWalk`. Its code is in another file. Moves g_walk_x and g_walk_y one step. |
| 65 | `#endif` | The end of `#ifndef`. |

#### File: [`runner.c`](0x0025_walls-stop/runner.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "runner.h"
#include "art.h"
#include "kernel.h"
#include "maze.h"
#include <atari2600.h>

/** Column of the start. */
#define START_X 72
/** Row of the start. */
#define START_Y 72
/** Value that mirrors a sprite. */
#define MIRROR_ON 0x08

/** Where the runner goes. */
unsigned char g_runner_way;
/** Where the player wants to go next. */
static unsigned char g_wish;

/** Joystick bit of each direction: up, right, down, left. */
static const unsigned char g_stick_bits[] = {0x10, 0x80, 0x20, 0x40};

void RunnerInit(void) {
    g_runner_x = START_X;
    g_runner_y = START_Y;
    g_runner_art = ART_RUNNER;
    g_runner_way = GO_LEFT;
    g_wish = GO_LEFT;
    g_runner_side = MIRROR_ON;
}

/**
 * @brief Reads the joystick. The last wish stays until a new one.
 *
 * On a slant, two directions are pressed. The one that is not the
 * way of the runner wins, so it turns at the next corner.
 */
void RunnerReadStick(void) {
    unsigned char way;
    for (way = 0; way != GO_COUNT; ++way) {
        if (RIOT.swcha & g_stick_bits[way])
            continue;
        g_wish = way;
        if (way != g_runner_way)
            return;
    }
}

/**
 * @brief Decides where the runner goes between two cells. There it
 *        can only turn around.
 * @return 1, because the way is always open.
 */
static unsigned char FindBetween(void) {
    if ((g_wish ^ g_runner_way) != GO_BACK)
        g_walk_way = g_runner_way;
    return 1;
}

/**
 * @brief Decides where the runner goes, and puts it into g_walk_way.
 * @return 1 if the runner can go there, else 0.
 */
static unsigned char FindWay(void) {
    g_walk_way = g_wish;
    if (!MazeIsOnCell())
        return FindBetween();
    if (MazeIsOpen())
        return 1;
    g_walk_way = g_runner_way;
    return MazeIsOpen();
}

/**
 * @brief Looks to the side in which the runner goes.
 */
static void Look(void) {
    if (g_runner_way == GO_LEFT)
        g_runner_side = MIRROR_ON;
    if (g_runner_way == GO_RIGHT)
        g_runner_side = 0;
}

/**
 * @brief Walks one step in the direction g_walk_way.
 */
static void Walk(void) {
    g_runner_way = g_walk_way;
    Look();
    MazeWalk();
    g_runner_x = g_walk_x;
    g_runner_y = g_walk_y;
    g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;
}

void RunnerUpdate(void) {
    g_walk_x = g_runner_x;
    g_walk_y = g_runner_y;
    if (FindWay())
        Walk();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "runner.h"` | Brings in `runner.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 14 | `#define START_X 72` | From now on, `START_X` means `72`. Column of the start. It needs no memory. |
| 16 | `#define START_Y 72` | From now on, `START_Y` means `72`. Row of the start. It needs no memory. |
| 18 | `#define MIRROR_ON 0x08` | From now on, `MIRROR_ON` means `0x08`. Value that mirrors a sprite. It needs no memory. |
| 21 | `unsigned char g_runner_way;` | The variable `g_runner_way`: Where the runner goes. It lies in the RAM. |
| 23 | `static unsigned char g_wish;` | The variable `g_wish`: Where the player wants to go next. It lies in the RAM. Only this file can use it. |
| 26 | `static const unsigned char g_stick_bits[] = {0x10, 0x80, 0x20, 0x40};` | The table `g_stick_bits`: Joystick bit of each direction: up, right, down, left. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for up: `0x10`, right: `0x80`, down: `0x20`, left: `0x40`. |
| 28 | `void RunnerInit(void) {` | The function `RunnerInit` begins here. Puts the runner at the start. |
| 29 | `g_runner_x = START_X;` | Puts `START_X` into `g_runner_x`. `g_runner_x`: Left edge of the runner, 0 to 159. `START_X` is `72`: Column of the start. |
| 30 | `g_runner_y = START_Y;` | Puts `START_Y` into `g_runner_y`. `g_runner_y`: Top row of the runner, 1 to 80. `START_Y` is `72`: Row of the start. |
| 31 | `g_runner_art = ART_RUNNER;` | Puts `ART_RUNNER` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_RUNNER` is `0`: The runner. |
| 32 | `g_runner_way = GO_LEFT;` | Puts `GO_LEFT` into `g_runner_way`. `g_runner_way`: Where the runner goes. `GO_LEFT` is `3`: Direction left. |
| 33 | `g_wish = GO_LEFT;` | Puts `GO_LEFT` into `g_wish`. `g_wish`: Where the player wants to go next. `GO_LEFT` is `3`: Direction left. |
| 34 | `g_runner_side = MIRROR_ON;` | Puts `MIRROR_ON` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. `MIRROR_ON` is `0x08`: Value that mirrors a sprite. |
| 35 | `}` | The end of the function `RunnerInit`. |
| 43 | `void RunnerReadStick(void) {` | The function `RunnerReadStick` begins here. Reads the joystick. |
| 44 | `unsigned char way;` | Makes a small variable `way` for this function only. |
| 45 | `for (way = 0; way != GO_COUNT; ++way) {` | A loop. It begins with `way = 0`. It goes on while `way != GO_COUNT` is true, and does `++way` after each round. `GO_COUNT` is `4`: Number of directions. `!=` asks if both sides are different. |
| 46 | `if (RIOT.swcha & g_stick_bits[way])` | Is `RIOT.swcha & g_stick_bits[way]` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `g_stick_bits`: Joystick bit of each direction: up, right, down, left. `&` keeps only the bits that are 1 on both sides. |
| 47 | `continue;` | Skips the rest of this round and goes on with the next one. |
| 48 | `g_wish = way;` | Puts `way` into `g_wish`. `g_wish`: Where the player wants to go next. |
| 49 | `if (way != g_runner_way)` | Is `way != g_runner_way` true? Then the next part runs. `g_runner_way`: Where the runner goes. `!=` asks if both sides are different. |
| 50 | `return;` | Leaves the function now. |
| 51 | `}` | The end of the loop, back to its beginning. |
| 52 | `}` | The end of the function `RunnerReadStick`. |
| 59 | `static unsigned char FindBetween(void) {` | The function `FindBetween` begins here. Decides where the runner goes between two cells. It gives back: 1, because the way is always open. |
| 60 | `if ((g_wish ^ g_runner_way) != GO_BACK)` | Is `(g_wish ^ g_runner_way) != GO_BACK` true? Then the next part runs. `g_wish`: Where the player wants to go next. `g_runner_way`: Where the runner goes. `GO_BACK` is `2`: Turns a direction around when it is added with ^. `!=` asks if both sides are different. |
| 61 | `g_walk_way = g_runner_way;` | Puts `g_runner_way` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_runner_way`: Where the runner goes. |
| 62 | `return 1;` | Leaves the function and gives back `1`. |
| 63 | `}` | The end of the function `FindBetween`. |
| 69 | `static unsigned char FindWay(void) {` | The function `FindWay` begins here. Decides where the runner goes, and puts it into g_walk_way. It gives back: 1 if the runner can go there, else 0. |
| 70 | `g_walk_way = g_wish;` | Puts `g_wish` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_wish`: Where the player wants to go next. |
| 71 | `if (!MazeIsOnCell())` | Is `!MazeIsOnCell()` true? Then the next part runs. `MazeIsOnCell`: Checks if g_walk_x and g_walk_y are exactly on a cell. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 72 | `return FindBetween();` | Leaves the function and gives back `FindBetween()`. `FindBetween`: Decides where the runner goes between two cells. |
| 73 | `if (MazeIsOpen())` | Is `MazeIsOpen()` true? Then the next part runs. `MazeIsOpen`: Checks the next cell in the direction g_walk_way. |
| 74 | `return 1;` | Leaves the function and gives back `1`. |
| 75 | `g_walk_way = g_runner_way;` | Puts `g_runner_way` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_runner_way`: Where the runner goes. |
| 76 | `return MazeIsOpen();` | Leaves the function and gives back `MazeIsOpen()`. `MazeIsOpen`: Checks the next cell in the direction g_walk_way. |
| 77 | `}` | The end of the function `FindWay`. |
| 82 | `static void Look(void) {` | The function `Look` begins here. Looks to the side in which the runner goes. |
| 83 | `if (g_runner_way == GO_LEFT)` | Is `g_runner_way == GO_LEFT` true? Then the next part runs. `g_runner_way`: Where the runner goes. `GO_LEFT` is `3`: Direction left. `==` asks if both sides are the same. |
| 84 | `g_runner_side = MIRROR_ON;` | Puts `MIRROR_ON` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. `MIRROR_ON` is `0x08`: Value that mirrors a sprite. |
| 85 | `if (g_runner_way == GO_RIGHT)` | Is `g_runner_way == GO_RIGHT` true? Then the next part runs. `g_runner_way`: Where the runner goes. `GO_RIGHT` is `1`: Direction right. `==` asks if both sides are the same. |
| 86 | `g_runner_side = 0;` | Puts `0` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. |
| 87 | `}` | The end of the function `Look`. |
| 92 | `static void Walk(void) {` | The function `Walk` begins here. Walks one step in the direction g_walk_way. |
| 93 | `g_runner_way = g_walk_way;` | Puts `g_walk_way` into `g_runner_way`. `g_runner_way`: Where the runner goes. `g_walk_way`: Direction of the one that walks, such as GO_UP. |
| 94 | `Look();` | Calls the function `Look`: Looks to the side in which the runner goes. After that, the program goes on here. |
| 95 | `MazeWalk();` | Calls the function `MazeWalk`: Moves g_walk_x and g_walk_y one step. After that, the program goes on here. |
| 96 | `g_runner_x = g_walk_x;` | Puts `g_walk_x` into `g_runner_x`. `g_runner_x`: Left edge of the runner, 0 to 159. `g_walk_x`: Column of the one that walks, 0 to 159. |
| 97 | `g_runner_y = g_walk_y;` | Puts `g_walk_y` into `g_runner_y`. `g_runner_y`: Top row of the runner, 1 to 80. `g_walk_y`: Row of the one that walks, 0 to 80. |
| 98 | `g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;` | Puts `ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_RUNNER` is `0`: The runner. `g_walk_x`: Column of the one that walks, 0 to 159. `g_walk_y`: Row of the one that walks, 0 to 80. `&` keeps only the bits that are 1 on both sides. |
| 99 | `}` | The end of the function `Walk`. |
| 101 | `void RunnerUpdate(void) {` | The function `RunnerUpdate` begins here. Runs one step. |
| 102 | `g_walk_x = g_runner_x;` | Puts `g_runner_x` into `g_walk_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `g_runner_x`: Left edge of the runner, 0 to 159. |
| 103 | `g_walk_y = g_runner_y;` | Puts `g_runner_y` into `g_walk_y`. `g_walk_y`: Row of the one that walks, 0 to 80. `g_runner_y`: Top row of the runner, 1 to 80. |
| 104 | `if (FindWay())` | Is `FindWay()` true? Then the next part runs. `FindWay`: Decides where the runner goes, and puts it into g_walk_way. |
| 105 | `Walk();` | Calls the function `Walk`: Walks one step in the direction g_walk_way. After that, the program goes on here. |
| 106 | `}` | The end of the function `RunnerUpdate`. |

#### File: [`main.c`](0x0025_walls-stop/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include "kernel.h"
#include "maze.h"
#include "random.h"
#include "runner.h"
#include "score.h"
#include "screen.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Game Reset switch bit, 0 while pressed. */
#define SWITCH_RESET 0x01
/** Color of the text. */
#define COLOR_TEXT 0x0E

/**
 * @brief Opens the maze and gets everything ready.
 */
static void StartLevel(void) {
    MazeInit();
    SoundPlay(SOUND_LEVEL);
    RunnerInit();
}

/**
 * @brief Starts a new game.
 */
static void StartGame(void) {
    SoundInit();
    ScoreInit();
    StartLevel();
}

/**
 * @brief Writes the score and the lives.
 */
static void ShowScore(void) {
    TextDigits(g_score[1]);
    TextDigits(g_score[0]);
    TextLetter(LETTER_RUNNER);
    TextLetter(g_lives);
}

/**
 * @brief Puts the score on the screen.
 */
static void ShowText(void) {
    g_text_place = 0;
    ShowScore();
}

/**
 * @brief Decides what happens in this frame.
 */
static void UpdateGame(void) {
    if (!(RIOT.swchb & SWITCH_RESET))
        StartGame();
    else
        RunnerUpdate();
}

/**
 * @brief Gets the sound and the picture ready.
 */
static void Prepare(void) {
    SoundUpdate();
    TIA.colup0 = COLOR_TEXT;
    TIA.colup1 = COLOR_TEXT;
    ShowText();
    RunnerReadStick();
    KernelPlace();
}

/**
 * @brief Runs one frame of the game.
 *
 * It ends in the overscan, so there is time left to get the next
 * frame ready.
 */
static void RunFrame(void) {
    FrameWaitEnd();
    FrameBegin();
    Prepare();
    FrameWaitVisible();
    KernelDraw();
    FrameBeginOverscan();
    ++g_time;
    UpdateGame();
}

/**
 * @brief Program entry point.
 */
void main(void) {
    FrameBeginOverscan();
    ScreenShow(SCREEN_TITLE);
    StartGame();
    for (;;)
        RunFrame();
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "kernel.h"` | Brings in `kernel.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "runner.h"` | Brings in `runner.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 15 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 16 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 19 | `#define SWITCH_RESET 0x01` | From now on, `SWITCH_RESET` means `0x01`. Game Reset switch bit, 0 while pressed. It needs no memory. |
| 21 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of the text. It needs no memory. |
| 26 | `static void StartLevel(void) {` | The function `StartLevel` begins here. Opens the maze and gets everything ready. |
| 27 | `MazeInit();` | Calls the function `MazeInit`: Opens the maze and gives it its color. After that, the program goes on here. |
| 28 | `SoundPlay(SOUND_LEVEL);` | Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_LEVEL`. After that, the program goes on here. `SOUND_LEVEL` is `5`: A new level begins. |
| 29 | `RunnerInit();` | Calls the function `RunnerInit`: Puts the runner at the start. After that, the program goes on here. |
| 30 | `}` | The end of the function `StartLevel`. |
| 35 | `static void StartGame(void) {` | The function `StartGame` begins here. Starts a new game. |
| 36 | `SoundInit();` | Calls the function `SoundInit`: Stops all sound. After that, the program goes on here. |
| 37 | `ScoreInit();` | Calls the function `ScoreInit`: Sets the score to 0 and fills up the lives. After that, the program goes on here. |
| 38 | `StartLevel();` | Calls the function `StartLevel`: Opens the maze and gets everything ready. After that, the program goes on here. |
| 39 | `}` | The end of the function `StartGame`. |
| 44 | `static void ShowScore(void) {` | The function `ShowScore` begins here. Writes the score and the lives. |
| 45 | `TextDigits(g_score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[1]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 46 | `TextDigits(g_score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `g_score[0]`. After that, the program goes on here. `g_score`: Last two digits of the score, and first two digits. |
| 47 | `TextLetter(LETTER_RUNNER);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `LETTER_RUNNER`. After that, the program goes on here. `LETTER_RUNNER` is `11`: Number of the runner in the font. |
| 48 | `TextLetter(g_lives);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_lives`. After that, the program goes on here. `g_lives`: Lives that are left. |
| 49 | `}` | The end of the function `ShowScore`. |
| 54 | `static void ShowText(void) {` | The function `ShowText` begins here. Puts the score on the screen. |
| 55 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 56 | `ShowScore();` | Calls the function `ShowScore`: Writes the score and the lives. After that, the program goes on here. |
| 57 | `}` | The end of the function `ShowText`. |
| 62 | `static void UpdateGame(void) {` | The function `UpdateGame` begins here. Decides what happens in this frame. |
| 63 | `if (!(RIOT.swchb & SWITCH_RESET))` | Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 64 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 65 | `else` | If not, the next part runs. |
| 66 | `RunnerUpdate();` | Calls the function `RunnerUpdate`: Runs one step. After that, the program goes on here. |
| 67 | `}` | The end of the function `UpdateGame`. |
| 72 | `static void Prepare(void) {` | The function `Prepare` begins here. Gets the sound and the picture ready. |
| 73 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 74 | `TIA.colup0 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 75 | `TIA.colup1 = COLOR_TEXT;` | Puts `COLOR_TEXT` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_TEXT` is `0x0E`: Color of the text. |
| 76 | `ShowText();` | Calls the function `ShowText`: Puts the score on the screen. After that, the program goes on here. |
| 77 | `RunnerReadStick();` | Calls the function `RunnerReadStick`: Reads the joystick, and remembers where the player wants to go. After that, the program goes on here. |
| 78 | `KernelPlace();` | Calls the function `KernelPlace`: Moves the text into place. After that, the program goes on here. |
| 79 | `}` | The end of the function `Prepare`. |
| 87 | `static void RunFrame(void) {` | The function `RunFrame` begins here. Runs one frame of the game. |
| 88 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 89 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 90 | `Prepare();` | Calls the function `Prepare`: Gets the sound and the picture ready. After that, the program goes on here. |
| 91 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 92 | `KernelDraw();` | Calls the function `KernelDraw`: Draws the text and the whole maze. After that, the program goes on here. |
| 93 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 94 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts all frames. |
| 95 | `UpdateGame();` | Calls the function `UpdateGame`: Decides what happens in this frame. After that, the program goes on here. |
| 96 | `}` | The end of the function `RunFrame`. |
| 101 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 102 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 103 | `ScreenShow(SCREEN_TITLE);` | Calls the function `ScreenShow`: Shows a screen with text until the button is pressed. It gets `SCREEN_TITLE`. After that, the program goes on here. `SCREEN_TITLE` is `0`: The title. |
| 104 | `StartGame();` | Calls the function `StartGame`: Starts a new game. After that, the program goes on here. |
| 105 | `for (;;)` | Repeats the next part forever. A console never ends its program. |
| 106 | `RunFrame();` | Calls the function `RunFrame`: Runs one frame of the game. After that, the program goes on here. |
| 107 | `}` | The end of the function `main`. |

#### File: [`art.c`](0x0025_walls-stop/art.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "art.h"

/** All pictures, eight lines each, the top line first. */
const unsigned char g_art[] = {
    0x3C, 0x34, 0x3C, 0x18, 0x7E, 0x18, 0x24, 0x42,
    0x3C, 0x34, 0x3C, 0x18, 0x3C, 0x18, 0x18, 0x18,
    0x00, 0x42, 0x24, 0x18, 0x3C, 0x34, 0x7E, 0x5A,
    0x00, 0x00, 0x00, 0x00, 0x18, 0x3C, 0x34, 0xFF,
    0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x7E, 0x66,
    0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x3C, 0x24,
    0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0xA5, 0x24,
    0x3C, 0x7E, 0xDB, 0xFF, 0xDB, 0xBD, 0x24, 0x66};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "art.h"` | Brings in `art.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `const unsigned char g_art[] = {` | The table `g_art`: All pictures, eight lines each, the top line first. It never changes, so it lies in the ROM. |
| 11 | `0x3C, 0x34, 0x3C, 0x18, 0x7E, 0x18, 0x24, 0x42,` | This line has rows 0 to 7 of the runner. |
| 12 | `0x3C, 0x34, 0x3C, 0x18, 0x3C, 0x18, 0x18, 0x18,` | This line has rows 0 to 7 of the runner, second picture. |
| 13 | `0x00, 0x42, 0x24, 0x18, 0x3C, 0x34, 0x7E, 0x5A,` | This line has rows 0 to 7 of the caught runner. |
| 14 | `0x00, 0x00, 0x00, 0x00, 0x18, 0x3C, 0x34, 0xFF,` | This line has rows 0 to 7 of the caught runner, second picture. |
| 15 | `0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x7E, 0x66,` | This line has rows 0 to 7 of the guard. |
| 16 | `0x7E, 0xFF, 0x7E, 0x5A, 0x7E, 0x3C, 0x3C, 0x24,` | This line has rows 0 to 7 of the guard, second picture. |
| 17 | `0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0xA5, 0x24,` | This line has rows 0 to 7 of the guard in fear. |
| 18 | `0x3C, 0x7E, 0xDB, 0xFF, 0xDB, 0xBD, 0x24, 0x66};` | This line has rows 0 to 7 of the guard in fear, second picture. |

#### File: [`art.h`](0x0025_walls-stop/art.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef ART_H
#define ART_H

/** The runner. The second picture follows. */
#define ART_RUNNER 0
/** The runner is caught. The second picture follows. */
#define ART_CAUGHT 16
/** A guard. The second picture follows. */
#define ART_GUARD 32
/** A guard that is afraid. The second picture follows. */
#define ART_AFRAID 48

/** All pictures, eight lines each. */
extern const unsigned char g_art[];

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef ART_H` | Reads the rest of the file only if `ART_H` is not known yet. So nothing is read twice. |
| 8 | `#define ART_H` | Remembers that this file was read. From now on, `ART_H` is known. |
| 11 | `#define ART_RUNNER 0` | From now on, `ART_RUNNER` means `0`. The runner. It needs no memory. |
| 13 | `#define ART_CAUGHT 16` | From now on, `ART_CAUGHT` means `16`. The runner is caught. It needs no memory. |
| 15 | `#define ART_GUARD 32` | From now on, `ART_GUARD` means `32`. A guard. It needs no memory. |
| 17 | `#define ART_AFRAID 48` | From now on, `ART_AFRAID` means `48`. A guard that is afraid. It needs no memory. |
| 20 | `extern const unsigned char g_art[];` | The table `g_art`: All pictures, eight lines each. It is made in another file. This line only says that it exists. |
| 22 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.h`](0x0025_walls-stop/banner.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef BANNER_H
#define BANNER_H

/** Letters in one line of text. */
#define BANNER_LETTERS 6

/** Where each letter begins in the font: low byte, high byte. */
extern unsigned char g_banner[];

/**
 * @brief Places the two sprites that make the text.
 */
void BannerPlace(void);

/**
 * @brief Draws the text, 8 scanlines high.
 */
void BannerDraw(void);

/**
 * @brief Draws the text, 16 scanlines high.
 */
void BannerDrawTall(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef BANNER_H` | Reads the rest of the file only if `BANNER_H` is not known yet. So nothing is read twice. |
| 8 | `#define BANNER_H` | Remembers that this file was read. From now on, `BANNER_H` is known. |
| 11 | `#define BANNER_LETTERS 6` | From now on, `BANNER_LETTERS` means `6`. Letters in one line of text. It needs no memory. |
| 14 | `extern unsigned char g_banner[];` | The table `g_banner`: Where each letter begins in the font: low byte, high byte. It is made in another file. This line only says that it exists. |
| 19 | `void BannerPlace(void);` | Says that there is a function `BannerPlace`. Its code is in another file. Places the two sprites that make the text. |
| 24 | `void BannerDraw(void);` | Says that there is a function `BannerDraw`. Its code is in another file. Draws the text, 8 scanlines high. |
| 29 | `void BannerDrawTall(void);` | Says that there is a function `BannerDrawTall`. Its code is in another file. Draws the text, 16 scanlines high. |
| 31 | `#endif` | The end of `#ifndef`. |

#### File: [`banner.s`](0x0025_walls-stop/banner.s)

```nasm
;
; FILE: banner.s
;
; DESCRIPTION:
; Banner Functions. Draws a line of six letters with two sprites. A scanline
; is 76 cycles long. Comments give the cycle at which a time-critical store
; ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   PlaceSprite                                         ; places one object
  .export   _g_banner: abs                                      ; address of each letter in the font
  .export   _BannerPlace                                        ; places the text
  .export   _BannerDraw                                         ; draws the text
  .export   _BannerDrawTall                                     ; draws the text twice as high

;
; Constants.
;
THREE_COPIES                  = 3                               ; three copies of a sprite, close together
DELAY_ON                      = 1                               ; value that lets a sprite wait
TEXT_X                        = 56                              ; left edge of the text
LAST_ROW                      = 7                               ; last row of a letter

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_banner:
  .res      12                                                  ; address of each letter in the font
BANNER_ROW:
  .res      1                                                   ; row of the letters, counted down to 0
BANNER_FOURTH:
  .res      1                                                   ; keeps the fourth letter until its turn

;
; Initialize the CODE segment. The CODE segment holds the functions in the
; ROM.
;
  .segment  "CODE"                                              ; functions

;
; @brief   Draws one scanline of six letters.
;
; @details The writes at cycles 44 to 53 change each sprite between two of its
;          copies.
;
; @param   None
; @retval  None
;
  .macro    TextLine                                            ; begin of the macro
  ldy       BANNER_ROW                                          ; load row of the letters
  lda       (_g_banner),y                                       ; load first letter
  sta       GRP0                                                ; store first sprite
  sta       WSYNC                                               ; wait for next scanline
  lda       (_g_banner+2),y                                     ; load second letter
  sta       GRP1                                                ; store second sprite (cycle 8)
  lda       (_g_banner+4),y                                     ; load third letter
  sta       GRP0                                                ; store first sprite (cycle 16)
  lda       (_g_banner+6),y                                     ; load fourth letter
  sta       BANNER_FOURTH                                       ; keep fourth letter (cycle 24)
  lda       (_g_banner+8),y                                     ; load fifth letter
  tax                                                           ; move fifth letter into index
  lda       (_g_banner+10),y                                    ; load sixth letter
  tay                                                           ; move sixth letter into index (cycle 38)
  lda       BANNER_FOURTH                                       ; load fourth letter
  sta       GRP1                                                ; store second sprite (cycle 44)
  stx       GRP0                                                ; store first sprite (cycle 47)
  sty       GRP1                                                ; store second sprite (cycle 50)
  sta       GRP0                                                ; store first sprite (cycle 53)
  .endmacro                                                     ; end of the macro

;
; @brief   Places the two sprites that make the text.
;
; @param   None
; @retval  None
;
_BannerPlace:
  lda       #TEXT_X                                             ; load left edge of the text
  ldx       #0                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  lda       #TEXT_X+8                                           ; load left edge of the second letter
  ldx       #1                                                  ; load object number
  jsr       PlaceSprite                                         ; call function
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  rts                                                           ; return to caller

;
; @brief   Lets each sprite make three letters.
;
; @param   None
; @retval  None
;
TextOn:
  lda       #THREE_COPIES                                       ; load size for three copies
  sta       NUSIZ0                                              ; store size of the first sprite
  sta       NUSIZ1                                              ; store size of the second sprite
  lda       #DELAY_ON                                           ; load delay on value
  sta       VDELP0                                              ; store delay of the first sprite
  sta       VDELP1                                              ; store delay of the second sprite
  lda       #LAST_ROW                                           ; load last row of a letter
  sta       BANNER_ROW                                          ; keep row of the letters
  rts                                                           ; return to caller

;
; @brief   Makes both sprites empty and normal again.
;
; @param   None
; @retval  None
;
TextOff:
  lda       #0                                                  ; load empty picture
  sta       GRP0                                                ; store first sprite
  sta       GRP1                                                ; store second sprite
  sta       GRP0                                                ; store first sprite
  sta       VDELP0                                              ; store delay of the first sprite
  sta       VDELP1                                              ; store delay of the second sprite
  sta       NUSIZ0                                              ; store size of the first sprite
  sta       NUSIZ1                                              ; store size of the second sprite
  rts                                                           ; return to caller

;
; @brief   Draws the text, 8 scanlines high.
;
; @param   None
; @retval  None
;
_BannerDraw:
  jsr       TextOn                                              ; call function
BannerDraw_Next:
  TextLine                                                      ; draw one scanline of the text
  dec       BANNER_ROW                                          ; decrement row of the letters
  bpl       BannerDraw_Next                                     ; branch until the last row, 75 cycles each
  jmp       TextOff                                             ; jump to function

;
; @brief   Draws the text, 16 scanlines high.
;
; @param   None
; @retval  None
;
_BannerDrawTall:
  jsr       TextOn                                              ; call function
BannerDrawTall_Next:
  TextLine                                                      ; draw one scanline of the text
  TextLine                                                      ; draw one scanline of the text
  dec       BANNER_ROW                                          ; decrement row of the letters
  bpl       BannerDrawTall_Next                                 ; branch until the last row
  jmp       TextOff                                             ; jump to function
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import PlaceSprite` | Uses names that are made in other files: `PlaceSprite`. |
| 17 | `.export _g_banner: abs` | Lets the other files use: `g_banner`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_banner`: Address of each letter in the font. |
| 18 | `.export _BannerPlace` | Lets the other files use: `BannerPlace`. The compiler puts `_` in front of every name of C. `BannerPlace`: Places the two sprites that make the text. |
| 19 | `.export _BannerDraw` | Lets the other files use: `BannerDraw`. The compiler puts `_` in front of every name of C. `BannerDraw`: Draws the text, 8 scanlines high. |
| 20 | `.export _BannerDrawTall` | Lets the other files use: `BannerDrawTall`. The compiler puts `_` in front of every name of C. `BannerDrawTall`: Draws the text, 16 scanlines high. |
| 25 | `THREE_COPIES = 3` | From now on, `THREE_COPIES` means `3`. Three copies of a sprite, close together. It needs no memory. |
| 26 | `DELAY_ON = 1` | From now on, `DELAY_ON` means `1`. Value that lets a sprite wait. It needs no memory. |
| 27 | `TEXT_X = 56` | From now on, `TEXT_X` means `56`. Left edge of the text. It needs no memory. |
| 28 | `LAST_ROW = 7` | From now on, `LAST_ROW` means `7`. Last row of a letter. It needs no memory. |
| 34 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 35 | `_g_banner:` | `g_banner` is the name of this place in the memory. Address of each letter in the font. |
| 36 | `.res 12` | Keeps 12 bytes of the RAM free for it. |
| 37 | `BANNER_ROW:` | `BANNER_ROW` is the name of this place in the memory. Row of the letters, counted down to 0. |
| 38 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 39 | `BANNER_FOURTH:` | `BANNER_FOURTH` is the name of this place in the memory. Keeps the fourth letter until its turn. |
| 40 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 46 | `.segment "CODE"` | Now the program itself begins. It lies in the ROM. |
| 57 | `.macro TextLine` | A macro with the name `TextLine` begins here. Draws one scanline of six letters. |
| 58 | `ldy BANNER_ROW` | Loads `BANNER_ROW` into Y. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 59 | `lda (_g_banner),y` | Loads the byte number Y behind the address that stands in `g_banner` into A. `g_banner`: Address of each letter in the font. |
| 60 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 61 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 62 | `lda (_g_banner+2),y` | Loads the byte number Y behind the address that stands in `g_banner`, 2 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 63 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 8 of the scanline. |
| 64 | `lda (_g_banner+4),y` | Loads the byte number Y behind the address that stands in `g_banner`, 4 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 65 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 16 of the scanline. |
| 66 | `lda (_g_banner+6),y` | Loads the byte number Y behind the address that stands in `g_banner`, 6 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 67 | `sta BANNER_FOURTH` | Stores A in `BANNER_FOURTH`. A keeps its number. `BANNER_FOURTH`: Keeps the fourth letter until its turn. It is done at cycle 24 of the scanline. |
| 68 | `lda (_g_banner+8),y` | Loads the byte number Y behind the address that stands in `g_banner`, 8 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 69 | `tax` | Copies A to X. A keeps its number. |
| 70 | `lda (_g_banner+10),y` | Loads the byte number Y behind the address that stands in `g_banner`, 10 bytes further, into A. `g_banner`: Address of each letter in the font. |
| 71 | `tay` | Copies A to Y, because Y can count through a table and A cannot. It is done at cycle 38 of the scanline. |
| 72 | `lda BANNER_FOURTH` | Loads `BANNER_FOURTH` into A. `BANNER_FOURTH`: Keeps the fourth letter until its turn. |
| 73 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 44 of the scanline. |
| 74 | `stx GRP0` | Stores X in `GRP0`. X keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 47 of the scanline. |
| 75 | `sty GRP1` | Stores Y in `GRP1`. Y keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. It is done at cycle 50 of the scanline. Because `VDELP0` and `VDELP1` are on, each write to one sprite also makes the waiting picture of the other one visible. |
| 76 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 53 of the scanline. |
| 77 | `.endmacro` | The end of the macro. |
| 85 | `_BannerPlace:` | The function `BannerPlace` begins here. Places the two sprites that make the text. |
| 86 | `lda #TEXT_X` | Loads the number `TEXT_X` into A. `TEXT_X`: Left edge of the text. |
| 87 | `ldx #0` | Loads the number `0` into X. |
| 88 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. |
| 89 | `lda #TEXT_X+8` | Loads the number `TEXT_X+8` into A. `TEXT_X`: Left edge of the text. |
| 90 | `ldx #1` | Loads the number `1` into X. |
| 91 | `jsr PlaceSprite` | Calls `PlaceSprite`. After that, the program goes on in the next line. |
| 92 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 93 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 94 | `rts` | Goes back to the place that has called this function. |
| 102 | `TextOn:` | The function `TextOn` begins here. Lets each sprite make three letters. |
| 103 | `lda #THREE_COPIES` | Loads the number `THREE_COPIES` into A. `THREE_COPIES`: Three copies of a sprite, close together. |
| 104 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 105 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. |
| 106 | `lda #DELAY_ON` | Loads the number `DELAY_ON` into A. `DELAY_ON`: Value that lets a sprite wait. |
| 107 | `sta VDELP0` | Stores A in `VDELP0`. A keeps its number. `VDELP0` belongs to the TIA: with 1, a new picture for the first sprite waits until the second one gets its own. |
| 108 | `sta VDELP1` | Stores A in `VDELP1`. A keeps its number. `VDELP1` belongs to the TIA: with 1, a new picture for the second sprite waits until the first one gets its own. |
| 109 | `lda #LAST_ROW` | Loads the number `LAST_ROW` into A. `LAST_ROW`: Last row of a letter. |
| 110 | `sta BANNER_ROW` | Stores A in `BANNER_ROW`. A keeps its number. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 111 | `rts` | Goes back to the place that has called this function. |
| 119 | `TextOff:` | The function `TextOff` begins here. Makes both sprites empty and normal again. |
| 120 | `lda #0` | Loads the number `0` into A. |
| 121 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 122 | `sta GRP1` | Stores A in `GRP1`. A keeps its number. `GRP1` belongs to the TIA: it holds the picture of the second sprite, 8 dots for this line. |
| 123 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 124 | `sta VDELP0` | Stores A in `VDELP0`. A keeps its number. `VDELP0` belongs to the TIA: with 1, a new picture for the first sprite waits until the second one gets its own. |
| 125 | `sta VDELP1` | Stores A in `VDELP1`. A keeps its number. `VDELP1` belongs to the TIA: with 1, a new picture for the second sprite waits until the first one gets its own. |
| 126 | `sta NUSIZ0` | Stores A in `NUSIZ0`. A keeps its number. `NUSIZ0` belongs to the TIA: it is the size of the first sprite and its shot, and the number of copies. |
| 127 | `sta NUSIZ1` | Stores A in `NUSIZ1`. A keeps its number. `NUSIZ1` belongs to the TIA: it is the size of the second sprite and its shot. |
| 128 | `rts` | Goes back to the place that has called this function. |
| 136 | `_BannerDraw:` | The function `BannerDraw` begins here. Draws the text, 8 scanlines high. |
| 137 | `jsr TextOn` | Calls `TextOn`. After that, the program goes on in the next line. `TextOn`: Lets each sprite make three letters. |
| 138 | `BannerDraw_Next:` | `BannerDraw_Next` is a name for this place. The program jumps here from line 141. |
| 139 | `TextLine` | Puts all lines of the macro `TextLine` here, as if they stood in this place. Draws one scanline of six letters. |
| 140 | `dec BANNER_ROW` | Takes 1 away from `BANNER_ROW`. The chip remembers whether the result is 0 or below 0. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 141 | `bpl BannerDraw_Next` | If the last result was not below 0, the program jumps to `BannerDraw_Next`. That is line 138. If not, it goes on below. In short: 75 cycles each. |
| 142 | `jmp TextOff` | The program jumps to `TextOff`, always. That is line 119. Its `rts` goes back for this function, too. |
| 150 | `_BannerDrawTall:` | The function `BannerDrawTall` begins here. Draws the text, 16 scanlines high. |
| 151 | `jsr TextOn` | Calls `TextOn`. After that, the program goes on in the next line. `TextOn`: Lets each sprite make three letters. |
| 152 | `BannerDrawTall_Next:` | `BannerDrawTall_Next` is a name for this place. The program jumps here from line 156. |
| 153 | `TextLine` | Puts all lines of the macro `TextLine` here, as if they stood in this place. Draws one scanline of six letters. |
| 154 | `TextLine` | Puts all lines of the macro `TextLine` here, as if they stood in this place. Draws one scanline of six letters. |
| 155 | `dec BANNER_ROW` | Takes 1 away from `BANNER_ROW`. The chip remembers whether the result is 0 or below 0. `BANNER_ROW`: Row of the letters, counted down to 0. |
| 156 | `bpl BannerDrawTall_Next` | If the last result was not below 0, the program jumps to `BannerDrawTall_Next`. That is line 152. If not, it goes on below. |
| 157 | `jmp TextOff` | The program jumps to `TextOff`, always. That is line 119. Its `rts` goes back for this function, too. |

#### File: [`decimal.h`](0x0025_walls-stop/decimal.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef DECIMAL_H
#define DECIMAL_H

/** The first number of the sum. */
extern unsigned char g_decimal;

/**
 * @brief Adds a number of two digits to g_decimal.
 * @param number The second number, such as 0x03.
 * @return The last two digits of the sum, such as 0x22.
 */
unsigned char __fastcall__ DecimalAdd(unsigned char number);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef DECIMAL_H` | Reads the rest of the file only if `DECIMAL_H` is not known yet. So nothing is read twice. |
| 8 | `#define DECIMAL_H` | Remembers that this file was read. From now on, `DECIMAL_H` is known. |
| 11 | `extern unsigned char g_decimal;` | The variable `g_decimal`: The first number of the sum. It is made in another file. This line only says that it exists. |
| 18 | `unsigned char __fastcall__ DecimalAdd(unsigned char number);` | Says that there is a function `DecimalAdd`. Its code is in another file. Adds a number of two digits to g_decimal. It gets the number `number`: The second number, such as 0x03. It gives back: The last two digits of the sum, such as 0x22. |
| 20 | `#endif` | The end of `#ifndef`. |

#### File: [`decimal.s`](0x0025_walls-stop/decimal.s)

```nasm
;
; FILE: decimal.s
;
; DESCRIPTION:
; Decimal Functions. Adds two numbers in decimal digits.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .export   _g_decimal: abs                                     ; first number of the sum
  .export   _DecimalAdd                                         ; adds two decimal numbers

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_decimal:
  .res      1                                                   ; first number of the sum

;
; Initialize the CODE segment. The CODE segment holds the functions in the
; ROM.
;
  .segment  "CODE"                                              ; functions

;
; @brief   Adds a number of two digits to g_decimal.
;
; @param   a  the second number
; @retval  x  0, the high byte of the result
;
_DecimalAdd:
  sed                                                           ; set decimal mode, a half byte is a digit
  clc                                                           ; clear carry for the add
  adc       _g_decimal                                          ; add first number of the sum
  cld                                                           ; clear decimal mode
  ldx       #0                                                  ; load high byte, C wants 0 here
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.export _g_decimal: abs` | Lets the other files use: `g_decimal`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_decimal`: First number of the sum. |
| 13 | `.export _DecimalAdd` | Lets the other files use: `DecimalAdd`. The compiler puts `_` in front of every name of C. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 19 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 20 | `_g_decimal:` | `g_decimal` is the name of this place in the memory. First number of the sum. |
| 21 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 27 | `.segment "CODE"` | Now the program itself begins. It lies in the ROM. |
| 35 | `_DecimalAdd:` | The function `DecimalAdd` begins here. Adds a number of two digits to g_decimal. |
| 36 | `sed` | From here on, `adc` adds decimal digits. In short: a half byte is a digit. After this, 9 + 1 is not hex A. It is 0, and 1 is carried over to the next digit. |
| 37 | `clc` | Sets the carry to 0. `adc` needs this, or its result could be 1 too big. |
| 38 | `adc _g_decimal` | Adds `g_decimal` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_decimal`: First number of the sum. |
| 39 | `cld` | From here on, `adc` adds normal numbers again. Every other part of the program needs normal numbers. |
| 40 | `ldx #0` | Loads the number `0` into X. In short: C wants 0 here. |
| 41 | `rts` | Goes back to the place that has called this function. |

#### File: [`font.s`](0x0025_walls-stop/font.s)

```nasm
;
; FILE: font.s
;
; DESCRIPTION:
; Font Data. Holds the pictures of all signs that the text can show.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .export   _g_font                                             ; pictures of all signs

;
; Initialize the STARTUP segment. This segment comes first in the ROM, so
; the table begins on a page. A table that crosses a page would make the
; text too slow.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; Letters of eight rows each. The bottom row comes first.
;
_g_font:
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; 0
  .byte     $3C, $18, $18, $18, $18, $18, $38, $18              ; 1
  .byte     $7E, $60, $30, $18, $0C, $06, $66, $3C              ; 2
  .byte     $3C, $66, $06, $06, $1C, $06, $66, $3C              ; 3
  .byte     $0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C              ; 4
  .byte     $3C, $66, $06, $06, $7C, $60, $60, $7E              ; 5
  .byte     $3C, $66, $66, $66, $7C, $60, $60, $3C              ; 6
  .byte     $30, $30, $18, $18, $0C, $0C, $06, $7E              ; 7
  .byte     $3C, $66, $66, $66, $3C, $66, $66, $3C              ; 8
  .byte     $38, $0C, $06, $3E, $66, $66, $66, $3C              ; 9
  .byte     $00, $00, $00, $00, $00, $00, $00, $00              ; space
  .byte     $66, $24, $5A, $3C, $18, $7E, $3C, $3C              ; runner
  .byte     $18, $3C, $3C, $66, $66, $66, $66, $66              ; V
  .byte     $66, $66, $66, $7E, $66, $66, $3C, $18              ; A
  .byte     $3C, $66, $66, $66, $66, $66, $66, $66              ; U
  .byte     $7E, $60, $60, $60, $60, $60, $60, $60              ; L
  .byte     $18, $18, $18, $18, $18, $18, $18, $7E              ; T
  .byte     $3C, $66, $60, $60, $60, $60, $66, $3C              ; C
  .byte     $66, $66, $66, $66, $7E, $66, $66, $66              ; H
  .byte     $3C, $66, $06, $06, $3C, $60, $66, $3C              ; S
  .byte     $7E, $60, $60, $60, $7C, $60, $60, $7E              ; E
  .byte     $60, $60, $60, $60, $7C, $60, $60, $7E              ; F
  .byte     $3C, $18, $18, $18, $18, $18, $18, $3C              ; I
  .byte     $66, $66, $6C, $78, $7C, $66, $66, $7C              ; R
  .byte     $3C, $66, $66, $6E, $60, $60, $66, $3C              ; G
  .byte     $63, $63, $63, $63, $6B, $7F, $77, $63              ; M
  .byte     $3C, $66, $66, $66, $66, $66, $66, $3C              ; O
  .assert   <_g_font = 0, lderror, "font is not on a page"      ; stop if the table is not on a page
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `.export _g_font` | Lets the other files use: `g_font`. The compiler puts `_` in front of every name of C. `g_font`: Pictures of all signs. |
| 19 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 24 | `_g_font:` | `g_font` is the name of this place in the memory. Pictures of all signs. |
| 25 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: 0. The bottom row comes first. |
| 26 | `.byte $3C, $18, $18, $18, $18, $18, $38, $18` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $38, $18`. This is the picture of the sign: 1. The bottom row comes first. |
| 27 | `.byte $7E, $60, $30, $18, $0C, $06, $66, $3C` | These numbers go straight into the ROM: `$7E, $60, $30, $18, $0C, $06, $66, $3C`. This is the picture of the sign: 2. The bottom row comes first. |
| 28 | `.byte $3C, $66, $06, $06, $1C, $06, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $1C, $06, $66, $3C`. This is the picture of the sign: 3. The bottom row comes first. |
| 29 | `.byte $0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C` | These numbers go straight into the ROM: `$0C, $0C, $0C, $7E, $6C, $3C, $1C, $0C`. This is the picture of the sign: 4. The bottom row comes first. |
| 30 | `.byte $3C, $66, $06, $06, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $7C, $60, $60, $7E`. This is the picture of the sign: 5. The bottom row comes first. |
| 31 | `.byte $3C, $66, $66, $66, $7C, $60, $60, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $7C, $60, $60, $3C`. This is the picture of the sign: 6. The bottom row comes first. |
| 32 | `.byte $30, $30, $18, $18, $0C, $0C, $06, $7E` | These numbers go straight into the ROM: `$30, $30, $18, $18, $0C, $0C, $06, $7E`. This is the picture of the sign: 7. The bottom row comes first. |
| 33 | `.byte $3C, $66, $66, $66, $3C, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $3C, $66, $66, $3C`. This is the picture of the sign: 8. The bottom row comes first. |
| 34 | `.byte $38, $0C, $06, $3E, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$38, $0C, $06, $3E, $66, $66, $66, $3C`. This is the picture of the sign: 9. The bottom row comes first. |
| 35 | `.byte $00, $00, $00, $00, $00, $00, $00, $00` | These numbers go straight into the ROM: `$00, $00, $00, $00, $00, $00, $00, $00`. This is the picture of the sign: space. The bottom row comes first. |
| 36 | `.byte $66, $24, $5A, $3C, $18, $7E, $3C, $3C` | These numbers go straight into the ROM: `$66, $24, $5A, $3C, $18, $7E, $3C, $3C`. This is the picture of the sign: runner. The bottom row comes first. |
| 37 | `.byte $18, $3C, $3C, $66, $66, $66, $66, $66` | These numbers go straight into the ROM: `$18, $3C, $3C, $66, $66, $66, $66, $66`. This is the picture of the sign: V. The bottom row comes first. |
| 38 | `.byte $66, $66, $66, $7E, $66, $66, $3C, $18` | These numbers go straight into the ROM: `$66, $66, $66, $7E, $66, $66, $3C, $18`. This is the picture of the sign: A. The bottom row comes first. |
| 39 | `.byte $3C, $66, $66, $66, $66, $66, $66, $66` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $66`. This is the picture of the sign: U. The bottom row comes first. |
| 40 | `.byte $7E, $60, $60, $60, $60, $60, $60, $60` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $60, $60, $60, $60`. This is the picture of the sign: L. The bottom row comes first. |
| 41 | `.byte $18, $18, $18, $18, $18, $18, $18, $7E` | These numbers go straight into the ROM: `$18, $18, $18, $18, $18, $18, $18, $7E`. This is the picture of the sign: T. The bottom row comes first. |
| 42 | `.byte $3C, $66, $60, $60, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $60, $60, $60, $60, $66, $3C`. This is the picture of the sign: C. The bottom row comes first. |
| 43 | `.byte $66, $66, $66, $66, $7E, $66, $66, $66` | These numbers go straight into the ROM: `$66, $66, $66, $66, $7E, $66, $66, $66`. This is the picture of the sign: H. The bottom row comes first. |
| 44 | `.byte $3C, $66, $06, $06, $3C, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $06, $06, $3C, $60, $66, $3C`. This is the picture of the sign: S. The bottom row comes first. |
| 45 | `.byte $7E, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$7E, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: E. The bottom row comes first. |
| 46 | `.byte $60, $60, $60, $60, $7C, $60, $60, $7E` | These numbers go straight into the ROM: `$60, $60, $60, $60, $7C, $60, $60, $7E`. This is the picture of the sign: F. The bottom row comes first. |
| 47 | `.byte $3C, $18, $18, $18, $18, $18, $18, $3C` | These numbers go straight into the ROM: `$3C, $18, $18, $18, $18, $18, $18, $3C`. This is the picture of the sign: I. The bottom row comes first. |
| 48 | `.byte $66, $66, $6C, $78, $7C, $66, $66, $7C` | These numbers go straight into the ROM: `$66, $66, $6C, $78, $7C, $66, $66, $7C`. This is the picture of the sign: R. The bottom row comes first. |
| 49 | `.byte $3C, $66, $66, $6E, $60, $60, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $6E, $60, $60, $66, $3C`. This is the picture of the sign: G. The bottom row comes first. |
| 50 | `.byte $63, $63, $63, $63, $6B, $7F, $77, $63` | These numbers go straight into the ROM: `$63, $63, $63, $63, $6B, $7F, $77, $63`. This is the picture of the sign: M. The bottom row comes first. |
| 51 | `.byte $3C, $66, $66, $66, $66, $66, $66, $3C` | These numbers go straight into the ROM: `$3C, $66, $66, $66, $66, $66, $66, $3C`. This is the picture of the sign: O. The bottom row comes first. |
| 52 | `.assert <_g_font = 0, lderror, "font is not on a page"` | Stops the build if the table does not begin on a page. Else the text would be drawn too slowly. |

#### File: [`frame.c`](0x0025_walls-stop/frame.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "frame.h"
#include <atari2600.h>

/*
 * One tick is 64 cycles, and one scanline is 76. Each timer starts at
 * the beginning of a line. These numbers are chosen so that no timer
 * runs out near the end of a line. Else a frame could get one line
 * more now and then, and the picture would jump. All three together
 * make 262 lines.
 */

/** Timer ticks until the picture starts. */
#define VBLANK_TICKS 38
/** Timer ticks for the overscan, below the picture. */
#define OVERSCAN_TICKS 39
/** Timer ticks for a picture that only has text. */
#define PICTURE_TICKS 226
/** Value that turns on vertical sync, or blanks the screen. */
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

void FrameBeginPicture(void) {
    RIOT.tim64t = PICTURE_TICKS;
    TIA.vblank = 0;
}

void FrameEndPicture(void) {
    WaitTimer();
    TIA.wsync = 0;
    TIA.vblank = SIGNAL_ON;
}

void FrameBeginOverscan(void) {
    /* The timer always starts at the beginning of a line. */
    TIA.wsync = 0;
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
| 19 | `#define VBLANK_TICKS 38` | From now on, `VBLANK_TICKS` means `38`. Timer ticks until the picture starts. It needs no memory. |
| 21 | `#define OVERSCAN_TICKS 39` | From now on, `OVERSCAN_TICKS` means `39`. Timer ticks for the overscan, below the picture. It needs no memory. |
| 23 | `#define PICTURE_TICKS 226` | From now on, `PICTURE_TICKS` means `226`. Timer ticks for a picture that only has text. It needs no memory. |
| 25 | `#define SIGNAL_ON 0x02` | From now on, `SIGNAL_ON` means `0x02`. Value that turns on vertical sync, or blanks the screen. It needs no memory. |
| 27 | `#define TIMER_DONE 0x80` | From now on, `TIMER_DONE` means `0x80`. Timer flag bit that is set once time has run out. It needs no memory. |
| 32 | `static void WaitTimer(void) {` | The function `WaitTimer` begins here. Waits until the timer has run out. |
| 33 | `while (!(RIOT.timint & TIMER_DONE)) {` | Repeats the next part while `!(RIOT.timint & TIMER_DONE)` is true, so not 0. `RIOT.timint` has bit 7 on when the time is over. `TIMER_DONE` is `0x80`: Timer flag bit that is set once time has run out. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 34 | `}` | The end of the loop, back to its beginning. |
| 35 | `}` | The end of the function `WaitTimer`. |
| 37 | `void FrameBegin(void) {` | The function `FrameBegin` begins here. Sends vertical sync and starts vertical blank. |
| 39 | `TIA.wsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. The comment above it says why: Same value twice, so sync starts early in the line. |
| 40 | `TIA.vsync = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. |
| 41 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 42 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 43 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 44 | `TIA.vsync = 0;` | Puts `0` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. |
| 45 | `RIOT.tim64t = VBLANK_TICKS;` | Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `38`: Timer ticks until the picture starts. |
| 46 | `}` | The end of the function `FrameBegin`. |
| 48 | `void FrameWaitVisible(void) {` | The function `FrameWaitVisible` begins here. Waits for the last line of vertical blank. |
| 49 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 50 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 51 | `}` | The end of the function `FrameWaitVisible`. |
| 53 | `void FrameBeginPicture(void) {` | The function `FrameBeginPicture` begins here. Starts the time of the picture. |
| 54 | `RIOT.tim64t = PICTURE_TICKS;` | Puts `PICTURE_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `PICTURE_TICKS` is `226`: Timer ticks for a picture that only has text. |
| 55 | `TIA.vblank = 0;` | Puts `0` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. |
| 56 | `}` | The end of the function `FrameBeginPicture`. |
| 58 | `void FrameEndPicture(void) {` | The function `FrameEndPicture` begins here. Waits for the end of the picture, and blanks the screen. |
| 59 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 60 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 61 | `TIA.vblank = SIGNAL_ON;` | Puts `SIGNAL_ON` into `TIA.vblank`. `TIA.vblank` makes the screen dark or bright. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync, or blanks the screen. |
| 62 | `}` | The end of the function `FrameEndPicture`. |
| 64 | `void FrameBeginOverscan(void) {` | The function `FrameBeginOverscan` begins here. Starts the overscan timer after the picture. |
| 66 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. The comment above it says why: The timer always starts at the beginning of a line. |
| 67 | `RIOT.tim64t = OVERSCAN_TICKS;` | Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `39`: Timer ticks for the overscan, below the picture. |
| 68 | `}` | The end of the function `FrameBeginOverscan`. |
| 70 | `void FrameWaitEnd(void) {` | The function `FrameWaitEnd` begins here. Waits for the last line of overscan. |
| 71 | `WaitTimer();` | Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here. |
| 72 | `}` | The end of the function `FrameWaitEnd`. |

#### File: [`frame.h`](0x0025_walls-stop/frame.h)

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
 * @brief Starts the time of the picture. Only for screens that C
 *        draws.
 */
void FrameBeginPicture(void);

/**
 * @brief Waits for the end of the picture, and blanks the screen.
 */
void FrameEndPicture(void);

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
| 27 | `void FrameBeginPicture(void);` | Says that there is a function `FrameBeginPicture`. Its code is in another file. Starts the time of the picture. |
| 32 | `void FrameEndPicture(void);` | Says that there is a function `FrameEndPicture`. Its code is in another file. Waits for the end of the picture, and blanks the screen. |
| 37 | `void FrameBeginOverscan(void);` | Says that there is a function `FrameBeginOverscan`. Its code is in another file. Starts the overscan timer after the picture. |
| 42 | `void FrameWaitEnd(void);` | Says that there is a function `FrameWaitEnd`. Its code is in another file. Waits for the last line of overscan. |
| 44 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.h`](0x0025_walls-stop/kernel.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef KERNEL_H
#define KERNEL_H

/** Rows of the maze. Each row is two scanlines. */
#define KERNEL_ROWS 88

/** First line of the maze in the tables. */
extern unsigned char g_maze_first;
/** Left edge of the runner, 0 to 159. */
extern unsigned char g_runner_x;
/** Top row of the runner, 1 to 80. */
extern unsigned char g_runner_y;
/** First line of the picture of the runner in g_art. */
extern unsigned char g_runner_art;
/** 0, or 8 to mirror the runner. */
extern unsigned char g_runner_side;

/**
 * @brief Moves the text into place.
 */
void KernelPlace(void);

/**
 * @brief Draws the text and the whole maze. Must follow
 *        FrameWaitVisible.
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
| 11 | `#define KERNEL_ROWS 88` | From now on, `KERNEL_ROWS` means `88`. Rows of the maze. It needs no memory. |
| 14 | `extern unsigned char g_maze_first;` | The variable `g_maze_first`: First line of the maze in the tables. It is made in another file. This line only says that it exists. |
| 16 | `extern unsigned char g_runner_x;` | The variable `g_runner_x`: Left edge of the runner, 0 to 159. It is made in another file. This line only says that it exists. |
| 18 | `extern unsigned char g_runner_y;` | The variable `g_runner_y`: Top row of the runner, 1 to 80. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_runner_art;` | The variable `g_runner_art`: First line of the picture of the runner in g_art. It is made in another file. This line only says that it exists. |
| 22 | `extern unsigned char g_runner_side;` | The variable `g_runner_side`: 0, or 8 to mirror the runner. It is made in another file. This line only says that it exists. |
| 27 | `void KernelPlace(void);` | Says that there is a function `KernelPlace`. Its code is in another file. Moves the text into place. |
| 33 | `void KernelDraw(void);` | Says that there is a function `KernelDraw`. Its code is in another file. Draws the text and the whole maze. |
| 35 | `#endif` | The end of `#ifndef`. |

#### File: [`kernel.s`](0x0025_walls-stop/kernel.s)

```nasm
;
; FILE: kernel.s
;
; DESCRIPTION:
; Vault Chase Kernel Functions. Draws the text, and below it the maze, one
; line after the other while the beam moves. A scanline is 76 cycles long.
; Comments give the cycle at which a time-critical store ends.
;
; AUTHOR: Kevin Thomas
; CREATION DATE: December 30, 2026
; UPDATE DATE: December 31, 2026
;

  .include  "atari2600.inc"                                     ; names of the chips

  .import   _g_art                                              ; pictures of all sprites
  .import   _g_maze_pf0                                         ; maze, columns 0 to 3
  .import   _g_maze_pf1                                         ; maze, columns 4 to 11
  .import   _g_maze_pf2                                         ; maze, columns 12 to 19
  .import   _BannerPlace                                        ; places the text
  .import   _BannerDraw                                         ; draws the text
  .export   _g_maze_first: abs                                  ; first line of the maze in the tables
  .export   _g_runner_x: abs                                    ; left edge of the runner
  .export   _g_runner_y: abs                                    ; top row of the runner
  .export   _g_runner_art: abs                                  ; first picture line of the runner
  .export   _g_runner_side: abs                                 ; 0, or 8 to mirror the runner
  .export   PlaceSprite                                         ; places one object
  .export   _KernelPlace                                        ; places the text
  .export   _KernelDraw                                         ; draws the picture

;
; Constants.
;
KERNEL_ROWS                   = 88                              ; rows on the screen, as in kernel.h
SPRITE_ROWS                   = 8                               ; rows of a sprite
BLANK_ON                      = 2                               ; value that blanks the screen
COLOR_RUNNER                  = $1E                             ; color of the runner

;
; Initialize the ZEROPAGE segment. The ZEROPAGE segment holds the variables
; in the RAM.
;
  .segment  "ZEROPAGE"                                          ; variables
_g_maze_first:
  .res      1                                                   ; first line of the maze in the tables
_g_runner_x:
  .res      1                                                   ; left edge of the runner
_g_runner_y:
  .res      1                                                   ; top row of the runner
_g_runner_art:
  .res      1                                                   ; first picture line of the runner
_g_runner_side:
  .res      1                                                   ; 0, or 8 to mirror the runner
KERNEL_LINE:
  .res      1                                                   ; keeps the line of the maze

;
; Initialize the STARTUP segment. This code always has the same addresses,
; right after the font. So no change of the C files can move a loop across a
; page.
;
  .segment  "STARTUP"                                           ; first in the ROM

;
; @brief   Places a sprite, always in one scanline.
;
; @details The fine move is kept in A, and must be stored right after this.
;
; @param   a     left edge in pixels
; @param   resp  register for the rough position
; @retval  None
;
  .macro    PlaceFast resp                                      ; begin of the macro
  .local    PlaceFast_Divide                                    ; new name each time
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_LINE                                         ; use up 3 cycles (cycle 3)
  sec                                                           ; set carry for the subtract (cycle 5)
PlaceFast_Divide:
  sbc       #15                                                 ; subtract 15 pixels
  bcs       PlaceFast_Divide                                    ; branch until below 0
  .assert   >PlaceFast_Divide = >*, lderror, "crosses a page"   ; stop if the loop crosses a page
  eor       #7                                                  ; turn the rest into a fine move
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  asl       a                                                   ; shift fine move into bits 4-7
  sta       a:resp                                              ; set rough position (cycle 73 at most)
  sta       WSYNC                                               ; wait for next scanline
  .endmacro                                                     ; end of the macro

;
; @brief   Sets the rough column and fine move of one object.
;
; @details Each turn of the loop is 5 cycles, or 15 pixels. What is left over
;          becomes a fine move of -8 to +7 pixels.
;
; @param   a  left edge in pixels, 0 to 159
; @param   x  0 or 1 sprite, 2 or 3 shot, 4 ball
; @retval  None
;
PlaceSprite:
  sta       WSYNC                                               ; wait for next scanline
  bit       KERNEL_LINE                                         ; use up 3 cycles (cycle 3)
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
; @brief   Moves the text into place.
;
; @param   None
; @retval  None
;
_KernelPlace:
  sta       HMCLR                                               ; clear all fine moves
  jmp       _BannerPlace                                        ; jump to function

;
; @brief   Draws the text and the whole maze.
;
; @details Each row is two scanlines. The first one shows the runner and the
;          walls, all of it left of the beam. The second one works out the
;          runner.
;
;          A holds the picture of the runner from one row to the next.
;
; @param   None
; @retval  None
;
_KernelDraw:
  lda       #0                                                  ; load blank off value
  sta       VBLANK                                              ; store value into VBLANK register
  jsr       _BannerDraw                                         ; call function
  sta       HMCLR                                               ; clear all fine moves
  lda       #COLOR_RUNNER                                       ; load color of the runner
  sta       COLUP0                                              ; store color of the first sprite
  lda       _g_runner_side                                      ; load side of the runner
  sta       REFP0                                               ; store mirror of the first sprite
  lda       _g_runner_x                                         ; load left edge of the runner
  PlaceFast RESP0                                               ; place the first sprite
  sta       HMP0                                                ; store fine move
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       WSYNC                                               ; wait for next scanline
  sta       HMOVE                                               ; apply all fine moves
  ldy       _g_maze_first                                       ; load first line of the maze in the tables
  ldx       #0                                                  ; load first row
  txa                                                           ; clear picture of the first sprite
KernelDraw_Row:
  sta       WSYNC                                               ; wait for next scanline
  sta       GRP0                                                ; show the runner (cycle 3)
  lda       _g_maze_pf0,y                                       ; load maze columns 0 to 3
  sta       PF0                                                 ; store walls (cycle 10, before 22)
  lda       _g_maze_pf1,y                                       ; load maze columns 4 to 11
  sta       PF1                                                 ; store walls (cycle 17, before 28)
  lda       _g_maze_pf2,y                                       ; load maze columns 12 to 19
  sta       PF2                                                 ; store walls (cycle 24, before 38)
  inx                                                           ; increment row
  txa                                                           ; move row into accumulator
  and       #7                                                  ; test for a new line, every 8 rows
  bne       KernelDraw_Same_Line                                ; branch if on the same line
  iny                                                           ; increment line of the maze
KernelDraw_Same_Line:
  sta       WSYNC                                               ; wait for next scanline
  sty       KERNEL_LINE                                         ; keep line of the maze
  txa                                                           ; move row into accumulator
  sec                                                           ; set carry for the subtract
  sbc       _g_runner_y                                         ; subtract top row of the runner
  cmp       #SPRITE_ROWS                                        ; compare with sprite height
  bcs       KernelDraw_No_Runner                                ; branch if above or below
  adc       _g_runner_art                                       ; add picture line, the carry is 0 here
  tay                                                           ; move picture row into index
  lda       _g_art,y                                            ; load picture line
KernelDraw_Keep_Runner:
  ldy       KERNEL_LINE                                         ; load line of the maze
  cpx       #KERNEL_ROWS                                        ; compare with number of rows
  bne       KernelDraw_Row                                      ; branch if not the last row (cycle 60)
  beq       KernelDraw_Done                                     ; branch always
KernelDraw_No_Runner:
  lda       #0                                                  ; load empty picture
  beq       KernelDraw_Keep_Runner                              ; branch always
KernelDraw_Done:
  sta       WSYNC                                               ; wait for next scanline
  lda       #0                                                  ; load empty walls
  sta       PF0                                                 ; store walls
  sta       PF1                                                 ; store walls
  sta       PF2                                                 ; store walls
  lda       #BLANK_ON                                           ; load blank on value
  sta       VBLANK                                              ; store value into VBLANK register
  lda       #0                                                  ; load empty picture
  sta       GRP0                                                ; store first sprite
  sta       REFP0                                               ; store 0, or the text would be mirrored
  rts                                                           ; return to caller
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `.include "atari2600.inc"` | Brings in the names of the chips, such as `WSYNC` and `PF0`. This file belongs to cc65. |
| 16 | `.import _g_art` | Uses names that are made in other files: `g_art`. The compiler puts `_` in front of every name of C. `g_art`: All pictures, eight lines each. |
| 17 | `.import _g_maze_pf0` | Uses names that are made in other files: `g_maze_pf0`. The compiler puts `_` in front of every name of C. `g_maze_pf0`: Walls of the maze. |
| 18 | `.import _g_maze_pf1` | Uses names that are made in other files: `g_maze_pf1`. The compiler puts `_` in front of every name of C. `g_maze_pf1`: Walls of the maze. |
| 19 | `.import _g_maze_pf2` | Uses names that are made in other files: `g_maze_pf2`. The compiler puts `_` in front of every name of C. `g_maze_pf2`: Walls of the maze. |
| 20 | `.import _BannerPlace` | Uses names that are made in other files: `BannerPlace`. The compiler puts `_` in front of every name of C. `BannerPlace`: Places the two sprites that make the text. |
| 21 | `.import _BannerDraw` | Uses names that are made in other files: `BannerDraw`. The compiler puts `_` in front of every name of C. `BannerDraw`: Draws the text, 8 scanlines high. |
| 22 | `.export _g_maze_first: abs` | Lets the other files use: `g_maze_first`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_maze_first`: First line of the maze in the tables. |
| 23 | `.export _g_runner_x: abs` | Lets the other files use: `g_runner_x`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_x`: Left edge of the runner. |
| 24 | `.export _g_runner_y: abs` | Lets the other files use: `g_runner_y`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_y`: Top row of the runner. |
| 25 | `.export _g_runner_art: abs` | Lets the other files use: `g_runner_art`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_art`: First picture line of the runner. |
| 26 | `.export _g_runner_side: abs` | Lets the other files use: `g_runner_side`. The compiler puts `_` in front of every name of C. `abs` means: the C files use an address of two bytes for it, as for every variable. `g_runner_side`: 0, or 8 to mirror the runner. |
| 27 | `.export PlaceSprite` | Lets the other files use: `PlaceSprite`. `PlaceSprite`: Sets the rough column and fine move of one object. |
| 28 | `.export _KernelPlace` | Lets the other files use: `KernelPlace`. The compiler puts `_` in front of every name of C. `KernelPlace`: Moves the text into place. |
| 29 | `.export _KernelDraw` | Lets the other files use: `KernelDraw`. The compiler puts `_` in front of every name of C. `KernelDraw`: Draws the text and the whole maze. |
| 34 | `KERNEL_ROWS = 88` | From now on, `KERNEL_ROWS` means `88`. Rows on the screen, as in kernel.h. It needs no memory. |
| 35 | `SPRITE_ROWS = 8` | From now on, `SPRITE_ROWS` means `8`. Rows of a sprite. It needs no memory. |
| 36 | `BLANK_ON = 2` | From now on, `BLANK_ON` means `2`. Value that blanks the screen. It needs no memory. |
| 37 | `COLOR_RUNNER = $1E` | From now on, `COLOR_RUNNER` means `$1E`. Color of the runner. It needs no memory. |
| 43 | `.segment "ZEROPAGE"` | The next names are variables. They lie in the RAM. |
| 44 | `_g_maze_first:` | `g_maze_first` is the name of this place in the memory. First line of the maze in the tables. |
| 45 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 46 | `_g_runner_x:` | `g_runner_x` is the name of this place in the memory. Left edge of the runner. |
| 47 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 48 | `_g_runner_y:` | `g_runner_y` is the name of this place in the memory. Top row of the runner. |
| 49 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 50 | `_g_runner_art:` | `g_runner_art` is the name of this place in the memory. First picture line of the runner. |
| 51 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 52 | `_g_runner_side:` | `g_runner_side` is the name of this place in the memory. 0, or 8 to mirror the runner. |
| 53 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 54 | `KERNEL_LINE:` | `KERNEL_LINE` is the name of this place in the memory. Keeps the line of the maze. |
| 55 | `.res 1` | Keeps 1 byte of the RAM free for it. |
| 62 | `.segment "STARTUP"` | The next part comes first in the ROM. So its addresses never change, and no loop moves across a page. |
| 73 | `.macro PlaceFast resp` | A macro with the name `PlaceFast` begins here. Places a sprite, always in one scanline. It gets: `resp`. |
| 74 | `.local PlaceFast_Divide` | Makes the names `PlaceFast_Divide` new each time the macro is used. Else they would be there twice. |
| 75 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 76 | `bit KERNEL_LINE` | Reads `KERNEL_LINE`, but does nothing with it. `KERNEL_LINE`: Keeps the line of the maze. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 77 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 78 | `PlaceFast_Divide:` | `PlaceFast_Divide` is a name for this place. The program jumps here from line 80. |
| 79 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 80 | `bcs PlaceFast_Divide` | If the carry is 1, the program jumps to `PlaceFast_Divide`. That is line 78. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 81 | `.assert >PlaceFast_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 82 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 83 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 84 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 85 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 86 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 87 | `sta a:resp` | Stores A in `resp`. A keeps its number. It is done at cycle 73 of the scanline. `a:` makes the instruction one byte longer, so it takes 4 cycles, as many as in `PlaceSprite`. Then both place a sprite in the same way. |
| 88 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 89 | `.endmacro` | The end of the macro. |
| 101 | `PlaceSprite:` | The function `PlaceSprite` begins here. Sets the rough column and fine move of one object. |
| 102 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 103 | `bit KERNEL_LINE` | Reads `KERNEL_LINE`, but does nothing with it. `KERNEL_LINE`: Keeps the line of the maze. It is done at cycle 3 of the scanline. The loop below needs 3 cycles more in front of it. So this line reads something that nobody needs. |
| 104 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. It is done at cycle 5 of the scanline. |
| 105 | `PlaceSprite_Divide:` | `PlaceSprite_Divide` is a name for this place. The program jumps here from line 107. |
| 106 | `sbc #15` | Subtracts the number `15` from A. The carry becomes 0 if the result is below 0. This line and the next one take 5 cycles together. In this time the beam moves 15 pixels. So each round takes 15 away and lets the beam run 15 pixels. |
| 107 | `bcs PlaceSprite_Divide` | If the carry is 1, the program jumps to `PlaceSprite_Divide`. That is line 105. If not, it goes on below. The loop ends as soon as A falls below 0. |
| 108 | `.assert >PlaceSprite_Divide = >*, lderror, "crosses a page"` | Stops the build if the loop lies on the edge of a page of the memory. There, each jump would take 1 cycle more, and all sprites would stand at the wrong place. |
| 109 | `eor #7` | Switches those bits of A that are 1 in the number `7`: 0 becomes 1, and 1 becomes 0. What is left in A says how many pixels are missing. This line and the next four turn it into the number that the TIA wants. |
| 110 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 111 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 112 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 113 | `asl a` | Moves all bits of A one place to the left, so A doubles. The TIA wants the fine move in the left four bits. So the bits must move four places, one with each such line. |
| 114 | `sta RESP0,x` | Stores A in `RESP0,x`. A keeps its number. `RESP0` belongs to the TIA: the object gets the place where the beam is at this moment. With X, the same line works for all five objects. |
| 115 | `sta HMP0,x` | Stores A in `HMP0,x`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 116 | `rts` | Goes back to the place that has called this function. |
| 124 | `_KernelPlace:` | The function `KernelPlace` begins here. Moves the text into place. |
| 125 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. Old fine moves would be done again with the next `HMOVE`. |
| 126 | `jmp _BannerPlace` | The program jumps to `BannerPlace`, always. It is in another file. `BannerPlace`: Places the two sprites that make the text. Its `rts` goes back for this function, too. |
| 140 | `_KernelDraw:` | The function `KernelDraw` begins here. Draws the text and the whole maze. |
| 141 | `lda #0` | Loads the number `0` into A. |
| 142 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 143 | `jsr _BannerDraw` | Calls `BannerDraw`. After that, the program goes on in the next line. `BannerDraw`: Draws the text, 8 scanlines high. |
| 144 | `sta HMCLR` | Stores A in `HMCLR`. A keeps its number. `HMCLR` belongs to the TIA: all fine moves become 0. Old fine moves would be done again with the next `HMOVE`. |
| 145 | `lda #COLOR_RUNNER` | Loads the number `COLOR_RUNNER` into A. `COLOR_RUNNER`: Color of the runner. |
| 146 | `sta COLUP0` | Stores A in `COLUP0`. A keeps its number. `COLUP0` belongs to the TIA: it is the color of the first sprite and its shot. |
| 147 | `lda _g_runner_side` | Loads `g_runner_side` into A. `g_runner_side`: 0, or 8 to mirror the runner. |
| 148 | `sta REFP0` | Stores A in `REFP0`. A keeps its number. `REFP0` belongs to the TIA: it mirrors the first sprite (8) or not (0). |
| 149 | `lda _g_runner_x` | Loads `g_runner_x` into A. `g_runner_x`: Left edge of the runner. |
| 150 | `PlaceFast RESP0` | Puts all lines of the macro `PlaceFast` here, as if they stood in this place. It gets `RESP0`. Places a sprite, always in one scanline. |
| 151 | `sta HMP0` | Stores A in `HMP0`. A keeps its number. `HMP0` belongs to the TIA: it holds the fine move of the object, from -8 to +7 pixels. It waits there until `HMOVE`. |
| 152 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 153 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 154 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 155 | `sta HMOVE` | Stores A in `HMOVE`. A keeps its number. `HMOVE` belongs to the TIA: all objects make their fine moves now. This only works at the very beginning of a scanline. |
| 156 | `ldy _g_maze_first` | Loads `g_maze_first` into Y. `g_maze_first`: First line of the maze in the tables. |
| 157 | `ldx #0` | Loads the number `0` into X. |
| 158 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 159 | `KernelDraw_Row:` | `KernelDraw_Row` is a name for this place. The program jumps here from line 187. |
| 160 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 161 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. It is done at cycle 3 of the scanline. In short: show the runner. |
| 162 | `lda _g_maze_pf0,y` | Loads entry number Y of the table `g_maze_pf0` into A. `g_maze_pf0`: Walls of the maze. |
| 163 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. It is done at cycle 10 of the scanline, and it must be done before cycle 22. |
| 164 | `lda _g_maze_pf1,y` | Loads entry number Y of the table `g_maze_pf1` into A. `g_maze_pf1`: Walls of the maze. |
| 165 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. It is done at cycle 17 of the scanline, and it must be done before cycle 28. |
| 166 | `lda _g_maze_pf2,y` | Loads entry number Y of the table `g_maze_pf2` into A. `g_maze_pf2`: Walls of the maze. |
| 167 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. It is done at cycle 24 of the scanline, and it must be done before cycle 38. |
| 168 | `inx` | Adds 1 to X. |
| 169 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 170 | `and #7` | Keeps only those bits of A that are 1 in the number `7`. All others become 0. In short: test for a new line, every 8 rows. |
| 171 | `bne KernelDraw_Same_Line` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Same_Line`. That is line 173. If not, it goes on below. |
| 172 | `iny` | Adds 1 to Y. |
| 173 | `KernelDraw_Same_Line:` | `KernelDraw_Same_Line` is a name for this place. The program jumps here from line 171. |
| 174 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 175 | `sty KERNEL_LINE` | Stores Y in `KERNEL_LINE`. Y keeps its number. `KERNEL_LINE`: Keeps the line of the maze. |
| 176 | `txa` | Copies X to A, because only A can calculate. X keeps its number. |
| 177 | `sec` | Sets the carry to 1. `sbc` needs this, or its result would be 1 too small. |
| 178 | `sbc _g_runner_y` | Subtracts `g_runner_y` from A. The carry becomes 0 if the result is below 0. `g_runner_y`: Top row of the runner. |
| 179 | `cmp #SPRITE_ROWS` | Compares A with the number `SPRITE_ROWS`. A does not change. The carry becomes 1 if A is at least as big. `SPRITE_ROWS`: Rows of a sprite. |
| 180 | `bcs KernelDraw_No_Runner` | If the carry is 1, the program jumps to `KernelDraw_No_Runner`. That is line 189. If not, it goes on below. |
| 181 | `adc _g_runner_art` | Adds `g_runner_art` to A, and 1 more if the carry is 1. If the result is too big for one byte, the carry becomes 1. `g_runner_art`: First picture line of the runner. In short: the carry is 0 here. |
| 182 | `tay` | Copies A to Y, because Y can count through a table and A cannot. |
| 183 | `lda _g_art,y` | Loads entry number Y of the table `g_art` into A. `g_art`: All pictures, eight lines each. |
| 184 | `KernelDraw_Keep_Runner:` | `KernelDraw_Keep_Runner` is a name for this place. The program jumps here from line 191. |
| 185 | `ldy KERNEL_LINE` | Loads `KERNEL_LINE` into Y. `KERNEL_LINE`: Keeps the line of the maze. |
| 186 | `cpx #KERNEL_ROWS` | Compares X with the number `KERNEL_ROWS`. X does not change. The chip remembers whether both are the same. `KERNEL_ROWS`: Rows on the screen, as in kernel.h. |
| 187 | `bne KernelDraw_Row` | If the last result was not 0, or the last two numbers were different, the program jumps to `KernelDraw_Row`. That is line 159. If not, it goes on below. It is done at cycle 60 of the scanline. |
| 188 | `beq KernelDraw_Done` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Done`. That is line 192. If not, it goes on below. |
| 189 | `KernelDraw_No_Runner:` | `KernelDraw_No_Runner` is a name for this place. The program jumps here from line 180. |
| 190 | `lda #0` | Loads the number `0` into A. |
| 191 | `beq KernelDraw_Keep_Runner` | If the last result was 0, or the last two numbers were the same, the program jumps to `KernelDraw_Keep_Runner`. That is line 184. If not, it goes on below. |
| 192 | `KernelDraw_Done:` | `KernelDraw_Done` is a name for this place. The program jumps here from line 188. |
| 193 | `sta WSYNC` | Stores A in `WSYNC`. A keeps its number. `WSYNC` belongs to the TIA: the program sleeps until the beam begins the next scanline. Only the writing counts, not the number. |
| 194 | `lda #0` | Loads the number `0` into A. |
| 195 | `sta PF0` | Stores A in `PF0`. A keeps its number. `PF0` belongs to the TIA: it holds the walls in columns 0 to 3. |
| 196 | `sta PF1` | Stores A in `PF1`. A keeps its number. `PF1` belongs to the TIA: it holds the walls in columns 4 to 11. |
| 197 | `sta PF2` | Stores A in `PF2`. A keeps its number. `PF2` belongs to the TIA: it holds the walls in columns 12 to 19. |
| 198 | `lda #BLANK_ON` | Loads the number `BLANK_ON` into A. `BLANK_ON`: Value that blanks the screen. |
| 199 | `sta VBLANK` | Stores A in `VBLANK`. A keeps its number. `VBLANK` belongs to the TIA: it makes the screen dark (2) or bright (0). |
| 200 | `lda #0` | Loads the number `0` into A. |
| 201 | `sta GRP0` | Stores A in `GRP0`. A keeps its number. `GRP0` belongs to the TIA: it holds the picture of the first sprite, 8 dots for this line. |
| 202 | `sta REFP0` | Stores A in `REFP0`. A keeps its number. `REFP0` belongs to the TIA: it mirrors the first sprite (8) or not (0). In short: or the text would be mirrored. |
| 203 | `rts` | Goes back to the place that has called this function. |

#### File: [`maze_data.c`](0x0025_walls-stop/maze_data.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "maze.h"

/*
 * The left half of the maze. The right half is its mirror image.
 * # is a wall and . is open. Each sign is two playfield bits wide.
 *
 * ##########
 * #.........
 * #.#.#.#.##
 * #.....#...
 * #.#.#.#.##
 * ....#.....
 * #.#.#.#.##
 * #.........
 * #.#.#.#.##
 * #.....#...
 * ##########
 */

/** Walls in columns 0 and 1 of each line. */
const unsigned char g_maze_pf0[] = {
    0xF0, 0x30, 0x30, 0x30, 0x30, 0x00,
    0x30, 0x30, 0x30, 0x30, 0xF0};
/** Walls in columns 2 to 5 of each line. */
const unsigned char g_maze_pf1[] = {
    0xFF, 0x00, 0xCC, 0x00, 0xCC, 0x0C,
    0xCC, 0x00, 0xCC, 0x00, 0xFF};
/** Walls in columns 6 to 9 of each line. */
const unsigned char g_maze_pf2[] = {
    0xFF, 0x00, 0xF3, 0x03, 0xF3, 0x00,
    0xF3, 0x00, 0xF3, 0x03, 0xFF};
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "maze.h"` | Brings in `maze.h`, as if its text stood here. Now this file knows the names in it. |
| 27 | `const unsigned char g_maze_pf0[] = {` | The table `g_maze_pf0`: Walls in columns 0 and 1 of each line. It never changes, so it lies in the ROM. |
| 28 | `0xF0, 0x30, 0x30, 0x30, 0x30, 0x00,` | This line has rows 0 to 5 of the picture. As a picture: `####....`, `..##....`, `..##....`, `..##....`, `..##....`, `........`. |
| 29 | `0x30, 0x30, 0x30, 0x30, 0xF0};` | This line has rows 6 to 10 of the picture. As a picture: `..##....`, `..##....`, `..##....`, `..##....`, `####....`. |
| 31 | `const unsigned char g_maze_pf1[] = {` | The table `g_maze_pf1`: Walls in columns 2 to 5 of each line. It never changes, so it lies in the ROM. |
| 32 | `0xFF, 0x00, 0xCC, 0x00, 0xCC, 0x0C,` | This line has rows 0 to 5 of the picture. As a picture: `########`, `........`, `##..##..`, `........`, `##..##..`, `....##..`. |
| 33 | `0xCC, 0x00, 0xCC, 0x00, 0xFF};` | This line has rows 6 to 10 of the picture. As a picture: `##..##..`, `........`, `##..##..`, `........`, `########`. |
| 35 | `const unsigned char g_maze_pf2[] = {` | The table `g_maze_pf2`: Walls in columns 6 to 9 of each line. It never changes, so it lies in the ROM. |
| 36 | `0xFF, 0x00, 0xF3, 0x03, 0xF3, 0x00,` | This line has rows 0 to 5 of the picture. As a picture: `########`, `........`, `####..##`, `......##`, `####..##`, `........`. |
| 37 | `0xF3, 0x00, 0xF3, 0x03, 0xFF};` | This line has rows 6 to 10 of the picture. As a picture: `####..##`, `........`, `####..##`, `......##`, `########`. |

#### File: [`random.c`](0x0025_walls-stop/random.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "random.h"

/** Bits that flip when a 1 falls out. They reach all numbers. */
#define FLIP_BITS 0xB8

/** Counts all frames. */
unsigned char g_time;
/** The last random number. */
static unsigned char g_random;

unsigned char Random(void) {
    /* A 0 would stay 0 forever. */
    if (!g_random)
        g_random = g_time | 1;
    if (g_random & 1)
        g_random = (g_random >> 1) ^ FLIP_BITS;
    else
        g_random >>= 1;
    return g_random;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#define FLIP_BITS 0xB8` | From now on, `FLIP_BITS` means `0xB8`. Bits that flip when a 1 falls out. It needs no memory. |
| 13 | `unsigned char g_time;` | The variable `g_time`: Counts all frames. It lies in the RAM. |
| 15 | `static unsigned char g_random;` | The variable `g_random`: The last random number. It lies in the RAM. Only this file can use it. |
| 17 | `unsigned char Random(void) {` | The function `Random` begins here. Makes the next random number. It gives back: A number from 1 to 255. |
| 19 | `if (!g_random)` | Is `!g_random` true? Then the next part runs. `g_random`: The last random number. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. The comment above it says why: A 0 would stay 0 forever. |
| 20 | `g_random = g_time \| 1;` | Puts `g_time \| 1` into `g_random`. `g_random`: The last random number. `g_time`: Counts all frames. `\|` puts the bits of both sides together. |
| 21 | `if (g_random & 1)` | Is `g_random & 1` true? Then the next part runs. `g_random`: The last random number. `&` keeps only the bits that are 1 on both sides. |
| 22 | `g_random = (g_random >> 1) ^ FLIP_BITS;` | Puts `(g_random >> 1) ^ FLIP_BITS` into `g_random`. `g_random`: The last random number. `FLIP_BITS` is `0xB8`: Bits that flip when a 1 falls out. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 23 | `else` | If not, the next part runs. |
| 24 | `g_random >>= 1;` | Moves all bits of `g_random` to the right, `1` places. `g_random`: The last random number. `>=` means: bigger, or the same. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 25 | `return g_random;` | Leaves the function and gives back `g_random`. `g_random`: The last random number. |
| 26 | `}` | The end of the function `Random`. |

#### File: [`random.h`](0x0025_walls-stop/random.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef RANDOM_H
#define RANDOM_H

/** Counts all frames. */
extern unsigned char g_time;

/**
 * @brief Makes the next random number.
 * @return A number from 1 to 255.
 */
unsigned char Random(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef RANDOM_H` | Reads the rest of the file only if `RANDOM_H` is not known yet. So nothing is read twice. |
| 8 | `#define RANDOM_H` | Remembers that this file was read. From now on, `RANDOM_H` is known. |
| 11 | `extern unsigned char g_time;` | The variable `g_time`: Counts all frames. It is made in another file. This line only says that it exists. |
| 17 | `unsigned char Random(void);` | Says that there is a function `Random`. Its code is in another file. Makes the next random number. It gives back: A number from 1 to 255. |
| 19 | `#endif` | The end of `#ifndef`. |

#### File: [`runner.h`](0x0025_walls-stop/runner.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef RUNNER_H
#define RUNNER_H

/** Where the runner goes, such as GO_UP. */
extern unsigned char g_runner_way;

/**
 * @brief Puts the runner at the start.
 */
void RunnerInit(void);

/**
 * @brief Reads the joystick, and remembers where the player wants
 *        to go.
 */
void RunnerReadStick(void);

/**
 * @brief Runs one step.
 */
void RunnerUpdate(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef RUNNER_H` | Reads the rest of the file only if `RUNNER_H` is not known yet. So nothing is read twice. |
| 8 | `#define RUNNER_H` | Remembers that this file was read. From now on, `RUNNER_H` is known. |
| 11 | `extern unsigned char g_runner_way;` | The variable `g_runner_way`: Where the runner goes, such as GO_UP. It is made in another file. This line only says that it exists. |
| 16 | `void RunnerInit(void);` | Says that there is a function `RunnerInit`. Its code is in another file. Puts the runner at the start. |
| 22 | `void RunnerReadStick(void);` | Says that there is a function `RunnerReadStick`. Its code is in another file. Reads the joystick, and remembers where the player wants to go. |
| 27 | `void RunnerUpdate(void);` | Says that there is a function `RunnerUpdate`. Its code is in another file. Runs one step. |
| 29 | `#endif` | The end of `#ifndef`. |

#### File: [`score.c`](0x0025_walls-stop/score.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "decimal.h"
#include "score.h"

/** Two digits that cannot grow. */
#define DIGITS_FULL 0x99

/** Last two digits of the score, and first two digits. */
unsigned char g_score[2];
/** The best score since the console was switched on. */
unsigned char g_best[2];
/** Lives that are left. */
unsigned char g_lives;
/** Number of the level, two digits. */
unsigned char g_level;

void ScoreInit(void) {
    g_score[0] = 0;
    g_score[1] = 0;
    g_level = 0;
    g_lives = LIVES_START;
}

/**
 * @brief Adds 1 to the first two digits of the score.
 */
static void AddHundred(void) {
    if (g_score[1] == DIGITS_FULL) {
        g_score[0] = DIGITS_FULL;
        return;
    }
    g_decimal = g_score[1];
    g_score[1] = DecimalAdd(1);
}

void __fastcall__ ScoreAdd(unsigned char points) {
    g_decimal = g_score[0];
    points = DecimalAdd(points);
    if (points < g_score[0]) {
        g_score[0] = points;
        AddHundred();
        return;
    }
    g_score[0] = points;
}

void ScoreKeep(void) {
    if (g_score[1] < g_best[1])
        return;
    if (g_score[1] == g_best[1] && g_score[0] < g_best[0])
        return;
    g_best[0] = g_score[0];
    g_best[1] = g_score[1];
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "decimal.h"` | Brings in `decimal.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#define DIGITS_FULL 0x99` | From now on, `DIGITS_FULL` means `0x99`. Two digits that cannot grow. It needs no memory. |
| 14 | `unsigned char g_score[2];` | The table `g_score`: Last two digits of the score, and first two digits. It lies in the RAM. |
| 16 | `unsigned char g_best[2];` | The table `g_best`: The best score since the console was switched on. It lies in the RAM. |
| 18 | `unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It lies in the RAM. |
| 20 | `unsigned char g_level;` | The variable `g_level`: Number of the level, two digits. It lies in the RAM. |
| 22 | `void ScoreInit(void) {` | The function `ScoreInit` begins here. Sets the score to 0 and fills up the lives. |
| 23 | `g_score[0] = 0;` | Puts `0` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 24 | `g_score[1] = 0;` | Puts `0` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. |
| 25 | `g_level = 0;` | Puts `0` into `g_level`. `g_level`: Number of the level, two digits. |
| 26 | `g_lives = LIVES_START;` | Puts `LIVES_START` into `g_lives`. `g_lives`: Lives that are left. `LIVES_START` is `3`: Lives at the start of a game. |
| 27 | `}` | The end of the function `ScoreInit`. |
| 32 | `static void AddHundred(void) {` | The function `AddHundred` begins here. Adds 1 to the first two digits of the score. |
| 33 | `if (g_score[1] == DIGITS_FULL) {` | Is `g_score[1] == DIGITS_FULL` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. `==` asks if both sides are the same. |
| 34 | `g_score[0] = DIGITS_FULL;` | Puts `DIGITS_FULL` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. `DIGITS_FULL` is `0x99`: Two digits that cannot grow. |
| 35 | `return;` | Leaves the function now. |
| 36 | `}` | The end of this part. |
| 37 | `g_decimal = g_score[1];` | Puts `g_score[1]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 38 | `g_score[1] = DecimalAdd(1);` | Puts `DecimalAdd(1)` into `g_score[1]`. `g_score`: Last two digits of the score, and first two digits. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 39 | `}` | The end of the function `AddHundred`. |
| 41 | `void __fastcall__ ScoreAdd(unsigned char points) {` | The function `ScoreAdd` begins here. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 42 | `g_decimal = g_score[0];` | Puts `g_score[0]` into `g_decimal`. `g_decimal`: The first number of the sum. `g_score`: Last two digits of the score, and first two digits. |
| 43 | `points = DecimalAdd(points);` | Puts `DecimalAdd(points)` into `points`. `DecimalAdd`: Adds a number of two digits to g_decimal. |
| 44 | `if (points < g_score[0]) {` | Is `points < g_score[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. |
| 45 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 46 | `AddHundred();` | Calls the function `AddHundred`: Adds 1 to the first two digits of the score. After that, the program goes on here. |
| 47 | `return;` | Leaves the function now. |
| 48 | `}` | The end of this part. |
| 49 | `g_score[0] = points;` | Puts `points` into `g_score[0]`. `g_score`: Last two digits of the score, and first two digits. |
| 50 | `}` | The end of the function `ScoreAdd`. |
| 52 | `void ScoreKeep(void) {` | The function `ScoreKeep` begins here. Keeps the score if it is the best one. |
| 53 | `if (g_score[1] < g_best[1])` | Is `g_score[1] < g_best[1]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `g_best`: The best score since the console was switched on. |
| 54 | `return;` | Leaves the function now. |
| 55 | `if (g_score[1] == g_best[1] && g_score[0] < g_best[0])` | Is `g_score[1] == g_best[1] && g_score[0] < g_best[0]` true? Then the next part runs. `g_score`: Last two digits of the score, and first two digits. `g_best`: The best score since the console was switched on. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 56 | `return;` | Leaves the function now. |
| 57 | `g_best[0] = g_score[0];` | Puts `g_score[0]` into `g_best[0]`. `g_best`: The best score since the console was switched on. `g_score`: Last two digits of the score, and first two digits. |
| 58 | `g_best[1] = g_score[1];` | Puts `g_score[1]` into `g_best[1]`. `g_best`: The best score since the console was switched on. `g_score`: Last two digits of the score, and first two digits. |
| 59 | `}` | The end of the function `ScoreKeep`. |

#### File: [`score.h`](0x0025_walls-stop/score.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SCORE_H
#define SCORE_H

/** Lives at the start of a game. */
#define LIVES_START 3

/** Last two digits of the score, and first two digits. */
extern unsigned char g_score[];
/** The best score since the console was switched on. */
extern unsigned char g_best[];
/** Lives that are left. */
extern unsigned char g_lives;
/** Number of the level, two digits. */
extern unsigned char g_level;

/**
 * @brief Sets the score to 0 and fills up the lives.
 */
void ScoreInit(void);

/**
 * @brief Adds points.
 * @param points Two digits, such as 0x25 for 25.
 */
void __fastcall__ ScoreAdd(unsigned char points);

/**
 * @brief Keeps the score if it is the best one.
 */
void ScoreKeep(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SCORE_H` | Reads the rest of the file only if `SCORE_H` is not known yet. So nothing is read twice. |
| 8 | `#define SCORE_H` | Remembers that this file was read. From now on, `SCORE_H` is known. |
| 11 | `#define LIVES_START 3` | From now on, `LIVES_START` means `3`. Lives at the start of a game. It needs no memory. |
| 14 | `extern unsigned char g_score[];` | The table `g_score`: Last two digits of the score, and first two digits. It is made in another file. This line only says that it exists. |
| 16 | `extern unsigned char g_best[];` | The table `g_best`: The best score since the console was switched on. It is made in another file. This line only says that it exists. |
| 18 | `extern unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It is made in another file. This line only says that it exists. |
| 20 | `extern unsigned char g_level;` | The variable `g_level`: Number of the level, two digits. It is made in another file. This line only says that it exists. |
| 25 | `void ScoreInit(void);` | Says that there is a function `ScoreInit`. Its code is in another file. Sets the score to 0 and fills up the lives. |
| 31 | `void __fastcall__ ScoreAdd(unsigned char points);` | Says that there is a function `ScoreAdd`. Its code is in another file. Adds points. It gets the number `points`: Two digits, such as 0x25 for 25. |
| 36 | `void ScoreKeep(void);` | Says that there is a function `ScoreKeep`. Its code is in another file. Keeps the score if it is the best one. |
| 38 | `#endif` | The end of `#ifndef`. |

#### File: [`screen.c`](0x0025_walls-stop/screen.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "screen.h"
#include "banner.h"
#include "frame.h"
#include "random.h"
#include "score.h"
#include "sound.h"
#include "text.h"
#include <atari2600.h>

/** Button bit, 0 while pressed. */
#define BUTTON_UP 0x80
/** Frames in which the button does nothing. */
#define DEAF_TIME 60
/** Bit of the time that makes a word blink. */
#define BLINK 0x20
/** Scanlines above the text and between its lines. */
#define SPACE_LINES 14
/** Color of the first word. */
#define COLOR_FIRST 0x1E
/** Color of the second word. */
#define COLOR_SECOND 0x46
/** Color of all other text. */
#define COLOR_TEXT 0x0E

/** Number of the screen. */
static unsigned char g_screen;
/** Frames until the button works. */
unsigned char g_ready;

/** First word of each screen. */
static const unsigned char g_firsts[] = {TEXT_VAULT, TEXT_GAME};
/** Second word of each screen. */
static const unsigned char g_seconds[] = {TEXT_CHASE, TEXT_OVER};
/** Song of each screen. */
static const unsigned char g_songs[] = {SONG_TITLE, SONG_OVER};

/**
 * @brief Waits for some empty scanlines.
 */
static void Space(void) {
    unsigned char lines = SPACE_LINES;
    while (--lines)
        TIA.wsync = 0;
}

/**
 * @brief Colors the text.
 * @param color The color.
 */
static void __fastcall__ Color(unsigned char color) {
    TIA.colup0 = color;
    TIA.colup1 = color;
}

/**
 * @brief Draws the two words of the screen.
 */
static void DrawWords(void) {
    Color(COLOR_FIRST);
    TextWord(g_firsts[g_screen]);
    Space();
    BannerDrawTall();
    Color(COLOR_SECOND);
    TextWord(g_seconds[g_screen]);
    Space();
    BannerDrawTall();
}

/**
 * @brief Draws the score. The title shows the best one.
 */
static void DrawScore(void) {
    const unsigned char* score = g_screen ? g_score : g_best;
    Color(COLOR_TEXT);
    TextWord(TEXT_EMPTY);
    g_text_place = 2;
    TextDigits(score[1]);
    TextDigits(score[0]);
    Space();
    BannerDraw();
}

/**
 * @brief Draws the word FIRE, which blinks when the button works.
 */
static void DrawFire(void) {
    if (!g_ready && (g_time & BLINK))
        TextWord(TEXT_FIRE);
    else
        TextWord(TEXT_EMPTY);
    Space();
    BannerDraw();
}

/**
 * @brief Draws all lines of the picture.
 */
static void DrawPicture(void) {
    FrameBeginPicture();
    Space();
    DrawWords();
    DrawScore();
    DrawFire();
    FrameEndPicture();
}

/**
 * @brief Runs one frame of the screen.
 */
static void Draw(void) {
    FrameWaitEnd();
    FrameBegin();
    SoundUpdate();
    BannerPlace();
    FrameWaitVisible();
    DrawPicture();
    FrameBeginOverscan();
    ++g_time;
}

/**
 * @brief Checks if the player starts.
 * @return 1 if the button works and is pressed, else 0.
 */
static unsigned char IsStarted(void) {
    if (g_ready) {
        --g_ready;
        return 0;
    }
    return !(TIA.inpt4 & BUTTON_UP);
}

void __fastcall__ ScreenShow(unsigned char screen) {
    g_screen = screen;
    g_ready = DEAF_TIME;
    SoundSong(g_songs[screen]);
    do {
        Draw();
    } while (!IsStarted());
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "screen.h"` | Brings in `screen.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "banner.h"` | Brings in `banner.h`, as if its text stood here. Now this file knows the names in it. |
| 9 | `#include "frame.h"` | Brings in `frame.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `#include "random.h"` | Brings in `random.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `#include "score.h"` | Brings in `score.h`, as if its text stood here. Now this file knows the names in it. |
| 12 | `#include "sound.h"` | Brings in `sound.h`, as if its text stood here. Now this file knows the names in it. |
| 13 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 14 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 17 | `#define BUTTON_UP 0x80` | From now on, `BUTTON_UP` means `0x80`. Button bit, 0 while pressed. It needs no memory. |
| 19 | `#define DEAF_TIME 60` | From now on, `DEAF_TIME` means `60`. Frames in which the button does nothing. It needs no memory. |
| 21 | `#define BLINK 0x20` | From now on, `BLINK` means `0x20`. Bit of the time that makes a word blink. It needs no memory. |
| 23 | `#define SPACE_LINES 14` | From now on, `SPACE_LINES` means `14`. Scanlines above the text and between its lines. It needs no memory. |
| 25 | `#define COLOR_FIRST 0x1E` | From now on, `COLOR_FIRST` means `0x1E`. Color of the first word. It needs no memory. |
| 27 | `#define COLOR_SECOND 0x46` | From now on, `COLOR_SECOND` means `0x46`. Color of the second word. It needs no memory. |
| 29 | `#define COLOR_TEXT 0x0E` | From now on, `COLOR_TEXT` means `0x0E`. Color of all other text. It needs no memory. |
| 32 | `static unsigned char g_screen;` | The variable `g_screen`: Number of the screen. It lies in the RAM. Only this file can use it. |
| 34 | `unsigned char g_ready;` | The variable `g_ready`: Frames until the button works. It lies in the RAM. |
| 37 | `static const unsigned char g_firsts[] = {TEXT_VAULT, TEXT_GAME};` | The table `g_firsts`: First word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_VAULT` (6), the end of a game: `TEXT_GAME` (24). |
| 39 | `static const unsigned char g_seconds[] = {TEXT_CHASE, TEXT_OVER};` | The table `g_seconds`: Second word of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `TEXT_CHASE` (12), the end of a game: `TEXT_OVER` (30). |
| 41 | `static const unsigned char g_songs[] = {SONG_TITLE, SONG_OVER};` | The table `g_songs`: Song of each screen. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for the title: `SONG_TITLE` (0), the end of a game: `SONG_OVER` (17). |
| 46 | `static void Space(void) {` | The function `Space` begins here. Waits for some empty scanlines. |
| 47 | `unsigned char lines = SPACE_LINES;` | Makes a small variable `lines` for this function only, and puts `SPACE_LINES` into it. `SPACE_LINES` is `14`: Scanlines above the text and between its lines. |
| 48 | `while (--lines)` | Repeats the next part while `--lines` is true, so not 0. |
| 49 | `TIA.wsync = 0;` | Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. |
| 50 | `}` | The end of the function `Space`. |
| 56 | `static void __fastcall__ Color(unsigned char color) {` | The function `Color` begins here. Colors the text. It gets the number `color`: The color. |
| 57 | `TIA.colup0 = color;` | Puts `color` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. |
| 58 | `TIA.colup1 = color;` | Puts `color` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. |
| 59 | `}` | The end of the function `Color`. |
| 64 | `static void DrawWords(void) {` | The function `DrawWords` begins here. Draws the two words of the screen. |
| 65 | `Color(COLOR_FIRST);` | Calls the function `Color`: Colors the text. It gets `COLOR_FIRST`. After that, the program goes on here. `COLOR_FIRST` is `0x1E`: Color of the first word. |
| 66 | `TextWord(g_firsts[g_screen]);` | Calls the function `TextWord`: Puts a word into the banner. It gets `g_firsts[g_screen]`. After that, the program goes on here. `g_firsts`: First word of each screen. `g_screen`: Number of the screen. |
| 67 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 68 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 69 | `Color(COLOR_SECOND);` | Calls the function `Color`: Colors the text. It gets `COLOR_SECOND`. After that, the program goes on here. `COLOR_SECOND` is `0x46`: Color of the second word. |
| 70 | `TextWord(g_seconds[g_screen]);` | Calls the function `TextWord`: Puts a word into the banner. It gets `g_seconds[g_screen]`. After that, the program goes on here. `g_seconds`: Second word of each screen. `g_screen`: Number of the screen. |
| 71 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 72 | `BannerDrawTall();` | Calls the function `BannerDrawTall`: Draws the text, 16 scanlines high. After that, the program goes on here. |
| 73 | `}` | The end of the function `DrawWords`. |
| 78 | `static void DrawScore(void) {` | The function `DrawScore` begins here. Draws the score. |
| 79 | `const unsigned char* score = g_screen ? g_score : g_best;` | Makes a pointer `score` for this function only. It holds the address of a table: `g_screen ? g_score : g_best`. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 80 | `Color(COLOR_TEXT);` | Calls the function `Color`: Colors the text. It gets `COLOR_TEXT`. After that, the program goes on here. `COLOR_TEXT` is `0x0E`: Color of all other text. |
| 81 | `TextWord(TEXT_EMPTY);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text. |
| 82 | `g_text_place = 2;` | Puts `2` into `g_text_place`. `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. |
| 83 | `TextDigits(score[1]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `score[1]`. After that, the program goes on here. |
| 84 | `TextDigits(score[0]);` | Calls the function `TextDigits`: Puts two digits into the banner. It gets `score[0]`. After that, the program goes on here. |
| 85 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 86 | `BannerDraw();` | Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here. |
| 87 | `}` | The end of the function `DrawScore`. |
| 92 | `static void DrawFire(void) {` | The function `DrawFire` begins here. Draws the word FIRE, which blinks when the button works. |
| 93 | `if (!g_ready && (g_time & BLINK))` | Is `!g_ready && (g_time & BLINK)` true? Then the next part runs. `g_ready`: Frames until the button works. `g_time`: Counts all frames. `BLINK` is `0x20`: Bit of the time that makes a word blink. `&&` means “and”: both sides must be true. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 94 | `TextWord(TEXT_FIRE);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_FIRE`. After that, the program goes on here. `TEXT_FIRE` is `18`: The word FIRE. |
| 95 | `else` | If not, the next part runs. |
| 96 | `TextWord(TEXT_EMPTY);` | Calls the function `TextWord`: Puts a word into the banner. It gets `TEXT_EMPTY`. After that, the program goes on here. `TEXT_EMPTY` is `0`: An empty text. |
| 97 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 98 | `BannerDraw();` | Calls the function `BannerDraw`: Draws the text, 8 scanlines high. After that, the program goes on here. |
| 99 | `}` | The end of the function `DrawFire`. |
| 104 | `static void DrawPicture(void) {` | The function `DrawPicture` begins here. Draws all lines of the picture. |
| 105 | `FrameBeginPicture();` | Calls the function `FrameBeginPicture`: Starts the time of the picture. After that, the program goes on here. |
| 106 | `Space();` | Calls the function `Space`: Waits for some empty scanlines. After that, the program goes on here. |
| 107 | `DrawWords();` | Calls the function `DrawWords`: Draws the two words of the screen. After that, the program goes on here. |
| 108 | `DrawScore();` | Calls the function `DrawScore`: Draws the score. After that, the program goes on here. |
| 109 | `DrawFire();` | Calls the function `DrawFire`: Draws the word FIRE, which blinks when the button works. After that, the program goes on here. |
| 110 | `FrameEndPicture();` | Calls the function `FrameEndPicture`: Waits for the end of the picture, and blanks the screen. After that, the program goes on here. |
| 111 | `}` | The end of the function `DrawPicture`. |
| 116 | `static void Draw(void) {` | The function `Draw` begins here. Runs one frame of the screen. |
| 117 | `FrameWaitEnd();` | Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here. |
| 118 | `FrameBegin();` | Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here. |
| 119 | `SoundUpdate();` | Calls the function `SoundUpdate`: Plays one frame of all sounds. After that, the program goes on here. |
| 120 | `BannerPlace();` | Calls the function `BannerPlace`: Places the two sprites that make the text. After that, the program goes on here. |
| 121 | `FrameWaitVisible();` | Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here. |
| 122 | `DrawPicture();` | Calls the function `DrawPicture`: Draws all lines of the picture. After that, the program goes on here. |
| 123 | `FrameBeginOverscan();` | Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here. |
| 124 | `++g_time;` | Adds 1 to `g_time`. `g_time`: Counts all frames. |
| 125 | `}` | The end of the function `Draw`. |
| 131 | `static unsigned char IsStarted(void) {` | The function `IsStarted` begins here. Checks if the player starts. It gives back: 1 if the button works and is pressed, else 0. |
| 132 | `if (g_ready) {` | Is `g_ready` true? Then the next part runs. `g_ready`: Frames until the button works. |
| 133 | `--g_ready;` | Takes 1 away from `g_ready`. `g_ready`: Frames until the button works. |
| 134 | `return 0;` | Leaves the function and gives back `0`. |
| 135 | `}` | The end of this part. |
| 136 | `return !(TIA.inpt4 & BUTTON_UP);` | Leaves the function and gives back `!(TIA.inpt4 & BUTTON_UP)`. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. `&` keeps only the bits that are 1 on both sides. |
| 137 | `}` | The end of the function `IsStarted`. |
| 139 | `void __fastcall__ ScreenShow(unsigned char screen) {` | The function `ScreenShow` begins here. Shows a screen with text until the button is pressed. It gets the number `screen`: Number of the screen, such as SCREEN_TITLE. |
| 140 | `g_screen = screen;` | Puts `screen` into `g_screen`. `g_screen`: Number of the screen. |
| 141 | `g_ready = DEAF_TIME;` | Puts `DEAF_TIME` into `g_ready`. `g_ready`: Frames until the button works. `DEAF_TIME` is `60`: Frames in which the button does nothing. |
| 142 | `SoundSong(g_songs[screen]);` | Calls the function `SoundSong`: Starts a song. It gets `g_songs[screen]`. After that, the program goes on here. `g_songs`: Song of each screen. |
| 143 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 144 | `Draw();` | Calls the function `Draw`: Runs one frame of the screen. After that, the program goes on here. |
| 145 | `} while (!IsStarted());` | The end of the loop. While `!IsStarted()` is true, it goes back to `do`. `IsStarted`: Checks if the player starts. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 146 | `}` | The end of the function `ScreenShow`. |

#### File: [`screen.h`](0x0025_walls-stop/screen.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SCREEN_H
#define SCREEN_H

/** The title. */
#define SCREEN_TITLE 0
/** The end of a game. */
#define SCREEN_OVER 1

/** Frames until the game or the button works, or 0. */
extern unsigned char g_ready;

/**
 * @brief Shows a screen with text until the button is pressed.
 * @param screen Number of the screen, such as SCREEN_TITLE.
 */
void __fastcall__ ScreenShow(unsigned char screen);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef SCREEN_H` | Reads the rest of the file only if `SCREEN_H` is not known yet. So nothing is read twice. |
| 8 | `#define SCREEN_H` | Remembers that this file was read. From now on, `SCREEN_H` is known. |
| 11 | `#define SCREEN_TITLE 0` | From now on, `SCREEN_TITLE` means `0`. The title. It needs no memory. |
| 13 | `#define SCREEN_OVER 1` | From now on, `SCREEN_OVER` means `1`. The end of a game. It needs no memory. |
| 16 | `extern unsigned char g_ready;` | The variable `g_ready`: Frames until the game or the button works, or 0. It is made in another file. This line only says that it exists. |
| 22 | `void __fastcall__ ScreenShow(unsigned char screen);` | Says that there is a function `ScreenShow`. Its code is in another file. Shows a screen with text until the button is pressed. It gets the number `screen`: Number of the screen, such as SCREEN_TITLE. |
| 24 | `#endif` | The end of `#ifndef`. |

#### File: [`sound.c`](0x0025_walls-stop/sound.c)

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
/** Loudness of the songs. */
#define VOLUME_SONG 8
/** Frames in the shortest note. */
#define BEAT 7
/** A note without a tone. */
#define PAUSE 32
/** The end of a song. */
#define SONG_END 255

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
static const unsigned char g_types[] = {4, 4, 12, 8, 12, 4};
/** First pitch of each sound. */
static const unsigned char g_pitches[] = {10, 26, 6, 6, 20, 24};
/** Pitch change of each sound. 255 makes it rise. */
static const unsigned char g_slides[] = {255, 255, 1, 1, 255, 255};
/** Length of each sound in frames. */
static const unsigned char g_lengths[] = {8, 24, 20, 26, 18, 22};
/** Pitch of each note: first the title song, then the sad one. */
static const unsigned char g_notes[] = {
    29, 23, 19, 14, PAUSE, 19, 14, PAUSE, 26, 19, 17, 14, PAUSE,
    17, 19, 14, SONG_END, 14, 17, 19, 23, 26, 29, SONG_END};
/** Length of each note in beats. */
static const unsigned char g_beats[] = {
    2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2, 6, 0,
    2, 2, 2, 2, 2, 8, 0};

void SoundInit(void) {
    g_left = 0;
    g_note = SONG_OVER - 1;
    g_note_left = 0;
}

void __fastcall__ SoundPlay(unsigned char sound) {
    TIA.audc0 = g_types[sound];
    g_pitch = g_pitches[sound];
    g_slide = g_slides[sound];
    g_left = g_lengths[sound];
}

void __fastcall__ SoundSong(unsigned char song) {
    g_note = song;
    g_note_left = 0;
}

/**
 * @brief Starts one note of the song, or a pause.
 * @param pitch Pitch of the note, or PAUSE.
 */
static void __fastcall__ PlayNote(unsigned char pitch) {
    TIA.audc1 = TONE_PURE;
    TIA.audf1 = pitch;
    TIA.audv1 = pitch == PAUSE ? 0 : VOLUME_SONG;
    g_note_left = g_beats[g_note] * BEAT;
    ++g_note;
}

/**
 * @brief Goes on to the next note, until the song ends.
 */
static void NextNote(void) {
    TIA.audv1 = 0;
    if (g_notes[g_note] != SONG_END)
        PlayNote(g_notes[g_note]);
}

/**
 * @brief Plays one frame of the sound. Its volume is the time that
 *        is left, so it fades out.
 */
static void PlaySound(void) {
    TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;
    if (!g_left)
        return;
    --g_left;
    TIA.audf0 = g_pitch;
    g_pitch += g_slide;
}

void SoundUpdate(void) {
    if (g_note_left)
        --g_note_left;
    else
        NextNote();
    PlaySound();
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
| 15 | `#define VOLUME_SONG 8` | From now on, `VOLUME_SONG` means `8`. Loudness of the songs. It needs no memory. |
| 17 | `#define BEAT 7` | From now on, `BEAT` means `7`. Frames in the shortest note. It needs no memory. |
| 19 | `#define PAUSE 32` | From now on, `PAUSE` means `32`. A note without a tone. It needs no memory. |
| 21 | `#define SONG_END 255` | From now on, `SONG_END` means `255`. The end of a song. It needs no memory. |
| 24 | `static unsigned char g_left;` | The variable `g_left`: Frames until the sound ends. It lies in the RAM. Only this file can use it. |
| 26 | `static unsigned char g_pitch;` | The variable `g_pitch`: Pitch of the sound. It lies in the RAM. Only this file can use it. |
| 28 | `static unsigned char g_slide;` | The variable `g_slide`: Added to the pitch every frame. It lies in the RAM. Only this file can use it. |
| 30 | `static unsigned char g_note;` | The variable `g_note`: Next note of the song. It lies in the RAM. Only this file can use it. |
| 32 | `static unsigned char g_note_left;` | The variable `g_note_left`: Frames until the next note. It lies in the RAM. Only this file can use it. |
| 35 | `static const unsigned char g_types[] = {4, 4, 12, 8, 12, 4};` | The table `g_types`: Type of each sound: tone, buzz or noise. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `4`, the diamond: `4`, a guard has to go home: `12`, the runner is caught: `8`, one more life: `12`, a new level begins: `4`. |
| 37 | `static const unsigned char g_pitches[] = {10, 26, 6, 6, 20, 24};` | The table `g_pitches`: First pitch of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `10`, the diamond: `26`, a guard has to go home: `6`, the runner is caught: `6`, one more life: `20`, a new level begins: `24`. |
| 39 | `static const unsigned char g_slides[] = {255, 255, 1, 1, 255, 255};` | The table `g_slides`: Pitch change of each sound. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `255`, the diamond: `255`, a guard has to go home: `1`, the runner is caught: `1`, one more life: `255`, a new level begins: `255`. |
| 41 | `static const unsigned char g_lengths[] = {8, 24, 20, 26, 18, 22};` | The table `g_lengths`: Length of each sound in frames. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for a coin: `8`, the diamond: `24`, a guard has to go home: `20`, the runner is caught: `26`, one more life: `18`, a new level begins: `22`. |
| 43 | `static const unsigned char g_notes[] = {` | The table `g_notes`: Pitch of each note: first the title song, then the sad one. It never changes, so it lies in the ROM. Only this file can use it. |
| 44 | `29, 23, 19, 14, PAUSE, 19, 14, PAUSE, 26, 19, 17, 14, PAUSE,` | The numbers in this line are for note 1: `29`, note 2: `23`, note 3: `19`, note 4: `14`, note 5: `PAUSE` (32), note 6: `19`, note 7: `14`, note 8: `PAUSE` (32), note 9: `26`, note 10: `19`, note 11: `17`, note 12: `14`, note 13: `PAUSE` (32). |
| 45 | `17, 19, 14, SONG_END, 14, 17, 19, 23, 26, 29, SONG_END};` | The numbers in this line are for note 14: `17`, note 15: `19`, note 16: `14`, note 17: `SONG_END` (255), note 18: `14`, note 19: `17`, note 20: `19`, note 21: `23`, note 22: `26`, note 23: `29`, note 24: `SONG_END` (255). |
| 47 | `static const unsigned char g_beats[] = {` | The table `g_beats`: Length of each note in beats. It never changes, so it lies in the ROM. Only this file can use it. |
| 48 | `2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2, 6, 0,` | The numbers in this line are for note 1: `2`, note 2: `2`, note 3: `2`, note 4: `3`, note 5: `1`, note 6: `2`, note 7: `4`, note 8: `2`, note 9: `2`, note 10: `2`, note 11: `2`, note 12: `3`, note 13: `1`, note 14: `2`, note 15: `2`, note 16: `6`, note 17: `0`. |
| 49 | `2, 2, 2, 2, 2, 8, 0};` | The numbers in this line are for note 18: `2`, note 19: `2`, note 20: `2`, note 21: `2`, note 22: `2`, note 23: `8`, note 24: `0`. |
| 51 | `void SoundInit(void) {` | The function `SoundInit` begins here. Stops all sound. |
| 52 | `g_left = 0;` | Puts `0` into `g_left`. `g_left`: Frames until the sound ends. |
| 53 | `g_note = SONG_OVER - 1;` | Puts `SONG_OVER - 1` into `g_note`. `g_note`: Next note of the song. `SONG_OVER` is `17`: First note of the sad song. |
| 54 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note. |
| 55 | `}` | The end of the function `SoundInit`. |
| 57 | `void __fastcall__ SoundPlay(unsigned char sound) {` | The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_COIN. |
| 58 | `TIA.audc0 = g_types[sound];` | Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise. |
| 59 | `g_pitch = g_pitches[sound];` | Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound. |
| 60 | `g_slide = g_slides[sound];` | Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound. |
| 61 | `g_left = g_lengths[sound];` | Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames. |
| 62 | `}` | The end of the function `SoundPlay`. |
| 64 | `void __fastcall__ SoundSong(unsigned char song) {` | The function `SoundSong` begins here. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 65 | `g_note = song;` | Puts `song` into `g_note`. `g_note`: Next note of the song. |
| 66 | `g_note_left = 0;` | Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note. |
| 67 | `}` | The end of the function `SoundSong`. |
| 73 | `static void __fastcall__ PlayNote(unsigned char pitch) {` | The function `PlayNote` begins here. Starts one note of the song, or a pause. It gets the number `pitch`: Pitch of the note, or PAUSE. |
| 74 | `TIA.audc1 = TONE_PURE;` | Puts `TONE_PURE` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_PURE` is `4`: Sound type of a pure tone. |
| 75 | `TIA.audf1 = pitch;` | Puts `pitch` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice. |
| 76 | `TIA.audv1 = pitch == PAUSE ? 0 : VOLUME_SONG;` | Puts `pitch == PAUSE ? 0 : VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `PAUSE` is `32`: A note without a tone. `VOLUME_SONG` is `8`: Loudness of the songs. `==` asks if both sides are the same. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 77 | `g_note_left = g_beats[g_note] * BEAT;` | Puts `g_beats[g_note] * BEAT` into `g_note_left`. `g_note_left`: Frames until the next note. `g_beats`: Length of each note in beats. `g_note`: Next note of the song. `BEAT` is `7`: Frames in the shortest note. |
| 78 | `++g_note;` | Adds 1 to `g_note`. `g_note`: Next note of the song. |
| 79 | `}` | The end of the function `PlayNote`. |
| 84 | `static void NextNote(void) {` | The function `NextNote` begins here. Goes on to the next note, until the song ends. |
| 85 | `TIA.audv1 = 0;` | Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. |
| 86 | `if (g_notes[g_note] != SONG_END)` | Is `g_notes[g_note] != SONG_END` true? Then the next part runs. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. `SONG_END` is `255`: The end of a song. `!=` asks if both sides are different. |
| 87 | `PlayNote(g_notes[g_note]);` | Calls the function `PlayNote`: Starts one note of the song, or a pause. It gets `g_notes[g_note]`. After that, the program goes on here. `g_notes`: Pitch of each note: first the title song, then the sad one. `g_note`: Next note of the song. |
| 88 | `}` | The end of the function `NextNote`. |
| 94 | `static void PlaySound(void) {` | The function `PlaySound` begins here. Plays one frame of the sound. |
| 95 | `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;` | Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume. Before `?` stands a question. If the answer is yes, the value in front of `:` is taken, else the one behind it. |
| 96 | `if (!g_left)` | Is `!g_left` true? Then the next part runs. `g_left`: Frames until the sound ends. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 97 | `return;` | Leaves the function now. |
| 98 | `--g_left;` | Takes 1 away from `g_left`. `g_left`: Frames until the sound ends. |
| 99 | `TIA.audf0 = g_pitch;` | Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound. |
| 100 | `g_pitch += g_slide;` | Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame. |
| 101 | `}` | The end of the function `PlaySound`. |
| 103 | `void SoundUpdate(void) {` | The function `SoundUpdate` begins here. Plays one frame of all sounds. |
| 104 | `if (g_note_left)` | Is `g_note_left` true? Then the next part runs. `g_note_left`: Frames until the next note. |
| 105 | `--g_note_left;` | Takes 1 away from `g_note_left`. `g_note_left`: Frames until the next note. |
| 106 | `else` | If not, the next part runs. |
| 107 | `NextNote();` | Calls the function `NextNote`: Goes on to the next note, until the song ends. After that, the program goes on here. |
| 108 | `PlaySound();` | Calls the function `PlaySound`: Plays one frame of the sound. After that, the program goes on here. |
| 109 | `}` | The end of the function `SoundUpdate`. |

#### File: [`sound.h`](0x0025_walls-stop/sound.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef SOUND_H
#define SOUND_H

/** A coin. */
#define SOUND_COIN 0
/** The diamond. */
#define SOUND_DIAMOND 1
/** A guard has to go home. */
#define SOUND_GUARD 2
/** The runner is caught. */
#define SOUND_CAUGHT 3
/** One more life. */
#define SOUND_LIFE 4
/** A new level begins. */
#define SOUND_LEVEL 5

/** First note of the title song. */
#define SONG_TITLE 0
/** First note of the sad song. */
#define SONG_OVER 17

/**
 * @brief Stops all sound.
 */
void SoundInit(void);

/**
 * @brief Starts a sound, in place of the one playing.
 * @param sound Number of the sound, such as SOUND_COIN.
 */
void __fastcall__ SoundPlay(unsigned char sound);

/**
 * @brief Starts a song.
 * @param song Its first note, such as SONG_TITLE.
 */
void __fastcall__ SoundSong(unsigned char song);

/**
 * @brief Plays one frame of all sounds. Call it in every frame.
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
| 11 | `#define SOUND_COIN 0` | From now on, `SOUND_COIN` means `0`. A coin. It needs no memory. |
| 13 | `#define SOUND_DIAMOND 1` | From now on, `SOUND_DIAMOND` means `1`. The diamond. It needs no memory. |
| 15 | `#define SOUND_GUARD 2` | From now on, `SOUND_GUARD` means `2`. A guard has to go home. It needs no memory. |
| 17 | `#define SOUND_CAUGHT 3` | From now on, `SOUND_CAUGHT` means `3`. The runner is caught. It needs no memory. |
| 19 | `#define SOUND_LIFE 4` | From now on, `SOUND_LIFE` means `4`. One more life. It needs no memory. |
| 21 | `#define SOUND_LEVEL 5` | From now on, `SOUND_LEVEL` means `5`. A new level begins. It needs no memory. |
| 24 | `#define SONG_TITLE 0` | From now on, `SONG_TITLE` means `0`. First note of the title song. It needs no memory. |
| 26 | `#define SONG_OVER 17` | From now on, `SONG_OVER` means `17`. First note of the sad song. It needs no memory. |
| 31 | `void SoundInit(void);` | Says that there is a function `SoundInit`. Its code is in another file. Stops all sound. |
| 37 | `void __fastcall__ SoundPlay(unsigned char sound);` | Says that there is a function `SoundPlay`. Its code is in another file. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_COIN. |
| 43 | `void __fastcall__ SoundSong(unsigned char song);` | Says that there is a function `SoundSong`. Its code is in another file. Starts a song. It gets the number `song`: Its first note, such as SONG_TITLE. |
| 48 | `void SoundUpdate(void);` | Says that there is a function `SoundUpdate`. Its code is in another file. Plays one frame of all sounds. |
| 50 | `#endif` | The end of `#ifndef`. |

#### File: [`text.c`](0x0025_walls-stop/text.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "text.h"
#include "banner.h"

/** Table of the letters, on a page of its own. */
extern const unsigned char g_font[];

/** Place of the next letter in the banner. */
unsigned char g_text_place;

/** All words, six letters each. */
static const unsigned char g_words[] = {
    10, 10, 10, 10, 10, 10,    /* empty */
    12, 13, 14, 15, 16, 10,    /* VAULT */
    17, 18, 13, 19, 20, 10,    /* CHASE */
    10, 21, 22, 23, 20, 10,    /* FIRE */
    10, 24, 13, 25, 20, 10,    /* GAME */
    10, 26, 12, 20, 23, 10,    /* OVER */
    15, 20, 12, 10, 10, 10}; /* LEV */

void __fastcall__ TextLetter(unsigned char letter) {
    g_banner[g_text_place] = letter << 3;
    ++g_text_place;
    g_banner[g_text_place] = (unsigned)g_font >> 8;
    ++g_text_place;
}

void __fastcall__ TextDigits(unsigned char digits) {
    TextLetter(digits >> 4);
    TextLetter(digits & 0x0F);
}

void __fastcall__ TextWord(unsigned char word) {
    g_text_place = 0;
    do {
        TextLetter(g_words[word]);
        ++word;
    } while (g_text_place != BANNER_LETTERS * 2);
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "text.h"` | Brings in `text.h`, as if its text stood here. Now this file knows the names in it. |
| 8 | `#include "banner.h"` | Brings in `banner.h`, as if its text stood here. Now this file knows the names in it. |
| 11 | `extern const unsigned char g_font[];` | The table `g_font`: Table of the letters, on a page of its own. It is made in another file. This line only says that it exists. |
| 14 | `unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner. It lies in the RAM. |
| 17 | `static const unsigned char g_words[] = {` | The table `g_words`: All words, six letters each. It never changes, so it lies in the ROM. Only this file can use it. |
| 18 | `10, 10, 10, 10, 10, 10,    /* empty */` | The numbers in this line are for entry 0: `10`, entry 1: `10`, entry 2: `10`, entry 3: `10`, entry 4: `10`, entry 5: `10`. The comment says what it is: empty. |
| 19 | `12, 13, 14, 15, 16, 10,    /* VAULT */` | The numbers in this line are for entry 6: `12`, entry 7: `13`, entry 8: `14`, entry 9: `15`, entry 10: `16`, entry 11: `10`. The comment says what it is: VAULT. |
| 20 | `17, 18, 13, 19, 20, 10,    /* CHASE */` | The numbers in this line are for entry 12: `17`, entry 13: `18`, entry 14: `13`, entry 15: `19`, entry 16: `20`, entry 17: `10`. The comment says what it is: CHASE. |
| 21 | `10, 21, 22, 23, 20, 10,    /* FIRE */` | The numbers in this line are for entry 18: `10`, entry 19: `21`, entry 20: `22`, entry 21: `23`, entry 22: `20`, entry 23: `10`. The comment says what it is: FIRE. |
| 22 | `10, 24, 13, 25, 20, 10,    /* GAME */` | The numbers in this line are for entry 24: `10`, entry 25: `24`, entry 26: `13`, entry 27: `25`, entry 28: `20`, entry 29: `10`. The comment says what it is: GAME. |
| 23 | `10, 26, 12, 20, 23, 10,    /* OVER */` | The numbers in this line are for entry 30: `10`, entry 31: `26`, entry 32: `12`, entry 33: `20`, entry 34: `23`, entry 35: `10`. The comment says what it is: OVER. |
| 24 | `15, 20, 12, 10, 10, 10}; /* LEV */` | The numbers in this line are for entry 36: `15`, entry 37: `20`, entry 38: `12`, entry 39: `10`, entry 40: `10`, entry 41: `10`. The comment says what it is: LEV. |
| 26 | `void __fastcall__ TextLetter(unsigned char letter) {` | The function `TextLetter` begins here. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 27 | `g_banner[g_text_place] = letter << 3;` | Puts `letter << 3` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 28 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 29 | `g_banner[g_text_place] = (unsigned)g_font >> 8;` | Puts `(unsigned)g_font >> 8` into `g_banner[g_text_place]`. `g_banner`: Where each letter begins in the font: low byte, high byte. `g_text_place`: Place of the next letter in the banner. `g_font`: Table of the letters, on a page of its own. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 30 | `++g_text_place;` | Adds 1 to `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 31 | `}` | The end of the function `TextLetter`. |
| 33 | `void __fastcall__ TextDigits(unsigned char digits) {` | The function `TextDigits` begins here. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 34 | `TextLetter(digits >> 4);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits >> 4`. After that, the program goes on here. `>> 4` moves all bits 4 to the right. That divides by 16. |
| 35 | `TextLetter(digits & 0x0F);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `digits & 0x0F`. After that, the program goes on here. `&` keeps only the bits that are 1 on both sides. |
| 36 | `}` | The end of the function `TextDigits`. |
| 38 | `void __fastcall__ TextWord(unsigned char word) {` | The function `TextWord` begins here. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_LEVEL. |
| 39 | `g_text_place = 0;` | Puts `0` into `g_text_place`. `g_text_place`: Place of the next letter in the banner. |
| 40 | `do {` | Begins a loop. Its question stands at the end, so the next part always runs at least once. |
| 41 | `TextLetter(g_words[word]);` | Calls the function `TextLetter`: Puts one letter or digit into the banner. It gets `g_words[word]`. After that, the program goes on here. `g_words`: All words, six letters each. |
| 42 | `++word;` | Adds 1 to `word`. |
| 43 | `} while (g_text_place != BANNER_LETTERS * 2);` | The end of the loop. While `g_text_place != BANNER_LETTERS * 2` is true, it goes back to `do`. `g_text_place`: Place of the next letter in the banner. `BANNER_LETTERS` is `6`: Letters in one line of text. `!=` asks if both sides are different. |
| 44 | `}` | The end of the function `TextWord`. |

#### File: [`text.h`](0x0025_walls-stop/text.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef TEXT_H
#define TEXT_H

/** Number of the space in the font. */
#define LETTER_SPACE 10
/** Number of the runner in the font. */
#define LETTER_RUNNER 11

/** An empty text. */
#define TEXT_EMPTY 0
/** The word VAULT. */
#define TEXT_VAULT 6
/** The word CHASE. */
#define TEXT_CHASE 12
/** The word FIRE. */
#define TEXT_FIRE 18
/** The word GAME. */
#define TEXT_GAME 24
/** The word OVER. */
#define TEXT_OVER 30
/** The word LEV, for level. */
#define TEXT_LEVEL 36

/** Place of the next letter in the banner: 0, 2, 4 to 10. */
extern unsigned char g_text_place;

/**
 * @brief Puts one letter or digit into the banner.
 * @param letter Number of the letter in the font.
 */
void __fastcall__ TextLetter(unsigned char letter);

/**
 * @brief Puts two digits into the banner.
 * @param digits The digits, such as 0x25.
 */
void __fastcall__ TextDigits(unsigned char digits);

/**
 * @brief Puts a word into the banner.
 * @param word First letter of the word in the table, such as
 *             TEXT_LEVEL.
 */
void __fastcall__ TextWord(unsigned char word);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef TEXT_H` | Reads the rest of the file only if `TEXT_H` is not known yet. So nothing is read twice. |
| 8 | `#define TEXT_H` | Remembers that this file was read. From now on, `TEXT_H` is known. |
| 11 | `#define LETTER_SPACE 10` | From now on, `LETTER_SPACE` means `10`. Number of the space in the font. It needs no memory. |
| 13 | `#define LETTER_RUNNER 11` | From now on, `LETTER_RUNNER` means `11`. Number of the runner in the font. It needs no memory. |
| 16 | `#define TEXT_EMPTY 0` | From now on, `TEXT_EMPTY` means `0`. An empty text. It needs no memory. |
| 18 | `#define TEXT_VAULT 6` | From now on, `TEXT_VAULT` means `6`. The word VAULT. It needs no memory. |
| 20 | `#define TEXT_CHASE 12` | From now on, `TEXT_CHASE` means `12`. The word CHASE. It needs no memory. |
| 22 | `#define TEXT_FIRE 18` | From now on, `TEXT_FIRE` means `18`. The word FIRE. It needs no memory. |
| 24 | `#define TEXT_GAME 24` | From now on, `TEXT_GAME` means `24`. The word GAME. It needs no memory. |
| 26 | `#define TEXT_OVER 30` | From now on, `TEXT_OVER` means `30`. The word OVER. It needs no memory. |
| 28 | `#define TEXT_LEVEL 36` | From now on, `TEXT_LEVEL` means `36`. The word LEV, for level. It needs no memory. |
| 31 | `extern unsigned char g_text_place;` | The variable `g_text_place`: Place of the next letter in the banner: 0, 2, 4 to 10. It is made in another file. This line only says that it exists. |
| 37 | `void __fastcall__ TextLetter(unsigned char letter);` | Says that there is a function `TextLetter`. Its code is in another file. Puts one letter or digit into the banner. It gets the number `letter`: Number of the letter in the font. |
| 43 | `void __fastcall__ TextDigits(unsigned char digits);` | Says that there is a function `TextDigits`. Its code is in another file. Puts two digits into the banner. It gets the number `digits`: The digits, such as 0x25. |
| 50 | `void __fastcall__ TextWord(unsigned char word);` | Says that there is a function `TextWord`. Its code is in another file. Puts a word into the banner. It gets the number `word`: First letter of the word in the table, such as TEXT_LEVEL. |
| 52 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**Press the button on the title screen. The game begins.** Type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f1e2  StartGame
> joy0Fire 1  button is not held any more
> stepWhile pc!=f35a  here the steps begin
```

### `RunnerInit` in `runner.c`

#### Step 1 of 57, `runner.c` line 29: `g_runner_x = START_X;`

```text
> stepWhile pc!=f35f      frame 62  line 229  cycle 4
F35A  lda #$48
F35C  sta g_runner_x
A=48  X=01  Y=05  SP=FB  PC=F35F
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00  *48 00 00 00 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 00 00   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** Puts `START_X` into `g_runner_x`. `g_runner_x`: Left edge of the runner, 0 to 159. `START_X` is `72`: Column of the start.
- **RAM:** `g_runner_x` at `$90` was 0 and is now **72**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 2 of 57, `runner.c` line 30: `g_runner_y = START_Y;`

```text
> stepWhile pc!=f362      frame 62  line 229  cycle 8
F35F  sta g_runner_y
A=48  X=01  Y=05  SP=FB  PC=F362
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48*48 00 00 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 00 00   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** Puts `START_Y` into `g_runner_y`. `g_runner_y`: Top row of the runner, 1 to 80. `START_Y` is `72`: Row of the start.
- **RAM:** `g_runner_y` at `$91` was 0 and is now **72**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 3 of 57, `runner.c` line 31: `g_runner_art = ART_RUNNER;`

```text
> stepWhile pc!=f367      frame 62  line 229  cycle 14
F362  lda #$00
F364  sta g_runner_art
A=00  X=01  Y=05  SP=FB  PC=F367
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 00 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 00 00   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** Puts `ART_RUNNER` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_RUNNER` is `0`: The runner.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 4 of 57, `runner.c` line 32: `g_runner_way = GO_LEFT;`

```text
> stepWhile pc!=f36c      frame 62  line 229  cycle 20
F367  lda #$03
F369  sta g_runner_way
A=03  X=01  Y=05  SP=FB  PC=F36C
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 00 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00*03 00   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** Puts `GO_LEFT` into `g_runner_way`. `g_runner_way`: Where the runner goes. `GO_LEFT` is `3`: Direction left.
- **RAM:** `g_runner_way` at `$B6` was 0 and is now **3**.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

#### Step 5 of 57, `runner.c` line 33: `g_wish = GO_LEFT;`

```text
> stepWhile pc!=f36f      frame 62  line 229  cycle 24
F36C  sta g_wish
A=03  X=01  Y=05  SP=FB  PC=F36F
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 00 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03*03   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** Puts `GO_LEFT` into `g_wish`. `g_wish`: Where the player wants to go next. `GO_LEFT` is `3`: Direction left.
- **RAM:** `g_wish` at `$B7` was 0 and is now **3**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 4.

#### Step 6 of 57, `runner.c` line 34: `g_runner_side = MIRROR_ON;`

```text
> stepWhile pc!=f374      frame 62  line 229  cycle 30
F36F  lda #$08
F371  sta g_runner_side
A=08  X=01  Y=05  SP=FB  PC=F374
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00*08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** Puts `MIRROR_ON` into `g_runner_side`. `g_runner_side`: 0, or 8 to mirror the runner. `MIRROR_ON` is `0x08`: Value that mirrors a sprite.
- **RAM:** `g_runner_side` at `$93` was 0 and is now **8**.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 22.

#### Step 7 of 57, `runner.c` line 35: `}`

```text
> stepWhile pc!=f24c      frame 62  line 229  cycle 36
F374  rts
A=08  X=01  Y=05  SP=FD  PC=F24C
$80  50 F0 A8 F0 B0 F0 B8 F0   A0 F0 50 F0 FF 66 00 00   48 48 00 08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 16 18 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 18 05   8D F6 ED F6 38 F7 B8 F1   CB F5 DE F1 4B F2 8A F1
```

- **What:** The end of the function `RunnerInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 40.

### `RunnerReadStick` in `runner.c`

The program runs through lines that you know. Type `stepWhile pc!=f375` to go on.

#### Step 8 of 57, `runner.c` line 45: `for (way = 0; way != GO_COUNT; ++way) {`

```text
> stepWhile pc!=f381      frame 63  line 14  cycle 47
F375  lda #$00
F377  sta g_wish+1
F37A  lda g_wish+1
F37D  cmp #$04
F37F  beq $f39d
A=00  X=00  Y=00  SP=F7  PC=F381
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** A loop. It begins with `way = 0`. It goes on while `way != GO_COUNT` is true, and does `++way` after each round. `GO_COUNT` is `4`: Number of directions.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 73.

#### Step 9 of 57, `runner.c` line 46: `if (RIOT.swcha & g_stick_bits[way])`

```text
> stepWhile pc!=f38a      frame 63  line 14  cycle 59
F381  lda SWCHA
F384  ldy g_wish+1
F387  and g_stick_bits,y
A=10  X=00  Y=00  SP=F7  PC=F38A
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** Is `RIOT.swcha & g_stick_bits[way]` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `g_stick_bits`: Joystick bit of each direction: up, right, down, left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 109.

#### Step 10 of 57, `runner.c` line 47: `continue;`

```text
> stepWhile pc!=f397      frame 63  line 14  cycle 62
F38A  bne $f397
A=10  X=00  Y=00  SP=F7  PC=F397
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** Skips the rest of this round and goes on with the next one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 118.

#### Step 11 of 57, `runner.c` line 45: `for (way = 0; way != GO_COUNT; ++way) {`

```text
> stepWhile pc!=f381      frame 63  line 15  cycle 3
F397  inc g_wish+1
F39A  jmp $f37a
F37A  lda g_wish+1
F37D  cmp #$04
F37F  beq $f39d
A=01  X=00  Y=00  SP=F7  PC=F381
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03  *01 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** A loop. It begins with `way = 0`. It goes on while `way != GO_COUNT` is true, and does `++way` after each round. `GO_COUNT` is `4`: Number of directions.
- **RAM:** `g_wish[1]` at `$B8` was 0 and is now **1**.
- **Picture:** The beam is in line 15 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f39d` to go on.

#### Step 12 of 57, `runner.c` line 52: `}`

```text
> stepWhile pc!=f226      frame 63  line 16  cycle 30
F39D  rts
A=04  X=00  Y=03  SP=F9  PC=F226
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 66 00 00   48 48 00 08 00 F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** The end of the function `RunnerReadStick`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 16 after the vertical sync, at pixel 22.

### `RunnerUpdate` in `runner.c`

The program runs through lines that you know. Type `stepWhile pc!=f39e` to go on.

#### Step 13 of 57, `runner.c` line 102: `g_walk_x = g_runner_x;`

```text
> stepWhile pc!=f3a4      frame 63  line 225  cycle 41
F39E  lda g_runner_x
F3A1  sta g_walk_x
A=48  X=58  Y=0B  SP=FB  PC=F3A4
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*48   00 00 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   F7 F0 3A F2 4E F2 8A F1
```

- **What:** Puts `g_runner_x` into `g_walk_x`. `g_walk_x`: Column of the one that walks, 0 to 159. `g_runner_x`: Left edge of the runner, 0 to 159.
- **RAM:** `g_walk_x` at `$AF` was 0 and is now **72**.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 55.

#### Step 14 of 57, `runner.c` line 103: `g_walk_y = g_runner_y;`

```text
> stepWhile pc!=f3aa      frame 63  line 225  cycle 49
F3A4  lda g_runner_y
F3A7  sta g_walk_y
A=48  X=58  Y=0B  SP=FB  PC=F3AA
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48  *48 00 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   F7 F0 3A F2 4E F2 8A F1
```

- **What:** Puts `g_runner_y` into `g_walk_y`. `g_walk_y`: Row of the one that walks, 0 to 80. `g_runner_y`: Top row of the runner, 1 to 80.
- **RAM:** `g_walk_y` at `$B0` was 0 and is now **72**.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 79.

#### Step 15 of 57, `runner.c` line 104: `if (FindWay())`

```text
> stepWhile pc!=f3c9      frame 63  line 225  cycle 55
F3AA  jsr FindWay
A=48  X=58  Y=0B  SP=F9  PC=F3C9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 00 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   F7 F0*AC*F3 4E F2 8A F1
```

- **What:** Is `FindWay()` true? Then the next part runs. `FindWay`: Decides where the runner goes, and puts it into g_walk_way.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 97.

### `FindWay` in `runner.c`

#### Step 16 of 57, `runner.c` line 70: `g_walk_way = g_wish;`

```text
> stepWhile pc!=f3cf      frame 63  line 225  cycle 63
F3C9  lda g_wish
F3CC  sta g_walk_way
A=03  X=58  Y=0B  SP=F9  PC=F3CF
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48*03 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   F7 F0 AC F3 4E F2 8A F1
```

- **What:** Puts `g_wish` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_wish`: Where the player wants to go next.
- **RAM:** `g_walk_way` at `$B1` was 0 and is now **3**.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 121.

#### Step 17 of 57, `runner.c` line 71: `if (!MazeIsOnCell())`

```text
> stepWhile pc!=f260      frame 63  line 225  cycle 69
F3CF  jsr MazeIsOnCell
A=03  X=58  Y=0B  SP=F7  PC=F260
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7  *D1*F3 AC F3 4E F2 8A F1
```

- **What:** Is `!MazeIsOnCell()` true? Then the next part runs. `MazeIsOnCell`: Checks if g_walk_x and g_walk_y are exactly on a cell.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 225 after the vertical sync, at pixel 139.

### `MazeIsOnCell` in `maze.c`

#### Step 18 of 57, `maze.c` line 50: `return !((g_walk_x | g_walk_y) & (CELL - 1));`

```text
> stepWhile pc!=f3d2      frame 63  line 226  cycle 18
F260  lda g_walk_x
F263  ora g_walk_y
F266  and #$07
F268  jmp booleq
F806  bne ret0
F808  ldx #$00
F80A  lda #$01
F80C  rts
A=01  X=00  Y=0B  SP=F9  PC=F3D2
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `!((g_walk_x | g_walk_y) & (CELL - 1))`. `g_walk_x`: Column of the one that walks. `g_walk_y`: Row of the one that walks. `CELL` is `8`: Width of one cell in pixels, and its height in rows.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, in the dark part at the left.

#### Step 19 of 57, `runner.c` line 71: `if (!MazeIsOnCell())`

```text
> stepWhile pc!=f3d8      frame 63  line 226  cycle 23
F3D2  tax
F3D3  bne $f3d8
A=01  X=01  Y=0B  SP=F9  PC=F3D8
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** Is `!MazeIsOnCell()` true? Then the next part runs. `MazeIsOnCell`: Checks if g_walk_x and g_walk_y are exactly on a cell.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 1.

#### Step 20 of 57, `runner.c` line 73: `if (MazeIsOpen())`

```text
> stepWhile pc!=f26b      frame 63  line 226  cycle 29
F3D8  jsr MazeIsOpen
A=01  X=01  Y=0B  SP=F7  PC=F26B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 00 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7  *DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `MazeIsOpen()` true? Then the next part runs. `MazeIsOpen`: Checks the next cell in the direction g_walk_way.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 19.

### `MazeIsOpen` in `maze.c`

#### Step 21 of 57, `maze.c` line 70: `g_cell = (g_walk_x >> 3) + g_step_xs[g_walk_way];`

```text
> stepWhile pc!=f27f      frame 63  line 226  cycle 59
F26B  lda g_walk_x
F26E  lsr a
F26F  lsr a
F270  lsr a
F271  sta ptr1
F273  ldy g_walk_way
F276  lda g_step_xs,y
F279  clc
F27A  adc ptr1
F27C  sta g_cell
A=08  X=01  Y=03  SP=F7  PC=F27F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00*09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03*08 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Puts `(g_walk_x >> 3) + g_step_xs[g_walk_way]` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. `g_walk_x`: Column of the one that walks. `g_step_xs`: Pixels to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks.
- **RAM:** `ptr1` at `$9D` was 139 and is now **9**. `g_cell` at `$B2` was 0 and is now **8**.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 109.

#### Step 22 of 57, `maze.c` line 71: `g_line = (g_walk_y >> 3) + g_step_ys[g_walk_way];`

```text
> stepWhile pc!=f293      frame 63  line 227  cycle 13
F27F  lda g_walk_y
F282  lsr a
F283  lsr a
F284  lsr a
F285  sta ptr1
F287  ldy g_walk_way
F28A  lda g_step_ys,y
F28D  clc
F28E  adc ptr1
F290  sta g_line
A=09  X=01  Y=03  SP=F7  PC=F293
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08*09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Puts `(g_walk_y >> 3) + g_step_ys[g_walk_way]` into `g_line`. `g_line`: Line of the walls that MazeIsOpen looks at. `g_walk_y`: Row of the one that walks. `g_step_ys`: Rows to add for one step: up, right, down, left. `g_walk_way`: Direction of the one that walks.
- **RAM:** `g_line` at `$B3` was 0 and is now **9**.
- **Picture:** The beam is in line 227 after the vertical sync, in the dark part at the left.

#### Step 23 of 57, `maze.c` line 72: `g_line += g_maze_first;`

```text
> stepWhile pc!=f29d      frame 63  line 227  cycle 27
F293  lda g_maze_first
F296  clc
F297  adc g_line
F29A  sta g_line
A=09  X=01  Y=03  SP=F7  PC=F29D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Adds `g_maze_first` to `g_line`. `g_line`: Line of the walls that MazeIsOpen looks at. `g_maze_first`: First line of the maze in the tables.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 13.

#### Step 24 of 57, `maze.c` line 73: `if (g_cell > LAST_CELL)`

```text
> stepWhile pc!=f2a9      frame 63  line 227  cycle 36
F29D  lda g_cell
F2A0  cmp #$14
F2A2  bcc $f2a9
A=08  X=01  Y=03  SP=F7  PC=F2A9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `g_cell > LAST_CELL` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `LAST_CELL` is `19`: Last cell of a line.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 40.

#### Step 25 of 57, `maze.c` line 75: `if (g_cell >= HALF_CELLS)`

```text
> stepWhile pc!=f2b9      frame 63  line 227  cycle 45
F2A9  lda g_cell
F2AC  cmp #$0a
F2AE  bcc $f2b9
A=08  X=01  Y=03  SP=F7  PC=F2B9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `g_cell >= HALF_CELLS` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `HALF_CELLS` is `10`: Cells in half a line.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 67.

#### Step 26 of 57, `maze.c` line 77: `return !FindWall();`

```text
> stepWhile pc!=f2f5      frame 63  line 227  cycle 51
F2B9  jsr FindWall
A=08  X=01  Y=03  SP=F5  PC=F2F5
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6*BB*F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `!FindWall()`. `FindWall`: Looks for a wall in the cell g_cell of the line g_line.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 85.

### `FindWall` in `maze.c`

#### Step 27 of 57, `maze.c` line 58: `if (g_cell < CELL_PF1)`

```text
> stepWhile pc!=f30b      frame 63  line 227  cycle 61
F2F5  lda g_cell
F2F8  cmp #$02
F2FA  bcs $f30b
A=08  X=01  Y=03  SP=F5  PC=F30B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BB F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `g_cell < CELL_PF1` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `CELL_PF1` is `2`: First cell in PF1.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 115.

#### Step 28 of 57, `maze.c` line 60: `if (g_cell < CELL_PF2)`

```text
> stepWhile pc!=f321      frame 63  line 227  cycle 70
F30B  lda g_cell
F30E  cmp #$06
F310  bcs $f321
A=08  X=01  Y=03  SP=F5  PC=F321
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BB F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `g_cell < CELL_PF2` true? Then the next part runs. `g_cell`: Cell that MazeIsOpen looks at. `CELL_PF2` is `6`: First cell in PF2.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 142.

#### Step 29 of 57, `maze.c` line 62: `return g_maze_pf2[g_line] & g_cell_bits[g_cell];`

```text
> stepWhile pc!=f32f      frame 63  line 228  cycle 12
F321  ldy g_line
F324  lda g_maze_pf2,y
F327  ldy g_cell
F32A  and g_cell_bits,y
F32D  ldx #$00
A=00  X=00  Y=08  SP=F5  PC=F32F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BB F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `g_maze_pf2[g_line] & g_cell_bits[g_cell]`. `g_maze_pf2`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 30 of 57, `maze.c` line 63: `}`

```text
> stepWhile pc!=f2bc      frame 63  line 228  cycle 18
F32F  rts
A=00  X=00  Y=08  SP=F7  PC=F2BC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BB F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** The end of the function `FindWall`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

#### Step 31 of 57, `maze.c` line 77: `return !FindWall();`

```text
> stepWhile pc!=f2c1      frame 63  line 228  cycle 38
F2BC  jsr bnega
F7C2  tax
F7C3  bne $f7c8
F7C5  lda #$01
F7C7  rts
F2BF  ldx #$00
A=01  X=00  Y=08  SP=F7  PC=F2C1
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6*BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `!FindWall()`. `FindWall`: Looks for a wall in the cell g_cell of the line g_line.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 46.

#### Step 32 of 57, `maze.c` line 78: `}`

```text
> stepWhile pc!=f3db      frame 63  line 228  cycle 44
F2C1  rts
A=01  X=00  Y=08  SP=F9  PC=F3DB
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** The end of the function `MazeIsOpen`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 64.

#### Step 33 of 57, `runner.c` line 73: `if (MazeIsOpen())`

```text
> stepWhile pc!=f3de      frame 63  line 228  cycle 48
F3DB  tax
F3DC  beq $f3e3
A=01  X=01  Y=08  SP=F9  PC=F3DE
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `MazeIsOpen()` true? Then the next part runs. `MazeIsOpen`: Checks the next cell in the direction g_walk_way.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 76.

#### Step 34 of 57, `runner.c` line 74: `return 1;`

```text
> stepWhile pc!=f3ad      frame 63  line 228  cycle 58
F3DE  ldx #$00
F3E0  lda #$01
F3E2  rts
A=01  X=00  Y=08  SP=FB  PC=F3AD
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 106.

#### Step 35 of 57, `runner.c` line 104: `if (FindWay())`

```text
> stepWhile pc!=f3b0      frame 63  line 228  cycle 62
F3AD  tax
F3AE  beq $f3b3
A=01  X=01  Y=08  SP=FB  PC=F3B0
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Is `FindWay()` true? Then the next part runs. `FindWay`: Decides where the runner goes, and puts it into g_walk_way.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 118.

#### Step 36 of 57, `runner.c` line 105: `Walk();`

```text
> stepWhile pc!=f405      frame 63  line 228  cycle 65
F3B0  jmp Walk
A=01  X=01  Y=08  SP=FB  PC=F405
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Calls the function `Walk`: Walks one step in the direction g_walk_way. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 127.

### `Walk` in `runner.c`

#### Step 37 of 57, `runner.c` line 93: `g_runner_way = g_walk_way;`

```text
> stepWhile pc!=f40b      frame 63  line 228  cycle 73
F405  lda g_walk_way
F408  sta g_runner_way
A=03  X=01  Y=08  SP=FB  PC=F40B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Puts `g_walk_way` into `g_runner_way`. `g_runner_way`: Where the runner goes. `g_walk_way`: Direction of the one that walks, such as GO_UP.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 151.

#### Step 38 of 57, `runner.c` line 94: `Look();`

```text
> stepWhile pc!=f3ec      frame 63  line 229  cycle 3
F40B  jsr Look
A=03  X=01  Y=08  SP=F9  PC=F3EC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3*0D*F4 4E F2 8A F1
```

- **What:** Calls the function `Look`: Looks to the side in which the runner goes. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f40e` to go on.

#### Step 39 of 57, `runner.c` line 95: `MazeWalk();`

```text
> stepWhile pc!=f2c2      frame 63  line 229  cycle 39
F40E  jsr MazeWalk
A=03  X=01  Y=08  SP=F9  PC=F2C2
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3*10 F4 4E F2 8A F1
```

- **What:** Calls the function `MazeWalk`: Moves g_walk_x and g_walk_y one step. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 49.

The program runs through lines that you know. Type `stepWhile pc!=f411` to go on.

#### Step 40 of 57, `runner.c` line 96: `g_runner_x = g_walk_x;`

```text
> stepWhile pc!=f417      frame 63  line 230  cycle 22
F411  lda g_walk_x
F414  sta g_runner_x
A=47  X=01  Y=03  SP=FB  PC=F417
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00  *47 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 10 F4 4E F2 8A F1
```

- **What:** Puts `g_walk_x` into `g_runner_x`. `g_runner_x`: Left edge of the runner, 0 to 159. `g_walk_x`: Column of the one that walks, 0 to 159.
- **RAM:** `g_runner_x` at `$90` was 72 and is now **71**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 41 of 57, `runner.c` line 97: `g_runner_y = g_walk_y;`

```text
> stepWhile pc!=f41d      frame 63  line 230  cycle 30
F417  lda g_walk_y
F41A  sta g_runner_y
A=48  X=01  Y=03  SP=FB  PC=F41D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 10 F4 4E F2 8A F1
```

- **What:** Puts `g_walk_y` into `g_runner_y`. `g_runner_y`: Top row of the runner, 1 to 80. `g_walk_y`: Row of the one that walks, 0 to 80.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 22.

#### Step 42 of 57, `runner.c` line 98: `g_runner_art = ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2;`

```text
> stepWhile pc!=f429      frame 63  line 230  cycle 46
F41D  lda g_walk_x
F420  eor g_walk_y
F423  and #$04
F425  asl a
F426  sta g_runner_art
A=08  X=01  Y=03  SP=FB  PC=F429
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48*08 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 10 F4 4E F2 8A F1
```

- **What:** Puts `ART_RUNNER + ((g_walk_x ^ g_walk_y) & 4) * 2` into `g_runner_art`. `g_runner_art`: First line of the picture of the runner in g_art. `ART_RUNNER` is `0`: The runner. `g_walk_x`: Column of the one that walks, 0 to 159. `g_walk_y`: Row of the one that walks, 0 to 80.
- **RAM:** `g_runner_art` at `$92` was 0 and is now **8**.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 70.

#### Step 43 of 57, `runner.c` line 99: `}`

```text
> stepWhile pc!=f24f      frame 63  line 230  cycle 52
F429  rts
A=08  X=01  Y=03  SP=FD  PC=F24F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 10 F4 4E F2 8A F1
```

- **What:** The end of the function `Walk`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 88.

The program runs through lines that you know. Type `stepWhile pc!=f3d5` to go on.

#### Step 44 of 57, `runner.c` line 72: `return FindBetween();`

```text
> stepWhile pc!=f3b4      frame 64  line 226  cycle 26
F3D5  jmp FindBetween
A=00  X=00  Y=0B  SP=F9  PC=F3B4
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3F 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `FindBetween()`. `FindBetween`: Decides where the runner goes between two cells.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 10.

### `FindBetween` in `runner.c`

#### Step 45 of 57, `runner.c` line 60: `if ((g_wish ^ g_runner_way) != GO_BACK)`

```text
> stepWhile pc!=f3c0      frame 64  line 226  cycle 40
F3B4  lda g_wish
F3B7  eor g_runner_way
F3BA  ldx #$00
F3BC  cmp #$02
F3BE  beq $f3c6
A=00  X=00  Y=0B  SP=F9  PC=F3C0
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3F 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** Is `(g_wish ^ g_runner_way) != GO_BACK` true? Then the next part runs. `g_wish`: Where the player wants to go next. `g_runner_way`: Where the runner goes. `GO_BACK` is `2`: Turns a direction around when it is added with ^.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 52.

#### Step 46 of 57, `runner.c` line 61: `g_walk_way = g_runner_way;`

```text
> stepWhile pc!=f3c6      frame 64  line 226  cycle 48
F3C0  lda g_runner_way
F3C3  sta g_walk_way
A=03  X=00  Y=0B  SP=F9  PC=F3C6
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3F 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** Puts `g_runner_way` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_runner_way`: Where the runner goes.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 76.

#### Step 47 of 57, `runner.c` line 62: `return 1;`

```text
> stepWhile pc!=f3c8      frame 64  line 226  cycle 50
F3C6  lda #$01
A=01  X=00  Y=0B  SP=F9  PC=F3C8
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3F 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 82.

#### Step 48 of 57, `runner.c` line 63: `}`

```text
> stepWhile pc!=f3ad      frame 64  line 226  cycle 56
F3C8  rts
A=01  X=00  Y=0B  SP=FB  PC=F3AD
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3F 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   D1 F3 AC F3 4E F2 8A F1
```

- **What:** The end of the function `FindBetween`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 226 after the vertical sync, at pixel 100.

---

**Hold the joystick to the right.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f1e2  StartGame
> stepWhile pc!=f0f1  KernelDraw
> joy0Fire 1  button is not held any more
> joy0Right 0  right is held
> ram $bf #0  g_ready = 0
> stepWhile pc!=f38c  here the steps begin
```

#### Step 49 of 57, `runner.c` line 48: `g_wish = way;`

```text
> stepWhile pc!=f392      frame 64  line 15  cycle 25
F38C  lda g_wish+1
F38F  sta g_wish
A=01  X=00  Y=01  SP=F7  PC=F392
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03*01   01 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** Puts `way` into `g_wish`. `g_wish`: Where the player wants to go next.
- **RAM:** `g_wish` at `$B7` was 3 and is now **1**.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 7.

#### Step 50 of 57, `runner.c` line 49: `if (way != g_runner_way)`

```text
> stepWhile pc!=f395      frame 64  line 15  cycle 29
F392  cmp g_runner_way
A=01  X=00  Y=01  SP=F7  PC=F395
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03 01   01 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** Is `way != g_runner_way` true? Then the next part runs. `g_runner_way`: Where the runner goes.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 19.

#### Step 51 of 57, `runner.c` line 50: `return;`

```text
> stepWhile pc!=f39d      frame 64  line 15  cycle 32
F395  bne $f39d
A=01  X=00  Y=01  SP=F7  PC=F39D
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   47 48 08 08 0B F0 00 00   00 00 00 00 00 8B 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47   48 03 08 09 3E 00 03 01   01 00 00 00 00 03 00 00
$C0  00 00 BB 00 14 16 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 8D F6   25 F2 31 F2 4E F2 8A F1
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 15 after the vertical sync, at pixel 28.

The program runs through lines that you know. Type `stepWhile pc!=f2b0` to go on.

#### Step 52 of 57, `maze.c` line 76: `g_cell = LAST_CELL - g_cell;`

```text
> stepWhile pc!=f2b9      frame 65  line 227  cycle 56
F2B0  lda #$13
F2B2  sec
F2B3  sbc g_cell
F2B6  sta g_cell
A=09  X=01  Y=01  SP=F7  PC=F2B9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 00 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 01*09 09 40 00 01 01   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 13 15 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Puts `LAST_CELL - g_cell` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at. `LAST_CELL` is `19`: Last cell of a line.
- **RAM:** `g_cell` at `$B2` was 10 and is now **9**.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 100.

---

**Be between two cells, and hold the joystick up.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f1e2  StartGame
> stepWhile pc!=f0f1  KernelDraw
> joy0Fire 1  button is not held any more
> joy0Up 0  up is held
> ram $bf #0  g_ready = 0
> ram $90 #75  g_runner_x = 75
> stepWhile pc!=f3e3  here the steps begin
```

#### Step 53 of 57, `runner.c` line 75: `g_walk_way = g_runner_way;`

```text
> stepWhile pc!=f3e9      frame 66  line 228  cycle 60
F3E3  lda g_runner_way
F3E6  sta g_walk_way
A=03  X=00  Y=09  SP=F9  PC=F3E9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48*03 09 08 41 00 03 00   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 12 14 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Puts `g_runner_way` into `g_walk_way`. `g_walk_way`: Direction of the one that walks, such as GO_UP. `g_runner_way`: Where the runner goes.
- **RAM:** `g_walk_way` at `$B1` was 0 and is now **3**.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 112.

#### Step 54 of 57, `runner.c` line 76: `return MazeIsOpen();`

```text
> stepWhile pc!=f26b      frame 66  line 228  cycle 63
F3E9  jmp MazeIsOpen
A=03  X=00  Y=09  SP=F9  PC=F26B
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 48 00 08 0B F0 00 00   00 00 00 00 00 09 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   48 03 09 08 41 00 03 00   00 00 00 00 00 03 00 00
$C0  00 00 BB 00 12 14 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `MazeIsOpen()`. `MazeIsOpen`: Checks the next cell in the direction g_walk_way.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, at pixel 121.

---

**Go through the tunnel on the left side.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f1e2  StartGame
> stepWhile pc!=f0f1  KernelDraw
> joy0Fire 1  button is not held any more
> ram $bf #0  g_ready = 0
> ram $90 #0  g_runner_x = 0
> ram $91 #40  g_runner_y = 40
> ram $b6 #3  g_runner_way = 3
> stepWhile pc!=f2a4  here the steps begin
```

#### Step 55 of 57, `maze.c` line 74: `g_cell = 0;`

```text
> stepWhile pc!=f2a9      frame 63  line 227  cycle 41
F2A4  lda #$00
F2A6  sta g_cell
A=00  X=01  Y=03  SP=F7  PC=F2A9
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   00 28 00 08 0B F0 00 00   00 00 00 00 00 05 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   28 03*00 05 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 38 F7   DA F3 AC F3 4E F2 8A F1
```

- **What:** Puts `0` into `g_cell`. `g_cell`: Cell that MazeIsOpen looks at.
- **RAM:** `g_cell` at `$B2` was 255 and is now **0**.
- **Picture:** The beam is in line 227 after the vertical sync, at pixel 55.

The program runs through lines that you know. Type `stepWhile pc!=f2fc` to go on.

#### Step 56 of 57, `maze.c` line 59: `return g_maze_pf0[g_line] & g_cell_bits[g_cell];`

```text
> stepWhile pc!=f2bc      frame 63  line 228  cycle 12
F2FC  ldy g_line
F2FF  ldx #$00
F301  lda g_maze_pf0,y
F304  ldy g_cell
F307  and g_cell_bits,y
F30A  rts
A=00  X=00  Y=00  SP=F7  PC=F2BC
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   00 28 00 08 0B F0 00 00   00 00 00 00 00 05 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   28 03 00 05 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BB F2   DA F3 AC F3 4E F2 8A F1
```

- **What:** Leaves the function and gives back `g_maze_pf0[g_line] & g_cell_bits[g_cell]`. `g_maze_pf0`: Walls of the maze. `g_line`: Line of the walls that MazeIsOpen looks at. `g_cell_bits`: Playfield bits of each cell in the left half. `g_cell`: Cell that MazeIsOpen looks at.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 228 after the vertical sync, in the dark part at the left.

---

**Go up over the top edge of the maze.** Start the program again, and type:

```text
> joy0Fire 0  button is held
> stepWhile pc!=f1e2  StartGame
> stepWhile pc!=f0f1  KernelDraw
> joy0Fire 1  button is not held any more
> joy0Up 0  up is held
> ram $bf #0  g_ready = 0
> ram $91 #0  g_runner_y = 0
> stepWhile pc!=f3b3  here the steps begin
```

#### Step 57 of 57, `runner.c` line 106: `}`

```text
> stepWhile pc!=f24f      frame 63  line 231  cycle 16
F3B3  rts
A=00  X=00  Y=08  SP=FD  PC=F24F
$80  00 F0 00 F0 00 F0 00 F0   58 F0 18 F0 FF 3C 00 00   48 00 00 08 0B F0 00 00   00 00 00 00 00 00 00 AF
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48   00 03 08 00 3E 00 03 03   04 00 00 00 00 03 00 00
$C0  00 00 BB 00 15 17 FF 10   00 0C 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 0A 00 03   8D F6 8D F6 8D F6 BE F2   BE F2 AC F3 4E F2 8A F1
```

- **What:** The end of the function `RunnerUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

### Lines that did not run

These lines never ran in our recordings:

- `maze.c` line 61: `return g_maze_pf1[g_line] & g_cell_bits[g_cell];`

---

[Back to Week 37](WEEK37.md) | [All weeks](../README.md#syllabus)

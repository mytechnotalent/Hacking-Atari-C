---
key: maze
title: A Maze from Numbers
week: Vault Chase 1: The Maze
line: Eleven lines of bytes become walls
covers: planning a maze game, the playfield as a map, cells and lines, the mirrored half, and a kernel for walls
goals:
- draw a maze on squared paper and turn it into bytes
- explain what a cell is
- say why the right half costs nothing
- show another part of a table with one number
---
@shots ch35 | The title of your second game. | The first vault. Nobody is inside yet.

Your second game is called **Vault Chase**. You are in a vault full of coins, two guards are after you, and every now and then a coin turns the hunters into the hunted.

## The plan

- Run through the maze. You cannot go through walls.
- There is always one coin. Take it, and the next one appears somewhere else.
- The ninth and last coin of a level is a diamond.
- A guard catches you: one life is gone.
- Two coins of each level are magic. Take one, and the guards are afraid. Now **you** catch **them**.

| Week | What comes in |
| 35 | The maze |
| 36 | The runner |
| 37 | Walls that stop you |
| 38 | Coins |
| 39 | A guard who strolls around |
| 40 | A guard who hunts you |
| 41 | Two guards, with one sprite |
| 42 | Magic coins |
| 43 | Six mazes and levels: the finished game |

You take a lot with you from Star Catch: the title, the score, the sounds, the main loop. Good programmers do not start from zero.

## Squared paper

The maze has 20 cells side by side and 11 lines. A [[cell]] is a square of the paper: a wall or open.

You only draw the left half. The TIA mirrors it, so the right half comes for free:

```plain
##########
#.........
#.#.#.#.##
#.....#...
#.#.#.#.##
....#.....        the tunnel
#.#.#.#.##
#.........
#.#.#.#.##
#.....#...
##########
```

Each sign is two bits of the playfield, so 8 pixels. That is exactly as wide as a sprite. This is no accident: the runner must fit through.

## From paper to bytes

You did this in {ch:blocks}: `PF0` has the first two cells, `PF1` the next four, and `PF2` the last four. Take the line `#.#.#.#.##`:

| Place | Cells | Bits | Byte |
| `PF0` | `#.` | backwards, only four bits | `0x30` |
| `PF1` | `#.#.` | `1100 1100` | `0xCC` |
| `PF2` | `#.##` | backwards: `1111 0011` | `0xF3` |

Three bytes for one line, 33 bytes for a whole maze. Six mazes will fit into 198 bytes.

## The program

@all

## How it works

**The kernel is smaller now.** There are no lanes any more. In each second scanline the kernel writes `PF0`, `PF1` and `PF2`, and all three must be there before the beam comes. X counts the rows, and Y is the line of the maze. `and #7` is 0 in every eighth row, and then Y goes to the next line.

**Where does the maze begin?** `g_maze_first` is the first line in the table. Today it is 0. In {ch:vault-chase} one single number will switch to another maze.

**New times.** This maze is a little higher than the sky of Star Catch. So `frame.c` gives less time to the dark parts.

## Run it

```term
> .\book\build_chapter.ps1 35 -Run
```

Compare the screen with the drawing above, line by line.

## Break it on purpose

In `maze.c`, change `PLAYFIELD_MODE` from `0x01` to `0x00`.

### What happened

The right half is not mirrored any more. It is the left half once more. In the middle, two pieces meet that do not fit, and the tunnel on the right is a wall. One bit in one register decides this.

## Hack it

`84` is blue. Turn the vault red:

@hack maze.c: TIA.colupf = COLOR_WALLS; | A9 84 | A9 44

## What you learned

- A maze is a table of bits.
- One cell is as wide as a sprite.
- The TIA mirrors the left half, if you want.
- One number says where a maze begins in the table.

## Your turn

### Close the tunnel

Close the tunnel at both sides, and paint the walls green. Which byte is it?

### From paper to bytes

Write the line `#...##...#` as three bytes.

### Count

How many bytes would a maze need if the right half was not a mirror?

## Review

1. How many cells does the maze have side by side?
2. Which half of the maze is in the tables?
3. Why is a cell exactly 8 pixels wide?
4. How many bytes does one line need?

## Answers

**1.** Line 5 of the first table, the sixth number. It becomes `0x30`:

@solution 0x0023_maze/closed

**2.** `PF0`: `#.` is `0x30`. `PF1`: `..##` is `0x0F`. `PF2`: `...#`, backwards, is `0xC0`.

**3.** 66, twice as many. And the kernel would have to write each register twice in a line, exactly in time.

**Review**

1. 20.
2. The left one.
3. So that a sprite fits through.
4. Three.

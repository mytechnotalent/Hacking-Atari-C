---
key: kernel
title: The kernel
week: The Kernel: The One Part That Is Not C
line: 76 cycles, and not one more
covers: sprites and missiles of the TIA, why the drawing loop is written in assembly, how C and assembly work together, and what the kernel wants from the C code
goals:
- say what a sprite is and how the TIA places it
- explain why the kernel is not written in C
- call a function in assembly from C
- tell the kernel what it should draw
---
@shot ch55.png | A room, the keeper, a key and two shots. | 70

## The things that move

The TIA has five small objects that can stand anywhere in a line. You have met all of them. In this game each one gets a job:

| Object | How many | In our game |
| Player, a [[sprite]] | 2 | The keeper, and one item or enemy |
| Missile | 2 | The blast of the horn, and the spit of the eel |
| Ball | 1 | The extra wall that closes one side of a room |

You know how it works: a sprite is 8 pixels wide, and the TIA gets **one byte** for it: the row that is on this line. So the program must give it a new byte in every row.

## Why C loses

In each row the program must set three bytes of walls, two bytes of sprites and two missiles. And everything must be in the TIA before the beam comes to that place. One line is 76 cycles.

Last week our C needed 36 cycles for the walls alone. There is no time for the rest. The compiler is good, but it does not know the beam.

So we do what professionals do, also today: **write 90 percent in C, and the tiny part that must be fast in assembly.** The drawing loop of an Atari game is called the [[kernel]]. Ours is in `kernel.s`, and in this game it is the only file in assembly.

::: note Is that cheating?
No. Operating systems, games and the software in cars are made in this way. It is important to know where the fast part must be, and to keep it small.
:::

## Two functions

For C, the kernel is only two more words:

@list 0x0037_kernel/kernel.h | void KernelDraw(void); | void KernelDraw(void);

How does the compiler find them? A function `KernelDraw` in C has the name `_KernelDraw` in assembly. cc65 always puts a line in front. `.export` makes a name visible for others, and `.import` asks for a name from others:

@list 0x0037_kernel/kernel.s | .import _g_shot_xs | .export _KernelDraw

## The contract

The C code and the kernel share some variables. C writes them before the picture, and the kernel only reads them. This is like a letter: you put in what you want, and the kernel draws it.

| Variable | What it says |
| `g_room_first` | Which walls |
| `g_keeper_x`, `g_keeper_y` | Where the keeper stands |
| `g_keeper_art` | The picture of the keeper |
| `g_item_shown_x`, `g_item_shown_y` | Where the second sprite stands |
| `g_item_shown_art` | Where its picture begins in the table `g_item_art` |
| `g_shot_xs`, `g_shot_ys` | Where both shots are |
| `g_item_held`, `g_item_floor_color` | Which item to show in the floor, and its color |

From now on you can forget how the picture is made. You change some boxes, and the screen changes. In our program the function `SetScene` fills in the letter:

@list 0x0037_kernel/main.c | static void SetScene(void) { | }

`ITEM_KEY << 3` is 3 times 8: each picture has 8 bytes, so the key begins at place 24.

## Rows of two lines

Even in assembly 76 cycles are not enough for everything. So the kernel does the same as in your other games: one [[row]] is **two** lines. In the first line it changes the walls and shows the sprites. In the second it does the shots and works out the next sprites. So the screen has 96 rows for us, and `y` goes from 0 to 95.

@shot scanline.svg | One line of the TV: 68 clocks of darkness, then 160 pixels. | 90

## Where is x?

You have seen this in {ch:place}. You cannot tell the TIA: put the sprite at column 76. There is only `RESP0`, which means: put it **here, where the beam is now**. So the kernel must wait for the right moment:

@list 0x0037_kernel/kernel.s | PlaceSprite: | rts

The loop `PlaceSprite_Divide` takes 5 cycles for each round. In this time the beam moves 15 pixels. So the program subtracts 15 from the column until nothing is left. The more rounds, the further the beam has moved. The rest is at most 14 pixels, and `HMP0` moves the sprite by a few pixels to the left or right.

It is one of the most beautiful tricks of the Atari. Go through it once more, slowly.

## The numbers behind the lines

Many lines in `kernel.s` have a number in the comment, such as `(cycle 22, before 28)`. It is the cycle at which this line is done, and the last moment at which it would still be right. Somebody has counted all of them by hand. If you add one step in the wrong place, a wall gets a hole.

You find all lines of the kernel below, one by one.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 55 -Run
```

You see the keeper, a key of brass and two small dashes. The yellow dash is the blast. It has the color of the keeper, because missile 0 always shares its color with player 0. The other one has the color of the key, for the same reason.

## Break it on purpose

Change `g_item_shown_art = ITEM_KEY << 3;` to `ITEM_KEY * 8 + 4`. Then the picture starts in the middle of the key.

Then open `kernel.s`, and find the line `and #7` in `_KernelDraw`. Write five lines with `nop` in front of it. `nop` means _no operation_: do nothing for 2 cycles.

### What happened

The frame check stops the build: frames with 263 lines. Ten cycles of doing nothing were too many. One row did not fit into its two lines any more, the next `WSYNC` came too late, and it waited for a whole extra line.

This is what the numbers in the comments are for.

## Hack it

The size of the keeper is `20`. The last three bits choose the width, and 5 means *twice as wide*:

@hack keeper.c: TIA.nusiz0 = SIZE_KEEPER; | A9 20 | A9 25

A wide keeper. The program still believes that the keeper is 8 pixels wide. Remember that in two weeks, when the walls come.

## What you learned

- The TIA has two sprites, two missiles and a ball. It knows only the current line.
- The drawing loop is called the kernel. It is in assembly, because every cycle counts.
- C and assembly share functions and variables. In assembly their names begin with `_`.
- To draw something, you only change the variables that the kernel reads.
- A sprite is placed by waiting for the beam.

## Your turn

### Fill in the letter

What must you write into which variables to show the foghorn (number 1) at column 20 and row 30?

### Rounds

How many rounds does the loop `PlaceSprite_Divide` make for column 47? Subtract 15 until you are below 0, and count.

### The falling key

Let the key fall slowly from the top to the bottom, again and again.

### Your own hero

Draw a robot, a cat or yourself in 8 times 8 squares, and put it into `g_keeper_art`.

## Review

1. How wide is a sprite?
2. Why is the kernel written in assembly?
3. What is the name of the C function `KernelDraw` in assembly?
4. How many lines has one row of our kernel?
5. What does writing to `RESP0` do?

## Answers

**1.** `g_item_shown_x = 20`, `g_item_shown_y = 30` and `g_item_shown_art = 1 << 3`, which is 8. The color goes into `TIA.colup1`.

**2.** 47, 32, 17, 2, -13: four rounds.

**3.** A variable for the row, which grows in every frame. Row 80 is the last one above the floor.

@solution 0x0037_kernel/fall

**4.** For example this robot:

@dots 3C 5A 7E 18 FF BD 24 66

@solution 0x0037_kernel/robot

**Review**

1. 8 pixels.
2. It has only 76 cycles for each line, and the C code is too slow for that.
3. `_KernelDraw`
4. Two.
5. It puts the first sprite at the place where the beam is now.

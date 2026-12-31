---
key: runner
title: The Runner
week: Vault Chase 2: The Runner
line: Four directions, four numbers
covers: a direction as a number, tables for steps, a sprite that looks to the other side, and going around the edge
goals:
- store a direction as a number from 0 to 3
- move with two small tables
- mirror a sprite with one bit
- explain why the kernel works one line ahead
---
@shots ch36 | The runner is in the maze. | Out on one side, and back in on the other. | Right through the walls. They do not stop anybody yet.

The vault is open. This week you go in, and you run right through the walls. The walls come next week: one thing at a time.

## Pushed once, runs on

In Star Catch, the catcher stopped when you let go. In a maze, that is no fun: your thumb would hurt after one minute. So the runner keeps on running. The joystick only changes the direction.

For this the program must **remember** the direction. It is a number:

| Number | Direction | Name |
| 0 | up | `GO_UP` |
| 1 | right | `GO_RIGHT` |
| 2 | down | `GO_DOWN` |
| 3 | left | `GO_LEFT` |

They go around like the hands of a clock. Next week this order will be very useful.

## Tables in place of questions

What is a step to the left? Column - 1, row + 0. You could write four times `if`. Two small tables are better:

```plain
g_step_xs[] = {0, 1, 0, 255};
g_step_ys[] = {255, 0, 1, 0};
```

And one step in **any** direction is just two lines:

```plain
g_walk_x += g_step_xs[g_walk_way];
g_walk_y += g_step_ys[g_walk_way];
```

## One function for all

`MazeWalk` does not know who is walking. It takes what is in `g_walk_x`, `g_walk_y` and `g_walk_way`. The runner puts its numbers there, calls the function, and takes them back. In four weeks the guards will do the same, with the same code.

## The program

@all

## How it works

**The joystick.** `RunnerReadStick` asks four times, once for each direction. The table `g_stick_bits` has the bit for each one. If nothing is pressed, nothing changes, so the runner runs on.

**Left and right.** There is only one picture, and it looks to the right. The TIA can mirror a sprite: write 8 to `REFP0`. That saves 8 bytes for each picture.

**The kernel works ahead.** The left edge of the picture is only a few cycles after the start of a line. There is no time to find the picture of the runner and to write three walls. So the kernel finds the picture in the line **before**, keeps it in the register A, and only writes it down at the start of the next line: `sta GRP0`, 3 cycles.

**Rows and pictures.** `row - g_runner_y` is the row inside the picture. Is it 0 to 7? Then the runner is here. If the runner is further down, the result is below 0, so it is a very big number for a byte. So one single question is enough for both cases.

## Run it

```term
> .\book\build_chapter.ps1 36 -Run
```

Push once in each direction. Run out on the left. You come back on the right.

## Break it on purpose

In `RunnerUpdate`, remove the two lines with `if (g_walk_y > LOWEST)`. Then run down.

### What happened

The runner leaves the maze at the bottom, and is gone. You wait. After three seconds it comes back in at the top. Where was it? The row is a byte, and it went on counting: 81, 82, 83, up to 255, and then 0. The kernel only draws the rows 0 to 87. The runner has run through more than a hundred rows that do not exist.

To the side, `MazeWalk` takes care of the edge. Up and down, somebody else has to do it.

## Hack it

A step to the right is 1. Make it 2:

@hack g_step_xs+1 | 01 | 02

To the right you now run twice as fast as to the left.

## What you learned

- A direction can be a number from 0 to 3.
- Two tables turn a direction into a step.
- One function can move everybody.
- The TIA can mirror a sprite.
- A kernel gets things ready one line before.

## Your turn

### Which way?

`g_walk_way` is 2. Which numbers do the two tables give?

### Fast shoes

Let the runner go two pixels in each step, in all four directions. Only two tables change.

### A slant

How could the tables look if there were also the four slanted directions? How many numbers would each one have?

## Review

1. Why does the runner go on when you let go of the joystick?
2. What does 255 do in the tables?
3. Which register mirrors sprite 0?
4. Why is there only one picture for left and right?

## Answers

**1.** 0 and 1: the column stays, and the row grows. The runner goes down.

**2.** 254 is a step of -2:

@solution 0x0024_runner/fast

**3.** Eight numbers each. Going around like a clock: columns `{0, 1, 1, 1, 0, 255, 255, 255}`, rows `{255, 255, 0, 1, 1, 1, 0, 255}`.

**Review**

1. The program keeps the direction. The joystick only changes it.
2. It takes 1 away.
3. `REFP0`.
4. The TIA mirrors it. That saves room in the cartridge.

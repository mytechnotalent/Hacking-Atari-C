---
key: walls
title: Walls
week: Walls: Ask Before You Walk
line: From a pixel to a bit in a table
covers: finding the wall at any place of the screen, shifts that turn pixels into blocks, checking the corners of the keeper, and sliding along walls
goals:
- find the block of the playfield for a pixel
- find the right bit in a table
- stop the keeper at a wall
- explain why the keeper slides along walls
---
@shots ch57 | The start. | The rock holds. The keeper cannot go further to the left. | The same is true for the big stone in the middle.

## Look before you step

In {ch:stop} the runner asked the maze before each step. Here we need the same, but a room is drawn with other tables, and the keeper can stand anywhere, not only in a cell.

The TIA can tell you if two things have touched. But then it is too late: the keeper already stands in the rock. It is better to ask **before** the step: is the place free?

The answer is in the tables with the walls, because the picture and the question use the same numbers. So the walls that you see are always the walls that you feel.

## From a pixel to a bit

@list 0x0039_walls/room.c | unsigned char RoomIsWall(void) { | }

You put a place into `g_room_probe_x` and `g_room_probe_y`, and the function says if there is a wall. Step by step:

1. **Which block?** A block is 4 pixels wide, so the column is `x >> 2`. That gives 0 to 39.
2. **Which band?** A band is 8 rows high, so the band is `y >> 3`. That gives 0 to 11.
3. **The extra wall.** In some rooms the ball closes one side. It is not in the tables, so there are two extra questions.
4. **Which room?** `g_room_first` is added, and now `band` is a place in the big table.
5. **The mirror.** Blocks 20 to 39 are the mirror image. `39 - column` brings them back into the left half.
6. **Which register?** Blocks 0 to 3 are in PF0, 4 to 11 in PF1, and 12 to 19 in PF2.
7. **Which bit?** The table `g_column_bits` has the right mask for each block, with all the strange directions.

@list 0x0039_walls/room.c | static const unsigned char g_column_bits[HALF_COLUMNS] = { | 0x02

Compare the first four numbers with the picture in {ch:room}: `0x10, 0x20, 0x40, 0x80`. PF0 is backwards, and it begins at bit 4.

::: deeper
Could you work out the mask with shifts? Yes, but a shift by a variable needs a loop, and the directions change twice. The table costs 20 bytes and answers at once. This is rule 4 from {ch:compiler}.
:::

An example: pixel 50 and row 26. The block is 50 >> 2 = 12, the band is 26 >> 3 = 3. Block 12 is in PF2. In the Rocks, band 3 of PF2 is `0x00`. So the place is free.

## The keeper is not a point

The keeper is 8 pixels wide and 8 rows high. For a step to the right we must ask at the right side. Is one question enough? The keeper could stand between two bands. Then the head could be free, and the feet stand before a wall. So we ask twice, at the top and at the bottom:

@list 0x0039_walls/keeper.c | static unsigned char IsColumnFree(unsigned char x) { | }

Two corners are enough, because no wall is thin enough to hide between them. A band is 8 rows high, and every wall is at least two blocks wide, which makes 8 pixels. The keeper is not bigger than that. The program `pack_rooms.py` does not accept a thinner wall.

For the step to the left, we ask at `g_keeper_x - 1`. For the step to the right, we ask at `g_keeper_x + KEEPER_WIDTH`, one pixel **behind** the right side:

@list 0x0039_walls/keeper.c | static void WalkSideways(void) { | }

The question uses `&&`. If the keeper is at the edge, C does not even ask for the wall.

## Sliding

Push the stick to the left and up while you stand at a rock. The keeper slides upwards along the rock. It feels right, and nobody had to program it. It happens because both directions are asked **one after the other**. If left is blocked, up can still be free.

Many first games check both together. Then the player sticks to every wall like glue.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 57 -Run
```

## Break it on purpose

Ask at the wrong place. In the step to the right, write `g_keeper_x + 1` instead of `g_keeper_x + KEEPER_WIDTH`.

### What happened

To the left everything is fine. But to the right the keeper walks into the rock, up to the left shoulder. The program asked about the **left** side of the keeper. The keeper does not feel a wall with the right side any more.

If something works in one direction and not in the other, look for a forgotten width or height. This tip works for every game, on every machine.

## Hack it

Look at the table `g_column_bits`. What happens if all masks are 0? Then `&` always gives 0, and 0 means *free*:

@hack g_column_bits | 10 20 40 80 80 40 20 10 08 04 02 01 01 02 04 08 10 20 40 80 | 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00

You see the walls, but the keeper walks through them like a ghost. Cheats for old games did exactly this: they did not change the picture, they changed the **question**.

## What you learned

- Ask before the step, not after it.
- Shifts turn pixels into blocks and rows into bands.
- The picture and the question use the same table.
- For each step, two corners of the keeper are checked.
- One direction after the other makes the keeper slide.

## Your turn

### Find the block

In which block and band is pixel 30, row 50? In which register is this block? And pixel 130?

### Which corners?

The keeper wants to go down. Which two places must be asked, if `x` is 76 and `y` is 68?

### Why not less?

A friend asks only at the middle of the right side. Where does this go wrong?

### The ghost

While the button is pressed, the keeper can walk through walls. Good for testing!

## Review

1. Why do we not use the collisions of the TIA?
2. What does `x >> 2` have to do with walls?
3. What does `39 - column` do?
4. Why are two questions needed for one step?
5. Why does the keeper slide along walls?

## Answers

**1.** Pixel 30 is in block 7, and row 50 is in band 6. Block 7 is in PF1. Pixel 130 is in block 32. The mirror makes 39 - 32 = 7, so it is the same bit.

**2.** The row below the keeper is 68 + 8 = 76. The columns are 76 and 76 + 7 = 83.

**3.** If the keeper stands half behind a corner, the middle can be free while the head or the feet run into the wall.

**4.** Both questions get an early way out:

@solution 0x0039_walls/ghost

**Review**

1. They tell us only when it is too late.
2. A block is 4 pixels wide, so it gives the number of the block.
3. It brings the right half back to the left half, because the room is a mirror.
4. The keeper has a top and a bottom corner on each side.
5. Left and right are checked separately from up and down.

---
key: blocks
title: Walls of blocks
week: Walls of Blocks: The Playfield
line: Twenty bits for half a line
covers: the playfield with its three registers and their strange order, the mirror, and drawing a picture from three tables
goals:
- say what the playfield is
- turn a row of blocks into three bytes
- draw walls from tables in the ROM
- explain what the mirror does
---
@shot ch17.png | Walls, and maybe a face. | 70

A maze needs walls. This week you draw with big blocks.

## Twenty blocks

The TIA has a pattern of blocks for each line, the [[playfield]]. It has 20 bits for the left half of the line. Each bit is a block that is 4 pixels wide.

The right half has no bits of its own. The TIA draws the left half again, either the same or as a mirror image. We take the mirror. Bit 0 of `TIA.ctrlpf` switches it on.

@shot playfield.svg | Three registers, and three different directions. | 90

The 20 bits are in three places, and their order is, let us say, historic:

| Register | Bits | Direction |
| `TIA.pf0` | only 4, bit 4 to bit 7 | backwards |
| `TIA.pf1` | 8 | normal: bit 7 is at the left |
| `TIA.pf2` | 8 | backwards: bit 0 is at the left |

Nobody planned this for you. It saved a few wires in the chip.

## From a drawing to bytes

Take the row with the mouth: an outer wall, and the lower lip. As blocks it looks like this:

```plain
#... ....#### ########
pf0  pf1      pf2
```

- `pf0`: only the first block is on. Backwards, that is bit 4, so `0x10`.
- `pf1`: the last four blocks are on: `00001111`, so `0x0F`.
- `pf2`: all eight blocks are on: `0xFF`.

Look for these three numbers in the tables. They are all at place 8, because the tables count the rows from 0.

## The program

Three tables hold the walls: one for each register, with a byte for each of the 11 rows. Each row is 16 scanlines high.

@all

## How it works

`DrawRow` waits for a new line. Then it stores the three bytes of its row, as fast as it can, because the beam is already on its way. After that it only waits for the other 15 lines. The playfield stays as it is until somebody changes it.

`DrawWalls` goes through all rows, and at the end it clears the three registers. Else the last row would go on down to the edge of the screen.

## Run it

```term
> .\book\build_chapter.ps1 17 -Run
```

## Break it on purpose

Remove the line `TIA.ctrlpf = MIRROR;`.

::: predict
What happens to the right half?
:::

### What happened

The left half is **repeated**, not mirrored. The outer wall of the right side is now in the middle of the screen, and the mouth is broken. For a skyline this can be nice. For a maze we want the mirror.

## Hack it

The eyes are in the table `g_pf1`. Give the face sleepy eyes: take away the uppermost row of them:

@hack g_pf1+2 | 18 | 00

## What you learned

- The playfield has 20 blocks for half a line, in three registers.
- PF0 and PF2 are backwards, and PF1 is normal.
- The right half is a copy or a mirror image.
- A drawing becomes a table, and a small loop draws it.

## Your turn

### Three bytes

Which bytes make this row? `##.. ##....## ........`

### A door

Open the outer wall at the left and the right side, in row 5. A tunnel for a maze!

### A picture of your own

Draw a picture with 11 rows and 20 blocks on squared paper. Turn it into the three tables.

## Review

1. How wide is one block of the playfield?
2. Which register has only four bits?
3. Which bit of `TIA.pf2` is at the left?
4. Why does `DrawWalls` clear the registers at the end?

## Answers

**1.** `pf0` is backwards, and its first two blocks are bits 4 and 5: `0x30`. `pf1` is `11000011`: `0xC3`. `pf2` is `0x00`.

**2.** Row 5 of `g_pf0` becomes 0. Because of the mirror, both sides are open:

@solution 0x0011_walls/door

**3.** There are as many answers as readers. Check the outer wall first. If one block is at the wrong place, you have probably read PF0 or PF2 in the wrong direction.

**Review**

1. 4 pixels.
2. `TIA.pf0`.
3. Bit 0.
4. Else the last row would be drawn again in all lines below.

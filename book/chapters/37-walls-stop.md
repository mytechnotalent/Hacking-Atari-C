---
key: stop
title: Walls That Stop You
week: Vault Chase 3: Walls and Wishes
line: Ask before you walk
covers: from a pixel to a cell, finding a bit in the maze, turning only at cells, and remembering what the player wants
goals:
- find the cell in which somebody stands
- look up a wall in the bytes of the maze
- explain why a turn is only possible exactly on a cell
- remember the wish of the player until it fits
---
@shots ch37 | The start. | The wall holds. Here the way to the right ends. | Around the corner and up to the top.

The runner still goes through walls. Now it has to **ask** first: is the next cell open?

## In which cell am I?

A cell is 8 pixels wide. So the number of the cell is the column divided by 8. And dividing by 8 is a shift by 3 places:

```plain
g_cell = g_walk_x >> 3;
```

Column 72 is cell 9. The next cell to the right is cell 9 + 1. The tables with the steps know how much to add.

## Is it a wall?

Now we need the right bit. The cell 0 and 1 are in `PF0`, 2 to 5 in `PF1`, and 6 to 9 in `PF2`. A small table, `g_cell_bits`, has the two bits for each cell. `&` keeps only them. Is the result 0? Then the way is open.

And the right half? It is a mirror. Cell 10 is the same as cell 9, cell 11 the same as 8, cell 19 the same as 0. So `19 - cell` does it.

The best thing about this: the walls that you **see** and the walls that **stop** you are the same bytes. They can never be different.

## Turning

Look at this place. The runner comes from below and wants to go left:

```plain
. . . .
# # . #        it can turn only when it is
# # R #        exactly in the row of the opening
```

If it turned one pixel too early, it would stand half in the wall. So it may turn only if column **and** row can be divided by 8. For that, the last three bits must be 0:

```plain
!((g_walk_x | g_walk_y) & 7)
```

`|` puts both numbers on top of each other. If one of them has a bit there, it shows.

## The wish

You will never push the joystick at exactly the right pixel. Nobody can. So the program remembers your **wish**. You push a little early, the runner goes on, and at the next opening it turns. This makes the difference between a game that feels bad and one that feels good.

## The program

@all

## How it works

`FindWay` decides in three steps:

1. Not on a cell? Then go on. Only turning **around** is always possible.
2. On a cell, and the way of your wish is open? Take it.
3. If not, go on in the old direction. If there is a wall, too, stand still.

**Turning around with one sign.** 0 is up and 2 is down. 1 is right and 3 is left. The opposite is always `^ 2`, because `^` flips one bit. This is why the directions go around like a clock.

**On a slant.** Often you press two directions at once, such as up and left. `RunnerReadStick` prefers the one that is **not** your way. So you turn at the corner, which is what you wanted.

## Run it

```term
> .\book\build_chapter.ps1 37 -Run
```

Push early, before the corner comes. The runner remembers it. Then take the tunnel in the middle.

## Break it on purpose

In `MazeIsOnCell`, forget the row: `return !((g_walk_x) & (CELL - 1));`. Then run up through a gap, and push to the left or to the right.

### What happened

The runner turns too early. It walks along with its feet inside the wall. The program only looked at the column, and it was right. The row is somewhere between two lines. A question that is only half asked gets a wrong answer.

## Hack it

Become a ghost! The table `g_cell_bits` says which bits are a wall. Without bits there are no walls:

@hack g_cell_bits+0 | 30 C0 C0 30 0C 03 03 0C 30 C0 | 00 00 00 00 00 00 00 00 00 00

You see the walls, but you go right through them. Only what you see is left, and not what stops you.

## What you learned

- Column divided by 8 is the cell.
- The picture of the maze is also the map for the program.
- Turn only exactly on a cell.
- Remember what the player wants until it is possible.

## Your turn

### Which cell?

The runner is in column 104. Which cell is it? And which cell of the left half has the same bits?

### Break through

Tear down the first pillar in the second line from the top. The other pillars stay.

### Four times

What would be different if the runner had no wish, and the program only asked what is pressed right now?

## Review

1. How do you get the cell from a column?
2. Why is `19 - cell` the same wall?
3. What does `^ 2` do with a direction?
4. Where can the runner turn around?

## Answers

**1.** 104 / 8 is 13. 19 - 13 = 6, so cell 6.

**2.** The pillar is the first cell of `PF1`, in the third number. `0xCC` becomes `0x0C`:

@solution 0x0025_walls-stop/door

The same pillar on the right side is gone, too. It is the mirror image.

**3.** You would have to push in exactly the one frame in which the runner is on a cell. That is one sixtieth of a second.

**Review**

1. Divide by 8, or shift by 3 places.
2. The right half is the mirror of the left one.
3. It turns it around.
4. Everywhere.

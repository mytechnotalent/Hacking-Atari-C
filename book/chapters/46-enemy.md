---
key: enemy
title: One Enemy
week: Sky Swarm 3: The First Enemy
line: First one, then eighteen
covers: a kernel in three parts, placing a sprite in the middle of the picture, and testing one thing before you build many
goals:
- divide a kernel into parts
- place a sprite between two rows
- keep the number of rows right
- begin with one before you build many
---
@shots ch46 | A moth. It does not know yet what is coming. | The shot is on its way. | The shot flies on, and the moth does not care. Not yet.

Eighteen enemies are the goal. A good programmer builds **one** first. If one works, eighteen are only a loop.

## Three parts

The picture of the sky now has three parts:

| Part | What it does | Rows |
| The gap | Nothing but the shot | `g_sky_gap` and one more |
| The enemy | Places the sprite, moves it, draws it | 6 |
| The ground part | The ship, up to row 87 | the rest |

All three parts begin each row with `RowTop`. So the shot flies through all of them, and nobody has to think about it.

If the gap is bigger, the enemy is lower. This is how the swarm will come down later: only one number changes.

## Six rows for four

The picture of an enemy has 8 lines, so 4 rows. Why does it need 6?

1. In the first row, the sprite is placed.
2. In the second row, it gets its fine move.
3. Only then can it be drawn.

You cannot place a sprite and draw it in the same line. The time that placing takes **is** the way of the beam.

## The program

@all

## How it works

**Two lines of the picture in one row.** An enemy is more finely drawn than the ship: each scanline has its own line of the picture. `RowTop` writes the first one, which was ready in `KERNEL_PICTURE`. Then `DrawEnemy` writes the second one, and gets the next one ready.

**The rows must be right.** X counts all rows. The last part runs until X is 88. So the picture always has the same height, no matter how big the gap is.

**The enemy** only flies to the right, and begins again at the left. That is enough for a test.

## Run it

```term
> .\book\build_chapter.ps1 46 -Run
```

Shoot at it. The shot flies right through. That is right for now.

## Break it on purpose

In `SwarmInit`, write `g_sky_gap = 100;`.

### What happened

```plain
FAILED holding button, 119 of 120 frames are wrong, such as 774.00 lines.
```

The gap alone is longer than the whole sky. When the last part begins, X is already more than 88. It waits for exactly 88, and so it counts on: up to 255, then 0, and then up to 88. This picture has 774 lines in place of 262, and the television loses it.

Remember: a loop that waits for **exactly** one number must be sure that this number still comes.

## Hack it

The gap is 20, `14`. Let the enemy fly low:

@hack swarm.c: g_sky_gap = 20; | A9 14 | A9 32

## What you learned

- Build one before you build many.
- A kernel can have parts, one below the other.
- Placing a sprite takes a line of its own.
- The number of rows must always be the same.

## Your turn

### Count

The gap is 20. In which row does the first line of the enemy appear? Remember the two rows for placing it.

### The other way

Let the enemy fly to the left.

### Why not in C?

Why is `DrawEnemy` in the file `kernel.s` and not in `swarm.c`?

## Review

1. Which three parts does the sky have?
2. Why does an enemy need two rows more than its picture?
3. What does every row begin with?
4. How do you move the enemy down?

## Answers

**1.** The gap has 21 rows, 1 to 21. The next two are for placing. So the picture begins in row 24.

**2.** Ask before you subtract, as with the shot:

@solution 0x002e_enemy/back

**3.** Every scanline must be ready in time. C is too slow for that.

**Review**

1. The gap, the enemy and the part with the ship.
2. One row places it, and one moves it.
3. With `RowTop`. It shows the shot.
4. Make the gap bigger.

---
key: swarm
title: Eighteen at Once
week: Sky Swarm 4: The Swarm
line: One sprite, eighteen enemies
covers: three copies of a sprite, six lanes, a byte that says who is still there, and tables that turn this byte into a picture
goals:
- show eighteen enemies with one sprite
- store who is still there in three bits
- turn these bits into copies and columns with tables
- find the lowest enemy
---
@shots ch47 | Eighteen enemies, and only one sprite. | You can fly and shoot. They stand still and look at you.

This is the biggest trick in the whole book. The TIA has two sprites, and one is your ship. The other one has to be eighteen enemies.

## 3 times 6

You know both tricks already:

1. **Three copies side by side.** The TIA can draw a sprite three times in a line, with gaps ({ch:banner}).
2. **Six lanes one below the other.** After each lane, the sprite is free again ({ch:things}).

3 times 6 is 18. That is all!

## Who is still there?

When you hit one, a hole must appear. So each lane has a number with three bits:

```plain
bit 0 = left, bit 1 = middle, bit 2 = right

111 = 7    all three
101 = 5    a hole in the middle
100 = 4    only the right one
000 = 0    nobody
```

Eight values for all cases. But how does the TIA draw them?

| Value | Who | Copies, for `NUSIZ1` | Starts at |
| 1 | left | 0: only one | + 0 |
| 2 | middle | 0: only one | + 32 |
| 3 | left, middle | 2: two | + 0 |
| 4 | right | 0: only one | + 64 |
| 5 | left, right | 4: two, far apart | + 0 |
| 6 | middle, right | 2: two | + 32 |
| 7 | all | 6: three | + 0 |

The TIA has exactly the kinds of copies that we need. So two tables with 8 numbers each do everything: `g_lane_sizes` and `g_lane_shifts`. There is no `if` for all these cases, and in a kernel this is worth gold.

## The program

@all

## How it works

**DrawLanes** is `DrawEnemy` from last week in a loop. After each lane, `inc KERNEL_LANE` goes on to the next one, and `FindPlace` works out its column.

**Lane 0** lies above the swarm. It stays empty for now. The saucer will fly there in {ch:saucer}. So `DrawLanes` is called twice: first for lane 0 only, then the gap comes, then lanes 1 to 6.

**Where does the swarm end?** If the lowest lane is empty, the kernel need not draw it. `FindEnd` looks from the bottom up for the first lane with somebody in it. This also matters for the rules: only a lane with enemies can land.

**Three kinds.** Moths, beetles, squids: each lane takes its picture and its color from a table.

## Run it

```term
> .\book\build_chapter.ps1 47 -Run
```

They stand still and look at you.

## Break it on purpose

In `SwarmInit`, write `g_swarm_x = 100;`.

### What happened

The right column has left the screen and stands at the **left** edge now. The third copy begins 64 pixels to the right: 100 + 64 = 164, and the screen ends at 160. For the TIA, the line is a ring. What goes out on the right comes in on the left.

So the swarm must turn around early enough. That is for next week.

## Hack it

New colors for the whole swarm, two lanes each:

@hack g_lane_colors+1 | 5A 5A 2A 2A CA CA | 46 46 1E 1E 9C 9C

## What you learned

- Copies side by side, lanes one below the other: many things from one sprite.
- Three bits say who is still there.
- Tables turn bits into a picture, without any question.
- For the TIA, a line is a ring.

## Your turn

### Read the bits

A lane has the value 6. Who is there?

### A pattern

Let the swarm begin like a chessboard: two enemies, then one, then two. Remember to change the number of enemies, too.

### Four in a row?

Why can this swarm not have four enemies side by side?

## Review

1. How do eighteen enemies come from one sprite?
2. What does the value 5 mean?
3. What does `g_lane_shifts` hold?
4. What does `FindEnd` do?

## Answers

**1.** 6 is `110`: the middle one and the right one.

**2.** 5 is left and right, 2 is only the middle:

@solution 0x002f_swarm/chess

**3.** The TIA can make three copies at most.

**Review**

1. Three copies in a line, in six lanes.
2. Left and right are there, and the middle is empty.
3. How far the first enemy is from the first column.
4. It finds the lowest lane with an enemy.

---
key: swarm-hits
title: Hit!
week: Sky Swarm 6: Hits and Points
line: Which one was it?
covers: from a touch to one enemy, dividing a place into lane and column, removing one bit, a small burst, and the end of a wave
goals:
- find out which of eighteen enemies was hit
- remove one bit from a number
- show a burst without a new sprite
- notice when the last one is gone
---
@shots ch49 | One is gone, and the next shot is on its way. | Hit! The shot bursts into a flash. | Big holes in the swarm. Now there is a way through.

The shot flies through all enemies. This week it stops doing that.

## Who was it?

The TIA says: *missile 0 touches sprite 1*. But sprite 1 is eighteen enemies! The chip cannot know which one. So we have to work it out ourselves, from the place of the shot.

**The lane.** The first lane of the swarm begins below the gap. Each lane is 6 rows high. So we take away 6 again and again, and count how often it goes:

```plain
row below the start of the swarm: 20
20 - 6 = 14     lane 2
14 - 6 = 8      lane 3
 8 - 6 = 2      lane 4, and stop
```

**The column.** The columns are 32 pixels apart. Dividing by 32 is a shift by 5 places. That is why we chose 32.

You did the same in {ch:stop}: from a pixel to a cell. In games you need this all the time.

## Take one out

Each lane has three bits. `g_column_bits` gives the right one, and `^` flips it. 7 becomes 5, and there is a hole. The kernel draws it from the next frame on. We do not have to tell anybody.

## The program

@all

## How it works

**A burst for free.** The shot gets four times as wide for 6 frames, and stands still. It looks like a small explosion, and it needs no picture. Nobody can shoot in this time. So a hit costs you a tenth of a second.

**The points.** The higher the lane, the more points: 10, 20, 30. It is harder to hit the ones at the top.

**A second check.** `if (g_lanes[g_lane] & enemy)` asks if there really is somebody. Without this, a touch at the very edge could remove an enemy that is not there. With `^` it would even come **back**!

**All gone?** `g_swarm_count` goes down with each hit. At 0 comes a new swarm.

## Run it

```term
> .\book\build_chapter.ps1 49 -Run
```

Make a hole in the middle, and then shoot through it.

## Break it on purpose

In `TakeEnemy`, remove the line `--g_swarm_count;`.

### What happened

At first everything looks right. But the swarm does not get faster. You hit the last one, and then you are alone in an empty sky, forever. The program still believes in 18 enemies.

One number is used in two places here, for the speed and for the end of the wave. If it is wrong, two things are wrong that seem to have nothing to do with each other.

## Hack it

The points of the lanes 1 to 6 are in a table. 90 for everybody!

@hack g_points+1 | 30 30 20 20 10 10 | 90 90 90 90 90 90

## What you learned

- The TIA says that there was a touch. The program finds out who it was.
- Taking away again and again is a division.
- `^` flips one bit, and the enemy is gone.
- Check before you flip.

## Your turn

### Work it out

The shot is 37 pixels to the right of the first column. Which column is it? Add the 8 pixels of `COLUMN_ROOM` first.

### An arrow of steel

Let the shot fly on after a hit, so it can hit a whole column. You only have to remove one line.

### How many points?

How many points are in one whole swarm?

## Review

1. Why does the TIA not know which enemy was hit?
2. How does the program find the lane?
3. What does `^` do here?
4. Why is the distance between the columns 32?

## Answers

**1.** 37 + 8 is 45. 45 / 32 is 1, so it is the middle column.

**2.** Without `ShipBurst();` the shot does not stop:

@solution 0x0031_hits/strong

It is much too easy now. A limit often makes a game better.

**3.** 6 times 30, 6 times 20 and 6 times 10: 360.

**Review**

1. All of them are the same sprite.
2. It takes away 6 rows again and again, and counts.
3. It flips the bit of the enemy, so it is gone.
4. Dividing by 32 is only a shift.

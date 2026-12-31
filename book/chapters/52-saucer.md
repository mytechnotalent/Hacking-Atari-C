---
key: saucer
title: The Red Saucer
week: Sky Swarm 9: A Surprise
line: Every now and then something special
covers: using the empty lane, a clock that hangs on the swarm, telling two targets apart by their row, and points as a temptation
goals:
- add something new without changing the kernel
- let something come now and then
- tell two targets apart that are the same sprite
- explain why a game needs temptations
---
@shots ch52 | The red saucer comes. | It flies high above the swarm. | Hit! The saucer is gone, and you have 50 points more.

You aim at the swarm, everything goes well, and then a red saucer flies across the top. 50 points! Do you risk it? This is the moment in which players hold their breath.

## No change in the kernel

Look at `kernel.s` this week: not one line is new. In {ch:swarm} we left lane 0 empty, above the swarm. It has its own column, `g_saucer_x`. So the saucer only needs a 1 in `g_lanes[0]`, and it is there.

This was luck? No, it was a plan. We knew that a saucer would come, and so we built the lane from the beginning.

## When does it come?

`g_pause` counts down from 250. But it does not count in every frame. It only counts while the wings of the swarm are up, so in about half of the frames. After eight seconds or so the saucer comes.

Then `Fly` moves it one pixel in each frame. At the right edge it is gone, and the pause begins again.

## Two targets, one bit

The saucer and the swarm are the same sprite. The TIA says the same for both: *the shot has touched something*. How do we tell them apart?

By the row. Lane 0 ends in row 6. If the shot is that high up **and** the saucer is there, it was the saucer. If not, it was the swarm.

## The program

@all

## How it works

**Lanes and holes.** Remember that a lane has three bits. For the saucer only bit 0 is used: `g_lanes[0] = 1`. One copy, first column.

**Nothing is left behind.** `SaucerInit` is called at the start, at the edge, after a hit, and after each crash. One function for *the saucer is gone*, and four places that use it.

**After a hit** comes the same burst as for the swarm. `ShipBurst` does not care what was hit.

## Run it

```term
> .\book\build_chapter.ps1 52 -Run
```

You must shoot early. The shot needs nearly half a second to the top, and in this time the saucer flies more than 20 pixels.

## Break it on purpose

In `CheckHits`, remove `g_shot_y <= SAUCER_ROWS &&`.

### What happened

It works, as long as there is no saucer. But when it flies, you hit a squid at the bottom, and up there the saucer disappears. You get 50 points, and the squid is still there. The program only asked: *is there a saucer?* It did not ask: *was the shot up there?*

A mistake that shows only when two things come together is easy to miss. Think about such pairs when you test.

## Hack it

The pause is 250, `FA`. Make it 20:

@hack saucer.c: g_pause = SAUCER_PAUSE; | A9 FA | A9 14

One saucer after the other. Is that still exciting? What is rare is worth more.

## What you learned

- Leave room for ideas that come later.
- A slow clock can hang on something that happens anyway.
- The place tells two targets apart.
- A temptation makes a game exciting.

## Your turn

### Aim ahead

The saucer flies 1 pixel in a frame, and the shot needs 25 frames. How many pixels ahead of the saucer do you have to aim?

### From the other side

Let the saucer come from the right.

### Points by chance

In some old games, nobody knew before how many points the saucer would give. How would you do that?

## Review

1. Why is the kernel not changed this week?
2. How does the program know that the saucer was hit?
3. Which lane belongs to the saucer?
4. Why should the saucer not come too often?

## Answers

**1.** 25 pixels.

**2.** Start on the right, count down, and stop at 0:

@solution 0x0034_saucer/left

**3.** For example a table with four numbers and a random place in it: `ScoreAdd(g_saucer_points[Random() & 3]);`. All numbers must be BCD.

**Review**

1. Lane 0 was there from the beginning.
2. By the row of the shot.
3. Lane 0.
4. It would not be special any more.

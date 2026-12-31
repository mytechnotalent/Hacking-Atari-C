---
key: bombs
title: They Shoot Back
week: Sky Swarm 7: Bombs
line: Who drops it, and from where?
covers: the ball of the TIA, two bombs that take turns, choosing a column by chance, the lowest enemy of a column, and a mistake that we made ourselves
goals:
- use the ball as a bomb
- show two bombs with one ball
- find the lowest enemy in a column
- learn why somebody must look at the screen
---
@shots ch50 | The swarm is quiet for a moment. | The small yellow line below the swarm is a bomb. | Only the lowest one of a column drops a bomb.

So far you had nothing to fear. That is over now.

## The last object

The TIA has five movable things. The ship, the swarm and the shot take three of them. For the bombs we take the [[ball]]. It is a small square, too, like a missile.

The ball always has the color of the playfield, `COLUPF`. We have no playfield in this game, but we still have to choose its color. Remember this sentence. It will be important below.

## Two bombs, one ball

There can be two bombs in the air. You know what comes now, from {ch:two-guards}: they take turns. In one frame you see the first one, in the next frame the second one. If there is only one, it is shown all the time and does not flicker.

## Where does it fall from?

1. Roll a column: left, middle or right.
2. Look for the lowest enemy in this column. Only this one has a free way down.
3. Nobody there? Then no bomb this time.

`FindLowest` begins at the bottom lane and goes up until it finds the bit of the column.

## The program

@all

## How it works

**Now and then.** `Random() & BOMB_CHANCE` is 0 only in one of 32 cases. So a new bomb comes after half a second to a second on average, not in a rhythm. You cannot get used to it.

**`||` as a guard.** Look at the question in `TryDrop`. There are three parts. If the first one is true, the others are not even asked. So `SwarmFindBomber`, which takes the most time, only runs if it is really needed.

**One row in each frame.** The bombs are slow. You can always get away, if you look.

Nothing happens yet if a bomb hits you. This comes next week.

## Run it

```term
> .\book\build_chapter.ps1 50 -Run
```

Watch from which enemies the bombs fall.

## Break it on purpose

In `BombClear`, remove the line `TIA.colupf = COLOR_BOMB;`.

### What happened

There are no bombs. Or are there? They fall, they have a column and a row, and in the debugger you can see their numbers. But they are **black on black**.

This is a true story. We wrote this game and forgot this line. Our robot played millions of frames and found no mistake, because it reads the numbers and not the screen. For the robot, the bombs were there. Only when we looked at pictures for this book did we ask: where are the bombs? Players would have been killed by something that they cannot see.

Since then a new test counts each pixel that has the same color as its background. But the best test is still the oldest one: **sit down and look.**

## Hack it

One of 32 becomes one of 4. `1F` becomes `03`:

@hack bomb.c: if (g_ys[bomb] != ROW_HIDDEN || (Random() | 29 1F | 29 03

It is raining bombs.

## What you learned

- The ball is the fifth object of the TIA, in the color of the playfield.
- Two bombs share it in turns.
- Only the lowest enemy of a column can drop a bomb.
- A test finds only what it looks for.

## Your turn

### How often?

How often does a bomb come, on average, if `BOMB_CHANCE` is `0x07`?

### Faster bombs

Let the bombs fall two rows in each frame.

### Three bombs

What would three bombs look like, with only one ball?

## Review

1. Which color does the ball have?
2. Why does only the lowest enemy drop bombs?
3. When does a bomb not flicker?
4. Why did the robot not find our mistake?

## Answers

**1.** One of 8 tries. Each bomb gets a try in every second frame, so after about 16 frames, if a column with enemies is rolled.

**2.** `Move` adds 2:

@solution 0x0032_bombs/fast

**3.** Each one would be there in only one of three frames. They would flicker a lot and be hard to see. That would not be fair.

**Review**

1. The color of the playfield.
2. The others have somebody below them.
3. If it is the only one in the air.
4. It only read the numbers, and they were right.

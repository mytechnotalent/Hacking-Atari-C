---
key: guard
title: A Guard Goes for a Walk
week: Vault Chase 5: The First Guard
line: It has no plan yet
covers: a second figure in the maze, random turns, why nobody turns back, and two sprites in one kernel line
goals:
- move a second figure with the same functions
- let it choose a way at each corner
- explain why the way back is forbidden
- know what a dead end would do
---
@shots ch39 | The guard. It strolls, and it does not see you. | A little later, in the middle. | It does not care about the runner, or about the coin.

A vault needs a guard. This week it only goes for a walk. Next week it will look for you.

## Old code, new figure

Here you get your reward for {ch:runner}. The functions `MazeWalk`, `MazeIsOnCell` and `MazeIsOpen` do not know who is walking. So the guard only puts its place into `g_walk_x` and `g_walk_y`, and everything works. Walls, tunnel, edges: all for free.

## Which way?

The runner has you. The guard must decide by itself. At each cell it does this:

1. Roll a direction.
2. Is it closed, or does it lead back? Then take the next direction, and ask again.
3. Go.

Why not back? Without this rule, the guard would turn around all the time. It would tremble on one spot and get nowhere. With it, it goes through long ways and looks as if it had a plan. Remember this: a **small rule** can look very clever.

## Half as fast

`GuardUpdate` starts with `if (g_time & 1) return;`. So the guard moves only in every second frame. You are twice as fast. This gives you a chance.

## The program

@all

## How it works

**The next direction.** `(g_walk_way + 1) & 3` counts 0, 1, 2, 3, 0, 1. The `&` brings the 4 back to 0.

**Two sprites at the start of a line.** The kernel must now write two pictures and three walls, all before the beam comes. That is too much! Here helps a register you know from {ch:banner}, `VDELP1`. The picture of the guard is written early, and it **waits** inside the TIA. When `GRP0` is written, both appear in the same moment. One store, two sprites.

**Nothing happens yet** if you touch the guard. The two run right through each other.

::: deeper Dead ends
A guard in a dead end has only one open way: back. But this is forbidden. The loop in `FindWay` would search forever, and the game would freeze. You have two choices: write more code for this case, or never build a dead end. We take the second one. A clear rule for the maze is cheaper than code. Look at the drawing in {ch:maze}: there is no dead end.
:::

## Run it

```term
> .\book\build_chapter.ps1 39 -Run
```

Watch the guard for a minute. Does it look as if it was thinking?

## Break it on purpose

In `FindWay`, remove `^ GO_BACK`, so the line is `unsigned char back = g_walk_way;`.

### What happened

Now the way **straight on** is forbidden, and back is allowed. The guard goes one cell, turns, and comes back. It walks around in its corner and never gets far. It is only one small sign, but the guard looks stupid now.

## Hack it

Take away your advantage. `29 01` asks for the odd frames. `29 00` is never true:

@hack guard.c: if (g_time & 1) | 29 01 | 29 00

Now the guard is as fast as you are.

## What you learned

- Good functions can be used again for new figures.
- A guard chooses at each cell, and never goes back.
- A figure that moves in every second frame is half as fast.
- `VDELP1` lets two sprites appear with one store.

## Your turn

### Count around

`g_walk_way` is 3. What is `(g_walk_way + 1) & 3`?

### A tired guard

Let the guard move only in every fourth frame.

### More than one road

How many ways can the guard choose from, at most, when it comes to a crossing with four roads?

## Review

1. Which functions do the runner and the guard share?
2. Why does the guard not turn back?
3. Why can the maze have no dead end?
4. What does `VDELP1` do?

## Answers

**1.** 3 + 1 is 4, and `4 & 3` is 0. So: up.

**2.** The last **two** bits of the time must be 0:

@solution 0x0027_guard/slow

**3.** Three. It came from the fourth one.

**Review**

1. `MazeWalk`, `MazeIsOnCell` and `MazeIsOpen`.
2. It would tremble on one spot.
3. The guard would find no way, and the loop would never end.
4. The picture of sprite 1 waits until sprite 0 is written.

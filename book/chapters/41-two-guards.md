---
key: two-guards
title: Two Guards, One Sprite
week: Vault Chase 7: The Second Guard
line: Quickly one, quickly the other
covers: flicker, tables for several figures, taking turns, and a second guard with another idea
goals:
- show two guards with only one sprite
- explain where flicker comes from
- keep the numbers of several figures in tables
- give each figure a character of its own
---
@shots ch41 | Now there are two: a red one and a purple one. | They come from two sides. | Caught by the second one.

One guard is not enough. But the TIA has only two sprites, and you are one of them. In Star Catch each lane had its own thing, but guards go wherever they like. Both can be in the same row. What now?

## The trick of the flicker

In frame 0 you draw the red guard. In frame 1 the pink one. In frame 2 the red one again. Each of them is there 30 times in a second. Your eye, and an old television that glows for a moment, put them together.

It flickers a little. This is why the ghosts in many old Atari games flicker. Now you know the reason: **two figures share one sprite.**

## Tables for all

One guard had `g_guard_x`. Two guards have a table: `g_xs[0]` and `g_xs[1]`. The same with the rows and the ways. `g_guard` says whose turn it is.

| Function | What it does |
| `Load` | Takes the numbers of this guard out of the tables |
| `TakeAim`, `Step` | Think and walk, as before |
| `Save` | Puts the numbers back |

So the thinking is written only once. With three guards you would have to change two tables, one number, and the way the turns are counted.

## Two characters

If both did the same, they would soon run one behind the other, and you would have only one enemy. So the second one gets another idea:

- The **red** one always follows you.
- The **pink** one follows you half of the time. In the other half, it goes to the **coin** and waits there. You want to go there, too!

Only `TakeAim` is new for this. Everything else stays the same.

## The program

@all

## How it works

**Whose turn is it?** `g_time & 1` is 0, 1, 0, 1. The guard that is shown is also the one that thinks and walks in this frame. So each one moves in every second frame, as fast as before, and the program never has more to do than for one guard.

**Fair touches.** The TIA only sees who is drawn. A guard that is not shown cannot catch you, but it is back after one frame. Nobody notices.

**When does the pink one change its mind?** `g_time & 0x80` is 0 for 128 frames, then 1 for 128 frames. So it changes about every two seconds.

## Run it

```term
> .\book\build_chapter.ps1 41 -Run
```

Which of the two is more dangerous?

## Break it on purpose

In `GuardShow`, write `g_guard = 1;` in place of `g_guard = g_time & 1;`.

### What happened

The red guard is gone. There is no flicker any more. And the pink one is twice as fast, because now every frame is its turn. You see here that three things hang on one number: who is shown, who thinks, and how fast they are.

## Hack it

Both colors are in one table. Give the guards new clothes:

@hack g_colors+0 | 46 5A | C8 1E

## What you learned

- Two figures can share one sprite, in turns. Then they flicker.
- Tables keep the numbers of several figures.
- Load, work, save: so the code is written only once.
- Another aim makes another character.

## Your turn

### Three guards

How often in one second would each guard be shown if there were three?

### The keeper

Let the pink guard **always** go to the coin.

### A third idea

Invent an aim for a third guard that is neither you nor the coin.

## Review

1. Why do the guards flicker?
2. What does `g_guard` say?
3. Why do both guards need different aims?
4. What do `Load` and `Save` do?

## Answers

**1.** 20 times. That already flickers a lot.

**2.** Take the question about the time out of `TakeAim`:

@solution 0x0029_two-guards/keeper

It walks around the coin all the time, because it can never stand still. The coin is now much harder to get.

**3.** For example: the place **in front of** the runner. Or the tunnel. Or always the other half of the maze from the red one.

**Review**

1. They share one sprite. Each one is shown only in every second frame.
2. Whose turn it is.
3. Or they would run one behind the other.
4. They take the numbers of one guard out of the tables, and put them back.

---
key: catcher
title: Hop!
week: Star Catch 5: Walk and Hop
line: The joystick is fast, a hop is slow
covers: walking with edges, two poses while walking, hopping from lane to lane, and a waiting time between two hops
goals:
- move the catcher in both directions
- stop it at the edges
- make its legs move
- turn a held joystick into single hops
---
@shots ch32 | On the ground, with three lives. | Up in the fourth lane, between the rocks. | Nearly at the top. Nothing can hurt you yet.

Until now you could only watch. Now you take the joystick.

## Two kinds of moving

To the **side**, the catcher walks: one pixel in each frame, as long as you hold the joystick. You did this in {ch:stick}.

**Up and down** it hops, one whole lane at a time. And here comes a problem. You push the joystick up for a moment. For you it is short, but for the program it is ten frames. Ten frames would be ten hops, and the catcher would shoot up to the top.

## Waiting between hops

So the catcher must rest after each hop. `g_hop_wait` is set to 12, and goes down by 1 in each frame. Only when it is 0, the next hop is allowed.

- A short push is one hop.
- If you hold the joystick, there are nearly five hops in a second. A good speed for a game.

You know this pattern: a counter that goes down in each frame. In {ch:digits} it changed a digit, in {ch:title} it let the button sleep. Now it is the rest after a hop.

## The program

@all

## How it works

**Legs.** Look at the last line of `Walk`:

```plain
g_catcher_art = ART_CATCHER + (g_catcher_x & 4) * 2;
```

`g_catcher_x & 4` is 0 for four columns, then 4 for the next four. Times 2 it is 0 or 8, and 8 further is the second pose. So the legs move when the catcher moves, and they stand still when it stands. No counter and no `if`.

**Why the edges are at 4 and 148.** The catcher is 8 pixels wide. 160 - 8 = 152 would be the last column. A few pixels before that it looks better, and there is less room to hide.

**Where nobody can go.** Up is only possible if the lane is not 0. Down is only possible if it is not the ground. If you forget this, 0 - 1 becomes lane 255, which does not exist.

## Run it

```term
> .\book\build_chapter.ps1 32 -Run
```

Hop up to the top and down again. Walk against both edges. Nothing can hurt you yet: you go right through the rocks. Next week that is over.

## Break it on purpose

In `HopTo`, remove the line `g_hop_wait = HOP_TIME;`.

### What happened

A short push, and the catcher is at the top. It has hopped seven times in seven frames, a tenth of a second. You cannot stop in the middle any more.

## Hack it

A tired catcher rests longer. 12 is `0C`, 40 is `28`:

@hack catcher.c: g_hop_wait = HOP_TIME; | A9 0C | A9 28

## What you learned

- A held joystick is seen in every frame.
- A waiting time turns it into single hops.
- One bit of the column chooses the pose of the legs.
- Check the edge before you move.

## Your turn

### Hops in a second

How many hops are there in one second if `HOP_TIME` is 20?

### Running shoes

Let the catcher walk two pixels in a frame. Then think: why must both edges be even numbers now?

### A longer step

The legs move every four columns. How do you change the line so that they move every eight columns?

## Review

1. Why does the catcher rest after a hop?
2. Which value does `g_hop_wait` have when a hop is allowed?
3. What happens if lane 0 is not checked?
4. Why do the legs stand still when the catcher stands still?

## Answers

**1.** Not quite three. After a hop, 20 frames of waiting go by, and then comes the next hop: 21 frames. 60 / 21 is 2.9.

**2.** Only the two steps change:

@solution 0x0020_catcher/fast

The program asks if the column is **exactly** at the edge. The catcher starts at 76 and moves by 2, so it only comes to even columns. If the edge were 149, it would step from 148 to 150, and walk right through.

**3.** Look at the next bit: `g_catcher_x & 8`. It is 0 or 8 already, so you do not need the `* 2`.

**Review**

1. Or a short push would be many hops.
2. 0.
3. The lane becomes 255, and the catcher is gone.
4. The pose comes from the column, and it does not change.

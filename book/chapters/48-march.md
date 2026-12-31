---
key: march
title: The March
week: Sky Swarm 5: Left, Right, Down
line: Step by step, and faster and faster
covers: moving in steps, turning around at the edge, coming down, wings, a rhythm, and speed that comes from the number of enemies
goals:
- move a group in steps
- find the outer columns that still have somebody
- turn around and come down at the edge
- let the number of enemies set the speed
---
@shots ch48 | The march begins. | At the left edge the whole swarm comes lower. | Much lower already. They turn and march to the other side.

Until now the swarm was a picture. This week it becomes a danger.

## Steps, not gliding

The swarm does not glide. It **steps**: two pixels, then a pause. With each step the wings move, and you hear a deep tone. Left, right, left, right. This rhythm is why shooters like this are so exciting.

The pause is the clever part:

```plain
pause = (enemies + 7) / 2
```

With 18 enemies it is 12 frames. With one enemy it is 4. So the swarm gets faster and faster while you hit more and more of them, all by itself. The better you are, the harder it gets.

## The edge

Before each step comes a question: would we go too far?

This is about the **outer enemy that is still there**, not about the swarm. If the whole left column is gone, the swarm can go further to the left. `FindColumns` puts all six lanes on top of each other with `|`. What is left are the columns in which somebody still is. Then the tables from last week tell how far away the outer one is.

At the edge, two things happen: the direction turns around, and the gap grows by 3. The swarm comes down.

## The program

@all

## How it works

**Turning around with a minus.** `g_swarm_move` is 2 or 254. `0 - 2` is 254, and `0 - 254` is 2 again. One line for both directions.

**The wings.** `g_wings` grows by 8 in each step. Its bit 3 is 0, 1, 0, 1, and it chooses the first or the second picture, for all 18 at once.

**Landed?** `g_rows_below` knows the last row of each lane. If the lowest enemy comes too near to the ship, the swarm has landed. For this week, a new swarm just begins at the top. In three weeks it will be the end of the game.

## Run it

```term
> .\book\build_chapter.ps1 48 -Run
```

Do nothing and count how often it turns before it is at the bottom.

## Break it on purpose

In `Step`, remove the line `g_swarm_move = 0 - g_swarm_move;`.

### What happened

The swarm goes to the right edge, and there it falls straight down, three rows with every step. Between two and three seconds later it is at the ground. The program still finds the edge, but it does not turn. So in the next step it is at the edge again, and comes down again.

## Hack it

The pause is made from the number of enemies and 7. Take the 7 away:

@hack swarm.c: g_swarm_wait = (g_swarm_count + 7) >> 1; | 69 07 | 69 00

With 18 enemies you hardly notice it. But the last one now runs like mad.

## What you learned

- Steps with a pause make a rhythm.
- The number of enemies can set the speed.
- Only the enemies that are still there count for the edge.
- `0 - x` turns a direction around.

## Your turn

### The pause

How long is the pause with 9 enemies?

### In a hurry

Let the pause be only half of the number of enemies. Do it in C this time.

### The edge

The left column is gone. How many pixels further can the swarm go to the left?

## Review

1. Why does the swarm get faster?
2. What does `FindColumns` find out?
3. What happens at the edge?
4. How do 18 enemies move their wings at the same time?

## Answers

**1.** (9 + 7) / 2 is 8 frames.

**2.** One line:

@solution 0x0030_march/fast

**3.** 32, the way from one column to the next.

**Review**

1. The pause is shorter if there are fewer enemies.
2. Which columns still have an enemy.
3. The direction turns around, and the swarm comes down.
4. One bit chooses the picture for all of them.

---
key: chase
title: The Hunt
week: Vault Chase 6: The Guard Hunts You
line: Clever is only: which way is longer?
covers: distance, sorting four directions, a list of wishes, a little chance against running in circles, and losing a life
goals:
- find the direction to a target
- sort four ways, the best one first
- explain why a hunter needs some chance
- catch the runner and go on after that
---
@shots ch40 | It has seen you, and it comes nearer. | Caught! One life is gone. | The last life is gone.

Now it becomes serious. The guard knows where you are.

## The idea

You stand on a field, and a friend calls. How do you get there, if you may only go up, down, left and right? You look: is the friend **further** to the side, or further up or down? You begin with the longer way.

The guard does just that at each cell:

| | Example |
| To the side | You are 40 columns to the right |
| Up or down | You are 16 rows above |
| Best way | Right, because 40 is more than 16 |
| Second way | Up |
| Third way | Down, the opposite of the second |
| Last way | Left, the opposite of the first |

This list is in `g_sorted`. The guard takes the first way that is open and does not lead back. That is all. Four lines of thinking, and it feels as if somebody was hunting you.

## Not too clever

There is a trap. Imagine you stand still behind a wall. The guard takes the best way, then the next one, and so on, and it can happen that it runs in the **same circle** forever. It never reaches you.

So we give it a little madness. At one corner of eight, it reads its list from the end, and does the opposite. Then it leaves the circle. And you can never be quite sure what it does.

## The program

@all

## How it works

**Sorting without a sort.** `is_updown` is 0 or 1. It says at which place of the list the way up or down belongs. `is_updown ^ 1` is the other place. So there are only four lines, and no `if`.

**Backwards with ^ 3.** Take 0, 1, 2, 3 and flip both bits: 3, 2, 1, 0. The guard reads the list from its end, with the same code.

**Caught.** You know this from {ch:star-hits}. `RunnerCatch` takes a life and sets `g_caught` to 90. For a second and a half you see the runner fall. Then all go back to their places.

**Aim and way are separate.** `TakeAim` only says **where** the guard wants to go. The rest finds the way. Next week, this will be worth its weight in gold.

## Run it

```term
> .\book\build_chapter.ps1 40 -Run
```

Stand still and count the seconds. Then try to trick the guard: through the tunnel, and around a pillar.

## Break it on purpose

In `StartRunner` in `main.c`, remove the line `GuardInit();`.

### What happened

After a moment, everything stands still. The guard has no start, so it is in cell 0 of line 0, in the middle of the wall. No way is open there. The loop in `FindWay` searches and searches, and the main loop never gets its turn again. On a television, the picture would be gone.

You see a **frozen** program, and not a message. When that happens, ask yourself: which loop never ends?

## Hack it

You will need more lives. `03` becomes `09`:

@hack score.c: g_lives = LIVES_START; | A9 03 | A9 09

## What you learned

- A hunter takes the longer way first.
- A sorted list says what to try next.
- A little chance breaks endless circles.
- The aim and the way to it are two separate things.

## Your turn

### Think like a guard

The guard is at column 80, row 40. You are at column 72, row 8. Which way is the best one, and which one is the second?

### A shy guard

Let the guard run **away** from you most of the time. One sign is enough. Where?

### A bigger surprise

What changes if `SURPRISE` is 1 and not 7?

## Review

1. Which way does the guard try first?
2. Why does it do something odd now and then?
3. What does `^ 3` do with the numbers 0 to 3?
4. Why is `while` in `FindWay` safe?

## Answers

**1.** 8 columns to the left, and 32 rows up. Up is best, then left.

**2.** `IsOdd` says when the guard does the opposite. Remove the `!`:

@solution 0x0028_chase/shy

**3.** Then it does the opposite at every second corner. It is easy to get away from it.

**Review**

1. The way in the direction that is further away.
2. So that it does not run in a circle forever.
3. It turns the order around: 3, 2, 1, 0.
4. No maze has a dead end, so one way is always open.

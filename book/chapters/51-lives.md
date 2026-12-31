---
key: ship-lives
title: Three Ships
week: Sky Swarm 8: Lives and the End
line: A crash needs time
covers: a bomb hits the ship, an explosion with several pictures, two ways to lose, and putting everything in order after a crash
goals:
- react to a hit by a bomb
- show an explosion in three parts
- tell apart two ways to lose
- write down what must be put in order again
---
@shots ch51 | That was one bomb too many. Two ships are left. | They are very low. If one of them lands, the game is over. | Game over.

You have done this twice before: in {ch:star-hits} and in {ch:chase}. Try it yourself before you read on! What do you need when the ship is hit?

Perhaps your list looks like this:

1. Notice that the bomb and the ship touch.
2. Take one life.
3. Show the explosion for a while, and let everything else stand still.
4. Put the ship back, and take away the bombs.
5. No life left? Then the game is over.

This is exactly the program of this week. You think like a game programmer now.

## Two ways to lose

| What happened | What it means |
| A bomb hits you | One life |
| The swarm lands | The game is over, no matter how many lives you have |

The second one needs a little trick. `CheckGround` sets the lives to 1 and then calls `ShipBreak`, which takes one away. So 0 are left, and everything else goes its usual way: explosion, end, title. We did not have to write a second end.

## The program

@all

## How it works

**An explosion in three parts.** `g_ship_broken` counts from 90 to 0:

| Frames | What you see |
| 90 to 30 | Two pictures of broken pieces, in turns, every 8 frames |
| 30 to 0 | Nothing. The ship is gone |

This short time without a ship is important. It says: something was lost.

**First the bombs.** `ShipBreak` calls `BombClear` at once. Imagine a second bomb was just above you. It would hit the new ship in its first moment.

**Who is asked first?** In `Play`, the broken ship comes first, then the number of enemies. If the last enemy and your ship break at the same moment, you first see your explosion, and then the new swarm comes.

## Run it

```term
> .\book\build_chapter.ps1 51 -Run
```

Lose one life by a bomb. Then let the swarm land, with two lives left.

## Break it on purpose

In `ShowLoss`, remove the two lines with `if (!g_ship_broken)` and `StartShip();`.

### What happened

After the explosion the game goes on, but your ship is **invisible**. You can still fly and shoot, and the shots come out of nothing. Nobody has put the picture back. `g_ship_art` is still `ART_EMPTY`.

After every crash, all numbers that were changed must be right again. This is why each game has a function like `ShipInit`, in which **everything** is set.

## Hack it

The question about the bomb is an `and` with `40`. With `00` the answer is always no:

@hack main.c: if (TIA.cxp0fb & BOMB_TOUCHES) | 29 40 | 29 00

The bombs go right through you. But watch the ground.

## What you learned

- Write down the list before you write the code.
- An explosion is a counter and some pictures.
- Two ways to lose can share one end.
- After a crash, everything must be set again.

## Your turn

### How long?

How many seconds does the whole explosion take?

### A second chance

When the swarm lands, only one life should be lost, and a new swarm should come.

### In the same moment

What happens if the last life and the last enemy are lost at the same moment?

## Review

1. Which two ways are there to lose?
2. Why does `ShipBreak` remove the bombs?
3. Why is there nothing to see in the last 30 frames?
4. What does `ShipInit` have to do?

## Answers

**1.** 90 / 60 is one second and a half.

**2.** The new swarm must come first, or the old one would still be on the ground:

@solution 0x0033_lives/again

**3.** The explosion is shown, and then the game is over. `while (g_lives || g_ship_broken)` ends the game, and no new swarm comes.

**Review**

1. A bomb hits the ship, or the swarm lands.
2. So that the next ship is not hit at once.
3. It shows that something was lost.
4. Set everything about the ship to its start.

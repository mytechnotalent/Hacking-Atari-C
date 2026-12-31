---
key: magic
title: Magic Coins
week: Vault Chase 8: Now You Are the Hunter
line: Turn the game around
covers: a state that lasts for some time, running away with the same code, a warning before the end, and points for a guard
goals:
- turn the rules around for some seconds
- let the guards run away
- warn the player before the time is over
- keep the rules for a touch in one place
---
@shots ch42 | Two guards are after you. | The magic coin is taken. The guards are blue. Run after them! | They turn white and blink: it is nearly over.

A good game has a moment in which everything turns around. The hunted becomes the hunter. This week you build it.

## Fear is a number

Two coins in each level are magic: the fourth and the seventh. You can see it, because they change their size all the time. If you take one, `g_fear` becomes 236. In each frame it goes down by 1. While it is not 0:

- the guards are blue
- they run away from you
- if you touch one, it goes home, and you get 50 points

When it is 0, all is as before. **One number changes four rules.** You do not have to tell anybody that the fear is over. All who want to know look at `g_fear`.

## Running away for free

How does a guard run away? You already have the code. `IsOdd` said now and then: do the opposite of what you want. The opposite of *go to the runner* is *go away from the runner*. So:

```plain
return g_fear || !(Random() & SURPRISE);
```

Two signs more, and the guards are afraid. This is why it is worth taking care when you build small functions.

## Play fair

Imagine you are right behind a guard, and suddenly it turns red. That would be mean. So for the last second the guards blink white. This tells the player: be careful, it is nearly over.

## The program

@all

## How it works

**Who decides about a touch?** `main.c` only asks: `GuardTouch()`. This function knows the rules. With fear, it sends the guard home and says 0: nobody is caught. Without fear, it says 1.

**Which guard was it?** The one that was just drawn. Its number is still in `g_guard`. So `GoHome` sends the right one home, without searching.

**The question with &&.** `(touched) && GuardTouch()` is read from left to right. If nobody has touched, the function is not called at all. You learned this in {ch:logic}.

## Run it

```term
> .\book\build_chapter.ps1 42 -Run
```

Wait near the magic coin until both guards are close. Then take it. Good players get 100 points in this way.

## Break it on purpose

In `GuardTouch`, remove the line `GoHome();`.

### What happened

A machine for points! The guard stays where it is, so it touches you again in its next frame, and again. Each time you get 50 points, 30 times in a second, and more and more lives. And the fear does not even end, because the whole game stands still for a frame after each touch, and so does the counter.

Players love to find such mistakes. A game with this mistake has no real best score any more.

## Hack it

`50` are the points for a guard. Take 99:

@hack guard.c: ScoreAdd(GUARD_POINTS); | A9 50 | A9 99

## What you learned

- A counter can change the rules for some time.
- The opposite of hunting is running away.
- Warn the player before something ends.
- The rules for a touch belong into one function.

## Your turn

### How long?

How many seconds do 236 frames last? And the blinking, 60 frames?

### All magic

Make every coin magic, only the diamond is not.

### A brave guard

How could you make only the pink guard brave, so that it is never afraid?

## Review

1. What does `g_fear` count?
2. How do the guards run away?
3. Why do they blink at the end?
4. How does the program know which guard you have touched?

## Answers

**1.** 236 / 60 is nearly four seconds. The blinking lasts for one second.

**2.** Every number but the 1 of the diamond:

@solution 0x002a_magic/all

**3.** In `IsOdd`, `FindColor`, `GuardShow` and `GuardTouch`, write `g_fear && !g_guard` in place of `g_fear`. The pink guard has the number 1. It would be even better to write one small function for this question.

**Review**

1. The frames in which the guards are afraid.
2. They do the opposite of what they want.
3. So that you know that the fear is over soon.
4. It is the one that was drawn, and its number is in `g_guard`.

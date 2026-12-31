---
key: crab
title: The crab
week: The Crab: Your First Enemy
line: Left, right, left, right, ouch
covers: an enemy that walks by itself, sharing the sprite between items and enemies, a hit box, and going back to the start
goals:
- make an enemy walk back and forth
- check if it touches the keeper
- give the enemy and the items their turns on the sprite
- animate a picture without a second picture
---
@shots ch63 | The crab on the Pier. | It walks from one side to the other. | And back. Wait for the right moment, and pass it.

## The smallest brain in the world

What does an enemy need? A place, and a rule for what it does next. The crab has two boxes: `g_x` for the column, and `g_left` for the direction.

@list 0x003f_crab/crab.c | static void Walk(void) { | }

At the left end it turns to the right. At the right end it turns to the left. In between it keeps its direction. That is the whole brain.

It is enough! The player sees an animal that guards its place. Good enemies in games are often very simple. The player only has to **understand** them after a while. Then it is fair, and it is fun to beat them.

## Did it pinch you?

@list 0x003f_crab/crab.c | static unsigned char IsKeeperPinched(void) { | }

It is the touch check again, but with two differences.

First, the crab is drawn with double width, so it is 16 pixels wide and 8 high. The keeper is 8 wide. So the numbers for left and right are different from those for up and down.

Second, the area is **smaller** than the picture. The crab and the keeper would already touch at a distance of 7 pixels, but the crab pinches only at 5. This area is called the [[hit box]]. If it is a little too small, the player thinks: that was close! If it is a little too big, the player thinks: that is unfair!

::: note Remember
When in doubt, decide for the player.
:::

## What happens then

@list 0x003f_crab/crab.c | void CrabUpdate(void) { | }

The keeper goes back to the Rocks, and there is a sound. You keep the item in your hand. Losing two seconds is enough of a punishment.

`KeeperInit` was written in {ch:kernel} for the start of the game, and now it does this job as well. Small functions that do one thing can be used again.

## Who gets the sprite?

Now items **and** the crab want the second sprite:

@list 0x003f_crab/item.c | static void ShowSprite(void) { | }

In every second frame it is the turn of the enemy. In the other frames an item is shown. If there is no item in the room, the enemy gets these frames, too, and then it does not flicker at all. If there is no enemy, the items have the sprite for themselves.

`g_enemy_turn = !g_enemy_turn;` makes 0 to 1 and 1 to 0. It is the shortest way to say "every second time".

`if (ShowNextItem() || ShowEnemy()) return;` looks like a question, but it does something, too. First it tries to show an item. Only if there was none, it tries the enemy. This works because `||` stops at the first yes.

## Legs that move

@list 0x003f_crab/crab.c | void CrabShow(void) { | }

The last line is a little joke of programmers. Bit 3 of `refp1` mirrors the sprite. The program simply writes the **column** of the crab into it. Bit 3 of a number that counts up changes every 8 steps. So every 8 pixels the picture is mirrored. The crab is nearly the same on both sides, only the legs are different. It looks as if it walks!

One line, no second picture, no counter.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 63 -Run
```

Walk to the Pier, watch the crab for a moment, and then pass it.

## Break it on purpose

In `Walk`, write `==` instead of `<=` in the first question. Start the game, and go to the Pier.

### What happened

Nothing! At the start `g_x` is 0, and `g_left` is 0, too. So on your first visit the crab walks in from the left edge of the screen, until it is at its normal place. The game does this with `<=` and with `==`.

But the `==` works only by luck. Imagine that `g_left` begins with 1. With `==`, the crab steps from 0 to 255, which is outside of the picture. It comes back at the right edge, and walks through the wall. With `<=`, it always turns to the right. The comment above the line says so: _Also brings it back from 0 at the start of the game_. Without this comment somebody would clean up the line one day, and nobody would notice the danger.

::: note Remember
A comment should not say **what** a line does. You can read that. It should say **why**.
:::

## Hack it

The crab is twice as wide as a normal sprite, because of `25`. With `27` it is four times as wide:

@hack crab.c: TIA.nusiz1 = SIZE_CRAB; | A9 25 | A9 27

What a monster! But walk into its right half: nothing happens. The hit box is still the old one. The picture and the rules are two different things.

## What you learned

- An enemy is a place and a rule.
- The hit box should be a bit smaller than the picture.
- Turns can be shared between items and enemies with a box that switches between 0 and 1.
- One bit of a counter can animate a picture.
- Good comments say why.

## Your turn

### Timing

How many seconds does the crab need from `MIN_X` to `MAX_X`?

### The hit box

The crab is at column 60. Which columns of the keeper are dangerous, if the row fits? Use the numbers `PINCH_LEFT` and `PINCH_WIDTH`.

### A faster crab

What happens if you add 2 to `g_x` in each step? Think of the question `g_x == MAX_X` when `MAX_X` is 104. And what if it was 105?

### A thief

The crab should also steal what you carry: you go back to the start with empty hands.

## Review

1. Which two boxes describe the crab?
2. Why is the hit box smaller than the picture?
3. When does the crab not flicker?
4. What does `x = !x` do?
5. What should a comment say?

## Answers

**1.** 64 pixels at 60 pixels in a second: a bit more than one second.

**2.** `gap` is `x + 5 - 60`, and it may be 0 to 18. So the keeper's columns 55 to 73 are dangerous.

**3.** From 40 in steps of 2 it hits 104 exactly, so it works. If the end was 105, the crab would jump from 104 to 106, never be equal, and walk through the wall. With `>=` it would be safe.

**4.** The item stays where it was in this moment, on the Pier:

@solution 0x003f_crab/thief

**Review**

1. The column and the direction.
2. It feels fair. The player gets the benefit of the doubt.
3. When no item is in the room.
4. It changes 0 to 1, and everything else to 0.
5. Why something is done in this way.

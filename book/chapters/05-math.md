---
key: math
title: Plus and minus
week: Plus and Minus: Adding, Counting and the Edge of a Byte
line: What happens when 250 gets 10 more
covers: adding and subtracting, short forms such as += and --, sums that the compiler works out, and numbers that wrap around
goals:
- change a variable with `+` and `-`
- use the short forms `+=`, `-=`, `++` and `--`
- say what happens at 255 and at 0
- see how the chip adds
---
Points go up, lives go down. A game counts all the time. This week your boxes learn to count.

## A box on both sides

```plain
g_score = g_score + 10;
```

In math this would be nonsense. In C it is an order: read the box, add 10, and put the result back into the same box. The old number is gone, and the new one is 10 bigger.

This happens so often that C has short forms for it:

| Short | Long |
| `a += 5;` | `a = a + 5;` |
| `a -= 5;` | `a = a - 5;` |
| `++a;` | `a = a + 1;` |
| `--a;` | `a = a - 1;` |

## The program

@all

## Run it

@see

Go through the lines with a pencil. 8, then 18, then 28 points. 3 lives, then 2. But the last two boxes are strange.

## Over the edge

250 + 10 is 260. But a byte ends at 255. So the number starts again at 0, and 4 is left: 260 - 256 = 4. Nobody warns you.

It works in the other direction, too. 3 - 5 goes below 0 and comes back from the top: 254. Now think of a game. The player has 3 coins and pays 5. Suddenly the player is rich! Real games had this bug.

::: note Remember
Before you subtract, ask if there is enough. Before you add, ask if there is room.
:::

Next week you learn a box that is big enough for 260. And in {ch:questions} you learn to ask.

## What the chip does

Look at the black boxes near the end of this chapter. Here is what the compiler made of three lines:

| C | Steps of the chip | |
| `g_score = 5 + 3;` | `lda #$08` and `sta g_score` | The compiler has done the math already |
| `g_score += 10;` | `lda #$0a`, `clc`, `adc g_score`, `sta g_score` | Load the 10, forget the old carry, add the points, store |
| `--g_lives;` | `dec g_lives` | One step is enough |

There is no `5 + 3` in the cartridge. If a sum has only fixed numbers, it costs nothing. So write what is easy to understand: `60 * 5` is better than `300`, if you mean five seconds.

The [[carry]] is a note that the chip makes for itself: _the last sum was too big, one is left over_. `clc` clears this note before a new sum. You do the same when you add on paper.

## Break it on purpose

Forget the `=` in the short form, and write `g_score + 10;`:

```plain
main.c:22: Error: Statement has no effect
```

### What happened

The line works out a sum and throws it away. For C this is allowed. But our script turns every warning into an error, because nearly always a real mistake is behind it.

## Hack it

Ten points for each star are not much. Find the line `g_score += 10;` in the cartridge. It begins with `A9`, and the `0A` behind it is the 10:

@hack main.c: g_score += 10 | A9 0A | A9 64

`64` is 100. Now the box shows 118, which is `76`.

## What you learned

- `+=`, `-=`, `++` and `--` change the number in a box.
- A byte wraps around at both ends, without a message.
- The compiler works out sums of fixed numbers by itself.
- `adc` adds, `dec` takes 1 away.

## Your turn

### At the edge

All variables are bytes. What is the result? `200 + 100`, `0 - 1`, `128 + 128`, `10 - 20`

### Shop

A player has 100 coins, finds 25, buys a sword for 60 and loses 1. Write the program with `g_score`. What is left?

### The way around

You want to go from 250 to 5 with one `+=`. Which number do you add?

## Review

1. What is the long form of `++a;`?
2. What is 255 + 1 in a byte?
3. Why does `60 * 5` cost no time?
4. What is the carry?

## Answers

**1.** 44, 255, 0 and 246.

**2.** 100 + 25 - 60 - 1 is 64, and the debugger shows `40`.

@solution 0x0005_math/shop

**3.** 11. From 250 to 256 are 6, and then 5 more.

**Review**

1. `a = a + 1;`
2. 0.
3. The compiler works it out while it builds the program.
4. A note of the chip that a sum was too big for a byte.

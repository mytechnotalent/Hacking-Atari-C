---
key: sizes
title: Big numbers and cold numbers
week: Big Numbers and Cold Numbers: int and signed char
line: Two boxes for one number
covers: the types unsigned int and signed char, numbers with two bytes, taking them apart, and numbers below zero
goals:
- pick the right type for a number
- take a big number apart into two bytes
- explain how a byte can hold a number below zero
- say what a second byte costs
---
A byte ends at 255. But a player can have 5,000 points, and it can be 3 degrees below zero. This week you learn other kinds of boxes.

## Three kinds of boxes

A box for a number has a [[type]]. The type says how big the box is, and how to read the bits in it:

| Type | Bytes | Smallest | Biggest |
| `unsigned char` | 1 | 0 | 255 |
| `signed char` | 1 | -128 | 127 |
| `unsigned int` | 2 | 0 | 65,535 |

`int` comes from _integer_, a whole number.

## Two bytes

`g_big` is 300 at the end. How does this fit into two bytes? The upper byte counts how many times 256 fits, and the lower byte is the rest: 300 is 1 times 256, plus 44.

The program takes the number apart:

- `g_low = g_big;` cuts off the upper byte. 44 is left.
- `g_high = g_big >> 8;` moves all bits eight places to the right. Now the upper byte stands at the bottom. The sign `>>` is explained in {ch:bits}.

## Below zero

`g_cold` is 2, and we take 5 away. As an `unsigned char` the result would be 253. As a `signed char` it is -3. **The bits are the same.** The type only says how you want to read them.

The trick is that -3 is the number that gives 0 when you add 3. And 253 + 3 is 256, which wraps around to 0. So the chip needs no extra steps for numbers below zero.

## The program

@all

## Run it

@see

`g_big` needs two boxes. The lower byte `2C` comes first, and then the upper byte `01`. All chips of this family store big numbers in this order, with the small end first. Remember it for the day when you look for a score in a game.

The debugger shows `FD` for `g_cold`, which is 253. It does not know that you want to read it as -3.

## Which one should you take?

On the Atari the answer is nearly always `unsigned char`. The chip can only add one byte at a time. Look at the steps for `g_big += 50;` near the end of this chapter: it adds the lower byte, and then it must care for the upper one. A number with two bytes needs twice the RAM, and about twice the time.

::: note Remember
Use `unsigned char` until you have a good reason for something else. None of the four games in this course has a single `int`.
:::

And how do they count 9,999 points? You will see in {ch:score}. There is a nice trick.

## Break it on purpose

Turn `static unsigned int g_big;` into `static unsigned char g_big;`. What will be in the boxes?

### What happened

`g_low` is still 44. But `g_high` is 0. The upper byte has gone, because the box has no place for it any more. There was no message.

So the compiler finds wrong **names**. Wrong **sizes** you must find yourself.

## Hack it

It is too warm. Change the 2 degrees to 4 degrees below zero. As a byte this is 256 - 4 = 252, or `FC`:

@hack main.c: g_cold = 2 | A9 02 | A9 FC

At the end there is `F7` in the box: 247, or 9 degrees below zero.

## What you learned

- A type says how big a box is, and how to read its bits.
- `unsigned int` has two bytes, with the lower one first.
- `signed char` can be below zero.
- `unsigned char` is the best choice on the Atari.
- The compiler does not warn you when a number does not fit.

## Your turn

### Which type?

Which type would you take for: the lives of a player, a temperature in winter, points up to 9,999, the column of a sprite from 0 to 159?

### Apart

Which two bytes are in the RAM for 1,000, and in which order?

### Coins

A player has 200 coins, finds 100, and pays 20. Change the program with `g_big`. Which numbers are in `g_low` and `g_high`?

## Review

1. How many bytes has an `unsigned int`?
2. What does `x >> 8` give you, if `x` has two bytes?
3. Which byte is -1?
4. Why do we avoid `int` on the Atari?

## Answers

**1.** `unsigned char` for the lives, `signed char` for the temperature, `unsigned int` for the points, and `unsigned char` for the column.

**2.** 1,000 is 3 times 256, plus 232. So `E8` comes first, and then `03`.

**3.** 280 coins are 1 times 256, plus 24.

@solution 0x0006_sizes/coins

**Review**

1. Two.
2. The upper byte.
3. 255, or `FF`: with 1 more it wraps around to 0.
4. It needs twice the RAM, and more steps of the chip.

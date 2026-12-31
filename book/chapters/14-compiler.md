---
key: compiler
title: What the compiler makes
week: What the Compiler Makes: Every Line Has a Price
line: Measure your code with a stopwatch
covers: cycles, the timer of the RIOT, which C is fast and which is slow on a 6507, and tricks of the compiler
goals:
- say how many cycles fit into one line of the TV
- measure a piece of C with the timer
- choose the fast way to write something
- doubt a measurement
---
In the next part you will draw. Then every moment counts, because the TV does not wait. This week you learn what a line of C costs.

## The clock ticks

The chip has a clock that ticks 1,193,182 times in a second. One tick is a [[cycle]]. Every step of the chip takes between 2 and 7 of them.

While the TV draws one line, the clock ticks **76 times**. That is all you have for one line. A whole picture has 262 lines, so it is 19,912 cycles.

## The stopwatch

The RIOT has a [[timer]]. You put a number into it, and it counts down to 0 on its own, while your program works. With `RIOT.tim8t` it counts one down in every 8 cycles.

@list 0x000e_compiler/main.c | void SlowWay(void) { | }

Start at 255, do the work, and read in `RIOT.intim` what is left. 255 minus the rest is the time that is over.

## Two ways to 81

Both functions work out 9 times 9.

- `SlowWay` uses the sign for times. The 6507 **cannot multiply**, so the compiler calls a little program from its library. It goes through all eight bits.
- `FastWay` uses a shift. `g_number << 3` is 8 times 9, and one more 9 makes 81. This works only for 9. But if you know that you want 9 times, it is all you need.

## The program

@all

## Run it

@see

Both results are 81. But look at the times: 36 and 4. So the slow way takes about 36 times 8 cycles. That is 288, nearly **four lines** of the TV! The fast way takes about 32, and the stopwatch itself is a part of that.

Look at the steps near the end of this chapter. The fast way has seven of them. The slow way fills more than a page.

## The price list

We have measured these lines on their own, without the stopwatch:

| C | Cycles |
| `++x;` | 6 |
| `x /= 8;` | 14, because it becomes a shift |
| `x *= 10;` | 22, because it becomes shifts and one plus |
| `x *= 7;` | 70 |
| `x *= x;` | 284 |
| `x /= 10;` | 578 |

Dividing by 10 takes more than **seven whole lines** of the TV. None of the games in this course does it.

::: note How to write fast C for the Atari
1. Use `unsigned char`.
2. Use global `static` variables, and at most one parameter.
3. Multiply and divide by 2, 4, 8 and 16.
4. If you need the result of something slow, put all results into a table.
:::

Number 4 is a secret of all old games. Jumps, curves, the ways of enemies: somebody has worked them out before, and the game only looks them up.

## Break it on purpose

Write `RIOT.tim1t` in place of `RIOT.tim8t`, in both functions. This timer counts **every** cycle, so it should be more exact.

### What happened

Now the fast way shows 28, and the slow way shows 27! Is the slow way faster? No. 284 cycles do not fit into a byte. The timer ran down to 0, wrapped around, and went on counting. The number looks fine, and it is nonsense.

This is a lesson about measuring, not about C. Ask yourself for each result: **can this be true?**

## Hack it

The fast way shifts three times, and each shift is the byte `0A`. Replace the last one by `EA`. This is the step `nop`, _no operation_. It does nothing, and it takes just as long:

@hack main.c: g_fast = (g_number << 3) | 0A 0A 0A | 0A 0A EA

Now it is 4 times 9, plus 9, so 45. The debugger shows `2D`. `EA` is the best friend of all hackers. It switches a step off, and everything behind it stays at its place.

## What you learned

- One line of the TV is 76 cycles.
- The timer of the RIOT counts while your program works.
- Shifts are fast. Real multiplying and dividing is very slow.
- A table is faster than working something out.
- A measurement can be wrong. Think about it.

## Your turn

### How many fit?

How many times does `++x;` fit into one line of the TV? And how many times does `x /= 10;` fit into 4,500 cycles, the time that a game has for thinking in each picture?

### Which is faster?

Which one would you take, and why? `x * 16` or `x * 15`; an `unsigned int` or an `unsigned char` for the lives; `x / 8` or `x / 10`.

### Times ten

Change both ways so that they work out 9 times 10. The fast way needs two shifts. Compare the times. You will be surprised.

## Review

1. How many cycles does a line of the TV have?
2. What does `RIOT.tim8t` count?
3. Why do old games have so many tables?
4. What does `EA` do?

## Answers

**1.** 76 / 6 is 12, with a rest. 4,500 / 578 is 7, and then there is no time for anything else.

**2.** `x * 16` is only shifts. `unsigned char`, because it is one byte. `x / 8` is a shift.

**3.** 10 is 8 + 2. Now both times are nearly the same! The compiler knows the trick, too. If you multiply by a fixed number, it makes shifts by itself. So write `x * 10` when you mean it. It is easier to read.

@solution 0x000e_compiler/ten

**Review**

1. 76.
2. One down in every 8 cycles.
3. Looking something up is much faster than working it out.
4. Nothing. It only takes 2 cycles.

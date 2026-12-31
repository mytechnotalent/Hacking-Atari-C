---
key: loops
title: Again and again
week: Again and Again: Loops with for and while
line: Ten rounds with three lines
covers: the for loop with its three parts, the while loop, counting rounds, and loops that never end
goals:
- repeat lines with `for`
- repeat as long as something is true with `while`
- say how many rounds a loop does
- find out why a loop does not stop
---
Add all numbers from 1 to 10. You could write ten lines. And from 1 to 100? A computer never gets bored, so let it do the work. This week you learn to repeat.

## The loop with for

```plain
for (g_round = 1; g_round <= 10; ++g_round) {
    g_sum += g_round;
}
```

A [[loop]] runs the same lines several times. The brackets of `for` have three parts with a `;` between them:

| Part | When | Here |
| Start | once, at the beginning | `g_round` becomes 1 |
| Question | before **every** round | is `g_round` at most 10? |
| Step | after every round | add 1 to `g_round` |

In the first round `g_round` is 1, in the second one 2, and in the last one 10. Then the step makes it 11, the question says no, and the program goes on below the loop.

## The loop with while

```plain
while (g_double < 100) {
    g_double += g_double;
}
```

`while` has only the question. Use it if you do not know the number of rounds before. Here a number doubles, as long as it is below 100: 1, 2, 4, 8, 16, 32, 64, 128. How many rounds was that? The program does not have to know.

## The program

@all

## Run it

@see

The sum of 1 to 10 is 55. The debugger shows it as `37`. And look at `g_round`: it is **11**, not 10. The loop only ends when the question says no, and it says no to 11.

You can watch the rounds. Near the end of this chapter, you see the same three lines again and again, and each time the RAM has changed a little.

## Break it on purpose

Write `--g_round` in place of `++g_round`. Now the loop counts down from 1. Does it end?

### What happened

It ends, with `g_sum` at 1 and `g_round` at 255. The rounds were 1 and 0. Then the byte wrapped around to 255, and 255 is more than 10. Without the wrapping, the loop would never stop.

Now put the `++` back, and write 255 in place of 10:

```plain
main.c:19: Error: Result of comparison is always true
```

A byte is **always** at most 255. So the question can never say no. The compiler has noticed it. A loop that never ends by mistake is one of the most famous bugs. The computer hangs, and you can only pull the plug.

We use one on purpose: `for (;;)` has no question at all, so it runs forever.

## Hack it

The question in the cartridge is `cmp #$0b`: is it already 11? Write 21 there, which is `15`, and the loop does twenty rounds:

@hack main.c: for (g_round = 1 | C9 0B | C9 15

The sum of 1 to 20 is 210, and the debugger shows `D2`.

## What you learned

- `for` has a start, a question and a step.
- `while` has only a question.
- The question is asked before each round, also before the first one.
- After the loop, the counter is one step further than in the last round.
- A question that never says no makes a loop without an end.

## Your turn

### How many rounds?

```plain
for (i = 0; i < 10; ++i)
for (i = 1; i <= 10; ++i)
for (i = 10; i; --i)
for (i = 5; i < 5; ++i)
```

### Only the even ones

Add 2 + 4 + 6 and so on up to 20. Change only the brackets of the first loop.

### Times without times

The 6507 cannot multiply. But 7 times 6 is the same as adding 7 six times. Do it with a loop.

## Review

1. What are the three parts of `for`?
2. When do you take `while`?
3. What is the value of the counter after `for (i = 0; i < 8; ++i)`?
4. Can a loop run zero times?

## Answers

**1.** 10, 10, 10 and 0. In the last loop the question says no at once.

**2.** The step can be any line. `g_round += 2` goes in steps of two. The sum is 110, and the debugger shows `6E`.

@solution 0x0009_loops/even

**3.** 42, and the debugger shows `2A`.

@solution 0x0009_loops/times

**Review**

1. The start, the question and the step.
2. When you do not know the number of rounds before.
3. 8.
4. Yes, if the first answer is no.

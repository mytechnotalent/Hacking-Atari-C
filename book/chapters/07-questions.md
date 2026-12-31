---
key: questions
title: Asking questions
week: Asking Questions: if, else and Comparing Numbers
line: Now the program can choose
covers: if and else, the six ways to compare two numbers, blocks with brackets, and how the chip jumps
goals:
- make a program choose with `if` and `else`
- compare two numbers
- put several lines into one block
- turn a question around in a finished cartridge
---
Until now our programs were like a train: always along the same track. Now we build a switch.

## Yes or no

```plain
if (g_lives == 0)
    g_is_over = 1;
else
    g_is_over = 0;
```

In the brackets stands a question. If the answer is yes, the next line runs. If it is no, the line behind `else` runs. Never both.

You can ask these questions:

| C | Is true when |
| `a == b` | both are equal |
| `a != b` | they are not equal |
| `a < b` | a is smaller |
| `a <= b` | a is smaller or equal |
| `a > b` | a is bigger |
| `a >= b` | a is bigger or equal |

`else` is optional. If there is nothing to do for _no_, leave it out.

If more than one line belongs to a question, put `{` and `}` around them. Such a group of lines is a [[block]].

## The program

Every game ends with two questions: is it over? And is this a new record?

@all

## Run it

@see

There are no lives left, so the game is over. 70 points are more than 50, so 70 is the new best score, and the points go back to 0.

## How the chip chooses

The chip has no word for `if`. It has two steps for it: one compares, and the other one **jumps**. For `if (g_lives == 0)` the compiler makes this:

```plain
lda g_lives      load the lives
bne ...          not 0? Then jump over the next part
```

`bne` means _branch if not equal_. A [[branch]] is a jump that happens only sometimes. Its brother `beq` jumps _if equal_. Every decision in every game of this machine is made of a few such steps.

## Break it on purpose

Write a single `=` in the first question: `if (g_lives = 0)`.

### What happened

There is no message! But `g_is_over` is 0 now: the game never ends. The line does not ask, it **puts** 0 into the lives. And then C looks at this 0 and says: 0 means no.

::: watch
`==` asks, `=` changes. This is the most famous mistake in C.
:::

An answer is a number, too: no is 0, and yes is everything else. So `if (g_lives)` means: if there are lives left.

## Hack it

`bne` is the byte `D0`, and `beq` is `F0`. If you put one in place of the other, the answer turns around. The byte behind it says how far to jump, and it stays as it is:

@hack main.c: if (g_lives == 0) | D0 05 | F0 05

No lives, and the game is not over! Such a change of one single byte is the oldest trick for copy protection and for endless lives.

## What you learned

- `if` asks a question, and `else` is the other way.
- `==` asks, `=` changes a box.
- 0 means no, and every other number means yes.
- Brackets `{ }` put several lines together.
- The chip compares, and then it jumps or it does not.

## Your turn

### Yes or no?

`a` is 5 and `b` is 9. Which are true? `a < b`, `a == 9`, `a != b`, `b <= 9`, `a`

### Tickets

A ticket costs 5 for children below 14, and 9 for everybody else. Put the age into `g_lives` and the price into `g_score`.

### Not enough

A player has 3 coins and wants to pay 5. Write it so that nobody gets rich: take the coins only if there are enough.

## Review

1. What is the difference between `=` and `==`?
2. When do you need `{` and `}`?
3. What does `if (x)` ask?
4. What does `bne` do?

## Answers

**1.** Yes, no, yes, yes, yes.

**2.** With an age of 12 the price is 5:

@solution 0x0007_questions/ticket

**3.** The question comes before the minus. 3 coins stay 3 coins:

@solution 0x0007_questions/pay

**Review**

1. `=` puts a number into a box. `==` asks if two numbers are equal.
2. If more than one line belongs to the question.
3. Is `x` something else than 0?
4. It jumps if the last two numbers were different, or if the last number was not 0.

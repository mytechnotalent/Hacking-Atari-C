---
key: variables
title: Boxes with names
week: Boxes with Names: Variables, Addresses and Registers
line: A name is easier than a number
covers: variables and their addresses, what the sign = does, copying a variable, and the registers of the 6507
goals:
- say what a variable is and where it lives
- read a line such as `static unsigned char g_lives;`
- copy one variable into another
- name the registers A, X and Y
---
A game must remember things: the lives, the coins, the place of the hero. This week you learn how a program remembers.

## A box with a name

The RAM is a row of 128 boxes. Each box holds one byte. Each box has a number, its [[address]]. The first one is box `$80`, and the last one is box `$FF`.

You could say: put 3 into box 154. But who remembers what box 154 is for? In C you give the box a name. A box with a name is a [[variable]]. The compiler picks an address for it.

Read `static unsigned char g_lives;` from right to left:

| Word | Meaning |
| `g_lives` | The name. We begin the names of such variables with `g_` |
| `char` | The box is one byte big |
| `unsigned` | The number is never below 0 |
| `static` | Only this file uses the variable |

`char` comes from _character_, because one letter fits into one byte. For us it is just the word for "one byte".

## The sign = is an order

In math, `=` says that two sides are equal. In C it is an order: _take what stands at the right, and put it into the box at the left_.

The right side can be another box. `g_before = g_coins;` reads the coins and puts **the same number** into the other box. It is a copy. The coins keep their number.

## The program

@all

## Run it

@see

Look at `g_before`. It holds 10, but `g_coins` is 25 now. When line `g_before = g_coins;` ran, there were 10 coins. What happened to the coins later does not change the copy.

::: note Remember
A variable is not a rule. It is a box. It keeps its number until somebody puts in another one.
:::

## The workbench of the chip

The 6507 cannot move a number from box to box directly. It takes the number in its hand first. It has three hands, the [[registers]]:

| Register | What the compiler uses it for |
| **A** | Nearly all math, and all copying |
| **X** and **Y** | Counting, and picking from tables |

So a copy such as `g_before = g_coins;` needs two steps:

```plain
lda g_coins      put the coins into A
sta g_before     put A into the box g_before
```

`lda` is short for _load A_, and `sta` for _store A_.

Now look at this line in the debugger, or in the black boxes near the end of this chapter. There is only the second step! The line above it has just put 10 into the coins, so the 10 is still in A. The compiler saw this, and left the first step out. It does such things all the time, and {ch:compiler} is about that. You do not have to write them. But whoever hacks a game must be able to read them.

## Break it on purpose

Write `g_coinz` in the last line, with a wrong letter:

```plain
main.c:21: Error: Undeclared identifier 'g_coinz'
```

### What happened

An _identifier_ is a name, and _undeclared_ means: nobody told me about it. You must introduce every variable before you use it. That is a little work, but look what you get for it: the compiler finds your typing mistakes.

## Hack it

You have 3 lives. Would you like 99? The number stands behind a load step again:

@hack main.c: g_lives = 3 | A9 03 | A9 63

This is how people have cheated in games since there are games. In {ch:star-catch} you will do the same with a real one.

## What you learned

- A variable is a box in the RAM with a name.
- `=` takes the right side and puts it into the left side.
- A copy does not change when the original changes.
- The chip moves numbers with its registers A, X and Y.
- _Undeclared identifier_ nearly always means a typing mistake.

## Your turn

### On paper

What is in the boxes after each line? At the start both are 0.

| Line | `g_a` | `g_b` |
| `g_a = 5;` | | |
| `g_b = g_a;` | | |
| `g_a = 9;` | | |
| `g_a = g_b;` | | |

### Keys

Add a variable `g_keys` with 7 keys. Where in the RAM does it lie?

### Swap

Put 10 into `g_coins` and 25 into `g_before`. Now make both change places. It does not work with only two boxes. Why not?

## Review

1. What is a variable?
2. What does `unsigned char` mean?
3. What is the difference between `=` in math and in C?
4. What does `lda` do?

## Answers

**1.** After each line:

| Line | `g_a` | `g_b` |
| `g_a = 5;` | 5 | 0 |
| `g_b = g_a;` | 5 | 5 |
| `g_a = 9;` | 9 | 5 |
| `g_a = g_b;` | 5 | 5 |

**2.** The compiler puts it behind the other three, at `$9D`.

@solution 0x0003_variables/keys

**3.** If you write `g_coins = g_before;` first, the 10 is lost. You need a spare box, just as you need a third glass to swap the drinks of two glasses. The program takes the lives for it:

@solution 0x0003_variables/swap

**Review**

1. A box in the RAM with a name.
2. One byte that is never below 0: a number from 0 to 255.
3. In math it says that two things are equal. In C it puts a number into a box.
4. It loads a number into the register A.

---
key: tables
title: Many numbers, one name
week: Many Numbers, One Name: Tables in ROM and RAM
line: A row of boxes, and one number that picks
covers: tables, the index, const tables in the ROM, walking through a table with a loop, and what happens behind the end
goals:
- make a table and read from it
- say what `const` changes
- walk through a table with a loop
- explain why writing past the end is dangerous
---
A game has five levels, and each level has some coins. Five variables? Then you could not say "the next one" in a loop. This week you put many numbers under one name.

## A row of boxes

```plain
static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};
```

A [[table]] is a row of boxes with one name. Other books call it an _array_. The number in the brackets says how many boxes there are. They have places, and **the first place is 0**:

| Place | 0 | 1 | 2 | 3 | 4 |
| Coins | 3 | 5 | 4 | 9 | 7 |

`g_coins[3]` is 9. The number in the brackets is called the [[index]]. And here is the important part: **the index can be a variable.** `g_coins[g_level]` means: the coins of the level that we are in.

## ROM or RAM?

The word `const` means: this never changes. For us it means even more. The linker puts such a table into the **ROM**. There we have 4,096 bytes. In the RAM we have 128.

`g_found` has no `const`, because the player changes it. So it lies in the RAM, and it takes five bytes there.

::: note Remember
If a table never changes, it gets a `const`.
:::

## The program

This program walks through all levels. In each one, the player finds all coins except one. It also adds all coins, and it looks for the level with the most.

@all

How do you find the biggest number? You do it as with a pile of cards. Take a card, compare it with the best one so far, and keep the better one. After the last card you have the best of all.

## Run it

@see

This program comes past the address `f024` in every round of its loop. So the command also waits until `g_level` is 5. In the debugger, `||` means "or", and `*g_level` is the number in the box `g_level`.

The table `g_found` lies in five boxes in a row, from `$9A` to `$9E`. And right behind it lies `g_level`. Remember that!

## What the chip does

The 6507 has the perfect step for tables:

```plain
ldy g_level      the index goes into Y
lda g_coins,y    take the byte at g_coins plus Y
```

The register Y is made for this. But it has only one byte, so the index ends at 255. Tables with up to 256 bytes are fast.

## Break it on purpose

Write `g_level <= LEVEL_COUNT` in place of `g_level != LEVEL_COUNT`. The loop does six rounds now, from 0 to 5. But the table has only the places 0 to 4.

### What happened

It builds without a message. But look at the RAM:

| Variable | Right | Now |
| `g_level` | 5 | 255 |
| `g_all` | 28 | 27 |
| `g_most` | 9 | 255 |

In the sixth round the program reads `g_coins[5]`. This place does not exist. So it takes the byte that happens to lie behind the table, and here it is 255. Then it **writes** to `g_found[5]`. This place does not exist either. Another variable lives there: `g_level`, the counter of the loop itself!

::: watch
C does not check the index. A program that writes past the end of a table destroys something else, and you see the damage at a very different place. Many of the famous security holes of the world are exactly this mistake.
:::

## Hack it

A table in the ROM is the best place for a hacker. There are no steps to understand, only data. Give level 2 a treasure of 99 coins:

@hack g_coins+2 | 04 | 63

`g_found[2]` is 98 now, and `g_most` is 99.

## What you learned

- A table is a row of boxes with one name.
- The first place has the number 0. A table with 5 numbers ends at 4.
- `const` puts a table into the ROM.
- The index can be a variable, and a loop can walk through the table.
- C never checks if the index is too big.

## Your turn

### Pick a number

The table `t` is `{5, 10, 15, 20}` and `i` is 1. What are `t[i]`, `t[i + 2]`, `t[i] + 2` and `t[0]`?

### Find the bug

This should add five numbers. What is wrong?

```plain
for (i = 1; i <= 5; ++i)
    sum += t[i];
```

### The poor level

Find the level with the **fewest** coins. Tip: which number must you start with?

## Review

1. Which index has the last number of a table with 12 numbers?
2. Where does the linker put a `const` table?
3. Why should a table have at most 256 bytes on this machine?
4. What happens if you write to `t[8]`, but the table has 8 places?

## Answers

**1.** 10, 20, 12 and 5.

**2.** The places are 0 to 4, but the loop goes from 1 to 5. It forgets the first number and adds a stranger at the end. Right is `for (i = 0; i < 5; ++i)`.

**3.** You must start with a very **big** number, so 255. If you start with 0, nothing is ever smaller. The answer is 3.

@solution 0x000b_tables/least

**Review**

1. 11.
2. Into the ROM.
3. The index register Y has only one byte.
4. The box behind the table is changed. It belongs to something else.

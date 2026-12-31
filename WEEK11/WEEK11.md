# Week 11: Many Numbers, One Name: Tables in ROM and RAM

***

**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:

1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

***

## What You'll Learn This Week

By the end of this tutorial, you will be able to:

- Make a table and read from it
- Say what `const` changes
- Walk through a table with a loop
- Explain why writing past the end is dangerous

This week belongs to **Chapter 11: Many numbers, one name** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 10

Last week was about *Eight Switches: Masks, Flags and Shifts*. You should be able to explain these sentences in your own words:

- `|` switches bits on, `& ~` switches them off, `&` looks, `^` flips.
- A mask is a number that picks bits.
- `<< 1` is times 2, and `>> 1` is divided by 2.
- One byte has room for eight answers.

---

A game has five levels, and each level has some coins. Five variables? Then you could not say "the next one" in a loop. This week you put many numbers under one name.

---

## Part 1: A row of boxes

```text
static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};
```

A **table** is a row of boxes with one name. Other books call it an _array_. The number in the brackets says how many boxes there are. They have places, and **the first place is 0**:

| **Place** | **0** | **1** | **2** | **3** | **4** |
| --------- | ----- | ----- | ----- | ----- | ----- |
| Coins     | 3     | 5     | 4     | 9     | 7     |

`g_coins[3]` is 9. The number in the brackets is called the **index**. And here is the important part: **the index can be a variable.** `g_coins[g_level]` means: the coins of the level that we are in.

---

## Part 2: ROM or RAM?

The word `const` means: this never changes. For us it means even more. The linker puts such a table into the **ROM**. There we have 4,096 bytes. In the RAM we have 128.

`g_found` has no `const`, because the player changes it. So it lies in the RAM, and it takes five bytes there.

> **Remember**
>
> If a table never changes, it gets a `const`.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x000b_tables`](0x000b_tables)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK11/
|   +-- 0x000b_tables/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK11.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - Many numbers, one name

### Step 1: Review the Source Code

This program walks through all levels. In each one, the player finds all coins except one. It also adds all coins, and it looks for the level with the most.

Here is the **complete** program: 33 lines, in the folder [`0x000b_tables`](0x000b_tables). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                         | **What it is**                         | **This week**          |
| -------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x000b_tables/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x000b_tables/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Number of levels. */
#define LEVEL_COUNT 5

/** Coins in each level. They never change. */
static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};
/** Coins that the player has found in each level. */
static unsigned char g_found[LEVEL_COUNT];
/** Number of the level. */
static unsigned char g_level;
/** Coins of all levels together. */
static unsigned char g_all;
/** The most coins in one level. */
static unsigned char g_most;

/**
 * @brief Program entry point.
 */
void main(void) {
    for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {
        g_found[g_level] = g_coins[g_level] - 1;
        g_all += g_coins[g_level];
        if (g_coins[g_level] > g_most)
            g_most = g_coins[g_level];
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `#define LEVEL_COUNT 5` | From now on, `LEVEL_COUNT` means `5`. Number of levels. It needs no memory. |
| 11 | `static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};` | The table `g_coins`: Coins in each level. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for level 0: `3`, level 1: `5`, level 2: `4`, level 3: `9`, level 4: `7`. |
| 13 | `static unsigned char g_found[LEVEL_COUNT];` | The table `g_found`: Coins that the player has found in each level. It lies in the RAM. Only this file can use it. |
| 15 | `static unsigned char g_level;` | The variable `g_level`: Number of the level. It lies in the RAM. Only this file can use it. |
| 17 | `static unsigned char g_all;` | The variable `g_all`: Coins of all levels together. It lies in the RAM. Only this file can use it. |
| 19 | `static unsigned char g_most;` | The variable `g_most`: The most coins in one level. It lies in the RAM. Only this file can use it. |
| 24 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 25 | `for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {` | A loop. It begins with `g_level = 0`. It goes on while `g_level != LEVEL_COUNT` is true, and does `++g_level` after each round. `g_level`: Number of the level. `LEVEL_COUNT` is `5`: Number of levels. `!=` asks if both sides are different. |
| 26 | `g_found[g_level] = g_coins[g_level] - 1;` | Puts `g_coins[g_level] - 1` into `g_found[g_level]`. `g_found`: Coins that the player has found in each level. `g_level`: Number of the level. `g_coins`: Coins in each level. |
| 27 | `g_all += g_coins[g_level];` | Adds `g_coins[g_level]` to `g_all`. `g_all`: Coins of all levels together. `g_coins`: Coins in each level. `g_level`: Number of the level. |
| 28 | `if (g_coins[g_level] > g_most)` | Is `g_coins[g_level] > g_most` true? Then the next part runs. `g_coins`: Coins in each level. `g_level`: Number of the level. `g_most`: The most coins in one level. |
| 29 | `g_most = g_coins[g_level];` | Puts `g_coins[g_level]` into `g_most`. `g_most`: The most coins in one level. `g_coins`: Coins in each level. `g_level`: Number of the level. |
| 30 | `}` | The end of the loop, back to its beginning. |
| 31 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 32 | `}` | The end of the loop, back to its beginning. |
| 33 | `}` | The end of the function `main`. |

How do you find the biggest number? You do it as with a pile of cards. Take a card, compare it with the best one so far, and keep the better one. After the last card you have the best of all.

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 11 -Step
> stepWhile pc!=f024||*g_level!=5
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_found`    | 2          | `02`                |
| `$9B`       | `g_found[1]` | 4          | `04`                |
| `$9C`       | `g_found[2]` | 3          | `03`                |
| `$9D`       | `g_found[3]` | 8          | `08`                |
| `$9E`       | `g_found[4]` | 6          | `06`                |
| `$9F`       | `g_level`    | 5          | `05`                |
| `$A0`       | `g_all`      | 28         | `1C`                |
| `$A1`       | `g_most`     | 9          | `09`                |

This program comes past the address `f024` in every round of its loop. So the command also waits until `g_level` is 5. In the debugger, `||` means "or", and `*g_level` is the number in the box `g_level`.

The table `g_found` lies in five boxes in a row, from `$9A` to `$9E`. And right behind it lies `g_level`. Remember that!

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK11\0x000b_tables
PS> .\build.ps1 -Run
```

### Step 3: What the chip does

The 6507 has the perfect step for tables:

```text
ldy g_level      the index goes into Y
lda g_coins,y    take the byte at g_coins plus Y
```

The register Y is made for this. But it has only one byte, so the index ends at 255. Tables with up to 256 bytes are fast.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 11 -Step
```

![The debugger](img/WEEK11-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK11a.md](WEEK11a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Write `g_level <= LEVEL_COUNT` in place of `g_level != LEVEL_COUNT`. The loop does six rounds now, from 0 to 5. But the table has only the places 0 to 4.

### What happened

It builds without a message. But look at the RAM:

| **Variable** | **Right** | **Now** |
| ------------ | --------- | ------- |
| `g_level`    | 5         | 255     |
| `g_all`      | 28        | 27      |
| `g_most`     | 9         | 255     |

In the sixth round the program reads `g_coins[5]`. This place does not exist. So it takes the byte that happens to lie behind the table, and here it is 255. Then it **writes** to `g_found[5]`. This place does not exist either. Another variable lives there: `g_level`, the counter of the loop itself!

> **Watch out**
>
> C does not check the index. A program that writes past the end of a table destroys something else, and you see the damage at a very different place. Many of the famous security holes of the world are exactly this mistake.

---

## Part 6: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

A table in the ROM is the best place for a hacker. There are no steps to understand, only data. Give level 2 a treasure of 99 coins:

The address is `$F09A`. In the cartridge this is byte `0x09A`.

```text
before
$F09A  04

after
$F09A  63
```

```powershell
PS> .\book\build_chapter.ps1 11 -At 0x09A -Old "04" -New "63" -Run
```

`g_found[2]` is 98 now, and `g_most` is 99.

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Pick a number

The table `t` is `{5, 10, 15, 20}` and `i` is 1. What are `t[i]`, `t[i + 2]`, `t[i] + 2` and `t[0]`?

### Exercise 2: Find the bug

This should add five numbers. What is wrong?

```text
for (i = 1; i <= 5; ++i)
    sum += t[i];
```

### Exercise 3: The poor level

Find the level with the **fewest** coins. Tip: which number must you start with?

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. Which index has the last number of a table with 12 numbers?
2. Where does the linker put a `const` table?
3. Why should a table have at most 256 bytes on this machine?
4. What happens if you write to `t[8]`, but the table has 8 places?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 11 -Answer least -Run
```

### File: [`answers/least.c`](0x000b_tables/answers/least.c)

```c
/* FILE: main.c */
/* REMOVE: g_found g_all g_most */
/** The fewest coins in one level. */
static unsigned char g_least;
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 4 | `static unsigned char g_least;` | The variable `g_least`: The fewest coins in one level. It lies in the RAM. Only this file can use it. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    g_least = 255;
    for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {
        if (g_coins[g_level] < g_least)
            g_least = g_coins[g_level];
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 9 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 10 | `g_least = 255;` | Puts `255` into `g_least`. `g_least`: The fewest coins in one level. |
| 11 | `for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {` | A loop. It begins with `g_level = 0`. It goes on while `g_level != LEVEL_COUNT` is true, and does `++g_level` after each round. `g_level`: Number of the level. `LEVEL_COUNT` is `5`: Number of levels. `!=` asks if both sides are different. |
| 12 | `if (g_coins[g_level] < g_least)` | Is `g_coins[g_level] < g_least` true? Then the next part runs. `g_coins`: Coins in each level. `g_level`: Number of the level. `g_least`: The fewest coins in one level. |
| 13 | `g_least = g_coins[g_level];` | Puts `g_coins[g_level]` into `g_least`. `g_least`: The fewest coins in one level. `g_coins`: Coins in each level. `g_level`: Number of the level. |
| 14 | `}` | The end of the loop, back to its beginning. |
| 15 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 16 | `}` | The end of the loop, back to its beginning. |
| 17 | `}` | The end of the function `main`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Make a table and read from it
2. Say what `const` changes
3. Walk through a table with a loop
4. Explain why writing past the end is dangerous

---

## Key Takeaways

1. A table is a row of boxes with one name.
2. The first place has the number 0. A table with 5 numbers ends at 4.
3. `const` puts a table into the ROM.
4. The index can be a variable, and a loop can walk through the table.
5. C never checks if the index is too big.

---

## Glossary

| **Word**     | **Meaning**                                          |
| ------------ | ---------------------------------------------------- |
| **Array**    | Another word for a table                             |
| **Constant** | Something that never changes                         |
| **Index**    | The number that says which place of a table you want |
| **Table**    | Many numbers in a row with one name                  |

---

## Additional Resources

- [Slides of this week](WEEK11-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK11a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 10](../WEEK10/WEEK10.md) | [All weeks](../README.md#syllabus) | [Week 12](../WEEK12/WEEK12.md)

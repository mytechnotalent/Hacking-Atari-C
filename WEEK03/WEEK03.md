# Week 3: Boxes with Names: Variables, Addresses and Registers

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

- Say what a variable is and where it lives
- Read a line such as `static unsigned char g_lives;`
- Copy one variable into another
- Name the registers A, X and Y

This week belongs to **Chapter 3: Boxes with names** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 2

Last week was about *One Step After the Other: main, Lines and the Debugger*. You should be able to explain these sentences in your own words:

- A C program starts at `main` and runs from top to bottom.
- Each step ends with a `;`.
- A comment is for people. The compiler skips it.
- The debugger stops the program and shows the RAM.
- Our programs never end. They wait in a loop without an end.

---

A game must remember things: the lives, the coins, the place of the hero. This week you learn how a program remembers.

---

## Part 1: A box with a name

The RAM is a row of 128 boxes. Each box holds one byte. Each box has a number, its **address**. The first one is box `$80`, and the last one is box `$FF`.

You could say: put 3 into box 154. But who remembers what box 154 is for? In C you give the box a name. A box with a name is a **variable**. The compiler picks an address for it.

Read `static unsigned char g_lives;` from right to left:

| **Word**   | **Meaning**                                              |
| ---------- | -------------------------------------------------------- |
| `g_lives`  | The name. We begin the names of such variables with `g_` |
| `char`     | The box is one byte big                                  |
| `unsigned` | The number is never below 0                              |
| `static`   | Only this file uses the variable                         |

`char` comes from _character_, because one letter fits into one byte. For us it is just the word for "one byte".

---

## Part 2: The sign = is an order

In math, `=` says that two sides are equal. In C it is an order: _take what stands at the right, and put it into the box at the left_.

The right side can be another box. `g_before = g_coins;` reads the coins and puts **the same number** into the other box. It is a copy. The coins keep their number.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0003_variables`](0x0003_variables)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK03/
|   +-- 0x0003_variables/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK03.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - Boxes with names

### Step 1: Review the Source Code

Here is the **complete** program: 24 lines, in the folder [`0x0003_variables`](0x0003_variables). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                         | **This week**          |
| ----------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0003_variables/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0003_variables/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Lives of the player. */
static unsigned char g_lives;
/** Coins of the player. */
static unsigned char g_coins;
/** Coins that the player had before. */
static unsigned char g_before;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 3;
    g_coins = 10;
    g_before = g_coins;
    g_coins = 25;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_lives;` | The variable `g_lives`: Lives of the player. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_coins;` | The variable `g_coins`: Coins of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_before;` | The variable `g_before`: Coins that the player had before. It lies in the RAM. Only this file can use it. |
| 17 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 18 | `g_lives = 3;` | Puts `3` into `g_lives`. `g_lives`: Lives of the player. |
| 19 | `g_coins = 10;` | Puts `10` into `g_coins`. `g_coins`: Coins of the player. |
| 20 | `g_before = g_coins;` | Puts `g_coins` into `g_before`. `g_before`: Coins that the player had before. `g_coins`: Coins of the player. |
| 21 | `g_coins = 25;` | Puts `25` into `g_coins`. `g_coins`: Coins of the player. |
| 22 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 23 | `}` | The end of the loop, back to its beginning. |
| 24 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 3 -Step
> stepWhile pc!=f02c
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_lives`    | 3          | `03`                |
| `$9B`       | `g_coins`    | 25         | `19`                |
| `$9C`       | `g_before`   | 10         | `0A`                |

Look at `g_before`. It holds 10, but `g_coins` is 25 now. When line `g_before = g_coins;` ran, there were 10 coins. What happened to the coins later does not change the copy.

> **Remember**
>
> A variable is not a rule. It is a box. It keeps its number until somebody puts in another one.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK03\0x0003_variables
PS> .\build.ps1 -Run
```

### Step 3: The workbench of the chip

The 6507 cannot move a number from box to box directly. It takes the number in its hand first. It has three hands, the **registers**:

| **Register**    | **What the compiler uses it for** |
| --------------- | --------------------------------- |
| **A**           | Nearly all math, and all copying  |
| **X** and **Y** | Counting, and picking from tables |

So a copy such as `g_before = g_coins;` needs two steps:

```text
lda g_coins      put the coins into A
sta g_before     put A into the box g_before
```

`lda` is short for _load A_, and `sta` for _store A_.

Now look at this line in the debugger, or in the black boxes near the end of this chapter. There is only the second step! The line above it has just put 10 into the coins, so the 10 is still in A. The compiler saw this, and left the first step out. It does such things all the time, and [chapter 14](../WEEK14/WEEK14.md) is about that. You do not have to write them. But whoever hacks a game must be able to read them.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 3 -Step
```

![The debugger](img/WEEK03-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK03a.md](WEEK03a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Write `g_coinz` in the last line, with a wrong letter:

```text
main.c:21: Error: Undeclared identifier 'g_coinz'
```

### What happened

An _identifier_ is a name, and _undeclared_ means: nobody told me about it. You must introduce every variable before you use it. That is a little work, but look what you get for it: the compiler finds your typing mistakes.

---

## Part 6: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

You have 3 lives. Would you like 99? The number stands behind a load step again:

The address is `$F01A`. In the cartridge this is byte `0x01A`.

```text
before
$F01A  A9 03     lda #$03

after
$F01A  A9 63     lda #$63
```

```powershell
PS> .\book\build_chapter.ps1 3 -At 0x01A -Old "A9 03" -New "A9 63" -Run
```

This is how people have cheated in games since there are games. In [chapter 34](../WEEK34/WEEK34.md) you will do the same with a real one.

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: On paper

What is in the boxes after each line? At the start both are 0.

| **Line**     | **`g_a`** | **`g_b`** |
| ------------ | --------- | --------- |
| `g_a = 5;`   |           |           |
| `g_b = g_a;` |           |           |
| `g_a = 9;`   |           |           |
| `g_a = g_b;` |           |           |

### Exercise 2: Keys

Add a variable `g_keys` with 7 keys. Where in the RAM does it lie?

### Exercise 3: Swap

Put 10 into `g_coins` and 25 into `g_before`. Now make both change places. It does not work with only two boxes. Why not?

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What is a variable?
2. What does `unsigned char` mean?
3. What is the difference between `=` in math and in C?
4. What does `lda` do?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 3 -Answer keys -Run
```

### File: [`answers/keys.c`](0x0003_variables/answers/keys.c)

```c
/* FILE: main.c */
/** Keys of the player. */
static unsigned char g_keys;
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `static unsigned char g_keys;` | The variable `g_keys`: Keys of the player. It lies in the RAM. Only this file can use it. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 3;
    g_coins = 10;
    g_before = g_coins;
    g_coins = 25;
    g_keys = 7;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 8 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 9 | `g_lives = 3;` | Puts `3` into `g_lives`. `g_lives`: Lives of the player. |
| 10 | `g_coins = 10;` | Puts `10` into `g_coins`. `g_coins`: Coins of the player. |
| 11 | `g_before = g_coins;` | Puts `g_coins` into `g_before`. `g_before`: Coins that the player had before. `g_coins`: Coins of the player. |
| 12 | `g_coins = 25;` | Puts `25` into `g_coins`. `g_coins`: Coins of the player. |
| 13 | `g_keys = 7;` | Puts `7` into `g_keys`. `g_keys`: Keys of the player. |
| 14 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 15 | `}` | The end of the loop, back to its beginning. |
| 16 | `}` | The end of the function `main`. |

### File: [`answers/swap.c`](0x0003_variables/answers/swap.c)

```c
/* FILE: main.c */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_coins = 10;
    g_before = 25;
    g_lives = g_coins;
    g_coins = g_before;
    g_before = g_lives;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 5 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 6 | `g_coins = 10;` | Puts `10` into `g_coins`. `g_coins`: Coins of the player. |
| 7 | `g_before = 25;` | Puts `25` into `g_before`. `g_before`: Coins that the player had before. |
| 8 | `g_lives = g_coins;` | Puts `g_coins` into `g_lives`. `g_lives`: Lives of the player. `g_coins`: Coins of the player. |
| 9 | `g_coins = g_before;` | Puts `g_before` into `g_coins`. `g_coins`: Coins of the player. `g_before`: Coins that the player had before. |
| 10 | `g_before = g_lives;` | Puts `g_lives` into `g_before`. `g_before`: Coins that the player had before. `g_lives`: Lives of the player. |
| 11 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 12 | `}` | The end of the loop, back to its beginning. |
| 13 | `}` | The end of the function `main`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Say what a variable is and where it lives
2. Read a line such as `static unsigned char g_lives;`
3. Copy one variable into another
4. Name the registers A, X and Y

---

## Key Takeaways

1. A variable is a box in the RAM with a name.
2. `=` takes the right side and puts it into the left side.
3. A copy does not change when the original changes.
4. The chip moves numbers with its registers A, X and Y.
5. _Undeclared identifier_ nearly always means a typing mistake.

---

## Glossary

| **Word**           | **Meaning**                                         |
| ------------------ | --------------------------------------------------- |
| **A, accumulator** | The register that does the math                     |
| **Address**        | The number of a box in memory                       |
| **Box**            | Our word for one place in memory. It holds one byte |
| **Register**       | A box inside a chip                                 |
| **Variable**       | A box with a name                                   |
| **X, Y**           | Two registers for counting and for tables           |

---

## Additional Resources

- [Slides of this week](WEEK03-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK03a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 2](../WEEK02/WEEK02.md) | [All weeks](../README.md#syllabus) | [Week 4](../WEEK04/WEEK04.md)

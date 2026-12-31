# Week 7: Asking Questions: if, else and Comparing Numbers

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

- Make a program choose with `if` and `else`
- Compare two numbers
- Put several lines into one block
- Turn a question around in a finished cartridge

This week belongs to **Chapter 7: Asking questions** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 6

Last week was about *Big Numbers and Cold Numbers: int and signed char*. You should be able to explain these sentences in your own words:

- A type says how big a box is, and how to read its bits.
- `unsigned int` has two bytes, with the lower one first.
- `signed char` can be below zero.
- `unsigned char` is the best choice on the Atari.
- The compiler does not warn you when a number does not fit.

---

Until now our programs were like a train: always along the same track. Now we build a switch.

---

## Part 1: Yes or no

```text
if (g_lives == 0)
    g_is_over = 1;
else
    g_is_over = 0;
```

In the brackets stands a question. If the answer is yes, the next line runs. If it is no, the line behind `else` runs. Never both.

You can ask these questions:

| **C**    | **Is true when**      |
| -------- | --------------------- |
| `a == b` | both are equal        |
| `a != b` | they are not equal    |
| `a < b`  | a is smaller          |
| `a <= b` | a is smaller or equal |
| `a > b`  | a is bigger           |
| `a >= b` | a is bigger or equal  |

`else` is optional. If there is nothing to do for _no_, leave it out.

If more than one line belongs to a question, put `{` and `}` around them. Such a group of lines is a **block**.

---

## Part 2: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0007_questions`](0x0007_questions)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK07/
|   +-- 0x0007_questions/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK07.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 3: Hands-On Tutorial - Asking questions

### Step 1: Review the Source Code

Every game ends with two questions: is it over? And is this a new record?

Here is the **complete** program: 33 lines, in the folder [`0x0007_questions`](0x0007_questions). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                         | **This week**          |
| ----------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0007_questions/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0007_questions/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Lives of the player. */
static unsigned char g_lives;
/** Points of the player. */
static unsigned char g_score;
/** The best points so far. */
static unsigned char g_best;
/** 1 if the game is over, else 0. */
static unsigned char g_is_over;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 0;
    g_score = 70;
    g_best = 50;
    if (g_lives == 0)
        g_is_over = 1;
    else
        g_is_over = 0;
    if (g_score > g_best) {
        g_best = g_score;
        g_score = 0;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_lives;` | The variable `g_lives`: Lives of the player. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_score;` | The variable `g_score`: Points of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_best;` | The variable `g_best`: The best points so far. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_is_over;` | The variable `g_is_over`: 1 if the game is over, else 0. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_lives = 0;` | Puts `0` into `g_lives`. `g_lives`: Lives of the player. |
| 21 | `g_score = 70;` | Puts `70` into `g_score`. `g_score`: Points of the player. |
| 22 | `g_best = 50;` | Puts `50` into `g_best`. `g_best`: The best points so far. |
| 23 | `if (g_lives == 0)` | Is `g_lives == 0` true? Then the next part runs. `g_lives`: Lives of the player. `==` asks if both sides are the same. |
| 24 | `g_is_over = 1;` | Puts `1` into `g_is_over`. `g_is_over`: 1 if the game is over, else 0. |
| 25 | `else` | If not, the next part runs. |
| 26 | `g_is_over = 0;` | Puts `0` into `g_is_over`. `g_is_over`: 1 if the game is over, else 0. |
| 27 | `if (g_score > g_best) {` | Is `g_score > g_best` true? Then the next part runs. `g_score`: Points of the player. `g_best`: The best points so far. |
| 28 | `g_best = g_score;` | Puts `g_score` into `g_best`. `g_best`: The best points so far. `g_score`: Points of the player. |
| 29 | `g_score = 0;` | Puts `0` into `g_score`. `g_score`: Points of the player. |
| 30 | `}` | The end of this part. |
| 31 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 32 | `}` | The end of the loop, back to its beginning. |
| 33 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 7 -Step
> stepWhile pc!=f04d
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_lives`    | 0          | `00`                |
| `$9B`       | `g_score`    | 0          | `00`                |
| `$9C`       | `g_best`     | 70         | `46`                |
| `$9D`       | `g_is_over`  | 1          | `01`                |

There are no lives left, so the game is over. 70 points are more than 50, so 70 is the new best score, and the points go back to 0.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK07\0x0007_questions
PS> .\build.ps1 -Run
```

### Step 3: How the chip chooses

The chip has no word for `if`. It has two steps for it: one compares, and the other one **jumps**. For `if (g_lives == 0)` the compiler makes this:

```text
lda g_lives      load the lives
bne ...          not 0? Then jump over the next part
```

`bne` means _branch if not equal_. A **branch** is a jump that happens only sometimes. Its brother `beq` jumps _if equal_. Every decision in every game of this machine is made of a few such steps.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 7 -Step
```

![The debugger](img/WEEK07-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK07a.md](WEEK07a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 4: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Write a single `=` in the first question: `if (g_lives = 0)`.

### What happened

There is no message! But `g_is_over` is 0 now: the game never ends. The line does not ask, it **puts** 0 into the lives. And then C looks at this 0 and says: 0 means no.

> **Watch out**
>
> `==` asks, `=` changes. This is the most famous mistake in C.

An answer is a number, too: no is 0, and yes is everything else. So `if (g_lives)` means: if there are lives left.

---

## Part 5: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

`bne` is the byte `D0`, and `beq` is `F0`. If you put one in place of the other, the answer turns around. The byte behind it says how far to jump, and it stays as it is:

The address is `$F02C`. In the cartridge this is byte `0x02C`.

```text
before
$F02C  D0 05     bne $f033

after
$F02C  F0 05     beq $f033
```

```powershell
PS> .\book\build_chapter.ps1 7 -At 0x02C -Old "D0 05" -New "F0 05" -Run
```

No lives, and the game is not over! Such a change of one single byte is the oldest trick for copy protection and for endless lives.

---

## Part 6: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Yes or no?

`a` is 5 and `b` is 9. Which are true? `a < b`, `a == 9`, `a != b`, `b <= 9`, `a`

### Exercise 2: Tickets

A ticket costs 5 for children below 14, and 9 for everybody else. Put the age into `g_lives` and the price into `g_score`.

### Exercise 3: Not enough

A player has 3 coins and wants to pay 5. Write it so that nobody gets rich: take the coins only if there are enough.

---

## Part 7: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What is the difference between `=` and `==`?
2. When do you need `{` and `}`?
3. What does `if (x)` ask?
4. What does `bne` do?

---

## Part 8: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 7 -Answer pay -Run
```

### File: [`answers/pay.c`](0x0007_questions/answers/pay.c)

```c
/* FILE: main.c */
/* REMOVE: g_lives g_score g_best g_is_over */
/** Coins of the player. */
static unsigned char g_coins;

/** Coins that the player has to pay. */
static unsigned char g_price;
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 4 | `static unsigned char g_coins;` | The variable `g_coins`: Coins of the player. It lies in the RAM. Only this file can use it. |
| 7 | `static unsigned char g_price;` | The variable `g_price`: Coins that the player has to pay. It lies in the RAM. Only this file can use it. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    g_coins = 3;
    g_price = 5;
    if (g_coins >= g_price)
        g_coins -= g_price;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 12 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 13 | `g_coins = 3;` | Puts `3` into `g_coins`. `g_coins`: Coins of the player. |
| 14 | `g_price = 5;` | Puts `5` into `g_price`. `g_price`: Coins that the player has to pay. |
| 15 | `if (g_coins >= g_price)` | Is `g_coins >= g_price` true? Then the next part runs. `g_coins`: Coins of the player. `g_price`: Coins that the player has to pay. `>=` means: bigger, or the same. |
| 16 | `g_coins -= g_price;` | Takes `g_price` away from `g_coins`. `g_coins`: Coins of the player. `g_price`: Coins that the player has to pay. |
| 17 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 18 | `}` | The end of the loop, back to its beginning. |
| 19 | `}` | The end of the function `main`. |

### File: [`answers/ticket.c`](0x0007_questions/answers/ticket.c)

```c
/* FILE: main.c */
/* REMOVE: g_best g_is_over */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 12;
    if (g_lives < 14)
        g_score = 5;
    else
        g_score = 9;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `g_lives = 12;` | Puts `12` into `g_lives`. `g_lives`: Lives of the player. |
| 8 | `if (g_lives < 14)` | Is `g_lives < 14` true? Then the next part runs. `g_lives`: Lives of the player. |
| 9 | `g_score = 5;` | Puts `5` into `g_score`. `g_score`: Points of the player. |
| 10 | `else` | If not, the next part runs. |
| 11 | `g_score = 9;` | Puts `9` into `g_score`. `g_score`: Points of the player. |
| 12 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 13 | `}` | The end of the loop, back to its beginning. |
| 14 | `}` | The end of the function `main`. |

---

## Part 9: Summary and Review

### What We Accomplished

Now you can:

1. Make a program choose with `if` and `else`
2. Compare two numbers
3. Put several lines into one block
4. Turn a question around in a finished cartridge

---

## Key Takeaways

1. `if` asks a question, and `else` is the other way.
2. `==` asks, `=` changes a box.
3. 0 means no, and every other number means yes.
4. Brackets `{ }` put several lines together.
5. The chip compares, and then it jumps or it does not.

---

## Glossary

| **Word**   | **Meaning**                                             |
| ---------- | ------------------------------------------------------- |
| **Block**  | Some lines of C between two brackets                    |
| **Branch** | A step of the chip that jumps only if something is true |

---

## Additional Resources

- [Slides of this week](WEEK07-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK07a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 6](../WEEK06/WEEK06.md) | [All weeks](../README.md#syllabus) | [Week 8](../WEEK08/WEEK08.md)

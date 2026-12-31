# Week 6: Big Numbers and Cold Numbers: int and signed char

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

- Pick the right type for a number
- Take a big number apart into two bytes
- Explain how a byte can hold a number below zero
- Say what a second byte costs

This week belongs to **Chapter 6: Big numbers and cold numbers** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 5

Last week was about *Plus and Minus: Adding, Counting and the Edge of a Byte*. You should be able to explain these sentences in your own words:

- `+=`, `-=`, `++` and `--` change the number in a box.
- A byte wraps around at both ends, without a message.
- The compiler works out sums of fixed numbers by itself.
- `adc` adds, `dec` takes 1 away.

---

A byte ends at 255. But a player can have 5,000 points, and it can be 3 degrees below zero. This week you learn other kinds of boxes.

---

## Part 1: Three kinds of boxes

A box for a number has a **type**. The type says how big the box is, and how to read the bits in it:

| **Type**        | **Bytes** | **Smallest** | **Biggest** |
| --------------- | --------- | ------------ | ----------- |
| `unsigned char` | 1         | 0            | 255         |
| `signed char`   | 1         | -128         | 127         |
| `unsigned int`  | 2         | 0            | 65,535      |

`int` comes from _integer_, a whole number.

---

## Part 2: Two bytes

`g_big` is 300 at the end. How does this fit into two bytes? The upper byte counts how many times 256 fits, and the lower byte is the rest: 300 is 1 times 256, plus 44.

The program takes the number apart:

- `g_low = g_big;` cuts off the upper byte. 44 is left.
- `g_high = g_big >> 8;` moves all bits eight places to the right. Now the upper byte stands at the bottom. The sign `>>` is explained in [chapter 10](../WEEK10/WEEK10.md).

---

## Part 3: Below zero

`g_cold` is 2, and we take 5 away. As an `unsigned char` the result would be 253. As a `signed char` it is -3. **The bits are the same.** The type only says how you want to read them.

The trick is that -3 is the number that gives 0 when you add 3. And 253 + 3 is 256, which wraps around to 0. So the chip needs no extra steps for numbers below zero.

---

## Part 4: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0006_sizes`](0x0006_sizes)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK06/
|   +-- 0x0006_sizes/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK06.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 5: Hands-On Tutorial - Big numbers and cold numbers

### Step 1: Review the Source Code

Here is the **complete** program: 28 lines, in the folder [`0x0006_sizes`](0x0006_sizes). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0006_sizes/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0006_sizes/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** A number with two bytes. */
static unsigned int g_big;
/** The lower byte of the big number. */
static unsigned char g_low;
/** The upper byte of the big number. */
static unsigned char g_high;
/** A number that can be below zero. */
static signed char g_cold;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_big = 250;
    g_big += 50;
    g_low = g_big;
    g_high = g_big >> 8;
    g_cold = 2;
    g_cold -= 5;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned int g_big;` | The variable `g_big`: A number with two bytes. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_low;` | The variable `g_low`: The lower byte of the big number. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_high;` | The variable `g_high`: The upper byte of the big number. It lies in the RAM. Only this file can use it. |
| 14 | `static signed char g_cold;` | The variable `g_cold`: A number that can be below zero. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_big = 250;` | Puts `250` into `g_big`. `g_big`: A number with two bytes. |
| 21 | `g_big += 50;` | Adds `50` to `g_big`. `g_big`: A number with two bytes. |
| 22 | `g_low = g_big;` | Puts `g_big` into `g_low`. `g_low`: The lower byte of the big number. `g_big`: A number with two bytes. |
| 23 | `g_high = g_big >> 8;` | Puts `g_big >> 8` into `g_high`. `g_high`: The upper byte of the big number. `g_big`: A number with two bytes. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 24 | `g_cold = 2;` | Puts `2` into `g_cold`. `g_cold`: A number that can be below zero. |
| 25 | `g_cold -= 5;` | Takes `5` away from `g_cold`. `g_cold`: A number that can be below zero. |
| 26 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 27 | `}` | The end of the loop, back to its beginning. |
| 28 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 6 -Step
> stepWhile pc!=f04b
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_big`      | 44         | `2C`                |
| `$9B`       | `g_big[1]`   | 1          | `01`                |
| `$9C`       | `g_low`      | 44         | `2C`                |
| `$9D`       | `g_high`     | 1          | `01`                |
| `$9E`       | `g_cold`     | 253        | `FD`                |

`g_big` needs two boxes. The lower byte `2C` comes first, and then the upper byte `01`. All chips of this family store big numbers in this order, with the small end first. Remember it for the day when you look for a score in a game.

The debugger shows `FD` for `g_cold`, which is 253. It does not know that you want to read it as -3.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK06\0x0006_sizes
PS> .\build.ps1 -Run
```

### Step 3: Which one should you take?

On the Atari the answer is nearly always `unsigned char`. The chip can only add one byte at a time. Look at the steps for `g_big += 50;` near the end of this chapter: it adds the lower byte, and then it must care for the upper one. A number with two bytes needs twice the RAM, and about twice the time.

> **Remember**
>
> Use `unsigned char` until you have a good reason for something else. None of the four games in this course has a single `int`.

And how do they count 9,999 points? You will see in [chapter 25](../WEEK25/WEEK25.md). There is a nice trick.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 6 -Step
```

![The debugger](img/WEEK06-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK06a.md](WEEK06a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 6: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Turn `static unsigned int g_big;` into `static unsigned char g_big;`. What will be in the boxes?

### What happened

`g_low` is still 44. But `g_high` is 0. The upper byte has gone, because the box has no place for it any more. There was no message.

So the compiler finds wrong **names**. Wrong **sizes** you must find yourself.

---

## Part 7: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

It is too warm. Change the 2 degrees to 4 degrees below zero. As a byte this is 256 - 4 = 252, or `FC`:

The address is `$F03E`. In the cartridge this is byte `0x03E`.

```text
before
$F03E  A9 02     lda #$02

after
$F03E  A9 FC     lda #$fc
```

```powershell
PS> .\book\build_chapter.ps1 6 -At 0x03E -Old "A9 02" -New "A9 FC" -Run
```

At the end there is `F7` in the box: 247, or 9 degrees below zero.

---

## Part 8: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Which type?

Which type would you take for: the lives of a player, a temperature in winter, points up to 9,999, the column of a sprite from 0 to 159?

### Exercise 2: Apart

Which two bytes are in the RAM for 1,000, and in which order?

### Exercise 3: Coins

A player has 200 coins, finds 100, and pays 20. Change the program with `g_big`. Which numbers are in `g_low` and `g_high`?

---

## Part 9: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How many bytes has an `unsigned int`?
2. What does `x >> 8` give you, if `x` has two bytes?
3. Which byte is -1?
4. Why do we avoid `int` on the Atari?

---

## Part 10: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 6 -Answer coins -Run
```

### File: [`answers/coins.c`](0x0006_sizes/answers/coins.c)

```c
/* FILE: main.c */
/* REMOVE: g_cold */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_big = 200;
    g_big += 100;
    g_big -= 20;
    g_low = g_big;
    g_high = g_big >> 8;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `g_big = 200;` | Puts `200` into `g_big`. `g_big`: A number with two bytes. |
| 8 | `g_big += 100;` | Adds `100` to `g_big`. `g_big`: A number with two bytes. |
| 9 | `g_big -= 20;` | Takes `20` away from `g_big`. `g_big`: A number with two bytes. |
| 10 | `g_low = g_big;` | Puts `g_big` into `g_low`. `g_low`: The lower byte of the big number. `g_big`: A number with two bytes. |
| 11 | `g_high = g_big >> 8;` | Puts `g_big >> 8` into `g_high`. `g_high`: The upper byte of the big number. `g_big`: A number with two bytes. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 12 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 13 | `}` | The end of the loop, back to its beginning. |
| 14 | `}` | The end of the function `main`. |

---

## Part 11: Summary and Review

### What We Accomplished

Now you can:

1. Pick the right type for a number
2. Take a big number apart into two bytes
3. Explain how a byte can hold a number below zero
4. Say what a second byte costs

---

## Key Takeaways

1. A type says how big a box is, and how to read its bits.
2. `unsigned int` has two bytes, with the lower one first.
3. `signed char` can be below zero.
4. `unsigned char` is the best choice on the Atari.
5. The compiler does not warn you when a number does not fit.

---

## Glossary

| **Word**   | **Meaning**                                   |
| ---------- | --------------------------------------------- |
| **Signed** | A number that can be below 0                  |
| **Type**   | How big a number is, and if it can be below 0 |

---

## Additional Resources

- [Slides of this week](WEEK06-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK06a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 5](../WEEK05/WEEK05.md) | [All weeks](../README.md#syllabus) | [Week 7](../WEEK07/WEEK07.md)

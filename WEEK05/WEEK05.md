# Week 5: Plus and Minus: Adding, Counting and the Edge of a Byte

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

- Change a variable with `+` and `-`
- Use the short forms `+=`, `-=`, `++` and `--`
- Say what happens at 255 and at 0
- See how the chip adds

This week belongs to **Chapter 5: Plus and minus** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 4

Last week was about *Counting Like a Computer: Bits, Bytes and Hex*. You should be able to explain these sentences in your own words:

- A bit is 0 or 1. Eight bits are a byte.
- A byte goes from 0 to 255.
- One hex digit is four bits. C writes hex numbers with `0x`.
- The debugger shows all numbers as hex numbers.
- A number that is too big wraps around, without a message.

---

Points go up, lives go down. A game counts all the time. This week your boxes learn to count.

---

## Part 1: A box on both sides

```text
g_score = g_score + 10;
```

In math this would be nonsense. In C it is an order: read the box, add 10, and put the result back into the same box. The old number is gone, and the new one is 10 bigger.

This happens so often that C has short forms for it:

| **Short** | **Long**     |
| --------- | ------------ |
| `a += 5;` | `a = a + 5;` |
| `a -= 5;` | `a = a - 5;` |
| `++a;`    | `a = a + 1;` |
| `--a;`    | `a = a - 1;` |

---

## Part 2: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0005_math`](0x0005_math)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK05/
|   +-- 0x0005_math/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK05.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 3: Hands-On Tutorial - Plus and minus

### Step 1: Review the Source Code

Here is the **complete** program: 31 lines, in the folder [`0x0005_math`](0x0005_math). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                       | **What it is**                         | **This week**          |
| ------------------------------ | -------------------------------------- | ---------------------- |
| [`main.c`](0x0005_math/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0005_math/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Points of the player. */
static unsigned char g_score;
/** Lives of the player. */
static unsigned char g_lives;
/** A number that gets too big. */
static unsigned char g_over;
/** A number that gets too small. */
static unsigned char g_under;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_score = 5 + 3;
    g_score = g_score + 10;
    g_score += 10;
    g_lives = 3;
    --g_lives;
    g_over = 250;
    g_over += 10;
    g_under = 3;
    g_under -= 5;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_score;` | The variable `g_score`: Points of the player. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_lives;` | The variable `g_lives`: Lives of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_over;` | The variable `g_over`: A number that gets too big. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_under;` | The variable `g_under`: A number that gets too small. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_score = 5 + 3;` | Puts `5 + 3` into `g_score`. `g_score`: Points of the player. |
| 21 | `g_score = g_score + 10;` | Puts `g_score + 10` into `g_score`. `g_score`: Points of the player. |
| 22 | `g_score += 10;` | Adds `10` to `g_score`. `g_score`: Points of the player. |
| 23 | `g_lives = 3;` | Puts `3` into `g_lives`. `g_lives`: Lives of the player. |
| 24 | `--g_lives;` | Takes 1 away from `g_lives`. `g_lives`: Lives of the player. |
| 25 | `g_over = 250;` | Puts `250` into `g_over`. `g_over`: A number that gets too big. |
| 26 | `g_over += 10;` | Adds `10` to `g_over`. `g_over`: A number that gets too big. |
| 27 | `g_under = 3;` | Puts `3` into `g_under`. `g_under`: A number that gets too small. |
| 28 | `g_under -= 5;` | Takes `5` away from `g_under`. `g_under`: A number that gets too small. |
| 29 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 30 | `}` | The end of the loop, back to its beginning. |
| 31 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 5 -Step
> stepWhile pc!=f04f
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_score`    | 28         | `1C`                |
| `$9B`       | `g_lives`    | 2          | `02`                |
| `$9C`       | `g_over`     | 4          | `04`                |
| `$9D`       | `g_under`    | 254        | `FE`                |

Go through the lines with a pencil. 8, then 18, then 28 points. 3 lives, then 2. But the last two boxes are strange.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK05\0x0005_math
PS> .\build.ps1 -Run
```

### Step 3: Over the edge

250 + 10 is 260. But a byte ends at 255. So the number starts again at 0, and 4 is left: 260 - 256 = 4. Nobody warns you.

It works in the other direction, too. 3 - 5 goes below 0 and comes back from the top: 254. Now think of a game. The player has 3 coins and pays 5. Suddenly the player is rich! Real games had this bug.

> **Remember**
>
> Before you subtract, ask if there is enough. Before you add, ask if there is room.

Next week you learn a box that is big enough for 260. And in [chapter 7](../WEEK07/WEEK07.md) you learn to ask.

### Step 4: What the chip does

Look at the black boxes near the end of this chapter. Here is what the compiler made of three lines:

| **C**              | **Steps of the chip**                           |                                                          |
| ------------------ | ----------------------------------------------- | -------------------------------------------------------- |
| `g_score = 5 + 3;` | `lda #$08` and `sta g_score`                    | The compiler has done the math already                   |
| `g_score += 10;`   | `lda #$0a`, `clc`, `adc g_score`, `sta g_score` | Load the 10, forget the old carry, add the points, store |
| `--g_lives;`       | `dec g_lives`                                   | One step is enough                                       |

There is no `5 + 3` in the cartridge. If a sum has only fixed numbers, it costs nothing. So write what is easy to understand: `60 * 5` is better than `300`, if you mean five seconds.

The **carry** is a note that the chip makes for itself: _the last sum was too big, one is left over_. `clc` clears this note before a new sum. You do the same when you add on paper.

### Step 5: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 5 -Step
```

![The debugger](img/WEEK05-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK05a.md](WEEK05a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 4: Breaking It on Purpose

### Step 6: Make a Mistake, and Look What Happens

Forget the `=` in the short form, and write `g_score + 10;`:

```text
main.c:22: Error: Statement has no effect
```

### What happened

The line works out a sum and throws it away. For C this is allowed. But our script turns every warning into an error, because nearly always a real mistake is behind it.

---

## Part 5: Hacking the Cartridge

### Step 7: Change the Finished Cartridge

Ten points for each star are not much. Find the line `g_score += 10;` in the cartridge. It begins with `A9`, and the `0A` behind it is the 10:

The address is `$F025`. In the cartridge this is byte `0x025`.

```text
before
$F025  A9 0A     lda #$0a

after
$F025  A9 64     lda #$64
```

```powershell
PS> .\book\build_chapter.ps1 5 -At 0x025 -Old "A9 0A" -New "A9 64" -Run
```

`64` is 100. Now the box shows 118, which is `76`.

---

## Part 6: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: At the edge

All variables are bytes. What is the result? `200 + 100`, `0 - 1`, `128 + 128`, `10 - 20`

### Exercise 2: Shop

A player has 100 coins, finds 25, buys a sword for 60 and loses 1. Write the program with `g_score`. What is left?

### Exercise 3: The way around

You want to go from 250 to 5 with one `+=`. Which number do you add?

---

## Part 7: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What is the long form of `++a;`?
2. What is 255 + 1 in a byte?
3. Why does `60 * 5` cost no time?
4. What is the carry?

---

## Part 8: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 5 -Answer shop -Run
```

### File: [`answers/shop.c`](0x0005_math/answers/shop.c)

```c
/* FILE: main.c */
/* REMOVE: g_lives g_over g_under */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_score = 100;
    g_score += 25;
    g_score -= 60;
    --g_score;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `g_score = 100;` | Puts `100` into `g_score`. `g_score`: Points of the player. |
| 8 | `g_score += 25;` | Adds `25` to `g_score`. `g_score`: Points of the player. |
| 9 | `g_score -= 60;` | Takes `60` away from `g_score`. `g_score`: Points of the player. |
| 10 | `--g_score;` | Takes 1 away from `g_score`. `g_score`: Points of the player. |
| 11 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 12 | `}` | The end of the loop, back to its beginning. |
| 13 | `}` | The end of the function `main`. |

---

## Part 9: Summary and Review

### What We Accomplished

Now you can:

1. Change a variable with `+` and `-`
2. Use the short forms `+=`, `-=`, `++` and `--`
3. Say what happens at 255 and at 0
4. See how the chip adds

---

## Key Takeaways

1. `+=`, `-=`, `++` and `--` change the number in a box.
2. A byte wraps around at both ends, without a message.
3. The compiler works out sums of fixed numbers by itself.
4. `adc` adds, `dec` takes 1 away.

---

## Glossary

| **Word**  | **Meaning**                                                |
| --------- | ---------------------------------------------------------- |
| **Carry** | The one that is left over when a sum is bigger than a byte |

---

## Additional Resources

- [Slides of this week](WEEK05-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK05a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 4](../WEEK04/WEEK04.md) | [All weeks](../README.md#syllabus) | [Week 6](../WEEK06/WEEK06.md)

# Week 14: What the Compiler Makes: Every Line Has a Price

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

- Say how many cycles fit into one line of the TV
- Measure a piece of C with the timer
- Choose the fast way to write something
- Doubt a measurement

This week belongs to **Chapter 14: What the compiler makes** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 13

Last week was about *More Than One File: Headers, Modules and the Linker*. You should be able to explain these sentences in your own words:

- A module is a C file with everything that belongs together.
- The header says what others may use.
- `static` hides a name in its file, and `extern` announces one.
- The compiler works file by file, and the linker puts everything together.
- Names in our modules begin with the name of the module, such as `PlayerLose`.

---

In the next part you will draw. Then every moment counts, because the TV does not wait. This week you learn what a line of C costs.

---

## Part 1: The clock ticks

The chip has a clock that ticks 1,193,182 times in a second. One tick is a **cycle**. Every step of the chip takes between 2 and 7 of them.

While the TV draws one line, the clock ticks **76 times**. That is all you have for one line. A whole picture has 262 lines, so it is 19,912 cycles.

---

## Part 2: The stopwatch

The RIOT has a **timer**. You put a number into it, and it counts down to 0 on its own, while your program works. With `RIOT.tim8t` it counts one down in every 8 cycles.

**A look into [`main.c`](0x000e_compiler/main.c):**

```c
void SlowWay(void) {
    RIOT.tim8t = 255;
    g_slow = g_number * g_number;
    g_slow_time = 255 - RIOT.intim;
}
```

Start at 255, do the work, and read in `RIOT.intim` what is left. 255 minus the rest is the time that is over.

---

## Part 3: Two ways to 81

Both functions work out 9 times 9.

- `SlowWay` uses the sign for times. The 6507 **cannot multiply**, so the compiler calls a little program from its library. It goes through all eight bits.
- `FastWay` uses a shift. `g_number << 3` is 8 times 9, and one more 9 makes 81. This works only for 9. But if you know that you want 9 times, it is all you need.

---

## Part 4: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x000e_compiler`](0x000e_compiler)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK14/
|   +-- 0x000e_compiler/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK14.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 5: Hands-On Tutorial - What the compiler makes

### Step 1: Review the Source Code

Here is the **complete** program: 47 lines, in the folder [`0x000e_compiler`](0x000e_compiler). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                           | **What it is**                         | **This week**                                |
| ---------------------------------- | -------------------------------------- | -------------------------------------------- |
| [`main.c`](0x000e_compiler/main.c) | The main loop. Here the program begins | new or changed: `SlowWay`, `FastWay`, `main` |

#### File: [`main.c`](0x000e_compiler/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include <atari2600.h>

/** Number that is multiplied. */
unsigned char g_number;
/** The result of the slow way. */
unsigned char g_slow;
/** The result of the fast way. */
unsigned char g_fast;
/** Time of the slow way. 1 is 8 cycles. */
unsigned char g_slow_time;
/** Time of the fast way. 1 is 8 cycles. */
unsigned char g_fast_time;

/**
 * @brief Multiplies with the sign for times.
 */
void SlowWay(void) {
    RIOT.tim8t = 255;
    g_slow = g_number * g_number;
    g_slow_time = 255 - RIOT.intim;
}

/**
 * @brief Moves the bits and adds. This only works for 9.
 */
void FastWay(void) {
    RIOT.tim8t = 255;
    g_fast = (g_number << 3) + g_number;
    g_fast_time = 255 - RIOT.intim;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_number = 9;
    SlowWay();
    FastWay();
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 10 | `unsigned char g_number;` | The variable `g_number`: Number that is multiplied. It lies in the RAM. |
| 12 | `unsigned char g_slow;` | The variable `g_slow`: The result of the slow way. It lies in the RAM. |
| 14 | `unsigned char g_fast;` | The variable `g_fast`: The result of the fast way. It lies in the RAM. |
| 16 | `unsigned char g_slow_time;` | The variable `g_slow_time`: Time of the slow way. It lies in the RAM. |
| 18 | `unsigned char g_fast_time;` | The variable `g_fast_time`: Time of the fast way. It lies in the RAM. |
| 23 | `void SlowWay(void) {` | The function `SlowWay` begins here. Multiplies with the sign for times. |
| 24 | `RIOT.tim8t = 255;` | Puts `255` into `RIOT.tim8t`. |
| 25 | `g_slow = g_number * g_number;` | Puts `g_number * g_number` into `g_slow`. `g_slow`: The result of the slow way. `g_number`: Number that is multiplied. |
| 26 | `g_slow_time = 255 - RIOT.intim;` | Puts `255 - RIOT.intim` into `g_slow_time`. `RIOT.intim` has the time that is left. `g_slow_time`: Time of the slow way. |
| 27 | `}` | The end of the function `SlowWay`. |
| 32 | `void FastWay(void) {` | The function `FastWay` begins here. Moves the bits and adds. |
| 33 | `RIOT.tim8t = 255;` | Puts `255` into `RIOT.tim8t`. |
| 34 | `g_fast = (g_number << 3) + g_number;` | Puts `(g_number << 3) + g_number` into `g_fast`. `g_fast`: The result of the fast way. `g_number`: Number that is multiplied. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 35 | `g_fast_time = 255 - RIOT.intim;` | Puts `255 - RIOT.intim` into `g_fast_time`. `RIOT.intim` has the time that is left. `g_fast_time`: Time of the fast way. |
| 36 | `}` | The end of the function `FastWay`. |
| 41 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 42 | `g_number = 9;` | Puts `9` into `g_number`. `g_number`: Number that is multiplied. |
| 43 | `SlowWay();` | Calls the function `SlowWay`: Multiplies with the sign for times. After that, the program goes on here. |
| 44 | `FastWay();` | Calls the function `FastWay`: Moves the bits and adds. After that, the program goes on here. |
| 45 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 46 | `}` | The end of the loop, back to its beginning. |
| 47 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 14 -Step
> stepWhile pc!=f05f
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable**  | **Number** | **In the debugger** |
| ----------- | ------------- | ---------- | ------------------- |
| `$9A`       | `g_number`    | 9          | `09`                |
| `$9B`       | `g_slow`      | 81         | `51`                |
| `$9C`       | `g_fast`      | 81         | `51`                |
| `$9D`       | `g_slow_time` | 36         | `24`                |
| `$9E`       | `g_fast_time` | 4          | `04`                |

Both results are 81. But look at the times: 36 and 4. So the slow way takes about 36 times 8 cycles. That is 288, nearly **four lines** of the TV! The fast way takes about 32, and the stopwatch itself is a part of that.

Look at the steps near the end of this chapter. The fast way has seven of them. The slow way fills more than a page.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK14\0x000e_compiler
PS> .\build.ps1 -Run
```

### Step 3: The price list

We have measured these lines on their own, without the stopwatch:

| **C**      | **Cycles**                                 |
| ---------- | ------------------------------------------ |
| `++x;`     | 6                                          |
| `x /= 8;`  | 14, because it becomes a shift             |
| `x *= 10;` | 22, because it becomes shifts and one plus |
| `x *= 7;`  | 70                                         |
| `x *= x;`  | 284                                        |
| `x /= 10;` | 578                                        |

Dividing by 10 takes more than **seven whole lines** of the TV. None of the games in this course does it.

> **How to write fast C for the Atari**
>
> 1. Use `unsigned char`.
> 2. Use global `static` variables, and at most one parameter.
> 3. Multiply and divide by 2, 4, 8 and 16.
> 4. If you need the result of something slow, put all results into a table.

Number 4 is a secret of all old games. Jumps, curves, the ways of enemies: somebody has worked them out before, and the game only looks them up.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 14 -Step
```

![The debugger](img/WEEK14-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK14a.md](WEEK14a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 6: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Write `RIOT.tim1t` in place of `RIOT.tim8t`, in both functions. This timer counts **every** cycle, so it should be more exact.

### What happened

Now the fast way shows 28, and the slow way shows 27! Is the slow way faster? No. 284 cycles do not fit into a byte. The timer ran down to 0, wrapped around, and went on counting. The number looks fine, and it is nonsense.

This is a lesson about measuring, not about C. Ask yourself for each result: **can this be true?**

---

## Part 7: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

The fast way shifts three times, and each shift is the byte `0A`. Replace the last one by `EA`. This is the step `nop`, _no operation_. It does nothing, and it takes just as long:

The address is `$F040`. In the cartridge this is byte `0x040`.

```text
before
$F040  0A        asl a
$F041  0A        asl a
$F042  0A        asl a

after
$F040  0A        asl a
$F041  0A        asl a
$F042  EA        nop
```

```powershell
PS> .\book\build_chapter.ps1 14 -At 0x040 -Old "0A 0A 0A" -New "0A 0A EA" -Run
```

Now it is 4 times 9, plus 9, so 45. The debugger shows `2D`. `EA` is the best friend of all hackers. It switches a step off, and everything behind it stays at its place.

---

## Part 8: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: How many fit?

How many times does `++x;` fit into one line of the TV? And how many times does `x /= 10;` fit into 4,500 cycles, the time that a game has for thinking in each picture?

### Exercise 2: Which is faster?

Which one would you take, and why? `x * 16` or `x * 15`; an `unsigned int` or an `unsigned char` for the lives; `x / 8` or `x / 10`.

### Exercise 3: Times ten

Change both ways so that they work out 9 times 10. The fast way needs two shifts. Compare the times. You will be surprised.

---

## Part 9: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How many cycles does a line of the TV have?
2. What does `RIOT.tim8t` count?
3. Why do old games have so many tables?
4. What does `EA` do?

---

## Part 10: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 14 -Answer ten -Run
```

### File: [`answers/ten.c`](0x000e_compiler/answers/ten.c)

```c
/* FILE: main.c */
/**
 * @brief Multiplies with the sign for times.
 */
void SlowWay(void) {
    RIOT.tim8t = 255;
    g_slow = g_number * 10;
    g_slow_time = 255 - RIOT.intim;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 5 | `void SlowWay(void) {` | The function `SlowWay` begins here. Multiplies with the sign for times. |
| 6 | `RIOT.tim8t = 255;` | Puts `255` into `RIOT.tim8t`. |
| 7 | `g_slow = g_number * 10;` | Puts `g_number * 10` into `g_slow`. `g_slow`: The result of the slow way. `g_number`: Number that is multiplied. |
| 8 | `g_slow_time = 255 - RIOT.intim;` | Puts `255 - RIOT.intim` into `g_slow_time`. `RIOT.intim` has the time that is left. `g_slow_time`: Time of the slow way. |
| 9 | `}` | The end of the function `SlowWay`. |

```c
/**
 * @brief Moves the bits and adds. This only works for 10.
 */
void FastWay(void) {
    RIOT.tim8t = 255;
    g_fast = (g_number << 3) + (g_number << 1);
    g_fast_time = 255 - RIOT.intim;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 14 | `void FastWay(void) {` | The function `FastWay` begins here. Moves the bits and adds. |
| 15 | `RIOT.tim8t = 255;` | Puts `255` into `RIOT.tim8t`. |
| 16 | `g_fast = (g_number << 3) + (g_number << 1);` | Puts `(g_number << 3) + (g_number << 1)` into `g_fast`. `g_fast`: The result of the fast way. `g_number`: Number that is multiplied. `<< 3` moves all bits 3 to the left. That multiplies by 8. `<< 1` moves all bits 1 to the left. That multiplies by 2. |
| 17 | `g_fast_time = 255 - RIOT.intim;` | Puts `255 - RIOT.intim` into `g_fast_time`. `RIOT.intim` has the time that is left. `g_fast_time`: Time of the fast way. |
| 18 | `}` | The end of the function `FastWay`. |

---

## Part 11: Summary and Review

### What We Accomplished

Now you can:

1. Say how many cycles fit into one line of the TV
2. Measure a piece of C with the timer
3. Choose the fast way to write something
4. Doubt a measurement

---

## Key Takeaways

1. One line of the TV is 76 cycles.
2. The timer of the RIOT counts while your program works.
3. Shifts are fast. Real multiplying and dividing is very slow.
4. A table is faster than working something out.
5. A measurement can be wrong. Think about it.

---

## Glossary

| **Word**     | **Meaning**                                           |
| ------------ | ----------------------------------------------------- |
| **Assembly** | The language of the chip itself. One line is one step |
| **Cycle**    | One tick of the clock of the 6507                     |
| **Timer**    | A clock that counts down                              |

---

## Additional Resources

- [Slides of this week](WEEK14-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK14a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 13](../WEEK13/WEEK13.md) | [All weeks](../README.md#syllabus) | [Week 15](../WEEK15/WEEK15.md)

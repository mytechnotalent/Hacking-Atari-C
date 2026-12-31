# Week 9: Again and Again: Loops with for and while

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

- Repeat lines with `for`
- Repeat as long as something is true with `while`
- Say how many rounds a loop does
- Find out why a loop does not stop

This week belongs to **Chapter 9: Again and again** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 8

Last week was about *And, Or, Not: Putting Questions Together*. You should be able to explain these sentences in your own words:

- `&&` is and, `||` is or, `!` is not.
- `else if` asks the next question only if the last answer was no.
- C stops asking as soon as the answer is clear.
- Names such as `g_is_open` turn a question into a sentence.

---

Add all numbers from 1 to 10. You could write ten lines. And from 1 to 100? A computer never gets bored, so let it do the work. This week you learn to repeat.

---

## Part 1: The loop with for

```text
for (g_round = 1; g_round <= 10; ++g_round) {
    g_sum += g_round;
}
```

A **loop** runs the same lines several times. The brackets of `for` have three parts with a `;` between them:

| **Part** | **When**               | **Here**                 |
| -------- | ---------------------- | ------------------------ |
| Start    | once, at the beginning | `g_round` becomes 1      |
| Question | before **every** round | is `g_round` at most 10? |
| Step     | after every round      | add 1 to `g_round`       |

In the first round `g_round` is 1, in the second one 2, and in the last one 10. Then the step makes it 11, the question says no, and the program goes on below the loop.

---

## Part 2: The loop with while

```text
while (g_double < 100) {
    g_double += g_double;
}
```

`while` has only the question. Use it if you do not know the number of rounds before. Here a number doubles, as long as it is below 100: 1, 2, 4, 8, 16, 32, 64, 128. How many rounds was that? The program does not have to know.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0009_loops`](0x0009_loops)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK09/
|   +-- 0x0009_loops/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK09.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - Again and again

### Step 1: Review the Source Code

Here is the **complete** program: 28 lines, in the folder [`0x0009_loops`](0x0009_loops). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0009_loops/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0009_loops/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Counts the rounds. */
static unsigned char g_round;
/** All numbers from 1 to 10 together. */
static unsigned char g_sum;
/** A number that doubles in each round. */
static unsigned char g_double;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_sum = 0;
    for (g_round = 1; g_round <= 10; ++g_round) {
        g_sum += g_round;
    }
    g_double = 1;
    while (g_double < 100) {
        g_double += g_double;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_round;` | The variable `g_round`: Counts the rounds. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_sum;` | The variable `g_sum`: All numbers from 1 to 10 together. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_double;` | The variable `g_double`: A number that doubles in each round. It lies in the RAM. Only this file can use it. |
| 17 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 18 | `g_sum = 0;` | Puts `0` into `g_sum`. `g_sum`: All numbers from 1 to 10 together. |
| 19 | `for (g_round = 1; g_round <= 10; ++g_round) {` | A loop. It begins with `g_round = 1`. It goes on while `g_round <= 10` is true, and does `++g_round` after each round. `g_round`: Counts the rounds. `<=` means: smaller, or the same. |
| 20 | `g_sum += g_round;` | Adds `g_round` to `g_sum`. `g_sum`: All numbers from 1 to 10 together. `g_round`: Counts the rounds. |
| 21 | `}` | The end of the loop, back to its beginning. |
| 22 | `g_double = 1;` | Puts `1` into `g_double`. `g_double`: A number that doubles in each round. |
| 23 | `while (g_double < 100) {` | Repeats the next part while `g_double < 100` is true, so not 0. `g_double`: A number that doubles in each round. |
| 24 | `g_double += g_double;` | Adds `g_double` to `g_double`. `g_double`: A number that doubles in each round. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 27 | `}` | The end of the loop, back to its beginning. |
| 28 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 9 -Step
> stepWhile pc!=f04b
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_round`    | 11         | `0B`                |
| `$9B`       | `g_sum`      | 55         | `37`                |
| `$9C`       | `g_double`   | 128        | `80`                |

The sum of 1 to 10 is 55. The debugger shows it as `37`. And look at `g_round`: it is **11**, not 10. The loop only ends when the question says no, and it says no to 11.

You can watch the rounds. Near the end of this chapter, you see the same three lines again and again, and each time the RAM has changed a little.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK09\0x0009_loops
PS> .\build.ps1 -Run
```

### Step 3: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 9 -Step
```

![The debugger](img/WEEK09-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK09a.md](WEEK09a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 4: Make a Mistake, and Look What Happens

Write `--g_round` in place of `++g_round`. Now the loop counts down from 1. Does it end?

### What happened

It ends, with `g_sum` at 1 and `g_round` at 255. The rounds were 1 and 0. Then the byte wrapped around to 255, and 255 is more than 10. Without the wrapping, the loop would never stop.

Now put the `++` back, and write 255 in place of 10:

```text
main.c:19: Error: Result of comparison is always true
```

A byte is **always** at most 255. So the question can never say no. The compiler has noticed it. A loop that never ends by mistake is one of the most famous bugs. The computer hangs, and you can only pull the plug.

We use one on purpose: `for (;;)` has no question at all, so it runs forever.

---

## Part 6: Hacking the Cartridge

### Step 5: Change the Finished Cartridge

The question in the cartridge is `cmp #$0b`: is it already 11? Write 21 there, which is `15`, and the loop does twenty rounds:

The address is `$F027`. In the cartridge this is byte `0x027`.

```text
before
$F027  C9 0B     cmp #$0b

after
$F027  C9 15     cmp #$15
```

```powershell
PS> .\book\build_chapter.ps1 9 -At 0x027 -Old "C9 0B" -New "C9 15" -Run
```

The sum of 1 to 20 is 210, and the debugger shows `D2`.

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: How many rounds?

```text
for (i = 0; i < 10; ++i)
for (i = 1; i <= 10; ++i)
for (i = 10; i; --i)
for (i = 5; i < 5; ++i)
```

### Exercise 2: Only the even ones

Add 2 + 4 + 6 and so on up to 20. Change only the brackets of the first loop.

### Exercise 3: Times without times

The 6507 cannot multiply. But 7 times 6 is the same as adding 7 six times. Do it with a loop.

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What are the three parts of `for`?
2. When do you take `while`?
3. What is the value of the counter after `for (i = 0; i < 8; ++i)`?
4. Can a loop run zero times?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 9 -Answer even -Run
```

### File: [`answers/even.c`](0x0009_loops/answers/even.c)

```c
/* FILE: main.c */
/* REMOVE: g_double */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_sum = 0;
    for (g_round = 2; g_round <= 20; g_round += 2) {
        g_sum += g_round;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `g_sum = 0;` | Puts `0` into `g_sum`. `g_sum`: All numbers from 1 to 10 together. |
| 8 | `for (g_round = 2; g_round <= 20; g_round += 2) {` | A loop. It begins with `g_round = 2`. It goes on while `g_round <= 20` is true, and does `g_round += 2` after each round. `g_round`: Counts the rounds. `<=` means: smaller, or the same. |
| 9 | `g_sum += g_round;` | Adds `g_round` to `g_sum`. `g_sum`: All numbers from 1 to 10 together. `g_round`: Counts the rounds. |
| 10 | `}` | The end of the loop, back to its beginning. |
| 11 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 12 | `}` | The end of the loop, back to its beginning. |
| 13 | `}` | The end of the function `main`. |

### File: [`answers/times.c`](0x0009_loops/answers/times.c)

```c
/* FILE: main.c */
/* REMOVE: g_double */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_sum = 0;
    for (g_round = 0; g_round < 6; ++g_round) {
        g_sum += 7;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `g_sum = 0;` | Puts `0` into `g_sum`. `g_sum`: All numbers from 1 to 10 together. |
| 8 | `for (g_round = 0; g_round < 6; ++g_round) {` | A loop. It begins with `g_round = 0`. It goes on while `g_round < 6` is true, and does `++g_round` after each round. `g_round`: Counts the rounds. |
| 9 | `g_sum += 7;` | Adds `7` to `g_sum`. `g_sum`: All numbers from 1 to 10 together. |
| 10 | `}` | The end of the loop, back to its beginning. |
| 11 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 12 | `}` | The end of the loop, back to its beginning. |
| 13 | `}` | The end of the function `main`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Repeat lines with `for`
2. Repeat as long as something is true with `while`
3. Say how many rounds a loop does
4. Find out why a loop does not stop

---

## Key Takeaways

1. `for` has a start, a question and a step.
2. `while` has only a question.
3. The question is asked before each round, also before the first one.
4. After the loop, the counter is one step further than in the last round.
5. A question that never says no makes a loop without an end.

---

## Glossary

| **Word** | **Meaning**                    |
| -------- | ------------------------------ |
| **Loop** | Code that runs again and again |

---

## Additional Resources

- [Slides of this week](WEEK09-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK09a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 8](../WEEK08/WEEK08.md) | [All weeks](../README.md#syllabus) | [Week 10](../WEEK10/WEEK10.md)

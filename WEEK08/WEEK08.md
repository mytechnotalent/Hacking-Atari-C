# Week 8: And, Or, Not: Putting Questions Together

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

- Put questions together with `&&`, `||` and `!`
- Choose one of three ways with `else if`
- Read a long question aloud
- Move a door in a finished cartridge

This week belongs to **Chapter 8: And, or, not** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 7

Last week was about *Asking Questions: if, else and Comparing Numbers*. You should be able to explain these sentences in your own words:

- `if` asks a question, and `else` is the other way.
- `==` asks, `=` changes a box.
- 0 means no, and every other number means yes.
- Brackets `{ }` put several lines together.
- The chip compares, and then it jumps or it does not.

---

A door opens if you have the key **and** you stand in front of it. One question is not enough for this. This week you put questions together.

---

## Part 1: Three little signs

| **Sign**   | **Say**     | **True when**                 |
| ---------- | ----------- | ----------------------------- |
| `a && b`   | a **and** b | both are true                 |
| `a \|\| b` | a **or** b  | at least one is true, or both |
| `!a`       | **not** a   | a is false                    |

You find `|` on your keyboard near the Enter key or near the left Shift key. It is called _pipe_.

Read such a line aloud. `if (g_has_key && g_x == 80)` is: _if there is a key, and x is equal to 80_.

A name that begins with `g_has_` or `g_is_` holds an answer: 1 for yes, 0 for no. With such names a question reads like a sentence.

---

## Part 2: One of three

```text
if (g_x < 50)
    g_side = 0;
else if (g_x < 110)
    g_side = 1;
else
    g_side = 2;
```

C asks these questions from top to bottom, and stops at the first yes. The second question is only asked if the first answer was no. So there you know already that `g_x` is 50 or more, and you do not have to ask for it again.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0008_logic`](0x0008_logic)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK08/
|   +-- 0x0008_logic/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK08.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - And, or, not

### Step 1: Review the Source Code

Here is the **complete** program: 36 lines, in the folder [`0x0008_logic`](0x0008_logic). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0008_logic/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0008_logic/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** 1 if the player has the key, else 0. */
static unsigned char g_has_key;
/** Column of the player. */
static unsigned char g_x;
/** 1 if the door is open, else 0. */
static unsigned char g_is_open;
/** 0 at the left, 1 in the middle, 2 at the right. */
static unsigned char g_side;
/** 1 if the player stands in the dark, else 0. */
static unsigned char g_is_dark;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_has_key = 1;
    g_x = 80;
    if (g_has_key && g_x == 80)
        g_is_open = 1;
    if (g_x < 50)
        g_side = 0;
    else if (g_x < 110)
        g_side = 1;
    else
        g_side = 2;
    if (!g_is_open || g_side == 2)
        g_is_dark = 1;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_has_key;` | The variable `g_has_key`: 1 if the player has the key, else 0. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_x;` | The variable `g_x`: Column of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_is_open;` | The variable `g_is_open`: 1 if the door is open, else 0. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_side;` | The variable `g_side`: 0 at the left, 1 in the middle, 2 at the right. It lies in the RAM. Only this file can use it. |
| 16 | `static unsigned char g_is_dark;` | The variable `g_is_dark`: 1 if the player stands in the dark, else 0. It lies in the RAM. Only this file can use it. |
| 21 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 22 | `g_has_key = 1;` | Puts `1` into `g_has_key`. `g_has_key`: 1 if the player has the key, else 0. |
| 23 | `g_x = 80;` | Puts `80` into `g_x`. `g_x`: Column of the player. |
| 24 | `if (g_has_key && g_x == 80)` | Is `g_has_key && g_x == 80` true? Then the next part runs. `g_has_key`: 1 if the player has the key, else 0. `g_x`: Column of the player. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 25 | `g_is_open = 1;` | Puts `1` into `g_is_open`. `g_is_open`: 1 if the door is open, else 0. |
| 26 | `if (g_x < 50)` | Is `g_x < 50` true? Then the next part runs. `g_x`: Column of the player. |
| 27 | `g_side = 0;` | Puts `0` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right. |
| 28 | `else if (g_x < 110)` | If not, one more question: is `g_x < 110` true? Then the next part runs. `g_x`: Column of the player. |
| 29 | `g_side = 1;` | Puts `1` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right. |
| 30 | `else` | If not, the next part runs. |
| 31 | `g_side = 2;` | Puts `2` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right. |
| 32 | `if (!g_is_open \|\| g_side == 2)` | Is `!g_is_open \|\| g_side == 2` true? Then the next part runs. `g_is_open`: 1 if the door is open, else 0. `g_side`: 0 at the left, 1 in the middle, 2 at the right. `\|\|` means “or”: it is enough if one side is true. `==` asks if both sides are the same. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 33 | `g_is_dark = 1;` | Puts `1` into `g_is_dark`. `g_is_dark`: 1 if the player stands in the dark, else 0. |
| 34 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 35 | `}` | The end of the loop, back to its beginning. |
| 36 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 8 -Step
> stepWhile pc!=f05e
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_has_key`  | 1          | `01`                |
| `$9B`       | `g_x`        | 80         | `50`                |
| `$9C`       | `g_is_open`  | 1          | `01`                |
| `$9D`       | `g_side`     | 1          | `01`                |
| `$9E`       | `g_is_dark`  | 0          | `00`                |

The player has the key and stands at 80, so the door is open. 80 lies between 50 and 110, so the side is 1, the middle. The door is open, and the player is not at the right side. So it is not dark.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK08\0x0008_logic
PS> .\build.ps1 -Run
```

### Step 3: The chip is lazy

The chip cannot ask two questions at once. For `g_has_key && g_x == 80` it does this:

```text
lda g_has_key    is there a key?
beq ...          no: jump over everything
lda g_x          where is the player?
cmp #$50         is it 80?
bne ...          no: jump over everything
```

`cmp` means _compare_. If there is no key, the chip never looks at the place of the player. The answer is no anyway. That saves time, and you can use it: put the question that is **most often no** first.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 8 -Step
```

![The debugger](img/WEEK08-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK08a.md](WEEK08a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Take the key away from the player, with `g_has_key = 0;`, and write `||` in place of `&&`.

> **Stop and predict**
>
> Does the door open?

### What happened

It opens. One yes is enough for _or_, and the player stands at the right place. The compiler has nothing to complain about. In a real game, somebody would find this door after a week, and tell the whole world.

---

## Part 6: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

The door is at 80, which is `50` as a hex number. `C9` is the step `cmp`. Move the door one place to the right:

The address is `$F02C`. In the cartridge this is byte `0x02C`.

```text
before
$F02C  C9 50     cmp #$50

after
$F02C  C9 51     cmp #$51
```

```powershell
PS> .\book\build_chapter.ps1 8 -At 0x02C -Old "C9 50" -New "C9 51" -Run
```

The player stands at 80 and has the key. But now `g_is_open` is 0, and `g_is_dark` is 1.

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Yes or no?

`a` is 5 and `b` is 9. Which are true? `a != b && b > 8`, `!(a < b)`, `a > 7 || b > 7`, `a > 7 && b > 7`, `!a`

### Exercise 2: In words

Write this in C: _the game is over if there are no lives left or if the time is 0_. Use the names `g_lives` and `g_time`.

### Exercise 3: A wide door

The door should open for a player anywhere between 71 and 89. Let the player stand at 75.

### Exercise 4: Brackets

What is the difference between `!g_is_open || g_side == 2` and `!(g_is_open || g_side == 2)`? Try it with an open door and the side 1.

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. When is `a || b` false?
2. How many of the three lines of the chain with `else if` run?
3. Why should the question that is most often no stand first in `&&`?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 8 -Answer wide -Run
```

### File: [`answers/wide.c`](0x0008_logic/answers/wide.c)

```c
/* FILE: main.c */
/* REMOVE: g_side g_is_dark */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_has_key = 1;
    g_x = 75;
    if (g_has_key && g_x > 70 && g_x < 90)
        g_is_open = 1;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 6 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 7 | `g_has_key = 1;` | Puts `1` into `g_has_key`. `g_has_key`: 1 if the player has the key, else 0. |
| 8 | `g_x = 75;` | Puts `75` into `g_x`. `g_x`: Column of the player. |
| 9 | `if (g_has_key && g_x > 70 && g_x < 90)` | Is `g_has_key && g_x > 70 && g_x < 90` true? Then the next part runs. `g_has_key`: 1 if the player has the key, else 0. `g_x`: Column of the player. `&&` means “and”: both sides must be true. |
| 10 | `g_is_open = 1;` | Puts `1` into `g_is_open`. `g_is_open`: 1 if the door is open, else 0. |
| 11 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 12 | `}` | The end of the loop, back to its beginning. |
| 13 | `}` | The end of the function `main`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Put questions together with `&&`, `||` and `!`
2. Choose one of three ways with `else if`
3. Read a long question aloud
4. Move a door in a finished cartridge

---

## Key Takeaways

1. `&&` is and, `||` is or, `!` is not.
2. `else if` asks the next question only if the last answer was no.
3. C stops asking as soon as the answer is clear.
4. Names such as `g_is_open` turn a question into a sentence.

---

## Additional Resources

- [Slides of this week](WEEK08-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK08a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 7](../WEEK07/WEEK07.md) | [All weeks](../README.md#syllabus) | [Week 9](../WEEK09/WEEK09.md)

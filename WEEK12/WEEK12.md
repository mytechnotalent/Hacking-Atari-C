# Week 12: Your Own Commands: Functions, Parameters and Results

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

- Write a function and call it
- Give it a number, and get one back
- Say what `void` means
- Explain how the chip finds its way back

This week belongs to **Chapter 12: Your own commands** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 11

Last week was about *Many Numbers, One Name: Tables in ROM and RAM*. You should be able to explain these sentences in your own words:

- A table is a row of boxes with one name.
- The first place has the number 0. A table with 5 numbers ends at 4.
- `const` puts a table into the ROM.
- The index can be a variable, and a loop can walk through the table.
- C never checks if the index is too big.

---

`main` gets longer and longer. If you need the same work at three places, do you write it three times? No. You give it a name. This week you make your own commands.

---

## Part 1: A piece of work with a name

A **function** is a group of lines with a name. You write it once, and then you use its name like a new command. To use it means to **call** it.

**A look into [`main.c`](0x000c_functions/main.c):**

```c
static void __fastcall__ AddPoints(unsigned char points) {
    g_score += points;
    if (g_score > SCORE_MOST)
        g_score = SCORE_MOST;
}
```

Read the first line like this:

| **Word**               | **Meaning**                                                                 |
| ---------------------- | --------------------------------------------------------------------------- |
| `static`               | Only this file uses the function                                            |
| `void`                 | It gives nothing back                                                       |
| `__fastcall__`         | A word of cc65: hand the number over in a register. That is the fastest way |
| `AddPoints`            | The name                                                                    |
| `unsigned char points` | The number that you give to the function: its **parameter**                 |

`AddPoints(60)` runs these lines, with 60 in `points`. The function has one job: it adds, and it takes care that the score never goes over 99. No other line of the program has to think about that again.

---

## Part 2: Getting something back

**A look into [`main.c`](0x000c_functions/main.c):**

```c
static unsigned char __fastcall__ PointsFor(unsigned char count) {
    unsigned char points = 0;
    while (count) {
        points += 10;
        --count;
    }
    return points;
}
```

The first word is not `void` but `unsigned char`: this function gives a number back. `return points;` ends the function, and hands the number over.

`unsigned char points = 0;` stands **inside** of the function. It is a **local variable**. Nobody outside can see it. Its name can be the same as the parameter of `AddPoints`, and they still have nothing to do with each other.

You can put one call into another one. `AddPoints(PointsFor(3))` first works out the points for three stars, and then adds them.

---

## Part 3: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x000c_functions`](0x000c_functions)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK12/
|   +-- 0x000c_functions/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK12.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 4: Hands-On Tutorial - Your own commands

### Step 1: Review the Source Code

Here is the **complete** program: 49 lines, in the folder [`0x000c_functions`](0x000c_functions). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                         | **This week**                                    |
| ----------------------------------- | -------------------------------------- | ------------------------------------------------ |
| [`main.c`](0x000c_functions/main.c) | The main loop. Here the program begins | new or changed: `PointsFor`, `AddPoints`, `main` |

#### File: [`main.c`](0x000c_functions/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Most points that fit on the screen. */
#define SCORE_MOST 99

/** Points of the player. */
static unsigned char g_score;
/** Points for two stars. */
static unsigned char g_stars;

/**
 * @brief Works out the points for some stars.
 * @param count Number of stars.
 * @return 10 points for each star.
 */
static unsigned char __fastcall__ PointsFor(unsigned char count) {
    unsigned char points = 0;
    while (count) {
        points += 10;
        --count;
    }
    return points;
}

/**
 * @brief Adds points to the score, but never more than fit.
 * @param points Points to add.
 */
static void __fastcall__ AddPoints(unsigned char points) {
    g_score += points;
    if (g_score > SCORE_MOST)
        g_score = SCORE_MOST;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_stars = PointsFor(2);
    AddPoints(g_stars);
    AddPoints(PointsFor(3));
    AddPoints(60);
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `#define SCORE_MOST 99` | From now on, `SCORE_MOST` means `99`. Most points that fit on the screen. It needs no memory. |
| 11 | `static unsigned char g_score;` | The variable `g_score`: Points of the player. It lies in the RAM. Only this file can use it. |
| 13 | `static unsigned char g_stars;` | The variable `g_stars`: Points for two stars. It lies in the RAM. Only this file can use it. |
| 20 | `static unsigned char __fastcall__ PointsFor(unsigned char count) {` | The function `PointsFor` begins here. Works out the points for some stars. It gets the number `count`: Number of stars. It gives back: 10 points for each star. |
| 21 | `unsigned char points = 0;` | Makes a small variable `points` for this function only, and puts `0` into it. |
| 22 | `while (count) {` | Repeats the next part while `count` is true, so not 0. |
| 23 | `points += 10;` | Adds `10` to `points`. |
| 24 | `--count;` | Takes 1 away from `count`. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `return points;` | Leaves the function and gives back `points`. |
| 27 | `}` | The end of the function `PointsFor`. |
| 33 | `static void __fastcall__ AddPoints(unsigned char points) {` | The function `AddPoints` begins here. Adds points to the score, but never more than fit. It gets the number `points`: Points to add. |
| 34 | `g_score += points;` | Adds `points` to `g_score`. `g_score`: Points of the player. |
| 35 | `if (g_score > SCORE_MOST)` | Is `g_score > SCORE_MOST` true? Then the next part runs. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen. |
| 36 | `g_score = SCORE_MOST;` | Puts `SCORE_MOST` into `g_score`. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen. |
| 37 | `}` | The end of the function `AddPoints`. |
| 42 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 43 | `g_stars = PointsFor(2);` | Puts `PointsFor(2)` into `g_stars`. `g_stars`: Points for two stars. `PointsFor`: Works out the points for some stars. |
| 44 | `AddPoints(g_stars);` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `g_stars`. After that, the program goes on here. `g_stars`: Points for two stars. |
| 45 | `AddPoints(PointsFor(3));` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `PointsFor(3)`. After that, the program goes on here. `PointsFor`: Works out the points for some stars. |
| 46 | `AddPoints(60);` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `60`. After that, the program goes on here. |
| 47 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 48 | `}` | The end of the loop, back to its beginning. |
| 49 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 12 -Step
> stepWhile pc!=f076
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_score`    | 99         | `63`                |
| `$9B`       | `g_stars`    | 20         | `14`                |
| `$9C`       | `g_stars[1]` | 30         | `1E`                |

20 points for two stars, 30 for three, and 60 more: this would be 110. But `AddPoints` stops at 99.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK12\0x000c_functions
PS> .\build.ps1 -Run
```

### Step 3: There and back

How does the chip know where to go on after a function? The step `jsr`, _jump to subroutine_, does two things. It writes down the address of the way back, and then it jumps. The step `rts`, _return from subroutine_, reads this address and jumps back.

These notes lie at the upper end of the RAM, on the **stack**. It works like a pile of plates: the last one that you put on is the first one that you take off. Each call needs two bytes. If a function calls a function that calls a function, six bytes are gone. Of 128!

> **Watch out**
>
> The debugger shows the stack at the end of the RAM, near `$FF`. Watch how two bytes appear there with each `jsr`.

You also see `pusha` near the end of this chapter. This is a small helper from the library of cc65. It stores the parameter in the RAM. It takes time, so later we will write functions with no parameter where speed matters.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 12 -Step
```

![The debugger](img/WEEK12-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK12a.md](WEEK12a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 5: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Remove the line `return points;`:

```text
main.c:27: Error: Control reaches end of non-void function [-Wreturn-type]
```

### What happened

You have promised a number, and the function ends without one. The compiler points at the closing `}`, the place where the program would fall out of the function.

Now put it back, and give one number too many: `AddPoints(60, 1);`

```text
main.c:46: Error: Too many arguments in function call
```

The compiler knows what each function wants. That is a reason to write functions: mistakes are found at the door.

---

## Part 6: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

The function `PointsFor` is used two times. If you change it, **all** places change that call it. Make each star worth 1 point:

The address is `$F025`. In the cartridge this is byte `0x025`.

```text
before
$F025  A9 0A     lda #$0a

after
$F025  A9 01     lda #$01
```

```powershell
PS> .\book\build_chapter.ps1 12 -At 0x025 -Old "A9 0A" -New "A9 01" -Run
```

One byte, but `g_stars` is 2 now, and the score is 65: 2 + 3 + 60.

---

## Part 7: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: What comes back?

What does `PointsFor(4)` give back? And `PointsFor(0)`? And `PointsFor(30)`? Be careful.

### Exercise 2: The bigger one

Write a function `Bigger` that gets two numbers and gives the bigger one back. Try it with 12 and 40.

### Exercise 3: A hidden bug

`AddPoints` is not perfect. The score is 90, and you add 200 points. What happens? Repair it.

---

## Part 8: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What is the difference between a parameter and a result?
2. Who can use a local variable?
3. What does `jsr` write to the stack?
4. Why is it good to have only one place that changes the score?

---

## Part 9: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 12 -Answer bigger -Run
```

### File: [`answers/bigger.c`](0x000c_functions/answers/bigger.c)

```c
/* FILE: main.c */
/* REMOVE: SCORE_MOST g_stars PointsFor AddPoints */
/**
 * @brief Finds the bigger one of two numbers.
 *
 * @param a First number.
 * @param b Second number.
 * @return The bigger one.
 */
static unsigned char __fastcall__ Bigger(unsigned char a, unsigned char b) {
    if (a > b)
        return a;
    return b;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 10 | `static unsigned char __fastcall__ Bigger(unsigned char a, unsigned char b) {` | The function `Bigger` begins here. Finds the bigger one of two numbers. It gets the number `a`: First number. It gets the number `b`: Second number. It gives back: The bigger one. |
| 11 | `if (a > b)` | Is `a > b` true? Then the next part runs. |
| 12 | `return a;` | Leaves the function and gives back `a`. |
| 13 | `return b;` | Leaves the function and gives back `b`. |
| 14 | `}` | The end of the function `Bigger`. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    g_score = Bigger(12, 40);
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_score = Bigger(12, 40);` | Puts `Bigger(12, 40)` into `g_score`. `g_score`: Points of the player. `Bigger`: Finds the bigger one of two numbers. |
| 21 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 22 | `}` | The end of the loop, back to its beginning. |
| 23 | `}` | The end of the function `main`. |

### File: [`answers/safe.c`](0x000c_functions/answers/safe.c)

```c
/* FILE: main.c */
/* REMOVE: g_stars PointsFor */
/**
 * @brief Adds points to the score, but never more than fit.
 *
 * @param points Points to add.
 */
static void __fastcall__ AddPoints(unsigned char points) {
    if (points > SCORE_MOST - g_score)
        g_score = SCORE_MOST;
    else
        g_score += points;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 8 | `static void __fastcall__ AddPoints(unsigned char points) {` | The function `AddPoints` begins here. Adds points to the score, but never more than fit. It gets the number `points`: Points to add. |
| 9 | `if (points > SCORE_MOST - g_score)` | Is `points > SCORE_MOST - g_score` true? Then the next part runs. `SCORE_MOST` is `99`: Most points that fit on the screen. `g_score`: Points of the player. |
| 10 | `g_score = SCORE_MOST;` | Puts `SCORE_MOST` into `g_score`. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen. |
| 11 | `else` | If not, the next part runs. |
| 12 | `g_score += points;` | Adds `points` to `g_score`. `g_score`: Points of the player. |
| 13 | `}` | The end of the function `AddPoints`. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    AddPoints(90);
    AddPoints(200);
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 18 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 19 | `AddPoints(90);` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `90`. After that, the program goes on here. |
| 20 | `AddPoints(200);` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `200`. After that, the program goes on here. |
| 21 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 22 | `}` | The end of the loop, back to its beginning. |
| 23 | `}` | The end of the function `main`. |

---

## Part 10: Summary and Review

### What We Accomplished

Now you can:

1. Write a function and call it
2. Give it a number, and get one back
3. Say what `void` means
4. Explain how the chip finds its way back

---

## Key Takeaways

1. A function is a piece of work with a name.
2. A parameter goes in, and `return` gives a number back.
3. `void` means: nothing.
4. A local variable lives only in its function.
5. `jsr` jumps there, `rts` jumps back, and the stack remembers the way.

---

## Glossary

| **Word**           | **Meaning**                                                |
| ------------------ | ---------------------------------------------------------- |
| **Argument**       | A number that you give to a function                       |
| **Call**           | Jump into a function. At its end, the program comes back   |
| **Function**       | A piece of code with a name that you can call              |
| **Local variable** | A variable that belongs to one function                    |
| **Parameter**      | The box in a function that takes the number you give to it |
| **Stack**          | A pile of numbers. The last one in is the first one out    |

---

## Additional Resources

- [Slides of this week](WEEK12-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK12a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 11](../WEEK11/WEEK11.md) | [All weeks](../README.md#syllabus) | [Week 13](../WEEK13/WEEK13.md)

# Week 2: One Step After the Other: main, Lines and the Debugger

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

- Say where a C program starts
- Explain what brackets and semicolons are for
- Stop a program in the debugger
- Run a program line by line, and see what changes

This week belongs to **Chapter 2: One step after the other** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 1

Last week was about *Hello, Atari C: Three Chips, the Tools and a Blue Screen*. You should be able to explain these sentences in your own words:

- A computer follows a list of steps. The list is a program.
- The 6507 runs the program, the TIA makes picture and sound, and the RIOT has the memory and the wires to the joystick.
- RAM can change. ROM cannot.
- The compiler cc65 turns C into a cartridge with 4,096 bytes.
- Stella acts like an Atari and starts your cartridge.

---

Last week you have seen a program that paints. This week you see how a program **moves**: from one line to the next, from top to bottom.

---

## Part 1: Where it starts

Every C program begins at the name `main`. The lines between `{` and `}` are its steps. Each line that does something ends with `;`.

The program does the steps from top to bottom, like a cook with a recipe. The order matters: first crack the egg, then fry it.

---

## Part 2: A box for a number

This week's program has one line that is new for you:

**A look into [`main.c`](0x0002_steps/main.c):**

```c
static unsigned char g_step;
```

It asks for a place in the RAM, and gives it the name `g_step`. Think of a small box with a name on it. Next week is all about such boxes. Today you only need to know: `g_step = 1;` puts the number 1 into this box.

---

## Part 3: Notes for people

The text between `/*` and `*/` is a **comment**. It is for people, and the compiler skips it. Write down **why** you do something. In three weeks you will thank yourself.

---

## Part 4: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0002_steps`](0x0002_steps)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK02/
|   +-- 0x0002_steps/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK02.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 5: Hands-On Tutorial - One step after the other

### Step 1: Review the Source Code

Here is the **complete** program: 19 lines, in the folder [`0x0002_steps`](0x0002_steps). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0002_steps/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0002_steps/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Number of the step that ran last. */
static unsigned char g_step;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_step = 1;
    g_step = 2;
    g_step = 3;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_step;` | The variable `g_step`: Number of the step that ran last. It lies in the RAM. Only this file can use it. |
| 13 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 14 | `g_step = 1;` | Puts `1` into `g_step`. `g_step`: Number of the step that ran last. |
| 15 | `g_step = 2;` | Puts `2` into `g_step`. `g_step`: Number of the step that ran last. |
| 16 | `g_step = 3;` | Puts `3` into `g_step`. `g_step`: Number of the step that ran last. |
| 17 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 18 | `}` | The end of the loop, back to its beginning. |
| 19 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

This program paints nothing. It only puts numbers into a box. So how can you see that it works? You look **into the machine**.

A **debugger** stops a program and shows you what is inside. It is the best tool that you have, and Stella has one:

![Figure](img/WEEK02-FIG01.png)

*The debugger of Stella.*

It looks like the cockpit of an airplane, but you need only four places:

| **Where**    | **What you see**                                               |
| ------------ | -------------------------------------------------------------- |
| Top right    | The boxes inside of the 6507: PC, SP, A, X and Y               |
| Below them   | All 128 bytes of the RAM. Red means: this has just changed     |
| Bottom right | The program as steps of the chip. The frame marks the next one |
| Bottom left  | The **prompt**. Here you type your commands                    |

Start the program with `-Step` in place of `-Run`:

```powershell
PS> .\book\build_chapter.ps1 2 -Step
> stepWhile pc!=f029
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_step`     | 3          | `03`                |

There it is: the box `g_step` holds a 3. But the program has put a 1 and a 2 into it, too. Where are they? Gone! A box holds only one number, and a new number pushes the old one out.

You need only a few commands for the debugger:

| **Command**          | **What it does**                                   |
| -------------------- | -------------------------------------------------- |
| `step`               | Does one step of the chip                          |
| `stepWhile pc!=f024` | Runs on until the program is at the address `f024` |
| `frame`              | Runs on for one picture                            |
| `run`                | Leaves the debugger, and the program goes on       |

Near the end of this chapter you find every step of the program, one after the other, with a picture of the RAM. Go through them with Stella. After the first line there is a 1 in the box, then a 2, then a 3.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK02\0x0002_steps
PS> .\build.ps1 -Run
```

### Step 3: The end of the program

A program on your computer ends, and its window closes. Where should a program on the Atari go when it has nothing more to do? There is nothing else. If it ran on, it would read garbage behind its last line.

So all our programs end with `for (;;) { }`. It means: do nothing, forever.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 2 -Step
```

![The debugger](img/WEEK02-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK02a.md](WEEK02a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 6: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

Remove the `;` behind `g_step = 2`. You know the message. The line is the one **below** the mistake:

```text
main.c:16: Error: ';' expected
```

Now put it back, and change the order of the three lines. Put `g_step = 1;` last. What is in the box at the end?

### What happened

There is a 1 now. The compiler does not mind, because each line alone is fine. It cannot know which order you wanted.

> **Remember**
>
> The compiler finds wrong writing. Wrong thinking you must find yourself.

---

## Part 7: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

The number 3 stands in the cartridge, right behind the step `A9` that loads it. Change it to 99, which is `63` in the way the chip writes numbers:

The address is `$F024`. In the cartridge this is byte `0x024`.

```text
before
$F024  A9 03     lda #$03

after
$F024  A9 63     lda #$63
```

```powershell
PS> .\book\build_chapter.ps1 2 -At 0x024 -Old "A9 03" -New "A9 63" -Run
```

This command opens the debugger. Run the program to its end as before. The box shows `63` now.

---

## Part 8: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: In your head

What is in `g_step` at the end, if the three lines are `g_step = 9;`, `g_step = 4;` and `g_step = 7;`?

### Exercise 2: Count on

Let the program count to 5. Watch each number in the debugger.

### Exercise 3: Two notes

Which of these two comments is better, and why? `/* Puts 3 into g_step. */` or `/* The game begins with three lives. */`

---

## Part 9: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. Where does every C program start?
2. What does a red number in the RAM of the debugger mean?
3. Why do our programs end with a loop?
4. Does the compiler find a wrong order of the lines?

---

## Part 10: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 2 -Answer five -Run
```

### File: [`answers/five.c`](0x0002_steps/answers/five.c)

```c
/* FILE: main.c */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_step = 1;
    g_step = 2;
    g_step = 3;
    g_step = 4;
    g_step = 5;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 5 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 6 | `g_step = 1;` | Puts `1` into `g_step`. `g_step`: Number of the step that ran last. |
| 7 | `g_step = 2;` | Puts `2` into `g_step`. `g_step`: Number of the step that ran last. |
| 8 | `g_step = 3;` | Puts `3` into `g_step`. `g_step`: Number of the step that ran last. |
| 9 | `g_step = 4;` | Puts `4` into `g_step`. `g_step`: Number of the step that ran last. |
| 10 | `g_step = 5;` | Puts `5` into `g_step`. `g_step`: Number of the step that ran last. |
| 11 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 12 | `}` | The end of the loop, back to its beginning. |
| 13 | `}` | The end of the function `main`. |

---

## Part 11: Summary and Review

### What We Accomplished

Now you can:

1. Say where a C program starts
2. Explain what brackets and semicolons are for
3. Stop a program in the debugger
4. Run a program line by line, and see what changes

---

## Key Takeaways

1. A C program starts at `main` and runs from top to bottom.
2. Each step ends with a `;`.
3. A comment is for people. The compiler skips it.
4. The debugger stops the program and shows the RAM.
5. Our programs never end. They wait in a loop without an end.

---

## Glossary

| **Word**     | **Meaning**                                          |
| ------------ | ---------------------------------------------------- |
| **Comment**  | Text for people. The compiler skips it               |
| **Debugger** | A tool that stops a program and shows what is inside |
| **Prompt**   | The place in the debugger where you type commands    |

---

## Additional Resources

- [Slides of this week](WEEK02-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK02a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 1](../WEEK01/WEEK01.md) | [All weeks](../README.md#syllabus) | [Week 3](../WEEK03/WEEK03.md)

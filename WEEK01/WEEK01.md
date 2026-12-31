# Week 1: Hello, Atari C: Three Chips, the Tools and a Blue Screen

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

- Say what a computer does, in one sentence
- Name the three chips of the Atari 2600 and their jobs
- Install all tools
- Build a cartridge, start it, and change it

This week belongs to **Chapter 1: Hello, Atari C** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

---

![Figure](img/WEEK01-FIG01.png)

*You will write all four games, line by line: *Star Catch*, *Vault Chase*, *Sky Swarm* and *Lampkeeper*.*

---

## Part 1: What does a computer do?

A computer follows a list of steps. That is all. It reads one step, does it, and reads the next one. It is not smart. It is only very fast, and it never gets bored.

A list of steps for a computer is called a **program**. Somebody has to write it. In this book that is you.

Imagine a robot that knows only three steps: _go forward_, _turn left_ and _open door_. You can send it anywhere in your home, but you must tell it everything. If you forget _open door_, it walks into the door. The robot is not wrong. The list is wrong.

A mistake in a program is called a **bug**. Everybody makes them, every day. A good programmer is not a person without bugs. A good programmer is a person who finds them.

---

## Part 2: The machine

The Atari 2600 came out in 1977. Millions of children played on it. It has three important chips:

| **Chip** | **Job**                                               | **Compare it with**                 |
| -------- | ----------------------------------------------------- | ----------------------------------- |
| **6507** | Follows the steps of the program                      | The person who does the work        |
| **TIA**  | Makes the picture and the sound                       | The painter and the musician        |
| **RIOT** | Has the memory, a timer and the wires to the joystick | The notepad, the clock and the ears |

The 6507 is the **CPU**, the chip that runs programs. The memory in the RIOT is called **RAM**. A program can write numbers there and change them. It has room for 128 numbers. Not 128 thousand: 128!

The program itself is on the cartridge. This kind of memory is called **ROM**. It can only be read. Our cartridges have room for 4,096 numbers, and a whole game must fit in: code, pictures and music.

---

## Part 3: Why C?

The 6507 understands only numbers. Nobody wants to write a game with numbers alone. So people made languages:

| **Language** | **One line looks like this** | **What it means**                                   |
| ------------ | ---------------------------- | --------------------------------------------------- |
| **Assembly** | `lda #5`                     | One line is one step of the chip                    |
| **C**        | `g_lives = 5;`               | One line says what you want. A tool finds the steps |

C was made in 1972, five years before the Atari. It is still one of the most used languages of the world. The tool that turns C into steps for the chip is called a **compiler**. Ours has the name **cc65**, and it is free.

---

## Part 4: Set up the tools

You need these tools. All of them are free:

| **Tool**                     | **What it does**                                                     |
| ---------------------------- | -------------------------------------------------------------------- |
| **cc65**                     | Turns C into a cartridge                                             |
| **Stella**                   | Acts like an Atari on your screen. Such a program is an **emulator** |
| **Python** with **py65**     | Checks that your program makes a steady picture                      |
| **PowerShell**               | The window in which you type commands                                |
| **Vim**, or any other editor | You write your programs in it                                        |

### Step 1: Install the programs

Open **Windows PowerShell** from the Start menu. Type these lines, one after the other, and press Enter after each:

```powershell
PS> winget install -e --id Microsoft.PowerShell
PS> winget install -e --id vim.vim
PS> winget install -e --id LLVM.LLVM
PS> winget install -e --id Python.Python.3.14
```

### Step 2: Get the course

Close the window. Get the course from its page: press _Code_ and _Download ZIP_, unpack it, and give the folder the name `C:\Hacking-Atari-C`.

### Step 3: Get cc65 and Stella

Now open **PowerShell 7**, the new one, and use it from now on:

```powershell
PS> cd C:\Hacking-Atari-C
PS> Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
PS> python -m pip install --user py65
PS> .\setup.ps1
```

The last line downloads cc65 and Stella into the folder `tools`. At the end you read `Tools are ready`. Something went wrong? `SETUP.md` has a list of common problems, and what to do.

---

## Part 5: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0001_hello`](0x0001_hello)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK01/
|   +-- 0x0001_hello/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK01.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 6: Hands-On Tutorial - Hello, Atari C

### Step 4: Review the Source Code

This is a complete C program for the Atari. It paints the whole screen blue. You do not have to understand all of it today. Read it slowly. Below it, you find every line in words.

Here is the **complete** program: 19 lines, in the folder [`0x0001_hello`](0x0001_hello). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week** |
| ------------------------------- | -------------------------------------- | ------------- |
| [`main.c`](0x0001_hello/main.c) | The main loop. Here the program begins | new           |

#### File: [`main.c`](0x0001_hello/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include <atari2600.h>

/** Color of the screen, blue. */
#define MY_COLOR 0x92

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        TIA.colubk = MY_COLOR;
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 10 | `#define MY_COLOR 0x92` | From now on, `MY_COLOR` means `0x92`. Color of the screen, blue. It needs no memory. |
| 15 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 16 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 17 | `TIA.colubk = MY_COLOR;` | Puts `MY_COLOR` into `TIA.colubk`. `TIA.colubk` is the color of the background. `MY_COLOR` is `0x92`: Color of the screen, blue. |
| 18 | `}` | The end of the loop, back to its beginning. |
| 19 | `}` | The end of the function `main`. |

### Step 5: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 1 -Run
```

![Figure](img/WEEK01-FIG02.png)

*Your first cartridge.*

What has just happened? The script gave `main.c` to the compiler. The compiler turned the C code into steps for the 6507 and wrote them into the file `WEEK01\0x0001_hello\build\main.bin`. This file has 4,096 bytes. It is the cartridge. Then Stella opened it.

Now change something. Open the program with your editor:

```powershell
PS> vim WEEK01\0x0001_hello\main.c
```

Write `0x42` in place of `0x92`, save the file, and run it again. The screen is red. The first sign after `0x` picks the color, and the second one says how bright it is.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK01\0x0001_hello
PS> .\build.ps1 -Run
```

### Step 6: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 1 -Step
```

![The debugger](img/WEEK01-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK01a.md](WEEK01a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 7: Breaking It on Purpose

### Step 7: Make a Mistake, and Look What Happens

Remove the `;` behind `TIA.colubk = MY_COLOR` and build it again:

```text
main.c:18: Error: ';' expected
```

### What happened

The compiler tells you the file, the line and the problem. But look closely: the message says line 18, and the `;` is missing in line 17. The compiler only noticed it when it read the next line.

> **Remember**
>
> If you find nothing wrong in the line of a message, look at the line above it.

---

## Part 8: Hacking the Cartridge

### Step 8: Change the Finished Cartridge

A finished cartridge is only a row of numbers. You can change it **without the source code**, and that is hacking in its first and best meaning. The color is one of these numbers:

The address is `$F01A`. In the cartridge this is byte `0x01A`.

```text
before
$F01A  A9 92     lda #$92

after
$F01A  A9 C4     lda #$c4
```

```powershell
PS> .\book\build_chapter.ps1 1 -At 0x01A -Old "A9 92" -New "A9 C4" -Run
```

The screen is green now, and the C file still says blue. `A9` is the step _put a number into the register A_, and the byte behind it is the number. In every week you will hack the cartridge that you have built.

---

## Part 9: Four games

This course has six parts. In the first two you learn the language C and how the Atari draws. In each of the other four you build a complete game, a small piece every week. All of them are finished in the folder already. Play them now:

| **Command**                        | **Game**                                                                       |
| ---------------------------------- | ------------------------------------------------------------------------------ |
| `.\book\build_chapter.ps1 34 -Run` | *Star Catch*: hop between the lanes, catch stars, and keep away from the rocks |
| `.\book\build_chapter.ps1 43 -Run` | *Vault Chase*: a maze, two guards, and a coin that turns them around           |
| `.\book\build_chapter.ps1 53 -Run` | *Sky Swarm*: a space shooter with waves, bombs and a saucer                    |
| `.\book\build_chapter.ps1 67 -Run` | *Lampkeeper*: an adventure with eight rooms, a crab and an eel                 |

The arrow keys are the joystick, and the space bar is the button. The key F2 starts again.

> **Watch out**
>
> Do not only read this book. Type the programs, run them, and break them. You cannot learn to ride a bicycle from a book, and programming is the same.

---

## Part 10: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Who does it?

TIA, 6507 or RIOT? Which chip draws a red rock, adds two numbers, remembers your points, plays a tone, and knows that the joystick is pushed?

### Exercise 2: RAM or ROM?

Where would you put these: the picture of a ship, the column of the ship, the notes of a song, the lives that are left?

### Exercise 3: A bright one

Paint the screen in the brightest blue that there is. The second sign can be 0 to 9 and A to F.

---

## Part 11: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What is a bug?
2. What does a compiler do?
3. How many numbers fit into the RAM of the Atari?
4. The compiler complains about line 30, but line 30 is fine. Where do you look?

---

## Part 12: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 1 -Answer bright -Run
```

### File: [`answers/bright.c`](0x0001_hello/answers/bright.c)

```c
/* FILE: main.c */
/** Color of the screen, a bright blue. */
#define MY_COLOR 0x9E
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `#define MY_COLOR 0x9E` | From now on, `MY_COLOR` means `0x9E`. Color of the screen, a bright blue. It needs no memory. |

---

## Part 13: Summary and Review

### What We Accomplished

Now you can:

1. Say what a computer does, in one sentence
2. Name the three chips of the Atari 2600 and their jobs
3. Install all tools
4. Build a cartridge, start it, and change it

---

## Key Takeaways

1. A computer follows a list of steps. The list is a program.
2. The 6507 runs the program, the TIA makes picture and sound, and the RIOT has the memory and the wires to the joystick.
3. RAM can change. ROM cannot.
4. The compiler cc65 turns C into a cartridge with 4,096 bytes.
5. Stella acts like an Atari and starts your cartridge.

---

## Glossary

| **Word**     | **Meaning**                                                     |
| ------------ | --------------------------------------------------------------- |
| **Bug**      | A mistake in a program                                          |
| **Compiler** | The program that turns C into steps for the chip. Ours is cc65  |
| **CPU**      | The chip that does all the steps of a program. Ours is the 6507 |
| **Emulator** | A program that acts like another machine. Stella is one         |
| **Program**  | A list of steps for a computer                                  |
| **RAM**      | Memory that you can change. The Atari has 128 bytes             |
| **RIOT**     | The chip with the RAM, the timer and the joysticks              |
| **ROM**      | Memory that never changes: the cartridge                        |
| **TIA**      | The chip that makes the picture and the sound                   |

---

## Additional Resources

- [Slides of this week](WEEK01-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK01a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[All weeks](../README.md#syllabus) | [Week 2](../WEEK02/WEEK02.md)

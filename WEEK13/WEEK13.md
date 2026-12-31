# Week 13: More Than One File: Headers, Modules and the Linker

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

- Split a program into two C files
- Write a header
- Tell the messages of the compiler from those of the linker
- Say what `static` hides

This week belongs to **Chapter 13: More than one file** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 12

Last week was about *Your Own Commands: Functions, Parameters and Results*. You should be able to explain these sentences in your own words:

- A function is a piece of work with a name.
- A parameter goes in, and `return` gives a number back.
- `void` means: nothing.
- A local variable lives only in its function.
- `jsr` jumps there, `rts` jumps back, and the stack remembers the way.

---

The last game of this course has twelve C files. In one single file you would search all day. This week you put things into drawers.

---

## Part 1: Three files

| **File**   | **What is in it**                                                     |
| ---------- | --------------------------------------------------------------------- |
| `player.c` | Everything that the player can do. Such a file is a **module**        |
| `player.h` | A list of what others may use from `player.c`. This is the **header** |
| `main.c`   | The program. It uses the player                                       |

A header is like the menu of a restaurant. It tells you what you can order. How the kitchen makes it, you do not see, and you do not have to.

**A look into [`player.h`](0x000d_files/player.h):**

```c
/** Lives that are left. */
extern unsigned char g_lives;

/**
 * @brief Gets the player ready for a new game.
 */
void PlayerInit(void);

/**
 * @brief Takes one life away.
 * @return 1 if the player can go on, else 0.
 */
unsigned char PlayerLose(void);
```

There are two new things in it. `extern` means: this variable lives in another file, but you may use it. And a line such as `void PlayerInit(void);` has a `;` in place of the brackets. It is only the announcement of the function, its **prototype**.

---

## Part 2: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x000d_files`](0x000d_files)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK13/
|   +-- 0x000d_files/
|   |   +-- main.c
|   |   +-- player.c
|   |   +-- player.h
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK13.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 3: Hands-On Tutorial - More than one file

### Step 1: Review the Source Code

Here is the **complete** program: 72 lines, in the folder [`0x000d_files`](0x000d_files). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                                   | **This week**          |
| ----------------------------------- | ------------------------------------------------ | ---------------------- |
| [`main.c`](0x000d_files/main.c)     | The main loop. Here the program begins           | new or changed: `main` |
| [`player.c`](0x000d_files/player.c) | The things that a player can do                  | new                    |
| [`player.h`](0x000d_files/player.h) | The names in `player.c` that other files may use | new                    |

#### File: [`main.c`](0x000d_files/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "player.h"

/** Rounds that the player could play. */
static unsigned char g_rounds;

/**
 * @brief Program entry point.
 */
void main(void) {
    PlayerInit();
    g_rounds = 1;
    while (PlayerLose()) {
        ++g_rounds;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "player.h"` | Brings in `player.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `static unsigned char g_rounds;` | The variable `g_rounds`: Rounds that the player could play. It lies in the RAM. Only this file can use it. |
| 15 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 16 | `PlayerInit();` | Calls the function `PlayerInit`: Gets the player ready for a new game. After that, the program goes on here. |
| 17 | `g_rounds = 1;` | Puts `1` into `g_rounds`. `g_rounds`: Rounds that the player could play. |
| 18 | `while (PlayerLose()) {` | Repeats the next part while `PlayerLose()` is true, so not 0. `PlayerLose`: Takes one life away. |
| 19 | `++g_rounds;` | Adds 1 to `g_rounds`. `g_rounds`: Rounds that the player could play. |
| 20 | `}` | The end of the loop, back to its beginning. |
| 21 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 22 | `}` | The end of the loop, back to its beginning. |
| 23 | `}` | The end of the function `main`. |

#### File: [`player.c`](0x000d_files/player.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "player.h"

/** Lives that are left. */
unsigned char g_lives;
/** Lives that are lost in all games. */
static unsigned char g_lost;

void PlayerInit(void) {
    g_lives = LIVES_START;
}

unsigned char PlayerLose(void) {
    --g_lives;
    ++g_lost;
    return g_lives != 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "player.h"` | Brings in `player.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It lies in the RAM. |
| 12 | `static unsigned char g_lost;` | The variable `g_lost`: Lives that are lost in all games. It lies in the RAM. Only this file can use it. |
| 14 | `void PlayerInit(void) {` | The function `PlayerInit` begins here. Gets the player ready for a new game. |
| 15 | `g_lives = LIVES_START;` | Puts `LIVES_START` into `g_lives`. `g_lives`: Lives that are left. `LIVES_START` is `3`: Lives at the start of a game. |
| 16 | `}` | The end of the function `PlayerInit`. |
| 18 | `unsigned char PlayerLose(void) {` | The function `PlayerLose` begins here. Takes one life away. It gives back: 1 if the player can go on, else 0. |
| 19 | `--g_lives;` | Takes 1 away from `g_lives`. `g_lives`: Lives that are left. |
| 20 | `++g_lost;` | Adds 1 to `g_lost`. `g_lost`: Lives that are lost in all games. |
| 21 | `return g_lives != 0;` | Leaves the function and gives back `g_lives != 0`. `g_lives`: Lives that are left. `!=` asks if both sides are different. |
| 22 | `}` | The end of the function `PlayerLose`. |

#### File: [`player.h`](0x000d_files/player.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef PLAYER_H
#define PLAYER_H

/** Lives at the start of a game. */
#define LIVES_START 3

/** Lives that are left. */
extern unsigned char g_lives;

/**
 * @brief Gets the player ready for a new game.
 */
void PlayerInit(void);

/**
 * @brief Takes one life away.
 * @return 1 if the player can go on, else 0.
 */
unsigned char PlayerLose(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef PLAYER_H` | Reads the rest of the file only if `PLAYER_H` is not known yet. So nothing is read twice. |
| 8 | `#define PLAYER_H` | Remembers that this file was read. From now on, `PLAYER_H` is known. |
| 11 | `#define LIVES_START 3` | From now on, `LIVES_START` means `3`. Lives at the start of a game. It needs no memory. |
| 14 | `extern unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It is made in another file. This line only says that it exists. |
| 19 | `void PlayerInit(void);` | Says that there is a function `PlayerInit`. Its code is in another file. Gets the player ready for a new game. |
| 25 | `unsigned char PlayerLose(void);` | Says that there is a function `PlayerLose`. Its code is in another file. Takes one life away. It gives back: 1 if the player can go on, else 0. |
| 27 | `#endif` | The end of `#ifndef`. |

The first and the last line of the header, with `#ifndef` and `#endif`, make sure that the compiler reads the header only once, also if two files ask for it.

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 13 -Step
> stepWhile pc!=f02e
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_rounds`   | 3          | `03`                |
| `$9B`       | `g_lives`    | 0          | `00`                |
| `$9C`       | `g_lost`     | 3          | `03`                |

The player begins with 3 lives and loses one in each round. After the third one, `PlayerLose` gives back 0, and the loop ends.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK13\0x000d_files
PS> .\build.ps1 -Run
```

### Step 3: From text to cartridge

The compiler works on **one** C file at a time. It knows nothing about the others. That is why it needs the header. At the end another tool puts all pieces together, the **linker**:

```text
main.c   --> compiler --> main.o   --+
                                     +--> linker --> main.bin
player.c --> compiler --> player.o --+
```

The linker gives every piece its address, and fills the rest of the 4,096 bytes. It also adds a small piece that you never wrote, the _startup code_. When the Atari is switched on, it clears the RAM. Then it calls `main`. This is why our variables begin at 0.

To turn text into a cartridge is called **building**.

### Step 4: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 13 -Step
```

![The debugger](img/WEEK13-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK13a.md](WEEK13a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 4: Breaking It on Purpose

### Step 5: Make a Mistake, and Look What Happens

First remove the line `#include "player.h"` from `main.c`:

```text
main.c:16: Error: Call to undeclared function 'PlayerInit'
```

You know this message. The **compiler** does not know the name. Now put the line back, and write the name of the function wrong in `player.c`: `void PlayerInitt(void) {`

```text
Warning: Unresolved external '_PlayerInit'
```

### What happened

This message is a different one. The compiler was happy, because the header promises a `PlayerInit`. But then the **linker** searched for it in all files, and did not find it. _Unresolved external_ means: somebody has promised this, and nobody has written it.

> **Remember**
>
> _Undeclared_: look at the headers. _Unresolved external_: look for a function that is missing or has another name.

---

## Part 5: Hacking the Cartridge

### Step 6: Change the Finished Cartridge

In the cartridge there are no files any more, only bytes. But they still lie together. Give the player 5 lives:

The address is `$F031`. In the cartridge this is byte `0x031`.

```text
before
$F031  A9 03     lda #$03

after
$F031  A9 05     lda #$05
```

```powershell
PS> .\book\build_chapter.ps1 13 -At 0x031 -Old "A9 03" -New "A9 05" -Run
```

`g_rounds` and `g_lost` are 5 at the end.

---

## Part 6: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Who sees it?

`g_lost` is `static`. What happens if `main.c` writes `g_lost = 0;`?

### Exercise 2: Into which drawer?

You write a space shooter. Which modules would you make? Find at least five.

### Exercise 3: One life more

Add a function `PlayerGain` that gives the player one more life, but never more than 5. Call it once, right after `PlayerInit`.

---

## Part 7: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. What belongs into a header?
2. What does the linker do?
3. What does `extern` mean?
4. Which tool writes _Unresolved external_?

---

## Part 8: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 13 -Answer gain -Run
```

### File: [`answers/gain.c`](0x000d_files/answers/gain.c)

```c
/* FILE: player.h */
/** Most lives that a player can have. */
#define LIVES_MOST 5

/**
 * @brief Gives the player one more life, if there is room.
 */
void PlayerGain(void);
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 3 | `#define LIVES_MOST 5` | From now on, `LIVES_MOST` means `5`. Most lives that a player can have. It needs no memory. |
| 8 | `void PlayerGain(void);` | Says that there is a function `PlayerGain`. Its code is in another file. Gives the player one more life, if there is room. |

```c
/* FILE: player.c */
void PlayerGain(void) {
    if (g_lives < LIVES_MOST)
        ++g_lives;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 10 | `void PlayerGain(void) {` | The function `PlayerGain` begins here. Gives the player one more life, if there is room. |
| 11 | `if (g_lives < LIVES_MOST)` | Is `g_lives < LIVES_MOST` true? Then the next part runs. `g_lives`: Lives that are left. `LIVES_MOST` is `5`: Most lives that a player can have. |
| 12 | `++g_lives;` | Adds 1 to `g_lives`. `g_lives`: Lives that are left. |
| 13 | `}` | The end of the function `PlayerGain`. |

```c
/* FILE: main.c */
/**
 * @brief Program entry point.
 */
void main(void) {
    PlayerInit();
    PlayerGain();
    g_rounds = 1;
    while (PlayerLose()) {
        ++g_rounds;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 18 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 19 | `PlayerInit();` | Calls the function `PlayerInit`: Gets the player ready for a new game. After that, the program goes on here. |
| 20 | `PlayerGain();` | Calls the function `PlayerGain`: Gives the player one more life, if there is room. After that, the program goes on here. |
| 21 | `g_rounds = 1;` | Puts `1` into `g_rounds`. `g_rounds`: Rounds that the player could play. |
| 22 | `while (PlayerLose()) {` | Repeats the next part while `PlayerLose()` is true, so not 0. `PlayerLose`: Takes one life away. |
| 23 | `++g_rounds;` | Adds 1 to `g_rounds`. `g_rounds`: Rounds that the player could play. |
| 24 | `}` | The end of the loop, back to its beginning. |
| 25 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 26 | `}` | The end of the loop, back to its beginning. |
| 27 | `}` | The end of the function `main`. |

---

## Part 9: Summary and Review

### What We Accomplished

Now you can:

1. Split a program into two C files
2. Write a header
3. Tell the messages of the compiler from those of the linker
4. Say what `static` hides

---

## Key Takeaways

1. A module is a C file with everything that belongs together.
2. The header says what others may use.
3. `static` hides a name in its file, and `extern` announces one.
4. The compiler works file by file, and the linker puts everything together.
5. Names in our modules begin with the name of the module, such as `PlayerLose`.

---

## Glossary

| **Word**        | **Meaning**                                                 |
| --------------- | ----------------------------------------------------------- |
| **Building**    | Turning all files of a program into one cartridge           |
| **Header file** | A file with `.h`. It says what is in a C file               |
| **Linker**      | The program that puts all parts together into one cartridge |
| **Module**      | A C file and its header, with one job                       |
| **Prototype**   | A line that says which numbers a function takes and gives   |

---

## Additional Resources

- [Slides of this week](WEEK13-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK13a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 12](../WEEK12/WEEK12.md) | [All weeks](../README.md#syllabus) | [Week 14](../WEEK14/WEEK14.md)

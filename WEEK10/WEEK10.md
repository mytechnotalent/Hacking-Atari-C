# Week 10: Eight Switches: Masks, Flags and Shifts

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

- Set, clear and test one bit
- Say what a mask is
- Multiply and divide by 2, 4 and 8 with shifts
- Tell `&` from `&&`

This week belongs to **Chapter 10: Eight switches** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 9

Last week was about *Again and Again: Loops with for and while*. You should be able to explain these sentences in your own words:

- `for` has a start, a question and a step.
- `while` has only a question.
- The question is asked before each round, also before the first one.
- After the loop, the counter is one step further than in the last round.
- A question that never says no makes a loop without an end.

---

A backpack can hold a key and a lamp. You could take one byte for each thing. But 128 bytes are not many, and a yes or a no needs only one **bit**. So eight things fit into one byte. This week you learn to move a single switch.

---

## Part 1: The signs for bits

| **Sign** | **Name**     | **What it does with each bit** |
| -------- | ------------ | ------------------------------ |
| `&`      | and          | 1 if both bits are 1           |
| `\|`     | or           | 1 if at least one bit is 1     |
| `^`      | exclusive or | 1 if the bits are different    |
| `~`      | not          | 0 becomes 1, and 1 becomes 0   |
| `<<`     | shift left   | Moves all bits to the left     |
| `>>`     | shift right  | Moves all bits to the right    |

> **Watch out**
>
> `&` and `&&` are not the same. `&&` asks about two whole numbers and answers with 0 or 1. `&` works on all eight pairs of bits, one by one.

---

## Part 2: Masks

A number that picks bits is called a **mask**. Think of the tape that a painter puts on a wall: it protects some parts and leaves others open. `HAS_KEY` is `0x01`, so it picks bit 0. `HAS_LAMP` is `0x08`, so it picks bit 3.

**Put something in** with `|`. Where the mask has a 1, the result is 1:

```text
  00000001    the key is in the backpack
| 00001000    HAS_LAMP
  00001001    both are in it
```

**Look** with `&`. Where the mask has a 0, the result is 0:

```text
  00001001    both are in it
& 00001000    HAS_LAMP
  00001000    not 0, so the lamp is there
```

**Take something out** with `&` and `~`. First `~` turns the mask around, and then `&` keeps all the others:

```text
  00001001    both are in it
& 11111110    ~HAS_KEY
  00001000    only the lamp is left
```

**Flip** bits with `^`. Where the mask has a 1, the bit changes. With `0xFF` all eight change.

---

## Part 3: Shifts

In our own numbers you multiply by ten when you move all digits one place to the left: 42 becomes 420. In binary you multiply by **two**.

- `5 << 2` moves two places: 5 becomes 10, then 20. It is 5 times 4.
- `20 >> 1` moves one place to the right: 20 becomes 10. It is 20 divided by 2.

The bits that fall over the edge are lost. This is the fastest way to multiply and divide on the 6507.

---

## Part 4: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x000a_bits`](0x000a_bits)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK10/
|   +-- 0x000a_bits/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK10.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 5: Hands-On Tutorial - Eight switches

### Step 1: Review the Source Code

Here is the **complete** program: 38 lines, in the folder [`0x000a_bits`](0x000a_bits). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                       | **What it is**                         | **This week**          |
| ------------------------------ | -------------------------------------- | ---------------------- |
| [`main.c`](0x000a_bits/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x000a_bits/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Bit 0: the player has the key. */
#define HAS_KEY 0x01
/** Bit 3: the player has the lamp. */
#define HAS_LAMP 0x08

/** Things of the player, one bit for each. */
static unsigned char g_things;
/** Not 0 if the player has the lamp. */
static unsigned char g_lamp;
/** Not 0 if the player has the key. */
static unsigned char g_key;
/** A number that moves to the left. */
static unsigned char g_left;
/** A number that moves to the right. */
static unsigned char g_right;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_things = 0;
    g_things |= HAS_KEY;
    g_things |= HAS_LAMP;
    g_things &= ~HAS_KEY;
    g_lamp = g_things & HAS_LAMP;
    g_key = g_things & HAS_KEY;
    g_left = 5 << 2;
    g_right = g_left >> 1;
    g_right ^= 0xFF;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `#define HAS_KEY 0x01` | From now on, `HAS_KEY` means `0x01`. Bit 0: the player has the key. It needs no memory. |
| 10 | `#define HAS_LAMP 0x08` | From now on, `HAS_LAMP` means `0x08`. Bit 3: the player has the lamp. It needs no memory. |
| 13 | `static unsigned char g_things;` | The variable `g_things`: Things of the player, one bit for each. It lies in the RAM. Only this file can use it. |
| 15 | `static unsigned char g_lamp;` | The variable `g_lamp`: Not 0 if the player has the lamp. It lies in the RAM. Only this file can use it. |
| 17 | `static unsigned char g_key;` | The variable `g_key`: Not 0 if the player has the key. It lies in the RAM. Only this file can use it. |
| 19 | `static unsigned char g_left;` | The variable `g_left`: A number that moves to the left. It lies in the RAM. Only this file can use it. |
| 21 | `static unsigned char g_right;` | The variable `g_right`: A number that moves to the right. It lies in the RAM. Only this file can use it. |
| 26 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 27 | `g_things = 0;` | Puts `0` into `g_things`. `g_things`: Things of the player, one bit for each. |
| 28 | `g_things \|= HAS_KEY;` | Turns on those bits of `g_things` that are 1 in `HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. |
| 29 | `g_things \|= HAS_LAMP;` | Turns on those bits of `g_things` that are 1 in `HAS_LAMP`. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp. |
| 30 | `g_things &= ~HAS_KEY;` | Keeps only those bits of `g_things` that are 1 in `~HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. |
| 31 | `g_lamp = g_things & HAS_LAMP;` | Puts `g_things & HAS_LAMP` into `g_lamp`. `g_lamp`: Not 0 if the player has the lamp. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp. `&` keeps only the bits that are 1 on both sides. |
| 32 | `g_key = g_things & HAS_KEY;` | Puts `g_things & HAS_KEY` into `g_key`. `g_key`: Not 0 if the player has the key. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. `&` keeps only the bits that are 1 on both sides. |
| 33 | `g_left = 5 << 2;` | Puts `5 << 2` into `g_left`. `g_left`: A number that moves to the left. `<< 2` moves all bits 2 to the left. That multiplies by 4. |
| 34 | `g_right = g_left >> 1;` | Puts `g_left >> 1` into `g_right`. `g_right`: A number that moves to the right. `g_left`: A number that moves to the left. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 35 | `g_right ^= 0xFF;` | Switches those bits of `g_right` that are 1 in `0xFF`. `g_right`: A number that moves to the right. |
| 36 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 37 | `}` | The end of the loop, back to its beginning. |
| 38 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 10 -Step
> stepWhile pc!=f047
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_things`   | 8          | `08`                |
| `$9B`       | `g_lamp`     | 8          | `08`                |
| `$9C`       | `g_key`      | 0          | `00`                |
| `$9D`       | `g_left`     | 20         | `14`                |
| `$9E`       | `g_right`    | 245        | `F5`                |

Follow the first box: 0, then 1, then 9, then 8. The key went in, the lamp went in, and the key went out. `g_lamp` is 8, not 1! It is _not 0_, and that is all that an `if` wants to know.

`g_right` was 10, which is `00001010`. After the flip it is `11110101`, so 245.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK10\0x000a_bits
PS> .\build.ps1 -Run
```

### Step 3: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 10 -Step
```

![The debugger](img/WEEK10-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK10a.md](WEEK10a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 6: Breaking It on Purpose

### Step 4: Make a Mistake, and Look What Happens

Forget the `~`, and write `g_things &= HAS_KEY;`.

### What happened

Now the **lamp** is gone, and the key is still there. The mask was not turned around, so `&` kept the key and threw everything else away. There is no message. Such a mistake is easy to make, and it is hard to see. When a thing in your game disappears, look for a missing `~`.

---

## Part 7: Hacking the Cartridge

### Step 5: Change the Finished Cartridge

`29` is the step `and`, and the byte behind it is the mask. In the line for the key, change the mask to `08`:

The address is `$F034`. In the cartridge this is byte `0x034`.

```text
before
$F034  29 01     and #$01

after
$F034  29 08     and #$08
```

```powershell
PS> .\book\build_chapter.ps1 10 -At 0x034 -Old "29 01" -New "29 08" -Run
```

The backpack has only the lamp in it. But the program looks at the wrong switch, and believes that you have the key. `g_key` is 8.

---

## Part 8: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: On paper

Work these out in binary: `0x3C & 0x0F`, `0x3C | 0x81`, `0xFF ^ 0x3C`, `5 << 3`, `100 >> 2`

### Exercise 2: A map

Add a third thing: the map, in bit 2. Put all three into the backpack, and take only the lamp out.

### Exercise 3: Count the ones

Write a loop that counts how many bits of `0xB6` are 1. Look at bit 0, shift to the right, and repeat until nothing is left.

---

## Part 9: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How do you keep only the lower four bits of `x`?
2. How do you switch on bit 7 and leave the others alone?
3. What is `x << 4`, as a multiplication?
4. What is the difference between `&` and `&&`?

---

## Part 10: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 10 -Answer count -Run
```

### File: [`answers/count.c`](0x000a_bits/answers/count.c)

```c
/* FILE: main.c */
/* REMOVE: HAS_KEY HAS_LAMP g_lamp g_key g_right */
/** Number of bits that are 1. */
static unsigned char g_things;
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 4 | `static unsigned char g_things;` | The variable `g_things`: Number of bits that are 1. It lies in the RAM. Only this file can use it. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    g_left = 0xB6;
    while (g_left) {
        g_things += g_left & 0x01;
        g_left >>= 1;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 9 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 10 | `g_left = 0xB6;` | Puts `0xB6` into `g_left`. `g_left`: A number that moves to the left. |
| 11 | `while (g_left) {` | Repeats the next part while `g_left` is true, so not 0. `g_left`: A number that moves to the left. |
| 12 | `g_things += g_left & 0x01;` | Adds `g_left & 0x01` to `g_things`. `g_things`: Number of bits that are 1. `g_left`: A number that moves to the left. `&` keeps only the bits that are 1 on both sides. |
| 13 | `g_left >>= 1;` | Moves all bits of `g_left` to the right, `1` places. `g_left`: A number that moves to the left. `>=` means: bigger, or the same. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 14 | `}` | The end of the loop, back to its beginning. |
| 15 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 16 | `}` | The end of the loop, back to its beginning. |
| 17 | `}` | The end of the function `main`. |

### File: [`answers/map.c`](0x000a_bits/answers/map.c)

```c
/* FILE: main.c */
/* REMOVE: g_lamp g_key g_left g_right */
/** Bit 2: the player has the map. */
#define HAS_MAP 0x04
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 4 | `#define HAS_MAP 0x04` | From now on, `HAS_MAP` means `0x04`. Bit 2: the player has the map. It needs no memory. |

```c
/**
 * @brief Program entry point.
 */
void main(void) {
    g_things = 0;
    g_things |= HAS_KEY;
    g_things |= HAS_LAMP;
    g_things |= HAS_MAP;
    g_things &= ~HAS_LAMP;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 9 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 10 | `g_things = 0;` | Puts `0` into `g_things`. `g_things`: Things of the player, one bit for each. |
| 11 | `g_things \|= HAS_KEY;` | Turns on those bits of `g_things` that are 1 in `HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. |
| 12 | `g_things \|= HAS_LAMP;` | Turns on those bits of `g_things` that are 1 in `HAS_LAMP`. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp. |
| 13 | `g_things \|= HAS_MAP;` | Turns on those bits of `g_things` that are 1 in `HAS_MAP`. `g_things`: Things of the player, one bit for each. `HAS_MAP` is `0x04`: Bit 2: the player has the map. |
| 14 | `g_things &= ~HAS_LAMP;` | Keeps only those bits of `g_things` that are 1 in `~HAS_LAMP`. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp. |
| 15 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 16 | `}` | The end of the loop, back to its beginning. |
| 17 | `}` | The end of the function `main`. |

---

## Part 11: Summary and Review

### What We Accomplished

Now you can:

1. Set, clear and test one bit
2. Say what a mask is
3. Multiply and divide by 2, 4 and 8 with shifts
4. Tell `&` from `&&`

---

## Key Takeaways

1. `|` switches bits on, `& ~` switches them off, `&` looks, `^` flips.
2. A mask is a number that picks bits.
3. `<< 1` is times 2, and `>> 1` is divided by 2.
4. One byte has room for eight answers.

---

## Glossary

| **Word**  | **Meaning**                                 |
| --------- | ------------------------------------------- |
| **Mask**  | A number that picks some bits out of a byte |
| **Shift** | Moving all bits to the left or to the right |

---

## Additional Resources

- [Slides of this week](WEEK10-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK10a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 9](../WEEK09/WEEK09.md) | [All weeks](../README.md#syllabus) | [Week 11](../WEEK11/WEEK11.md)

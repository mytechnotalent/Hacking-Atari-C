# Week 4: Counting Like a Computer: Bits, Bytes and Hex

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

- Read a binary number
- Say why a byte ends at 255
- Turn hex numbers into normal ones
- Find a number in the debugger again

This week belongs to **Chapter 4: Counting like a computer** of the [FREE book, Part 1: The language C](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf).

## Review from Week 3

Last week was about *Boxes with Names: Variables, Addresses and Registers*. You should be able to explain these sentences in your own words:

- A variable is a box in the RAM with a name.
- `=` takes the right side and puts it into the left side.
- A copy does not change when the original changes.
- The chip moves numbers with its registers A, X and Y.
- _Undeclared identifier_ nearly always means a typing mistake.

---

You put a 25 into a box, and the debugger showed `19`. Is it broken? No. It counts in another way, and this week you learn how.

---

## Part 1: Two digits are enough

You count with ten digits, because you have ten fingers. A chip has no fingers. It has wires, and a wire has a voltage or it has none. So a chip has only two digits: 1 and 0.

One such digit is a **bit**. Eight bits together are a **byte**.

In our numbers each place is worth ten times as much as the one to its right: 1, 10, 100. With two digits each place is worth **twice** as much:

| **128** | **64** | **32** | **16** | **8** | **4** | **2** | **1** |
| ------- | ------ | ------ | ------ | ----- | ----- | ----- | ----- |
| 0       | 0      | 1      | 0      | 1     | 0     | 1     | 0     |

To read the number, add the places that have a 1: 32 + 8 + 2 = 42. Counting with two digits is called **binary**.

The bits have numbers, too. The one at the right is _bit 0_, and the one at the left is _bit 7_.

---

## Part 2: The biggest byte

If all eight switches are on, you get 128 + 64 + 32 + 16 + 8 + 4 + 2 + 1 = 255. That is the biggest number that fits into a byte. With 0 there are 256 different ones.

---

## Part 3: Hex: sixteen digits

Binary numbers are long, and it is easy to lose your place. So programmers write bytes with the **hex** digits, which count to sixteen:

| **Decimal** | **0 to 9** | **10** | **11** | **12** | **13** | **14** | **15** |
| ----------- | ---------- | ------ | ------ | ------ | ------ | ------ | ------ |
| Hex         | 0 to 9     | A      | B      | C      | D      | E      | F      |

Why sixteen? Because four bits have exactly 16 possible values. So one hex digit is always four bits, and a byte is always two hex digits:

```text
0010 1010
   2    A     ->  2A
```

The left digit counts sixteens, the right one counts ones: 2 times 16, plus 10, is 42.

In C a hex number begins with `0x`. So `0x2A` and `42` are the same number. Stella writes `$2A`, and so do most books about the Atari. In the RAM of the debugger, all numbers are hex, without any sign in front of them.

---

## Part 4: Setting Up Your Environment

### Prerequisites

Before we start, make sure you have:

1. The tools from [Week 1](../WEEK01/WEEK01.md): cc65, Stella, and Python with py65
2. PowerShell 7, open in the folder `C:\Hacking-Atari-C`
3. An editor, such as Vim
4. The project of this week: [`0x0004_bytes`](0x0004_bytes)

### Project Structure

```text
Hacking-Atari-C/
+-- WEEK04/
|   +-- 0x0004_bytes/
|   |   +-- main.c
|   |   +-- answers/
|   |   +-- Makefile
|   |   +-- build.ps1
|   |   +-- build.sh
|   +-- WEEK04.md
+-- book/
|   +-- build_chapter.ps1
+-- tools/
    +-- cc65/
    +-- stella/
```

---

## Part 5: Hands-On Tutorial - Counting like a computer

### Step 1: Review the Source Code

Here is the **complete** program: 26 lines, in the folder [`0x0004_bytes`](0x0004_bytes). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0004_bytes/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0004_bytes/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** A number with normal digits. */
static unsigned char g_normal;
/** The same number with hex digits. */
static unsigned char g_hex;
/** The biggest number that fits into one byte. */
static unsigned char g_biggest;
/** A number with only one bit that is 1. */
static unsigned char g_one_bit;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_normal = 42;
    g_hex = 0x2A;
    g_biggest = 255;
    g_one_bit = 128;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_normal;` | The variable `g_normal`: A number with normal digits. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_hex;` | The variable `g_hex`: The same number with hex digits. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_biggest;` | The variable `g_biggest`: The biggest number that fits into one byte. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_one_bit;` | The variable `g_one_bit`: A number with only one bit that is 1. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_normal = 42;` | Puts `42` into `g_normal`. `g_normal`: A number with normal digits. |
| 21 | `g_hex = 0x2A;` | Puts `0x2A` into `g_hex`. `g_hex`: The same number with hex digits. |
| 22 | `g_biggest = 255;` | Puts `255` into `g_biggest`. `g_biggest`: The biggest number that fits into one byte. |
| 23 | `g_one_bit = 128;` | Puts `128` into `g_one_bit`. `g_one_bit`: A number with only one bit that is 1. |
| 24 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `}` | The end of the function `main`. |

### Step 2: Build and Run the Program

```powershell
PS> .\book\build_chapter.ps1 4 -Step
> stepWhile pc!=f02c
```

The second line is for the prompt of the debugger. It runs the program to its end. Now look at the RAM:

| **Address** | **Variable** | **Number** | **In the debugger** |
| ----------- | ------------ | ---------- | ------------------- |
| `$9A`       | `g_normal`   | 42         | `2A`                |
| `$9B`       | `g_hex`      | 42         | `2A`                |
| `$9C`       | `g_biggest`  | 255        | `FF`                |
| `$9D`       | `g_one_bit`  | 128        | `80`                |

Compare the last two columns of the table. And look at the first two rows: 42 and `0x2A` are the same byte. The compiler does not care how you write a number. Use the form that is easier to read: 42 for an amount, and `0x2A` when you think of the bits.

`0x80` is a special one. It is 128, so only bit 7 is a 1. You will meet it again and again.

Or build it inside of its own folder. On Linux and macOS, type `make run` there.

```powershell
PS> cd WEEK04\0x0004_bytes
PS> .\build.ps1 -Run
```

### Step 3: Watch Every Line in the Debugger

This opens the yellow window of Stella, and the program stops before its first instruction:

```powershell
PS> .\book\build_chapter.ps1 4 -Step
```

![The debugger](img/WEEK04-DEBUGGER.png)

*The debugger of Stella with this program.*

[WEEK04a.md](WEEK04a.md) goes through the program line by line, with the registers and the whole RAM.

---

## Part 6: Breaking It on Purpose

### Step 4: Make a Mistake, and Look What Happens

Write `g_biggest = 256;`. This is one more than a byte can hold.

> **Stop and predict**
>
> What will be in the box? Think of the counter of an old car that shows 99999, and then drives one more mile.

### What happened

There is no message at all, and the box holds 0! The number 256 needs nine bits. The box has eight, so the ninth one falls away. This is called **wrapping around**, and the next chapter needs it.

> **Remember**
>
> C believes that you know what you are doing. It does not protect you from numbers that are too big.

---

## Part 7: Hacking the Cartridge

### Step 5: Change the Finished Cartridge

You can read the bytes of a cartridge now, because they are hex numbers. Put `FF` where the 42 was:

The address is `$F01A`. In the cartridge this is byte `0x01A`.

```text
before
$F01A  A9 2A     lda #$2a

after
$F01A  A9 FF     lda #$ff
```

```powershell
PS> .\book\build_chapter.ps1 4 -At 0x01A -Old "A9 2A" -New "A9 FF" -Run
```

Look at the first two boxes in the debugger. You have changed one byte, but **both** boxes show `FF`! Why? For the compiler `42` and `0x2A` are the same number. So it loads the number only once, and stores it two times. Here you have the proof that hex is only another way to write.

---

## Part 8: Practice Exercises

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

### Exercise 1: Fill the table

Turn each number into the two other forms, without a calculator.

| **Decimal** | **Binary** | **Hex** |
| ----------- | ---------- | ------- |
| 12          |            |         |
|             | `11000011` |         |
|             |            | `0x64`  |
| 200         |            |         |

### Exercise 2: Read the bits

Without adding: which of these are odd? Which are 128 or more? `00110100`, `10000001`, `01111111`, `11111110`

### Exercise 3: Hundred

Write 100 as a hex number into the program, and put it into `g_hex`. Which two signs does the debugger show?

---

## Part 9: Review Questions

> The answers are at the end of the [FREE book](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf). Try each one yourself first.

1. How much is `0x2A`? Show how you got it.
2. Why does a byte end at 255?
3. How many hex digits has a byte?
4. What does the debugger show for the number 16?

---

## Part 10: The Solutions, and Every Line Explained

Do the exercises first! A solution holds the parts that change. This puts one into a copy of the program:

```powershell
PS> .\book\build_chapter.ps1 4 -Answer hundred -Run
```

### File: [`answers/hundred.c`](0x0004_bytes/answers/hundred.c)

```c
/* FILE: main.c */
/**
 * @brief Program entry point.
 */
void main(void) {
    g_normal = 42;
    g_hex = 0x64;
    g_biggest = 255;
    g_one_bit = 128;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 5 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 6 | `g_normal = 42;` | Puts `42` into `g_normal`. `g_normal`: A number with normal digits. |
| 7 | `g_hex = 0x64;` | Puts `0x64` into `g_hex`. `g_hex`: The same number with hex digits. |
| 8 | `g_biggest = 255;` | Puts `255` into `g_biggest`. `g_biggest`: The biggest number that fits into one byte. |
| 9 | `g_one_bit = 128;` | Puts `128` into `g_one_bit`. `g_one_bit`: A number with only one bit that is 1. |
| 10 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 11 | `}` | The end of the loop, back to its beginning. |
| 12 | `}` | The end of the function `main`. |

---

## Part 11: Summary and Review

### What We Accomplished

Now you can:

1. Read a binary number
2. Say why a byte ends at 255
3. Turn hex numbers into normal ones
4. Find a number in the debugger again

---

## Key Takeaways

1. A bit is 0 or 1. Eight bits are a byte.
2. A byte goes from 0 to 255.
3. One hex digit is four bits. C writes hex numbers with `0x`.
4. The debugger shows all numbers as hex numbers.
5. A number that is too big wraps around, without a message.

---

## Glossary

| **Word**             | **Meaning**                                |
| -------------------- | ------------------------------------------ |
| **Binary**           | Counting with only 0 and 1                 |
| **Bit**              | One 0 or 1                                 |
| **Byte**             | Eight bits, a number from 0 to 255         |
| **Hexadecimal, hex** | Counting with 16 digits, 0 to 9 and A to F |
| **Wrap around**      | Go past 255 and start again at 0           |

---

## Additional Resources

- [Slides of this week](WEEK04-SLIDES.pdf)
- [Every line and the steps in Stella](WEEK04a.md)
- [FREE book as a PDF](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf)
- [Setup of all tools](../SETUP.md)
- [cc65, the C compiler](https://cc65.github.io)
- [Stella, the emulator and debugger](https://stella-emu.github.io)

---

[Week 3](../WEEK03/WEEK03.md) | [All weeks](../README.md#syllabus) | [Week 5](../WEEK05/WEEK05.md)

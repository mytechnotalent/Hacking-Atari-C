---
key: hello
title: Hello, Atari C
week: Hello, Atari C: Three Chips, the Tools and a Blue Screen
line: A small machine, a small language, and your first cartridge
covers: what a computer does, the three chips of the Atari 2600, what the language C is, setting up cc65, Stella and Python on Windows, and a first program that paints the screen
goals:
- say what a computer does, in one sentence
- name the three chips of the Atari 2600 and their jobs
- install all tools
- build a cartridge, start it, and change it
---
@shot games.png | You will write all four games, line by line: *Star Catch*, *Vault Chase*, *Sky Swarm* and *Lampkeeper*. | 90

## What does a computer do?

A computer follows a list of steps. That is all. It reads one step, does it, and reads the next one. It is not smart. It is only very fast, and it never gets bored.

A list of steps for a computer is called a [[program]]. Somebody has to write it. In this book that is you.

Imagine a robot that knows only three steps: _go forward_, _turn left_ and _open door_. You can send it anywhere in your home, but you must tell it everything. If you forget _open door_, it walks into the door. The robot is not wrong. The list is wrong.

A mistake in a program is called a [[bug]]. Everybody makes them, every day. A good programmer is not a person without bugs. A good programmer is a person who finds them.

## The machine

The Atari 2600 came out in 1977. Millions of children played on it. It has three important chips:

| Chip | Job | Compare it with |
| **6507** | Follows the steps of the program | The person who does the work |
| **TIA** | Makes the picture and the sound | The painter and the musician |
| **RIOT** | Has the memory, a timer and the wires to the joystick | The notepad, the clock and the ears |

The 6507 is the [[CPU]], the chip that runs programs. The memory in the RIOT is called [[RAM]]. A program can write numbers there and change them. It has room for 128 numbers. Not 128 thousand: 128!

The program itself is on the cartridge. This kind of memory is called [[ROM]]. It can only be read. Our cartridges have room for 4,096 numbers, and a whole game must fit in: code, pictures and music.

## Why C?

The 6507 understands only numbers. Nobody wants to write a game with numbers alone. So people made languages:

| Language | One line looks like this | What it means |
| **Assembly** | `lda #5` | One line is one step of the chip |
| **C** | `g_lives = 5;` | One line says what you want. A tool finds the steps |

C was made in 1972, five years before the Atari. It is still one of the most used languages of the world. The tool that turns C into steps for the chip is called a [[compiler]]. Ours has the name **cc65**, and it is free.

## Set up the tools

You need these tools. All of them are free:

| Tool | What it does |
| **cc65** | Turns C into a cartridge |
| **Stella** | Acts like an Atari on your screen. Such a program is an [[emulator]] |
| **Python** with **py65** | Checks that your program makes a steady picture |
| **PowerShell** | The window in which you type commands |
| **Vim**, or any other editor | You write your programs in it |

### Step 1: Install the programs

Open **Windows PowerShell** from the Start menu. Type these lines, one after the other, and press Enter after each:

```term
> winget install -e --id Microsoft.PowerShell
> winget install -e --id vim.vim
> winget install -e --id LLVM.LLVM
> winget install -e --id Python.Python.3.14
```

### Step 2: Get the course

Close the window. Get the course from its page: press _Code_ and _Download ZIP_, unpack it, and give the folder the name `C:\Hacking-Atari-C`.

### Step 3: Get cc65 and Stella

Now open **PowerShell 7**, the new one, and use it from now on:

```term
> cd C:\Hacking-Atari-C
> Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
> python -m pip install --user py65
> .\setup.ps1
```

The last line downloads cc65 and Stella into the folder `tools`. At the end you read `Tools are ready`. Something went wrong? `SETUP.md` has a list of common problems, and what to do.

## The program

This is a complete C program for the Atari. It paints the whole screen blue. You do not have to understand all of it today. Read it slowly. Below it, you find every line in words.

@all

## Run it

```term
> .\book\build_chapter.ps1 1 -Run
```

@shot ch01.png | Your first cartridge. | 60

What has just happened? The script gave `main.c` to the compiler. The compiler turned the C code into steps for the 6507 and wrote them into the file `WEEK01\0x0001_hello\build\main.bin`. This file has 4,096 bytes. It is the cartridge. Then Stella opened it.

Now change something. Open the program with your editor:

```term
> vim WEEK01\0x0001_hello\main.c
```

Write `0x42` in place of `0x92`, save the file, and run it again. The screen is red. The first sign after `0x` picks the color, and the second one says how bright it is.

## Break it on purpose

Remove the `;` behind `TIA.colubk = MY_COLOR` and build it again:

```plain
main.c:18: Error: ';' expected
```

### What happened

The compiler tells you the file, the line and the problem. But look closely: the message says line 18, and the `;` is missing in line 17. The compiler only noticed it when it read the next line.

::: note Remember
If you find nothing wrong in the line of a message, look at the line above it.
:::

## Hack it

A finished cartridge is only a row of numbers. You can change it **without the source code**, and that is hacking in its first and best meaning. The color is one of these numbers:

@hack main.c: TIA.colubk | A9 92 | A9 C4

The screen is green now, and the C file still says blue. `A9` is the step _put a number into the register A_, and the byte behind it is the number. In every week you will hack the cartridge that you have built.

## Four games

This course has six parts. In the first two you learn the language C and how the Atari draws. In each of the other four you build a complete game, a small piece every week. All of them are finished in the folder already. Play them now:

| Command | Game |
| `.\book\build_chapter.ps1 34 -Run` | *Star Catch*: hop between the lanes, catch stars, and keep away from the rocks |
| `.\book\build_chapter.ps1 43 -Run` | *Vault Chase*: a maze, two guards, and a coin that turns them around |
| `.\book\build_chapter.ps1 53 -Run` | *Sky Swarm*: a space shooter with waves, bombs and a saucer |
| `.\book\build_chapter.ps1 67 -Run` | *Lampkeeper*: an adventure with eight rooms, a crab and an eel |

The arrow keys are the joystick, and the space bar is the button. The key F2 starts again.

::: watch
Do not only read this book. Type the programs, run them, and break them. You cannot learn to ride a bicycle from a book, and programming is the same.
:::

## What you learned

- A computer follows a list of steps. The list is a program.
- The 6507 runs the program, the TIA makes picture and sound, and the RIOT has the memory and the wires to the joystick.
- RAM can change. ROM cannot.
- The compiler cc65 turns C into a cartridge with 4,096 bytes.
- Stella acts like an Atari and starts your cartridge.

## Your turn

### Who does it?

TIA, 6507 or RIOT? Which chip draws a red rock, adds two numbers, remembers your points, plays a tone, and knows that the joystick is pushed?

### RAM or ROM?

Where would you put these: the picture of a ship, the column of the ship, the notes of a song, the lives that are left?

### A bright one

Paint the screen in the brightest blue that there is. The second sign can be 0 to 9 and A to F.

## Review

1. What is a bug?
2. What does a compiler do?
3. How many numbers fit into the RAM of the Atari?
4. The compiler complains about line 30, but line 30 is fine. Where do you look?

## Answers

**1.** The TIA draws the rock and plays the tone. The 6507 adds. The RIOT remembers the points, because the RAM is in it, and it is connected to the joystick.

**2.** The picture and the notes never change, so they go into the ROM. The column and the lives change, so they need RAM.

**3.** `F` is the biggest digit. The lowest bit of a color does nothing, so `0x9E` and `0x9F` look the same.

@solution 0x0001_hello/bright

**Review**

1. A mistake in a program.
2. It turns the text of a program into steps for the chip.
3. 128.
4. In line 29, and maybe in the lines above it.

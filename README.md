![image](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/Hacking-Atari-C.png?raw=true)

<br>

---
**LEGAL DISCLAIMER:**
The information, tools, and code provided in this repository and course are strictly for educational, research, and defensive purposes only.

You are explicitly prohibited from using any materials contained herein to access, test, modify, or exploit any device, network, or system that you do not own 100% or for which you do not have explicit, documented, and legally binding authorization to interact with.

By using this repository and course, you acknowledge and agree that:
1. Any illegal, unauthorized, or malicious use of this information is solely your responsibility.
2. The author(s) and contributor(s) of this repository and course shall not be held liable for any damages, legal repercussions, criminal charges, or unauthorized actions resulting from the use, misuse, or abuse of the contents herein.
3. You will comply with all applicable local, state, national, and international laws regarding cybersecurity and computer fraud.

**IF YOU DO NOT AGREE WITH THESE TERMS, DO NOT USE THIS REPOSITORY AND COURSE.**

---

<br>

## FREE Reverse Engineering Self-Study Course [HERE](https://github.com/mytechnotalent/Reverse-Engineering)

<br>

# Hacking Atari C
A FREE comprehensive step-by-step course that teaches you to write your own games for the Atari 2600 in the language C. It is made for people who have never programmed. A 7th grader can follow it.

**68 weeks, one small idea each week, and four complete games.** You begin with a single number. In the first 27 weeks you learn the language C and how to draw on a TV. Then you build one game after the other, week by week, until it is really finished: with a title, music, sounds, a score, lives and levels.

| Weeks | Game | What it is |
| --- | --- | --- |
| 28 to 34 | **Star Catch** | Hop through seven lanes in the sky, catch the stars, and do not touch a rock |
| 35 to 43 | **Vault Chase** | A maze game: six mazes, coins, two guards, and magic coins that turn the hunt around |
| 44 to 53 | **Sky Swarm** | A space shooter: 18 enemies that march faster and faster, bombs, a saucer, and waves |
| 54 to 67 | **Lampkeeper** | An adventure: eight rooms, gates, a crab, an eel, and a lamp that must burn again |

![The four games](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/book/art/games.png?raw=true)

Each game fits into 4,096 bytes. In week 68 you begin your own. Every line of C is explained in words, and you watch in the debugger of Stella what the compiler makes of it, with the registers and the whole RAM. Each week you also **hack** a finished cartridge: you change a few bytes and see what happens.

**Do you want to play first?** The four finished cartridges are in the folder [games](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/games), and [PLAYTHROUGH.md](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/PLAYTHROUGH.md) tells you how to play them.

Do you want to write Lampkeeper in assembly? That is the course [Hacking Atari](https://github.com/mytechnotalent/Hacking-Atari).

<br>

# FREE Book

The whole course is one book, with 68 chapters, one for each week:

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

<br>

# Required Skills

Students need only the following items:

- **Basic Computer Use:** You can open a program, type a text, save a file, and find a folder.
- **Reading and Simple Math:** You can add, subtract, multiply and divide. Everything else is explained when it is needed.
- **Patience:** Type the programs yourself. Mistakes are a part of learning, and the course shows you how to find them.

You do **not** need to know any programming language.

<br>

# Hardware

- A computer with Windows 10 or Windows 11 (64 bit)
- About 1 GB of free space for the tools and this course

You do not need an Atari. The emulator Stella acts like one on your screen.

<br>

# Development Environment Setup

Everything is free. [SETUP.md](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/SETUP.md) explains each step slowly, and so does [Week 1](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK01/WEEK01.md).

1. Open **Windows PowerShell** from the Start menu, and install PowerShell 7, the editor Vim, clang-format and Python:

```powershell
winget install -e --id Microsoft.PowerShell
winget install -e --id vim.vim
winget install -e --id LLVM.LLVM
winget install -e --id Python.Python.3.14
```

2. Get the course. Press *Code* and *Download ZIP* on this page, unpack it, and give the folder the name `C:\Hacking-Atari-C`. With [Git](https://git-scm.com/download/win) one line does the same:

```powershell
git clone https://github.com/mytechnotalent/Hacking-Atari-C.git C:\Hacking-Atari-C
```

3. Open **PowerShell 7** and type these lines. The last one downloads the C compiler cc65 and the emulator Stella:

```powershell
cd C:\Hacking-Atari-C
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
python -m pip install --user py65
.\setup.ps1
```

## Example: Build, Run and Step Through a Program

This line builds the first finished game, the program of week 34, and shows it in Stella:

```powershell
PS> .\book\build_chapter.ps1 34 -Run
```

And this one stops it in the debugger, before the first instruction runs. The notebooks tell you what to type there:

```powershell
PS> .\book\build_chapter.ps1 34 -Step
```

Do you want to play the big adventure first?

```powershell
PS> .\build.ps1 -Run
```

<br>

# How the Repository Is Organized

| Folder or file | What it holds |
| --- | --- |
| `WEEK01` to `WEEK68` | One folder for each week with its notebooks, its slides and its project |
| `WEEKnn/0x...` | The project of the week: the whole source code, the scripts to build it, and the solutions in `answers` |
| `WEEKnn.md` | The notebook of the week, with every source file as a whole: read this first |
| `WEEKnna.md` | The second notebook: source code, every line in words, the way into Stella, and the steps |
| `WEEKnn-SLIDES.pdf` | The slides of the week, also as pictures in `slides` |
| `games` | The four finished cartridges, ready to play |
| `src`, `include`, `rooms.txt`, `build.ps1` | The complete game Lampkeeper in C |
| `check_frame.py`, `pack_rooms.py` | Checks that a picture has 262 lines, and turns `rooms.txt` into tables |
| `book` | What the FREE book, the notebooks and the slides are made from |
| `textbook` | The FREE book as one PDF |
| `WEEK68/0x0044_your-game` | A small game to begin your own |
| `book/build_chapter.ps1` | Builds a program, checks its picture, and opens it in Stella |
| `book/chapters` | The text of the course. The book, the notebooks and the slides are made from it |
| `book/tools` | Builds and tests every program, and checks the style of the code |
| `PLAYTHROUGH.md` | How to play and win all four games |
| `STORY.md`, `MAP.svg` | The story of Lampkeeper, and its map |

<br>

# Syllabus

# Part 1: The language C

Weeks 1 to 14.

## Week 1

Hello, Atari C: Three Chips, the Tools and a Blue Screen

### Week 1 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK01/WEEK01-SLIDES.pdf)

### Week 1 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK01/WEEK01.md)

### Week 1a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK01/WEEK01a.md)

### Chapter 1: Hello, Atari C

This chapter covers what a computer does, the three chips of the Atari 2600, what the language C is, setting up cc65, Stella and Python on Windows, and a first program that paints the screen.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK01/0x0001_hello) for the source code.

## Week 2

One Step After the Other: main, Lines and the Debugger

### Week 2 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK02/WEEK02-SLIDES.pdf)

### Week 2 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK02/WEEK02.md)

### Week 2a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK02/WEEK02a.md)

### Chapter 2: One step after the other

This chapter covers how a C program is built up, main, the order of the lines, comments, and the debugger of Stella.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK02/0x0002_steps) for the source code.

## Week 3

Boxes with Names: Variables, Addresses and Registers

### Week 3 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK03/WEEK03-SLIDES.pdf)

### Week 3 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK03/WEEK03.md)

### Week 3a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK03/WEEK03a.md)

### Chapter 3: Boxes with names

This chapter covers variables and their addresses, what the sign = does, copying a variable, and the registers of the 6507.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK03/0x0003_variables) for the source code.

## Week 4

Counting Like a Computer: Bits, Bytes and Hex

### Week 4 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK04/WEEK04-SLIDES.pdf)

### Week 4 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK04/WEEK04.md)

### Week 4a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK04/WEEK04a.md)

### Chapter 4: Counting like a computer

This chapter covers counting with two digits, bytes from 0 to 255, hexadecimal numbers, and how C writes them.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK04/0x0004_bytes) for the source code.

## Week 5

Plus and Minus: Adding, Counting and the Edge of a Byte

### Week 5 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK05/WEEK05-SLIDES.pdf)

### Week 5 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK05/WEEK05.md)

### Week 5a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK05/WEEK05a.md)

### Chapter 5: Plus and minus

This chapter covers adding and subtracting, short forms such as += and --, sums that the compiler works out, and numbers that wrap around.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK05/0x0005_math) for the source code.

## Week 6

Big Numbers and Cold Numbers: int and signed char

### Week 6 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK06/WEEK06-SLIDES.pdf)

### Week 6 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK06/WEEK06.md)

### Week 6a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK06/WEEK06a.md)

### Chapter 6: Big numbers and cold numbers

This chapter covers the types unsigned int and signed char, numbers with two bytes, taking them apart, and numbers below zero.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK06/0x0006_sizes) for the source code.

## Week 7

Asking Questions: if, else and Comparing Numbers

### Week 7 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK07/WEEK07-SLIDES.pdf)

### Week 7 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK07/WEEK07.md)

### Week 7a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK07/WEEK07a.md)

### Chapter 7: Asking questions

This chapter covers if and else, the six ways to compare two numbers, blocks with brackets, and how the chip jumps.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK07/0x0007_questions) for the source code.

## Week 8

And, Or, Not: Putting Questions Together

### Week 8 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK08/WEEK08-SLIDES.pdf)

### Week 8 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK08/WEEK08.md)

### Week 8a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK08/WEEK08a.md)

### Chapter 8: And, or, not

This chapter covers the signs for and, or and not, chains with else if, and how the chip answers a question in two steps.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK08/0x0008_logic) for the source code.

## Week 9

Again and Again: Loops with for and while

### Week 9 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK09/WEEK09-SLIDES.pdf)

### Week 9 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK09/WEEK09.md)

### Week 9a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK09/WEEK09a.md)

### Chapter 9: Again and again

This chapter covers the for loop with its three parts, the while loop, counting rounds, and loops that never end.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK09/0x0009_loops) for the source code.

## Week 10

Eight Switches: Masks, Flags and Shifts

### Week 10 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK10/WEEK10-SLIDES.pdf)

### Week 10 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK10/WEEK10.md)

### Week 10a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK10/WEEK10a.md)

### Chapter 10: Eight switches

This chapter covers the signs for single bits, masks, a backpack in one byte, and shifts that multiply and divide by two.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK10/0x000a_bits) for the source code.

## Week 11

Many Numbers, One Name: Tables in ROM and RAM

### Week 11 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK11/WEEK11-SLIDES.pdf)

### Week 11 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK11/WEEK11.md)

### Week 11a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK11/WEEK11a.md)

### Chapter 11: Many numbers, one name

This chapter covers tables, the index, const tables in the ROM, walking through a table with a loop, and what happens behind the end.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK11/0x000b_tables) for the source code.

## Week 12

Your Own Commands: Functions, Parameters and Results

### Week 12 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK12/WEEK12-SLIDES.pdf)

### Week 12 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK12/WEEK12.md)

### Week 12a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK12/WEEK12a.md)

### Chapter 12: Your own commands

This chapter covers writing functions, parameters, return, local variables, void, and how the chip jumps there and back.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK12/0x000c_functions) for the source code.

## Week 13

More Than One File: Headers, Modules and the Linker

### Week 13 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK13/WEEK13-SLIDES.pdf)

### Week 13 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK13/WEEK13.md)

### Week 13a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK13/WEEK13a.md)

### Chapter 13: More than one file

This chapter covers programs with several C files, header files, include, extern, include guards, and what the linker does.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK13/0x000d_files) for the source code.

## Week 14

What the Compiler Makes: Every Line Has a Price

### Week 14 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK14/WEEK14-SLIDES.pdf)

### Week 14 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK14/WEEK14.md)

### Week 14a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK14/WEEK14a.md)

### Chapter 14: What the compiler makes

This chapter covers cycles, the timer of the RIOT, which C is fast and which is slow on a 6507, and tricks of the compiler.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK14/0x000e_compiler) for the source code.

<br>

# Part 2: Drawing on a TV

Weeks 15 to 27.

## Week 15

The Heartbeat of the TV: One Frame with 262 Lines

### Week 15 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK15/WEEK15-SLIDES.pdf)

### Week 15 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK15/WEEK15.md)

### Week 15a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK15/WEEK15a.md)

### Chapter 15: The heartbeat of the TV

This chapter covers how an old TV draws, scanlines and frames, vertical sync, vertical blank and overscan, the timer that keeps the picture steady, and a main loop.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK15/0x000f_frame) for the source code.

## Week 16

A Rainbow: One Color for Every Line

### Week 16 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK16/WEEK16-SLIDES.pdf)

### Week 16 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK16/WEEK16.md)

### Week 16a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK16/WEEK16a.md)

### Chapter 16: A rainbow

This chapter covers changing a color while the beam draws, drawing with a loop of lines, and movement with a frame counter.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK16/0x0010_rainbow) for the source code.

## Week 17

Walls of Blocks: The Playfield

### Week 17 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK17/WEEK17-SLIDES.pdf)

### Week 17 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK17/WEEK17.md)

### Week 17a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK17/WEEK17a.md)

### Chapter 17: Walls of blocks

This chapter covers the playfield with its three registers and their strange order, the mirror, and drawing a picture from three tables.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK17/0x0011_walls) for the source code.

## Week 18

A Picture That Can Move: Your First Sprite

### Week 18 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK18/WEEK18-SLIDES.pdf)

### Week 18 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK18/WEEK18.md)

### Week 18a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK18/WEEK18a.md)

### Chapter 18: A picture that can move

This chapter covers sprites, drawing them on paper, the registers grp0, colup0, nusiz0 and resp0, and drawing row by row.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK18/0x0012_sprite) for the source code.

## Week 19

To the Right Column: Placing a Sprite

### Week 19 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK19/WEEK19-SLIDES.pdf)

### Week 19 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK19/WEEK19.md)

### Week 19a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK19/WEEK19a.md)

### Chapter 19: To the right column

This chapter covers how to place a sprite with the beam, dividing by 15 with a loop, the fine move with HMOVE, a first small piece of assembly, and movement.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK19/0x0013_place) for the source code.

## Week 20

The Joystick: You Are in Control

### Week 20 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK20/WEEK20-SLIDES.pdf)

### Week 20 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK20/WEEK20.md)

### Week 20a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK20/WEEK20a.md)

### Chapter 20: The joystick

This chapter covers reading the joystick, bits that are 0 while pressed, moving in four directions, and stopping at the edges.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK20/0x0014_joystick) for the source code.

## Week 21

Digits: A Table with Ten Pictures

### Week 21 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK21/WEEK21-SLIDES.pdf)

### Week 21 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK21/WEEK21.md)

### Week 21a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK21/WEEK21a.md)

### Chapter 21: Digits

This chapter covers a font, tables of pictures, finding a picture with a shift, and counting seconds.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK21/0x0015_digits) for the source code.

## Week 22

Six in a Row: Two Sprites Write Six Digits

### Week 22 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK22/WEEK22-SLIDES.pdf)

### Week 22 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK22/WEEK22.md)

### Week 22a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK22/WEEK22a.md)

### Chapter 22: Six in a row

This chapter covers copies of sprites, changing a sprite while the beam draws it, the delay registers, zero page pointers, and why this part is written in assembly.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK22/0x0016_banner) for the source code.

## Week 23

Words: A Text Module for All Games

### Week 23 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK23/WEEK23-SLIDES.pdf)

### Week 23 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK23/WEEK23.md)

### Week 23a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK23/WEEK23a.md)

### Chapter 23: Words

This chapter covers letters in the font, words as tables of numbers, functions that build on each other, do and while, and drawing two lines of text.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK23/0x0017_text) for the source code.

## Week 24

Dice: Random Numbers from a Shift Register

### Week 24 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK24/WEEK24-SLIDES.pdf)

### Week 24 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK24/WEEK24.md)

### Week 24a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK24/WEEK24a.md)

### Chapter 24: Dice

This chapter covers random numbers with shifts and an exclusive or, the seed, throwing numbers away, and the button of the joystick.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK24/0x0018_random) for the source code.

## Week 25

Points: Counting in Decimal

### Week 25 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK25/WEEK25-SLIDES.pdf)

### Week 25 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK25/WEEK25.md)

### Week 25a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK25/WEEK25a.md)

### Chapter 25: Points

This chapter covers decimal mode, a score with four digits, carrying to the next two digits, and counting one press of the button only once.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK25/0x0019_score) for the source code.

## Week 26

Sounds: Beeps, Buzzes and Explosions

### Week 26 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK26/WEEK26-SLIDES.pdf)

### Week 26 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK26/WEEK26.md)

### Week 26a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK26/WEEK26a.md)

### Chapter 26: Sounds

This chapter covers the sound registers of the TIA, sounds as tables, a slide, fading out, and the short form of if.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK26/0x001a_effects) for the source code.

## Week 27

A Song: Notes, Beats and Pauses

### Week 27 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK27/WEEK27-SLIDES.pdf)

### Week 27 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK27/WEEK27.md)

### Week 27a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK27/WEEK27a.md)

### Chapter 27: A song

This chapter covers a song as two tables, beats, pauses, the end mark, two songs in one table, and playing music next to effects.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK27/0x001b_song) for the source code.

<br>

# Part 3: Game 1: Star Catch

Weeks 28 to 34.

## Week 28

Star Catch 1: The Title and the End of the Game

### Week 28 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK28/WEEK28-SLIDES.pdf)

### Week 28 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK28/WEEK28.md)

### Week 28a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK28/WEEK28a.md)

### Chapter 28: A Title and an End

This chapter covers one function for several screens, tables of words and songs, a button that sleeps for a moment, blinking, and the best score.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK28/0x001c_title) for the source code.

## Week 29

Star Catch 2: The Sky, the Ground and the Catcher

### Week 29 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK29/WEEK29-SLIDES.pdf)

### Week 29 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK29/WEEK29.md)

### Week 29a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK29/WEEK29a.md)

### Chapter 29: The Sky and the Ground

This chapter covers the kernel of a game in assembly, lanes, counting cycles, pictures with several poses, and the frame loop of a game.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK29/0x001d_ground) for the source code.

## Week 30

Star Catch 3: Stars and Rocks in the Lanes

### Week 30 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK30/WEEK30-SLIDES.pdf)

### Week 30 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK30/WEEK30.md)

### Week 30a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK30/WEEK30a.md)

### Chapter 30: Stars and Rocks

This chapter covers using one sprite again in each lane, tables with one entry for each lane, bits as a list of yes and no, and spreading work over several frames.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK30/0x001e_things) for the source code.

## Week 31

Star Catch 4: Seven Speeds

### Week 31 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK31/WEEK31-SLIDES.pdf)

### Week 31 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK31/WEEK31.md)

### Week 31a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK31/WEEK31a.md)

### Chapter 31: The Sky Moves

This chapter covers slow movement with parts of a pixel, noticing when a byte is full, moving left with 255, and going around the edge of the screen.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK31/0x001f_moving) for the source code.

## Week 32

Star Catch 5: Walk and Hop

### Week 32 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK32/WEEK32-SLIDES.pdf)

### Week 32 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK32/WEEK32.md)

### Week 32a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK32/WEEK32a.md)

### Chapter 32: Hop!

This chapter covers walking with edges, two poses while walking, hopping from lane to lane, and a waiting time between two hops.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK32/0x0020_catcher) for the source code.

## Week 33

Star Catch 6: Stars, Rocks and Lives

### Week 33 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK33/WEEK33-SLIDES.pdf)

### Week 33 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK33/WEEK33.md)

### Week 33a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK33/WEEK33a.md)

### Chapter 33: Catch and Crash

This chapter covers the collision bits of the TIA, what a touch means, losing lives, the hit animation, starting the next level, and the end of the game.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK33/0x0021_hits) for the source code.

## Week 34

Star Catch 7: The Finished Game

### Week 34 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK34/WEEK34-SLIDES.pdf)

### Week 34 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK34/WEEK34.md)

### Week 34a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK34/WEEK34a.md)

### Chapter 34: Star Catch

This chapter covers levels from tables, speed that grows, the number of the level, a moment to get ready, a sound that drives you on, and testing a finished game.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK34/0x0022_star-catch) for the source code.

<br>

# Part 4: Game 2: Vault Chase

Weeks 35 to 43.

## Week 35

Vault Chase 1: The Maze

### Week 35 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK35/WEEK35-SLIDES.pdf)

### Week 35 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK35/WEEK35.md)

### Week 35a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK35/WEEK35a.md)

### Chapter 35: A Maze from Numbers

This chapter covers planning a maze game, the playfield as a map, cells and lines, the mirrored half, and a kernel for walls.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK35/0x0023_maze) for the source code.

## Week 36

Vault Chase 2: The Runner

### Week 36 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK36/WEEK36-SLIDES.pdf)

### Week 36 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK36/WEEK36.md)

### Week 36a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK36/WEEK36a.md)

### Chapter 36: The Runner

This chapter covers a direction as a number, tables for steps, a sprite that looks to the other side, and going around the edge.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK36/0x0024_runner) for the source code.

## Week 37

Vault Chase 3: Walls and Wishes

### Week 37 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK37/WEEK37-SLIDES.pdf)

### Week 37 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK37/WEEK37.md)

### Week 37a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK37/WEEK37a.md)

### Chapter 37: Walls That Stop You

This chapter covers from a pixel to a cell, finding a bit in the maze, turning only at cells, and remembering what the player wants.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK37/0x0025_walls-stop) for the source code.

## Week 38

Vault Chase 4: Something to Collect

### Week 38 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK38/WEEK38-SLIDES.pdf)

### Week 38 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK38/WEEK38.md)

### Week 38a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK38/WEEK38a.md)

### Chapter 38: Coins and a Diamond

This chapter covers a missile as a coin, finding a random open cell, working in turns when time is short, and counting coins.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK38/0x0026_coin) for the source code.

## Week 39

Vault Chase 5: The First Guard

### Week 39 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK39/WEEK39-SLIDES.pdf)

### Week 39 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK39/WEEK39.md)

### Week 39a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK39/WEEK39a.md)

### Chapter 39: A Guard Goes for a Walk

This chapter covers a second figure in the maze, random turns, why nobody turns back, and two sprites in one kernel line.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK39/0x0027_guard) for the source code.

## Week 40

Vault Chase 6: The Guard Hunts You

### Week 40 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK40/WEEK40-SLIDES.pdf)

### Week 40 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK40/WEEK40.md)

### Week 40a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK40/WEEK40a.md)

### Chapter 40: The Hunt

This chapter covers distance, sorting four directions, a list of wishes, a little chance against running in circles, and losing a life.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK40/0x0028_chase) for the source code.

## Week 41

Vault Chase 7: The Second Guard

### Week 41 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK41/WEEK41-SLIDES.pdf)

### Week 41 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK41/WEEK41.md)

### Week 41a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK41/WEEK41a.md)

### Chapter 41: Two Guards, One Sprite

This chapter covers flicker, tables for several figures, taking turns, and a second guard with another idea.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK41/0x0029_two-guards) for the source code.

## Week 42

Vault Chase 8: Now You Are the Hunter

### Week 42 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK42/WEEK42-SLIDES.pdf)

### Week 42 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK42/WEEK42.md)

### Week 42a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK42/WEEK42a.md)

### Chapter 42: Magic Coins

This chapter covers a state that lasts for some time, running away with the same code, a warning before the end, and points for a guard.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK42/0x002a_magic) for the source code.

## Week 43

Vault Chase 9: The Finished Game

### Week 43 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK43/WEEK43-SLIDES.pdf)

### Week 43 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK43/WEEK43.md)

### Week 43a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK43/WEEK43a.md)

### Chapter 43: Vault Chase

This chapter covers several mazes in one table, choosing a maze for a level, guards that get faster, less fear in later levels, and rules for good mazes.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK43/0x002b_vault-chase) for the source code.

<br>

# Part 5: Game 3: Sky Swarm

Weeks 44 to 53.

## Week 44

Sky Swarm 1: Your Ship

### Week 44 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK44/WEEK44-SLIDES.pdf)

### Week 44 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK44/WEEK44.md)

### Week 44a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK44/WEEK44a.md)

### Chapter 44: The Ship

This chapter covers planning a shooter, taking files from an older game, a kernel for a free sky, and the ground.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK44/0x002c_ship) for the source code.

## Week 45

Sky Swarm 2: The Shot

### Week 45 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK45/WEEK45-SLIDES.pdf)

### Week 45 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK45/WEEK45.md)

### Week 45a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK45/WEEK45a.md)

### Chapter 45: Fire!

This chapter covers the missile as a shot, starting and ending it, why there is only one, and speed.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK45/0x002d_shot) for the source code.

## Week 46

Sky Swarm 3: The First Enemy

### Week 46 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK46/WEEK46-SLIDES.pdf)

### Week 46 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK46/WEEK46.md)

### Week 46a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK46/WEEK46a.md)

### Chapter 46: One Enemy

This chapter covers a kernel in three parts, placing a sprite in the middle of the picture, and testing one thing before you build many.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK46/0x002e_enemy) for the source code.

## Week 47

Sky Swarm 4: The Swarm

### Week 47 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK47/WEEK47-SLIDES.pdf)

### Week 47 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK47/WEEK47.md)

### Week 47a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK47/WEEK47a.md)

### Chapter 47: Eighteen at Once

This chapter covers three copies of a sprite, six lanes, a byte that says who is still there, and tables that turn this byte into a picture.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK47/0x002f_swarm) for the source code.

## Week 48

Sky Swarm 5: Left, Right, Down

### Week 48 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK48/WEEK48-SLIDES.pdf)

### Week 48 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK48/WEEK48.md)

### Week 48a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK48/WEEK48a.md)

### Chapter 48: The March

This chapter covers moving in steps, turning around at the edge, coming down, wings, a rhythm, and speed that comes from the number of enemies.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK48/0x0030_march) for the source code.

## Week 49

Sky Swarm 6: Hits and Points

### Week 49 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK49/WEEK49-SLIDES.pdf)

### Week 49 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK49/WEEK49.md)

### Week 49a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK49/WEEK49a.md)

### Chapter 49: Hit!

This chapter covers from a touch to one enemy, dividing a place into lane and column, removing one bit, a small burst, and the end of a wave.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK49/0x0031_hits) for the source code.

## Week 50

Sky Swarm 7: Bombs

### Week 50 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK50/WEEK50-SLIDES.pdf)

### Week 50 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK50/WEEK50.md)

### Week 50a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK50/WEEK50a.md)

### Chapter 50: They Shoot Back

This chapter covers the ball of the TIA, two bombs that take turns, choosing a column by chance, the lowest enemy of a column, and a mistake that we made ourselves.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK50/0x0032_bombs) for the source code.

## Week 51

Sky Swarm 8: Lives and the End

### Week 51 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK51/WEEK51-SLIDES.pdf)

### Week 51 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK51/WEEK51.md)

### Week 51a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK51/WEEK51a.md)

### Chapter 51: Three Ships

This chapter covers a bomb hits the ship, an explosion with several pictures, two ways to lose, and putting everything in order after a crash.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK51/0x0033_lives) for the source code.

## Week 52

Sky Swarm 9: A Surprise

### Week 52 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK52/WEEK52-SLIDES.pdf)

### Week 52 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK52/WEEK52.md)

### Week 52a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK52/WEEK52a.md)

### Chapter 52: The Red Saucer

This chapter covers using the empty lane, a clock that hangs on the swarm, telling two targets apart by their row, and points as a temptation.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK52/0x0034_saucer) for the source code.

## Week 53

Sky Swarm 10: The Finished Game

### Week 53 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK53/WEEK53-SLIDES.pdf)

### Week 53 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK53/WEEK53.md)

### Week 53a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK53/WEEK53a.md)

### Chapter 53: Sky Swarm

This chapter covers waves that get harder, limits that keep a game possible, the number of the wave, and a test that looks at the screen.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK53/0x0035_sky-swarm) for the source code.

<br>

# Part 6: Game 4: Lampkeeper

Weeks 54 to 68.

## Week 54

Drawing a Room: The Playfield in Pure C

### Week 54 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK54/WEEK54-SLIDES.pdf)

### Week 54 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK54/WEEK54.md)

### Week 54a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK54/WEEK54a.md)

### Chapter 54: Drawing a room

This chapter covers the playfield registers PF0, PF1 and PF2, the mirror, tables of walls made from a text file, and drawing a room in pure C.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK54/0x0036_room) for the source code.

## Week 55

The Kernel: The One Part That Is Not C

### Week 55 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK55/WEEK55-SLIDES.pdf)

### Week 55 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK55/WEEK55.md)

### Week 55a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK55/WEEK55a.md)

### Chapter 55: The kernel

This chapter covers sprites and missiles of the TIA, why the drawing loop is written in assembly, how C and assembly work together, and what the kernel wants from the C code.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK55/0x0037_kernel) for the source code.

## Week 56

Joystick and Walking: The Keeper Learns to Move

### Week 56 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK56/WEEK56-SLIDES.pdf)

### Week 56 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK56/WEEK56.md)

### Week 56a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK56/WEEK56a.md)

### Chapter 56: Joystick and walking

This chapter covers reading the joystick and the reset switch, moving a sprite, turning it around with one bit, and stopping at the edges.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK56/0x0038_joystick) for the source code.

## Week 57

Walls: Ask Before You Walk

### Week 57 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK57/WEEK57-SLIDES.pdf)

### Week 57 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK57/WEEK57.md)

### Week 57a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK57/WEEK57a.md)

### Chapter 57: Walls

This chapter covers finding the wall at any place of the screen, shifts that turn pixels into blocks, checking the corners of the keeper, and sliding along walls.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK57/0x0039_walls) for the source code.

## Week 58

Eight Rooms: A World on Four Kilobytes

### Week 58 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK58/WEEK58-SLIDES.pdf)

### Week 58 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK58/WEEK58.md)

### Week 58a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK58/WEEK58a.md)

### Chapter 58: Eight rooms

This chapter covers a map as tables, walking from room to room, and planning a world with openings that fit together.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK58/0x003a_rooms) for the source code.

## Week 59

Picking Up Items: One Press, One Action

### Week 59 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK59/WEEK59-SLIDES.pdf)

### Week 59 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK59/WEEK59.md)

### Week 59a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK59/WEEK59a.md)

### Chapter 59: Picking up items

This chapter covers tables that belong together, finding what the keeper touches, a button that acts once for each press, and carrying an item.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK59/0x003b_items) for the source code.

## Week 60

Sharing One Sprite: The Art of Flicker

### Week 60 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK60/WEEK60-SLIDES.pdf)

### Week 60 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK60/WEEK60.md)

### Week 60a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK60/WEEK60a.md)

### Chapter 60: Sharing one sprite

This chapter covers showing several things with one sprite by taking turns, a loop that goes on where it stopped, and an item in the hand of the keeper.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK60/0x003c_sharing) for the source code.

## Week 61

Sound: Three Numbers Make a Noise

### Week 61 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK61/WEEK61-SLIDES.pdf)

### Week 61 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK61/WEEK61.md)

### Week 61a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK61/WEEK61a.md)

### Chapter 61: Sound

This chapter covers the sound registers of the TIA, sound effects from tables, fading out, and a small player for a song.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK61/0x003d_sound) for the source code.

## Week 62

Gates and Keys: Walls That Change

### Week 62 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK62/WEEK62-SLIDES.pdf)

### Week 62 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK62/WEEK62.md)

### Week 62a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK62/WEEK62a.md)

### Chapter 62: Gates and keys

This chapter covers a second set of walls for closed gates, checking the item, the row and the column at once, and remembering what is open.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK62/0x003e_gates) for the source code.

## Week 63

The Crab: Your First Enemy

### Week 63 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK63/WEEK63-SLIDES.pdf)

### Week 63 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK63/WEEK63.md)

### Week 63a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK63/WEEK63a.md)

### Chapter 63: The crab

This chapter covers an enemy that walks by itself, sharing the sprite between items and enemies, a hit box, and going back to the start.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK63/0x003f_crab) for the source code.

## Week 64

The Eel: An Enemy That Looks at You

### Week 64 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK64/WEEK64-SLIDES.pdf)

### Week 64 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK64/WEEK64.md)

### Week 64a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK64/WEEK64a.md)

### Chapter 64: The eel

This chapter covers an enemy that follows the keeper, different speeds, noticing the keeper, animation with two pictures, and starting fresh.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK64/0x0040_eel) for the source code.

## Week 65

Shots: Blast, Spit and Three Hits

### Week 65 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK65/WEEK65-SLIDES.pdf)

### Week 65 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK65/WEEK65.md)

### Week 65a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK65/WEEK65a.md)

### Chapter 65: Shots

This chapter covers shots that fly by themselves, one code for two shots, hits, health, a flash and a recoil after a hit.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK65/0x0041_shots) for the source code.

## Week 66

The Lamp and the Winning Song: An End for the Game

### Week 66 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK66/WEEK66-SLIDES.pdf)

### Week 66 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK66/WEEK66.md)

### Week 66a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK66/WEEK66a.md)

### Chapter 66: The lamp and the winning song

This chapter covers winning the game, states of a game, a slow glow made with bits, and safe flashing.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK66/0x0042_lamp) for the source code.

## Week 67

The Full Game: Where Every Byte Went

### Week 67 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK67/WEEK67-SLIDES.pdf)

### Week 67 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK67/WEEK67.md)

### Week 67a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK67/WEEK67a.md)

### Chapter 67: The full game

This chapter covers all files of the finished game, how much ROM and RAM they need, reading the map of the linker, and how professionals test.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK67/0x0043_full-game) for the source code.

## Week 68

Your Own Game: A Starter and a Plan

### Week 68 Slides [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK68/WEEK68-SLIDES.pdf)

### Week 68 Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK68/WEEK68.md)

### Week 68a Notebook [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/WEEK68/WEEK68a.md)

### Chapter 68: Your own game

This chapter covers a small game to start from, reusing the parts of Lampkeeper, making it your own step by step, and what to learn next.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/textbook/Hacking-Atari-C.pdf) to read the FREE pdf book.

-> Click [HERE](https://github.com/mytechnotalent/Hacking-Atari-C/tree/main/WEEK68/0x0044_your-game) for the source code.

<br>

# License

[MIT License](https://github.com/mytechnotalent/Hacking-Atari-C/blob/main/LICENSE) for the course, the book and all programs by Kevin Thomas.

cc65 and Stella are free programs by other people. This repository does not hold them: `setup.ps1` downloads them from their own pages. The fonts of the book are Atkinson Hyperlegible, JetBrains Mono and Share Tech Mono, all with the SIL Open Font License.

Atari is a trademark of its owner. This course is not made or approved by them.

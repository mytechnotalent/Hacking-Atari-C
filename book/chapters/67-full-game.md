---
key: full-game
title: The full game
week: The Full Game: Where Every Byte Went
line: Every byte has a home
covers: all files of the finished game, how much ROM and RAM they need, reading the map of the linker, and how professionals test
goals:
- say what each file of the game does
- read how much ROM and RAM the game needs
- find the place of a variable in the RAM
- change a finished program without fear
---
@shots ch67 | The start of the adventure, on the Rocks. | The crank in the Boathouse, the first thing that you need. | The fight with the eel in the Grotto. | The lamp is lit. You have won the game!

## You are done

The code of this week is the same as last week, and it is the same as in the folders `src` and `include` at the top of the project. A test compares them byte by byte. **This is the finished game, and you know every line of it.**

Now we look at it from above, as an architect looks at a house.

## The rooms of the house

| File | Its job | Week |
| `main.c` | The plan of each frame | {n:joystick} |
| `frame.c` | Sync and timer, 262 lines | {n:frame} |
| `room.c`, `room_data.c` | Walls and the map | {n:room} |
| `kernel.s` | Draws the picture | {n:kernel} |
| `keeper.c` | Walking | {n:joystick} |
| `item.c` | Items, button, the shared sprite | {n:items} |
| `sound.c` | Effects and the song | {n:sound} |
| `gate.c` | Three gates | {n:gates} |
| `crab.c` | The crab | {n:crab} |
| `eel.c` | The eel | {n:eel} |
| `shot.c` | Blast and spit | {n:shots} |
| `lamp.c` | The victory | {n:lamp} |

Each file has a header that says what it offers. No file knows more than it needs. If you want to change the sound of the gate, you know where to look. This order is worth more than any clever trick.

## One frame of the game

@list 0x0043_full-game/main.c | void main(void) { | }

Between `FrameBegin` and `FrameWaitVisible` the game prepares the picture. After `FrameBeginOverscan` it moves everybody. This order is not by chance:

- Shots fly before the sprites are placed, so you see them at the right place.
- Gates are set before the items, and both before the picture.
- Everything that can need much time is in one of the two dark parts.

## 4,096 bytes

`.\build.ps1` tells you how much of the cartridge is full. This is where the bytes of our game are:

| Part | Bytes | What it is |
| Code | 2,954 | All functions, and the helpers of cc65 |
| Tables | 632 | Walls, pictures, notes, places |
| Start | 26 | Startup code of cc65 |
| Vectors | 6 | Tells the chip where to begin |
| **Together** | **3,618** | of 4,096 |

There are 478 bytes left. That is enough for a new enemy, but not for eight more rooms.

It is interesting to see how it grew:

| After week | Bytes of ROM | Bytes of RAM |
| {n:kernel}, kernel | 1,158 | 41 |
| {n:walls}, walls | 1,531 | 46 |
| {n:items}, items | 1,997 | 63 |
| {n:gates}, gates | 2,511 | 75 |
| {n:eel}, eel | 3,110 | 85 |
| {n:lamp}, lamp | 3,618 | 93 |

There is also a version of this game that is completely in assembly. You find it in the book _Hacking Atari_. It does the same with 2,788 bytes of ROM and 53 bytes of RAM. C costs you space, and it gives you time: the C code is shorter, easier to read and easier to change. Both are good. A professional knows when to use which one.

## 128 bytes of RAM

| Bytes | Used for |
| 26 | Notes of cc65, for example for its own stack |
| 2 | Notes of the kernel |
| 65 | Variables of the game |
| 19 | Free, and the stack of cc65 for parameters |
| 16 | The stack of the chip |

Where is `g_keeper_x`? Look into the file `build\main.sym` after building, or see the list of variables below. With this list and the debugger you can **cheat**: stop the game, write another number into the box, and go on. People who make cheats and hacks for old games work exactly like this. But they have no list of names. They must find out by watching which byte changes.

## How it was tested

`check_frame.py` is a small Atari in Python. It plays the cartridge with all directions of the joystick, with and without the button, and with reset. It checks:

1. Has every frame exactly 262 lines?
2. Is the stack never too high?

It does not know what a crab is. But it finds the worst mistakes in a few seconds, and it never gets tired. The style of the code is checked, too: `.clang-format` says how it should look, and `build.ps1` stops if a file is different.

::: note Remember
Test after each small change. If something breaks, you know what it was: the last thing that you did.
:::

## The program

Here is the whole game, file by file. You know every line of it.

@all

## Run it

```term
> .\book\build_chapter.ps1 67 -Run
```

## Break it on purpose

This time you decide what to break. Take any line, and predict what will happen. Then try it. If you are right three times in a row, you have learned to program.

### What happened

Did the result surprise you? Good. Start the debugger and find out why. There is always a reason. In a computer nothing happens by magic.

## Hack it

This is the finished cartridge, the one that you would sell. Look for the question that wakes up the crab: *is the keeper on the Pier, in room 1?* There is no room 9:

@hack crab.c: if (g_room != ROOM_PIER) | C9 01 | C9 09

The crab sits at the left edge, never moves and never pinches again. You have changed a finished game without its source code. All you needed was one byte, and you knew which one.

## What you learned

- The game has 12 C files and one assembly file, and each has one job.
- It uses 3,618 bytes of ROM and 93 bytes of RAM, plus the stack.
- The order of the calls in the main loop is a decision, not an accident.
- C needs more space than assembly, but less of your time.
- Small steps and tests keep a program healthy.

## Your turn

### Where do I look?

In which file would you change: the color of the crab, the shape of the Tower, the start place of the lens, the length of the short notes, the speed of the shots?

### Is there room?

You want a second song with 40 notes: 40 bytes for the pitches, and 40 for the lengths. Does it fit? And two more rooms, with 36 bytes for walls and 8 for the other tables each?

### Find the byte

Build the game, and find the address of `g_eel_health` in `build\main.sym`. What would you type into the debugger to win against the eel at once?

### Read it aloud

Take the file `keeper.c`, and explain each function to somebody else, or to a rubber duck. Many programmers have one on the desk. When you explain something, you find out what you did not understand.

## Review

1. Which part of the ROM is the biggest?
2. How many bytes of the ROM are free?
3. What does `check_frame.py` check?
4. Why are there two dark parts with work in each frame?
5. What is the price of C, compared with assembly?

## Answers

**1.** `crab.c`, `rooms.txt`, `item.c`, `sound.c` (`BEAT`) and `shot.c`.

**2.** Yes, 80 bytes fit into 478, and then 398 are left. Two rooms need 2 times 44 = 88 bytes. That fits as well.

**3.** The address depends on your compiler. If it is `$B9`, for example, then `ram $b9 #1` leaves the eel with one hit. With `#0` it is dead at once, and the lair opens.

**4.** There is no written answer here. If you got stuck at a line, look at the list of all lines in words below.

**Review**

1. The code.
2. 478.
3. That every frame has 262 lines, and that the stack is not too high.
4. During the picture the chip is busy with drawing.
5. More bytes, and it is slower. But you write it faster and make fewer mistakes.

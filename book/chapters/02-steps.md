---
key: steps
title: One step after the other
week: One Step After the Other: main, Lines and the Debugger
line: Watch your program at work
covers: how a C program is built up, main, the order of the lines, comments, and the debugger of Stella
goals:
- say where a C program starts
- explain what brackets and semicolons are for
- stop a program in the debugger
- run a program line by line, and see what changes
---
Last week you have seen a program that paints. This week you see how a program **moves**: from one line to the next, from top to bottom.

## Where it starts

Every C program begins at the name `main`. The lines between `{` and `}` are its steps. Each line that does something ends with `;`.

The program does the steps from top to bottom, like a cook with a recipe. The order matters: first crack the egg, then fry it.

## A box for a number

This week's program has one line that is new for you:

@list 0x0002_steps/main.c | static unsigned char g_step; | static unsigned char g_step;

It asks for a place in the RAM, and gives it the name `g_step`. Think of a small box with a name on it. Next week is all about such boxes. Today you only need to know: `g_step = 1;` puts the number 1 into this box.

## Notes for people

The text between `/*` and `*/` is a [[comment]]. It is for people, and the compiler skips it. Write down **why** you do something. In three weeks you will thank yourself.

## The program

@all

## Run it

This program paints nothing. It only puts numbers into a box. So how can you see that it works? You look **into the machine**.

A [[debugger]] stops a program and shows you what is inside. It is the best tool that you have, and Stella has one:

@shot debugger/0x0002_steps.png | The debugger of Stella. | 100

It looks like the cockpit of an airplane, but you need only four places:

| Where | What you see |
| Top right | The boxes inside of the 6507: PC, SP, A, X and Y |
| Below them | All 128 bytes of the RAM. Red means: this has just changed |
| Bottom right | The program as steps of the chip. The frame marks the next one |
| Bottom left | The [[prompt]]. Here you type your commands |

Start the program with `-Step` in place of `-Run`:

@see

There it is: the box `g_step` holds a 3. But the program has put a 1 and a 2 into it, too. Where are they? Gone! A box holds only one number, and a new number pushes the old one out.

You need only a few commands for the debugger:

| Command | What it does |
| `step` | Does one step of the chip |
| `stepWhile pc!=f024` | Runs on until the program is at the address `f024` |
| `frame` | Runs on for one picture |
| `run` | Leaves the debugger, and the program goes on |

Near the end of this chapter you find every step of the program, one after the other, with a picture of the RAM. Go through them with Stella. After the first line there is a 1 in the box, then a 2, then a 3.

## The end of the program

A program on your computer ends, and its window closes. Where should a program on the Atari go when it has nothing more to do? There is nothing else. If it ran on, it would read garbage behind its last line.

So all our programs end with `for (;;) { }`. It means: do nothing, forever.

## Break it on purpose

Remove the `;` behind `g_step = 2`. You know the message. The line is the one **below** the mistake:

```plain
main.c:16: Error: ';' expected
```

Now put it back, and change the order of the three lines. Put `g_step = 1;` last. What is in the box at the end?

### What happened

There is a 1 now. The compiler does not mind, because each line alone is fine. It cannot know which order you wanted.

::: note Remember
The compiler finds wrong writing. Wrong thinking you must find yourself.
:::

## Hack it

The number 3 stands in the cartridge, right behind the step `A9` that loads it. Change it to 99, which is `63` in the way the chip writes numbers:

@hack main.c: g_step = 3 | A9 03 | A9 63

This command opens the debugger. Run the program to its end as before. The box shows `63` now.

## What you learned

- A C program starts at `main` and runs from top to bottom.
- Each step ends with a `;`.
- A comment is for people. The compiler skips it.
- The debugger stops the program and shows the RAM.
- Our programs never end. They wait in a loop without an end.

## Your turn

### In your head

What is in `g_step` at the end, if the three lines are `g_step = 9;`, `g_step = 4;` and `g_step = 7;`?

### Count on

Let the program count to 5. Watch each number in the debugger.

### Two notes

Which of these two comments is better, and why? `/* Puts 3 into g_step. */` or `/* The game begins with three lives. */`

## Review

1. Where does every C program start?
2. What does a red number in the RAM of the debugger mean?
3. Why do our programs end with a loop?
4. Does the compiler find a wrong order of the lines?

## Answers

**1.** 7. Only the last number stays.

**2.** Two lines are new. The box shows 5 at the end:

@solution 0x0002_steps/five

**3.** The second one. The first only repeats what the code says already. The second says what the number means.

**Review**

1. At `main`.
2. This byte has just changed.
3. Behind the last line there is only garbage. The program must not run into it.
4. No. It only checks if each line is written in the right way.

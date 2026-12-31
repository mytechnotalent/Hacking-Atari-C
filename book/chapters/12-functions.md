---
key: functions
title: Your own commands
week: Your Own Commands: Functions, Parameters and Results
line: Give a piece of work a name
covers: writing functions, parameters, return, local variables, void, and how the chip jumps there and back
goals:
- write a function and call it
- give it a number, and get one back
- say what `void` means
- explain how the chip finds its way back
---
`main` gets longer and longer. If you need the same work at three places, do you write it three times? No. You give it a name. This week you make your own commands.

## A piece of work with a name

A [[function]] is a group of lines with a name. You write it once, and then you use its name like a new command. To use it means to [[call]] it.

@list 0x000c_functions/main.c | static void __fastcall__ AddPoints(unsigned char points) { | }

Read the first line like this:

| Word | Meaning |
| `static` | Only this file uses the function |
| `void` | It gives nothing back |
| `__fastcall__` | A word of cc65: hand the number over in a register. That is the fastest way |
| `AddPoints` | The name |
| `unsigned char points` | The number that you give to the function: its [[parameter]] |

`AddPoints(60)` runs these lines, with 60 in `points`. The function has one job: it adds, and it takes care that the score never goes over 99. No other line of the program has to think about that again.

## Getting something back

@list 0x000c_functions/main.c | static unsigned char __fastcall__ PointsFor(unsigned char count) { | }

The first word is not `void` but `unsigned char`: this function gives a number back. `return points;` ends the function, and hands the number over.

`unsigned char points = 0;` stands **inside** of the function. It is a [[local variable]]. Nobody outside can see it. Its name can be the same as the parameter of `AddPoints`, and they still have nothing to do with each other.

You can put one call into another one. `AddPoints(PointsFor(3))` first works out the points for three stars, and then adds them.

## The program

@all

## Run it

@see

20 points for two stars, 30 for three, and 60 more: this would be 110. But `AddPoints` stops at 99.

## There and back

How does the chip know where to go on after a function? The step `jsr`, _jump to subroutine_, does two things. It writes down the address of the way back, and then it jumps. The step `rts`, _return from subroutine_, reads this address and jumps back.

These notes lie at the upper end of the RAM, on the [[stack]]. It works like a pile of plates: the last one that you put on is the first one that you take off. Each call needs two bytes. If a function calls a function that calls a function, six bytes are gone. Of 128!

::: watch
The debugger shows the stack at the end of the RAM, near `$FF`. Watch how two bytes appear there with each `jsr`.
:::

You also see `pusha` near the end of this chapter. This is a small helper from the library of cc65. It stores the parameter in the RAM. It takes time, so later we will write functions with no parameter where speed matters.

## Break it on purpose

Remove the line `return points;`:

```plain
main.c:27: Error: Control reaches end of non-void function [-Wreturn-type]
```

### What happened

You have promised a number, and the function ends without one. The compiler points at the closing `}`, the place where the program would fall out of the function.

Now put it back, and give one number too many: `AddPoints(60, 1);`

```plain
main.c:46: Error: Too many arguments in function call
```

The compiler knows what each function wants. That is a reason to write functions: mistakes are found at the door.

## Hack it

The function `PointsFor` is used two times. If you change it, **all** places change that call it. Make each star worth 1 point:

@hack main.c: points += 10; | A9 0A | A9 01

One byte, but `g_stars` is 2 now, and the score is 65: 2 + 3 + 60.

## What you learned

- A function is a piece of work with a name.
- A parameter goes in, and `return` gives a number back.
- `void` means: nothing.
- A local variable lives only in its function.
- `jsr` jumps there, `rts` jumps back, and the stack remembers the way.

## Your turn

### What comes back?

What does `PointsFor(4)` give back? And `PointsFor(0)`? And `PointsFor(30)`? Be careful.

### The bigger one

Write a function `Bigger` that gets two numbers and gives the bigger one back. Try it with 12 and 40.

### A hidden bug

`AddPoints` is not perfect. The score is 90, and you add 200 points. What happens? Repair it.

## Review

1. What is the difference between a parameter and a result?
2. Who can use a local variable?
3. What does `jsr` write to the stack?
4. Why is it good to have only one place that changes the score?

## Answers

**1.** 40, 0, and 44: 300 does not fit into a byte.

**2.** `return` ends the function at once. So there is no need for an `else`.

@solution 0x000c_functions/bigger

**3.** 90 + 200 is 290, and the byte wraps around to 34. This is less than 99, so nobody notices. The repaired function asks **before** it adds: is there enough room?

@solution 0x000c_functions/safe

**Review**

1. A parameter goes into the function, and a result comes out.
2. Only the function in which it stands.
3. The address of the way back.
4. A rule such as _never more than 99_ must be written only once, and nobody can forget it.

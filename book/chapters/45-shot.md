---
key: shot
title: Fire!
week: Sky Swarm 2: The Shot
line: One button, one shot
covers: the missile as a shot, starting and ending it, why there is only one, and speed
goals:
- start a shot at the tip of the ship
- move it up and end it at the top
- hide something by giving it a row that does not exist
- explain a comparison that protects from going below 0
---
@shots ch45 | Ready to shoot. | Fire! The shot has just left the ship. | It is nearly at the top. Then you can shoot again.

What is a shooter without a shot? This week the button gets something to do.

## The missile, once more

In Vault Chase, missile 0 was a coin that lay still. Now it flies. It has the color of the ship, which is just right.

The shot has a column and a row, `g_shot_x` and `g_shot_y`. It has two states:

| State | How do we know? |
| It flies | `g_shot_y` is 0 to 87 |
| There is none | `g_shot_y` is `ROW_HIDDEN`, 200 |

There are only 88 rows. So in row 200, nobody ever sees it. No extra variable is needed for *is it there or not?*.

## Only one at a time

In each frame, `MoveShot` asks one question: is there a shot?

- No: look at the button. Is it pressed? Then start one.
- Yes: move it up. Is it at the top? Then hide it.

So the button does nothing while a shot is flying. That sounds like a limit, but it makes the game better. If you miss, you have to **wait**. So you begin to aim. Many famous shooters work like this.

## The program

@all

## How it works

**From the tip.** The ship is 7 pixels wide, and its tip is in the fourth column. So the shot starts at `g_ship_x + 3`.

**Three rows in a frame.** The shot needs about 25 frames to the top, less than half a second.

**The careful question.** `if (g_shot_y > SHOT_SPEED)` asks **before** the program subtracts. If the row is 2, then 2 - 3 would be -1, and a byte cannot do that. It would become 255.

**The kernel.** Each row now begins with the macro `RowTop`. A macro is a piece of text with a name, and the assembler puts it in wherever the name stands. Why no function? A call costs 12 cycles, and in a scanline there are only 76.

## Run it

```term
> .\book\build_chapter.ps1 45 -Run
```

Hold the button, and fly while you shoot.

## Break it on purpose

In `MoveShot`, make the question less careful: `else if (g_shot_y)` in place of `else if (g_shot_y > SHOT_SPEED)`.

### What happened

The shot leaves the sky at the top. For a second you cannot shoot. Then the same shot comes up out of the **ground** and flies through the sky again. Its row went from 2 to 255, and on down to 87. There it is on the screen once more.

Whenever something in a game comes back from the wrong side, think of a byte that went below 0.

## Hack it

The shot goes up by 3 in each frame: `E9 03` means *subtract 3*. Make it a snail:

@hack ship.c: g_shot_y -= SHOT_SPEED; | E9 03 | E9 01

Now you will aim very carefully.

## What you learned

- Row 200 means: not there.
- One shot at a time makes the player aim.
- Ask before you subtract.
- A macro saves the time of a call.

## Your turn

### How long?

The shot starts in row 77 and moves 1 row in each frame. How many seconds does it need to the top?

### Faster

Let the shot fly 5 rows in each frame.

### Too fast?

An enemy is 4 rows high, and the shot is 3 rows high. What could go wrong if the shot flew 10 rows in each frame?

## Review

1. What does `g_shot_y == ROW_HIDDEN` mean?
2. Why does the button do nothing while a shot flies?
3. Why does the program ask before it subtracts?
4. What is a macro?

## Answers

**1.** 77 frames, a bit more than a second.

**2.** One number:

@solution 0x002d_shot/fast

**3.** In one frame it could be below the enemy, and in the next one above it. They would never touch, and the shot would go right through.

**Review**

1. There is no shot.
2. Only one shot can be in the air.
3. Or the row would go below 0 and become 255.
4. A piece of text with a name. The assembler puts it in wherever the name stands.

---
key: stick
title: The joystick
week: The Joystick: You Are in Control
line: Four wires and four bits
covers: reading the joystick, bits that are 0 while pressed, moving in four directions, and stopping at the edges
goals:
- read the four directions of the joystick
- explain why a pushed direction is a 0
- move a sprite in all four directions
- stop it at the edges of the screen
---
@shots ch20 | In the middle, before you touch the joystick. | The joystick was pushed to the right. | Then up. Go wherever you like.

Until now you only watched. This week you take the joystick, and the face goes where **you** want.

## Four wires

The joystick has four switches, one for each direction. The RIOT puts them into one byte, `RIOT.swcha`:

| Bit | 7 | 6 | 5 | 4 |
| Direction | right | left | down | up |
| Mask | `0x80` | `0x40` | `0x20` | `0x10` |

The other four bits belong to the second joystick.

And now the strange part: a bit is **0 while the stick is pushed**, and 1 while nobody touches it. So the question _is it pushed to the left?_ needs a `!`:

```plain
if (!(RIOT.swcha & JOY_LEFT))
```

Read it from the inside. Keep only bit 6. Is the result 0? Then yes, it is pushed. You know masks from {ch:bits}, and here is why you learned them.

::: deeper
Why upside down? A pushed joystick connects the wire with the ground, and that means 0. With nobody there, a small resistor pulls the wire up to 1. It was the cheapest way to build it.
:::

## The program

@all

## How it works

`MoveSideways` asks two questions for each direction: is it pushed, **and** is there still room? `&& g_x` is short for _and g_x is not 0_. Without it, 0 would become 255.

`MoveUpDown` does the same with `g_y`. This is the number of lines above the sprite. A smaller number is higher on the screen, so **up** makes it smaller.

The four questions are independent. If you push left and up at the same time, both are true, and the face goes diagonally. You did not write a single line for that!

## Run it

```term
> .\book\build_chapter.ps1 20 -Run
```

The arrow keys of your keyboard are the joystick.

## Look inside

Start the program with a held direction. `-Hold L` holds the joystick to the left:

```term
> .\book\build_chapter.ps1 20 -Step -Hold L
```

## Break it on purpose

Remove one pair of brackets: `if (!RIOT.swcha & JOY_LEFT && g_x)`

### What happened

It builds without a message, but the face does not go to the left any more. C does the `!` first, before the `&`. `!RIOT.swcha` is 0, because the byte is not 0. And `0 & JOY_LEFT` is 0, so the answer is always no.

::: note Remember
Put brackets around `&` and `|`, always. They cost nothing.
:::

## Hack it

The mask for left is `40`, and the mask for right is `80`. Exchange the first one, and the face has a mind of its own:

@hack main.c: if (!(RIOT.swcha & JOY_LEFT) | 29 40 | 29 80

Now _right_ means right **and** left at the same time, so the face stands still. And _left_ does nothing at all.

## What you learned

- `RIOT.swcha` has the four directions in its upper four bits.
- A pushed direction is a 0.
- Before you move, ask if there is room.
- Put brackets around a mask.

## Your turn

### Which direction?

What does the player do if the joystick byte is `0x7F`, `0xEF`, `0xFF` or `0xAF`?

### Twice as fast

Let the face go two pixels in each frame to the left and to the right. Be careful at the edges!

### Around the world

When the face leaves the screen at the left, it should come back at the right, and the other way round.

## Review

1. Which bits belong to the first joystick?
2. What is the value of these bits when nobody touches it?
3. Why does _up_ make `g_y` smaller?
4. What does `&& g_x` do?

## Answers

**1.** `0x7F` is right. `0xEF` is up. `0xFF` is nothing. `0xAF` is `10101111`, so bits 6 and 4 are 0: left and up at the same time.

**2.** With steps of two, the face could jump over the edge: from 1 to 255. The question must be _is there room for two?_

@solution 0x0014_joystick/fast

**3.** At the edge the number jumps to the other side:

@solution 0x0014_joystick/around

**Review**

1. Bits 4 to 7.
2. 1.
3. `g_y` is the number of lines above the sprite.
4. It stops the face at the left edge, before 0 can become 255.

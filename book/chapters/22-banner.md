---
key: banner
title: Six in a row
week: Six in a Row: Two Sprites Write Six Digits
line: The best trick of the old masters
covers: copies of sprites, changing a sprite while the beam draws it, the delay registers, zero page pointers, and why this part is written in assembly
goals:
- explain how two sprites can show six digits
- say what nusiz0 can do besides the size
- read an address as two bytes
- use the banner like a tool
---
@shot ch22.png | Six digits, and the TIA has only two sprites. | 70

A score of 9,999 needs four digits. But there are only two sprites! This week you see one of the most clever tricks of the Atari. All great games of that time used it.

::: note
This is the hardest page of the whole course. You do not have to understand each cycle. Read it, admire it, and use it as a tool. From next week on you just write words.
:::

## Three copies

The TIA can draw a sprite three times in the same line. This is one of the numbers for `NUSIZ0`: 3 means _three copies, close together_. The copies are 16 pixels apart, so there is a gap of 8 pixels between them.

Now put the second sprite into the gaps:

```plain
sprite 0:  A   A   A
sprite 1:    B   B   B
line:      A B A B A B
```

Six places without a gap! But all A are the same, and all B are the same.

## Change it between two copies

You know the answer already: **change it while the beam draws.** After the beam has drawn the first A, store the next picture for the A, before the beam comes to the second one. The beam needs 16 pixels from A to A. That is 5 cycles, and one store takes 3. So the time is enough for exactly one store after the other, without a pause.

The TIA helps with a small waiting room. With `VDELP0` on, a new byte for sprite 0 waits until sprite 1 gets its next byte. So one store changes two things at the same moment.

All six bytes must be ready before it begins. The chip has only three registers. So the fourth byte waits in the RAM, and two bytes are already in the waiting rooms. It fits by a hair.

## Where is the letter?

For each of the six places, the program needs the **address** of a picture. An address has two bytes: the low one, and the high one. A box with an address in it is a [[pointer]]: it points at something.

`g_banner` has room for six pointers, so 12 bytes. The low byte comes first:

@list 0x0016_banner/main.c | static void WriteDigits(void) { | }

- The low byte is `g_digit << 3`. You know this from last week. It is only so simple because the font begins at an address that ends with `00`.
- `(unsigned)g_font >> 8` is the high byte of the address of the font. The word in brackets says: read this address as a number.

256 bytes with the same high byte are called a [[page]]. Reading over the end of a page costs one more cycle, and here nobody can pay for it. That is why the font has its place at the beginning of a page.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 22 -Run
```

## Break it on purpose

In `main.c`, remove the line `TIA.colup1 = COLOR_DIGITS;`.

### What happened

Only 0, 2 and 4 are left. The other three are there, too, but they are black on black. Now you can **see** which sprite draws which place.

## Hack it

The loop in `WriteDigits` ends when `g_digit` is 6. Let it end at 4:

@hack main.c: for (g_digit = 0 | C9 06 | C9 04

Only the digits 0 to 3 are written. The last two pointers are never filled, so they are still 0. They point at the address 0. There is no picture, but the registers of the TIA. So you see garbage at these two places. A pointer that nobody has filled is a famous mistake in C, too.

## What you learned

- One sprite can have three copies in a line.
- Two sprites with three copies make six places.
- The picture of a sprite can change between two copies.
- A pointer is an address in two bytes, with the low one first.
- `BannerPlace`, `BannerDraw` and `BannerDrawTall` are your new tools.

## Your turn

### Low and high

The font is at the address `$F000`. What are the two bytes for the digit 3?

### Backwards

Write the digits as 543210.

### Why not eight?

Could two sprites show eight letters in the same way? Give a reason.

## Review

1. What does the value 3 in `NUSIZ0` do?
2. What is a pointer?
3. How many bytes does the banner need for its six pointers?
4. Why is this part written in assembly?

## Answers

**1.** 3 times 8 is 24, which is `18`. So the low byte is `18`, and the high byte is `F0`.

**2.** The number of the picture is 5 minus the number of the place:

@solution 0x0016_banner/backwards

**3.** Not with this trick. The TIA makes at most three copies of each sprite, and there is no time left for more bytes. Some games show 12 letters, but they draw only half of them in each frame, and the text flickers.

**Review**

1. The TIA draws the sprite three times, close together.
2. A box with an address in it.
3. 12.
4. Each store must happen at one exact cycle. In C, you cannot decide that.

---
key: score
title: Points
week: Points: Counting in Decimal
line: Two digits in one byte
covers: decimal mode, a score with four digits, carrying to the next two digits, and counting one press of the button only once
goals:
- say why a normal number is bad for a score
- read a decimal byte such as 0x25
- add points with a carry
- notice the moment in which a button goes down
---
@shots ch25 | No press yet. | One press, 25 points. | Five presses, 125 points. | Twelve presses. 300 is a decimal number, right from the memory.

You have 125 points. How do you get the digits 1, 2 and 5 out of the number 125? You divide by 10, again and again. But one division takes 578 cycles, as you know from {ch:compiler}. There is a much better way.

## A hex number that looks decimal

Look at the byte `0x25`. As a number it is 37. But its two **halves** are 2 and 5. So we just agree: this means twenty-five. Each half of the byte is one decimal digit. This is called [[BCD]], _binary coded decimal_.

`TextDigits(0x25)` writes both digits with one shift and one mask. No division!

There is one problem. `0x25 + 0x08` is `0x2D`, and there is no digit D. It should be `0x33`. The 6507 knows about this. It has a **decimal mode**: after the step `sed`, it adds the halves as digits. `0x25 + 0x08` is then `0x33`. The step `cld` switches it off again.

C does not know decimal mode, so `decimal.s` has a tiny function for it. It is only six steps long.

## Four digits

One byte has two digits, so it ends at 99. For four digits we take two bytes. `g_score[0]` has the last two digits, and `g_score[1]` has the first two.

When the last two digits go over 99, they wrap around to 0. How do we notice it? With a trick:

@list 0x0019_score/score.c | void __fastcall__ ScoreAdd(unsigned char points) { | }

If the new number is **smaller** than the old one, it has wrapped around. 80 + 25 is 5, and 5 is less than 80. Then one hundred more goes to the other byte.

And at 9,999? `AddHundred` keeps the number at 99 99. A score that jumps from 9,999 to 0 is a sad thing.

## Once for each press

Your finger is on the button for maybe 10 frames. Without care you would get the points 10 times. So the program remembers how the button was in the frame **before**:

@list 0x0019_score/main.c | static void CheckButton(void) { | }

Points come only if the button is down now **and** was up before. This moment is called an [[edge]].

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 25 -Run
```

## Look inside

Start it with `-Step`. Type `run`, press the button four times, and press the key below Esc to get back into the debugger. `g_score` shows `00`, and the box behind it shows `01`: 100 points. You can read decimal bytes directly. In the debugger that is a great help.

## Break it on purpose

In `CheckButton`, remove the line `g_button = button;`.

### What happened

`g_button` stays 0 forever. The program believes that the button was always pressed before. So there is never an edge, and there are never any points.

## Hack it

You want 99 points for one press? In a decimal byte that is simply `99`:

@hack main.c: ScoreAdd(PRESS_POINTS); | A9 25 | A9 99

And with `A9 0A`? That is not a decimal byte at all. Try it, and you see what decimal mode does with nonsense.

## What you learned

- In BCD each half of a byte is one digit.
- Decimal mode adds such bytes in the right way.
- If a sum is smaller than before, it has wrapped around.
- An edge is the moment in which something changes.

## Your turn

### Add in decimal

What are these sums in decimal mode, and which ones go over the edge? `0x19 + 0x01`, `0x99 + 0x01`, `0x45 + 0x55`

### No edge

Let the points come as long as the button is held. How long does it take to 9,999?

### How many bytes?

How many bytes do you need for a score up to 999,999?

## Review

1. Which number does the BCD byte `0x47` stand for?
2. Why do we not divide by 10?
3. How does `ScoreAdd` notice that it needs one hundred more?
4. What is an edge?

## Answers

**1.** `0x20`, `0x00` and `0x00`. The last two go over the edge.

**2.** 25 points in each frame are 1,500 in a second. So it takes nearly seven seconds.

@solution 0x0019_score/hold

**3.** Three.

**Review**

1. 47.
2. It takes much too long.
3. The new number is smaller than the old one.
4. The moment in which something changes, such as a button that goes down.

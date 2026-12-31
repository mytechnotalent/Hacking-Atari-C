---
key: rainbow
title: A rainbow
week: A Rainbow: One Color for Every Line
line: A trick that nobody had planned
covers: changing a color while the beam draws, drawing with a loop of lines, and movement with a frame counter
goals:
- give every line of the screen a color of its own
- let a picture move with the time
- say how many cycles one line of C may take
---
@shots ch16 | The rainbow after one second. | One second later, every color has moved up by one line in each frame. | It never stops, and it never looks the same.

The TIA knows only **one** color for the background. But look at the picture! This week you learn the most famous trick of the Atari.

## Change it on the way

The TIA has no memory for a picture. It only knows the line that the beam draws right now. If you change the color between two lines, the lines above keep the old color, because they are already on the glass.

So you wait for a line, change the color, wait for the next line, and change it again. The people who built the Atari did not plan 100 colors on one screen. The programmers found it.

## The program

@all

`frame.c` and `frame.h` are the same as last week.

## How it works

`DrawRainbow` runs its loop 180 times. In each round it sleeps until a new line begins. Then it puts a new color into the TIA. After the last line it switches back to black.

The color is `g_line + g_time`. `g_line` gives each line another number. And because `g_time` grows by 1 in each frame, all colors walk upwards. You have made your first **moving** picture, with one plus sign.

A line has 76 cycles. One round of our loop takes 35, so there is room. If a round took more than 76 cycles, every color would cover two lines, and the picture would be too long.

## Run it

```term
> .\book\build_chapter.ps1 16 -Run
```

## Look inside

Start it with `-Step`, and type `scanLine #100`. This runs on for 100 lines. Now type `scanLine #1` a few times. In the small picture at the top left, you see how the rainbow grows line by line.

## Break it on purpose

Take away the first `TIA.wsync = 0;`, the one inside of the loop.

### What happened

Now the loop does not wait for the beam. It runs as fast as it can, and several colors land in the **same** line. You see a pattern of short pieces, and the rainbow is squeezed into the upper part. The frame still has 262 lines, because the timer takes care of it.

## Hack it

The loop ends when `g_line` is 180, which is `B4`. Let it end after 60 lines:

@hack main.c: for (g_line = 0 | C9 B4 | C9 3C

## What you learned

- The TIA knows only the line that is drawn right now.
- Change a color between two lines, and you see both colors.
- A number that grows in each frame makes a picture move.
- All work for one line must fit into 76 cycles.

## Your turn

### The other way

Let the colors walk **down**. You only have to change one sign.

### Broad bars

Make bars that do not move, with 16 lines each. Tip: the mask `0xF0` makes 16 numbers in a row equal.

### In your head

The colors walk one line in each frame. How long does it take until the same picture comes again? The TIA does not look at bit 0 of a color.

## Review

1. How can one screen have more than one color for the background?
2. What happens if one round of the loop takes 80 cycles?
3. Which variable makes the rainbow move?

## Answers

**1.** A minus in place of the plus:

@solution 0x0010_rainbow/down

**2.** Without the time, nothing moves. The mask throws the lower four bits away:

@solution 0x0010_rainbow/bars

**3.** 256 frames, because `g_time` is a byte. That is a bit more than four seconds.

**Review**

1. The program changes it while the beam is drawing.
2. It is ready too late, so it misses the next line. Each color covers two lines.
3. `g_time`.

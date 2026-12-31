---
key: ground
title: The Sky and the Ground
week: Star Catch 2: The Sky, the Ground and the Catcher
line: Eight lanes, one loop, and a clock that never waits
covers: the kernel of a game in assembly, lanes, counting cycles, pictures with several poses, and the frame loop of a game
goals:
- explain what a kernel is
- divide a screen into lanes
- count the cycles of one scanline
- say what happens in which part of a frame
---
@shots ch29 | The title. Press the button. | Your catcher stands on the ground and looks at the sky.

This week the stage is built: a night sky, the ground, and the catcher on it.

## The kernel

The code that draws the picture, line by line, has a name: the [[kernel]]. While the beam crosses the screen, the kernel must hand the TIA new numbers, always in time. One line has 76 cycles. Whoever is late gets a broken picture.

C is too slow for this kernel. So it is written in assembly, in the file `kernel.s`. The rest of the game is C. This is how it is done to this day: a few lines that must be very fast, and all the rest in a comfortable language.

Do not worry. You will not have to write assembly by yourself. But you can read it, because each line only does one small thing.

## Eight lanes

The screen is cut into eight lanes. They all have the same height, 22 scanlines. Lane 0 is at the top, and lane 7 is the ground.

```plain
the score        16 lines and a small gap
lane 0           22 lines   sky
lane 1           22 lines   sky
...
lane 6           22 lines   sky
lane 7           22 lines   ground
```

So the kernel needs a program for only one lane, and it runs eight times. In each lane it does this:

1. Is the catcher in this lane? Then take its picture. If not, take the empty picture.
2. Is it the ground? Then take green. If not, take the color of the sky.
3. Draw eight rows, two scanlines each.
4. Make everything black.

The empty picture is a little trick. The kernel **always** draws a catcher in each lane. Mostly it has no pixels. So each lane takes the same time.

## The program

@all

## How it works

**Counting cycles.** Numbers like `; 14, must be before 24` are the most important comments in this file. They say: at this place, 14 cycles of the line have passed. The visible part begins after about 23 cycles. The picture of the catcher must be there before it.

**One frame of the game.** Look at `RunFrame`. This function is the heart of the game, and it hardly changes any more:

| Part of the frame | What happens |
| The dark lines at the top | `Prepare`: sound, and the text for the score |
| The picture | `KernelDraw`: nothing else has time |
| The dark lines at the bottom | `UpdateGame`: the rules of the game |

**Pictures with poses.** In `g_art` the catcher has two pictures, one behind the other: the feet together, and the feet apart. The first has the number 8, the next one 16. Next to them you already see the star and the rock. They come next week.

## Run it

```term
> .\book\build_chapter.ps1 29 -Run
```

Press the space bar, and you stand in your game. Not much is going on? Right. But the score is there, your three lives are there, and F2 starts again.

## Break it on purpose

In `kernel.s`, write 9 in place of 8 in the line of `LANE_COUNT`.

### What happened

```plain
FAILED holding button, 119 of 120 frames are wrong, such as 284.00 lines.
```

The kernel draws one lane more, so the picture has 22 lines too many: 262 + 22 = 284. An old television would roll. On the Atari the height of the picture is not a setting. It is simply how long your program takes.

## Hack it

The catcher starts in lane 7. Move it into the top lane:

@hack catcher.c: g_catcher_lane = LANE_GROUND; | A9 07 | A9 00

Now it floats high up in the sky.

## What you learned

- A kernel draws the picture while the beam is moving.
- A lane is drawn by one piece of code that runs eight times.
- An empty picture is better than an `if`, because the time stays the same.
- The rules of the game run in the dark parts of the frame.

## Your turn

### Count the lines

How many scanlines do all eight lanes have together? How many are left for the rest, if the picture has 192?

### A hat

Give the catcher a hat. Its picture begins at the bottom, so the hat is at the end of each row of numbers. Remember: there are two poses.

### Which lane?

How would you write in C that the catcher stands in the lane in the middle of the sky?

## Review

1. What is a kernel?
2. How many cycles does one scanline have?
3. Why does each lane draw a catcher, even if nobody is there?
4. In which part of the frame do the rules of the game run?

## Answers

**1.** 8 times 22 is 176. So 16 lines are left for the score and the gaps.

**2.** The last two numbers of each pose are the head. Make them wider:

@solution 0x001d_ground/hat

**3.** `g_catcher_lane = 3;`. Lanes 0 to 6 are the sky, and 3 is in the middle.

**Review**

1. The code that draws the picture, line by line.
2. 76.
3. So that each lane takes the same time. The picture is empty there.
4. In the dark lines at the bottom, after the picture.

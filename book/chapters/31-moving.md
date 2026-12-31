---
key: moving
title: The Sky Moves
week: Star Catch 4: Seven Speeds
line: How to go slower than one step in a frame
covers: slow movement with parts of a pixel, noticing when a byte is full, moving left with 255, and going around the edge of the screen
goals:
- move something slower than one pixel in a frame
- notice when a byte goes over 255
- move left and right with the same code
- bring things back on the other side
---
@shots ch31 | Everything flies: some to the left, some to the right. | Half a second later. Compare the lanes. | Another half second. What leaves on one side comes back on the other.

The sky is full, but it stands still. This week it begins to fly, and each lane has its own speed.

## Half a pixel

One pixel in each frame is 60 pixels in a second. That is fast: across the whole screen in less than three seconds. We want it slower, but there is no half pixel. What now?

We save. Each lane has a money box, `g_lane_parts`. In every frame we put something in. A whole pixel costs 256. When the box is full, we pay one pixel, and what is left stays in the box.

A lane with the speed 135 pays about every second frame. A lane with the speed 45 pays only in every sixth. So a table of numbers from 1 to 255 gives us 255 different speeds.

## When is the box full?

A byte can hold 255 at most. 200 + 100 is not 300 but 44, as you know from {ch:math}. And that is exactly the sign we need: **if the new number is smaller than the old one, the box was full.**

```plain
before = g_lane_parts[lane];
g_lane_parts[lane] += g_speeds[lane];
if (g_lane_parts[lane] < before)
    MoveLane(lane);
```

What was annoying in chapter {n:math} is useful now.

## The program

@all

## How it works

**Left and right with one plus.** `g_steps` holds 1 or 255. You know why: for a byte, + 255 is the same as - 1.

**Around the edge.** The screen has the columns 0 to 159. A star that flies to the right comes to 160, and `MoveLane` puts it to 0. A star that flies to the left goes from 0 to 255. That is more than 160, so it goes to 159.

**The order of the rules.** `UpdateGame` now decides: is the reset switch pressed? Then start again. If not, `Run`. This function will grow in the next weeks.

## Run it

```term
> .\book\build_chapter.ps1 31 -Run
```

Watch one single star, and follow it once across the screen. Then compare it with the fastest lane.

## Break it on purpose

In `MoveLane`, remove the second question, the two lines with `if (x > SCREEN_WIDTH)`.

### What happened

At first, nothing at all. But after a while a star that flies to the left reaches the edge. Its column becomes 255, and the kernel waits for a place that does not exist. It takes too long and loses a line:

```plain
FAILED holding button, 2 of 120 frames are wrong, such as 263.00 lines.
```

The picture jumps, only now and then. Mistakes like this are the worst, because you can test for ten seconds and see nothing. So always test the **edges**.

## Hack it

The top lane has the speed 135, which is `87`. Give it the highest speed:

@hack g_speeds+0 | 87 | FF

## What you learned

- Slow movement: save parts of a pixel until there is a whole one.
- If a sum is smaller than before, the byte was full.
- + 255 is a step to the left.
- At the edge, things come back on the other side.

## Your turn

### How fast?

A lane has the speed 64. After how many frames does it move one pixel?

### Wind from the left

Let all lanes fly to the right. Change only one table.

### How long does it take?

How many seconds does the lane with the speed 45 need for the whole screen? You may use a calculator.

## Review

1. How do you notice that a byte went over 255?
2. What does + 255 do?
3. Where does a star go that leaves the screen on the right?
4. What does a lane with the speed 0 do?

## Answers

**1.** 256 divided by 64 is 4: in every fourth frame.

**2.** Every step is 1:

@solution 0x001f_moving/wind

**3.** One pixel takes 256 / 45, which is about 5.7 frames. 160 pixels take 910 frames. Divided by 60, that is about 15 seconds.

**Review**

1. The sum is smaller than the number before.
2. It takes 1 away.
3. To column 0, on the left.
4. It stands still. Its box never gets full.

---
key: joystick
title: Joystick and walking
week: Joystick and Walking: The Keeper Learns to Move
line: Your hands on the machine
covers: reading the joystick and the reset switch, moving a sprite, turning it around with one bit, and stopping at the edges
goals:
- read the four directions of the joystick
- move the keeper by one pixel in each frame
- make the keeper look to the left
- keep the keeper on the screen
---
@shots ch56 | The keeper at the start. | The joystick was pushed to the right. | Then up. The keeper is on the way.

## A cartoon

A film is a row of pictures that do not move. If each one is a bit different, your eye sees movement. A game does the same. 60 times in a second it asks the joystick, changes a number, and draws everything again.

One pixel in each frame is 60 pixels in a second. The keeper needs less than three seconds from one side of the screen to the other.

## Ask the joystick

You have done this in three games. Here the keeper goes in all four directions, and looks to the left or to the right.

@list 0x0038_joystick/keeper.c | static void WalkSideways(void) { | }

Go through the first part slowly:

1. Is bit 6 zero? Then the stick is pushed to the left.
2. `TIA.refp0` turns the picture of the sprite around. The TIA does it by itself. You need no second picture.
3. The game remembers the direction for later: the item in the hand must know it.
4. If the keeper is not at the edge, the column becomes 1 smaller.

`else if` means: only if it was not left, ask for right. Up and down work in the same way, but without turning around:

@list 0x0038_joystick/keeper.c | static void WalkUpDown(void) { | }

Both functions run in every frame. So you can walk to the left **and** up at the same time, and the keeper moves diagonally.

## The edges

| Edge | Number | Why |
| Left | 0 | The first pixel |
| Right | 152 | The screen has 160 pixels, and the keeper is 8 wide |
| Top | 1 | The kernel cannot start a sprite on row 0 |
| Bottom | 88 | There are 96 rows, and the keeper is 8 high |

`g_keeper_x` is the **left edge** of the keeper, not the middle. You will need this again and again.

## The plan of the main loop

@list 0x0038_joystick/main.c | static void UpdateGame(void) { | }

@list 0x0038_joystick/main.c | void main(void) { | }

The game thinks at two places: a little in the vertical blank, and the walking in the overscan. This plan stays until the end. We only add new lines.

The reset switch is a bit in `RIOT.swchb`. In Stella it is the key F2. It simply starts the game again.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 56 -Run
```

Walk with the arrow keys. The keeper walks through the rocks like a ghost. We will repair that next week.

## Break it on purpose

Remove the `!` in the first question: `if (RIOT.swcha & JOY_LEFT)`. What will the keeper do when nobody touches the joystick?

### What happened

The keeper walks to the left without any help, and stops only when you **push** to the left. A 1 means _not pushed_. Without the `!` everything is upside down.

Now put it back, and remove the line that asks for the left edge:

```plain
if (g_keeper_x != LEFT_EDGE)
```

Walk to the left. At column 0 the next step makes 255. The kernel tries to place the sprite there, and the keeper appears far away at another place. It is the old friend from {ch:bytes}: wrapping around.

## Hack it

The sprite turns around with `08`. Take it away:

@hack keeper.c: TIA.refp0 = FACE_LEFT; | A9 08 | A9 00

Now the keeper walks **backwards** to the left, like a moonwalk. The walking is not changed at all. Only the picture does not turn.

## What you learned

- In each frame the game reads the joystick, changes numbers and draws again.
- A joystick bit is 0 while the direction is pushed.
- `TIA.refp0` turns the sprite around.
- The column is the left edge of the sprite, so the last one is 152.

## Your turn

### How long?

How many seconds does the keeper need from the top to the bottom? One second has 60 frames.

### Half speed

How could you make the keeper walk at half speed? Describe it in words. Tip: a counter and `& 1`.

### Run!

While the button is pressed, the keeper should walk twice as fast. The button is `TIA.inpt4`, and bit 7 is 0 while it is pressed.

### Around the world

If the keeper leaves the screen at the left, the keeper should come back at the right, and the other way round.

## Review

1. Which bit of `RIOT.swcha` is left?
2. Why is the last column 152 and not 159?
3. How does the keeper turn around without a second picture?
4. In which part of the frame does the keeper walk?
5. What would happen if `WalkSideways` ran twice in each frame?

## Answers

**1.** From row 1 to row 88 are 87 steps, so about one and a half seconds.

**2.** Count the frames in a variable, and walk only if `g_time & 1` is not 0. That is every second frame.

**3.** The simplest way is to do everything twice:

@solution 0x0038_joystick/run

**4.** Instead of stopping, the column gets the number of the other edge:

@solution 0x0038_joystick/around

**Review**

1. Bit 6, the mask `0x40`.
2. The column is the left edge, and the keeper is 8 pixels wide.
3. The TIA mirrors the sprite when bit 3 of `REFP0` is set.
4. In the overscan.
5. The keeper would walk twice as fast to the sides.

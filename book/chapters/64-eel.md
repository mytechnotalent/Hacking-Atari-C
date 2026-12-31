---
key: eel
title: The eel
week: The Eel: An Enemy That Looks at You
line: It sees you. It comes closer.
covers: an enemy that follows the keeper, different speeds, noticing the keeper, animation with two pictures, and starting fresh
goals:
- make an enemy follow the player
- let it move at half speed or full speed
- switch between two pictures
- change the behavior with what the player carries
---
@shots ch64 | The Grotto. The eel comes straight at you. | With the foghorn in the hand, it is careful and keeps away. | It got you. You are back at the start.

## Follow me

The crab does not know that you exist. The eel does. Following somebody is surprisingly easy:

@list 0x0040_eel/eel.c | static void SwimSideways(unsigned char x) { | }

@list 0x0040_eel/eel.c | static void SwimUpDown(unsigned char y) { | }

If the goal is at the right, go one step to the right. If it is below, go one step down. Do this in each frame, and you follow anything.

The functions do not know anything about the keeper. They get a **goal** as a parameter. That is clever, because next week the eel swims away from the keeper with the same function.

@list 0x0040_eel/eel.c | static void Chase(void) { | }

The eel is 16 pixels wide, so it must stop earlier than the keeper at the right side.

The eel does not ask for walls. It swims through rocks! It is an eel, and this is its home. This is good for the story, and it saves many cycles.

## Two speeds

An enemy that is as fast as you are, and never stops, is no fun. So the eel normally swims only in every second frame:

@list 0x0040_eel/eel.c | static void Swim(void) { | }

`g_time & 1` is 1 in every second frame. The other part says: if you do **not** carry the foghorn, and you are near, it swims in every frame.

So the player learns something without a word of text: with the horn in the hand, the eel is more careful. This is the way to beat it.

## Two pictures

@list 0x0040_eel/eel.c | void EelShow(void) { | }

The eel has two pictures, one after the other in the table. `g_time & ART_SWITCH` is bit 3 of the time: it is 0 for 8 frames and 8 for the next 8 frames. The pictures are 8 bytes long. So the number is **exactly** the distance to the second picture. No `if` is needed.

@dots 00 06 0B 0F 4C EC B8 10

@dots 06 0B 0F 0C 9C F8 60 00

## Going home

@list 0x0040_eel/eel.c | void EelUpdate(void) { | }

While you are in another room, the eel is always put back to its home. So when you come in, it is at its place, far away from the door. This is rule 1 of a fair map: nobody is hit at once.

And if it catches you, it is healthy again:

@list 0x0040_eel/eel.c | void EelCatchKeeper(void) { | }

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 64 -Run
```

The Grotto is far away: Boathouse, Pier, Sluice, Cave, Grotto. This week you cannot win against the eel, and the way to the Wreck stays closed. Run around it, with the horn and without it. Feel the difference.

## Break it on purpose

Write 1 instead of `(g_time & 1)` in `Swim`. Now try to escape.

### What happened

The eel is always as fast as you. You can run, but it never falls back, and one mistake is the end. It is not more exciting. It is only annoying.

Games are full of such numbers: speeds, distances, times. You cannot work them out. You must **play**, change them, and play again. This is called [[balancing]], and in a real studio it takes months.

## Hack it

`g_time & 1` lets the eel swim in every second frame. Make it `& 0`, which is never true:

@hack eel.c: if ((g_time & 1) | 29 01 | 29 00

Now the eel sleeps until you come near without the horn. And with the horn in your hand it does not move at all.

## What you learned

- To follow something, go one step towards it in each frame.
- A function that gets its goal as a parameter can be used for more.
- A bit of the time makes something happen in every second frame.
- With two pictures and one bit you get an animation.
- Good numbers are found by playing.

## Your turn

### The first step

The eel is at column 72 and row 64, the keeper at column 30 and row 50. Where is the eel after 10 frames, if the keeper stands still **with** the foghorn?

### How near?

`NEAR_X` is 48. The eel is at 72. From which column to which column does it notice the keeper?

### Think about it

The eel follows column and row at the same time. What does its way look like if the keeper is far to the left, but only a little higher?

### A shy eel

While you carry the foghorn, the eel should be afraid. It swims to its home column and up to row 24, and waits there.

## Review

1. How does something follow the player?
2. What does `g_time & 1` do?
3. How does the eel move its body?
4. Why does the eel go home when you leave the room?
5. How do you find good numbers for a game?

## Answers

**1.** It moves in every second frame, so 5 times: column 67, row 59.

**2.** `gap` is `x + 48 - 72` and may be 0 to 96. So `x` goes from 24 to 120.

**3.** First it swims diagonally, until it is on the same row. Then it goes straight.

**4.** Both functions for swimming get another goal:

@solution 0x0040_eel/shy

**Review**

1. In each frame it goes one step in the direction of the player.
2. It is 1 in every second frame. So the eel is half as fast.
3. Bit 3 of the time switches between two pictures.
4. So that the player is never caught directly at the door.
5. By playing and changing them, many times.

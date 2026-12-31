---
key: effects
title: Sounds
week: Sounds: Beeps, Buzzes and Explosions
line: A sound is four numbers
covers: the sound registers of the TIA, sounds as tables, a slide, fading out, and the short form of if
goals:
- name the three registers of a voice
- describe a sound with four numbers
- explain how a tone can rise
- make a sound of your own
---
@shots ch26 | Joystick up: the sound of a star. | Down: the last star of a level. | Left: a crash. | Right: a new life.

Play a game without sound, and it feels dead. This week your Atari learns to beep, to buzz and to explode.

## Two voices

The TIA has two voices. Each one has three places:

| Place | What it does | Numbers |
| `audc0` | The type: a clean tone, a buzz, or noise | 0 to 15 |
| `audf0` | The pitch. A **bigger** number sounds **lower** | 0 to 31 |
| `audv0` | The volume | 0 to 15 |

The second voice has a 1 at the end of its names. We use voice 0 for sounds, and next week voice 1 for music.

You write a number once, and the tone goes on. It does not stop by itself. So the program must watch the time, frame by frame.

## Four numbers

Each sound has a number, and four tables say how it goes:

- the type
- the first pitch
- the **slide**: this number is added to the pitch in every frame, so a tone falls or rises
- the length in frames

For a new sound you do not write new code. You add one number to each table. This is a big idea: **the program stays, the data changes.**

A slide of 255? The pitch is a byte, so + 255 is the same as - 1. The number gets smaller, and the tone rises.

## The program

@all

The letters `? :` in `SoundUpdate` are a short form of `if`. `question ? a : b` is `a` if the answer is yes, and `b` if it is no.

## How it works

`SoundPlay` only fills some boxes, and it is ready at once. The work is done a little at a time, in each frame. That is `SoundUpdate`.

The volume is the time that is left, but at most 15. So in the last 15 frames each sound gets quieter: 15, 14, 13. It fades out like a bell. One line, and it sounds much better.

## Run it

```term
> .\book\build_chapter.ps1 26 -Run
```

Push the joystick in all four directions. Up is a star. Down is the last star of a level. Left is a crash. Right is a new life. You will hear all of them again in {ch:star-catch}.

## Break it on purpose

In `SoundUpdate`, remove the two lines with `if (!g_left)` and `return;`.

### What happened

After the last frame, `g_left` goes from 0 to 255. The sound begins again with full volume, and it never ends. Take the headphones off first!

## Hack it

A crash is noise: type 8. Make it a clean tone. The tables are in the ROM, and the crash has the number 3:

@hack g_types+3 | 08 | 04

Now the crash is a falling whistle, as in an old cartoon.

## What you learned

- A voice has a type, a pitch and a volume.
- A sound is four numbers in four tables.
- A slide makes a tone rise or fall.
- The time that is left can be the volume, so the sound fades out.

## Your turn

### Up or down?

A sound has the pitch 10 and the slide 2. Does it rise or fall?

### Your own crash

Make the crash longer and deeper. Tip: change only the tables.

### A siren

How could a tone go up and down again and again? Describe it, without writing the program.

## Review

1. Which number of the pitch sounds higher, 5 or 20?
2. What does a slide of 255 do?
3. Why must the program stop a tone?
4. How long is a sound with the length 30?

## Answers

**1.** The number gets bigger, so the tone falls.

**2.** The length is the last table. The slide is 0 here, so the noise stays deep:

@solution 0x001a_effects/crash

**3.** For example: when the pitch comes to 10, set the slide to 1. When it comes to 25, set it to 255. You need two questions for this in `SoundUpdate`.

**Review**

1. 5.
2. It makes the pitch smaller by 1 in each frame, so the tone rises.
3. The TIA goes on with it forever.
4. Half a second.

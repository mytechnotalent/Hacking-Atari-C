---
key: sound
title: Sound
week: Sound: Three Numbers Make a Noise
line: A beep is also just a number
covers: the sound registers of the TIA, sound effects from tables, fading out, and a small player for a song
goals:
- name the three things that make a tone
- play a sound effect from a table
- let a sound fade out
- explain how the song player works
---
@shots ch61 | Before: the crank lies there. | Picked up, with a rising sound. | The foghorn in the Cave. You cannot see a sound, so listen.

## Two voices

You know the two voices of the TIA from {ch:effects}. Here is the list once more. Each voice has three places:

| Place | What it does | Numbers |
| `audc0` | The type: a clean tone, a buzz, or noise | 0 to 15 |
| `audf0` | The pitch. A **bigger** number sounds **lower** | 0 to 31 |
| `audv0` | The volume | 0 to 15 |

The second voice has the names `audc1`, `audf1` and `audv1`. In our game voice 0 plays the effects, and voice 1 plays the song at the end.

You write a number once, and the tone goes on. It does not stop by itself. So the program must watch the time, frame by frame.

## A sound as four numbers

@list 0x003d_sound/sound.c | /** Type of each sound | {16, 12

Each sound has an index, and four tables say how it goes:

- the type
- the first pitch
- the **slide**: this number is added to the pitch in every frame. So a tone falls, or it rises
- the length in frames

For a new sound you do not write a program. You add one number to each table. This is a big idea: **the program stays, the data changes.** The whole room system works like this, too.

@list 0x003d_sound/sound.c | void __fastcall__ SoundPlay(unsigned char sound) { | }

`SoundPlay(SOUND_PICK_UP)` only fills some boxes and returns at once. The work is done a little at a time, in each frame:

@list 0x003d_sound/sound.c | void SoundUpdate(void) { | }

The volume is the time that is left, but at most 15. So in the last 15 frames each sound gets quieter: 15, 14, 13... It fades out like a bell. One line, and it sounds much better.

Look at the slide of 255. The pitch is a byte, so + 255 is the same as - 1. The number gets smaller, and the tone rises.

## The song

@list 0x003d_sound/sound.c | static void UpdateSong(void) { | }

A song is two tables: the pitch of each note and its length. `g_beats` counts in [[beats]] of 8 frames. The player waits until the note is over, then it takes the next one from the table. When `g_note` is `SONG_NOTES`, the song is at its end.

One detail makes the difference between a computer and a musician: in the last frame of a note the volume goes to 0. Without this short gap, two equal notes would sound like one long one.

The song is not played this week. It waits for the end of the game.

::: deeper
Why does the song sound a little strange? The TIA can only divide its clock by whole numbers from 1 to 32. Many notes of a piano are not among them. Musicians for the Atari look for songs with notes that fit.
:::

## Where to call it

The other parts of the game now say when something happens:

@list 0x003d_sound/item.c | static void UseButton(void) { | }

And the main loop calls `SoundUpdate` in each frame. That is all.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 61 -Run
```

Turn on your speakers. Pick up an item, and drop it. The first tone rises, the second one falls. People feel this without thinking: up is good, down is away.

## Break it on purpose

In `SoundUpdate`, remove the line `--g_left;`. Pick up something.

### What happened

The sound never ends. The pitch goes on sliding and wraps around, so it sounds like a crazy siren. The volume stays high, because it depends on the time that is left.

In a game nearly everything that starts must also end. For every beginning ask yourself: which line ends it?

## Hack it

Sound 5 is *picked up*, and sound 6 is *dropped*. Their slides are `FF`, which means -1, and `01`. Swap them:

@hack g_slides+5 | FF 01 | 01 FF

Listen: picking up now sounds sad, and dropping sounds happy. Two bytes change a feeling.

## What you learned

- A tone has a type, a pitch and a volume.
- The TIA goes on playing until you write a volume of 0.
- Effects are numbers in tables, and one small program plays them all.
- The time that is left makes a nice fade out.
- A song is a table of notes and a table of lengths.

## Your turn

### Read the tables

How long is the sound of the gate (number 7) in frames? Is it rising or falling?

### How long is the song?

Add the numbers of `g_beats`. How many frames is that, and about how many seconds?

### Your own effect

Change the four numbers of `SOUND_DROP`, so that it sounds like something breaking. Type 8 is noise.

### Your own song

Write a song with 15 notes that you know, or make one up. `SoundInit` can start it at once, so that you hear it.

## Review

1. Which place sets the pitch of voice 1?
2. Does 5 or 25 sound higher?
3. What does a slide of 255 do?
4. Why is there a gap at the end of each note?
5. Why does `SoundPlay` return at once and not wait for the end?

## Answers

**1.** 28 frames, which is about half a second. The slide is 255, so the tone rises.

**2.** 2+1+1+3+1+2+1+1+4+1+1+2+1+1+8 is 30 beats. 30 times 8 is 240 frames, so 4 seconds.

**3.** For example type 8, first pitch 4, slide 1 and length 20. There is no wrong answer. Trust your ears.

**4.** This one is close to _Twinkle, Twinkle, Little Star_. The TIA does not have all the right notes, so it sounds a bit crooked:

@solution 0x003d_sound/song

**Review**

1. `TIA.audf1`
2. 5. Small numbers are high.
3. It makes the pitch number smaller by 1 in each frame, so the tone rises.
4. So that two equal notes do not become one.
5. The picture must go on. If it waited, there would be no new frames.

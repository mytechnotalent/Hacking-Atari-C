---
key: song
title: A song
week: A Song: Notes, Beats and Pauses
line: Two tables make music
covers: a song as two tables, beats, pauses, the end mark, two songs in one table, and playing music next to effects
goals:
- write a melody as numbers
- say what a beat is
- explain what the end mark is for
- play a song and an effect at the same time
---
@shot ch27.png | Press the button and listen. | 70

A title screen without music? Not in our games. This week you give the Atari a second voice, and it plays a song.

## A melody is a list

A note has a pitch and a length. So a song is two tables: `g_notes` has the pitch of each note, and `g_beats` has its length.

The length is counted in [[beats]]. One beat is 7 frames. A note with 2 beats takes 14 frames, about a quarter of a second. If you change `BEAT`, the whole song gets faster or slower, and you do not have to touch the tables.

Two numbers in the table are not notes:

| Name | Number | Meaning |
| `PAUSE` | 32 | No tone. The pitch ends at 31, so 32 is free |
| `SONG_END` | 255 | Here the song is over |

Such a number is called an [[end mark]]. The program does not have to know how long the song is. It just reads until it finds the mark.

## Two songs in one table

The title song begins at place 0, and the sad song begins at place 17. You start a song with the place of its first note: `SoundSong(SONG_OVER)`. It is the same idea as with the words in {ch:text}.

## The program

@all

## How it works

`g_note_left` counts the frames of the note. When it is 0, `NextNote` takes the next one.

Look at its first line: `TIA.audv1 = 0;`. For one frame the voice is silent. Without this short gap, two equal notes would sound like one long one. A person who plays the flute does the same with the tongue.

The multiplication in `g_beats[g_note] * BEAT` is slow. But it only happens once for each note, not in each frame. So we allow it.

And the effects? They use the **other** voice. Press the button: the sound of a star and the first note come at the same time, and they do not disturb each other.

## Run it

```term
> .\book\build_chapter.ps1 27 -Run
```

The first press plays the title song. The next one plays the sad song, and then they take turns.

## Break it on purpose

Remove the first `SONG_END` in the table, and the 0 at the same place in `g_beats`.

### What happened

The happy song goes right on into the sad one. There is nothing between them any more. And the other song begins one note too late, because everything behind the missing mark has moved by one place. An end mark is small, but a lot depends on it.

## Hack it

Play the song twice as fast. The beat is not a box in the RAM. It is part of the multiplication. So change the tables: the first four notes have the lengths 2, 2, 2 and 3:

@hack g_beats | 02 02 02 03 | 01 01 01 01

Only the beginning is fast. For the whole song you would have to change all of them.

## What you learned

- A song is a table of pitches and a table of lengths.
- A beat is the shortest time of the song.
- An end mark tells the program where to stop.
- A short gap separates two notes.
- One voice can play music while the other one makes effects.

## Your turn

### How long?

How many frames does the title song take, if you count all its beats? The lengths are 2, 2, 2, 3, 1, 2, 4, 2, 2, 2, 2, 3, 1, 2, 2 and 6.

### Slow motion

Play both songs at half the speed.

### Your own song

Write a melody with at most 16 notes. You find the pitches by trying. Small steps in the table sound best.

## Review

1. What are the two tables of a song?
2. Why is 32 a good number for a pause?
3. Why is there a gap of one frame between two notes?
4. Which voice plays the song?

## Answers

**1.** 38 beats of 7 frames are 266 frames. For each of the 16 notes one more frame is needed to go on, so it is 282, a bit less than five seconds.

**2.** Only one number changes:

@solution 0x001b_song/slow

**3.** Test it with your ears. The high notes of the TIA are a bit out of tune. This is normal, and it was so in 1977.

**Review**

1. The pitch and the length of each note.
2. The TIA only has the pitches 0 to 31.
3. Else two equal notes would sound like one.
4. Voice 1.

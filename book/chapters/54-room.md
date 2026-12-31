---
key: room
title: Drawing a room
week: Drawing a Room: The Playfield in Pure C
line: Walls made of 20 bits
covers: the playfield registers PF0, PF1 and PF2, the mirror, tables of walls made from a text file, and drawing a room in pure C
goals:
- say what the playfield is
- turn a drawing into the bytes of the playfield
- draw a room from tables
- change a room of the game
---
@shot ch54.png | The first room, *Rocks*, drawn in pure C. | 70

The fourth game is the biggest one: **Lampkeeper**, an adventure. The lamp of a lighthouse is dark. You are the keeper. You walk through eight rooms, find four things, open gates, pass a crab and drive away an eel. At the end the light burns again.

## The plan

| Week | What comes in |
| 54 | A room |
| 55 | The kernel: the keeper, a thing and two shots |
| 56 | Walking |
| 57 | Walls that hold |
| 58 | Eight rooms |
| 59 | Four things to carry |
| 60 | Many things with one sprite |
| 61 | Sound and a song |
| 62 | Gates |
| 63 | The crab |
| 64 | The eel |
| 65 | Shots |
| 66 | The lamp: you can win |
| 67 | The finished game, seen from above |
| 68 | Your own game |

You have made three games, so you know a lot of this. In an adventure it all comes together, and most of the work is not in the kernel but in the **rules**.

## No picture memory

On your computer there is memory for each pixel. The Atari has nothing like that. A picture of 160 times 192 pixels does not fit into 128 bytes.

The TIA knows only **one line**. It has a few places for the things in this line. While the beam draws, your program changes them for the next line. The picture exists only on the glass of the TV.

## The playfield

You know the [[playfield]] from {ch:blocks} and from the maze. It has 20 bits for the left half of a line. Each bit is a block 4 pixels wide. 20 blocks of 4 pixels are 80 pixels, which is half a screen.

The right half has no bits of its own. The TIA draws the left half again, either the same or as a mirror image. We take the mirror. That is why all rooms of the game look the same on both sides.

@shot playfield.svg | Three registers, and three different directions. | 90

The 20 bits are in three places, and their order is, let us say, historic:

| Register | Bits | Direction |
| `TIA.pf0` | only 4, bit 4 to bit 7 | backwards |
| `TIA.pf1` | 8 | normal: bit 7 is at the left |
| `TIA.pf2` | 8 | backwards: bit 0 is at the left |

Nobody planned this for you. It saved a few wires in the chip.

## Rooms in a text file

You do not have to work out these bytes. You draw a room with letters, and a small Python program turns it into tables. This is the first room in `rooms.txt`:

```plain
room Rocks
ground 0xA0
walls 0x06
up Tower
left Boathouse
right Pier
################....
##............##....
##..................
##....####..........
##....####..........
................####
................####
##..................
##....####..........
##....##............
##..................
####################
```

12 rows of 20 blocks, only the left half. Each row is a [[band]] of 16 lines on the screen, and 12 times 16 is 192. The program `pack_rooms.py` writes `room_data.c`, with one table for each register:

@list 0x0036_room/room_data.h | /** Walls in columns 0 to 3 of each band. */ | extern const unsigned char g_room_firsts[];

All eight rooms lie in the tables one after the other, 12 bytes each. `g_room_firsts` says where each room begins.

## Enter a room

@list 0x0036_room/room.c | void __fastcall__ RoomEnter(unsigned char room) { | }

The function remembers the number of the room, looks up where its walls begin, and gives the TIA both colors. The last line is for later: some rooms have a door only on one side, and an extra wall closes the other.

The sign `? :` is a short `if`. `question ? a : b` is `a` if the answer is yes, and `b` if it is no.

## Draw it

@list 0x0036_room/picture.c | static void DrawBand(void) { | }

First the program waits for a new line. Then it puts the three bytes of this band into the TIA. After that it only waits for the other 15 lines. The playfield stays as it is until somebody changes it.

@list 0x0036_room/picture.c | void PictureDraw(void) { | }

This goes through all 12 bands. At the end the screen becomes dark again.

## A race with the beam

Look at the steps of `DrawBand` in the debugger. After `wsync` the beam is at the left end of the line. In the first 22 cycles it is still in the dark part. Then the blocks come, one after the other. Each register must be ready before the beam is there:

| Register | Our C is ready at cycle | The beam comes at cycle |
| `pf0` | 14 | 22 |
| `pf1` | 25 | 28 |
| `pf2` | 36 | 38 |

We win, but look how close it is: two cycles at the end! That is less than one step of the chip.

And now think of the rest. There is no sprite yet, no item, and no shot. They must change in the same line, too. For all of this C is too slow. That is why the next chapter exists.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 54 -Run
```

## Break it on purpose

Write 13 for `BANDS`. What will you see, and what will the frame check say?

### What happened

The check finds 278 lines: one band too many is 16 lines too many. And what does the 13th band show? It reads the tables behind the end of the room. There the next room begins, the Pier. Its first row appears below the Rocks.

It is the mistake from {ch:tables}: the index ran past the end, and there was somebody else.

## Hack it

The TIA mirrors the left half because bit 0 of `ctrlpf` is 1. `31` has this bit, and `30` does not:

@hack room.c: TIA.ctrlpf = PLAYFIELD_MODE; | A9 31 | A9 30

Now the right half is a copy and not a mirror image. The rocks look strange, and one side of the room is open where it should be closed.

## What you learned

- The Atari has no memory for a picture. The program draws it line by line, in every frame.
- The playfield has 20 bits, and the right half is a mirror.
- `rooms.txt` holds the drawings, and `pack_rooms.py` turns them into tables.
- C is fast enough for walls, but not for sprites.

## Your turn

### From picture to bytes

A band looks like this: `####....####........` What are PF0, PF1 and PF2? Watch the directions.

### And back

What does the left half look like for PF0 = `0x30`, PF1 = `0x3C` and PF2 = `0x00`?

### Another room

Let the program show the Wreck instead of the Rocks.

### A trip

Change the room by itself about once a second, and show all eight. A mask can help you to count from 7 back to 0.

## Review

1. Why does the Atari need no memory for the picture?
2. How wide is one block of the playfield?
3. Why do both halves of a room look the same?
4. What is a band?
5. What does `a ? b : c` mean?

## Answers

**1.** PF0 has all four bits: `0xF0`. The next eight blocks are `....####`, and PF1 is read normally: `0x0F`. PF2 is empty: `0x00`.

**2.** PF0 is backwards. Bits 4 and 5 are the first two blocks: `##..`. PF1 is `..####..`. PF2 is empty. Together: `##....####..........`, which is row 4 of the Rocks.

**3.** Only the name of the room changes:

@solution 0x0036_room/wreck

**4.** `& 7` keeps the lower three bits, so 8 becomes 0 again:

@solution 0x0036_room/tour

**Review**

1. The program tells the TIA in each line what to draw.
2. 4 pixels.
3. The TIA draws the left half again, as a mirror image.
4. A row of the drawing: 16 lines of the screen.
5. If `a` is true then `b`, else `c`.

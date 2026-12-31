---
key: sprite
title: A picture that can move
week: A Picture That Can Move: Your First Sprite
line: Eight pixels in one byte
covers: sprites, drawing them on paper, the registers grp0, colup0, nusiz0 and resp0, and drawing row by row
goals:
- turn a drawing with 8 times 8 pixels into eight bytes
- draw a sprite row by row
- say what the TIA calls a player
- change the size and the color of a sprite
---
@shot ch18.png | Eight bytes with a smile. | 70

Blocks are good for walls. But a hero made of blocks looks like a wall. This week you draw a fine little picture.

## Two little pictures

The TIA has two small pictures that can stand anywhere in a line. Each one is 8 pixels wide. We call such a picture a [[sprite]]. The TIA calls it a [[player]], because in the first games it was the player.

One byte is one row of the sprite. A 1 is a pixel, and a 0 is a hole:

@dots 3C 7E DB FF FF DB 66 3C

Read the first row: two empty squares, four full ones, two empty ones. That is `00111100`, so `0x3C`.

These are the registers for the first sprite:

| Name | What it does |
| `TIA.grp0` | The 8 pixels that are drawn now |
| `TIA.colup0` | The color |
| `TIA.nusiz0` | The size: 0 is normal, 5 is double, 7 is four times as wide |
| `TIA.resp0` | Puts the sprite to the place where the beam is **now** |

The second sprite has the same registers with a 1 at the end.

## The program

@all

## How it works

The TIA knows only one line. So you do the same as with the rainbow: wait for a line, and put the next byte into `TIA.grp0`. Each byte stays for eight lines, because the sprite is four times as wide, and small pixels would look strange. After the last row we store a 0. Else the last row would go on to the bottom of the screen.

`Skip` is a small helper: it lets some lines go by.

And why does the sprite stand at the left? There is no register for the column! You can only say _here_, while the beam is running. In `main`, we wait for a new line and say _here_ at once. So it lands at the left edge. Next week we do that better.

## Run it

```term
> .\book\build_chapter.ps1 18 -Run
```

## Break it on purpose

Remove the last line of `DrawSprite`, the one with `TIA.grp0 = 0;`.

### What happened

The chin gets a long, long beard. The last row, `0x3C`, is drawn again and again, down to the end of the picture. And in the next frame the beard is also above the head. The TIA does not forget. It draws what it has, until you give it something else.

## Hack it

The face is a table, `g_art`. The mouth is in the rows 5 and 6. Turn the smile into a straight line:

@hack g_art+5 | DB 66 | FF 42

The two rows lie next to each other in the table, so you can change both at once.

## What you learned

- A sprite is 8 pixels wide. One byte is one row.
- The TIA has two of them, and calls them players.
- You draw a sprite row by row, while the beam goes down.
- After the last row, clear the sprite.
- There is no register for the column.

## Your turn

### Read a sprite

Draw these eight bytes on squared paper: `18 3C 7E FF 18 18 18 18`. What is it?

### A heart

Draw a red heart.

### Twice as wide

Make the sprite double as wide, not four times. How many lines should each row have now, if the pixels should be nearly square? One pixel is about 1.8 times as wide as a line is high.

## Review

1. How many sprites does the TIA have?
2. Which byte draws a full row?
3. Why is the sprite cleared after the last row?
4. What does `TIA.resp0 = 0;` do?

## Answers

**1.** An arrow that points up, or a tree.

**2.** Red begins with `0x4`:

@solution 0x0012_sprite/heart

**3.** The value for `nusiz0` is 5. A double pixel is about 3.6 lines wide, so take 4 lines for each row.

**Review**

1. Two.
2. `0xFF`.
3. Else its last row is drawn again in all lines below.
4. It puts the sprite to the place where the beam is at this moment.

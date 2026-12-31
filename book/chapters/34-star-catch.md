---
key: star-catch
title: Star Catch
week: Star Catch 7: The Finished Game
line: Levels make a game out of a toy
covers: levels from tables, speed that grows, the number of the level, a moment to get ready, a sound that drives you on, and testing a finished game
goals:
- make a game harder step by step
- describe levels with tables
- test a game to its end
- give your cartridge to a friend
---
@shots ch34 | The title of the complete game. | Up between the rocks, right next to a star. | All stars are caught. Level 2 has another sky, and one more star. | Game over. FIRE brings you back.

One thing is still missing. The game works, but it always stays the same. This week come the levels, and then your first game is **finished**.

## What makes it harder?

A good game is easy at the beginning. Everybody should be proud after one minute. Then it gets harder, but only a little each time. Star Catch turns four screws:

| What | From level 1 | To level 10 |
| Speed | + 11 for each lane | + 110 |
| Rocks in one lane | One | Three |
| Stars | Three or more, and in other lanes | Up to six |
| Color of the sky | Blue | Another one in each level |

After level 10 the speed stays, but the stars go on changing. The number of the level goes up to 99.

## Levels are data

There is no function for level 1 and none for level 2. There are only two tables. `g_star_sets` says in which lanes the stars are, and `g_rock_sizes` says how many rocks fly side by side. For a new level you change a number.

Eight sets are enough for all levels. `(g_level - 1) & (SET_COUNT - 1)` counts 0 to 7 and then begins at 0 again.

## The program

@all

## How it works

**Get ready.** At the start of a level, and after each crash, you see `LEV` and its number for a second and a half. Until then nothing moves. The player can take a breath, and `LanesFill` fills the sky in this time.

**Counting stars.** Now each level has another number of stars. So `LanesFill` counts them while it fills: `g_stars += g_fill_set & 1;`.

**The deep steps.** Every 32 frames there is a deep tone, and four of them make a walk down the stairs. Such a simple sound makes your heart beat faster. Turn the volume down once, and you notice how much is missing.

**The level is BCD, too.** So after 9 comes `0x10`, and it can be shown without a division. `FindLevel` only wants to know: is it still below 10?

## Run it

```term
> .\book\build_chapter.ps1 34 -Run
```

Now play! How many levels can you do?

## Test it like a tester

A game is finished when somebody has tried to break it. Before you give it away, go through this list:

- Walk into all four corners, and hold the joystick there.
- Crash in each lane, also at both edges.
- Press F2 in the title, in a level, during a crash and at the end.
- Lose the last life while you catch a star.
- Do nothing at all for a whole minute.
- Play until you have more than 1,000 points. Is there one more life?

We did more. A robot played this game for hours, without a screen and much faster than a person. After every frame it checked all rules: the score, the lives, the length of the frame. That was many millions of frames, and it found no mistake.

## Your cartridge

The file `WEEK34\0x0022_star-catch\build\main.bin` is the complete game: 4,096 bytes. Give it to a friend. It runs in Stella on every computer. With a flash cartridge, which you fill from a computer, it runs on a real Atari 2600, too.

## Break it on purpose

In `LanesFill`, remove the line `g_stars += g_fill_set & 1;`.

### What happened

There are stars in the sky, but the program believes there are none. So the level is over before it begins, and the next one comes: `LEV 01`, `LEV 02`, `LEV 03`. You win, again and again, without doing anything. No tool warns you, because the program is correct C. Only somebody who **plays** can find this mistake.

## Hack it

For experts: three rocks in each lane from level 1 on. The first entry of the table is for level 0, which does not exist:

@hack g_rock_sizes+1 | 00 00 01 | 06 06 06

## What you learned

- Levels are data in tables.
- A game must get harder slowly.
- A short break before each level helps the player.
- Testing means trying to break your own game.
- You have written a complete game for the Atari 2600!

## Your turn

### Read the table

In which lanes are the stars in level 2? The number is `0x55`.

### Your own levels

Invent new sets for the stars. Begin with a level that has only one star. The last level may have seven.

### What else?

Write down three ideas for Star Catch that you would like to build. Which file would you have to change for each one?

## Review

1. Why does the game show the number of the level for a moment?
2. How do eight sets last for 99 levels?
3. What does the speed do after level 10?
4. How big is the finished cartridge?

## Answers

**1.** `0x55` is `0101 0101`, so lanes 0, 2, 4 and 6.

**2.** One bit for each lane. `0x08` is one star, in the lane in the middle. `0x7F` is seven:

@solution 0x0022_star-catch/first

**3.** For example: a new sound is in `sound.c`, a new picture in `art.c`, new points in `lanes.c`, a longer rest in `catcher.c`.

**Review**

1. So the player can get ready, and the sky can be filled.
2. After the eighth set comes the first one again.
3. It stays the same.
4. 4,096 bytes.

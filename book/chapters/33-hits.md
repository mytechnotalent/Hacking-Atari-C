---
key: star-hits
title: Catch and Crash
week: Star Catch 6: Stars, Rocks and Lives
line: The chip sees every touch
covers: the collision bits of the TIA, what a touch means, losing lives, the hit animation, starting the next level, and the end of the game
goals:
- ask the TIA if two sprites touch
- decide what a touch means
- show a hit before the game goes on
- lead the player from the title to the end and back
---
@shots ch33 | Ready to hop. | A star is caught: ten points. | A rock! One life is gone. | The end, with your score.

This is the week in which your program becomes a **game**. A game needs something to win and something to lose.

## Who touches whom?

How do you find out if the catcher touches a star? You could compare columns. But the TIA can do it better. While it draws, it notices each pixel in which two objects are at the same place. Then it sets a bit and keeps it. This is called a [[collision]].

We need the bit `0x80` of `cxppmm`: sprite 0 touches sprite 1.

- It is exact to the pixel. If a rock flies through the gap between the legs, that is no touch.
- It costs hardly any time.
- The bit **stays** until somebody clears it. The kernel does this before each picture, with `sta CXCLR`.

## What does it mean?

The TIA only says: they touch. It does not know what a star is. But we know in which lane the catcher is, and what flies there:

```plain
g_lane_kinds[g_catcher_lane] == KIND_STAR
```

If it is a star, there are points. If not, it was a rock.

## The program

@all

## How it works

**A star is caught.** `LanesTakeStar` puts rocks in its place, 48 pixels away, so that you are not hit at once. There are 10 points for a star, and 50 for the last one.

**A rock hits.** One life is gone, and `g_hit` becomes 80. While it is not 0, only the hit catcher is shown, and all the rest stands still. After that the catcher starts again on the ground.

**What comes first?** `Play` asks in this order:

1. Is the catcher hit? Then show it.
2. Are there stars left? Then go on.
3. No star left? Then start the next level.

**The end.** `PlayGame` runs as long as there are lives, **or** as long as the hit is shown. Without the second part, the game would end in the same moment, and you would never see your last crash.

**The way through the game.** `main` is only a circle now: title, game, end, title.

**One more life.** `AddHundred` in `score.c` notices when the last digit of the hundreds becomes 0. That is after each 1,000 points.

## Run it

```term
> .\book\build_chapter.ps1 33 -Run
```

Catch all three stars. Then lose all three lives, and look at your score.

## Break it on purpose

In `kernel.s`, remove the line `sta CXCLR`.

### What happened

At first, all goes well. Then you touch something for the first time, and the TIA sets its bit. It is never cleared again. After the crash you stand on the ground, far away from every rock, and you crash again. And again. After four seconds all three lives are gone, from one single touch.

A bit that a chip keeps for you must be cleared by you, too.

## Hack it

This is the most famous hack of all: **lives without end**. The line `--g_lives;` became `CE` and an address: *take 1 away from the number at this place*. `AD` means: *only look at it*. One byte is enough:

@hack catcher.c: --g_lives; | CE ?? ?? | AD

You crash, and you still have three lives. Cheat cartridges for old consoles worked just like this. They changed a few bytes on the way from the cartridge to the chip.

## What you learned

- The TIA sees if two objects touch, exactly to the pixel.
- The bit stays until the program clears it.
- What a touch means, the program must decide.
- A small break after a hit makes it clear what happened.

## Your turn

### Points

How many points do you get for one whole level with three stars?

### A rich catcher

Give 25 points for a star and 99 for the last one. Begin with five lives.

### Only near

What would be worse if you compared the columns, and did not ask the TIA?

## Review

1. When does the TIA set the collision bit?
2. Who clears it, and when?
3. How does the program know if it was a star or a rock?
4. Why does `PlayGame` also look at `g_hit`?

## Answers

**1.** 10 + 10 + 50 = 70.

**2.** Three numbers. Remember that points are BCD, so you write them with `0x`:

@solution 0x0021_hits/rich

**3.** You would compare boxes, not pictures. The empty corner of a rock would hurt, too, and that feels unfair.

**Review**

1. When it draws two objects at the same pixel.
2. The kernel, before each picture.
3. It looks up what flies in the lane of the catcher.
4. So that you still see your last crash.

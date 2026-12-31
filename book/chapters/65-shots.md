---
key: shots
title: Shots
week: Shots: Blast, Spit and Three Hits
line: The horn against the eel
covers: shots that fly by themselves, one code for two shots, hits, health, a flash and a recoil after a hit
goals:
- fire a shot and let it fly
- use one function for two shots
- count the hits of an enemy
- give the player clear signs after a hit
---
@shots ch65 | The blast of the foghorn flies to the right. | A hit! The eel flashes white. | This time the eel was faster. You are back at the start, and you still have the horn.

## A shot is a small thing

A shot has a column, a row and a direction. There are two of them, so each table has two places. Shot 0 is the blast of the keeper, and shot 1 is the spit of the eel.

A shot that does not exist has the row 200. That is below the screen, so the kernel never draws it. And the program can ask: is there a shot?

@list 0x0041_shots/shot.c | void __fastcall__ ShotFire(unsigned char shot) { | }

The first question makes sure that each one has only **one** shot in the air. That is not only for the TIA. It is a rule of the game: if you miss, you must wait. So aiming is worth it.

## Flying

@list 0x0041_shots/shot.c | static void Fly(unsigned char i) { | }

One function flies both shots. The index says which one.

At the left edge the column wraps around: 1 - 3 is 254. At the right edge it becomes bigger than 156. One question, both edges. By now you can do this in your sleep.

## A hit!

@list 0x0041_shots/shot.c | static void CheckBlast(void) { | }

The first line needs no reach: `gap` is the shot row minus the eel row. If the shot is higher than the eel, the number is below 0, wraps around, and is too big.

@list 0x0041_shots/eel.c | void EelHit(void) { | }

`if (--g_eel_health)` does two things in one line: subtract 1, then ask if something is left. If yes, the eel is only hurt. If not, it is gone, and the lair opens by itself: the gate has asked for `g_eel_health` since {ch:gates}. Now the stub is replaced by the real thing, and `gate.c` did not have to change.

## Show what happened

A hit should feel like a hit. The game gives four signs at the same time:

1. a sound
2. the eel flashes white for 24 frames
3. it swims **away** from you for this time
4. the blast disappears

@list 0x0041_shots/eel.c | static void Recoil(void) { | }

`SwimSideways` gets another goal: the far edge. Without the recoil the eel would swim right into the next shot, and also into you.

## The eel shoots back

@list 0x0041_shots/eel.c | static void Spit(void) { | }

`!(g_time & SPIT_WAIT)` is true once in 32 frames, about twice in a second. And the eel must look at the keeper. The spit is stopped by rocks, but your blast is not:

@list 0x0041_shots/shot.c | static void CheckSpit(void) { | }

Is this fair? It is good for the player, and that is the rule. And look what we get for free: `RoomIsWall` was written for the feet of the keeper, and now it works for a shot, too.

## The button has a third job

@list 0x0041_shots/item.c | static void UseButton(void) { | }

In the Grotto the horn blows, and it is not dropped. But when the eel is dead, the same button drops it again, because you need your hand for the key. The player never has to think about it.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 65 -Run
```

Take the foghorn from the Cave to the Grotto. Three hits, and the way to the Wreck is open.

## Break it on purpose

Write 12 instead of 3 for `SPEED`. The shots are very fast now. Is there a speed at which they fly **through** the eel?

### What happened

At 12 it still works. The eel is 16 pixels wide, and the hit area is 19. A shot moves 12 pixels, so it cannot jump over it. But at 20 or more it can: in one frame the shot is before the eel, in the next one it is behind it, and nobody has seen it in between.

This bug is called [[tunneling]]. It exists in big games with 3D graphics, too. Sometimes a player falls through the floor. Now you know why.

## Hack it

The eel has three lives. Take two away:

@hack eel.c: g_eel_health = HEALTH; | A9 03 | A9 01

One hit, and it is gone. And if you want a hard game, write `09`.

## What you learned

- A shot is a place and a direction, and a row of 200 means _no shot_.
- One function with an index can serve two shots.
- `--health` with an `if` counts the hits.
- Several signs together make a hit feel good.
- What is too fast can jump over things.

## Your turn

### How long?

The shot starts at column 24. After how many frames does it reach the eel, if the eel is at column 72? The hit begins 3 pixels before it.

### Who is protected?

The keeper stands behind a rock. The eel spits, and the keeper blows the horn. What happens to both shots?

### Count the frames

`g_time` is a byte. How many times does the eel spit until `g_time` wraps around?

### A tough eel

The eel should take five hits. To be fair, both shots become a little faster.

## Review

1. How does the program say that there is no shot?
2. Why has each side only one shot?
3. What does `if (--g_eel_health)` do?
4. Which four signs follow after a hit?
5. What is tunneling?

## Answers

**1.** From 24 to 69 are 45 pixels, so 15 frames, a quarter of a second.

**2.** The spit stops at the rock. The blast flies through it and can hit the eel.

**3.** 256 / 32 is 8 times, if it looks at the keeper each time.

**4.** Only two numbers change, in two files:

@solution 0x0041_shots/tough

**Review**

1. The row of the shot is 200.
2. The TIA has one missile for each, and the player must aim.
3. It subtracts one, and then asks if the result is not 0.
4. A sound, a white flash, the eel swims away, and the blast disappears.
5. Something moves so far in one frame that it jumps over another thing.

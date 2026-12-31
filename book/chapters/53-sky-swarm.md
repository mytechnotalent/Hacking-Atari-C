---
key: sky-swarm
title: Sky Swarm
week: Sky Swarm 10: The Finished Game
line: Wave after wave
covers: waves that get harder, limits that keep a game possible, the number of the wave, and a test that looks at the screen
goals:
- make each wave harder with three small rules
- explain why each rule needs a limit
- test a game with your eyes and with a program
- finish your third game
---
@shots ch53 | The title of the complete game. | The first hit. A bomb is falling at the left. | The saucer, a bomb and a hit, all at the same time. | Game over, with 320 points.

Only the waves are missing. Then the third game is ready.

## Three screws

| What | Wave 1 | Later |
| Where the swarm begins | At the top | Two rows lower in each wave, up to wave 9 |
| The pause between two steps | 12 frames | Up to 3 frames shorter, from wave 6 on |
| Bombs in the air | One | Two, from wave 2 on |

Each change is small. Together they make sure that everybody loses some day. That is right for a game like this. The question is not *can you win?* but *how far do you get?*

## Every rule needs a limit

Look at this line:

```plain
g_sky_gap = g_wave < 8 ? g_wave + g_wave : GAP_MOST;
```

The swarm begins two rows lower in each wave. But only up to 16 rows. Without this limit, some wave would begin on the ground, and the game would be over before you have shot once. You will see it soon.

The same with the speed: `g_wave < WAVE_FAST ? g_wave : WAVE_FAST`. When you write a rule that grows, ask at once: **where does it stop?**

## The program

@all

## How it works

**WAVE and a number.** It works as in your other games. For a second and a half you see the number of the wave, and nothing moves.

**First the swarm, then the number.** `StartWave` calls `SwarmInit` before it counts the wave up. So wave 1 begins with the gap 0.

**After wave 99** comes wave 99 again. We hope that you get there!

## Run it

```term
> .\book\build_chapter.ps1 53 -Run
```

Try to do a whole wave without losing a life. Then go for the saucer.

## Test it like a tester

- Shoot at the outer enemies first. Does the swarm turn around later?
- Take the last enemy while a bomb is falling.
- Get hit while the saucer flies.
- Let the swarm land with three lives.
- Hold the button for a whole wave.
- And above all: **look**. Can you see everything that can hurt you?

A robot has played this game for more than 60 million frames. It has found mistakes in numbers, times and rules. It has not found that the bombs were invisible ({ch:bombs}). A person saw that in a minute. You need both: programs that test everything a million times, and eyes that look once.

## Break it on purpose

In `SwarmInit`, remove the limit: `g_sky_gap = g_wave + g_wave;`.

### What happened

You play, and all is well. Wave 1, 2, 3, up to 9. Would you have stopped testing here? Wave 12 begins right above your ship. And in wave 13 you see WAVE 13, then an explosion, and the game is over. You had no chance.

Why just there? The number of the wave is BCD. Wave 10 is `0x10`, and that is 16 for a calculation. So the gap jumps.

Mistakes like to hide where nobody goes. So a tester changes the program for a test, and begins at wave 12.

## Hack it

The second bomb comes from wave 2 on. Let it come at once:

@hack bomb.c: if ((g_time & 1) && g_wave >= WAVE_TWO_BOMBS) | C9 02 | C9 00

## What you learned

- Three small rules make a game harder.
- Every rule that grows needs a limit.
- Test also what comes late in the game.
- Three complete games are yours now. Only the biggest one is still ahead.

## Your turn

### How low?

In which row does the gap end in wave 5? Remember what `StartWave` does first.

### A kind game

Give five lives, and let the second bomb come only from wave 5 on.

### Your idea

What would you add to Sky Swarm? Write down which of the five objects of the TIA it would need, and if it is still free.

## Review

1. Which three things get harder?
2. Why is there a limit for the gap?
3. What did the robot not find?
4. Why does wave 1 begin with the gap 0?

## Answers

**1.** `SwarmInit` still sees wave 4, so the gap is 8.

**2.** Two numbers in two files:

@solution 0x0035_sky-swarm/kind

**3.** Missile 1 is still free. But it always has the color and the copies of sprite 1, the swarm. And the time in `RowTop` is nearly used up: 56 of 76 cycles.

**Review**

1. The start of the swarm, the pause and the number of bombs.
2. Or a late wave would begin on the ground.
3. That the bombs had the color of the sky.
4. The swarm is set up before the wave is counted.

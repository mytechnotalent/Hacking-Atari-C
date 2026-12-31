---
key: title
title: A Title and an End
week: Star Catch 1: The Title and the End of the Game
line: Every game has a door to go in, and a door to go out
covers: one function for several screens, tables of words and songs, a button that sleeps for a moment, blinking, and the best score
goals:
- plan a game before you write it
- draw several screens with one function
- explain why the button must sleep for a second
- make a word blink without a counter of its own
---
@shots ch28 | The door into your first game. FIRE blinks. | After the button: GAME OVER, with another song.

Now it begins. In the next seven weeks you write **Star Catch**, a complete game. You have built nearly all the parts already: frames, sprites, text, dice, a score, sounds and a song. Now they come together.

## The plan

Never begin a game with code. Begin with a sheet of paper:

- You are a little catcher on the ground.
- Above you there are seven lanes in the sky. In each one something flies: a star or rocks.
- Hop from lane to lane and catch the stars. Do not touch a rock.
- All stars caught? The next level comes, and it is faster.
- You have three lives. For 1,000 points you get one more.

And who does what? Each file has one job:

| Week | What comes in | New files |
| 28 | The title and the end | `screen.c` |
| 29 | The sky, the ground and the catcher | `kernel.s`, `catcher.c`, `art.c` |
| 30 | Stars and rocks | `lanes.c` |
| 31 | They fly | |
| 32 | You hop | |
| 33 | You catch, and you get hurt | |
| 34 | Levels: the finished game | |

After each week you have a program that runs. This is how games are really made: small steps, and each step works.

## Two screens, one function

The title and the end look nearly the same: two big words, a score, and FIRE. Two functions would be the same code twice. If you found a mistake in one, you would have to repair the other one, too.

So there is only one function, `ScreenShow`, and it gets a number. The differences lie in tables:

| Number | First word | Second word | Song |
| 0, the title | STAR | CATCH | the title song |
| 1, the end | GAME | OVER | the song of the end |

You know this idea from the sounds in {ch:effects}: the program stays, the data changes.

## The program

This time there is more to read, but not much of it is difficult. Take one file after the other.

@all

## How it works

**The button sleeps.** You lose your last life while you hammer on the button. Without a trick, GAME OVER would be gone before you see it. So `ScreenShow` sets `g_ready` to 60, and for one second the button does nothing. FIRE begins to blink when the button is awake.

**Blinking is free.** `g_time` counts the frames. Look at one bit of it, `0x20`. It is 0 for 32 frames, then 1 for 32 frames, and so on. So `g_time & BLINK` is a lamp that blinks by itself. No counter is needed.

**The word is empty, not missing.** While FIRE is dark, the program draws an empty word. If it drew nothing, the picture would be some lines shorter, and it would jump.

**Which score?** In `DrawScore` there is a pointer to the score, `score`. The title shows the best one, the end shows yours. After that, the same lines work for both.

## Run it

```term
> .\book\build_chapter.ps1 28 -Run
```

Listen to the song, wait until FIRE blinks, and press the space bar. GAME OVER comes, with another song. Press again, and you are back.

## Break it on purpose

In `ScreenShow`, write `g_ready = 0;` in place of `g_ready = DEAF_TIME;`. Hold the button.

### What happened

The two screens fly past, one after the other, 60 in a second. The program is much faster than your finger! For you, one press is short. For the Atari, it is ten frames or more.

## Hack it

Make FIRE blink four times as fast. The bit `20` becomes `08`:

@hack screen.c: if (!g_ready && (g_time & BLINK)) | 29 20 | 29 08

## What you learned

- Plan first: what does the player do, and which file does which job?
- One function and some tables can draw many screens.
- After a change of the screen, the button must sleep for a moment.
- One bit of the frame counter is a free blinker.

## Your turn

### How long?

How often does FIRE blink in one second, with the bit `0x20`? And with `0x08`?

### A red night

Give the first word another color, and make FIRE blink faster. Two numbers are enough.

### A score to beat

The best score is 0 when you switch on. Let it begin with 125, so that there is something to beat. Tip: how do you write 125 in BCD, and which half comes first?

## Review

1. Why is there only one function for both screens?
2. What does `g_ready` do?
3. Why does the program draw an empty word?
4. When does `do … while` ask its question?

## Answers

**1.** `0x20` is 32. Dark and light together take 64 frames, so it blinks a little less than once in a second. `0x08` takes 16 frames: nearly four times.

**2.** Change only the two numbers:

@solution 0x001c_title/night

**3.** 125 is `01 25` in BCD. `g_best[0]` has the last two digits, so it comes first:

@solution 0x001c_title/best

**Review**

1. The code is nearly the same. What is different lies in tables.
2. It counts the frames in which the button does nothing.
3. So the picture always has the same number of lines.
4. After each round. So the screen is drawn at least once.

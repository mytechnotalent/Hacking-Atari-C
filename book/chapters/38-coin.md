---
key: coin
title: Coins and a Diamond
week: Vault Chase 4: Something to Collect
line: Try a place, and if it is no good, try again
covers: a missile as a coin, finding a random open cell, working in turns when time is short, and counting coins
goals:
- use a missile of the TIA as a coin
- find a random place that is open
- spread work over two frames
- finish a level when everything is collected
---
@shots ch38 | The small square is a coin. | Taken: ten points. The next coin lies somewhere else. | The wide one is the diamond, the last coin of a level.

Running alone gets boring. You need something to run **for**.

## A small thing

Both sprites are taken: one for the runner, one for the guard who comes next week. But the TIA has three more objects: two [[missile]]s and a ball. A missile is only a square, one to eight pixels wide. For a coin, that is all we need.

Missile 0 always has the color of sprite 0. So the coin is as yellow as the runner.

## Where should it lie?

Somewhere by chance, but not in a wall. How do you find a random open cell? You guess:

1. Roll a cell.
2. Is it open? Good, put the coin there.
3. If not, try again in the next turn.

Most guesses are good after one or two tries. The player does not notice.

There is a danger in this. Never write `while` around it! If you have bad luck, it could take ten tries, and the frame would be too long. So `CoinUpdate` makes only **one** try, and goes on in a later frame.

## The program

@all

## How it works

**The roll.** `Random() & 0x78` keeps four bits: 0, 8, 16 and so on up to 120. This is always a multiple of 8, so always exactly a cell. For the rows, 88 and more is too low, so this guess is thrown away.

**The other half.** The columns up to 120 do not reach the right edge. So half of the time, `PutCoin` mirrors the place to the other side. The maze is a mirror, so it is open there, too.

**Taking turns.** The dark lines at the top are short: sound, score, joystick, coin, and placing everything. All of it does not fit. So `TakeTurns` does the score in the odd frames, and the joystick and the coin in the even ones. Each of them still happens 30 times in a second. Nobody can see the difference.

**Have you got it?** The TIA knows. `cxm0p` tells us if missile 0 and sprite 0 have touched.

**The last one is a diamond.** It is only a wider missile, and it gives 50 points in place of 10.

## Run it

```term
> .\book\build_chapter.ps1 38 -Run
```

Collect all nine. After the diamond, it begins again.

## Break it on purpose

In `FindCell`, remove the first question: `g_walk_y < MAZE_LINES * CELL &&`.

### What happened

Sometimes there is no coin. You run through the whole maze, and nothing is there. It lies **below** the maze, in a row that is never drawn, and nobody can ever get it. The game does not crash. It only never ends.

This is a mean mistake, because it happens only sometimes. A game with random numbers must be tested many times. Our robot has collected many ten thousand coins.

## Hack it

Nine coins are `09`. One is enough, and it is the diamond at once:

@hack coin.c: g_coins = COINS; | A9 09 | A9 01

## What you learned

- A missile is a small square in the color of its sprite.
- Random places: guess, check, and try again later.
- Never repeat until you are lucky inside of one frame.
- Work that does not fit can take turns.

## Your turn

### How many points?

How many points are in one level, with eight coins and a diamond?

### Rich vault

Put 15 coins into a level, and give 25 points for each one.

### Always the same

What would happen if `Random` always gave the same number?

## Review

1. Which color does missile 0 have?
2. Why does `CoinUpdate` try only one cell?
3. Which frames write the score?
4. How does the program notice that you have the coin?

## Answers

**1.** 8 times 10 and 50: 130.

**2.** Two numbers:

@solution 0x0026_coin/many

**3.** If the cell is a wall, there would never be a coin. If it is open, the coins would only lie at two places: `g_time` still changes the column a little, but a game like this is no fun.

**Review**

1. The color of sprite 0.
2. More tries could take too long for the frame.
3. The odd ones.
4. The TIA sets a bit when the missile and the sprite touch.

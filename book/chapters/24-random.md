---
key: random
title: Dice
week: Dice: Random Numbers from a Shift Register
line: Can a computer be surprised?
covers: random numbers with shifts and an exclusive or, the seed, throwing numbers away, and the button of the joystick
goals:
- explain why a computer has no real chance
- say how a shift register makes a chain of numbers
- get a random number from 1 to 6
- read the button
---
@shots ch24 | Hold the button and let go: a four. | Once more: a one. | And a three. You cannot know it before.

If the enemies always come from the same side, a game is boring after a minute. It needs surprises. But a computer always does the same! This week you teach it to throw dice.

## Not really by chance

A program follows its steps. If it starts with the same numbers, it gets the same result, every time. So we cheat. We make a long chain of numbers that **looks** like chance.

We take a byte and shift all bits to the right. One bit falls out. If it was a 1, we flip four other bits with `^`. Then we do it again with the new number. This is a [[shift register]]:

```plain
  00000001    the last number. A 1 falls out
  00000000    shifted
^ 10111000    0xB8
  10111000    the next number: 184
```

With the right four bits, the chain goes through all 255 numbers from 1 to 255, and then it begins again. `0xB8` is such a choice. With others the chain would be shorter.

The 0 is missing in the chain. A 0 shifted is a 0, and it would stay a 0 forever. That is why `Random` takes care of it.

## The seed

The first number of the chain is the [[seed]]. The same seed always gives the same chain. So we need something that is different each time: **you**. Nobody presses the button in exactly the same frame twice. So `g_time` counts all frames, and at the first call it becomes the seed.

`g_time | 1` switches on bit 0. So the seed is never 0.

## From 255 to 6

A dice has the numbers 1 to 6. With a mask we get 0 to 7:

```plain
g_dice = Random() & 7;
```

And the 0 and the 7? We throw them away, and roll again. That is what the `do` loop does. It is what you do, too, when the dice falls from the table.

## The button

The button is not in the joystick byte. It is bit 7 of `TIA.inpt4`. And again, 0 means pressed.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 24 -Run
```

Hold the space bar. The dice rolls 60 times in a second, much too fast to cheat. Let go, and there is your number.

## Break it on purpose

Take the 7 out of the last line of `Roll`: write `while (!g_dice);`.

### What happened

Now a 7 comes up from time to time. In a game, a 7 could be the number of a lane that does not exist. If you get a random number, always ask: **which numbers can come out, really?**

## Hack it

A dice that always wins. In the line with the mask, the result of `Random` goes through `29 07`. Replace the mask by `A9 06`, _load a 6_:

@hack main.c: g_dice = Random() & 7; | 29 07 | A9 06

People have really been caught in casinos with such changed machines.

## What you learned

- Random numbers of a computer are a long chain that looks like chance.
- The chain begins with a seed. Take the time until a button is pressed.
- A mask gives you 0 to 7. What you do not want, you throw away.
- The button is bit 7 of `TIA.inpt4`, and 0 means pressed.

## Your turn

### The next number

The last number is 6. Which one comes next? And after that?

### Heads or tails

Toss a coin: show a 1 or a 2.

### Is it fair?

`Random() & 7` gives 0 to 7. Somebody takes `(Random() & 7) % 6 + 1` for the dice. Is it fair?

## Review

1. Why can the chain never contain a 0?
2. What is a seed?
3. How long is our chain?
4. Which mask gives numbers from 0 to 3?

## Answers

**1.** 6 is `00000110`. A 0 falls out, so it is only shifted: 3. Then a 1 falls out: 1, flipped with `0xB8`, is `10111001`, so 185.

**2.** Bit 0 is a coin already:

@solution 0x0018_random/coin

**3.** No. The numbers 6 and 7 become 0 and 1 again, so a 1 and a 2 come twice as often as the others. And `%` is very slow on this machine.

**Review**

1. A shifted 0 stays a 0 forever.
2. The first number of the chain.
3. 255 numbers.
4. `3`, which is `0x03`.

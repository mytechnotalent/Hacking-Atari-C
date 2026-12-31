---
key: text
title: Words
week: Words: A Text Module for All Games
line: HELLO ATARI
covers: letters in the font, words as tables of numbers, functions that build on each other, do and while, and drawing two lines of text
goals:
- write a word with numbers
- add a word to the program
- use the loop with `do` and `while`
- explain why small functions are good
---
@shot ch23.png | Your Atari can speak. | 70

Last week you built the machine. This week you write with it. At the end you change the text to your own name, if the letters are there.

## Letters are numbers

The font has more pictures now: after the ten digits come a space and fifteen letters. Each one has a number:

| 0 to 9 | 10 | 11 | 12 | 13 | 14 | 15 | 16 | 17 |
| digits | space | N | S | T | A | R | C | H |

| 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25 |
| F | I | E | G | M | O | V | L |

Why only these? They are the letters that our games need, and each one costs 8 bytes. A whole alphabet would be 208 bytes. A cartridge has only 4,096, and we rather use them for the game.

HELLO is 17, 20, 25, 25, 23. A line has six places, so we put a space in front: 10, 17, 20, 25, 25, 23.

## A module for text

`text.c` has three functions, and each one uses the one before:

| Function | What it does |
| `TextLetter(17)` | Puts one letter into the next place |
| `TextDigits(0x25)` | Puts two digits into the next two places |
| `TextWord(TEXT_HELLO)` | Puts a whole word into the banner |

`TextDigits` is clever: the left half of `0x25` is a 2, and the right half is a 5. With a shift and a mask it gets both digits. In two weeks you will see why this is so useful.

## A loop that asks at the end

@list 0x0017_text/text.c | void __fastcall__ TextWord(unsigned char word) { | }

`do` and `while` make a loop that asks **after** each round. So it always runs at least once. Take it if you know that there is something to do. It saves the first question.

`word` is a parameter, and still the function changes it. That is allowed. It is a copy that belongs to the function.

## The program

@all

`main.c` draws two words. Between them it gives the sprites a new color. That works because the first word is already on the glass.

## Run it

```term
> .\book\build_chapter.ps1 23 -Run
```

## Break it on purpose

In the table, write 9 numbers for HELLO in place of 6, for example with three spaces more at the front.

### What happened

The first line ends with HE, and the second one says LLO AT. `TEXT_ATARI` is still 12, but now there is something else at place 12. The constant says at which **place of the table** the word begins. So the table and the constants must fit together. A computer does not see a mistake there. A comment behind each line helps **you** to see it.

## Hack it

The words are data in the ROM. The second word begins at place 12 with a space, an A and a T: `0A`, `0E` and `0D`. No header knows the table, but the debugger does: `g_words`. Change three letters:

@hack g_words+12 | 0A 0E 0D | 0C 0E 12

Look up the numbers in the table of the letters. Can you read the new word before you start the program?

## What you learned

- A letter is a number, and a word is a table of numbers.
- Small functions build on each other.
- `do` and `while` ask at the end of each round.
- One line of text has six places.

## Your turn

### Read it

Which word is 10, 18, 19, 15, 20, 10?

### Your name

Write a name with at most six letters. Use only the letters of the font.

### Why a space?

HELLO has five letters and stands a bit to the right. Why can it not stand exactly in the middle?

## Review

1. How many bytes does one letter need?
2. When does a loop with `do` ask its question?
3. What does `TEXT_ATARI` count?
4. Which two halves does `TextDigits` use?

## Answers

**1.** FIRE.

**2.** Here is MARTIN: 22, 14, 15, 13, 19, 11.

@solution 0x0017_text/name

**3.** There are six places. With five letters there is one space, and it is either at the left or at the right.

**Review**

1. 8.
2. After each round.
3. The place in the table where the word begins.
4. The upper four bits and the lower four bits.

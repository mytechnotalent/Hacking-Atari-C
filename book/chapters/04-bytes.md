---
key: bytes
title: Counting like a computer
week: Counting Like a Computer: Bits, Bytes and Hex
line: Eight switches in a row
covers: counting with two digits, bytes from 0 to 255, hexadecimal numbers, and how C writes them
goals:
- read a binary number
- say why a byte ends at 255
- turn hex numbers into normal ones
- find a number in the debugger again
---
You put a 25 into a box, and the debugger showed `19`. Is it broken? No. It counts in another way, and this week you learn how.

## Two digits are enough

You count with ten digits, because you have ten fingers. A chip has no fingers. It has wires, and a wire has a voltage or it has none. So a chip has only two digits: 1 and 0.

One such digit is a [[bit]]. Eight bits together are a [[byte]].

In our numbers each place is worth ten times as much as the one to its right: 1, 10, 100. With two digits each place is worth **twice** as much:

| 128 | 64 | 32 | 16 | 8 | 4 | 2 | 1 |
| 0 | 0 | 1 | 0 | 1 | 0 | 1 | 0 |

To read the number, add the places that have a 1: 32 + 8 + 2 = 42. Counting with two digits is called [[binary]].

The bits have numbers, too. The one at the right is _bit 0_, and the one at the left is _bit 7_.

## The biggest byte

If all eight switches are on, you get 128 + 64 + 32 + 16 + 8 + 4 + 2 + 1 = 255. That is the biggest number that fits into a byte. With 0 there are 256 different ones.

## Hex: sixteen digits

Binary numbers are long, and it is easy to lose your place. So programmers write bytes with the [[hex]] digits, which count to sixteen:

| Decimal | 0 to 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| Hex | 0 to 9 | A | B | C | D | E | F |

Why sixteen? Because four bits have exactly 16 possible values. So one hex digit is always four bits, and a byte is always two hex digits:

```plain
0010 1010
   2    A     ->  2A
```

The left digit counts sixteens, the right one counts ones: 2 times 16, plus 10, is 42.

In C a hex number begins with `0x`. So `0x2A` and `42` are the same number. Stella writes `$2A`, and so do most books about the Atari. In the RAM of the debugger, all numbers are hex, without any sign in front of them.

## The program

@all

## Run it

@see

Compare the last two columns of the table. And look at the first two rows: 42 and `0x2A` are the same byte. The compiler does not care how you write a number. Use the form that is easier to read: 42 for an amount, and `0x2A` when you think of the bits.

`0x80` is a special one. It is 128, so only bit 7 is a 1. You will meet it again and again.

## Break it on purpose

Write `g_biggest = 256;`. This is one more than a byte can hold.

::: predict
What will be in the box? Think of the counter of an old car that shows 99999, and then drives one more mile.
:::

### What happened

There is no message at all, and the box holds 0! The number 256 needs nine bits. The box has eight, so the ninth one falls away. This is called [[wrapping around]], and the next chapter needs it.

::: note Remember
C believes that you know what you are doing. It does not protect you from numbers that are too big.
:::

## Hack it

You can read the bytes of a cartridge now, because they are hex numbers. Put `FF` where the 42 was:

@hack main.c: g_normal = 42 | A9 2A | A9 FF

Look at the first two boxes in the debugger. You have changed one byte, but **both** boxes show `FF`! Why? For the compiler `42` and `0x2A` are the same number. So it loads the number only once, and stores it two times. Here you have the proof that hex is only another way to write.

## What you learned

- A bit is 0 or 1. Eight bits are a byte.
- A byte goes from 0 to 255.
- One hex digit is four bits. C writes hex numbers with `0x`.
- The debugger shows all numbers as hex numbers.
- A number that is too big wraps around, without a message.

## Your turn

### Fill the table

Turn each number into the two other forms, without a calculator.

| Decimal | Binary | Hex |
| 12 | | |
| | `11000011` | |
| | | `0x64` |
| 200 | | |

### Read the bits

Without adding: which of these are odd? Which are 128 or more? `00110100`, `10000001`, `01111111`, `11111110`

### Hundred

Write 100 as a hex number into the program, and put it into `g_hex`. Which two signs does the debugger show?

## Review

1. How much is `0x2A`? Show how you got it.
2. Why does a byte end at 255?
3. How many hex digits has a byte?
4. What does the debugger show for the number 16?

## Answers

**1.** The binary and the hex column belong together, because one digit is four bits.

| Decimal | Binary | Hex |
| 12 | `00001100` | `0x0C` |
| 195 | `11000011` | `0xC3` |
| 100 | `01100100` | `0x64` |
| 200 | `11001000` | `0xC8` |

**2.** Odd numbers have a 1 at the right end: the second and the third. Numbers from 128 on have a 1 at the left end: the second and the fourth.

**3.** 100 is 6 times 16, plus 4. The debugger shows `64`.

@solution 0x0004_bytes/hundred

**Review**

1. 2 times 16, plus 10, is 42.
2. All eight bits are 1 then. For 256 you need a ninth one.
3. Two.
4. `10`: one time 16, plus 0.

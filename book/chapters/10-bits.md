---
key: bits
title: Eight switches
week: Eight Switches: Masks, Flags and Shifts
line: Reach into a byte and move one switch
covers: the signs for single bits, masks, a backpack in one byte, and shifts that multiply and divide by two
goals:
- set, clear and test one bit
- say what a mask is
- multiply and divide by 2, 4 and 8 with shifts
- tell `&` from `&&`
---
A backpack can hold a key and a lamp. You could take one byte for each thing. But 128 bytes are not many, and a yes or a no needs only one **bit**. So eight things fit into one byte. This week you learn to move a single switch.

## The signs for bits

| Sign | Name | What it does with each bit |
| `&` | and | 1 if both bits are 1 |
| `\|` | or | 1 if at least one bit is 1 |
| `^` | exclusive or | 1 if the bits are different |
| `~` | not | 0 becomes 1, and 1 becomes 0 |
| `<<` | shift left | Moves all bits to the left |
| `>>` | shift right | Moves all bits to the right |

::: watch
`&` and `&&` are not the same. `&&` asks about two whole numbers and answers with 0 or 1. `&` works on all eight pairs of bits, one by one.
:::

## Masks

A number that picks bits is called a [[mask]]. Think of the tape that a painter puts on a wall: it protects some parts and leaves others open. `HAS_KEY` is `0x01`, so it picks bit 0. `HAS_LAMP` is `0x08`, so it picks bit 3.

**Put something in** with `|`. Where the mask has a 1, the result is 1:

```plain
  00000001    the key is in the backpack
| 00001000    HAS_LAMP
  00001001    both are in it
```

**Look** with `&`. Where the mask has a 0, the result is 0:

```plain
  00001001    both are in it
& 00001000    HAS_LAMP
  00001000    not 0, so the lamp is there
```

**Take something out** with `&` and `~`. First `~` turns the mask around, and then `&` keeps all the others:

```plain
  00001001    both are in it
& 11111110    ~HAS_KEY
  00001000    only the lamp is left
```

**Flip** bits with `^`. Where the mask has a 1, the bit changes. With `0xFF` all eight change.

## Shifts

In our own numbers you multiply by ten when you move all digits one place to the left: 42 becomes 420. In binary you multiply by **two**.

- `5 << 2` moves two places: 5 becomes 10, then 20. It is 5 times 4.
- `20 >> 1` moves one place to the right: 20 becomes 10. It is 20 divided by 2.

The bits that fall over the edge are lost. This is the fastest way to multiply and divide on the 6507.

## The program

@all

## Run it

@see

Follow the first box: 0, then 1, then 9, then 8. The key went in, the lamp went in, and the key went out. `g_lamp` is 8, not 1! It is _not 0_, and that is all that an `if` wants to know.

`g_right` was 10, which is `00001010`. After the flip it is `11110101`, so 245.

## Break it on purpose

Forget the `~`, and write `g_things &= HAS_KEY;`.

### What happened

Now the **lamp** is gone, and the key is still there. The mask was not turned around, so `&` kept the key and threw everything else away. There is no message. Such a mistake is easy to make, and it is hard to see. When a thing in your game disappears, look for a missing `~`.

## Hack it

`29` is the step `and`, and the byte behind it is the mask. In the line for the key, change the mask to `08`:

@hack main.c: g_key = g_things & HAS_KEY | 29 01 | 29 08

The backpack has only the lamp in it. But the program looks at the wrong switch, and believes that you have the key. `g_key` is 8.

## What you learned

- `|` switches bits on, `& ~` switches them off, `&` looks, `^` flips.
- A mask is a number that picks bits.
- `<< 1` is times 2, and `>> 1` is divided by 2.
- One byte has room for eight answers.

## Your turn

### On paper

Work these out in binary: `0x3C & 0x0F`, `0x3C | 0x81`, `0xFF ^ 0x3C`, `5 << 3`, `100 >> 2`

### A map

Add a third thing: the map, in bit 2. Put all three into the backpack, and take only the lamp out.

### Count the ones

Write a loop that counts how many bits of `0xB6` are 1. Look at bit 0, shift to the right, and repeat until nothing is left.

## Review

1. How do you keep only the lower four bits of `x`?
2. How do you switch on bit 7 and leave the others alone?
3. What is `x << 4`, as a multiplication?
4. What is the difference between `&` and `&&`?

## Answers

**1.** `0x0C`, `0xBD`, `0xC3`, 40 and 25.

**2.** Bit 2 is worth 4, so the mask is `0x04`. At the end the key and the map are left: 1 + 4 = 5.

@solution 0x000a_bits/map

**3.** `0xB6` is `10110110`, so there are five. This loop has no counter. It stops when `g_left` is 0.

@solution 0x000a_bits/count

**Review**

1. `x & 0x0F`
2. `x |= 0x80;`
3. x times 16.
4. `&` works on each pair of bits. `&&` asks if two whole numbers are not 0.

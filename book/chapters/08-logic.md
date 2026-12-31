---
key: logic
title: And, or, not
week: And, Or, Not: Putting Questions Together
line: The key in your hand and the door in front of you
covers: the signs for and, or and not, chains with else if, and how the chip answers a question in two steps
goals:
- put questions together with `&&`, `||` and `!`
- choose one of three ways with `else if`
- read a long question aloud
- move a door in a finished cartridge
---
A door opens if you have the key **and** you stand in front of it. One question is not enough for this. This week you put questions together.

## Three little signs

| Sign | Say | True when |
| `a && b` | a **and** b | both are true |
| `a \|\| b` | a **or** b | at least one is true, or both |
| `!a` | **not** a | a is false |

You find `|` on your keyboard near the Enter key or near the left Shift key. It is called _pipe_.

Read such a line aloud. `if (g_has_key && g_x == 80)` is: _if there is a key, and x is equal to 80_.

A name that begins with `g_has_` or `g_is_` holds an answer: 1 for yes, 0 for no. With such names a question reads like a sentence.

## One of three

```plain
if (g_x < 50)
    g_side = 0;
else if (g_x < 110)
    g_side = 1;
else
    g_side = 2;
```

C asks these questions from top to bottom, and stops at the first yes. The second question is only asked if the first answer was no. So there you know already that `g_x` is 50 or more, and you do not have to ask for it again.

## The program

@all

## Run it

@see

The player has the key and stands at 80, so the door is open. 80 lies between 50 and 110, so the side is 1, the middle. The door is open, and the player is not at the right side. So it is not dark.

## The chip is lazy

The chip cannot ask two questions at once. For `g_has_key && g_x == 80` it does this:

```plain
lda g_has_key    is there a key?
beq ...          no: jump over everything
lda g_x          where is the player?
cmp #$50         is it 80?
bne ...          no: jump over everything
```

`cmp` means _compare_. If there is no key, the chip never looks at the place of the player. The answer is no anyway. That saves time, and you can use it: put the question that is **most often no** first.

## Break it on purpose

Take the key away from the player, with `g_has_key = 0;`, and write `||` in place of `&&`.

::: predict
Does the door open?
:::

### What happened

It opens. One yes is enough for _or_, and the player stands at the right place. The compiler has nothing to complain about. In a real game, somebody would find this door after a week, and tell the whole world.

## Hack it

The door is at 80, which is `50` as a hex number. `C9` is the step `cmp`. Move the door one place to the right:

@hack main.c: if (g_has_key && g_x == 80) | C9 50 | C9 51

The player stands at 80 and has the key. But now `g_is_open` is 0, and `g_is_dark` is 1.

## What you learned

- `&&` is and, `||` is or, `!` is not.
- `else if` asks the next question only if the last answer was no.
- C stops asking as soon as the answer is clear.
- Names such as `g_is_open` turn a question into a sentence.

## Your turn

### Yes or no?

`a` is 5 and `b` is 9. Which are true? `a != b && b > 8`, `!(a < b)`, `a > 7 || b > 7`, `a > 7 && b > 7`, `!a`

### In words

Write this in C: _the game is over if there are no lives left or if the time is 0_. Use the names `g_lives` and `g_time`.

### A wide door

The door should open for a player anywhere between 71 and 89. Let the player stand at 75.

### Brackets

What is the difference between `!g_is_open || g_side == 2` and `!(g_is_open || g_side == 2)`? Try it with an open door and the side 1.

## Review

1. When is `a || b` false?
2. How many of the three lines of the chain with `else if` run?
3. Why should the question that is most often no stand first in `&&`?

## Answers

**1.** Yes, no, yes, no, no.

**2.** `if (g_lives == 0 || g_time == 0)`

**3.** One question for each side of the door, and one for the key:

@solution 0x0008_logic/wide

**4.** The `!` belongs only to what stands right behind it. In the first line it turns around `g_is_open`. In the second one it turns around the whole bracket. With an open door and the side 1, both are 0. But with an open door and the side **2**, the first is 1 and the second is 0.

**Review**

1. Only when both are false.
2. Always exactly one.
3. Then the chip can stop after the first question, and that saves time.

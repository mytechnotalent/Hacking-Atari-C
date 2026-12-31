---
key: files
title: More than one file
week: More Than One File: Headers, Modules and the Linker
line: A drawer for everything that belongs together
covers: programs with several C files, header files, include, extern, include guards, and what the linker does
goals:
- split a program into two C files
- write a header
- tell the messages of the compiler from those of the linker
- say what `static` hides
---
The last game of this course has twelve C files. In one single file you would search all day. This week you put things into drawers.

## Three files

| File | What is in it |
| `player.c` | Everything that the player can do. Such a file is a [[module]] |
| `player.h` | A list of what others may use from `player.c`. This is the [[header]] |
| `main.c` | The program. It uses the player |

A header is like the menu of a restaurant. It tells you what you can order. How the kitchen makes it, you do not see, and you do not have to.

@list 0x000d_files/player.h | /** Lives that are left. */ | unsigned char PlayerLose(void);

There are two new things in it. `extern` means: this variable lives in another file, but you may use it. And a line such as `void PlayerInit(void);` has a `;` in place of the brackets. It is only the announcement of the function, its [[prototype]].

## The program

@all

The first and the last line of the header, with `#ifndef` and `#endif`, make sure that the compiler reads the header only once, also if two files ask for it.

## Run it

@see

The player begins with 3 lives and loses one in each round. After the third one, `PlayerLose` gives back 0, and the loop ends.

## From text to cartridge

The compiler works on **one** C file at a time. It knows nothing about the others. That is why it needs the header. At the end another tool puts all pieces together, the [[linker]]:

```plain
main.c   --> compiler --> main.o   --+
                                     +--> linker --> main.bin
player.c --> compiler --> player.o --+
```

The linker gives every piece its address, and fills the rest of the 4,096 bytes. It also adds a small piece that you never wrote, the _startup code_. When the Atari is switched on, it clears the RAM. Then it calls `main`. This is why our variables begin at 0.

To turn text into a cartridge is called [[building]].

## Break it on purpose

First remove the line `#include "player.h"` from `main.c`:

```plain
main.c:16: Error: Call to undeclared function 'PlayerInit'
```

You know this message. The **compiler** does not know the name. Now put the line back, and write the name of the function wrong in `player.c`: `void PlayerInitt(void) {`

```plain
Warning: Unresolved external '_PlayerInit'
```

### What happened

This message is a different one. The compiler was happy, because the header promises a `PlayerInit`. But then the **linker** searched for it in all files, and did not find it. _Unresolved external_ means: somebody has promised this, and nobody has written it.

::: note Remember
_Undeclared_: look at the headers. _Unresolved external_: look for a function that is missing or has another name.
:::

## Hack it

In the cartridge there are no files any more, only bytes. But they still lie together. Give the player 5 lives:

@hack player.c: g_lives = LIVES_START | A9 03 | A9 05

`g_rounds` and `g_lost` are 5 at the end.

## What you learned

- A module is a C file with everything that belongs together.
- The header says what others may use.
- `static` hides a name in its file, and `extern` announces one.
- The compiler works file by file, and the linker puts everything together.
- Names in our modules begin with the name of the module, such as `PlayerLose`.

## Your turn

### Who sees it?

`g_lost` is `static`. What happens if `main.c` writes `g_lost = 0;`?

### Into which drawer?

You write a space shooter. Which modules would you make? Find at least five.

### One life more

Add a function `PlayerGain` that gives the player one more life, but never more than 5. Call it once, right after `PlayerInit`.

## Review

1. What belongs into a header?
2. What does the linker do?
3. What does `extern` mean?
4. Which tool writes _Unresolved external_?

## Answers

**1.** The compiler stops: _Undeclared identifier_. `main.c` cannot see the variable, and that is good. Nobody can change it by mistake.

**2.** For example the ship, the enemies, the shots, the score, the sound and the picture. In {ch:sky-swarm} you will see how we did it.

**3.** The function goes into `player.c`, and its announcement into `player.h`. Now there are 4 lives, so also 4 rounds.

@solution 0x000d_files/gain

**Review**

1. What other files may use: prototypes, constants and `extern` variables.
2. It puts all pieces together, and gives each one its address.
3. The variable lives in another file.
4. The linker.

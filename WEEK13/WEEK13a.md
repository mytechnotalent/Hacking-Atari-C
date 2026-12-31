# Week 13a: Every Line and Every Step in Stella

This is the second notebook of [Week 13](WEEK13.md), *More Than One File: Headers, Modules and the Linker*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 13 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK13-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_rounds`, `$9B` `g_lives`, `$9C` `g_lost`.

## All the code, and every line explained

Here is the **complete** program: 72 lines, in the folder [`0x000d_files`](0x000d_files). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                                   | **This week**          |
| ----------------------------------- | ------------------------------------------------ | ---------------------- |
| [`main.c`](0x000d_files/main.c)     | The main loop. Here the program begins           | new or changed: `main` |
| [`player.c`](0x000d_files/player.c) | The things that a player can do                  | new                    |
| [`player.h`](0x000d_files/player.h) | The names in `player.c` that other files may use | new                    |

#### File: [`main.c`](0x000d_files/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "player.h"

/** Rounds that the player could play. */
static unsigned char g_rounds;

/**
 * @brief Program entry point.
 */
void main(void) {
    PlayerInit();
    g_rounds = 1;
    while (PlayerLose()) {
        ++g_rounds;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "player.h"` | Brings in `player.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `static unsigned char g_rounds;` | The variable `g_rounds`: Rounds that the player could play. It lies in the RAM. Only this file can use it. |
| 15 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 16 | `PlayerInit();` | Calls the function `PlayerInit`: Gets the player ready for a new game. After that, the program goes on here. |
| 17 | `g_rounds = 1;` | Puts `1` into `g_rounds`. `g_rounds`: Rounds that the player could play. |
| 18 | `while (PlayerLose()) {` | Repeats the next part while `PlayerLose()` is true, so not 0. `PlayerLose`: Takes one life away. |
| 19 | `++g_rounds;` | Adds 1 to `g_rounds`. `g_rounds`: Rounds that the player could play. |
| 20 | `}` | The end of the loop, back to its beginning. |
| 21 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 22 | `}` | The end of the loop, back to its beginning. |
| 23 | `}` | The end of the function `main`. |

#### File: [`player.c`](0x000d_files/player.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include "player.h"

/** Lives that are left. */
unsigned char g_lives;
/** Lives that are lost in all games. */
static unsigned char g_lost;

void PlayerInit(void) {
    g_lives = LIVES_START;
}

unsigned char PlayerLose(void) {
    --g_lives;
    ++g_lost;
    return g_lives != 0;
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include "player.h"` | Brings in `player.h`, as if its text stood here. Now this file knows the names in it. |
| 10 | `unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It lies in the RAM. |
| 12 | `static unsigned char g_lost;` | The variable `g_lost`: Lives that are lost in all games. It lies in the RAM. Only this file can use it. |
| 14 | `void PlayerInit(void) {` | The function `PlayerInit` begins here. Gets the player ready for a new game. |
| 15 | `g_lives = LIVES_START;` | Puts `LIVES_START` into `g_lives`. `g_lives`: Lives that are left. `LIVES_START` is `3`: Lives at the start of a game. |
| 16 | `}` | The end of the function `PlayerInit`. |
| 18 | `unsigned char PlayerLose(void) {` | The function `PlayerLose` begins here. Takes one life away. It gives back: 1 if the player can go on, else 0. |
| 19 | `--g_lives;` | Takes 1 away from `g_lives`. `g_lives`: Lives that are left. |
| 20 | `++g_lost;` | Adds 1 to `g_lost`. `g_lost`: Lives that are lost in all games. |
| 21 | `return g_lives != 0;` | Leaves the function and gives back `g_lives != 0`. `g_lives`: Lives that are left. `!=` asks if both sides are different. |
| 22 | `}` | The end of the function `PlayerLose`. |

#### File: [`player.h`](0x000d_files/player.h)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#ifndef PLAYER_H
#define PLAYER_H

/** Lives at the start of a game. */
#define LIVES_START 3

/** Lives that are left. */
extern unsigned char g_lives;

/**
 * @brief Gets the player ready for a new game.
 */
void PlayerInit(void);

/**
 * @brief Takes one life away.
 * @return 1 if the player can go on, else 0.
 */
unsigned char PlayerLose(void);

#endif
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#ifndef PLAYER_H` | Reads the rest of the file only if `PLAYER_H` is not known yet. So nothing is read twice. |
| 8 | `#define PLAYER_H` | Remembers that this file was read. From now on, `PLAYER_H` is known. |
| 11 | `#define LIVES_START 3` | From now on, `LIVES_START` means `3`. Lives at the start of a game. It needs no memory. |
| 14 | `extern unsigned char g_lives;` | The variable `g_lives`: Lives that are left. It is made in another file. This line only says that it exists. |
| 19 | `void PlayerInit(void);` | Says that there is a function `PlayerInit`. Its code is in another file. Gets the player ready for a new game. |
| 25 | `unsigned char PlayerLose(void);` | Says that there is a function `PlayerLose`. Its code is in another file. Takes one life away. It gives back: 1 if the player can go on, else 0. |
| 27 | `#endif` | The end of `#ifndef`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 11, `main.c` line 16: `PlayerInit();`

```text
> stepWhile pc!=f031      frame 0  line 37  cycle 21
F01A  jsr PlayerInit
A=F0  X=00  Y=00  SP=FB  PC=F031
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*1C*F0 16 F0
```

- **What:** Calls the function `PlayerInit`: Gets the player ready for a new game. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `PlayerInit` in `player.c`

#### Step 2 of 11, `player.c` line 15: `g_lives = LIVES_START;`

```text
> stepWhile pc!=f036      frame 0  line 37  cycle 27
F031  lda #$03
F033  sta g_lives
A=03  X=00  Y=00  SP=FB  PC=F036
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*03 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1C F0 16 F0
```

- **What:** Puts `LIVES_START` into `g_lives`. `g_lives`: Lives that are left. `LIVES_START` is `3`: Lives at the start of a game.
- **RAM:** `g_lives` at `$9B` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 3 of 11, `player.c` line 16: `}`

```text
> stepWhile pc!=f01d      frame 0  line 37  cycle 33
F036  rts
A=03  X=00  Y=00  SP=FD  PC=F01D
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 03 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1C F0 16 F0
```

- **What:** The end of the function `PlayerInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 4 of 11, `main.c` line 17: `g_rounds = 1;`

```text
> stepWhile pc!=f022      frame 0  line 37  cycle 39
F01D  lda #$01
F01F  sta g_rounds
A=01  X=00  Y=00  SP=FD  PC=F022
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 03 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 1C F0 16 F0
```

- **What:** Puts `1` into `g_rounds`. `g_rounds`: Rounds that the player could play.
- **RAM:** `g_rounds` at `$9A` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 5 of 11, `main.c` line 18: `while (PlayerLose()) {`

```text
> stepWhile pc!=f037      frame 0  line 37  cycle 48
F022  jmp $f028
F028  jsr PlayerLose
A=01  X=00  Y=00  SP=FB  PC=F037
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 03 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*2A F0 16 F0
```

- **What:** Repeats the next part while `PlayerLose()` is true, so not 0. `PlayerLose`: Takes one life away.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `PlayerLose` in `player.c`

#### Step 6 of 11, `player.c` line 19: `--g_lives;`

```text
> stepWhile pc!=f03a      frame 0  line 37  cycle 54
F037  dec g_lives
A=01  X=00  Y=00  SP=FB  PC=F03A
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01*02 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 2A F0 16 F0
```

- **What:** Takes 1 away from `g_lives`. `g_lives`: Lives that are left.
- **RAM:** `g_lives` at `$9B` was 3 and is now **2**.
- **Picture:** There is no frame yet.

#### Step 7 of 11, `player.c` line 20: `++g_lost;`

```text
> stepWhile pc!=f03d      frame 0  line 37  cycle 60
F03A  inc g_lost
A=01  X=00  Y=00  SP=FB  PC=F03D
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 02*01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 2A F0 16 F0
```

- **What:** Adds 1 to `g_lost`. `g_lost`: Lives that are lost in all games.
- **RAM:** `g_lost` at `$9C` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 8 of 11, `player.c` line 21: `return g_lives != 0;`

```text
> stepWhile pc!=f02b      frame 0  line 38  cycle 4
F03D  lda g_lives
F040  jmp boolne
F070  bne ret1
F078  ldx #$00
F07A  lda #$01
F07C  rts
A=01  X=00  Y=00  SP=FD  PC=F02B
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 02 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 2A F0 16 F0
```

- **What:** Leaves the function and gives back `g_lives != 0`. `g_lives`: Lives that are left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 9 of 11, `main.c` line 18: `while (PlayerLose()) {`

```text
> stepWhile pc!=f025      frame 0  line 38  cycle 9
F02B  tax
F02C  bne $f025
A=01  X=01  Y=00  SP=FD  PC=F025
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 02 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 2A F0 16 F0
```

- **What:** Repeats the next part while `PlayerLose()` is true, so not 0. `PlayerLose`: Takes one life away.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 10 of 11, `main.c` line 19: `++g_rounds;`

```text
> stepWhile pc!=f028      frame 0  line 38  cycle 15
F025  inc g_rounds
A=01  X=01  Y=00  SP=FD  PC=F028
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*02 02 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 2A F0 16 F0
```

- **What:** Adds 1 to `g_rounds`. `g_rounds`: Rounds that the player could play.
- **RAM:** `g_rounds` at `$9A` was 1 and is now **2**.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f02e` to go on.

#### Step 11 of 11, `main.c` line 21: `for (;;) {`

```text
> stepWhile pc!=f02e      frame 0  line 39  cycle 29
F02E  jmp $f02e
A=00  X=00  Y=00  SP=FD  PC=F02E
$80  F0 00 00 00 00 00 00 00   9C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 03 00 03 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 2A F0 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 13](WEEK13.md) | [All weeks](../README.md#syllabus)

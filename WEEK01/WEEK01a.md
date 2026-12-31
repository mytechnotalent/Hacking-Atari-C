# Week 1a: Every Line and Every Step in Stella

This is the second notebook of [Week 1](WEEK01.md), *Hello, Atari C: Three Chips, the Tools and a Blue Screen*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 1 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK01-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: .

## All the code, and every line explained

Here is the **complete** program: 19 lines, in the folder [`0x0001_hello`](0x0001_hello). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week** |
| ------------------------------- | -------------------------------------- | ------------- |
| [`main.c`](0x0001_hello/main.c) | The main loop. Here the program begins | new           |

#### File: [`main.c`](0x0001_hello/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include <atari2600.h>

/** Color of the screen, blue. */
#define MY_COLOR 0x92

/**
 * @brief Program entry point.
 */
void main(void) {
    for (;;) {
        TIA.colubk = MY_COLOR;
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 10 | `#define MY_COLOR 0x92` | From now on, `MY_COLOR` means `0x92`. Color of the screen, blue. It needs no memory. |
| 15 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 16 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 17 | `TIA.colubk = MY_COLOR;` | Puts `MY_COLOR` into `TIA.colubk`. `TIA.colubk` is the color of the background. `MY_COLOR` is `0x92`: Color of the screen, blue. |
| 18 | `}` | The end of the loop, back to its beginning. |
| 19 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 2, `main.c` line 17: `TIA.colubk = MY_COLOR;`

```text
> stepWhile pc!=f01e      frame 0  line 37  cycle 20
F01A  lda #$92
F01C  sta colubk
A=92  X=00  Y=00  SP=FD  PC=F01E
$80  F0 00 00 00 00 00 00 00   4E F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `MY_COLOR` into `TIA.colubk`. `TIA.colubk` is the color of the background. `MY_COLOR` is `0x92`: Color of the screen, blue.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$92`.
- **Picture:** There is no frame yet.

#### Step 2 of 2, `main.c` line 18: `}`

```text
> stepWhile pc!=f01c      frame 0  line 37  cycle 23
F01E  jmp $f01c
A=92  X=00  Y=00  SP=FD  PC=F01C
$80  F0 00 00 00 00 00 00 00   4E F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 1](WEEK01.md) | [All weeks](../README.md#syllabus)

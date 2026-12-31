# Week 2a: Every Line and Every Step in Stella

This is the second notebook of [Week 2](WEEK02.md), *One Step After the Other: main, Lines and the Debugger*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 2 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK02-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_step`.

## All the code, and every line explained

Here is the **complete** program: 19 lines, in the folder [`0x0002_steps`](0x0002_steps). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0002_steps/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0002_steps/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Number of the step that ran last. */
static unsigned char g_step;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_step = 1;
    g_step = 2;
    g_step = 3;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_step;` | The variable `g_step`: Number of the step that ran last. It lies in the RAM. Only this file can use it. |
| 13 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 14 | `g_step = 1;` | Puts `1` into `g_step`. `g_step`: Number of the step that ran last. |
| 15 | `g_step = 2;` | Puts `2` into `g_step`. `g_step`: Number of the step that ran last. |
| 16 | `g_step = 3;` | Puts `3` into `g_step`. `g_step`: Number of the step that ran last. |
| 17 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 18 | `}` | The end of the loop, back to its beginning. |
| 19 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 4, `main.c` line 14: `g_step = 1;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$01
F01C  sta g_step
A=01  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   59 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `1` into `g_step`. `g_step`: Number of the step that ran last.
- **RAM:** `g_step` at `$9A` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 2 of 4, `main.c` line 15: `g_step = 2;`

```text
> stepWhile pc!=f024      frame 0  line 37  cycle 27
F01F  lda #$02
F021  sta g_step
A=02  X=00  Y=00  SP=FD  PC=F024
$80  F0 00 00 00 00 00 00 00   59 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*02 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `2` into `g_step`. `g_step`: Number of the step that ran last.
- **RAM:** `g_step` at `$9A` was 1 and is now **2**.
- **Picture:** There is no frame yet.

#### Step 3 of 4, `main.c` line 16: `g_step = 3;`

```text
> stepWhile pc!=f029      frame 0  line 37  cycle 33
F024  lda #$03
F026  sta g_step
A=03  X=00  Y=00  SP=FD  PC=F029
$80  F0 00 00 00 00 00 00 00   59 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*03 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `3` into `g_step`. `g_step`: Number of the step that ran last.
- **RAM:** `g_step` at `$9A` was 2 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 4 of 4, `main.c` line 17: `for (;;) {`

```text
> stepWhile pc!=f029      frame 0  line 37  cycle 36
F029  jmp $f029
A=03  X=00  Y=00  SP=FD  PC=F029
$80  F0 00 00 00 00 00 00 00   59 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 03 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 2](WEEK02.md) | [All weeks](../README.md#syllabus)

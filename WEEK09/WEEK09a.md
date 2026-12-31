# Week 9a: Every Line and Every Step in Stella

This is the second notebook of [Week 9](WEEK09.md), *Again and Again: Loops with for and while*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 9 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK09-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_round`, `$9B` `g_sum`, `$9C` `g_double`.

## All the code, and every line explained

Here is the **complete** program: 28 lines, in the folder [`0x0009_loops`](0x0009_loops). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0009_loops/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0009_loops/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Counts the rounds. */
static unsigned char g_round;
/** All numbers from 1 to 10 together. */
static unsigned char g_sum;
/** A number that doubles in each round. */
static unsigned char g_double;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_sum = 0;
    for (g_round = 1; g_round <= 10; ++g_round) {
        g_sum += g_round;
    }
    g_double = 1;
    while (g_double < 100) {
        g_double += g_double;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_round;` | The variable `g_round`: Counts the rounds. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_sum;` | The variable `g_sum`: All numbers from 1 to 10 together. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_double;` | The variable `g_double`: A number that doubles in each round. It lies in the RAM. Only this file can use it. |
| 17 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 18 | `g_sum = 0;` | Puts `0` into `g_sum`. `g_sum`: All numbers from 1 to 10 together. |
| 19 | `for (g_round = 1; g_round <= 10; ++g_round) {` | A loop. It begins with `g_round = 1`. It goes on while `g_round <= 10` is true, and does `++g_round` after each round. `g_round`: Counts the rounds. `<=` means: smaller, or the same. |
| 20 | `g_sum += g_round;` | Adds `g_round` to `g_sum`. `g_sum`: All numbers from 1 to 10 together. `g_round`: Counts the rounds. |
| 21 | `}` | The end of the loop, back to its beginning. |
| 22 | `g_double = 1;` | Puts `1` into `g_double`. `g_double`: A number that doubles in each round. |
| 23 | `while (g_double < 100) {` | Repeats the next part while `g_double < 100` is true, so not 0. `g_double`: A number that doubles in each round. |
| 24 | `g_double += g_double;` | Adds `g_double` to `g_double`. `g_double`: A number that doubles in each round. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 27 | `}` | The end of the loop, back to its beginning. |
| 28 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 10, `main.c` line 18: `g_sum = 0;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$00
F01C  sta g_sum
A=00  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `g_sum`. `g_sum`: All numbers from 1 to 10 together.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 2 of 10, `main.c` line 19: `for (g_round = 1; g_round <= 10; ++g_round) {`

```text
> stepWhile pc!=f02b      frame 0  line 37  cycle 35
F01F  lda #$01
F021  sta g_round
F024  lda g_round
F027  cmp #$0b
F029  bcs $f038
A=01  X=00  Y=00  SP=FD  PC=F02B
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** A loop. It begins with `g_round = 1`. It goes on while `g_round <= 10` is true, and does `++g_round` after each round. `g_round`: Counts the rounds.
- **RAM:** `g_round` at `$9A` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 3 of 10, `main.c` line 20: `g_sum += g_round;`

```text
> stepWhile pc!=f032      frame 0  line 37  cycle 45
F02B  clc
F02C  adc g_sum
F02F  sta g_sum
A=01  X=00  Y=00  SP=FD  PC=F032
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01*01 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `g_round` to `g_sum`. `g_sum`: All numbers from 1 to 10 together. `g_round`: Counts the rounds.
- **RAM:** `g_sum` at `$9B` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 4 of 10, `main.c` line 19: `for (g_round = 1; g_round <= 10; ++g_round) {`

```text
> stepWhile pc!=f02b      frame 0  line 37  cycle 62
F032  inc g_round
F035  jmp $f024
F024  lda g_round
F027  cmp #$0b
F029  bcs $f038
A=02  X=00  Y=00  SP=FD  PC=F02B
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*02 01 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** A loop. It begins with `g_round = 1`. It goes on while `g_round <= 10` is true, and does `++g_round` after each round. `g_round`: Counts the rounds.
- **RAM:** `g_round` at `$9A` was 1 and is now **2**.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f038` to go on.

#### Step 5 of 10, `main.c` line 22: `g_double = 1;`

```text
> stepWhile pc!=f03a      frame 0  line 41  cycle 4
F038  lda #$01
A=01  X=00  Y=00  SP=FD  PC=F03A
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 37 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `1` into `g_double`. `g_double`: A number that doubles in each round.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 6 of 10, `main.c` line 23: `while (g_double < 100) {`

```text
> stepWhile pc!=f044      frame 0  line 41  cycle 7
F03A  jmp $f044
A=01  X=00  Y=00  SP=FD  PC=F044
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 37 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part while `g_double < 100` is true, so not 0. `g_double`: A number that doubles in each round.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 10, `main.c` line 24: `g_double += g_double;`

```text
> stepWhile pc!=f047      frame 0  line 41  cycle 11
F044  sta g_double
A=01  X=00  Y=00  SP=FD  PC=F047
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 37*01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `g_double` to `g_double`. `g_double`: A number that doubles in each round.
- **RAM:** `g_double` at `$9C` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 8 of 10, `main.c` line 23: `while (g_double < 100) {`

```text
> stepWhile pc!=f03d      frame 0  line 41  cycle 16
F047  cmp #$64
F049  bcc $f03d
A=01  X=00  Y=00  SP=FD  PC=F03D
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 37 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part while `g_double < 100` is true, so not 0. `g_double`: A number that doubles in each round.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 9 of 10, `main.c` line 24: `g_double += g_double;`

```text
> stepWhile pc!=f047      frame 0  line 41  cycle 30
F03D  lda g_double
F040  clc
F041  adc g_double
F044  sta g_double
A=02  X=00  Y=00  SP=FD  PC=F047
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 37*02 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `g_double` to `g_double`. `g_double`: A number that doubles in each round.
- **RAM:** `g_double` at `$9C` was 1 and is now **2**.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f04b` to go on.

#### Step 10 of 10, `main.c` line 26: `for (;;) {`

```text
> stepWhile pc!=f04b      frame 0  line 42  cycle 72
F04B  jmp $f04b
A=80  X=00  Y=00  SP=FD  PC=F04B
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 0B 37 80 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 9](WEEK09.md) | [All weeks](../README.md#syllabus)

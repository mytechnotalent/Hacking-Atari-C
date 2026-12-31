# Week 6a: Every Line and Every Step in Stella

This is the second notebook of [Week 6](WEEK06.md), *Big Numbers and Cold Numbers: int and signed char*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 6 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK06-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_big`, `$9C` `g_low`, `$9D` `g_high`, `$9E` `g_cold`.

## All the code, and every line explained

Here is the **complete** program: 28 lines, in the folder [`0x0006_sizes`](0x0006_sizes). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0006_sizes/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0006_sizes/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** A number with two bytes. */
static unsigned int g_big;
/** The lower byte of the big number. */
static unsigned char g_low;
/** The upper byte of the big number. */
static unsigned char g_high;
/** A number that can be below zero. */
static signed char g_cold;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_big = 250;
    g_big += 50;
    g_low = g_big;
    g_high = g_big >> 8;
    g_cold = 2;
    g_cold -= 5;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned int g_big;` | The variable `g_big`: A number with two bytes. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_low;` | The variable `g_low`: The lower byte of the big number. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_high;` | The variable `g_high`: The upper byte of the big number. It lies in the RAM. Only this file can use it. |
| 14 | `static signed char g_cold;` | The variable `g_cold`: A number that can be below zero. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_big = 250;` | Puts `250` into `g_big`. `g_big`: A number with two bytes. |
| 21 | `g_big += 50;` | Adds `50` to `g_big`. `g_big`: A number with two bytes. |
| 22 | `g_low = g_big;` | Puts `g_big` into `g_low`. `g_low`: The lower byte of the big number. `g_big`: A number with two bytes. |
| 23 | `g_high = g_big >> 8;` | Puts `g_big >> 8` into `g_high`. `g_high`: The upper byte of the big number. `g_big`: A number with two bytes. `>> 8` moves all bits 8 to the right. That divides by 256. |
| 24 | `g_cold = 2;` | Puts `2` into `g_cold`. `g_cold`: A number that can be below zero. |
| 25 | `g_cold -= 5;` | Takes `5` away from `g_cold`. `g_cold`: A number that can be below zero. |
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

#### Step 1 of 7, `main.c` line 20: `g_big = 250;`

```text
> stepWhile pc!=f024      frame 0  line 37  cycle 27
F01A  ldx #$00
F01C  lda #$fa
F01E  sta g_big
F021  stx g_big+1
A=FA  X=00  Y=00  SP=FD  PC=F024
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*FA 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `250` into `g_big`. `g_big`: A number with two bytes.
- **RAM:** `g_big` at `$9A` was 0 and is now **250**.
- **Picture:** There is no frame yet.

#### Step 2 of 7, `main.c` line 21: `g_big += 50;`

```text
> stepWhile pc!=f032      frame 0  line 37  cycle 47
F024  lda #$32
F026  clc
F027  adc g_big
F02A  sta g_big
F02D  bcc $f032
F02F  inc g_big+1
A=2C  X=00  Y=00  SP=FD  PC=F032
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*2C*01 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `50` to `g_big`. `g_big`: A number with two bytes.
- **RAM:** `g_big` at `$9A` was 250 and is now **44**. `g_big[1]` at `$9B` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 3 of 7, `main.c` line 22: `g_low = g_big;`

```text
> stepWhile pc!=f038      frame 0  line 37  cycle 55
F032  lda g_big
F035  sta g_low
A=2C  X=00  Y=00  SP=FD  PC=F038
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2C 01*2C 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_big` into `g_low`. `g_low`: The lower byte of the big number. `g_big`: A number with two bytes.
- **RAM:** `g_low` at `$9C` was 0 and is now **44**.
- **Picture:** There is no frame yet.

#### Step 4 of 7, `main.c` line 23: `g_high = g_big >> 8;`

```text
> stepWhile pc!=f03e      frame 0  line 37  cycle 63
F038  lda g_big+1
F03B  sta g_high
A=01  X=00  Y=00  SP=FD  PC=F03E
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2C 01 2C*01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_big >> 8` into `g_high`. `g_high`: The upper byte of the big number. `g_big`: A number with two bytes.
- **RAM:** `g_high` at `$9D` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 5 of 7, `main.c` line 24: `g_cold = 2;`

```text
> stepWhile pc!=f043      frame 0  line 37  cycle 69
F03E  lda #$02
F040  sta g_cold
A=02  X=00  Y=00  SP=FD  PC=F043
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2C 01 2C 01*02 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `2` into `g_cold`. `g_cold`: A number that can be below zero.
- **RAM:** `g_cold` at `$9E` was 0 and is now **2**.
- **Picture:** There is no frame yet.

#### Step 6 of 7, `main.c` line 25: `g_cold -= 5;`

```text
> stepWhile pc!=f04b      frame 0  line 38  cycle 3
F043  sec
F044  sbc #$05
F046  sta g_cold
F049  bpl $f049
A=FD  X=00  Y=00  SP=FD  PC=F04B
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2C 01 2C 01*FD 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Takes `5` away from `g_cold`. `g_cold`: A number that can be below zero.
- **RAM:** `g_cold` at `$9E` was 2 and is now **253**.
- **Picture:** There is no frame yet.

#### Step 7 of 7, `main.c` line 26: `for (;;) {`

```text
> stepWhile pc!=f04b      frame 0  line 38  cycle 6
F04B  jmp $f04b
A=FD  X=00  Y=00  SP=FD  PC=F04B
$80  F0 00 00 00 00 00 00 00   7B F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2C 01 2C 01 FD 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 6](WEEK06.md) | [All weeks](../README.md#syllabus)

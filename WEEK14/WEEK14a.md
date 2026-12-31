# Week 14a: Every Line and Every Step in Stella

This is the second notebook of [Week 14](WEEK14.md), *What the Compiler Makes: Every Line Has a Price*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 14 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK14-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_number`, `$9B` `g_slow`, `$9C` `g_fast`, `$9D` `g_slow_time`, `$9E` `g_fast_time`.

## All the code, and every line explained

Here is the **complete** program: 47 lines, in the folder [`0x000e_compiler`](0x000e_compiler). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                           | **What it is**                         | **This week**                                |
| ---------------------------------- | -------------------------------------- | -------------------------------------------- |
| [`main.c`](0x000e_compiler/main.c) | The main loop. Here the program begins | new or changed: `SlowWay`, `FastWay`, `main` |

#### File: [`main.c`](0x000e_compiler/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

#include <atari2600.h>

/** Number that is multiplied. */
unsigned char g_number;
/** The result of the slow way. */
unsigned char g_slow;
/** The result of the fast way. */
unsigned char g_fast;
/** Time of the slow way. 1 is 8 cycles. */
unsigned char g_slow_time;
/** Time of the fast way. 1 is 8 cycles. */
unsigned char g_fast_time;

/**
 * @brief Multiplies with the sign for times.
 */
void SlowWay(void) {
    RIOT.tim8t = 255;
    g_slow = g_number * g_number;
    g_slow_time = 255 - RIOT.intim;
}

/**
 * @brief Moves the bits and adds. This only works for 9.
 */
void FastWay(void) {
    RIOT.tim8t = 255;
    g_fast = (g_number << 3) + g_number;
    g_fast_time = 255 - RIOT.intim;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_number = 9;
    SlowWay();
    FastWay();
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 7 | `#include <atari2600.h>` | Brings in the names of the chips, such as `TIA.colubk` and `RIOT.swcha`. This file belongs to cc65. |
| 10 | `unsigned char g_number;` | The variable `g_number`: Number that is multiplied. It lies in the RAM. |
| 12 | `unsigned char g_slow;` | The variable `g_slow`: The result of the slow way. It lies in the RAM. |
| 14 | `unsigned char g_fast;` | The variable `g_fast`: The result of the fast way. It lies in the RAM. |
| 16 | `unsigned char g_slow_time;` | The variable `g_slow_time`: Time of the slow way. It lies in the RAM. |
| 18 | `unsigned char g_fast_time;` | The variable `g_fast_time`: Time of the fast way. It lies in the RAM. |
| 23 | `void SlowWay(void) {` | The function `SlowWay` begins here. Multiplies with the sign for times. |
| 24 | `RIOT.tim8t = 255;` | Puts `255` into `RIOT.tim8t`. |
| 25 | `g_slow = g_number * g_number;` | Puts `g_number * g_number` into `g_slow`. `g_slow`: The result of the slow way. `g_number`: Number that is multiplied. |
| 26 | `g_slow_time = 255 - RIOT.intim;` | Puts `255 - RIOT.intim` into `g_slow_time`. `RIOT.intim` has the time that is left. `g_slow_time`: Time of the slow way. |
| 27 | `}` | The end of the function `SlowWay`. |
| 32 | `void FastWay(void) {` | The function `FastWay` begins here. Moves the bits and adds. |
| 33 | `RIOT.tim8t = 255;` | Puts `255` into `RIOT.tim8t`. |
| 34 | `g_fast = (g_number << 3) + g_number;` | Puts `(g_number << 3) + g_number` into `g_fast`. `g_fast`: The result of the fast way. `g_number`: Number that is multiplied. `<< 3` moves all bits 3 to the left. That multiplies by 8. |
| 35 | `g_fast_time = 255 - RIOT.intim;` | Puts `255 - RIOT.intim` into `g_fast_time`. `RIOT.intim` has the time that is left. `g_fast_time`: Time of the fast way. |
| 36 | `}` | The end of the function `FastWay`. |
| 41 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 42 | `g_number = 9;` | Puts `9` into `g_number`. `g_number`: Number that is multiplied. |
| 43 | `SlowWay();` | Calls the function `SlowWay`: Multiplies with the sign for times. After that, the program goes on here. |
| 44 | `FastWay();` | Calls the function `FastWay`: Moves the bits and adds. After that, the program goes on here. |
| 45 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 46 | `}` | The end of the loop, back to its beginning. |
| 47 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f054  main
```

### `main` in `main.c`

#### Step 1 of 12, `main.c` line 42: `g_number = 9;`

```text
> stepWhile pc!=f059      frame 0  line 37  cycle 21
F054  lda #$09
F056  sta g_number
A=09  X=00  Y=00  SP=FD  PC=F059
$80  F0 00 00 00 00 00 00 00   07 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*09 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `9` into `g_number`. `g_number`: Number that is multiplied.
- **RAM:** `g_number` at `$9A` was 0 and is now **9**.
- **Picture:** There is no frame yet.

#### Step 2 of 12, `main.c` line 43: `SlowWay();`

```text
> stepWhile pc!=f01a      frame 0  line 37  cycle 27
F059  jsr SlowWay
A=09  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   07 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 09 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*5B*F0 16 F0
```

- **What:** Calls the function `SlowWay`: Multiplies with the sign for times. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `SlowWay` in `main.c`

#### Step 3 of 12, `main.c` line 24: `RIOT.tim8t = 255;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 33
F01A  lda #$ff
F01C  sta $0295
A=FF  X=00  Y=00  SP=FB  PC=F01F
$80  F0 00 00 00 00 00 00 00   07 F1 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 09 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 5B F0 16 F0
```

- **What:** Puts `255` into `RIOT.tim8t`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 4 of 12, `main.c` line 25: `g_slow = g_number * g_number;`

```text
> stepWhile pc!=f02e      frame 0  line 41  cycle 4
F01F  lda g_number
F022  jsr pusha0
F0EF  ldx #$00
F0F1  pha
F0F2  lda c_sp
F0F4  sec
F0F5  sbc #$02
F0F7  sta c_sp
F0F9  bcs $f0fd
F0FD  ldy #$01
F0FF  txa
F100  sta (c_sp),y
... and 36 more instructions
A=51  X=00  Y=00  SP=FB  PC=F02E
$80  F0 00 00 00 00 00 00 00  *09*00 9A 00 00 00*51 00   00 00 00 00 00 00 00 00   00 00 09*51 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00*09 00   00 00 00 00 00 00 00 00  *A9*F0*2A*F0 5B F0 16 F0
```

- **What:** Puts `g_number * g_number` into `g_slow`. `g_slow`: The result of the slow way. `g_number`: Number that is multiplied.
- **RAM:** `ptr1` at `$88` was 7 and is now **9**. `ptr4` at `$8E` was 0 and is now **81**. `g_slow` at `$9B` was 0 and is now **81**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 5 of 12, `main.c` line 26: `g_slow_time = 255 - RIOT.intim;`

```text
> stepWhile pc!=f037      frame 0  line 41  cycle 16
F02E  lda #$ff
F030  sec
F031  sbc $0284
F034  sta g_slow_time
A=24  X=00  Y=00  SP=FB  PC=F037
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 00*24 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5B F0 16 F0
```

- **What:** Puts `255 - RIOT.intim` into `g_slow_time`. `RIOT.intim` has the time that is left. `g_slow_time`: Time of the slow way.
- **RAM:** `g_slow_time` at `$9D` was 0 and is now **36**.
- **Picture:** There is no frame yet.

#### Step 6 of 12, `main.c` line 27: `}`

```text
> stepWhile pc!=f05c      frame 0  line 41  cycle 22
F037  rts
A=24  X=00  Y=00  SP=FD  PC=F05C
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 00 24 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5B F0 16 F0
```

- **What:** The end of the function `SlowWay`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 12, `main.c` line 44: `FastWay();`

```text
> stepWhile pc!=f038      frame 0  line 41  cycle 28
F05C  jsr FastWay
A=24  X=00  Y=00  SP=FB  PC=F038
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 00 24 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0*5E F0 16 F0
```

- **What:** Calls the function `FastWay`: Moves the bits and adds. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `FastWay` in `main.c`

#### Step 8 of 12, `main.c` line 33: `RIOT.tim8t = 255;`

```text
> stepWhile pc!=f03d      frame 0  line 41  cycle 34
F038  lda #$ff
F03A  sta $0295
A=FF  X=00  Y=00  SP=FB  PC=F03D
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 00 24 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5E F0 16 F0
```

- **What:** Puts `255` into `RIOT.tim8t`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 9 of 12, `main.c` line 34: `g_fast = (g_number << 3) + g_number;`

```text
> stepWhile pc!=f04a      frame 0  line 41  cycle 54
F03D  lda g_number
F040  asl a
F041  asl a
F042  asl a
F043  clc
F044  adc g_number
F047  sta g_fast
A=51  X=00  Y=00  SP=FB  PC=F04A
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51*51 24 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5E F0 16 F0
```

- **What:** Puts `(g_number << 3) + g_number` into `g_fast`. `g_fast`: The result of the fast way. `g_number`: Number that is multiplied.
- **RAM:** `g_fast` at `$9C` was 0 and is now **81**.
- **Picture:** There is no frame yet.

#### Step 10 of 12, `main.c` line 35: `g_fast_time = 255 - RIOT.intim;`

```text
> stepWhile pc!=f053      frame 0  line 41  cycle 66
F04A  lda #$ff
F04C  sec
F04D  sbc $0284
F050  sta g_fast_time
A=04  X=00  Y=00  SP=FB  PC=F053
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 51 24*04 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5E F0 16 F0
```

- **What:** Puts `255 - RIOT.intim` into `g_fast_time`. `RIOT.intim` has the time that is left. `g_fast_time`: Time of the fast way.
- **RAM:** `g_fast_time` at `$9E` was 0 and is now **4**.
- **Picture:** There is no frame yet.

#### Step 11 of 12, `main.c` line 36: `}`

```text
> stepWhile pc!=f05f      frame 0  line 41  cycle 72
F053  rts
A=04  X=00  Y=00  SP=FD  PC=F05F
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 51 24 04 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5E F0 16 F0
```

- **What:** The end of the function `FastWay`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 12 of 12, `main.c` line 45: `for (;;) {`

```text
> stepWhile pc!=f05f      frame 0  line 41  cycle 75
F05F  jmp $f05f
A=04  X=00  Y=00  SP=FD  PC=F05F
$80  F0 00 00 00 00 00 00 00   09 00 9A 00 00 00 51 00   00 00 00 00 00 00 00 00   00 00 09 51 51 24 04 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 09 00   00 00 00 00 00 00 00 00   A9 F0 2A F0 5E F0 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 14](WEEK14.md) | [All weeks](../README.md#syllabus)

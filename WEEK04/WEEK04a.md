# Week 4a: Every Line and Every Step in Stella

This is the second notebook of [Week 4](WEEK04.md), *Counting Like a Computer: Bits, Bytes and Hex*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 4 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK04-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_normal`, `$9B` `g_hex`, `$9C` `g_biggest`, `$9D` `g_one_bit`.

## All the code, and every line explained

Here is the **complete** program: 26 lines, in the folder [`0x0004_bytes`](0x0004_bytes). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0004_bytes/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0004_bytes/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** A number with normal digits. */
static unsigned char g_normal;
/** The same number with hex digits. */
static unsigned char g_hex;
/** The biggest number that fits into one byte. */
static unsigned char g_biggest;
/** A number with only one bit that is 1. */
static unsigned char g_one_bit;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_normal = 42;
    g_hex = 0x2A;
    g_biggest = 255;
    g_one_bit = 128;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_normal;` | The variable `g_normal`: A number with normal digits. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_hex;` | The variable `g_hex`: The same number with hex digits. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_biggest;` | The variable `g_biggest`: The biggest number that fits into one byte. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_one_bit;` | The variable `g_one_bit`: A number with only one bit that is 1. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_normal = 42;` | Puts `42` into `g_normal`. `g_normal`: A number with normal digits. |
| 21 | `g_hex = 0x2A;` | Puts `0x2A` into `g_hex`. `g_hex`: The same number with hex digits. |
| 22 | `g_biggest = 255;` | Puts `255` into `g_biggest`. `g_biggest`: The biggest number that fits into one byte. |
| 23 | `g_one_bit = 128;` | Puts `128` into `g_one_bit`. `g_one_bit`: A number with only one bit that is 1. |
| 24 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 5, `main.c` line 20: `g_normal = 42;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$2a
F01C  sta g_normal
A=2A  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*2A 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `42` into `g_normal`. `g_normal`: A number with normal digits.
- **RAM:** `g_normal` at `$9A` was 0 and is now **42**.
- **Picture:** There is no frame yet.

#### Step 2 of 5, `main.c` line 21: `g_hex = 0x2A;`

```text
> stepWhile pc!=f022      frame 0  line 37  cycle 25
F01F  sta g_hex
A=2A  X=00  Y=00  SP=FD  PC=F022
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2A*2A 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0x2A` into `g_hex`. `g_hex`: The same number with hex digits.
- **RAM:** `g_hex` at `$9B` was 0 and is now **42**.
- **Picture:** There is no frame yet.

#### Step 3 of 5, `main.c` line 22: `g_biggest = 255;`

```text
> stepWhile pc!=f027      frame 0  line 37  cycle 31
F022  lda #$ff
F024  sta g_biggest
A=FF  X=00  Y=00  SP=FD  PC=F027
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2A 2A*FF 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `255` into `g_biggest`. `g_biggest`: The biggest number that fits into one byte.
- **RAM:** `g_biggest` at `$9C` was 0 and is now **255**.
- **Picture:** There is no frame yet.

#### Step 4 of 5, `main.c` line 23: `g_one_bit = 128;`

```text
> stepWhile pc!=f02c      frame 0  line 37  cycle 37
F027  lda #$80
F029  sta g_one_bit
A=80  X=00  Y=00  SP=FD  PC=F02C
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2A 2A FF*80 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `128` into `g_one_bit`. `g_one_bit`: A number with only one bit that is 1.
- **RAM:** `g_one_bit` at `$9D` was 0 and is now **128**.
- **Picture:** There is no frame yet.

#### Step 5 of 5, `main.c` line 24: `for (;;) {`

```text
> stepWhile pc!=f02c      frame 0  line 37  cycle 40
F02C  jmp $f02c
A=80  X=00  Y=00  SP=FD  PC=F02C
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 2A 2A FF 80 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 4](WEEK04.md) | [All weeks](../README.md#syllabus)

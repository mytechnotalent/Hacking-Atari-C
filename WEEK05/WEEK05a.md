# Week 5a: Every Line and Every Step in Stella

This is the second notebook of [Week 5](WEEK05.md), *Plus and Minus: Adding, Counting and the Edge of a Byte*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 5 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK05-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_score`, `$9B` `g_lives`, `$9C` `g_over`, `$9D` `g_under`.

## All the code, and every line explained

Here is the **complete** program: 31 lines, in the folder [`0x0005_math`](0x0005_math). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                       | **What it is**                         | **This week**          |
| ------------------------------ | -------------------------------------- | ---------------------- |
| [`main.c`](0x0005_math/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0005_math/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Points of the player. */
static unsigned char g_score;
/** Lives of the player. */
static unsigned char g_lives;
/** A number that gets too big. */
static unsigned char g_over;
/** A number that gets too small. */
static unsigned char g_under;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_score = 5 + 3;
    g_score = g_score + 10;
    g_score += 10;
    g_lives = 3;
    --g_lives;
    g_over = 250;
    g_over += 10;
    g_under = 3;
    g_under -= 5;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_score;` | The variable `g_score`: Points of the player. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_lives;` | The variable `g_lives`: Lives of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_over;` | The variable `g_over`: A number that gets too big. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_under;` | The variable `g_under`: A number that gets too small. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_score = 5 + 3;` | Puts `5 + 3` into `g_score`. `g_score`: Points of the player. |
| 21 | `g_score = g_score + 10;` | Puts `g_score + 10` into `g_score`. `g_score`: Points of the player. |
| 22 | `g_score += 10;` | Adds `10` to `g_score`. `g_score`: Points of the player. |
| 23 | `g_lives = 3;` | Puts `3` into `g_lives`. `g_lives`: Lives of the player. |
| 24 | `--g_lives;` | Takes 1 away from `g_lives`. `g_lives`: Lives of the player. |
| 25 | `g_over = 250;` | Puts `250` into `g_over`. `g_over`: A number that gets too big. |
| 26 | `g_over += 10;` | Adds `10` to `g_over`. `g_over`: A number that gets too big. |
| 27 | `g_under = 3;` | Puts `3` into `g_under`. `g_under`: A number that gets too small. |
| 28 | `g_under -= 5;` | Takes `5` away from `g_under`. `g_under`: A number that gets too small. |
| 29 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 30 | `}` | The end of the loop, back to its beginning. |
| 31 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 10, `main.c` line 20: `g_score = 5 + 3;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$08
F01C  sta g_score
A=08  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `5 + 3` into `g_score`. `g_score`: Points of the player.
- **RAM:** `g_score` at `$9A` was 0 and is now **8**.
- **Picture:** There is no frame yet.

#### Step 2 of 10, `main.c` line 21: `g_score = g_score + 10;`

```text
> stepWhile pc!=f025      frame 0  line 37  cycle 29
F01F  clc
F020  adc #$0a
F022  sta g_score
A=12  X=00  Y=00  SP=FD  PC=F025
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*12 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_score + 10` into `g_score`. `g_score`: Points of the player.
- **RAM:** `g_score` at `$9A` was 8 and is now **18**.
- **Picture:** There is no frame yet.

#### Step 3 of 10, `main.c` line 22: `g_score += 10;`

```text
> stepWhile pc!=f02e      frame 0  line 37  cycle 41
F025  lda #$0a
F027  clc
F028  adc g_score
F02B  sta g_score
A=1C  X=00  Y=00  SP=FD  PC=F02E
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*1C 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `10` to `g_score`. `g_score`: Points of the player.
- **RAM:** `g_score` at `$9A` was 18 and is now **28**.
- **Picture:** There is no frame yet.

#### Step 4 of 10, `main.c` line 23: `g_lives = 3;`

```text
> stepWhile pc!=f033      frame 0  line 37  cycle 47
F02E  lda #$03
F030  sta g_lives
A=03  X=00  Y=00  SP=FD  PC=F033
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C*03 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `3` into `g_lives`. `g_lives`: Lives of the player.
- **RAM:** `g_lives` at `$9B` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 5 of 10, `main.c` line 24: `--g_lives;`

```text
> stepWhile pc!=f036      frame 0  line 37  cycle 53
F033  dec g_lives
A=03  X=00  Y=00  SP=FD  PC=F036
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C*02 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Takes 1 away from `g_lives`. `g_lives`: Lives of the player.
- **RAM:** `g_lives` at `$9B` was 3 and is now **2**.
- **Picture:** There is no frame yet.

#### Step 6 of 10, `main.c` line 25: `g_over = 250;`

```text
> stepWhile pc!=f03b      frame 0  line 37  cycle 59
F036  lda #$fa
F038  sta g_over
A=FA  X=00  Y=00  SP=FD  PC=F03B
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C 02*FA 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `250` into `g_over`. `g_over`: A number that gets too big.
- **RAM:** `g_over` at `$9C` was 0 and is now **250**.
- **Picture:** There is no frame yet.

#### Step 7 of 10, `main.c` line 26: `g_over += 10;`

```text
> stepWhile pc!=f044      frame 0  line 37  cycle 71
F03B  lda #$0a
F03D  clc
F03E  adc g_over
F041  sta g_over
A=04  X=00  Y=00  SP=FD  PC=F044
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C 02*04 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `10` to `g_over`. `g_over`: A number that gets too big.
- **RAM:** `g_over` at `$9C` was 250 and is now **4**.
- **Picture:** There is no frame yet.

#### Step 8 of 10, `main.c` line 27: `g_under = 3;`

```text
> stepWhile pc!=f049      frame 0  line 38  cycle 1
F044  lda #$03
F046  sta g_under
A=03  X=00  Y=00  SP=FD  PC=F049
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C 02 04*03 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `3` into `g_under`. `g_under`: A number that gets too small.
- **RAM:** `g_under` at `$9D` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 9 of 10, `main.c` line 28: `g_under -= 5;`

```text
> stepWhile pc!=f04f      frame 0  line 38  cycle 9
F049  sec
F04A  sbc #$05
F04C  sta g_under
A=FE  X=00  Y=00  SP=FD  PC=F04F
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C 02 04*FE 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Takes `5` away from `g_under`. `g_under`: A number that gets too small.
- **RAM:** `g_under` at `$9D` was 3 and is now **254**.
- **Picture:** There is no frame yet.

#### Step 10 of 10, `main.c` line 29: `for (;;) {`

```text
> stepWhile pc!=f04f      frame 0  line 38  cycle 12
F04F  jmp $f04f
A=FE  X=00  Y=00  SP=FD  PC=F04F
$80  F0 00 00 00 00 00 00 00   7F F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C 02 04 FE 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 5](WEEK05.md) | [All weeks](../README.md#syllabus)

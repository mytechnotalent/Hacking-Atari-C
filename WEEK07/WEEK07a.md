# Week 7a: Every Line and Every Step in Stella

This is the second notebook of [Week 7](WEEK07.md), *Asking Questions: if, else and Comparing Numbers*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 7 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK07-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_lives`, `$9B` `g_score`, `$9C` `g_best`, `$9D` `g_is_over`.

## All the code, and every line explained

Here is the **complete** program: 33 lines, in the folder [`0x0007_questions`](0x0007_questions). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                         | **This week**          |
| ----------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0007_questions/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0007_questions/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Lives of the player. */
static unsigned char g_lives;
/** Points of the player. */
static unsigned char g_score;
/** The best points so far. */
static unsigned char g_best;
/** 1 if the game is over, else 0. */
static unsigned char g_is_over;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 0;
    g_score = 70;
    g_best = 50;
    if (g_lives == 0)
        g_is_over = 1;
    else
        g_is_over = 0;
    if (g_score > g_best) {
        g_best = g_score;
        g_score = 0;
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_lives;` | The variable `g_lives`: Lives of the player. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_score;` | The variable `g_score`: Points of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_best;` | The variable `g_best`: The best points so far. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_is_over;` | The variable `g_is_over`: 1 if the game is over, else 0. It lies in the RAM. Only this file can use it. |
| 19 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 20 | `g_lives = 0;` | Puts `0` into `g_lives`. `g_lives`: Lives of the player. |
| 21 | `g_score = 70;` | Puts `70` into `g_score`. `g_score`: Points of the player. |
| 22 | `g_best = 50;` | Puts `50` into `g_best`. `g_best`: The best points so far. |
| 23 | `if (g_lives == 0)` | Is `g_lives == 0` true? Then the next part runs. `g_lives`: Lives of the player. `==` asks if both sides are the same. |
| 24 | `g_is_over = 1;` | Puts `1` into `g_is_over`. `g_is_over`: 1 if the game is over, else 0. |
| 25 | `else` | If not, the next part runs. |
| 26 | `g_is_over = 0;` | Puts `0` into `g_is_over`. `g_is_over`: 1 if the game is over, else 0. |
| 27 | `if (g_score > g_best) {` | Is `g_score > g_best` true? Then the next part runs. `g_score`: Points of the player. `g_best`: The best points so far. |
| 28 | `g_best = g_score;` | Puts `g_score` into `g_best`. `g_best`: The best points so far. `g_score`: Points of the player. |
| 29 | `g_score = 0;` | Puts `0` into `g_score`. `g_score`: Points of the player. |
| 30 | `}` | The end of this part. |
| 31 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 32 | `}` | The end of the loop, back to its beginning. |
| 33 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 11, `main.c` line 20: `g_lives = 0;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$00
F01C  sta g_lives
A=00  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `g_lives`. `g_lives`: Lives of the player.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 2 of 11, `main.c` line 21: `g_score = 70;`

```text
> stepWhile pc!=f024      frame 0  line 37  cycle 27
F01F  lda #$46
F021  sta g_score
A=46  X=00  Y=00  SP=FD  PC=F024
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*46 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `70` into `g_score`. `g_score`: Points of the player.
- **RAM:** `g_score` at `$9B` was 0 and is now **70**.
- **Picture:** There is no frame yet.

#### Step 3 of 11, `main.c` line 22: `g_best = 50;`

```text
> stepWhile pc!=f029      frame 0  line 37  cycle 33
F024  lda #$32
F026  sta g_best
A=32  X=00  Y=00  SP=FD  PC=F029
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46*32 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `50` into `g_best`. `g_best`: The best points so far.
- **RAM:** `g_best` at `$9C` was 0 and is now **50**.
- **Picture:** There is no frame yet.

#### Step 4 of 11, `main.c` line 23: `if (g_lives == 0)`

```text
> stepWhile pc!=f02e      frame 0  line 37  cycle 39
F029  lda g_lives
F02C  bne $f033
A=00  X=00  Y=00  SP=FD  PC=F02E
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46 32 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Is `g_lives == 0` true? Then the next part runs. `g_lives`: Lives of the player.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 5 of 11, `main.c` line 24: `g_is_over = 1;`

```text
> stepWhile pc!=f030      frame 0  line 37  cycle 41
F02E  lda #$01
A=01  X=00  Y=00  SP=FD  PC=F030
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46 32 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `1` into `g_is_over`. `g_is_over`: 1 if the game is over, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 6 of 11, `main.c` line 25: `else`

```text
> stepWhile pc!=f035      frame 0  line 37  cycle 44
F030  jmp $f035
A=01  X=00  Y=00  SP=FD  PC=F035
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46 32 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 11, `main.c` line 26: `g_is_over = 0;`

```text
> stepWhile pc!=f038      frame 0  line 37  cycle 48
F035  sta g_is_over
A=01  X=00  Y=00  SP=FD  PC=F038
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46 32*01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `g_is_over`. `g_is_over`: 1 if the game is over, else 0.
- **RAM:** `g_is_over` at `$9D` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 8 of 11, `main.c` line 27: `if (g_score > g_best) {`

```text
> stepWhile pc!=f042      frame 0  line 37  cycle 60
F038  lda g_score
F03B  cmp g_best
F03E  bcc $f03e
F040  beq $f040
A=46  X=00  Y=00  SP=FD  PC=F042
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46 32 01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Is `g_score > g_best` true? Then the next part runs. `g_score`: Points of the player. `g_best`: The best points so far.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 9 of 11, `main.c` line 28: `g_best = g_score;`

```text
> stepWhile pc!=f048      frame 0  line 37  cycle 68
F042  lda g_score
F045  sta g_best
A=46  X=00  Y=00  SP=FD  PC=F048
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 46*46 01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_score` into `g_best`. `g_best`: The best points so far. `g_score`: Points of the player.
- **RAM:** `g_best` at `$9C` was 50 and is now **70**.
- **Picture:** There is no frame yet.

#### Step 10 of 11, `main.c` line 29: `g_score = 0;`

```text
> stepWhile pc!=f04d      frame 0  line 37  cycle 74
F048  lda #$00
F04A  sta g_score
A=00  X=00  Y=00  SP=FD  PC=F04D
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*00 46 01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `g_score`. `g_score`: Points of the player.
- **RAM:** `g_score` at `$9B` was 70 and is now **0**.
- **Picture:** There is no frame yet.

#### Step 11 of 11, `main.c` line 31: `for (;;) {`

```text
> stepWhile pc!=f04d      frame 0  line 38  cycle 1
F04D  jmp $f04d
A=00  X=00  Y=00  SP=FD  PC=F04D
$80  F0 00 00 00 00 00 00 00   7D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 46 01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 7](WEEK07.md) | [All weeks](../README.md#syllabus)

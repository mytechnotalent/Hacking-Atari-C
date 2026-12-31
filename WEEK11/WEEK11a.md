# Week 11a: Every Line and Every Step in Stella

This is the second notebook of [Week 11](WEEK11.md), *Many Numbers, One Name: Tables in ROM and RAM*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 11 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK11-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_found`, `$9F` `g_level`, `$A0` `g_all`, `$A1` `g_most`.

## All the code, and every line explained

Here is the **complete** program: 33 lines, in the folder [`0x000b_tables`](0x000b_tables). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                         | **What it is**                         | **This week**          |
| -------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x000b_tables/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x000b_tables/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Number of levels. */
#define LEVEL_COUNT 5

/** Coins in each level. They never change. */
static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};
/** Coins that the player has found in each level. */
static unsigned char g_found[LEVEL_COUNT];
/** Number of the level. */
static unsigned char g_level;
/** Coins of all levels together. */
static unsigned char g_all;
/** The most coins in one level. */
static unsigned char g_most;

/**
 * @brief Program entry point.
 */
void main(void) {
    for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {
        g_found[g_level] = g_coins[g_level] - 1;
        g_all += g_coins[g_level];
        if (g_coins[g_level] > g_most)
            g_most = g_coins[g_level];
    }
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `#define LEVEL_COUNT 5` | From now on, `LEVEL_COUNT` means `5`. Number of levels. It needs no memory. |
| 11 | `static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};` | The table `g_coins`: Coins in each level. It never changes, so it lies in the ROM. Only this file can use it. The numbers in this line are for level 0: `3`, level 1: `5`, level 2: `4`, level 3: `9`, level 4: `7`. |
| 13 | `static unsigned char g_found[LEVEL_COUNT];` | The table `g_found`: Coins that the player has found in each level. It lies in the RAM. Only this file can use it. |
| 15 | `static unsigned char g_level;` | The variable `g_level`: Number of the level. It lies in the RAM. Only this file can use it. |
| 17 | `static unsigned char g_all;` | The variable `g_all`: Coins of all levels together. It lies in the RAM. Only this file can use it. |
| 19 | `static unsigned char g_most;` | The variable `g_most`: The most coins in one level. It lies in the RAM. Only this file can use it. |
| 24 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 25 | `for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {` | A loop. It begins with `g_level = 0`. It goes on while `g_level != LEVEL_COUNT` is true, and does `++g_level` after each round. `g_level`: Number of the level. `LEVEL_COUNT` is `5`: Number of levels. `!=` asks if both sides are different. |
| 26 | `g_found[g_level] = g_coins[g_level] - 1;` | Puts `g_coins[g_level] - 1` into `g_found[g_level]`. `g_found`: Coins that the player has found in each level. `g_level`: Number of the level. `g_coins`: Coins in each level. |
| 27 | `g_all += g_coins[g_level];` | Adds `g_coins[g_level]` to `g_all`. `g_all`: Coins of all levels together. `g_coins`: Coins in each level. `g_level`: Number of the level. |
| 28 | `if (g_coins[g_level] > g_most)` | Is `g_coins[g_level] > g_most` true? Then the next part runs. `g_coins`: Coins in each level. `g_level`: Number of the level. `g_most`: The most coins in one level. |
| 29 | `g_most = g_coins[g_level];` | Puts `g_coins[g_level]` into `g_most`. `g_most`: The most coins in one level. `g_coins`: Coins in each level. `g_level`: Number of the level. |
| 30 | `}` | The end of the loop, back to its beginning. |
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

#### Step 1 of 6, `main.c` line 25: `for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {`

```text
> stepWhile pc!=f026      frame 0  line 37  cycle 29
F01A  lda #$00
F01C  sta g_level
F01F  lda g_level
F022  cmp #$05
F024  beq $f024
A=00  X=00  Y=00  SP=FD  PC=F026
$80  F0 00 00 00 00 00 00 00   9D F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** A loop. It begins with `g_level = 0`. It goes on while `g_level != LEVEL_COUNT` is true, and does `++g_level` after each round. `g_level`: Number of the level. `LEVEL_COUNT` is `5`: Number of levels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 2 of 6, `main.c` line 26: `g_found[g_level] = g_coins[g_level] - 1;`

```text
> stepWhile pc!=f042      frame 0  line 37  cycle 68
F026  lda #$9a
F028  ldx #$00
F02A  clc
F02B  adc g_level
F02E  bcc $f031
F031  sta ptr1
F033  stx $89
F035  ldy g_level
F038  lda g_coins,y
F03B  sec
F03C  sbc #$01
F03E  ldy #$00
... and 1 more instructions
A=02  X=00  Y=00  SP=FD  PC=F042
$80  F0 00 00 00 00 00 00 00  *9A*00 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*02 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_coins[g_level] - 1` into `g_found[g_level]`. `g_found`: Coins that the player has found in each level. `g_level`: Number of the level. `g_coins`: Coins in each level.
- **RAM:** `ptr1` at `$88` was 157 and is now **154**. `g_found` at `$9A` was 0 and is now **2**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 3 of 6, `main.c` line 27: `g_all += g_coins[g_level];`

```text
> stepWhile pc!=f04f      frame 0  line 38  cycle 10
F042  ldy g_level
F045  lda g_coins,y
F048  clc
F049  adc g_all
F04C  sta g_all
A=03  X=00  Y=00  SP=FD  PC=F04F
$80  F0 00 00 00 00 00 00 00   9A 00 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 02 00 00 00 00 00
$A0 *03 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Adds `g_coins[g_level]` to `g_all`. `g_all`: Coins of all levels together. `g_coins`: Coins in each level. `g_level`: Number of the level.
- **RAM:** `g_all` at `$A0` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 4 of 6, `main.c` line 28: `if (g_coins[g_level] > g_most)`

```text
> stepWhile pc!=f05c      frame 0  line 38  cycle 26
F04F  ldy g_level
F052  lda g_coins,y
F055  cmp g_most
F058  bcc $f065
F05A  beq $f065
A=03  X=00  Y=00  SP=FD  PC=F05C
$80  F0 00 00 00 00 00 00 00   9A 00 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 02 00 00 00 00 00
$A0  03 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Is `g_coins[g_level] > g_most` true? Then the next part runs. `g_coins`: Coins in each level. `g_level`: Number of the level. `g_most`: The most coins in one level.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 5 of 6, `main.c` line 29: `g_most = g_coins[g_level];`

```text
> stepWhile pc!=f065      frame 0  line 38  cycle 38
F05C  ldy g_level
F05F  lda g_coins,y
F062  sta g_most
A=03  X=00  Y=00  SP=FD  PC=F065
$80  F0 00 00 00 00 00 00 00   9A 00 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 02 00 00 00 00 00
$A0  03*03 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_coins[g_level]` into `g_most`. `g_most`: The most coins in one level. `g_coins`: Coins in each level. `g_level`: Number of the level.
- **RAM:** `g_most` at `$A1` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 6 of 6, `main.c` line 25: `for (g_level = 0; g_level != LEVEL_COUNT; ++g_level) {`

```text
> stepWhile pc!=f026      frame 0  line 38  cycle 55
F065  inc g_level
F068  jmp $f01f
F01F  lda g_level
F022  cmp #$05
F024  beq $f024
A=01  X=00  Y=00  SP=FD  PC=F026
$80  F0 00 00 00 00 00 00 00   9A 00 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 02 00 00 00 00*01
$A0  03 03 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** A loop. It begins with `g_level = 0`. It goes on while `g_level != LEVEL_COUNT` is true, and does `++g_level` after each round. `g_level`: Number of the level. `LEVEL_COUNT` is `5`: Number of levels.
- **RAM:** `g_level` at `$9F` was 0 and is now **1**.
- **Picture:** There is no frame yet.

---

[Back to Week 11](WEEK11.md) | [All weeks](../README.md#syllabus)

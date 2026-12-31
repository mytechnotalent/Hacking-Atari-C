# Week 3a: Every Line and Every Step in Stella

This is the second notebook of [Week 3](WEEK03.md), *Boxes with Names: Variables, Addresses and Registers*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 3 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK03-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_lives`, `$9B` `g_coins`, `$9C` `g_before`.

## All the code, and every line explained

Here is the **complete** program: 24 lines, in the folder [`0x0003_variables`](0x0003_variables). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                         | **This week**          |
| ----------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0003_variables/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0003_variables/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Lives of the player. */
static unsigned char g_lives;
/** Coins of the player. */
static unsigned char g_coins;
/** Coins that the player had before. */
static unsigned char g_before;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_lives = 3;
    g_coins = 10;
    g_before = g_coins;
    g_coins = 25;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_lives;` | The variable `g_lives`: Lives of the player. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_coins;` | The variable `g_coins`: Coins of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_before;` | The variable `g_before`: Coins that the player had before. It lies in the RAM. Only this file can use it. |
| 17 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 18 | `g_lives = 3;` | Puts `3` into `g_lives`. `g_lives`: Lives of the player. |
| 19 | `g_coins = 10;` | Puts `10` into `g_coins`. `g_coins`: Coins of the player. |
| 20 | `g_before = g_coins;` | Puts `g_coins` into `g_before`. `g_before`: Coins that the player had before. `g_coins`: Coins of the player. |
| 21 | `g_coins = 25;` | Puts `25` into `g_coins`. `g_coins`: Coins of the player. |
| 22 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 23 | `}` | The end of the loop, back to its beginning. |
| 24 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 5, `main.c` line 18: `g_lives = 3;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$03
F01C  sta g_lives
A=03  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*03 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `3` into `g_lives`. `g_lives`: Lives of the player.
- **RAM:** `g_lives` at `$9A` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 2 of 5, `main.c` line 19: `g_coins = 10;`

```text
> stepWhile pc!=f024      frame 0  line 37  cycle 27
F01F  lda #$0a
F021  sta g_coins
A=0A  X=00  Y=00  SP=FD  PC=F024
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 03*0A 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `10` into `g_coins`. `g_coins`: Coins of the player.
- **RAM:** `g_coins` at `$9B` was 0 and is now **10**.
- **Picture:** There is no frame yet.

#### Step 3 of 5, `main.c` line 20: `g_before = g_coins;`

```text
> stepWhile pc!=f027      frame 0  line 37  cycle 31
F024  sta g_before
A=0A  X=00  Y=00  SP=FD  PC=F027
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 03 0A*0A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_coins` into `g_before`. `g_before`: Coins that the player had before. `g_coins`: Coins of the player.
- **RAM:** `g_before` at `$9C` was 0 and is now **10**.
- **Picture:** There is no frame yet.

#### Step 4 of 5, `main.c` line 21: `g_coins = 25;`

```text
> stepWhile pc!=f02c      frame 0  line 37  cycle 37
F027  lda #$19
F029  sta g_coins
A=19  X=00  Y=00  SP=FD  PC=F02C
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 03*19 0A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `25` into `g_coins`. `g_coins`: Coins of the player.
- **RAM:** `g_coins` at `$9B` was 10 and is now **25**.
- **Picture:** There is no frame yet.

#### Step 5 of 5, `main.c` line 22: `for (;;) {`

```text
> stepWhile pc!=f02c      frame 0  line 37  cycle 40
F02C  jmp $f02c
A=19  X=00  Y=00  SP=FD  PC=F02C
$80  F0 00 00 00 00 00 00 00   5C F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 03 19 0A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 3](WEEK03.md) | [All weeks](../README.md#syllabus)

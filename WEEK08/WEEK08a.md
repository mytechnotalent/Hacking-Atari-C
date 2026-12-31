# Week 8a: Every Line and Every Step in Stella

This is the second notebook of [Week 8](WEEK08.md), *And, Or, Not: Putting Questions Together*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 8 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK08-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_has_key`, `$9B` `g_x`, `$9C` `g_is_open`, `$9D` `g_side`, `$9E` `g_is_dark`.

## All the code, and every line explained

Here is the **complete** program: 36 lines, in the folder [`0x0008_logic`](0x0008_logic). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                        | **What it is**                         | **This week**          |
| ------------------------------- | -------------------------------------- | ---------------------- |
| [`main.c`](0x0008_logic/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x0008_logic/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** 1 if the player has the key, else 0. */
static unsigned char g_has_key;
/** Column of the player. */
static unsigned char g_x;
/** 1 if the door is open, else 0. */
static unsigned char g_is_open;
/** 0 at the left, 1 in the middle, 2 at the right. */
static unsigned char g_side;
/** 1 if the player stands in the dark, else 0. */
static unsigned char g_is_dark;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_has_key = 1;
    g_x = 80;
    if (g_has_key && g_x == 80)
        g_is_open = 1;
    if (g_x < 50)
        g_side = 0;
    else if (g_x < 110)
        g_side = 1;
    else
        g_side = 2;
    if (!g_is_open || g_side == 2)
        g_is_dark = 1;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `static unsigned char g_has_key;` | The variable `g_has_key`: 1 if the player has the key, else 0. It lies in the RAM. Only this file can use it. |
| 10 | `static unsigned char g_x;` | The variable `g_x`: Column of the player. It lies in the RAM. Only this file can use it. |
| 12 | `static unsigned char g_is_open;` | The variable `g_is_open`: 1 if the door is open, else 0. It lies in the RAM. Only this file can use it. |
| 14 | `static unsigned char g_side;` | The variable `g_side`: 0 at the left, 1 in the middle, 2 at the right. It lies in the RAM. Only this file can use it. |
| 16 | `static unsigned char g_is_dark;` | The variable `g_is_dark`: 1 if the player stands in the dark, else 0. It lies in the RAM. Only this file can use it. |
| 21 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 22 | `g_has_key = 1;` | Puts `1` into `g_has_key`. `g_has_key`: 1 if the player has the key, else 0. |
| 23 | `g_x = 80;` | Puts `80` into `g_x`. `g_x`: Column of the player. |
| 24 | `if (g_has_key && g_x == 80)` | Is `g_has_key && g_x == 80` true? Then the next part runs. `g_has_key`: 1 if the player has the key, else 0. `g_x`: Column of the player. `&&` means “and”: both sides must be true. `==` asks if both sides are the same. |
| 25 | `g_is_open = 1;` | Puts `1` into `g_is_open`. `g_is_open`: 1 if the door is open, else 0. |
| 26 | `if (g_x < 50)` | Is `g_x < 50` true? Then the next part runs. `g_x`: Column of the player. |
| 27 | `g_side = 0;` | Puts `0` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right. |
| 28 | `else if (g_x < 110)` | If not, one more question: is `g_x < 110` true? Then the next part runs. `g_x`: Column of the player. |
| 29 | `g_side = 1;` | Puts `1` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right. |
| 30 | `else` | If not, the next part runs. |
| 31 | `g_side = 2;` | Puts `2` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right. |
| 32 | `if (!g_is_open \|\| g_side == 2)` | Is `!g_is_open \|\| g_side == 2` true? Then the next part runs. `g_is_open`: 1 if the door is open, else 0. `g_side`: 0 at the left, 1 in the middle, 2 at the right. `\|\|` means “or”: it is enough if one side is true. `==` asks if both sides are the same. `!` turns the answer around: 0 becomes 1, and everything else becomes 0. |
| 33 | `g_is_dark = 1;` | Puts `1` into `g_is_dark`. `g_is_dark`: 1 if the player stands in the dark, else 0. |
| 34 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 35 | `}` | The end of the loop, back to its beginning. |
| 36 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 10, `main.c` line 22: `g_has_key = 1;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$01
F01C  sta g_has_key
A=01  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `1` into `g_has_key`. `g_has_key`: 1 if the player has the key, else 0.
- **RAM:** `g_has_key` at `$9A` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 2 of 10, `main.c` line 23: `g_x = 80;`

```text
> stepWhile pc!=f024      frame 0  line 37  cycle 27
F01F  lda #$50
F021  sta g_x
A=50  X=00  Y=00  SP=FD  PC=F024
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01*50 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `80` into `g_x`. `g_x`: Column of the player.
- **RAM:** `g_x` at `$9B` was 0 and is now **80**.
- **Picture:** There is no frame yet.

#### Step 3 of 10, `main.c` line 24: `if (g_has_key && g_x == 80)`

```text
> stepWhile pc!=f030      frame 0  line 37  cycle 41
F024  lda g_has_key
F027  beq $f035
F029  lda g_x
F02C  cmp #$50
F02E  bne $f035
A=50  X=00  Y=00  SP=FD  PC=F030
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Is `g_has_key && g_x == 80` true? Then the next part runs. `g_has_key`: 1 if the player has the key, else 0. `g_x`: Column of the player.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 4 of 10, `main.c` line 25: `g_is_open = 1;`

```text
> stepWhile pc!=f035      frame 0  line 37  cycle 47
F030  lda #$01
F032  sta g_is_open
A=01  X=00  Y=00  SP=FD  PC=F035
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50*01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `1` into `g_is_open`. `g_is_open`: 1 if the door is open, else 0.
- **RAM:** `g_is_open` at `$9C` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 5 of 10, `main.c` line 26: `if (g_x < 50)`

```text
> stepWhile pc!=f041      frame 0  line 37  cycle 56
F035  lda g_x
F038  cmp #$32
F03A  bcs $f041
A=50  X=00  Y=00  SP=FD  PC=F041
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Is `g_x < 50` true? Then the next part runs. `g_x`: Column of the player.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 6 of 10, `main.c` line 28: `else if (g_x < 110)`

```text
> stepWhile pc!=f048      frame 0  line 37  cycle 64
F041  lda g_x
F044  cmp #$6e
F046  bcs $f04d
A=50  X=00  Y=00  SP=FD  PC=F048
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** If not, one more question: is `g_x < 110` true? Then the next part runs. `g_x`: Column of the player.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 10, `main.c` line 29: `g_side = 1;`

```text
> stepWhile pc!=f04a      frame 0  line 37  cycle 66
F048  lda #$01
A=01  X=00  Y=00  SP=FD  PC=F04A
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `1` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 8 of 10, `main.c` line 30: `else`

```text
> stepWhile pc!=f04f      frame 0  line 37  cycle 69
F04A  jmp $f04f
A=01  X=00  Y=00  SP=FD  PC=F04F
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 01 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 9 of 10, `main.c` line 31: `g_side = 2;`

```text
> stepWhile pc!=f052      frame 0  line 37  cycle 73
F04F  sta g_side
A=01  X=00  Y=00  SP=FD  PC=F052
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 01*01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `2` into `g_side`. `g_side`: 0 at the left, 1 in the middle, 2 at the right.
- **RAM:** `g_side` at `$9D` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 10 of 10, `main.c` line 32: `if (!g_is_open || g_side == 2)`

```text
> stepWhile pc!=f05e      frame 0  line 38  cycle 11
F052  lda g_is_open
F055  beq $f061
F057  lda g_side
F05A  cmp #$02
F05C  beq $f061
F05E  jmp $f05e
A=01  X=00  Y=00  SP=FD  PC=F05E
$80  F0 00 00 00 00 00 00 00   96 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 01 50 01 01 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Is `!g_is_open || g_side == 2` true? Then the next part runs. `g_is_open`: 1 if the door is open, else 0. `g_side`: 0 at the left, 1 in the middle, 2 at the right.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

### Lines that did not run

These lines never ran in our recordings:

- `main.c` line 27: `g_side = 0;`
- `main.c` line 33: `g_is_dark = 1;`
- `main.c` line 34: `for (;;) {`

---

[Back to Week 8](WEEK08.md) | [All weeks](../README.md#syllabus)

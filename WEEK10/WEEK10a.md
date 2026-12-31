# Week 10a: Every Line and Every Step in Stella

This is the second notebook of [Week 10](WEEK10.md), *Eight Switches: Masks, Flags and Shifts*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 10 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK10-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_things`, `$9B` `g_lamp`, `$9C` `g_key`, `$9D` `g_left`, `$9E` `g_right`.

## All the code, and every line explained

Here is the **complete** program: 38 lines, in the folder [`0x000a_bits`](0x000a_bits). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                       | **What it is**                         | **This week**          |
| ------------------------------ | -------------------------------------- | ---------------------- |
| [`main.c`](0x000a_bits/main.c) | The main loop. Here the program begins | new or changed: `main` |

#### File: [`main.c`](0x000a_bits/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Bit 0: the player has the key. */
#define HAS_KEY 0x01
/** Bit 3: the player has the lamp. */
#define HAS_LAMP 0x08

/** Things of the player, one bit for each. */
static unsigned char g_things;
/** Not 0 if the player has the lamp. */
static unsigned char g_lamp;
/** Not 0 if the player has the key. */
static unsigned char g_key;
/** A number that moves to the left. */
static unsigned char g_left;
/** A number that moves to the right. */
static unsigned char g_right;

/**
 * @brief Program entry point.
 */
void main(void) {
    g_things = 0;
    g_things |= HAS_KEY;
    g_things |= HAS_LAMP;
    g_things &= ~HAS_KEY;
    g_lamp = g_things & HAS_LAMP;
    g_key = g_things & HAS_KEY;
    g_left = 5 << 2;
    g_right = g_left >> 1;
    g_right ^= 0xFF;
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `#define HAS_KEY 0x01` | From now on, `HAS_KEY` means `0x01`. Bit 0: the player has the key. It needs no memory. |
| 10 | `#define HAS_LAMP 0x08` | From now on, `HAS_LAMP` means `0x08`. Bit 3: the player has the lamp. It needs no memory. |
| 13 | `static unsigned char g_things;` | The variable `g_things`: Things of the player, one bit for each. It lies in the RAM. Only this file can use it. |
| 15 | `static unsigned char g_lamp;` | The variable `g_lamp`: Not 0 if the player has the lamp. It lies in the RAM. Only this file can use it. |
| 17 | `static unsigned char g_key;` | The variable `g_key`: Not 0 if the player has the key. It lies in the RAM. Only this file can use it. |
| 19 | `static unsigned char g_left;` | The variable `g_left`: A number that moves to the left. It lies in the RAM. Only this file can use it. |
| 21 | `static unsigned char g_right;` | The variable `g_right`: A number that moves to the right. It lies in the RAM. Only this file can use it. |
| 26 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 27 | `g_things = 0;` | Puts `0` into `g_things`. `g_things`: Things of the player, one bit for each. |
| 28 | `g_things \|= HAS_KEY;` | Turns on those bits of `g_things` that are 1 in `HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. |
| 29 | `g_things \|= HAS_LAMP;` | Turns on those bits of `g_things` that are 1 in `HAS_LAMP`. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp. |
| 30 | `g_things &= ~HAS_KEY;` | Keeps only those bits of `g_things` that are 1 in `~HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. |
| 31 | `g_lamp = g_things & HAS_LAMP;` | Puts `g_things & HAS_LAMP` into `g_lamp`. `g_lamp`: Not 0 if the player has the lamp. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp. `&` keeps only the bits that are 1 on both sides. |
| 32 | `g_key = g_things & HAS_KEY;` | Puts `g_things & HAS_KEY` into `g_key`. `g_key`: Not 0 if the player has the key. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key. `&` keeps only the bits that are 1 on both sides. |
| 33 | `g_left = 5 << 2;` | Puts `5 << 2` into `g_left`. `g_left`: A number that moves to the left. `<< 2` moves all bits 2 to the left. That multiplies by 4. |
| 34 | `g_right = g_left >> 1;` | Puts `g_left >> 1` into `g_right`. `g_right`: A number that moves to the right. `g_left`: A number that moves to the left. `>> 1` moves all bits 1 to the right. That divides by 2. |
| 35 | `g_right ^= 0xFF;` | Switches those bits of `g_right` that are 1 in `0xFF`. `g_right`: A number that moves to the right. |
| 36 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 37 | `}` | The end of the loop, back to its beginning. |
| 38 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f01a  main
```

### `main` in `main.c`

#### Step 1 of 10, `main.c` line 27: `g_things = 0;`

```text
> stepWhile pc!=f01f      frame 0  line 37  cycle 21
F01A  lda #$00
F01C  sta g_things
A=00  X=00  Y=00  SP=FD  PC=F01F
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `0` into `g_things`. `g_things`: Things of the player, one bit for each.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 2 of 10, `main.c` line 28: `g_things |= HAS_KEY;`

```text
> stepWhile pc!=f024      frame 0  line 37  cycle 27
F01F  lda #$01
F021  sta g_things
A=01  X=00  Y=00  SP=FD  PC=F024
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*01 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Turns on those bits of `g_things` that are 1 in `HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key.
- **RAM:** `g_things` at `$9A` was 0 and is now **1**.
- **Picture:** There is no frame yet.

#### Step 3 of 10, `main.c` line 29: `g_things |= HAS_LAMP;`

```text
> stepWhile pc!=f029      frame 0  line 37  cycle 33
F024  lda #$09
F026  sta g_things
A=09  X=00  Y=00  SP=FD  PC=F029
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*09 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Turns on those bits of `g_things` that are 1 in `HAS_LAMP`. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp.
- **RAM:** `g_things` at `$9A` was 1 and is now **9**.
- **Picture:** There is no frame yet.

#### Step 4 of 10, `main.c` line 30: `g_things &= ~HAS_KEY;`

```text
> stepWhile pc!=f02e      frame 0  line 37  cycle 39
F029  lda #$08
F02B  sta g_things
A=08  X=00  Y=00  SP=FD  PC=F02E
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*08 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Keeps only those bits of `g_things` that are 1 in `~HAS_KEY`. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key.
- **RAM:** `g_things` at `$9A` was 9 and is now **8**.
- **Picture:** There is no frame yet.

#### Step 5 of 10, `main.c` line 31: `g_lamp = g_things & HAS_LAMP;`

```text
> stepWhile pc!=f031      frame 0  line 37  cycle 43
F02E  sta g_lamp
A=08  X=00  Y=00  SP=FD  PC=F031
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08*08 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_things & HAS_LAMP` into `g_lamp`. `g_lamp`: Not 0 if the player has the lamp. `g_things`: Things of the player, one bit for each. `HAS_LAMP` is `0x08`: Bit 3: the player has the lamp.
- **RAM:** `g_lamp` at `$9B` was 0 and is now **8**.
- **Picture:** There is no frame yet.

#### Step 6 of 10, `main.c` line 32: `g_key = g_things & HAS_KEY;`

```text
> stepWhile pc!=f039      frame 0  line 37  cycle 53
F031  lda g_things
F034  and #$01
F036  sta g_key
A=00  X=00  Y=00  SP=FD  PC=F039
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 08 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_things & HAS_KEY` into `g_key`. `g_key`: Not 0 if the player has the key. `g_things`: Things of the player, one bit for each. `HAS_KEY` is `0x01`: Bit 0: the player has the key.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 10, `main.c` line 33: `g_left = 5 << 2;`

```text
> stepWhile pc!=f03e      frame 0  line 37  cycle 59
F039  lda #$14
F03B  sta g_left
A=14  X=00  Y=00  SP=FD  PC=F03E
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 08 00*14 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `5 << 2` into `g_left`. `g_left`: A number that moves to the left.
- **RAM:** `g_left` at `$9D` was 0 and is now **20**.
- **Picture:** There is no frame yet.

#### Step 8 of 10, `main.c` line 34: `g_right = g_left >> 1;`

```text
> stepWhile pc!=f042      frame 0  line 37  cycle 65
F03E  lsr a
F03F  sta g_right
A=0A  X=00  Y=00  SP=FD  PC=F042
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 08 00 14*0A 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Puts `g_left >> 1` into `g_right`. `g_right`: A number that moves to the right. `g_left`: A number that moves to the left.
- **RAM:** `g_right` at `$9E` was 0 and is now **10**.
- **Picture:** There is no frame yet.

#### Step 9 of 10, `main.c` line 35: `g_right ^= 0xFF;`

```text
> stepWhile pc!=f047      frame 0  line 37  cycle 71
F042  lda #$f5
F044  sta g_right
A=F5  X=00  Y=00  SP=FD  PC=F047
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 08 00 14*F5 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Switches those bits of `g_right` that are 1 in `0xFF`. `g_right`: A number that moves to the right.
- **RAM:** `g_right` at `$9E` was 10 and is now **245**.
- **Picture:** There is no frame yet.

#### Step 10 of 10, `main.c` line 36: `for (;;) {`

```text
> stepWhile pc!=f047      frame 0  line 37  cycle 74
F047  jmp $f047
A=F5  X=00  Y=00  SP=FD  PC=F047
$80  F0 00 00 00 00 00 00 00   77 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 08 08 00 14 F5 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 10](WEEK10.md) | [All weeks](../README.md#syllabus)

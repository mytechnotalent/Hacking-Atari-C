# Week 12a: Every Line and Every Step in Stella

This is the second notebook of [Week 12](WEEK12.md), *Your Own Commands: Functions, Parameters and Results*. The order is always the same: first the **source code**, then **every line of it in words**, and then **every step in the debugger of Stella**. When the program only repeats lines that you know, it runs on by itself, and the text says so.

A star `*` in front of a byte means: this one has just changed. In Stella it is red.

## Open the debugger

1. Open the project folder in the Explorer, click into the long bar at the top, type `pwsh` and press Enter.
2. Type this line and press Enter. `-Step` means: stop before the first instruction and open the debugger.

```powershell
PS> .\book\build_chapter.ps1 12 -Step
```

3. A large **yellow** window opens. This is the debugger of Stella. Click into the field at the bottom left, behind the sign `>`. This is the **prompt**.
4. Type the commands of this page. `stepWhile pc!=` and an address means: run on until the program is at this address.

![The debugger](img/WEEK12-DEBUGGER.png)

Before a program writes something, the registers hold garbage, but yours is the same garbage as ours. Your compiler can also be newer than ours. Then the addresses can be a little different: look them up in `build\main.sym`.

The variables of this program: `$9A` `g_score`, `$9B` `g_stars`.

## All the code, and every line explained

Here is the **complete** program: 49 lines, in the folder [`0x000c_functions`](0x000c_functions). You see every file as a whole, in one block. Below it you read what **every line** does. Comments are only for people, and the compiler skips them.

| **File**                            | **What it is**                         | **This week**                                    |
| ----------------------------------- | -------------------------------------- | ------------------------------------------------ |
| [`main.c`](0x000c_functions/main.c) | The main loop. Here the program begins | new or changed: `PointsFor`, `AddPoints`, `main` |

#### File: [`main.c`](0x000c_functions/main.c)

```c
/*
 * MIT License
 *
 * Copyright (c) 2026 Kevin Thomas
 */

/** Most points that fit on the screen. */
#define SCORE_MOST 99

/** Points of the player. */
static unsigned char g_score;
/** Points for two stars. */
static unsigned char g_stars;

/**
 * @brief Works out the points for some stars.
 * @param count Number of stars.
 * @return 10 points for each star.
 */
static unsigned char __fastcall__ PointsFor(unsigned char count) {
    unsigned char points = 0;
    while (count) {
        points += 10;
        --count;
    }
    return points;
}

/**
 * @brief Adds points to the score, but never more than fit.
 * @param points Points to add.
 */
static void __fastcall__ AddPoints(unsigned char points) {
    g_score += points;
    if (g_score > SCORE_MOST)
        g_score = SCORE_MOST;
}

/**
 * @brief Program entry point.
 */
void main(void) {
    g_stars = PointsFor(2);
    AddPoints(g_stars);
    AddPoints(PointsFor(3));
    AddPoints(60);
    for (;;) {
    }
}
```

**Every line in words:**

| **Line** | **Code** | **What it does** |
| --- | --- | --- |
| 1–5 | `MIT License` | The license: who wrote the file, and that everybody may use it. It is a comment. The compiler skips all comments. |
| 8 | `#define SCORE_MOST 99` | From now on, `SCORE_MOST` means `99`. Most points that fit on the screen. It needs no memory. |
| 11 | `static unsigned char g_score;` | The variable `g_score`: Points of the player. It lies in the RAM. Only this file can use it. |
| 13 | `static unsigned char g_stars;` | The variable `g_stars`: Points for two stars. It lies in the RAM. Only this file can use it. |
| 20 | `static unsigned char __fastcall__ PointsFor(unsigned char count) {` | The function `PointsFor` begins here. Works out the points for some stars. It gets the number `count`: Number of stars. It gives back: 10 points for each star. |
| 21 | `unsigned char points = 0;` | Makes a small variable `points` for this function only, and puts `0` into it. |
| 22 | `while (count) {` | Repeats the next part while `count` is true, so not 0. |
| 23 | `points += 10;` | Adds `10` to `points`. |
| 24 | `--count;` | Takes 1 away from `count`. |
| 25 | `}` | The end of the loop, back to its beginning. |
| 26 | `return points;` | Leaves the function and gives back `points`. |
| 27 | `}` | The end of the function `PointsFor`. |
| 33 | `static void __fastcall__ AddPoints(unsigned char points) {` | The function `AddPoints` begins here. Adds points to the score, but never more than fit. It gets the number `points`: Points to add. |
| 34 | `g_score += points;` | Adds `points` to `g_score`. `g_score`: Points of the player. |
| 35 | `if (g_score > SCORE_MOST)` | Is `g_score > SCORE_MOST` true? Then the next part runs. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen. |
| 36 | `g_score = SCORE_MOST;` | Puts `SCORE_MOST` into `g_score`. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen. |
| 37 | `}` | The end of the function `AddPoints`. |
| 42 | `void main(void) {` | The function `main` begins here. Program entry point. |
| 43 | `g_stars = PointsFor(2);` | Puts `PointsFor(2)` into `g_stars`. `g_stars`: Points for two stars. `PointsFor`: Works out the points for some stars. |
| 44 | `AddPoints(g_stars);` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `g_stars`. After that, the program goes on here. `g_stars`: Points for two stars. |
| 45 | `AddPoints(PointsFor(3));` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `PointsFor(3)`. After that, the program goes on here. `PointsFor`: Works out the points for some stars. |
| 46 | `AddPoints(60);` | Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `60`. After that, the program goes on here. |
| 47 | `for (;;) {` | Repeats the next part forever. A console never ends its program. |
| 48 | `}` | The end of the loop, back to its beginning. |
| 49 | `}` | The end of the function `main`. |

## Every step in the debugger

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f05e  main
```

### `main` in `main.c`

#### Step 1 of 19, `main.c` line 43: `g_stars = PointsFor(2);`

```text
> stepWhile pc!=f01a      frame 0  line 37  cycle 23
F05E  lda #$02
F060  jsr PointsFor
A=02  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*62*F0 16 F0
```

- **What:** Puts `PointsFor(2)` into `g_stars`. `g_stars`: Points for two stars. `PointsFor`: Works out the points for some stars.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `PointsFor` in `main.c`

#### Step 2 of 19, `main.c` line 20: `static unsigned char __fastcall__ PointsFor(unsigned char count) {`

```text
> stepWhile pc!=f01d      frame 0  line 37  cycle 53
F01A  jsr pusha
F0B1  ldy c_sp
F0B3  beq $f0bc
F0B5  dec c_sp
F0B7  ldy #$00
F0B9  sta (c_sp),y
F0BB  rts
A=02  X=00  Y=00  SP=FB  PC=F01D
$80 *EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*02   00 00 00 00 00 00 00 00   00 00*1C*F0 62 F0 16 F0
```

- **What:** The function `PointsFor` begins here. Works out the points for some stars. It gets the number `count`: Number of stars. It gives back: 10 points for each star.
- **RAM:** `c_sp` at `$80` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 3 of 19, `main.c` line 21: `unsigned char points = 0;`

```text
> stepWhile pc!=f022      frame 0  line 37  cycle 59
F01D  lda #$00
F01F  sta M0001
A=00  X=00  Y=00  SP=FB  PC=F022
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** Makes a small variable `points` for this function only, and puts `0` into it.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 4 of 19, `main.c` line 22: `while (count) {`

```text
> stepWhile pc!=f025      frame 0  line 37  cycle 72
F022  jmp $f037
F037  ldy #$00
F039  lda (c_sp),y
F03B  bne $f025
A=02  X=00  Y=00  SP=FB  PC=F025
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** Repeats the next part while `count` is true, so not 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 5 of 19, `main.c` line 23: `points += 10;`

```text
> stepWhile pc!=f02e      frame 0  line 38  cycle 8
F025  lda #$0a
F027  clc
F028  adc M0001
F02B  sta M0001
A=0A  X=00  Y=00  SP=FB  PC=F02E
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*0A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** Adds `10` to `points`.
- **RAM:** `M0001` at `$9C` was 0 and is now **10**.
- **Picture:** There is no frame yet.

#### Step 6 of 19, `main.c` line 24: `--count;`

```text
> stepWhile pc!=f037      frame 0  line 38  cycle 25
F02E  ldy #$00
F030  lda (c_sp),y
F032  sec
F033  sbc #$01
F035  sta (c_sp),y
A=01  X=00  Y=00  SP=FB  PC=F037
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 0A 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*01   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** Takes 1 away from `count`.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f03d` to go on.

#### Step 7 of 19, `main.c` line 26: `return points;`

```text
> stepWhile pc!=f041      frame 0  line 39  cycle 3
F03D  tax
F03E  lda M0001
A=14  X=00  Y=00  SP=FB  PC=F041
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** Leaves the function and gives back `points`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 8 of 19, `main.c` line 27: `}`

```text
> stepWhile pc!=f063      frame 0  line 39  cycle 20
F041  jmp incsp1
F0A6  inc c_sp
F0A8  bne $f0ac
F0AC  rts
A=14  X=00  Y=00  SP=FD  PC=F063
$80 *F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** The end of the function `PointsFor`.
- **RAM:** `c_sp` at `$80` was 239 and is now **240**.
- **Picture:** There is no frame yet.

#### Step 9 of 19, `main.c` line 43: `g_stars = PointsFor(2);`

```text
> stepWhile pc!=f066      frame 0  line 39  cycle 24
F063  sta g_stars
A=14  X=00  Y=00  SP=FD  PC=F066
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00*14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C F0 62 F0 16 F0
```

- **What:** Puts `PointsFor(2)` into `g_stars`. `g_stars`: Points for two stars. `PointsFor`: Works out the points for some stars.
- **RAM:** `g_stars` at `$9B` was 0 and is now **20**.
- **Picture:** There is no frame yet.

#### Step 10 of 19, `main.c` line 44: `AddPoints(g_stars);`

```text
> stepWhile pc!=f044      frame 0  line 39  cycle 30
F066  jsr AddPoints
A=14  X=00  Y=00  SP=FB  PC=F044
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C F0*68 F0 16 F0
```

- **What:** Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `g_stars`. After that, the program goes on here. `g_stars`: Points for two stars.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `AddPoints` in `main.c`

#### Step 11 of 19, `main.c` line 33: `static void __fastcall__ AddPoints(unsigned char points) {`

```text
> stepWhile pc!=f047      frame 0  line 39  cycle 60
F044  jsr pusha
F0B1  ldy c_sp
F0B3  beq $f0bc
F0B5  dec c_sp
F0B7  ldy #$00
F0B9  sta (c_sp),y
F0BB  rts
A=14  X=00  Y=00  SP=FB  PC=F047
$80 *EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*14   00 00 00 00 00 00 00 00   00 00*46 F0 68 F0 16 F0
```

- **What:** The function `AddPoints` begins here. Adds points to the score, but never more than fit. It gets the number `points`: Points to add.
- **RAM:** `c_sp` at `$80` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 12 of 19, `main.c` line 34: `g_score += points;`

```text
> stepWhile pc!=f052      frame 0  line 40  cycle 1
F047  ldy #$00
F049  lda (c_sp),y
F04B  clc
F04C  adc g_score
F04F  sta g_score
A=14  X=00  Y=00  SP=FB  PC=F052
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*14 14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 14   00 00 00 00 00 00 00 00   00 00 46 F0 68 F0 16 F0
```

- **What:** Adds `points` to `g_score`. `g_score`: Points of the player.
- **RAM:** `g_score` at `$9A` was 0 and is now **20**.
- **Picture:** There is no frame yet.

#### Step 13 of 19, `main.c` line 35: `if (g_score > SCORE_MOST)`

```text
> stepWhile pc!=f05b      frame 0  line 40  cycle 6
F052  cmp #$64
F054  bcc $f05b
A=14  X=00  Y=00  SP=FB  PC=F05B
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 14 14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 14   00 00 00 00 00 00 00 00   00 00 46 F0 68 F0 16 F0
```

- **What:** Is `g_score > SCORE_MOST` true? Then the next part runs. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 14 of 19, `main.c` line 37: `}`

```text
> stepWhile pc!=f069      frame 0  line 40  cycle 23
F05B  jmp incsp1
F0A6  inc c_sp
F0A8  bne $f0ac
F0AC  rts
A=14  X=00  Y=00  SP=FD  PC=F069
$80 *F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 14 14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 14   00 00 00 00 00 00 00 00   00 00 46 F0 68 F0 16 F0
```

- **What:** The end of the function `AddPoints`.
- **RAM:** `c_sp` at `$80` was 239 and is now **240**.
- **Picture:** There is no frame yet.

#### Step 15 of 19, `main.c` line 45: `AddPoints(PointsFor(3));`

```text
> stepWhile pc!=f01a      frame 0  line 40  cycle 31
F069  lda #$03
F06B  jsr PointsFor
A=03  X=00  Y=00  SP=FB  PC=F01A
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 14 14 14 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 14   00 00 00 00 00 00 00 00   00 00 46 F0*6D F0 16 F0
```

- **What:** Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `PointsFor(3)`. After that, the program goes on here. `PointsFor`: Works out the points for some stars.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f06e` to go on.

#### Step 16 of 19, `main.c` line 45: `AddPoints(PointsFor(3));`

```text
> stepWhile pc!=f044      frame 0  line 42  cycle 73
F06E  jsr AddPoints
A=1E  X=00  Y=00  SP=FB  PC=F044
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 14 14 1E 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 1C F0*70 F0 16 F0
```

- **What:** Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `PointsFor(3)`. After that, the program goes on here. `PointsFor`: Works out the points for some stars.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f071` to go on.

#### Step 17 of 19, `main.c` line 46: `AddPoints(60);`

```text
> stepWhile pc!=f044      frame 0  line 43  cycle 74
F071  lda #$3c
F073  jsr AddPoints
A=3C  X=00  Y=00  SP=FB  PC=F044
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 32 14 1E 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 00 00 00 00   00 00 46 F0*75 F0 16 F0
```

- **What:** Calls the function `AddPoints`: Adds points to the score, but never more than fit. It gets `60`. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f056` to go on.

#### Step 18 of 19, `main.c` line 36: `g_score = SCORE_MOST;`

```text
> stepWhile pc!=f05b      frame 0  line 44  cycle 55
F056  lda #$63
F058  sta g_score
A=63  X=00  Y=00  SP=FB  PC=F05B
$80  EF 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*63 14 1E 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3C   00 00 00 00 00 00 00 00   00 00 46 F0 75 F0 16 F0
```

- **What:** Puts `SCORE_MOST` into `g_score`. `g_score`: Points of the player. `SCORE_MOST` is `99`: Most points that fit on the screen.
- **RAM:** `g_score` at `$9A` was 110 and is now **99**.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f076` to go on.

#### Step 19 of 19, `main.c` line 47: `for (;;) {`

```text
> stepWhile pc!=f076      frame 0  line 44  cycle 72
F076  jmp $f076
A=63  X=00  Y=00  SP=FD  PC=F076
$80  F0 00 00 00 00 00 00 00   C3 F0 9A 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 63 14 1E 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3C   00 00 00 00 00 00 00 00   00 00 46 F0 75 F0 16 F0
```

- **What:** Repeats the next part forever. A console never ends its program.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

---

[Back to Week 12](WEEK12.md) | [All weeks](../README.md#syllabus)

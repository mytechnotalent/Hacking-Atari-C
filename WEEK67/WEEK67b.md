# Week 67b: Every Step in Stella

First read [WEEK67a.md](WEEK67a.md).

## Every step in the debugger

This program has no new function. You have seen the steps of all of them in the weeks before. Here are all of them once more, from the first line on.

---

**From the beginning. Nobody touches the joystick.** Type:

```text
> stepWhile pc!=f722  main
```

### `main` in `main.c`

#### Step 1 of 473, `main.c` line 58: `StartGame();`

```text
> stepWhile pc!=f6ef      frame 0  line 37  cycle 21
F722  jsr StartGame
A=F0  X=00  Y=00  SP=FB  PC=F6EF
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*24*F7 16 F0
```

- **What:** Calls the function `StartGame`: Starts a new game. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `StartGame` in `main.c`

#### Step 2 of 473, `main.c` line 27: `RoomInit();`

```text
> stepWhile pc!=f749      frame 0  line 37  cycle 27
F6EF  jsr RoomInit
A=F0  X=00  Y=00  SP=F9  PC=F749
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00*F1*F6 24 F7 16 F0
```

- **What:** Calls the function `RoomInit`: Sets up the playfield and enters the first room. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `RoomInit` in `room.c`

#### Step 3 of 473, `room.c` line 43: `TIA.ctrlpf = PLAYFIELD_MODE;`

```text
> stepWhile pc!=f74d      frame 0  line 37  cycle 32
F749  lda #$31
F74B  sta ctrlpf
A=31  X=00  Y=00  SP=F9  PC=F74D
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 F1 F6 24 F7 16 F0
```

- **What:** Puts `PLAYFIELD_MODE` into `TIA.ctrlpf`. `TIA.ctrlpf` says how the walls are drawn. `PLAYFIELD_MODE` is `0x31`: Mirrored playfield, and a ball eight pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `CTRLPF` gets `$31`.
- **Picture:** There is no frame yet.

#### Step 4 of 473, `room.c` line 44: `RoomEnter(ROOM_ROCKS);`

```text
> stepWhile pc!=f752      frame 0  line 37  cycle 37
F74D  lda #$00
F74F  jmp RoomEnter
A=00  X=00  Y=00  SP=F9  PC=F752
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 F1 F6 24 F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

### `RoomEnter` in `room.c`

#### Step 5 of 473, `room.c` line 47: `void __fastcall__ RoomEnter(unsigned char room) {`

```text
> stepWhile pc!=f755      frame 0  line 37  cycle 67
F752  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=00  X=00  Y=00  SP=F9  PC=F755
$80  00 00*EF 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *54*F7 F1 F6 24 F7 16 F0
```

- **What:** The function `RoomEnter` begins here. Enters a room and sets its colors. It gets the number `room`: Number of the room, such as ROOM_ROCKS.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 6 of 473, `room.c` line 48: `g_room = room;`

```text
> stepWhile pc!=f75c      frame 0  line 38  cycle 2
F755  ldy #$00
F757  lda (c_sp),y
F759  sta g_room
A=00  X=00  Y=00  SP=F9  PC=F75C
$80  00 00 EF 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F1 F6 24 F7 16 F0
```

- **What:** Puts `room` into `g_room`. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 7 of 473, `room.c` line 49: `g_room_first = g_room_firsts[g_room];`

```text
> stepWhile pc!=f765      frame 0  line 38  cycle 14
F75C  ldy g_room
F75F  lda g_room_firsts,y
F762  sta g_room_first
A=00  X=00  Y=00  SP=F9  PC=F765
$80  00 00 EF 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F1 F6 24 F7 16 F0
```

- **What:** Puts `g_room_firsts[g_room]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 8 of 473, `room.c` line 50: `TIA.colubk = g_room_ground[g_room];`

```text
> stepWhile pc!=f76d      frame 0  line 38  cycle 25
F765  ldy g_room
F768  lda g_room_ground,y
F76B  sta colubk
A=A0  X=00  Y=00  SP=F9  PC=F76D
$80  00 00 EF 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F1 F6 24 F7 16 F0
```

- **What:** Puts `g_room_ground[g_room]` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_room_ground`: Ground color of each room. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$A0`.
- **Picture:** There is no frame yet.

#### Step 9 of 473, `room.c` line 51: `TIA.colupf = g_room_walls[g_room];`

```text
> stepWhile pc!=f775      frame 0  line 38  cycle 36
F76D  ldy g_room
F770  lda g_room_walls,y
F773  sta colupf
A=06  X=00  Y=00  SP=F9  PC=F775
$80  00 00 EF 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F1 F6 24 F7 16 F0
```

- **What:** Puts `g_room_walls[g_room]` into `TIA.colupf`. `TIA.colupf` is the color of the walls. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUPF` gets `$06`.
- **Picture:** There is no frame yet.

#### Step 10 of 473, `room.c` line 52: `TIA.enabl = g_room_blocks[g_room] ? BALL_ON : 0;`

```text
> stepWhile pc!=f781      frame 0  line 38  cycle 50
F775  ldy g_room
F778  lda g_room_blocks,y
F77B  beq $f77f
F77F  sta enabl
A=00  X=00  Y=00  SP=F9  PC=F781
$80  00 00 EF 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F1 F6 24 F7 16 F0
```

- **What:** Puts `g_room_blocks[g_room] ? BALL_ON : 0` into `TIA.enabl`. `TIA.enabl` shows or hides the ball. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BALL_ON` is `0x02`: Value that shows the ball, which walls off one side.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `ENABL` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 11 of 473, `room.c` line 53: `}`

```text
> stepWhile pc!=f6f2      frame 0  line 38  cycle 67
F781  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=00  X=00  Y=00  SP=FB  PC=F6F2
$80  00 00*F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F1 F6 24 F7 16 F0
```

- **What:** The end of the function `RoomEnter`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** There is no frame yet.

#### Step 12 of 473, `main.c` line 28: `KeeperInit();`

```text
> stepWhile pc!=f580      frame 0  line 38  cycle 73
F6F2  jsr KeeperInit
A=00  X=00  Y=00  SP=F9  PC=F580
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*F4 F6 24 F7 16 F0
```

- **What:** Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `KeeperInit` in `keeper.c`

#### Step 13 of 473, `keeper.c` line 125: `g_keeper_x = START_X;`

```text
> stepWhile pc!=f585      frame 0  line 39  cycle 3
F580  lda #$4c
F582  sta g_keeper_x
A=4C  X=00  Y=00  SP=F9  PC=F585
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00*4C 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F4 F6 24 F7 16 F0
```

- **What:** Puts `START_X` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `START_X` is `76`: Start column in pixels.
- **RAM:** `g_keeper_x` at `$C5` was 0 and is now **76**.
- **Picture:** There is no frame yet.

#### Step 14 of 473, `keeper.c` line 126: `g_keeper_y = START_Y;`

```text
> stepWhile pc!=f58a      frame 0  line 39  cycle 9
F585  lda #$44
F587  sta g_keeper_y
A=44  X=00  Y=00  SP=F9  PC=F58A
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C*44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F4 F6 24 F7 16 F0
```

- **What:** Puts `START_Y` into `g_keeper_y`. `g_keeper_y`: Top row. `START_Y` is `68`: Start row.
- **RAM:** `g_keeper_y` at `$C6` was 0 and is now **68**.
- **Picture:** There is no frame yet.

#### Step 15 of 473, `keeper.c` line 127: `TIA.colup0 = COLOR_COAT;`

```text
> stepWhile pc!=f58e      frame 0  line 39  cycle 14
F58A  lda #$1e
F58C  sta colup0
A=1E  X=00  Y=00  SP=F9  PC=F58E
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F4 F6 24 F7 16 F0
```

- **What:** Puts `COLOR_COAT` into `TIA.colup0`. `TIA.colup0` is the color of the first sprite and its shot. `COLOR_COAT` is `0x1E`: Raincoat color, yellow.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP0` gets `$1E`.
- **Picture:** There is no frame yet.

#### Step 16 of 473, `keeper.c` line 128: `TIA.nusiz0 = SIZE_KEEPER;`

```text
> stepWhile pc!=f592      frame 0  line 39  cycle 19
F58E  lda #$20
F590  sta nusiz0
A=20  X=00  Y=00  SP=F9  PC=F592
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F4 F6 24 F7 16 F0
```

- **What:** Puts `SIZE_KEEPER` into `TIA.nusiz0`. `TIA.nusiz0` is the size of the first sprite and its shot. `SIZE_KEEPER` is `0x20`: Normal width, and a shot four pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ0` gets `$20`.
- **Picture:** There is no frame yet.

#### Step 17 of 473, `keeper.c` line 129: `}`

```text
> stepWhile pc!=f6f5      frame 0  line 39  cycle 25
F592  rts
A=20  X=00  Y=00  SP=FB  PC=F6F5
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F4 F6 24 F7 16 F0
```

- **What:** The end of the function `KeeperInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 18 of 473, `main.c` line 29: `ItemInit();`

```text
> stepWhile pc!=f348      frame 0  line 39  cycle 31
F6F5  jsr ItemInit
A=20  X=00  Y=00  SP=F9  PC=F348
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*F7 F6 24 F7 16 F0
```

- **What:** Calls the function `ItemInit`: Puts every item at its start position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `ItemInit` in `item.c`

#### Step 19 of 473, `item.c` line 224: `for (i = 0; i < ITEM_COUNT; ++i) {`

```text
> stepWhile pc!=f354      frame 0  line 39  cycle 45
F348  lda #$00
F34A  sta g_button_down+1
F34D  lda g_button_down+1
F350  cmp #$04
F352  bcs $f3a5
A=00  X=00  Y=00  SP=F9  PC=F354
$80  00 00 F0 00 00 00 00 00   00 00 1C FE 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** A loop. It begins with `i = 0`. It goes on while `i < ITEM_COUNT` is true, and does `++i` after each round. `ITEM_COUNT` is `4`: Number of items.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 20 of 473, `item.c` line 225: `g_item_rooms[i] = g_start_rooms[i];`

```text
> stepWhile pc!=f36d      frame 0  line 40  cycle 4
F354  lda #$ae
F356  ldx #$00
F358  clc
F359  adc g_button_down+1
F35C  bcc $f35f
F35F  sta ptr1
F361  stx $8b
F363  ldy g_button_down+1
F366  lda g_start_rooms,y
F369  ldy #$00
F36B  sta (ptr1),y
A=02  X=00  Y=00  SP=F9  PC=F36D
$80  00 00 F0 00 00 00 00 00   00 00*AE*00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00*02 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** Puts `g_start_rooms[i]` into `g_item_rooms[i]`. `g_item_rooms`: Room of each item. `g_start_rooms`: Start room of each item.
- **RAM:** `ptr1` at `$8A` was 28 and is now **174**. `g_item_rooms` at `$AE` was 0 and is now **2**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

#### Step 21 of 473, `item.c` line 226: `g_xs[i] = g_start_xs[i];`

```text
> stepWhile pc!=f386      frame 0  line 40  cycle 39
F36D  lda #$b6
F36F  ldx #$00
F371  clc
F372  adc g_button_down+1
F375  bcc $f378
F378  sta ptr1
F37A  stx $8b
F37C  ldy g_button_down+1
F37F  lda g_start_xs,y
F382  ldy #$00
F384  sta (ptr1),y
A=4C  X=00  Y=00  SP=F9  PC=F386
$80  00 00 F0 00 00 00 00 00   00 00*B6 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 00 00 00 00*4C 00   00 00 00 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** Puts `g_start_xs[i]` into `g_xs[i]`. `g_xs`: Left edge of each item. `g_start_xs`: Start column of each item.
- **RAM:** `ptr1` at `$8A` was 174 and is now **182**. `g_xs` at `$B6` was 0 and is now **76**.
- **Picture:** There is no frame yet.

#### Step 22 of 473, `item.c` line 227: `g_ys[i] = g_start_ys[i];`

```text
> stepWhile pc!=f39f      frame 0  line 40  cycle 74
F386  lda #$ba
F388  ldx #$00
F38A  clc
F38B  adc g_button_down+1
F38E  bcc $f391
F391  sta ptr1
F393  stx $8b
F395  ldy g_button_down+1
F398  lda g_start_ys,y
F39B  ldy #$00
F39D  sta (ptr1),y
A=2C  X=00  Y=00  SP=F9  PC=F39F
$80  00 00 F0 00 00 00 00 00   00 00*BA 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 00 00 00 00 4C 00   00 00*2C 00 00 00 00 00
$C0  00 00 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** Puts `g_start_ys[i]` into `g_ys[i]`. `g_ys`: Top row of each item. `g_start_ys`: Start row of each item.
- **RAM:** `ptr1` at `$8A` was 182 and is now **186**. `g_ys` at `$BA` was 0 and is now **44**.
- **Picture:** There is no frame yet.

#### Step 23 of 473, `item.c` line 224: `for (i = 0; i < ITEM_COUNT; ++i) {`

```text
> stepWhile pc!=f354      frame 0  line 41  cycle 15
F39F  inc g_button_down+1
F3A2  jmp $f34d
F34D  lda g_button_down+1
F350  cmp #$04
F352  bcs $f3a5
A=01  X=00  Y=00  SP=F9  PC=F354
$80  00 00 F0 00 00 00 00 00   00 00 BA 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 02 00   00 00 00 00 00 00 4C 00   00 00 2C 00 00 00 00 00
$C0  00*01 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** A loop. It begins with `i = 0`. It goes on while `i < ITEM_COUNT` is true, and does `++i` after each round. `ITEM_COUNT` is `4`: Number of items.
- **RAM:** `g_button_down[1]` at `$C1` was 0 and is now **1**.
- **Picture:** There is no frame yet.

The program runs through lines that you know. Type `stepWhile pc!=f3a5` to go on.

#### Step 24 of 473, `item.c` line 229: `g_item_held = ITEM_NONE;`

```text
> stepWhile pc!=f3aa      frame 0  line 46  cycle 8
F3A5  lda #$04
F3A7  sta g_item_held
A=04  X=00  Y=00  SP=F9  PC=F3AA
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00*04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** Puts `ITEM_NONE` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** `g_item_held` at `$AD` was 0 and is now **4**.
- **Picture:** There is no frame yet.

#### Step 25 of 473, `item.c` line 230: `TIA.vdelp1 = DELAY_ON;`

```text
> stepWhile pc!=f3ae      frame 0  line 46  cycle 13
F3AA  lda #$01
F3AC  sta vdelp1
A=01  X=00  Y=00  SP=F9  PC=F3AE
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** Puts `DELAY_ON` into `TIA.vdelp1`. `TIA.vdelp1` makes the second sprite wait for the first. `DELAY_ON` is `0x01`: Delays the item sprite until the keeper sprite is set.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VDELP1` gets `$01`.
- **Picture:** There is no frame yet.

#### Step 26 of 473, `item.c` line 231: `}`

```text
> stepWhile pc!=f6f8      frame 0  line 46  cycle 19
F3AE  rts
A=01  X=00  Y=00  SP=FB  PC=F6F8
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 F7 F6 24 F7 16 F0
```

- **What:** The end of the function `ItemInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 27 of 473, `main.c` line 30: `GateInit();`

```text
> stepWhile pc!=f298      frame 0  line 46  cycle 25
F6F8  jsr GateInit
A=01  X=00  Y=00  SP=F9  PC=F298
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*FA F6 24 F7 16 F0
```

- **What:** Calls the function `GateInit`: Shuts the sluice, the tower door and the lair. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `GateInit` in `gate.c`

#### Step 28 of 473, `gate.c` line 56: `g_open[0] = 0;`

```text
> stepWhile pc!=f29d      frame 0  line 46  cycle 31
F298  lda #$00
F29A  sta g_open
A=00  X=00  Y=00  SP=F9  PC=F29D
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FA F6 24 F7 16 F0
```

- **What:** Puts `0` into `g_open[0]`. `g_open`: Whether each gate has been opened.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 29 of 473, `gate.c` line 57: `g_open[1] = 0;`

```text
> stepWhile pc!=f2a0      frame 0  line 46  cycle 35
F29D  sta g_open+1
A=00  X=00  Y=00  SP=F9  PC=F2A0
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FA F6 24 F7 16 F0
```

- **What:** Puts `0` into `g_open[1]`. `g_open`: Whether each gate has been opened.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 30 of 473, `gate.c` line 58: `g_open[GATE_LAIR] = 0;`

```text
> stepWhile pc!=f2a3      frame 0  line 46  cycle 39
F2A0  sta g_open+2
A=00  X=00  Y=00  SP=F9  PC=F2A3
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FA F6 24 F7 16 F0
```

- **What:** Puts `0` into `g_open[GATE_LAIR]`. `g_open`: Whether each gate has been opened. `GATE_LAIR` is `2`: Number of the eel's lair, which no item opens.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 31 of 473, `gate.c` line 59: `}`

```text
> stepWhile pc!=f6fb      frame 0  line 46  cycle 45
F2A3  rts
A=00  X=00  Y=00  SP=FB  PC=F6FB
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FA F6 24 F7 16 F0
```

- **What:** The end of the function `GateInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 32 of 473, `main.c` line 31: `LampInit();`

```text
> stepWhile pc!=f6b9      frame 0  line 46  cycle 51
F6FB  jsr LampInit
A=00  X=00  Y=00  SP=F9  PC=F6B9
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*FD F6 24 F7 16 F0
```

- **What:** Calls the function `LampInit`: Puts the lamp out. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `LampInit` in `lamp.c`

#### Step 33 of 473, `lamp.c` line 28: `g_lamp_lit = 0;`

```text
> stepWhile pc!=f6be      frame 0  line 46  cycle 57
F6B9  lda #$00
F6BB  sta g_lamp_lit
A=00  X=00  Y=00  SP=F9  PC=F6BE
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FD F6 24 F7 16 F0
```

- **What:** Puts `0` into `g_lamp_lit`. `g_lamp_lit`: 1 once the lamp is lit and the game is won, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 34 of 473, `lamp.c` line 29: `g_time = 0;`

```text
> stepWhile pc!=f6c1      frame 0  line 46  cycle 61
F6BE  sta g_time
A=00  X=00  Y=00  SP=F9  PC=F6C1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FD F6 24 F7 16 F0
```

- **What:** Puts `0` into `g_time`. `g_time`: Counts frames while the lamp is lit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 35 of 473, `lamp.c` line 30: `}`

```text
> stepWhile pc!=f6fe      frame 0  line 46  cycle 67
F6C1  rts
A=00  X=00  Y=00  SP=FB  PC=F6FE
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 FD F6 24 F7 16 F0
```

- **What:** The end of the function `LampInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 36 of 473, `main.c` line 32: `EelInit();`

```text
> stepWhile pc!=f0ac      frame 0  line 46  cycle 73
F6FE  jsr EelInit
A=00  X=00  Y=00  SP=F9  PC=F0AC
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 00 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*00*F7 24 F7 16 F0
```

- **What:** Calls the function `EelInit`: Brings the eel to life. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `EelInit` in `eel.c`

#### Step 37 of 473, `eel.c` line 158: `g_eel_health = HEALTH;`

```text
> stepWhile pc!=f0b1      frame 0  line 47  cycle 3
F0AC  lda #$03
F0AE  sta g_eel_health
A=03  X=00  Y=00  SP=F9  PC=F0B1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00*03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `HEALTH` into `g_eel_health`. `g_eel_health`: Hits the eel can still take, 0 once it is dead. `HEALTH` is `3`: Hits that kill the eel.
- **RAM:** `g_eel_health` at `$A2` was 0 and is now **3**.
- **Picture:** There is no frame yet.

#### Step 38 of 473, `eel.c` line 159: `g_flash = 0;`

```text
> stepWhile pc!=f0b6      frame 0  line 47  cycle 9
F0B1  lda #$00
F0B3  sta g_flash
A=00  X=00  Y=00  SP=F9  PC=F0B6
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `0` into `g_flash`. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 39 of 473, `eel.c` line 160: `ShotClear();`

```text
> stepWhile pc!=f816      frame 0  line 47  cycle 12
F0B6  jmp ShotClear
A=00  X=00  Y=00  SP=F9  PC=F816
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Calls the function `ShotClear`: Removes both shots. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

### `ShotClear` in `shot.c`

#### Step 40 of 473, `shot.c` line 38: `g_shot_ys[SHOT_BLAST] = ROW_NONE;`

```text
> stepWhile pc!=f81b      frame 0  line 47  cycle 18
F816  lda #$c8
F818  sta g_shot_ys
A=C8  X=00  Y=00  SP=F9  PC=F81B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00*C8 00 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys` at `$D2` was 0 and is now **200**.
- **Picture:** There is no frame yet.

#### Step 41 of 473, `shot.c` line 39: `g_shot_ys[SHOT_SPIT] = ROW_NONE;`

```text
> stepWhile pc!=f81e      frame 0  line 47  cycle 22
F81B  sta g_shot_ys+1
A=C8  X=00  Y=00  SP=F9  PC=F81E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8*C8 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys[1]` at `$D3` was 0 and is now **200**.
- **Picture:** There is no frame yet.

#### Step 42 of 473, `shot.c` line 40: `}`

```text
> stepWhile pc!=f701      frame 0  line 47  cycle 28
F81E  rts
A=C8  X=00  Y=00  SP=FB  PC=F701
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** The end of the function `ShotClear`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 43 of 473, `main.c` line 33: `SoundInit();`

```text
> stepWhile pc!=f94f      frame 0  line 47  cycle 31
F701  jmp SoundInit
A=C8  X=00  Y=00  SP=FB  PC=F94F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Calls the function `SoundInit`: Stops all sound. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

### `SoundInit` in `sound.c`

#### Step 44 of 473, `sound.c` line 64: `g_left = 0;`

```text
> stepWhile pc!=f954      frame 0  line 47  cycle 37
F94F  lda #$00
F951  sta g_left
A=00  X=00  Y=00  SP=FB  PC=F954
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `0` into `g_left`. `g_left`: Frames until the sound ends.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 45 of 473, `sound.c` line 65: `g_note = SONG_NOTES;`

```text
> stepWhile pc!=f959      frame 0  line 47  cycle 43
F954  lda #$0f
F956  sta g_note
A=0F  X=00  Y=00  SP=FB  PC=F959
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00*0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `SONG_NOTES` into `g_note`. `g_note`: Next note of the song. `SONG_NOTES` is `15`: Notes in the song.
- **RAM:** `g_note` at `$DB` was 0 and is now **15**.
- **Picture:** There is no frame yet.

#### Step 46 of 473, `sound.c` line 66: `g_note_left = 0;`

```text
> stepWhile pc!=f95e      frame 0  line 47  cycle 49
F959  lda #$00
F95B  sta g_note_left
A=00  X=00  Y=00  SP=FB  PC=F95E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 47 of 473, `sound.c` line 67: `}`

```text
> stepWhile pc!=f725      frame 0  line 47  cycle 55
F95E  rts
A=00  X=00  Y=00  SP=FD  PC=F725
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 24 F7 16 F0
```

- **What:** The end of the function `SoundInit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** There is no frame yet.

#### Step 48 of 473, `main.c` line 60: `FrameBegin();`

```text
> stepWhile pc!=f269      frame 0  line 47  cycle 61
F725  jsr FrameBegin
A=00  X=00  Y=00  SP=FB  PC=F269
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7*27 F7 16 F0
```

- **What:** Calls the function `FrameBegin`: Sends vertical sync and starts vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** There is no frame yet.

### `FrameBegin` in `frame.c`

#### Step 49 of 473, `frame.c` line 39: `TIA.wsync = SIGNAL_ON;`

```text
> stepWhile pc!=f26d      frame 0  line 48  cycle 0
F269  lda #$02
F26B  sta wsync
A=02  X=00  Y=00  SP=FB  PC=F26D
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `SIGNAL_ON` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$02`.
- **Picture:** There is no frame yet.

#### Step 50 of 473, `frame.c` line 40: `TIA.vsync = SIGNAL_ON;`

```text
> stepWhile pc!=f26f      frame 0  line 48  cycle 3
F26D  sta vsync
A=02  X=00  Y=00  SP=FB  PC=F26F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `SIGNAL_ON` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off. `SIGNAL_ON` is `0x02`: Value that turns on vertical sync.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VSYNC` gets `$02`.
- **Picture:** There is no frame yet.

#### Step 51 of 473, `frame.c` line 41: `TIA.wsync = 0;`

```text
> stepWhile pc!=f273      frame 0  line 49  cycle 0
F26F  lda #$00
F271  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F273
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 52 of 473, `frame.c` line 42: `TIA.wsync = 0;`

```text
> stepWhile pc!=f275      frame 0  line 50  cycle 0
F273  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F275
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** There is no frame yet.

#### Step 53 of 473, `frame.c` line 43: `TIA.wsync = 0;`

```text
> stepWhile pc!=f277      frame 1  line 0  cycle 0
F275  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F277
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 54 of 473, `frame.c` line 44: `TIA.vsync = 0;`

```text
> stepWhile pc!=f279      frame 1  line 0  cycle 3
F277  sta vsync
A=00  X=00  Y=00  SP=FB  PC=F279
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `0` into `TIA.vsync`. `TIA.vsync` turns the signal for a new frame on or off.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `VSYNC` gets `$00`.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 55 of 473, `frame.c` line 45: `RIOT.tim64t = VBLANK_TICKS;`

```text
> stepWhile pc!=f27e      frame 1  line 0  cycle 9
F279  lda #$2a
F27B  sta TIM64T
A=2A  X=00  Y=00  SP=FB  PC=F27E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** Puts `VBLANK_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `VBLANK_TICKS` is `42`: Timer ticks for 36 vertical blank lines (36 * 76 / 64).
- **RAM:** Nothing in the RAM changes.
- **Chips:** `TIM64T` gets `$2A`.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 56 of 473, `frame.c` line 46: `}`

```text
> stepWhile pc!=f728      frame 1  line 0  cycle 15
F27E  rts
A=2A  X=00  Y=00  SP=FD  PC=F728
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7 27 F7 16 F0
```

- **What:** The end of the function `FrameBegin`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

#### Step 57 of 473, `main.c` line 61: `SoundUpdate();`

```text
> stepWhile pc!=f99d      frame 1  line 0  cycle 21
F728  jsr SoundUpdate
A=2A  X=00  Y=00  SP=FB  PC=F99D
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 00 F7*2A F7 16 F0
```

- **What:** Calls the function `SoundUpdate`: Plays one frame of the sound and the song. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, in the dark part at the left.

### `SoundUpdate` in `sound.c`

#### Step 58 of 473, `sound.c` line 104: `UpdateSong();`

```text
> stepWhile pc!=f9c9      frame 1  line 0  cycle 27
F99D  jsr UpdateSong
A=2A  X=00  Y=00  SP=F9  PC=F9C9
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*9F*F9 2A F7 16 F0
```

- **What:** Calls the function `UpdateSong`: Plays one frame of the winning song. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 13.

### `UpdateSong` in `sound.c`

#### Step 59 of 473, `sound.c` line 86: `if (g_note_left) {`

```text
> stepWhile pc!=f9dd      frame 1  line 0  cycle 34
F9C9  lda g_note_left
F9CC  beq $f9dd
A=00  X=00  Y=00  SP=F9  PC=F9DD
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** Is `g_note_left` true? Then the next part runs. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 34.

#### Step 60 of 473, `sound.c` line 93: `if (g_note == SONG_NOTES) {`

```text
> stepWhile pc!=f9e4      frame 1  line 0  cycle 42
F9DD  lda g_note
F9E0  cmp #$0f
F9E2  bne $f9e9
A=0F  X=00  Y=00  SP=F9  PC=F9E4
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** Is `g_note == SONG_NOTES` true? Then the next part runs. `g_note`: Next note of the song. `SONG_NOTES` is `15`: Notes in the song.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 58.

#### Step 61 of 473, `sound.c` line 94: `TIA.audv1 = 0;`

```text
> stepWhile pc!=f9e8      frame 1  line 0  cycle 47
F9E4  lda #$00
F9E6  sta audv1
A=00  X=00  Y=00  SP=F9  PC=F9E8
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV1` gets `$00`.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 73.

#### Step 62 of 473, `sound.c` line 95: `return;`

```text
> stepWhile pc!=f9a0      frame 1  line 0  cycle 53
F9E8  rts
A=00  X=00  Y=00  SP=FB  PC=F9A0
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 91.

#### Step 63 of 473, `sound.c` line 106: `TIA.audv0 = g_left > VOLUME_MAX ? VOLUME_MAX : g_left;`

```text
> stepWhile pc!=f9b1      frame 1  line 0  cycle 69
F9A0  lda g_left
F9A3  cmp #$10
F9A5  bcc $f9ac
F9AC  lda g_left
F9AF  sta audv0
A=00  X=00  Y=00  SP=FB  PC=F9B1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** Puts `g_left > VOLUME_MAX ? VOLUME_MAX : g_left` into `TIA.audv0`. `TIA.audv0` is the volume of the first voice. `g_left`: Frames until the sound ends. `VOLUME_MAX` is `15`: Loudest volume.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV0` gets `$00`.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 139.

#### Step 64 of 473, `sound.c` line 107: `if (g_left) {`

```text
> stepWhile pc!=f9c8      frame 1  line 1  cycle 0
F9B1  lda g_left
F9B4  beq $f9c8
A=00  X=00  Y=00  SP=FB  PC=F9C8
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** Is `g_left` true? Then the next part runs. `g_left`: Frames until the sound ends.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

#### Step 65 of 473, `sound.c` line 112: `}`

```text
> stepWhile pc!=f72b      frame 1  line 1  cycle 6
F9C8  rts
A=00  X=00  Y=00  SP=FD  PC=F72B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9 2A F7 16 F0
```

- **What:** The end of the function `SoundUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

#### Step 66 of 473, `main.c` line 62: `ShotUpdate();`

```text
> stepWhile pc!=f86a      frame 1  line 1  cycle 12
F72B  jsr ShotUpdate
A=00  X=00  Y=00  SP=FB  PC=F86A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7 9F F9*2D F7 16 F0
```

- **What:** Calls the function `ShotUpdate`: Moves both shots and checks what they hit. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

### `ShotUpdate` in `shot.c`

#### Step 67 of 473, `shot.c` line 114: `Fly(SHOT_BLAST);`

```text
> stepWhile pc!=f87a      frame 1  line 1  cycle 20
F86A  lda #$00
F86C  jsr Fly
A=00  X=00  Y=00  SP=F9  PC=F87A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   54 F7*6E*F8 2D F7 16 F0
```

- **What:** Calls the function `Fly`: Moves one shot and removes it at the screen edge. It gets `SHOT_BLAST`. After that, the program goes on here. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

### `Fly` in `shot.c`

#### Step 68 of 473, `shot.c` line 62: `static void Fly(unsigned char i) {`

```text
> stepWhile pc!=f87d      frame 1  line 1  cycle 50
F87A  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=00  X=00  Y=00  SP=F9  PC=F87D
$80  00 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *7C*F8 6E F8 2D F7 16 F0
```

- **What:** The function `Fly` begins here. Moves one shot and removes it at the screen edge. It gets the number `i`: Shot to move.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 82.

#### Step 69 of 473, `shot.c` line 63: `if (g_shot_ys[i] == ROW_NONE)`

```text
> stepWhile pc!=f887      frame 1  line 1  cycle 65
F87D  ldy #$00
F87F  lda (c_sp),y
F881  tay
F882  lda g_shot_ys,y
F885  cmp #$c8
A=C8  X=00  Y=00  SP=F9  PC=F887
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   7C F8 6E F8 2D F7 16 F0
```

- **What:** Is `g_shot_ys[i] == ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 127.

#### Step 70 of 473, `shot.c` line 64: `return;`

```text
> stepWhile pc!=f8d6      frame 1  line 1  cycle 68
F887  beq $f8d6
A=C8  X=00  Y=00  SP=F9  PC=F8D6
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   7C F8 6E F8 2D F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 136.

#### Step 71 of 473, `shot.c` line 72: `}`

```text
> stepWhile pc!=f86f      frame 1  line 2  cycle 9
F8D6  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=C8  X=00  Y=00  SP=FB  PC=F86F
$80  00 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   7C F8 6E F8 2D F7 16 F0
```

- **What:** The end of the function `Fly`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 2 after the vertical sync, in the dark part at the left.

#### Step 72 of 473, `shot.c` line 115: `Fly(SHOT_SPIT);`

```text
> stepWhile pc!=f87a      frame 1  line 2  cycle 17
F86F  lda #$01
F871  jsr Fly
A=01  X=00  Y=00  SP=F9  PC=F87A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   7C F8*73 F8 2D F7 16 F0
```

- **What:** Calls the function `Fly`: Moves one shot and removes it at the screen edge. It gets `SHOT_SPIT`. After that, the program goes on here. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 2 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f874` to go on.

#### Step 73 of 473, `shot.c` line 116: `CheckSpit();`

```text
> stepWhile pc!=f909      frame 1  line 3  cycle 12
F874  jsr CheckSpit
A=C8  X=00  Y=01  SP=F9  PC=F909
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8*76 F8 2D F7 16 F0
```

- **What:** Calls the function `CheckSpit`: Checks if the spit hits a rock or the keeper. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

### `CheckSpit` in `shot.c`

#### Step 74 of 473, `shot.c` line 96: `if (g_shot_ys[SHOT_SPIT] == ROW_NONE)`

```text
> stepWhile pc!=f90e      frame 1  line 3  cycle 18
F909  lda g_shot_ys+1
F90C  cmp #$c8
A=C8  X=00  Y=01  SP=F9  PC=F90E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Is `g_shot_ys[SHOT_SPIT] == ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

#### Step 75 of 473, `shot.c` line 97: `return;`

```text
> stepWhile pc!=f94e      frame 1  line 3  cycle 21
F90E  beq $f94e
A=C8  X=00  Y=01  SP=F9  PC=F94E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

#### Step 76 of 473, `shot.c` line 111: `}`

```text
> stepWhile pc!=f877      frame 1  line 3  cycle 27
F94E  rts
A=C8  X=00  Y=01  SP=FB  PC=F877
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** The end of the function `CheckSpit`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 13.

#### Step 77 of 473, `shot.c` line 117: `CheckBlast();`

```text
> stepWhile pc!=f8d9      frame 1  line 3  cycle 30
F877  jmp CheckBlast
A=C8  X=00  Y=01  SP=FB  PC=F8D9
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 00 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Calls the function `CheckBlast`: Checks if the blast hits the eel. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 22.

### `CheckBlast` in `shot.c`

#### Step 78 of 473, `shot.c` line 78: `unsigned char gap = g_shot_ys[SHOT_BLAST] - g_eel_y;`

```text
> stepWhile pc!=f8e3      frame 1  line 3  cycle 44
F8D9  lda g_shot_ys
F8DC  sec
F8DD  sbc g_eel_y
F8E0  sta M0001
A=C8  X=00  Y=01  SP=FB  PC=F8E3
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00*C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Makes a small variable `gap` for this function only, and puts `g_shot_ys[SHOT_BLAST] - g_eel_y` into it. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_eel_y`: Top row.
- **RAM:** `M0001` at `$D6` was 0 and is now **200**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 64.

#### Step 79 of 473, `shot.c` line 79: `if (gap > HIT_ROWS)`

```text
> stepWhile pc!=f8e5      frame 1  line 3  cycle 46
F8E3  cmp #$08
A=C8  X=00  Y=01  SP=FB  PC=F8E5
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Is `gap > HIT_ROWS` true? Then the next part runs. `HIT_ROWS` is `7`: Last row of a target that can be hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 70.

#### Step 80 of 473, `shot.c` line 80: `return;`

```text
> stepWhile pc!=f908      frame 1  line 3  cycle 50
F8E5  bcs $f908
A=C8  X=00  Y=01  SP=FB  PC=F908
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 82.

#### Step 81 of 473, `shot.c` line 87: `}`

```text
> stepWhile pc!=f72e      frame 1  line 3  cycle 56
F908  rts
A=C8  X=00  Y=01  SP=FD  PC=F72E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** The end of the function `CheckBlast`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 100.

#### Step 82 of 473, `main.c` line 63: `GateUpdate();`

```text
> stepWhile pc!=f2a4      frame 1  line 3  cycle 62
F72E  jsr GateUpdate
A=C8  X=00  Y=01  SP=FB  PC=F2A4
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8*30 F7 16 F0
```

- **What:** Calls the function `GateUpdate`: Opens a gate when the keeper has earned it. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 118.

### `GateUpdate` in `gate.c`

#### Step 83 of 473, `gate.c` line 63: `for (i = 0; i < GATE_COUNT; ++i) {`

```text
> stepWhile pc!=f2b0      frame 1  line 4  cycle 0
F2A4  lda #$00
F2A6  sta g_open+3
F2A9  lda g_open+3
F2AC  cmp #$03
F2AE  bcs $f300
A=00  X=00  Y=01  SP=FB  PC=F2B0
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 30 F7 16 F0
```

- **What:** A loop. It begins with `i = 0`. It goes on while `i < GATE_COUNT` is true, and does `++i` after each round. `GATE_COUNT` is `3`: Number of gates.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 4 after the vertical sync, in the dark part at the left.

#### Step 84 of 473, `gate.c` line 64: `if (g_open[i] || g_room != g_gate_rooms[i])`

```text
> stepWhile pc!=f2fa      frame 1  line 4  cycle 25
F2B0  ldy g_open+3
F2B3  lda g_open,y
F2B6  bne $f2fa
F2B8  lda g_room
F2BB  ldy g_open+3
F2BE  cmp g_gate_rooms,y
F2C1  bne $f2fa
A=00  X=00  Y=00  SP=FB  PC=F2FA
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 30 F7 16 F0
```

- **What:** Is `g_open[i] || g_room != g_gate_rooms[i]` true? Then the next part runs. `g_open`: Whether each gate has been opened. `g_room`: Number of the current room, such as ROOM_ROCKS. `g_gate_rooms`: Room of each gate: sluice, tower door, eel's lair.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 7.

#### Step 85 of 473, `gate.c` line 63: `for (i = 0; i < GATE_COUNT; ++i) {`

```text
> stepWhile pc!=f2b0      frame 1  line 4  cycle 42
F2FA  inc g_open+3
F2FD  jmp $f2a9
F2A9  lda g_open+3
F2AC  cmp #$03
F2AE  bcs $f300
A=01  X=00  Y=00  SP=FB  PC=F2B0
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00*01 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 30 F7 16 F0
```

- **What:** A loop. It begins with `i = 0`. It goes on while `i < GATE_COUNT` is true, and does `++i` after each round. `GATE_COUNT` is `3`: Number of gates.
- **RAM:** `g_open[3]` at `$AB` was 0 and is now **1**.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 58.

The program runs through lines that you know. Type `stepWhile pc!=f2c3` to go on.

#### Step 86 of 473, `gate.c` line 66: `if (IsOpenerAtGate(i)) {`

```text
> stepWhile pc!=f301      frame 1  line 5  cycle 0
F2C3  lda g_open+3
F2C6  jsr IsOpenerAtGate
A=01  X=00  Y=01  SP=F9  PC=F301
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8*C8*F2 30 F7 16 F0
```

- **What:** Is `IsOpenerAtGate(i)` true? Then the next part runs. `IsOpenerAtGate`: Checks if a gate opens now.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

### `IsOpenerAtGate` in `gate.c`

#### Step 87 of 473, `gate.c` line 47: `static unsigned char IsOpenerAtGate(unsigned char i) {`

```text
> stepWhile pc!=f304      frame 1  line 5  cycle 30
F301  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=01  X=00  Y=00  SP=F9  PC=F304
$80  00 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *03*F3 C8 F2 30 F7 16 F0
```

- **What:** The function `IsOpenerAtGate` begins here. Checks if a gate opens now. It gets the number `i`: Gate in the current room. It gives back: 1 if the keeper touches it with its item, or if it is the lair and the eel is dead. Else 0.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 22.

#### Step 88 of 473, `gate.c` line 48: `unsigned char gap = g_keeper_x - GATE_LEFT;`

```text
> stepWhile pc!=f30d      frame 1  line 5  cycle 42
F304  lda g_keeper_x
F307  sec
F308  sbc #$39
F30A  sta g_open+4
A=13  X=00  Y=00  SP=F9  PC=F30D
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01*13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Makes a small variable `gap` for this function only, and puts `g_keeper_x - GATE_LEFT` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `GATE_LEFT` is `57`: Farthest left column that still touches a gate.
- **RAM:** `g_open[4]` at `$AC` was 0 and is now **19**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 58.

#### Step 89 of 473, `gate.c` line 49: `if (i == GATE_LAIR)`

```text
> stepWhile pc!=f31e      frame 1  line 5  cycle 54
F30D  ldy #$00
F30F  lda (c_sp),y
F311  cmp #$02
F313  bne $f31e
A=01  X=00  Y=00  SP=F9  PC=F31E
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Is `i == GATE_LAIR` true? Then the next part runs. `GATE_LAIR` is `2`: Number of the eel's lair, which no item opens.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 94.

#### Step 90 of 473, `gate.c` line 51: `return g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN;`

```text
> stepWhile pc!=f33d      frame 1  line 5  cycle 74
F31E  lda (c_sp),y
F320  tay
F321  ldx #$00
F323  lda g_openers,y
F326  cmp g_item_held
F329  bne $f33d
A=03  X=00  Y=01  SP=F9  PC=F33D
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Leaves the function and gives back `g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_openers`: Item that opens each gate. `g_keeper_y`: Top row, 1 to 88. `g_touch_rows`: Keeper's row while touching each gate. `GATE_SPAN` is `38`: Columns from there to the farthest right one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 154.

#### Step 91 of 473, `gate.c` line 52: `return g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN;`

```text
> stepWhile pc!=f2c9      frame 1  line 6  cycle 17
F33D  txa
F33E  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=00  X=00  Y=01  SP=FB  PC=F2C9
$80  00 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Leaves the function and gives back `g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_openers`: Item that opens each gate. `g_keeper_y`: Top row, 1 to 88. `g_touch_rows`: Keeper's row while touching each gate. `GATE_SPAN` is `38`: Columns from there to the farthest right one.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 6 after the vertical sync, in the dark part at the left.

#### Step 92 of 473, `gate.c` line 66: `if (IsOpenerAtGate(i)) {`

```text
> stepWhile pc!=f2e0      frame 1  line 6  cycle 22
F2C9  tax
F2CA  beq $f2e0
A=00  X=00  Y=01  SP=FB  PC=F2E0
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Is `IsOpenerAtGate(i)` true? Then the next part runs. `IsOpenerAtGate`: Checks if a gate opens now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, in the dark part at the left.

#### Step 93 of 473, `gate.c` line 73: `g_room_first = g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i];`

```text
> stepWhile pc!=f2f1      frame 1  line 6  cycle 33
F2E0  ldy g_open+3
F2E3  lda g_open,y
F2E6  beq $f2f1
A=00  X=00  Y=01  SP=FB  PC=F2F1
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Puts `g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_open`: Whether each gate has been opened. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `g_shut_firsts`: First wall entry of each room with its gate shut.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 31.

#### Step 94 of 473, `gate.c` line 74: `g_room_first = g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i];`

```text
> stepWhile pc!=f2fa      frame 1  line 6  cycle 45
F2F1  ldy g_open+3
F2F4  lda g_shut_firsts,y
F2F7  sta g_room_first
A=60  X=00  Y=01  SP=FB  PC=F2FA
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00*60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Puts `g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_open`: Whether each gate has been opened. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `g_shut_firsts`: First wall entry of each room with its gate shut.
- **RAM:** `g_room_first` at `$CB` was 0 and is now **96**.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 67.

The program runs through lines that you know. Type `stepWhile pc!=f300` to go on.

#### Step 95 of 473, `gate.c` line 76: `}`

```text
> stepWhile pc!=f731      frame 1  line 7  cycle 36
F300  rts
A=03  X=00  Y=02  SP=FD  PC=F731
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** The end of the function `GateUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 40.

#### Step 96 of 473, `main.c` line 64: `ItemUpdate();`

```text
> stepWhile pc!=f3af      frame 1  line 7  cycle 42
F731  jsr ItemUpdate
A=03  X=00  Y=02  SP=FB  PC=F3AF
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2*33 F7 16 F0
```

- **What:** Calls the function `ItemUpdate`: Picks up, carries, drops and shows items. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 58.

### `ItemUpdate` in `item.c`

#### Step 97 of 473, `item.c` line 234: `UseButton();`

```text
> stepWhile pc!=f428      frame 1  line 7  cycle 48
F3AF  jsr UseButton
A=03  X=00  Y=02  SP=F9  PC=F428
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3*B1*F3 33 F7 16 F0
```

- **What:** Calls the function `UseButton`: Acts once each time the button goes down. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 76.

### `UseButton` in `item.c`

#### Step 98 of 473, `item.c` line 113: `if (TIA.inpt4 & BUTTON_UP) {`

```text
> stepWhile pc!=f42e      frame 1  line 7  cycle 55
F428  lda inpt4
F42A  and #$80
F42C  beq $f434
A=80  X=00  Y=02  SP=F9  PC=F42E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 33 F7 16 F0
```

- **What:** Is `TIA.inpt4 & BUTTON_UP` true? Then the next part runs. `TIA.inpt4` has the button of the joystick in bit 7, 0 while pressed. `BUTTON_UP` is `0x80`: Button bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 97.

#### Step 99 of 473, `item.c` line 114: `g_button_down = 0;`

```text
> stepWhile pc!=f433      frame 1  line 7  cycle 61
F42E  lda #$00
F430  sta g_button_down
A=00  X=00  Y=02  SP=F9  PC=F433
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 33 F7 16 F0
```

- **What:** Puts `0` into `g_button_down`. `g_button_down`: Whether the button was already down.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 115.

#### Step 100 of 473, `item.c` line 115: `return;`

```text
> stepWhile pc!=f3b2      frame 1  line 7  cycle 67
F433  rts
A=00  X=00  Y=02  SP=FB  PC=F3B2
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 133.

#### Step 101 of 473, `item.c` line 235: `CarryHeld();`

```text
> stepWhile pc!=f477      frame 1  line 7  cycle 73
F3B2  jsr CarryHeld
A=00  X=00  Y=02  SP=F9  PC=F477
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3*B4 F3 33 F7 16 F0
```

- **What:** Calls the function `CarryHeld`: Keeps the carried item at the keeper's position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 151.

### `CarryHeld` in `item.c`

#### Step 102 of 473, `item.c` line 140: `if (g_item_held == ITEM_NONE)`

```text
> stepWhile pc!=f47c      frame 1  line 8  cycle 3
F477  lda g_item_held
F47A  cmp #$04
A=04  X=00  Y=02  SP=F9  PC=F47C
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B4 F3 33 F7 16 F0
```

- **What:** Is `g_item_held == ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 103 of 473, `item.c` line 141: `return;`

```text
> stepWhile pc!=f499      frame 1  line 8  cycle 6
F47C  beq $f499
A=04  X=00  Y=02  SP=F9  PC=F499
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B4 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 104 of 473, `item.c` line 145: `}`

```text
> stepWhile pc!=f3b5      frame 1  line 8  cycle 12
F499  rts
A=04  X=00  Y=02  SP=FB  PC=F3B5
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B4 F3 33 F7 16 F0
```

- **What:** The end of the function `CarryHeld`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 105 of 473, `item.c` line 236: `ShowSprite();`

```text
> stepWhile pc!=f558      frame 1  line 8  cycle 18
F3B5  jsr ShowSprite
A=04  X=00  Y=02  SP=F9  PC=F558
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3*B7 F3 33 F7 16 F0
```

- **What:** Calls the function `ShowSprite`: Picks what the shared sprite shows in this frame. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

### `ShowSprite` in `item.c`

#### Step 106 of 473, `item.c` line 214: `g_enemy_turn = !g_enemy_turn;`

```text
> stepWhile pc!=f561      frame 1  line 8  cycle 44
F558  lda g_enemy_turn
F55B  jsr bnega
FB24  tax
FB25  bne $fb2a
FB27  lda #$01
FB29  rts
F55E  sta g_enemy_turn
A=01  X=00  Y=02  SP=F9  PC=F561
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00*01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *5D*F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `!g_enemy_turn` into `g_enemy_turn`. `g_enemy_turn`: Whether an enemy has the sprite in this frame.
- **RAM:** `g_enemy_turn` at `$BF` was 0 and is now **1**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 64.

#### Step 107 of 473, `item.c` line 215: `if (g_enemy_turn && ShowEnemy())`

```text
> stepWhile pc!=f531      frame 1  line 8  cycle 56
F561  lda g_enemy_turn
F564  beq $f56d
F566  jsr ShowEnemy
A=01  X=00  Y=02  SP=F7  PC=F531
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *68 F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_enemy_turn && ShowEnemy()` true? Then the next part runs. `g_enemy_turn`: Whether an enemy has the sprite in this frame. `ShowEnemy`: Shows the enemy of this room, if there is one.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 100.

### `ShowEnemy` in `item.c`

#### Step 108 of 473, `item.c` line 196: `if (g_room == ROOM_PIER) {`

```text
> stepWhile pc!=f542      frame 1  line 8  cycle 67
F531  ldx #$00
F533  lda g_room
F536  cmp #$01
F538  bne $f542
A=00  X=00  Y=02  SP=F7  PC=F542
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_room == ROOM_PIER` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_PIER` is `1`: Number of the Pier room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 133.

#### Step 109 of 473, `item.c` line 200: `if (g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f569      frame 1  line 9  cycle 8
F542  lda g_room
F545  cmp #$06
F547  bne $f54e
F54E  txa
F54F  rts
A=00  X=00  Y=02  SP=F9  PC=F569
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 110 of 473, `item.c` line 215: `if (g_enemy_turn && ShowEnemy())`

```text
> stepWhile pc!=f56d      frame 1  line 9  cycle 13
F569  tax
F56A  beq $f56d
A=00  X=00  Y=02  SP=F9  PC=F56D
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_enemy_turn && ShowEnemy()` true? Then the next part runs. `g_enemy_turn`: Whether an enemy has the sprite in this frame. `ShowEnemy`: Shows the enemy of this room, if there is one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 111 of 473, `item.c` line 217: `if (ShowNextItem() || ShowEnemy())`

```text
> stepWhile pc!=f4c0      frame 1  line 9  cycle 19
F56D  jsr ShowNextItem
A=00  X=00  Y=02  SP=F7  PC=F4C0
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `ShowNextItem() || ShowEnemy()` true? Then the next part runs. `ShowNextItem`: Shows the next item that is in this room. `ShowEnemy`: Shows the enemy of this room, if there is one.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

### `ShowNextItem` in `item.c`

#### Step 112 of 473, `item.c` line 170: `for (tries = ITEM_COUNT; tries; --tries) {`

```text
> stepWhile pc!=f4cc      frame 1  line 9  cycle 33
F4C0  ldx #$00
F4C2  lda #$04
F4C4  sta g_button_down+4
F4C7  lda g_button_down+4
F4CA  beq $f530
A=04  X=00  Y=02  SP=F7  PC=F4CC
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00*04 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** A loop. It begins with `tries = ITEM_COUNT`. It goes on while `tries` is true, and does `--tries` after each round. `ITEM_COUNT` is `4`: Number of items.
- **RAM:** `g_button_down[4]` at `$C4` was 0 and is now **4**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 31.

#### Step 113 of 473, `item.c` line 171: `if (++g_shown >= ITEM_COUNT)`

```text
> stepWhile pc!=f4db      frame 1  line 9  cycle 48
F4CC  inc g_shown
F4CF  lda g_shown
F4D2  cmp #$04
F4D4  bcc $f4db
A=01  X=00  Y=02  SP=F7  PC=F4DB
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50*01 01
$C0  00 04 00 00 04 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `++g_shown >= ITEM_COUNT` true? Then the next part runs. `g_shown`: Item that was last on screen. `ITEM_COUNT` is `4`: Number of items.
- **RAM:** `g_shown` at `$BE` was 0 and is now **1**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 76.

#### Step 114 of 473, `item.c` line 173: `if (g_item_rooms[g_shown] != g_room)`

```text
> stepWhile pc!=f4e4      frame 1  line 9  cycle 60
F4DB  ldy g_shown
F4DE  lda g_item_rooms,y
F4E1  cmp g_room
A=05  X=00  Y=01  SP=F7  PC=F4E4
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 01 01
$C0  00 04 00 00 04 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_item_rooms[g_shown] != g_room` true? Then the next part runs. `g_item_rooms`: Room of each item. `g_shown`: Item that was last on screen. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 112.

#### Step 115 of 473, `item.c` line 174: `continue;`

```text
> stepWhile pc!=f52a      frame 1  line 9  cycle 64
F4E4  bne $f52a
A=05  X=00  Y=01  SP=F7  PC=F52A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 01 01
$C0  00 04 00 00 04 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Skips the rest of this round and goes on with the next one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 124.

#### Step 116 of 473, `item.c` line 170: `for (tries = ITEM_COUNT; tries; --tries) {`

```text
> stepWhile pc!=f4cc      frame 1  line 10  cycle 3
F52A  dec g_button_down+4
F52D  jmp $f4c7
F4C7  lda g_button_down+4
F4CA  beq $f530
A=03  X=00  Y=01  SP=F7  PC=F4CC
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 01 01
$C0  00 04 00 00*03 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** A loop. It begins with `tries = ITEM_COUNT`. It goes on while `tries` is true, and does `--tries` after each round. `ITEM_COUNT` is `4`: Number of items.
- **RAM:** `g_button_down[4]` at `$C4` was 4 and is now **3**.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f4d6` to go on.

#### Step 117 of 473, `item.c` line 172: `g_shown = 0;`

```text
> stepWhile pc!=f4db||a!=$00      frame 1  line 11  cycle 39
F4D6  lda #$00
F4D8  sta g_shown
A=00  X=00  Y=03  SP=F7  PC=F4DB
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50*00 01
$C0  00 04 00 00 01 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `0` into `g_shown`. `g_shown`: Item that was last on screen.
- **RAM:** `g_shown` at `$BE` was 4 and is now **0**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 49.

The program runs through lines that you know. Type `stepWhile pc!=f530` to go on.

#### Step 118 of 473, `item.c` line 189: `}`

```text
> stepWhile pc!=f570      frame 1  line 12  cycle 2
F530  rts
A=00  X=00  Y=00  SP=F9  PC=F570
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** The end of the function `ShowNextItem`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

#### Step 119 of 473, `item.c` line 217: `if (ShowNextItem() || ShowEnemy())`

```text
> stepWhile pc!=f531      frame 1  line 12  cycle 12
F570  tax
F571  bne $f579
F573  jsr ShowEnemy
A=00  X=00  Y=00  SP=F7  PC=F531
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *75 F5 B7 F3 33 F7 16 F0
```

- **What:** Is `ShowNextItem() || ShowEnemy()` true? Then the next part runs. `ShowNextItem`: Shows the next item that is in this room. `ShowEnemy`: Shows the enemy of this room, if there is one.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f576` to go on.

#### Step 120 of 473, `item.c` line 217: `if (ShowNextItem() || ShowEnemy())`

```text
> stepWhile pc!=f57a      frame 1  line 12  cycle 45
F576  tax
F577  beq $f57a
A=00  X=00  Y=00  SP=F9  PC=F57A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Is `ShowNextItem() || ShowEnemy()` true? Then the next part runs. `ShowNextItem`: Shows the next item that is in this room. `ShowEnemy`: Shows the enemy of this room, if there is one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 67.

#### Step 121 of 473, `item.c` line 219: `g_item_shown_y = ROW_HIDDEN;`

```text
> stepWhile pc!=f57f      frame 1  line 12  cycle 51
F57A  lda #$c8
F57C  sta g_item_shown_y
A=C8  X=00  Y=00  SP=F9  PC=F57F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00*C8 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `ROW_HIDDEN` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `ROW_HIDDEN` is `200`: Row that hides the item, because it is off the screen.
- **RAM:** `g_item_shown_y` at `$B3` was 0 and is now **200**.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 85.

#### Step 122 of 473, `item.c` line 220: `}`

```text
> stepWhile pc!=f3b8      frame 1  line 12  cycle 57
F57F  rts
A=C8  X=00  Y=00  SP=FB  PC=F3B8
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** The end of the function `ShowSprite`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 103.

#### Step 123 of 473, `item.c` line 238: `g_item_floor_color = g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM;`

```text
> stepWhile pc!=f3bb      frame 1  line 12  cycle 61
F3B8  lda g_item_held
A=04  X=00  Y=00  SP=FB  PC=F3BB
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM` into `g_item_floor_color`. `g_item_floor_color`: Color of the item sprite in the floor. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `COLOR_FLOOR_ITEM` is `0x00`: Color of the carried item in the floor, black.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 115.

#### Step 124 of 473, `item.c` line 239: `g_item_floor_color = g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM;`

```text
> stepWhile pc!=f3c5      frame 1  line 12  cycle 73
F3BB  cmp #$04
F3BD  bne $f3c8
F3BF  ldy g_room
F3C2  lda g_room_walls,y
A=06  X=00  Y=00  SP=FB  PC=F3C5
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 00 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM` into `g_item_floor_color`. `g_item_floor_color`: Color of the item sprite in the floor. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `COLOR_FLOOR_ITEM` is `0x00`: Color of the carried item in the floor, black.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 151.

#### Step 125 of 473, `item.c` line 240: `g_item_floor_color = g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM;`

```text
> stepWhile pc!=f3cd      frame 1  line 13  cycle 4
F3C5  jmp $f3ca
F3CA  sta g_item_floor_color
A=06  X=00  Y=00  SP=FB  PC=F3CD
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00*06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM` into `g_item_floor_color`. `g_item_floor_color`: Color of the item sprite in the floor. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `COLOR_FLOOR_ITEM` is `0x00`: Color of the carried item in the floor, black.
- **RAM:** `g_item_floor_color` at `$B5` was 0 and is now **6**.
- **Picture:** The beam is in line 13 after the vertical sync, in the dark part at the left.

#### Step 126 of 473, `item.c` line 241: `}`

```text
> stepWhile pc!=f734      frame 1  line 13  cycle 10
F3CD  rts
A=06  X=00  Y=00  SP=FD  PC=F734
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3 33 F7 16 F0
```

- **What:** The end of the function `ItemUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 13 after the vertical sync, in the dark part at the left.

#### Step 127 of 473, `main.c` line 65: `KernelPlaceSprites();`

```text
> stepWhile pc!=fa05      frame 1  line 13  cycle 16
F734  jsr KernelPlaceSprites
A=06  X=00  Y=00  SP=FB  PC=FA05
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 B7 F3*36 F7 16 F0
```

- **What:** Calls the function `KernelPlaceSprites`: Moves the sprites, shots and side wall into place. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 13 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f737` to go on.

#### Step 128 of 473, `main.c` line 66: `FrameWaitVisible();`

```text
> stepWhile pc!=f27f      frame 1  line 19  cycle 15
F737  jsr FrameWaitVisible
A=50  X=00  Y=00  SP=FB  PC=F27F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 2F FA*39 F7 16 F0
```

- **What:** Calls the function `FrameWaitVisible`: Waits for the last line of vertical blank. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 19 after the vertical sync, in the dark part at the left.

### `FrameWaitVisible` in `frame.c`

#### Step 129 of 473, `frame.c` line 49: `WaitTimer();`

```text
> stepWhile pc!=f290      frame 1  line 19  cycle 21
F27F  jsr WaitTimer
A=50  X=00  Y=00  SP=F9  PC=F290
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5*81*F2 39 F7 16 F0
```

- **What:** Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 19 after the vertical sync, in the dark part at the left.

### `WaitTimer` in `frame.c`

#### Step 130 of 473, `frame.c` line 33: `while (!(RIOT.timint & TIMER_DONE)) {`

```text
> stepWhile pc!=f297      frame 1  line 35  cycle 46
F290  lda TIMINT
F293  and #$80
F295  beq WaitTimer
A=80  X=00  Y=00  SP=F9  PC=F297
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 39 F7 16 F0
```

- **What:** Repeats the next part while `!(RIOT.timint & TIMER_DONE)` is true, so not 0. `RIOT.timint` has bit 7 on when the time is over. `TIMER_DONE` is `0x80`: Timer flag bit that is set once time has run out.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 35 after the vertical sync, at pixel 70.

#### Step 131 of 473, `frame.c` line 35: `}`

```text
> stepWhile pc!=f282      frame 1  line 35  cycle 52
F297  rts
A=80  X=00  Y=00  SP=FB  PC=F282
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 39 F7 16 F0
```

- **What:** The end of the function `WaitTimer`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 35 after the vertical sync, at pixel 88.

#### Step 132 of 473, `frame.c` line 50: `TIA.wsync = 0;`

```text
> stepWhile pc!=f286      frame 1  line 36  cycle 0
F282  lda #$00
F284  sta wsync
A=00  X=00  Y=00  SP=FB  PC=F286
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 39 F7 16 F0
```

- **What:** Puts `0` into `TIA.wsync`. `TIA.wsync` stops the 6507 until the next scanline begins.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `WSYNC` gets `$00`.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

#### Step 133 of 473, `frame.c` line 51: `}`

```text
> stepWhile pc!=f73a      frame 1  line 36  cycle 6
F286  rts
A=00  X=00  Y=00  SP=FD  PC=F73A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 39 F7 16 F0
```

- **What:** The end of the function `FrameWaitVisible`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

#### Step 134 of 473, `main.c` line 67: `KernelDraw();`

```text
> stepWhile pc!=fa49      frame 1  line 36  cycle 12
F73A  jsr KernelDraw
A=00  X=00  Y=00  SP=FB  PC=FA49
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2*3C F7 16 F0
```

- **What:** Calls the function `KernelDraw`: Draws the room, sprites, shots and carried item. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 36 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f73d` to go on.

#### Step 135 of 473, `main.c` line 68: `FrameBeginOverscan();`

```text
> stepWhile pc!=f287      frame 2  line 178  cycle 34
F73D  jsr FrameBeginOverscan
A=00  X=5F  Y=27  SP=FB  PC=F287
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2*3F F7 16 F0
```

- **What:** Calls the function `FrameBeginOverscan`: Starts the overscan timer after the picture. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 34.

### `FrameBeginOverscan` in `frame.c`

#### Step 136 of 473, `frame.c` line 54: `RIOT.tim64t = OVERSCAN_TICKS;`

```text
> stepWhile pc!=f28c      frame 2  line 178  cycle 40
F287  lda #$22
F289  sta TIM64T
A=22  X=5F  Y=27  SP=FB  PC=F28C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 3F F7 16 F0
```

- **What:** Puts `OVERSCAN_TICKS` into `RIOT.tim64t`. `RIOT.tim64t` starts the timer, 64 cycles for each tick. `OVERSCAN_TICKS` is `34`: Timer ticks for 30 overscan lines (30 * 76 / 64).
- **RAM:** Nothing in the RAM changes.
- **Chips:** `TIM64T` gets `$22`.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 52.

#### Step 137 of 473, `frame.c` line 55: `}`

```text
> stepWhile pc!=f740      frame 2  line 178  cycle 46
F28C  rts
A=22  X=5F  Y=27  SP=FD  PC=F740
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 3F F7 16 F0
```

- **What:** The end of the function `FrameBeginOverscan`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 70.

#### Step 138 of 473, `main.c` line 69: `UpdateGame();`

```text
> stepWhile pc!=f704      frame 2  line 178  cycle 52
F740  jsr UpdateGame
A=22  X=5F  Y=27  SP=FB  PC=F704
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2*42 F7 16 F0
```

- **What:** Calls the function `UpdateGame`: Runs the game logic that fits in overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 88.

### `UpdateGame` in `main.c`

#### Step 139 of 473, `main.c` line 40: `if (!(RIOT.swchb & SWITCH_RESET)) {`

```text
> stepWhile pc!=f70e      frame 2  line 178  cycle 61
F704  lda SWCHB
F707  and #$01
F709  bne $f70e
A=01  X=5F  Y=27  SP=FB  PC=F70E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 42 F7 16 F0
```

- **What:** Is `!(RIOT.swchb & SWITCH_RESET)` true? Then the next part runs. `RIOT.swchb` has the switches of the console, 0 while pressed. `SWITCH_RESET` is `0x01`: Game Reset switch bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 115.

#### Step 140 of 473, `main.c` line 44: `if (g_lamp_lit) {`

```text
> stepWhile pc!=f716      frame 2  line 178  cycle 68
F70E  lda g_lamp_lit
F711  beq $f716
A=00  X=5F  Y=27  SP=FB  PC=F716
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 42 F7 16 F0
```

- **What:** Is `g_lamp_lit` true? Then the next part runs. `g_lamp_lit`: 1 once the lamp is lit and the game is won, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 136.

#### Step 141 of 473, `main.c` line 48: `KeeperUpdate();`

```text
> stepWhile pc!=f593      frame 2  line 178  cycle 74
F716  jsr KeeperUpdate
A=00  X=5F  Y=27  SP=F9  PC=F593
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5*18*F7 42 F7 16 F0
```

- **What:** Calls the function `KeeperUpdate`: Walks with the joystick and stops at walls. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 154.

### `KeeperUpdate` in `keeper.c`

#### Step 142 of 473, `keeper.c` line 133: `WalkSideways();`

```text
> stepWhile pc!=f5f9      frame 2  line 179  cycle 4
F593  jsr WalkSideways
A=00  X=5F  Y=27  SP=F7  PC=F5F9
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *95 F5 18 F7 42 F7 16 F0
```

- **What:** Calls the function `WalkSideways`: Walks left or right, also into the next room. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, in the dark part at the left.

### `WalkSideways` in `keeper.c`

#### Step 143 of 473, `keeper.c` line 82: `if (!(RIOT.swcha & JOY_LEFT)) {`

```text
> stepWhile pc!=f62d      frame 2  line 179  cycle 13
F5F9  lda SWCHA
F5FC  and #$40
F5FE  bne $f62d
A=40  X=5F  Y=27  SP=F7  PC=F62D
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `!(RIOT.swcha & JOY_LEFT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_LEFT` is `0x40`: Joystick left bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, in the dark part at the left.

#### Step 144 of 473, `keeper.c` line 91: `} else if (!(RIOT.swcha & JOY_RIGHT)) {`

```text
> stepWhile pc!=f65e      frame 2  line 179  cycle 22
F62D  lda SWCHA
F630  and #$80
F632  bne $f65e
A=80  X=5F  Y=27  SP=F7  PC=F65E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_RIGHT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, in the dark part at the left.

#### Step 145 of 473, `keeper.c` line 101: `}`

```text
> stepWhile pc!=f596      frame 2  line 179  cycle 28
F65E  rts
A=80  X=5F  Y=27  SP=F9  PC=F596
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** The end of the function `WalkSideways`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 16.

#### Step 146 of 473, `keeper.c` line 134: `WalkUpDown();`

```text
> stepWhile pc!=f65f      frame 2  line 179  cycle 31
F596  jmp WalkUpDown
A=80  X=5F  Y=27  SP=F9  PC=F65F
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Calls the function `WalkUpDown`: Walks up or down, also into the next room. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 25.

### `WalkUpDown` in `keeper.c`

#### Step 147 of 473, `keeper.c` line 107: `if (!(RIOT.swcha & JOY_UP)) {`

```text
> stepWhile pc!=f68c      frame 2  line 179  cycle 40
F65F  lda SWCHA
F662  and #$10
F664  bne $f68c
A=10  X=5F  Y=27  SP=F9  PC=F68C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `!(RIOT.swcha & JOY_UP)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_UP` is `0x10`: Joystick up bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 52.

#### Step 148 of 473, `keeper.c` line 114: `} else if (!(RIOT.swcha & JOY_DOWN)) {`

```text
> stepWhile pc!=f6b8      frame 2  line 179  cycle 49
F68C  lda SWCHA
F68F  and #$20
F691  bne $f6b8
A=20  X=5F  Y=27  SP=F9  PC=F6B8
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_DOWN)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 79.

#### Step 149 of 473, `keeper.c` line 122: `}`

```text
> stepWhile pc!=f719      frame 2  line 179  cycle 55
F6B8  rts
A=20  X=5F  Y=27  SP=FB  PC=F719
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** The end of the function `WalkUpDown`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 97.

#### Step 150 of 473, `main.c` line 49: `CrabUpdate();`

```text
> stepWhile pc!=f01a      frame 2  line 179  cycle 61
F719  jsr CrabUpdate
A=20  X=5F  Y=27  SP=F9  PC=F01A
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5*1B F7 42 F7 16 F0
```

- **What:** Calls the function `CrabUpdate`: Walks the crab and pinches the keeper. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 115.

### `CrabUpdate` in `crab.c`

#### Step 151 of 473, `crab.c` line 69: `if (g_room != ROOM_PIER)`

```text
> stepWhile pc!=f01f      frame 2  line 179  cycle 67
F01A  lda g_room
F01D  cmp #$01
A=00  X=5F  Y=27  SP=F9  PC=F01F
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1B F7 42 F7 16 F0
```

- **What:** Is `g_room != ROOM_PIER` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_PIER` is `1`: Number of the Pier room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 133.

#### Step 152 of 473, `crab.c` line 70: `return;`

```text
> stepWhile pc!=f037      frame 2  line 179  cycle 70
F01F  bne $f037
A=00  X=5F  Y=27  SP=F9  PC=F037
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1B F7 42 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 142.

#### Step 153 of 473, `crab.c` line 77: `}`

```text
> stepWhile pc!=f71c      frame 2  line 180  cycle 0
F037  rts
A=00  X=5F  Y=27  SP=FB  PC=F71C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1B F7 42 F7 16 F0
```

- **What:** The end of the function `CrabUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 154 of 473, `main.c` line 50: `EelUpdate();`

```text
> stepWhile pc!=f0b9      frame 2  line 180  cycle 6
F71C  jsr EelUpdate
A=00  X=5F  Y=27  SP=F9  PC=F0B9
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5*1E F7 42 F7 16 F0
```

- **What:** Calls the function `EelUpdate`: Moves the eel and its fight with the keeper. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

### `EelUpdate` in `eel.c`

#### Step 155 of 473, `eel.c` line 181: `if (g_room != ROOM_GROTTO) {`

```text
> stepWhile pc!=f0c0      frame 2  line 180  cycle 14
F0B9  lda g_room
F0BC  cmp #$06
F0BE  beq $f0cd
A=00  X=5F  Y=27  SP=F9  PC=F0C0
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Is `g_room != ROOM_GROTTO` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 156 of 473, `eel.c` line 183: `g_eel_x = HOME_X;`

```text
> stepWhile pc!=f0c5      frame 2  line 180  cycle 20
F0C0  lda #$48
F0C2  sta g_eel_x
A=48  X=5F  Y=27  SP=F9  PC=F0C5
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*48
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Puts `HOME_X` into `g_eel_x`. `g_eel_x`: Left edge in pixels. `HOME_X` is `72`: Start column, above the way down to the Wreck.
- **RAM:** `g_eel_x` at `$9F` was 0 and is now **72**.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 157 of 473, `eel.c` line 184: `g_eel_y = HOME_Y;`

```text
> stepWhile pc!=f0ca      frame 2  line 180  cycle 26
F0C5  lda #$40
F0C7  sta g_eel_y
A=40  X=5F  Y=27  SP=F9  PC=F0CA
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0 *40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Puts `HOME_Y` into `g_eel_y`. `g_eel_y`: Top row. `HOME_Y` is `64`: Start row.
- **RAM:** `g_eel_y` at `$A0` was 0 and is now **64**.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 10.

#### Step 158 of 473, `eel.c` line 185: `ShotClear();`

```text
> stepWhile pc!=f816      frame 2  line 180  cycle 29
F0CA  jmp ShotClear
A=40  X=5F  Y=27  SP=F9  PC=F816
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Calls the function `ShotClear`: Removes both shots. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 19.

The program runs through lines that you know. Type `stepWhile pc!=f71f` to go on.

#### Step 159 of 473, `main.c` line 51: `LampUpdate();`

```text
> stepWhile pc!=f6c2      frame 2  line 180  cycle 48
F71F  jmp LampUpdate
A=C8  X=5F  Y=27  SP=FB  PC=F6C2
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Calls the function `LampUpdate`: Lights the lamp when the keeper brings the lens. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 76.

### `LampUpdate` in `lamp.c`

#### Step 160 of 473, `lamp.c` line 33: `if (g_room == ROOM_TOWER && g_item_held == ITEM_LENS && g_keeper_y <= LAMP_ROW) {`

```text
> stepWhile pc!=f6d7      frame 2  line 180  cycle 57
F6C2  lda g_room
F6C5  cmp #$03
F6C7  bne $f6d7
A=00  X=5F  Y=27  SP=FB  PC=F6D7
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Is `g_room == ROOM_TOWER && g_item_held == ITEM_LENS && g_keeper_y <= LAMP_ROW` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_TOWER` is `3`: Number of the Tower room. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_LENS` is `2`: Number of the lens, which belongs in the tower. `g_keeper_y`: Top row, 1 to 88. `LAMP_ROW` is `40`: Keeper's row just below the lamp.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 103.

#### Step 161 of 473, `lamp.c` line 34: `if (g_room == ROOM_TOWER && g_item_held == ITEM_LENS && g_keeper_y <= LAMP_ROW) {`

```text
> stepWhile pc!=f743      frame 2  line 180  cycle 63
F6D7  rts
A=00  X=5F  Y=27  SP=FD  PC=F743
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Is `g_room == ROOM_TOWER && g_item_held == ITEM_LENS && g_keeper_y <= LAMP_ROW` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_TOWER` is `3`: Number of the Tower room. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_LENS` is `2`: Number of the lens, which belongs in the tower. `g_keeper_y`: Top row, 1 to 88. `LAMP_ROW` is `40`: Keeper's row just below the lamp.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 121.

#### Step 162 of 473, `main.c` line 70: `FrameWaitEnd();`

```text
> stepWhile pc!=f28d      frame 2  line 180  cycle 69
F743  jsr FrameWaitEnd
A=00  X=5F  Y=27  SP=FB  PC=F28D
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7*45 F7 16 F0
```

- **What:** Calls the function `FrameWaitEnd`: Waits for the last line of overscan. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 139.

### `FrameWaitEnd` in `frame.c`

#### Step 163 of 473, `frame.c` line 58: `WaitTimer();`

```text
> stepWhile pc!=f290      frame 2  line 180  cycle 72
F28D  jmp WaitTimer
A=00  X=5F  Y=27  SP=FB  PC=F290
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 45 F7 16 F0
```

- **What:** Calls the function `WaitTimer`: Waits until the timer has run out. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 148.

The program runs through lines that you know. Type `stepWhile pc!=f746` to go on.

#### Step 164 of 473, `main.c` line 71: `}`

```text
> stepWhile pc!=f725      frame 2  line 207  cycle 26
F746  jmp $f725
A=80  X=5F  Y=27  SP=FD  PC=F725
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 45 F7 16 F0
```

- **What:** The end of the loop, back to its beginning.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 207 after the vertical sync, at pixel 10.

---

**Stand in the Tower with the lens, below the lamp.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> ram $ca #3  g_room = 3
> ram $cb #36  g_room_first = 36
> ram $ad #2  g_item_held = 2
> ram $c5 #76  g_keeper_x = 76
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f6d0  here the steps begin
```

#### Step 165 of 473, `lamp.c` line 34: `if (g_room == ROOM_TOWER && g_item_held == ITEM_LENS && g_keeper_y <= LAMP_ROW) {`

```text
> stepWhile pc!=f6d8      frame 2  line 180  cycle 73
F6D0  lda g_keeper_y
F6D3  cmp #$29
F6D5  bcc $f6d8
A=28  X=5F  Y=27  SP=FB  PC=F6D8
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   00 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Is `g_room == ROOM_TOWER && g_item_held == ITEM_LENS && g_keeper_y <= LAMP_ROW` true? Then the next part runs. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_TOWER` is `3`: Number of the Tower room. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_LENS` is `2`: Number of the lens, which belongs in the tower. `g_keeper_y`: Top row, 1 to 88. `LAMP_ROW` is `40`: Keeper's row just below the lamp.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 151.

#### Step 166 of 473, `lamp.c` line 35: `g_lamp_lit = 1;`

```text
> stepWhile pc!=f6dd      frame 2  line 181  cycle 3
F6D8  lda #$01
F6DA  sta g_lamp_lit
A=01  X=5F  Y=27  SP=FB  PC=F6DD
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00  *01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Puts `1` into `g_lamp_lit`. `g_lamp_lit`: 1 once the lamp is lit and the game is won, else 0.
- **RAM:** `g_lamp_lit` at `$C8` was 0 and is now **1**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 167 of 473, `lamp.c` line 36: `SoundPlaySong();`

```text
> stepWhile pc!=f990      frame 2  line 181  cycle 6
F6DD  jmp SoundPlaySong
A=01  X=5F  Y=27  SP=FB  PC=F990
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Calls the function `SoundPlaySong`: Starts the winning song. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

### `SoundPlaySong` in `sound.c`

#### Step 168 of 473, `sound.c` line 77: `TIA.audc1 = TONE_PURE;`

```text
> stepWhile pc!=f994      frame 2  line 181  cycle 11
F990  lda #$04
F992  sta audc1
A=04  X=5F  Y=27  SP=FB  PC=F994
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Puts `TONE_PURE` into `TIA.audc1`. `TIA.audc1` is the type of the second voice. `TONE_PURE` is `4`: Sound type of a pure tone.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDC1` gets `$04`.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 169 of 473, `sound.c` line 78: `g_note = 0;`

```text
> stepWhile pc!=f999      frame 2  line 181  cycle 17
F994  lda #$00
F996  sta g_note
A=00  X=5F  Y=27  SP=FB  PC=F999
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00*00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Puts `0` into `g_note`. `g_note`: Next note of the song.
- **RAM:** `g_note` at `$DB` was 15 and is now **0**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 170 of 473, `sound.c` line 79: `g_note_left = 0;`

```text
> stepWhile pc!=f99c      frame 2  line 181  cycle 21
F999  sta g_note_left
A=00  X=5F  Y=27  SP=FB  PC=F99C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** Puts `0` into `g_note_left`. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 171 of 473, `sound.c` line 80: `}`

```text
> stepWhile pc!=f743      frame 2  line 181  cycle 27
F99C  rts
A=00  X=5F  Y=27  SP=FD  PC=F743
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 1E F7 42 F7 16 F0
```

- **What:** The end of the function `SoundPlaySong`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 13.

The program runs through lines that you know. Type `stepWhile pc!=f9e9` to go on.

#### Step 172 of 473, `sound.c` line 97: `TIA.audf1 = g_notes[g_note];`

```text
> stepWhile pc!=f9f1      frame 3  line 0  cycle 54
F9E9  ldy g_note
F9EC  lda g_notes,y
F9EF  sta audf1
A=1D  X=5F  Y=00  SP=F9  PC=F9F1
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 9F F9 2A F7 16 F0
```

- **What:** Puts `g_notes[g_note]` into `TIA.audf1`. `TIA.audf1` is the pitch of the second voice. `g_notes`: Pitch of each note in the winning song. `g_note`: Next note of the song.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDF1` gets `$1D`.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 94.

#### Step 173 of 473, `sound.c` line 98: `TIA.audv1 = VOLUME_SONG;`

```text
> stepWhile pc!=f9f5      frame 3  line 0  cycle 59
F9F1  lda #$0a
F9F3  sta audv1
A=0A  X=5F  Y=00  SP=F9  PC=F9F5
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 00 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 9F F9 2A F7 16 F0
```

- **What:** Puts `VOLUME_SONG` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice. `VOLUME_SONG` is `10`: Loudness of the song.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV1` gets `$0A`.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 109.

#### Step 174 of 473, `sound.c` line 99: `g_note_left = g_beats[g_note] * BEAT;`

```text
> stepWhile pc!=fa01      frame 3  line 1  cycle 1
F9F5  ldy g_note
F9F8  lda g_beats,y
F9FB  asl a
F9FC  asl a
F9FD  asl a
F9FE  sta g_note_left
A=10  X=5F  Y=00  SP=F9  PC=FA01
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 00*10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 9F F9 2A F7 16 F0
```

- **What:** Puts `g_beats[g_note] * BEAT` into `g_note_left`. `g_note_left`: Frames until the next note. `g_beats`: Length of each note in beats. `g_note`: Next note of the song. `BEAT` is `8`: Frames in the shortest note.
- **RAM:** `g_note_left` at `$DC` was 0 and is now **16**.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

#### Step 175 of 473, `sound.c` line 100: `++g_note;`

```text
> stepWhile pc!=fa04      frame 3  line 1  cycle 7
FA01  inc g_note
A=10  X=5F  Y=00  SP=F9  PC=FA04
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00*01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 9F F9 2A F7 16 F0
```

- **What:** Adds 1 to `g_note`. `g_note`: Next note of the song.
- **RAM:** `g_note` at `$DB` was 0 and is now **1**.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

#### Step 176 of 473, `sound.c` line 101: `}`

```text
> stepWhile pc!=f9a0      frame 3  line 1  cycle 13
FA04  rts
A=10  X=5F  Y=00  SP=FB  PC=F9A0
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 9F F9 2A F7 16 F0
```

- **What:** The end of the function `UpdateSong`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f47e` to go on.

#### Step 177 of 473, `item.c` line 142: `g_item_rooms[g_item_held] = g_room;`

```text
> stepWhile pc!=f487      frame 3  line 7  cycle 0
F47E  ldy g_item_held
F481  lda g_room
F484  sta g_item_rooms,y
A=03  X=5F  Y=02  SP=F9  PC=F487
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05  *03 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 B4 F3 33 F7 16 F0
```

- **What:** Puts `g_room` into `g_item_rooms[g_item_held]`. `g_item_rooms`: Room of each item. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** `g_item_rooms[2]` at `$B0` was 7 and is now **3**.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

#### Step 178 of 473, `item.c` line 143: `g_xs[g_item_held] = g_keeper_x;`

```text
> stepWhile pc!=f490      frame 3  line 7  cycle 13
F487  ldy g_item_held
F48A  lda g_keeper_x
F48D  sta g_xs,y
A=4C  X=5F  Y=02  SP=F9  PC=F490
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 00 C8 00 06 4C 20  *4C 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 B4 F3 33 F7 16 F0
```

- **What:** Puts `g_keeper_x` into `g_xs[g_item_held]`. `g_xs`: Left edge of each item. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** `g_xs[2]` at `$B8` was 36 and is now **76**.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

#### Step 179 of 473, `item.c` line 144: `g_ys[g_item_held] = g_keeper_y;`

```text
> stepWhile pc!=f499      frame 3  line 7  cycle 26
F490  ldy g_item_held
F493  lda g_keeper_y
F496  sta g_ys,y
A=28  X=5F  Y=02  SP=F9  PC=F499
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 00 C8 00 06 4C 20   4C 78 2C 48*28 50 00 01
$C0  00 04 00 00 00 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 B4 F3 33 F7 16 F0
```

- **What:** Puts `g_keeper_y` into `g_ys[g_item_held]`. `g_ys`: Top row of each item. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_keeper_y`: Top row, 1 to 88.
- **RAM:** `g_ys[2]` at `$BC` was 36 and is now **40**.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 10.

The program runs through lines that you know. Type `stepWhile pc!=f4e6` to go on.

#### Step 180 of 473, `item.c` line 175: `g_item_shown_x = g_xs[g_shown];`

```text
> stepWhile pc!=f4ef      frame 3  line 9  cycle 29
F4E6  ldy g_shown
F4E9  lda g_xs,y
F4EC  sta g_item_shown_x
A=4C  X=00  Y=02  SP=F7  PC=F4EF
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06*4C C8 00 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_xs[g_shown]` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `g_xs`: Left edge of each item. `g_shown`: Item that was last on screen.
- **RAM:** `g_item_shown_x` at `$B2` was 0 and is now **76**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 19.

#### Step 181 of 473, `item.c` line 176: `g_item_shown_y = g_ys[g_shown];`

```text
> stepWhile pc!=f4f8      frame 3  line 9  cycle 41
F4EF  ldy g_shown
F4F2  lda g_ys,y
F4F5  sta g_item_shown_y
A=28  X=00  Y=02  SP=F7  PC=F4F8
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C*28 00 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_ys[g_shown]` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `g_ys`: Top row of each item. `g_shown`: Item that was last on screen.
- **RAM:** `g_item_shown_y` at `$B3` was 200 and is now **40**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 55.

#### Step 182 of 473, `item.c` line 178: `if (g_item_shown_y > LAST_Y)`

```text
> stepWhile pc!=f501      frame 3  line 9  cycle 47
F4F8  cmp #$51
F4FA  bcc $f501
A=28  X=00  Y=02  SP=F7  PC=F501
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 00 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_item_shown_y > LAST_Y` true? Then the next part runs. `g_item_shown_y`: Top row of the item on screen. `LAST_Y` is `80`: Lowest row of a sprite above the floor.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 73.

#### Step 183 of 473, `item.c` line 180: `g_item_shown_art = g_shown << 3;`

```text
> stepWhile pc!=f50a      frame 3  line 9  cycle 61
F501  lda g_shown
F504  asl a
F505  asl a
F506  asl a
F507  sta g_item_shown_art
A=10  X=00  Y=02  SP=F7  PC=F50A
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28*10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_shown << 3` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `g_shown`: Item that was last on screen.
- **RAM:** `g_item_shown_art` at `$B4` was 0 and is now **16**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 115.

#### Step 184 of 473, `item.c` line 181: `TIA.colup1 = g_colors[g_shown];`

```text
> stepWhile pc!=f512      frame 3  line 9  cycle 72
F50A  ldy g_shown
F50D  lda g_colors,y
F510  sta colup1
A=AE  X=00  Y=02  SP=F7  PC=F512
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_colors[g_shown]` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `g_colors`: Iron, red, pale glass and brass. `g_shown`: Item that was last on screen.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$AE`.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 148.

#### Step 185 of 473, `item.c` line 182: `TIA.refp1 = 0;`

```text
> stepWhile pc!=f516      frame 3  line 10  cycle 1
F512  lda #$00
F514  sta refp1
A=00  X=00  Y=02  SP=F7  PC=F516
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `0` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP1` gets `$00`.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

#### Step 186 of 473, `item.c` line 183: `TIA.nusiz1 = SIZE_ITEM;`

```text
> stepWhile pc!=f51a      frame 3  line 10  cycle 6
F516  lda #$20
F518  sta nusiz1
A=20  X=00  Y=02  SP=F7  PC=F51A
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `SIZE_ITEM` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_ITEM` is `0x20`: Normal width, and a shot four pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ1` gets `$20`.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

#### Step 187 of 473, `item.c` line 184: `if (g_shown == g_item_held)`

```text
> stepWhile pc!=f522      frame 3  line 10  cycle 16
F51A  lda g_shown
F51D  cmp g_item_held
F520  bne $f527
A=02  X=00  Y=02  SP=F7  PC=F522
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_shown == g_item_held` true? Then the next part runs. `g_shown`: Item that was last on screen. `g_item_held`: Item the keeper carries, or ITEM_NONE.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

#### Step 188 of 473, `item.c` line 185: `HoldOut();`

```text
> stepWhile pc!=f49a      frame 3  line 10  cycle 22
F522  jsr HoldOut
A=02  X=00  Y=02  SP=F5  PC=F49A
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00*24*F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Calls the function `HoldOut`: Moves the shown item in front of the keeper. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

### `HoldOut` in `item.c`

#### Step 189 of 473, `item.c` line 153: `if (g_keeper_faces_left) {`

```text
> stepWhile pc!=f4ac      frame 3  line 10  cycle 29
F49A  lda g_keeper_faces_left
F49D  beq $f4ac
A=00  X=00  Y=02  SP=F5  PC=F4AC
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 4C 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_keeper_faces_left` true? Then the next part runs. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 19.

#### Step 190 of 473, `item.c` line 157: `g_item_shown_x += KEEPER_WIDTH;`

```text
> stepWhile pc!=f4b5      frame 3  line 10  cycle 41
F4AC  lda #$08
F4AE  clc
F4AF  adc g_item_shown_x
F4B2  sta g_item_shown_x
A=54  X=00  Y=02  SP=F5  PC=F4B5
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06*54 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Adds `KEEPER_WIDTH` to `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** `g_item_shown_x` at `$B2` was 76 and is now **84**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 55.

#### Step 191 of 473, `item.c` line 160: `if (g_item_shown_x > LAST_X)`

```text
> stepWhile pc!=f4bf      frame 3  line 10  cycle 46
F4B5  cmp #$99
F4B7  bcc $f4bf
A=54  X=00  Y=02  SP=F5  PC=F4BF
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Is `g_item_shown_x > LAST_X` true? Then the next part runs. `g_item_shown_x`: Left edge of the item on screen. `LAST_X` is `152`: Farthest right column of a sprite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 70.

#### Step 192 of 473, `item.c` line 162: `}`

```text
> stepWhile pc!=f525      frame 3  line 10  cycle 52
F4BF  rts
A=54  X=00  Y=02  SP=F7  PC=F525
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** The end of the function `HoldOut`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 88.

#### Step 193 of 473, `item.c` line 186: `return 1;`

```text
> stepWhile pc!=f570      frame 3  line 10  cycle 62
F525  ldx #$00
F527  lda #$01
F529  rts
A=01  X=00  Y=02  SP=F9  PC=F570
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 118.

The program runs through lines that you know. Type `stepWhile pc!=f579` to go on.

#### Step 194 of 473, `item.c` line 218: `return;`

```text
> stepWhile pc!=f3b8      frame 3  line 10  cycle 73
F579  rts
A=01  X=01  Y=02  SP=FB  PC=F3B8
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 06 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 151.

The program runs through lines that you know. Type `stepWhile pc!=f3c8` to go on.

#### Step 195 of 473, `item.c` line 240: `g_item_floor_color = g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM;`

```text
> stepWhile pc!=f3cd      frame 3  line 11  cycle 12
F3C8  lda #$00
F3CA  sta g_item_floor_color
A=00  X=01  Y=02  SP=FB  PC=F3CD
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10*00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_item_held == ITEM_NONE ? g_room_walls[g_room] : COLOR_FLOOR_ITEM` into `g_item_floor_color`. `g_item_floor_color`: Color of the item sprite in the floor. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item. `g_room_walls`: Wall color of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `COLOR_FLOOR_ITEM` is `0x00`: Color of the carried item in the floor, black.
- **RAM:** `g_item_floor_color` at `$B5` was 6 and is now **0**.
- **Picture:** The beam is in line 11 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f713` to go on.

#### Step 196 of 473, `main.c` line 45: `LampShine();`

```text
> stepWhile pc!=f6e0      frame 3  line 229  cycle 70
F713  jmp LampShine
A=01  X=5F  Y=17  SP=FB  PC=F6E0
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 81 F2 42 F7 16 F0
```

- **What:** Calls the function `LampShine`: Makes the lit lamp glow slowly. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 229 after the vertical sync, at pixel 142.

### `LampShine` in `lamp.c`

#### Step 197 of 473, `lamp.c` line 42: `++g_time;`

```text
> stepWhile pc!=f6e3      frame 3  line 230  cycle 0
F6E0  inc g_time
A=01  X=5F  Y=17  SP=FB  PC=F6E3
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01*01 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 81 F2 42 F7 16 F0
```

- **What:** Adds 1 to `g_time`. `g_time`: Counts frames while the lamp is lit.
- **RAM:** `g_time` at `$C9` was 0 and is now **1**.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 198 of 473, `lamp.c` line 43: `TIA.colubk = ((g_time >> 2) & BRIGHTNESS) | COLOR_LIGHT;`

```text
> stepWhile pc!=f6ee      frame 3  line 230  cycle 15
F6E3  lda g_time
F6E6  lsr a
F6E7  lsr a
F6E8  and #$0e
F6EA  ora #$10
F6EC  sta colubk
A=10  X=5F  Y=17  SP=FB  PC=F6EE
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 01 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 81 F2 42 F7 16 F0
```

- **What:** Puts `((g_time >> 2) & BRIGHTNESS) | COLOR_LIGHT` into `TIA.colubk`. `TIA.colubk` is the color of the background. `g_time`: Counts frames while the lamp is lit. `BRIGHTNESS` is `0x0E`: Brightness bits of a color. `COLOR_LIGHT` is `0x10`: Darkest color of the light, yellow.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUBK` gets `$10`.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

#### Step 199 of 473, `lamp.c` line 44: `}`

```text
> stepWhile pc!=f743      frame 3  line 230  cycle 21
F6EE  rts
A=10  X=5F  Y=17  SP=FD  PC=F743
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 01 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 10 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 81 F2 42 F7 16 F0
```

- **What:** The end of the function `LampShine`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 230 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f9ce` to go on.

#### Step 200 of 473, `sound.c` line 87: `--g_note_left;`

```text
> stepWhile pc!=f9d1      frame 4  line 0  cycle 39
F9CE  dec g_note_left
A=10  X=5F  Y=17  SP=F9  PC=F9D1
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 01 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01*0F 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 9F F9 2A F7 16 F0
```

- **What:** Takes 1 away from `g_note_left`. `g_note_left`: Frames until the next note.
- **RAM:** `g_note_left` at `$DC` was 16 and is now **15**.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 49.

#### Step 201 of 473, `sound.c` line 89: `if (g_note_left == 1)`

```text
> stepWhile pc!=fa04      frame 4  line 0  cycle 49
F9D1  lda g_note_left
F9D4  cmp #$01
F9D6  bne $fa04
A=0F  X=5F  Y=17  SP=F9  PC=FA04
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 03 4C 28 00   01 01 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 0F 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 9F F9 2A F7 16 F0
```

- **What:** Is `g_note_left == 1` true? Then the next part runs. `g_note_left`: Frames until the next note.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f9d8` to go on.

#### Step 202 of 473, `sound.c` line 90: `TIA.audv1 = 0;`

```text
> stepWhile pc!=f9dc      frame 18  line 0  cycle 52
F9D8  lda #$00
F9DA  sta audv1
A=00  X=5F  Y=17  SP=F9  PC=F9DC
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 01 4C 28 00   01 0F 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 01 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 9F F9 2A F7 16 F0
```

- **What:** Puts `0` into `TIA.audv1`. `TIA.audv1` is the volume of the second voice.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDV1` gets `$00`.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 88.

#### Step 203 of 473, `sound.c` line 91: `return;`

```text
> stepWhile pc!=f9a0      frame 18  line 0  cycle 58
F9DC  rts
A=00  X=5F  Y=17  SP=FB  PC=F9A0
$80  17 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 02 02 05   03 06 54 28 10 00 4C 20   4C 78 2C 48 28 50 02 00
$C0  00 04 00 00 01 4C 28 00   01 0F 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 01 01 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 9F F9 2A F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 0 after the vertical sync, at pixel 106.

---

**Stand in the Grotto with the foghorn, to the left of the eel, and press the button.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> joy0Fire 0  button is held
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $ad #1  g_item_held = 1
> ram $c5 #30  g_keeper_x = 30
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f315  here the steps begin
```

#### Step 204 of 473, `gate.c` line 50: `return !g_eel_health;`

```text
> stepWhile pc!=f343      frame 3  line 6  cycle 47
F315  lda g_eel_health
F318  jsr bnega
FB24  tax
FB25  bne $fb2a
FB2A  ldx #$00
FB2C  txa
FB2D  rts
F31B  jmp $f343
A=00  X=00  Y=00  SP=F9  PC=F343
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 02 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   00 00 06 48 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00  *1A F3 C8 F2 30 F7 16 F0
```

- **What:** Leaves the function and gives back `!g_eel_health`. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 73.

#### Step 205 of 473, `gate.c` line 52: `return g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN;`

```text
> stepWhile pc!=f345      frame 3  line 6  cycle 49
F343  ldx #$00
A=00  X=00  Y=00  SP=F9  PC=F345
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 02 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   00 00 06 48 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 C8 F2 30 F7 16 F0
```

- **What:** Leaves the function and gives back `g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_openers`: Item that opens each gate. `g_keeper_y`: Top row, 1 to 88. `g_touch_rows`: Keeper's row while touching each gate. `GATE_SPAN` is `38`: Columns from there to the farthest right one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 79.

#### Step 206 of 473, `gate.c` line 53: `}`

```text
> stepWhile pc!=f2c9      frame 3  line 6  cycle 66
F345  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=00  X=00  Y=00  SP=FB  PC=F2C9
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 02 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   00 00 06 48 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 C8 F2 30 F7 16 F0
```

- **What:** The end of the function `IsOpenerAtGate`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 130.

The program runs through lines that you know. Type `stepWhile pc!=f434` to go on.

#### Step 207 of 473, `item.c` line 117: `if (g_button_down)`

```text
> stepWhile pc!=f437      frame 3  line 7  cycle 67
F434  lda g_button_down
A=00  X=00  Y=02  SP=F9  PC=F437
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** Is `g_button_down` true? Then the next part runs. `g_button_down`: Whether the button was already down.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 133.

#### Step 208 of 473, `item.c` line 118: `return;`

```text
> stepWhile pc!=f439      frame 3  line 7  cycle 69
F437  bne $f476
A=00  X=00  Y=02  SP=F9  PC=F439
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 139.

#### Step 209 of 473, `item.c` line 119: `g_button_down = 1;`

```text
> stepWhile pc!=f43e      frame 3  line 7  cycle 75
F439  lda #$01
F43B  sta g_button_down
A=01  X=00  Y=02  SP=F9  PC=F43E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0 *01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** Puts `1` into `g_button_down`. `g_button_down`: Whether the button was already down.
- **RAM:** `g_button_down` at `$C0` was 0 and is now **1**.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 157.

#### Step 210 of 473, `item.c` line 120: `if (g_item_held == ITEM_NONE) {`

```text
> stepWhile pc!=f454      frame 3  line 8  cycle 8
F43E  lda g_item_held
F441  cmp #$04
F443  bne $f454
A=01  X=00  Y=02  SP=F9  PC=F454
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** Is `g_item_held == ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 211 of 473, `item.c` line 124: `} else if (g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f45b      frame 3  line 8  cycle 16
F454  lda g_item_held
F457  cmp #$01
F459  bne $f46c
A=01  X=00  Y=02  SP=F9  PC=F45B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 212 of 473, `item.c` line 125: `} else if (g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f467      frame 3  line 8  cycle 30
F45B  lda g_room
F45E  cmp #$06
F460  bne $f46c
F462  lda g_eel_health
F465  beq $f46c
A=03  X=00  Y=02  SP=F9  PC=F467
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 22.

#### Step 213 of 473, `item.c` line 126: `ShotFire(SHOT_BLAST);`

```text
> stepWhile pc!=f81f      frame 3  line 8  cycle 35
F467  lda #$00
F469  jmp ShotFire
A=00  X=00  Y=02  SP=F9  PC=F81F
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   1A F3 B1 F3 33 F7 16 F0
```

- **What:** Calls the function `ShotFire`: Fires a shot, unless that one is still flying. It gets `SHOT_BLAST`. After that, the program goes on here. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 37.

### `ShotFire` in `shot.c`

#### Step 214 of 473, `shot.c` line 42: `void __fastcall__ ShotFire(unsigned char shot) {`

```text
> stepWhile pc!=f822      frame 3  line 8  cycle 65
F81F  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=00  X=00  Y=00  SP=F9  PC=F822
$80  27 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*00   00 00 00 00 00 00 00 00  *21*F8 B1 F3 33 F7 16 F0
```

- **What:** The function `ShotFire` begins here. Fires a shot, unless that one is still flying. It gets the number `shot`: SHOT_BLAST or SHOT_SPIT.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 127.

#### Step 215 of 473, `shot.c` line 43: `if (g_shot_ys[shot] != ROW_NONE)`

```text
> stepWhile pc!=f82c      frame 3  line 9  cycle 4
F822  ldy #$00
F824  lda (c_sp),y
F826  tay
F827  lda g_shot_ys,y
F82A  cmp #$c8
A=C8  X=00  Y=00  SP=F9  PC=F82C
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Is `g_shot_ys[shot] != ROW_NONE` true? Then the next part runs. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 216 of 473, `shot.c` line 44: `return;`

```text
> stepWhile pc!=f82e      frame 3  line 9  cycle 6
F82C  bne $f867
A=C8  X=00  Y=00  SP=F9  PC=F82E
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 217 of 473, `shot.c` line 45: `if (shot == SHOT_BLAST) {`

```text
> stepWhile pc!=f834      frame 3  line 9  cycle 15
F82E  ldy #$00
F830  lda (c_sp),y
F832  bne $f84d
A=00  X=00  Y=00  SP=F9  PC=F834
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Is `shot == SHOT_BLAST` true? Then the next part runs. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 218 of 473, `shot.c` line 46: `g_shot_xs[SHOT_BLAST] = g_keeper_x;`

```text
> stepWhile pc!=f83a      frame 3  line 9  cycle 23
F834  lda g_keeper_x
F837  sta g_shot_xs
A=1E  X=00  Y=00  SP=F9  PC=F83A
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00  *1E 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_keeper_x` into `g_shot_xs[SHOT_BLAST]`. `g_shot_xs`: Column of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** `g_shot_xs` at `$D0` was 0 and is now **30**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 1.

#### Step 219 of 473, `shot.c` line 47: `g_shot_ys[SHOT_BLAST] = g_keeper_y + MUZZLE_ROW;`

```text
> stepWhile pc!=f843      frame 3  line 9  cycle 35
F83A  lda g_keeper_y
F83D  clc
F83E  adc #$03
F840  sta g_shot_ys
A=41  X=00  Y=00  SP=F9  PC=F843
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00*41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_keeper_y + MUZZLE_ROW` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_y`: Top row, 1 to 88. `MUZZLE_ROW` is `3`: Rows from the top of the shooter to its shot.
- **RAM:** `g_shot_ys` at `$D2` was 200 and is now **65**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 37.

#### Step 220 of 473, `shot.c` line 48: `g_lefts[SHOT_BLAST] = g_keeper_faces_left;`

```text
> stepWhile pc!=f849      frame 3  line 9  cycle 43
F843  lda g_keeper_faces_left
F846  sta g_lefts
A=00  X=00  Y=00  SP=F9  PC=F849
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_keeper_faces_left` into `g_lefts[SHOT_BLAST]`. `g_lefts`: Whether each shot flies left. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 61.

#### Step 221 of 473, `shot.c` line 49: `SoundPlay(SOUND_BLAST);`

```text
> stepWhile pc!=f84a      frame 3  line 9  cycle 45
F849  tya
A=00  X=00  Y=00  SP=F9  PC=F84A
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_BLAST`. After that, the program goes on here. `SOUND_BLAST` is `0`: Foghorn blast.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 67.

#### Step 222 of 473, `shot.c` line 50: `return;`

```text
> stepWhile pc!=f864      frame 3  line 9  cycle 48
F84A  jmp $f864
A=00  X=00  Y=00  SP=F9  PC=F864
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   21 F8 B1 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 76.

#### Step 223 of 473, `shot.c` line 55: `SoundPlay(SOUND_SPIT);`

```text
> stepWhile pc!=f95f      frame 3  line 9  cycle 54
F864  jsr SoundPlay
A=00  X=00  Y=00  SP=F7  PC=F95F
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00  *66 F8 B1 F3 33 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_SPIT`. After that, the program goes on here. `SOUND_SPIT` is `1`: Eel spitting.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 94.

### `SoundPlay` in `sound.c`

#### Step 224 of 473, `sound.c` line 69: `void __fastcall__ SoundPlay(unsigned char sound) {`

```text
> stepWhile pc!=f962      frame 3  line 10  cycle 8
F95F  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=00  X=00  Y=00  SP=F7  PC=F962
$80  27 00*EE 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00*61*F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** The function `SoundPlay` begins here. Starts a sound, in place of the one playing. It gets the number `sound`: Number of the sound, such as SOUND_BLAST.
- **RAM:** `c_sp` at `$82` was 239 and is now **238**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

#### Step 225 of 473, `sound.c` line 70: `TIA.audc0 = g_types[sound];`

```text
> stepWhile pc!=f96c      frame 3  line 10  cycle 24
F962  ldy #$00
F964  lda (c_sp),y
F966  tay
F967  lda g_types,y
F96A  sta audc0
A=01  X=00  Y=00  SP=F7  PC=F96C
$80  27 00 EE 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 61 F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_types[sound]` into `TIA.audc0`. `TIA.audc0` is the type of the first voice. `g_types`: Type of each sound: tone, buzz or noise.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDC0` gets `$01`.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 4.

#### Step 226 of 473, `sound.c` line 71: `g_pitch = g_pitches[sound];`

```text
> stepWhile pc!=f977      frame 3  line 10  cycle 41
F96C  ldy #$00
F96E  lda (c_sp),y
F970  tay
F971  lda g_pitches,y
F974  sta g_pitch
A=14  X=00  Y=00  SP=F7  PC=F977
$80  27 00 EE 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00*14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 61 F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_pitches[sound]` into `g_pitch`. `g_pitch`: Pitch of the sound. `g_pitches`: First pitch of each sound.
- **RAM:** `g_pitch` at `$D9` was 0 and is now **20**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 55.

#### Step 227 of 473, `sound.c` line 72: `g_slide = g_slides[sound];`

```text
> stepWhile pc!=f982      frame 3  line 10  cycle 58
F977  ldy #$00
F979  lda (c_sp),y
F97B  tay
F97C  lda g_slides,y
F97F  sta g_slide
A=00  X=00  Y=00  SP=F7  PC=F982
$80  27 00 EE 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   00 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 61 F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_slides[sound]` into `g_slide`. `g_slide`: Added to the pitch every frame. `g_slides`: Pitch change of each sound.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 106.

#### Step 228 of 473, `sound.c` line 73: `g_left = g_lengths[sound];`

```text
> stepWhile pc!=f98d      frame 3  line 10  cycle 75
F982  ldy #$00
F984  lda (c_sp),y
F986  tay
F987  lda g_lengths,y
F98A  sta g_left
A=10  X=00  Y=00  SP=F7  PC=F98D
$80  27 00 EE 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00  *10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 61 F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_lengths[sound]` into `g_left`. `g_left`: Frames until the sound ends. `g_lengths`: Length of each sound in frames.
- **RAM:** `g_left` at `$D8` was 0 and is now **16**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 157.

#### Step 229 of 473, `sound.c` line 74: `}`

```text
> stepWhile pc!=f867      frame 3  line 11  cycle 16
F98D  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=10  X=00  Y=00  SP=F9  PC=F867
$80  27 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 61 F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** The end of the function `SoundPlay`.
- **RAM:** `c_sp` at `$82` was 238 and is now **239**.
- **Picture:** The beam is in line 11 after the vertical sync, in the dark part at the left.

#### Step 230 of 473, `shot.c` line 56: `}`

```text
> stepWhile pc!=f3b2      frame 3  line 11  cycle 33
F867  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=10  X=00  Y=00  SP=FB  PC=F3B2
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  01 04 00 00 00 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 61 F9   66 F8 B1 F3 33 F7 16 F0
```

- **What:** The end of the function `ShotFire`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 31.

The program runs through lines that you know. Type `stepWhile pc!=f0cd` to go on.

#### Step 231 of 473, `eel.c` line 188: `if (!g_eel_health)`

```text
> stepWhile pc!=f0d0      frame 3  line 231  cycle 19
F0CD  lda g_eel_health
A=03  X=5F  Y=0F  SP=F9  PC=F0D0
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 1E F7 42 F7 16 F0
```

- **What:** Is `!g_eel_health` true? Then the next part runs. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 232 of 473, `eel.c` line 189: `return;`

```text
> stepWhile pc!=f0d2      frame 3  line 231  cycle 21
F0D0  beq $f0ec
A=03  X=5F  Y=0F  SP=F9  PC=F0D2
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 1E F7 42 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 233 of 473, `eel.c` line 190: `++g_time;`

```text
> stepWhile pc!=f0d5      frame 3  line 231  cycle 27
F0D2  inc g_eel_health+1
A=03  X=5F  Y=0F  SP=F9  PC=F0D5
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03*01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 1E F7 42 F7 16 F0
```

- **What:** Adds 1 to `g_time`. `g_time`: Counts frames.
- **RAM:** `g_eel_health[1]` at `$A3` was 0 and is now **1**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 13.

#### Step 234 of 473, `eel.c` line 191: `if (g_flash)`

```text
> stepWhile pc!=f0dd      frame 3  line 231  cycle 34
F0D5  lda g_flash
F0D8  beq $f0dd
A=00  X=5F  Y=0F  SP=F9  PC=F0DD
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   95 F5 1E F7 42 F7 16 F0
```

- **What:** Is `g_flash` true? Then the next part runs. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 34.

#### Step 235 of 473, `eel.c` line 193: `Swim();`

```text
> stepWhile pc!=f227      frame 3  line 231  cycle 40
F0DD  jsr Swim
A=00  X=5F  Y=0F  SP=F7  PC=F227
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5  *DF*F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `Swim`: Swims for one frame. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 52.

### `Swim` in `eel.c`

#### Step 236 of 473, `eel.c` line 141: `if (g_flash)`

```text
> stepWhile pc!=f22f      frame 3  line 231  cycle 47
F227  lda g_flash
F22A  beq $f22f
A=00  X=5F  Y=0F  SP=F7  PC=F22F
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   DF F0 1E F7 42 F7 16 F0
```

- **What:** Is `g_flash` true? Then the next part runs. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 73.

#### Step 237 of 473, `eel.c` line 143: `else if ((g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear()))`

```text
> stepWhile pc!=f245      frame 3  line 231  cycle 56
F22F  lda g_eel_health+1
F232  and #$01
F234  bne $f245
A=01  X=5F  Y=0F  SP=F7  PC=F245
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `(g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 100.

#### Step 238 of 473, `eel.c` line 145: `Chase();`

```text
> stepWhile pc!=f1a1      frame 3  line 231  cycle 59
F245  jmp Chase
A=01  X=5F  Y=0F  SP=F7  PC=F1A1
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   DF F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `Chase`: Swims toward the keeper. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 109.

### `Chase` in `eel.c`

#### Step 239 of 473, `eel.c` line 102: `SwimSideways(g_keeper_x > MAX_X ? MAX_X : g_keeper_x);`

```text
> stepWhile pc!=f147      frame 3  line 232  cycle 2
F1A1  lda g_keeper_x
F1A4  cmp #$89
F1A6  bcc $f1ad
F1AD  lda g_keeper_x
F1B0  jsr SwimSideways
A=1E  X=5F  Y=0F  SP=F5  PC=F147
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00*B2*F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `SwimSideways`: Swims one pixel toward a column. It gets `g_keeper_x > MAX_X ? MAX_X : g_keeper_x`. After that, the program goes on here. `g_keeper_x`: Left edge in pixels, 0 to 152. `MAX_X` is `136`: Farthest right column, as the eel is 16 pixels wide.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

### `SwimSideways` in `eel.c`

#### Step 240 of 473, `eel.c` line 70: `static void SwimSideways(unsigned char x) {`

```text
> stepWhile pc!=f14a      frame 3  line 232  cycle 32
F147  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=1E  X=5F  Y=00  SP=F5  PC=F14A
$80  0F 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*1E   00 00 00 00*49*F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** The function `SwimSideways` begins here. Swims one pixel toward a column. It gets the number `x`: Column to reach.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 28.

#### Step 241 of 473, `eel.c` line 71: `if (g_eel_x < x) {`

```text
> stepWhile pc!=f15a      frame 3  line 232  cycle 46
F14A  lda g_eel_x
F14D  ldy #$00
F14F  cmp (c_sp),y
F151  bcs $f15a
A=48  X=5F  Y=00  SP=F5  PC=F15A
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Is `g_eel_x < x` true? Then the next part runs. `g_eel_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 70.

#### Step 242 of 473, `eel.c` line 74: `} else if (g_eel_x > x) {`

```text
> stepWhile pc!=f163      frame 3  line 232  cycle 59
F15A  lda g_eel_x
F15D  cmp (c_sp),y
F15F  bcc $f16b
F161  beq $f16b
A=48  X=5F  Y=00  SP=F5  PC=F163
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `g_eel_x > x` true? Then the next part runs. `g_eel_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 109.

#### Step 243 of 473, `eel.c` line 75: `--g_eel_x;`

```text
> stepWhile pc!=f166      frame 3  line 232  cycle 65
F163  dec g_eel_x
A=48  X=5F  Y=00  SP=F5  PC=F166
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*47
$A0  40 00 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Takes 1 away from `g_eel_x`. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_eel_x` at `$9F` was 72 and is now **71**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 127.

#### Step 244 of 473, `eel.c` line 76: `g_eel_left = 1;`

```text
> stepWhile pc!=f16b      frame 3  line 232  cycle 71
F166  lda #$01
F168  sta g_eel_left
A=01  X=5F  Y=00  SP=F5  PC=F16B
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  40*01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Puts `1` into `g_eel_left`. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** `g_eel_left` at `$A1` was 0 and is now **1**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 145.

#### Step 245 of 473, `eel.c` line 78: `}`

```text
> stepWhile pc!=f1b3      frame 3  line 233  cycle 12
F16B  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=01  X=5F  Y=00  SP=F7  PC=F1B3
$80  0F 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  40 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** The end of the function `SwimSideways`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

#### Step 246 of 473, `eel.c` line 103: `SwimUpDown(g_keeper_y);`

```text
> stepWhile pc!=f16e      frame 3  line 233  cycle 19
F1B3  lda g_keeper_y
F1B6  jmp SwimUpDown
A=3E  X=5F  Y=00  SP=F7  PC=F16E
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  40 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 1E   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `SwimUpDown`: Swims one row toward another row. It gets `g_keeper_y`. After that, the program goes on here. `g_keeper_y`: Top row, 1 to 88.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

### `SwimUpDown` in `eel.c`

#### Step 247 of 473, `eel.c` line 84: `static void SwimUpDown(unsigned char y) {`

```text
> stepWhile pc!=f171      frame 3  line 233  cycle 49
F16E  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=3E  X=5F  Y=00  SP=F7  PC=F171
$80  0F 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  40 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*3E   00 00 00 00 49 F1*70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** The function `SwimUpDown` begins here. Swims one row toward another row. It gets the number `y`: Row to reach.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 79.

#### Step 248 of 473, `eel.c` line 85: `if (g_eel_y < y)`

```text
> stepWhile pc!=f180      frame 3  line 233  cycle 63
F171  lda g_eel_y
F174  ldy #$00
F176  cmp (c_sp),y
F178  bcs $f180
A=40  X=5F  Y=00  SP=F7  PC=F180
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  40 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Is `g_eel_y < y` true? Then the next part runs. `g_eel_y`: Top row.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 121.

#### Step 249 of 473, `eel.c` line 87: `else if (g_eel_y > y)`

```text
> stepWhile pc!=f189      frame 3  line 234  cycle 0
F180  lda g_eel_y
F183  cmp (c_sp),y
F185  bcc $f18c
F187  beq $f18c
A=40  X=5F  Y=00  SP=F7  PC=F189
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  40 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `g_eel_y > y` true? Then the next part runs. `g_eel_y`: Top row.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

#### Step 250 of 473, `eel.c` line 88: `--g_eel_y;`

```text
> stepWhile pc!=f18c      frame 3  line 234  cycle 6
F189  dec g_eel_y
A=40  X=5F  Y=00  SP=F7  PC=F18C
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0 *3F 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Takes 1 away from `g_eel_y`. `g_eel_y`: Top row.
- **RAM:** `g_eel_y` at `$A0` was 64 and is now **63**.
- **Picture:** The beam is in line 234 after the vertical sync, in the dark part at the left.

#### Step 251 of 473, `eel.c` line 89: `}`

```text
> stepWhile pc!=f0e0      frame 3  line 234  cycle 23
F18C  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=40  X=5F  Y=00  SP=F9  PC=F0E0
$80  0F 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** The end of the function `SwimUpDown`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 1.

#### Step 252 of 473, `eel.c` line 194: `if (IsKeeperCaught()) {`

```text
> stepWhile pc!=f1f0      frame 3  line 234  cycle 29
F0E0  jsr IsKeeperCaught
A=40  X=5F  Y=00  SP=F7  PC=F1F0
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1  *E2 F0 1E F7 42 F7 16 F0
```

- **What:** Is `IsKeeperCaught()` true? Then the next part runs. `IsKeeperCaught`: Checks if the eel touches the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 19.

### `IsKeeperCaught` in `eel.c`

#### Step 253 of 473, `eel.c` line 125: `unsigned char gap = g_keeper_x + BITE_LEFT;`

```text
> stepWhile pc!=f1f9      frame 3  line 234  cycle 41
F1F0  lda g_keeper_x
F1F3  clc
F1F4  adc #$05
F1F6  sta g_flash+2
A=23  X=5F  Y=00  SP=F7  PC=F1F9
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00*23 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Makes a small variable `gap` for this function only, and puts `g_keeper_x + BITE_LEFT` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `BITE_LEFT` is `5`: Pixels left of the eel where it can bite.
- **RAM:** `g_flash[2]` at `$A6` was 0 and is now **35**.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 55.

#### Step 254 of 473, `eel.c` line 126: `gap -= g_eel_x;`

```text
> stepWhile pc!=f205      frame 3  line 234  cycle 57
F1F9  lda g_eel_x
F1FC  eor #$ff
F1FE  sec
F1FF  adc g_flash+2
F202  sta g_flash+2
A=DC  X=5F  Y=00  SP=F7  PC=F205
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00*DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_flash[2]` at `$A6` was 35 and is now **220**.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 103.

#### Step 255 of 473, `eel.c` line 127: `if (gap > BITE_WIDTH)`

```text
> stepWhile pc!=f209      frame 3  line 234  cycle 61
F205  cmp #$13
F207  bcc $f20d
A=DC  X=5F  Y=00  SP=F7  PC=F209
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Is `gap > BITE_WIDTH` true? Then the next part runs. `BITE_WIDTH` is `18`: Width of the whole bite, in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 115.

#### Step 256 of 473, `eel.c` line 128: `return 0;`

```text
> stepWhile pc!=f0e3      frame 3  line 234  cycle 71
F209  ldx #$00
F20B  txa
F20C  rts
A=00  X=00  Y=00  SP=F9  PC=F0E3
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 145.

#### Step 257 of 473, `eel.c` line 194: `if (IsKeeperCaught()) {`

```text
> stepWhile pc!=f0e9      frame 3  line 235  cycle 0
F0E3  tax
F0E4  beq $f0e9
A=00  X=00  Y=00  SP=F9  PC=F0E9
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Is `IsKeeperCaught()` true? Then the next part runs. `IsKeeperCaught`: Checks if the eel touches the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 258 of 473, `eel.c` line 198: `Spit();`

```text
> stepWhile pc!=f248      frame 3  line 235  cycle 3
F0E9  jmp Spit
A=00  X=00  Y=00  SP=F9  PC=F248
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 00   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `Spit`: Spits now and then, if it faces the keeper. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

### `Spit` in `eel.c`

#### Step 259 of 473, `eel.c` line 152: `unsigned char left = g_keeper_x < g_eel_x;`

```text
> stepWhile pc!=f254      frame 3  line 235  cycle 34
F248  lda g_keeper_x
F24B  cmp g_eel_x
F24E  jsr boolult
FB81  bcc ret1
FB6A  ldx #$00
FB6C  lda #$01
FB6E  rts
F251  sta g_flash+3
A=01  X=00  Y=00  SP=F9  PC=F254
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC*01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1  *50*F2 1E F7 42 F7 16 F0
```

- **What:** Makes a small variable `left` for this function only, and puts `g_keeper_x < g_eel_x` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_flash[3]` at `$A7` was 0 and is now **1**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 34.

#### Step 260 of 473, `eel.c` line 153: `if (!(g_time & SPIT_WAIT) && left == g_eel_left)`

```text
> stepWhile pc!=f71f      frame 3  line 235  cycle 49
F254  lda g_eel_health+1
F257  and #$1f
F259  bne $f263
F263  rts
A=01  X=00  Y=00  SP=FB  PC=F71F
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   50 F2 1E F7 42 F7 16 F0
```

- **What:** Is `!(g_time & SPIT_WAIT) && left == g_eel_left` true? Then the next part runs. `g_time`: Counts frames. `SPIT_WAIT` is `0x1F`: Time bits that are 0 once every 32 frames. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f9b6` to go on.

#### Step 261 of 473, `sound.c` line 108: `--g_left;`

```text
> stepWhile pc!=f9b9      frame 4  line 1  cycle 5
F9B6  dec g_left
A=10  X=00  Y=00  SP=FB  PC=F9B9
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00  *0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   50 F2 9F F9 2A F7 16 F0
```

- **What:** Takes 1 away from `g_left`. `g_left`: Frames until the sound ends.
- **RAM:** `g_left` at `$D8` was 16 and is now **15**.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

#### Step 262 of 473, `sound.c` line 109: `TIA.audf0 = g_pitch;`

```text
> stepWhile pc!=f9be      frame 4  line 1  cycle 12
F9B9  lda g_pitch
F9BC  sta audf0
A=14  X=00  Y=00  SP=FB  PC=F9BE
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   50 F2 9F F9 2A F7 16 F0
```

- **What:** Puts `g_pitch` into `TIA.audf0`. `TIA.audf0` is the pitch of the first voice. `g_pitch`: Pitch of the sound.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `AUDF0` gets `$14`.
- **Picture:** The beam is in line 1 after the vertical sync, in the dark part at the left.

#### Step 263 of 473, `sound.c` line 110: `g_pitch += g_slide;`

```text
> stepWhile pc!=f9c8      frame 4  line 1  cycle 26
F9BE  lda g_slide
F9C1  clc
F9C2  adc g_pitch
F9C5  sta g_pitch
A=14  X=00  Y=00  SP=FB  PC=F9C8
$80  0F 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   50 F2 9F F9 2A F7 16 F0
```

- **What:** Adds `g_slide` to `g_pitch`. `g_pitch`: Pitch of the sound. `g_slide`: Added to the pitch every frame.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 1 after the vertical sync, at pixel 10.

The program runs through lines that you know. Type `stepWhile pc!=f889` to go on.

#### Step 264 of 473, `shot.c` line 65: `if (g_lefts[i])`

```text
> stepWhile pc!=f8ab      frame 4  line 2  cycle 33
F889  ldy #$00
F88B  lda (c_sp),y
F88D  tay
F88E  lda g_lefts,y
F891  beq $f8ab
A=00  X=00  Y=00  SP=F9  PC=F8AB
$80  0F 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   1E 00 41 C8 00 00 88 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 49 F1 70 F1   7C F8 6E F8 2D F7 16 F0
```

- **What:** Is `g_lefts[i]` true? Then the next part runs. `g_lefts`: Whether each shot flies left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 2 after the vertical sync, at pixel 31.

#### Step 265 of 473, `shot.c` line 68: `g_shot_xs[i] += SPEED;`

```text
> stepWhile pc!=f8c2      frame 4  line 2  cycle 70
F8AB  lda #$d0
F8AD  ldx #$00
F8AF  ldy #$00
F8B1  clc
F8B2  adc (c_sp),y
F8B4  bcc $f8b7
F8B7  sta ptr1
F8B9  stx $8b
F8BB  lda (ptr1),y
F8BD  clc
F8BE  adc #$03
F8C0  sta (ptr1),y
A=21  X=00  Y=00  SP=F9  PC=F8C2
$80  0F 00 EF 00 00 00 00 00   00 00*D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00  *21 00 41 C8 00 00 88 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 49 F1 70 F1   7C F8 6E F8 2D F7 16 F0
```

- **What:** Adds `SPEED` to `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame.
- **RAM:** `ptr1` at `$8A` was 189 and is now **208**. `g_shot_xs` at `$D0` was 30 and is now **33**.
- **Picture:** The beam is in line 2 after the vertical sync, at pixel 142.

#### Step 266 of 473, `shot.c` line 70: `if (g_shot_xs[i] > LAST_X)`

```text
> stepWhile pc!=f8d6      frame 4  line 3  cycle 10
F8C2  lda (c_sp),y
F8C4  tay
F8C5  lda g_shot_xs,y
F8C8  cmp #$9d
F8CA  bcc $f8d6
A=21  X=00  Y=00  SP=F9  PC=F8D6
$80  0F 00 EF 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 88 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 49 F1 70 F1   7C F8 6E F8 2D F7 16 F0
```

- **What:** Is `g_shot_xs[i] > LAST_X` true? Then the next part runs. `g_shot_xs`: Column of each shot. `LAST_X` is `156`: Farthest right column of a shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f8e7` to go on.

#### Step 267 of 473, `shot.c` line 81: `gap = g_shot_xs[SHOT_BLAST] + HIT_LEFT;`

```text
> stepWhile pc!=f8f0      frame 4  line 5  cycle 2
F8E7  lda g_shot_xs
F8EA  clc
F8EB  adc #$03
F8ED  sta M0001
A=24  X=00  Y=01  SP=FB  PC=F8F0
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00*24 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `g_shot_xs[SHOT_BLAST] + HIT_LEFT` into `gap`. `g_shot_xs`: Column of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `HIT_LEFT` is `3`: Pixels a shot may touch left of its target.
- **RAM:** `M0001` at `$D6` was 2 and is now **36**.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 268 of 473, `shot.c` line 82: `gap -= g_eel_x;`

```text
> stepWhile pc!=f8fc      frame 4  line 5  cycle 18
F8F0  lda g_eel_x
F8F3  eor #$ff
F8F5  sec
F8F6  adc M0001
F8F9  sta M0001
A=DD  X=00  Y=01  SP=FB  PC=F8FC
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00*DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels.
- **RAM:** `M0001` at `$D6` was 36 and is now **221**.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 269 of 473, `shot.c` line 83: `if (gap > HIT_EEL)`

```text
> stepWhile pc!=f8fe      frame 4  line 5  cycle 20
F8FC  cmp #$13
A=DD  X=00  Y=01  SP=FB  PC=F8FE
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Is `gap > HIT_EEL` true? Then the next part runs. `HIT_EEL` is `18`: Width in which a shot hits the eel.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 270 of 473, `shot.c` line 84: `return;`

```text
> stepWhile pc!=f908      frame 4  line 5  cycle 23
F8FE  bcs $f908
A=DD  X=00  Y=01  SP=FB  PC=F908
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 1.

The program runs through lines that you know. Type `stepWhile pc!=f476` to go on.

#### Step 271 of 473, `item.c` line 131: `}`

```text
> stepWhile pc!=f3b2      frame 4  line 9  cycle 49
F476  rts
A=01  X=00  Y=02  SP=FB  PC=F3B2
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 00
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 70 F1   1A F3 B1 F3 33 F7 16 F0
```

- **What:** The end of the function `UseButton`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f550` to go on.

#### Step 272 of 473, `item.c` line 201: `EelShow();`

```text
> stepWhile pc!=f114      frame 4  line 11  cycle 32
F550  jsr EelShow
A=03  X=00  Y=01  SP=F5  PC=F114
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1*52*F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Calls the function `EelShow`: Gives the item sprite to the eel for this frame. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 28.

### `EelShow` in `eel.c`

#### Step 273 of 473, `eel.c` line 202: `g_item_shown_x = g_eel_x;`

```text
> stepWhile pc!=f11a      frame 4  line 11  cycle 40
F114  lda g_eel_x
F117  sta g_item_shown_x
A=47  X=00  Y=01  SP=F5  PC=F11A
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06*47 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_eel_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_item_shown_x` at `$B2` was 38 and is now **71**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 52.

#### Step 274 of 473, `eel.c` line 203: `g_item_shown_y = g_eel_y;`

```text
> stepWhile pc!=f120      frame 4  line 11  cycle 48
F11A  lda g_eel_y
F11D  sta g_item_shown_y
A=3F  X=00  Y=01  SP=F5  PC=F120
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47*3F 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_eel_y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen, or past the last row. `g_eel_y`: Top row.
- **RAM:** `g_item_shown_y` at `$B3` was 62 and is now **63**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 76.

#### Step 275 of 473, `eel.c` line 204: `g_item_shown_art = (g_time & ART_SWITCH) + ART_EEL;`

```text
> stepWhile pc!=f12b      frame 4  line 11  cycle 62
F120  lda g_eel_health+1
F123  and #$08
F125  clc
F126  adc #$20
F128  sta g_item_shown_art
A=20  X=00  Y=01  SP=F5  PC=F12B
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F*20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `(g_time & ART_SWITCH) + ART_EEL` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `g_time`: Counts frames. `ART_SWITCH` is `0x08`: Time bit that switches between the two pictures. `ART_EEL` is `32`: First picture row of the eel in g_item_art.
- **RAM:** `g_item_shown_art` at `$B4` was 8 and is now **32**.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 118.

#### Step 276 of 473, `eel.c` line 205: `TIA.colup1 = g_flash ? COLOR_HURT : COLOR_EEL;`

```text
> stepWhile pc!=f139      frame 4  line 11  cycle 74
F12B  lda g_flash
F12E  beq $f135
F135  lda #$3a
F137  sta colup1
A=3A  X=00  Y=01  SP=F5  PC=F139
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_flash ? COLOR_HURT : COLOR_EEL` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `g_flash`: Frames that the eel still flashes after a hit. `COLOR_HURT` is `0x0E`: Eel color while it flashes, white. `COLOR_EEL` is `0x3A`: Eel color, orange.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$3A`.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 154.

#### Step 277 of 473, `eel.c` line 206: `TIA.nusiz1 = SIZE_EEL;`

```text
> stepWhile pc!=f13d      frame 4  line 12  cycle 3
F139  lda #$25
F13B  sta nusiz1
A=25  X=00  Y=01  SP=F5  PC=F13D
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `SIZE_EEL` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_EEL` is `0x25`: Double width, and a shot four pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ1` gets `$25`.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

#### Step 278 of 473, `eel.c` line 207: `TIA.refp1 = g_eel_left ? FACE_LEFT : 0;`

```text
> stepWhile pc!=f146      frame 4  line 12  cycle 14
F13D  lda g_eel_left
F140  beq $f144
F142  lda #$08
F144  sta refp1
A=08  X=00  Y=01  SP=F5  PC=F146
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_eel_left ? FACE_LEFT : 0` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `g_eel_left`: 1 if the eel faces left, else 0. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the eel face left.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP1` gets `$08`.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

#### Step 279 of 473, `eel.c` line 208: `}`

```text
> stepWhile pc!=f553      frame 4  line 12  cycle 20
F146  rts
A=08  X=00  Y=01  SP=F7  PC=F553
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** The end of the function `EelShow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, in the dark part at the left.

#### Step 280 of 473, `item.c` line 202: `return 1;`

```text
> stepWhile pc!=f569      frame 4  line 12  cycle 30
F553  ldx #$00
F555  lda #$01
F557  rts
A=01  X=00  Y=01  SP=F9  PC=F569
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 22.

The program runs through lines that you know. Type `stepWhile pc!=f56c` to go on.

#### Step 281 of 473, `item.c` line 216: `return;`

```text
> stepWhile pc!=f3b8      frame 4  line 12  cycle 40
F56C  rts
A=01  X=01  Y=01  SP=FB  PC=F3B8
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   68 F5 B7 F3 33 F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 52.

The program runs through lines that you know. Type `stepWhile pc!=f236` to go on.

#### Step 282 of 473, `eel.c` line 144: `else if ((g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear()))`

```text
> stepWhile pc!=f0e0      frame 4  line 231  cycle 70
F236  lda g_item_held
F239  cmp #$01
F23B  beq $f244
F244  rts
A=01  X=5F  Y=0F  SP=F9  PC=F0E0
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00 00 DC 01   00 00 00 03 E5 01 02 06   07 06 47 3F 20 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 04 1E 3E 00   00 00 06 78 00 00 00 00   21 00 41 C8 00 00 DD 00   0F 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `(g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 142.

The program runs through lines that you know. Type `stepWhile pc!=f900` to go on.

#### Step 283 of 473, `shot.c` line 85: `g_shot_ys[SHOT_BLAST] = ROW_NONE;`

```text
> stepWhile pc!=f905      frame 14  line 5  cycle 28
F900  lda #$c8
F902  sta g_shot_ys
A=C8  X=00  Y=01  SP=FB  PC=F905
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 03 0B 00 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00*C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[SHOT_BLAST]`. `g_shot_ys`: Row of each shot. `SHOT_BLAST` is `0`: Number of the keeper's shot, a blast from the foghorn. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys` at `$D2` was 65 and is now **200**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 16.

#### Step 284 of 473, `shot.c` line 86: `EelHit();`

```text
> stepWhile pc!=f0ed      frame 14  line 5  cycle 31
F905  jmp EelHit
A=C8  X=00  Y=01  SP=FB  PC=F0ED
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 03 0B 00 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Calls the function `EelHit`: Hurts the eel once. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 25.

### `EelHit` in `eel.c`

#### Step 285 of 473, `eel.c` line 164: `g_flash = FLASH_TIME;`

```text
> stepWhile pc!=f0f2      frame 14  line 5  cycle 37
F0ED  lda #$18
F0EF  sta g_flash
A=18  X=00  Y=01  SP=FB  PC=F0F2
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 03 0B*18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `FLASH_TIME` into `g_flash`. `g_flash`: Frames that the eel still flashes after a hit. `FLASH_TIME` is `24`: Frames that the eel flashes and recoils after a hit.
- **RAM:** `g_flash` at `$A4` was 0 and is now **24**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 43.

#### Step 286 of 473, `eel.c` line 165: `if (--g_eel_health) {`

```text
> stepWhile pc!=f0f7      frame 14  line 5  cycle 45
F0F2  dec g_eel_health
F0F5  beq $f0fc
A=18  X=00  Y=01  SP=FB  PC=F0F7
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01*02 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Is `--g_eel_health` true? Then the next part runs. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** `g_eel_health` at `$A2` was 3 and is now **2**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 67.

#### Step 287 of 473, `eel.c` line 166: `SoundPlay(SOUND_EEL_HIT);`

```text
> stepWhile pc!=f0f9      frame 14  line 5  cycle 47
F0F7  lda #$02
A=02  X=00  Y=01  SP=FB  PC=F0F9
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_EEL_HIT`. After that, the program goes on here. `SOUND_EEL_HIT` is `2`: Eel hit by a blast.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 73.

#### Step 288 of 473, `eel.c` line 167: `return;`

```text
> stepWhile pc!=f95f      frame 14  line 5  cycle 50
F0F9  jmp SoundPlay
A=02  X=00  Y=01  SP=FB  PC=F95F
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 76 F8 2D F7 16 F0
```

- **What:** Leaves the function now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 82.

The program runs through lines that you know. Type `stepWhile pc!=f0da` to go on.

#### Step 289 of 473, `eel.c` line 192: `--g_flash;`

```text
> stepWhile pc!=f0dd      frame 14  line 231  cycle 39
F0DA  dec g_flash
A=18  X=5F  Y=0F  SP=F9  PC=F0DD
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0C*17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   10 08 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   95 F5 1E F7 42 F7 16 F0
```

- **What:** Takes 1 away from `g_flash`. `g_flash`: Frames that the eel still flashes after a hit.
- **RAM:** `g_flash` at `$A4` was 24 and is now **23**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 49.

The program runs through lines that you know. Type `stepWhile pc!=f22c` to go on.

#### Step 290 of 473, `eel.c` line 142: `Recoil();`

```text
> stepWhile pc!=f18f      frame 14  line 231  cycle 54
F22C  jmp Recoil
A=17  X=5F  Y=0F  SP=F7  PC=F18F
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   10 08 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   DF F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `Recoil`: Swims away from the keeper after a hit. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 94.

### `Recoil` in `eel.c`

#### Step 291 of 473, `eel.c` line 95: `SwimSideways(g_keeper_x < g_eel_x ? MAX_X : MIN_X);`

```text
> stepWhile pc!=f147      frame 14  line 231  cycle 69
F18F  lda g_keeper_x
F192  cmp g_eel_x
F195  bcs $f19c
F197  lda #$88
F199  jmp SwimSideways
A=88  X=5F  Y=0F  SP=F7  PC=F147
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   10 08 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 52 F5   DF F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `SwimSideways`: Swims one pixel toward a column. It gets `g_keeper_x < g_eel_x ? MAX_X : MIN_X`. After that, the program goes on here. `g_keeper_x`: Left edge in pixels, 0 to 152. `g_eel_x`: Left edge in pixels. `MAX_X` is `136`: Farthest right column, as the eel is 16 pixels wide. `MIN_X` is `8`: Farthest left column of the eel.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 139.

The program runs through lines that you know. Type `stepWhile pc!=f153` to go on.

#### Step 292 of 473, `eel.c` line 72: `++g_eel_x;`

```text
> stepWhile pc!=f156      frame 14  line 232  cycle 42
F153  inc g_eel_x
A=42  X=5F  Y=00  SP=F7  PC=F156
$80  0F 00 EF 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*43
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   10 08 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 88   00 00 00 00 49 F1 49 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Adds 1 to `g_eel_x`. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_eel_x` at `$9F` was 66 and is now **67**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 58.

#### Step 293 of 473, `eel.c` line 73: `g_eel_left = 0;`

```text
> stepWhile pc!=f157      frame 14  line 232  cycle 44
F156  tya
A=00  X=5F  Y=00  SP=F7  PC=F157
$80  0F 00 EF 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   10 08 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 88   00 00 00 00 49 F1 49 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Puts `0` into `g_eel_left`. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 64.

#### Step 294 of 473, `eel.c` line 74: `} else if (g_eel_x > x) {`

```text
> stepWhile pc!=f168      frame 14  line 232  cycle 47
F157  jmp $f168
A=00  X=5F  Y=00  SP=F7  PC=F168
$80  0F 00 EF 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 43
$A0  3E 01 02 0C 17 00 E1 01   00 00 00 03 E5 01 02 06   07 06 42 3E 28 00 4C 1E   24 78 2C 3E 24 50 03 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   10 08 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 88   00 00 00 00 49 F1 49 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `g_eel_x > x` true? Then the next part runs. `g_eel_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 73.

---

**The same, but the eel can take only one more hit.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> joy0Fire 0  button is held
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $ad #1  g_item_held = 1
> ram $a2 #1  g_eel_health = 1
> ram $c5 #30  g_keeper_x = 30
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f0fc  here the steps begin
```

#### Step 295 of 473, `eel.c` line 169: `ShotClear();`

```text
> stepWhile pc!=f816      frame 14  line 5  cycle 52
F0FC  jsr ShotClear
A=18  X=00  Y=01  SP=F9  PC=F816
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8*FE*F0 2D F7 16 F0
```

- **What:** Calls the function `ShotClear`: Removes both shots. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 88.

The program runs through lines that you know. Type `stepWhile pc!=f0ff` to go on.

#### Step 296 of 473, `eel.c` line 170: `SoundPlay(SOUND_EEL_DIES);`

```text
> stepWhile pc!=f95f      frame 14  line 5  cycle 73
F0FF  lda #$03
F101  jmp SoundPlay
A=03  X=00  Y=01  SP=FB  PC=F95F
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   7C F8 FE F0 2D F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_EEL_DIES`. After that, the program goes on here. `SOUND_EEL_DIES` is `3`: Eel dying.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 151.

The program runs through lines that you know. Type `stepWhile pc!=f2cc` to go on.

#### Step 297 of 473, `gate.c` line 67: `g_open[i] = 1;`

```text
> stepWhile pc!=f2d4      frame 14  line 10  cycle 57
F2CC  ldy g_open+3
F2CF  lda #$01
F2D1  sta g_open,y
A=01  X=01  Y=02  SP=FB  PC=F2D4
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00*01 02 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   2D 04 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 70 F1   1A F3 C8 F2 30 F7 16 F0
```

- **What:** Puts `1` into `g_open[i]`. `g_open`: Whether each gate has been opened.
- **RAM:** `g_open[2]` at `$AA` was 0 and is now **1**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 103.

#### Step 298 of 473, `gate.c` line 69: `if (i != GATE_LAIR)`

```text
> stepWhile pc!=f2e0      frame 14  line 10  cycle 66
F2D4  lda g_open+3
F2D7  cmp #$02
F2D9  beq $f2e0
A=02  X=01  Y=02  SP=FB  PC=F2E0
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 01 02 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06 78 00 00 00 00   3F 00 C8 C8 00 00 00 00   2D 04 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 70 F1   1A F3 C8 F2 30 F7 16 F0
```

- **What:** Is `i != GATE_LAIR` true? Then the next part runs. `GATE_LAIR` is `2`: Number of the eel's lair, which no item opens.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 130.

The program runs through lines that you know. Type `stepWhile pc!=f2ee` to go on.

#### Step 299 of 473, `gate.c` line 74: `g_room_first = g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i];`

```text
> stepWhile pc!=f2fa      frame 14  line 11  cycle 15
F2EE  jmp $f2f7
F2F7  sta g_room_first
A=48  X=01  Y=06  SP=FB  PC=F2FA
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 01 02 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 3E 24 50 03 00
$C0  01 04 00 00 03 1E 3E 00   00 00 06*48 00 00 00 00   3F 00 C8 C8 00 00 00 00   2D 04 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 70 F1   1A F3 C8 F2 30 F7 16 F0
```

- **What:** Puts `g_open[i] ? g_room_firsts[g_room] : g_shut_firsts[i]` into `g_room_first`. `g_room_first`: First table entry of the current room. `g_open`: Whether each gate has been opened. `g_room_firsts`: First wall table entry of each room. `g_room`: Number of the current room, such as ROOM_ROCKS. `g_shut_firsts`: First wall entry of each room with its gate shut.
- **RAM:** `g_room_first` at `$CB` was 120 and is now **72**.
- **Picture:** The beam is in line 11 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f0ec` to go on.

#### Step 300 of 473, `eel.c` line 199: `}`

```text
> stepWhile pc!=f71f      frame 14  line 231  cycle 28
F0EC  rts
A=00  X=5F  Y=0F  SP=FB  PC=F71F
$80  0F 00 F0 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3E 01 00 0B 18 00 E1 01   00 00 01 03 E5 01 02 06   07 06 26 3E 08 00 4C 1E   24 78 2C 3E 24 50 01 01
$C0  01 04 00 00 03 1E 3E 00   00 00 06 48 00 00 00 00   3F 00 C8 C8 00 00 00 00   2D 04 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 24 F5   95 F5 1E F7 42 F7 16 F0
```

- **What:** The end of the function `EelUpdate`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 16.

---

**Stand in the Grotto without the foghorn, and wait for the spit.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f527  here the steps begin
```

#### Step 301 of 473, `item.c` line 186: `return 1;`

```text
> stepWhile pc!=f570      frame 3  line 11  cycle 58
F527  lda #$01
F529  rts
A=01  X=00  Y=03  SP=F9  PC=F570
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 DB 04 02 05   07 06 78 50 18 06 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 11 after the vertical sync, at pixel 106.

### `IsKeeperNear` in `eel.c`

The program runs through lines that you know. Type `stepWhile pc!=f1b9` to go on.

#### Step 302 of 473, `eel.c` line 111: `unsigned char gap = g_keeper_x + NEAR_X;`

```text
> stepWhile pc!=f1c2      frame 4  line 232  cycle 5
F1B9  lda g_keeper_x
F1BC  clc
F1BD  adc #$30
F1BF  sta g_flash+1
A=44  X=5F  Y=27  SP=F5  PC=F1C2
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00*44 D2 01   00 00 00 03 DB 04 02 05   07 06 47 3F 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 02 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 89 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Makes a small variable `gap` for this function only, and puts `g_keeper_x + NEAR_X` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `NEAR_X` is `48`: Columns at which the eel notices the keeper.
- **RAM:** `g_flash[1]` at `$A5` was 0 and is now **68**.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 303 of 473, `eel.c` line 112: `gap -= g_eel_x;`

```text
> stepWhile pc!=f1ce      frame 4  line 232  cycle 21
F1C2  lda g_eel_x
F1C5  eor #$ff
F1C7  sec
F1C8  adc g_flash+1
F1CB  sta g_flash+1
A=FD  X=5F  Y=27  SP=F5  PC=F1CE
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00*FD D2 01   00 00 00 03 DB 04 02 05   07 06 47 3F 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 02 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 89 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Takes `g_eel_x` away from `gap`. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_flash[1]` at `$A5` was 68 and is now **253**.
- **Picture:** The beam is in line 232 after the vertical sync, in the dark part at the left.

#### Step 304 of 473, `eel.c` line 113: `if (gap > NEAR_X + NEAR_X)`

```text
> stepWhile pc!=f1d2      frame 4  line 232  cycle 25
F1CE  cmp #$61
F1D0  bcc $f1d6
A=FD  X=5F  Y=27  SP=F5  PC=F1D2
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00 FD D2 01   00 00 00 03 DB 04 02 05   07 06 47 3F 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 02 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 89 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Is `gap > NEAR_X + NEAR_X` true? Then the next part runs. `NEAR_X` is `48`: Columns at which the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 7.

#### Step 305 of 473, `eel.c` line 114: `return 0;`

```text
> stepWhile pc!=f240      frame 4  line 232  cycle 35
F1D2  ldx #$00
F1D4  txa
F1D5  rts
A=00  X=00  Y=27  SP=F7  PC=F240
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00 FD D2 01   00 00 00 03 DB 04 02 05   07 06 47 3F 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 02 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 89 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 37.

#### Step 306 of 473, `eel.c` line 144: `else if ((g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear()))`

```text
> stepWhile pc!=f0e0      frame 4  line 232  cycle 45
F240  tax
F241  bne $f245
F243  rts
A=00  X=00  Y=27  SP=F9  PC=F0E0
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 02 00 FD D2 01   00 00 00 03 DB 04 02 05   07 06 47 3F 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 02 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 89 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `(g_time & 1) || (g_item_held != ITEM_HORN && IsKeeperNear())` true? Then the next part runs. `g_time`: Counts frames. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `IsKeeperNear`: Checks if the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 67.

The program runs through lines that you know. Type `stepWhile pc!=f1d6` to go on.

#### Step 307 of 473, `eel.c` line 115: `gap = g_keeper_y + NEAR_Y;`

```text
> stepWhile pc!=f1df      frame 10  line 232  cycle 38
F1D6  lda g_keeper_y
F1D9  clc
F1DA  adc #$20
F1DC  sta g_flash+1
A=5E  X=5F  Y=27  SP=F5  PC=F1DF
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 44
$A0  3E 01 03 08 00*5E D5 01   00 00 00 03 DB 04 02 05   07 06 44 3E 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Puts `g_keeper_y + NEAR_Y` into `gap`. `g_keeper_y`: Top row, 1 to 88. `NEAR_Y` is `32`: Rows at which the eel notices the keeper.
- **RAM:** `g_flash[1]` at `$A5` was 0 and is now **94**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 46.

#### Step 308 of 473, `eel.c` line 116: `gap -= g_eel_y;`

```text
> stepWhile pc!=f1eb      frame 10  line 232  cycle 54
F1DF  lda g_eel_y
F1E2  eor #$ff
F1E4  sec
F1E5  adc g_flash+1
F1E8  sta g_flash+1
A=20  X=5F  Y=27  SP=F5  PC=F1EB
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 44
$A0  3E 01 03 08 00*20 D5 01   00 00 00 03 DB 04 02 05   07 06 44 3E 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Takes `g_eel_y` away from `gap`. `g_eel_y`: Top row.
- **RAM:** `g_flash[1]` at `$A5` was 94 and is now **32**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 94.

#### Step 309 of 473, `eel.c` line 117: `return gap <= NEAR_Y + NEAR_Y;`

```text
> stepWhile pc!=f240      frame 10  line 232  cycle 72
F1EB  cmp #$41
F1ED  jmp boolult
FB81  bcc ret1
FB6A  ldx #$00
FB6C  lda #$01
FB6E  rts
A=01  X=00  Y=27  SP=F7  PC=F240
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 44
$A0  3E 01 03 08 00 20 D5 01   00 00 00 03 DB 04 02 05   07 06 44 3E 20 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 49 F1 3F F2   DF F0 1E F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `gap <= NEAR_Y + NEAR_Y`. `NEAR_Y` is `32`: Rows at which the eel notices the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 148.

The program runs through lines that you know. Type `stepWhile pc!=f264` to go on.

#### Step 310 of 473, `eel.c` line 154: `ShotFire(SHOT_SPIT);`

```text
> stepWhile pc!=f81f      frame 34  line 236  cycle 74
F264  lda #$01
F266  jmp ShotFire
A=01  X=00  Y=00  SP=F9  PC=F81F
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   50 F2 1E F7 42 F7 16 F0
```

- **What:** Calls the function `ShotFire`: Fires a shot, unless that one is still flying. It gets `SHOT_SPIT`. After that, the program goes on here. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 236 after the vertical sync, at pixel 154.

The program runs through lines that you know. Type `stepWhile pc!=f84d` to go on.

#### Step 311 of 473, `shot.c` line 52: `g_shot_xs[SHOT_SPIT] = g_eel_x;`

```text
> stepWhile pc!=f853      frame 34  line 237  cycle 63
F84D  lda g_eel_x
F850  sta g_shot_xs+1
A=2B  X=00  Y=00  SP=F9  PC=F853
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00*2B C8 C8 00 00 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   21 F8 1E F7 42 F7 16 F0
```

- **What:** Puts `g_eel_x` into `g_shot_xs[SHOT_SPIT]`. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_x`: Left edge in pixels.
- **RAM:** `g_shot_xs[1]` at `$D1` was 0 and is now **43**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 121.

#### Step 312 of 473, `shot.c` line 53: `g_shot_ys[SHOT_SPIT] = g_eel_y + MUZZLE_ROW;`

```text
> stepWhile pc!=f85c      frame 34  line 237  cycle 75
F853  lda g_eel_y
F856  clc
F857  adc #$03
F859  sta g_shot_ys+1
A=41  X=00  Y=00  SP=F9  PC=F85C
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 2B C8*41 00 00 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   21 F8 1E F7 42 F7 16 F0
```

- **What:** Puts `g_eel_y + MUZZLE_ROW` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_y`: Top row. `MUZZLE_ROW` is `3`: Rows from the top of the shooter to its shot.
- **RAM:** `g_shot_ys[1]` at `$D3` was 200 and is now **65**.
- **Picture:** The beam is in line 237 after the vertical sync, at pixel 157.

#### Step 313 of 473, `shot.c` line 54: `g_lefts[SHOT_SPIT] = g_eel_left;`

```text
> stepWhile pc!=f862      frame 34  line 238  cycle 7
F85C  lda g_eel_left
F85F  sta g_lefts+1
A=01  X=00  Y=00  SP=F9  PC=F862
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 2B C8 41 00*01 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1   21 F8 1E F7 42 F7 16 F0
```

- **What:** Puts `g_eel_left` into `g_lefts[SHOT_SPIT]`. `g_lefts`: Whether each shot flies left. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** `g_lefts[1]` at `$D5` was 0 and is now **1**.
- **Picture:** The beam is in line 238 after the vertical sync, in the dark part at the left.

#### Step 314 of 473, `shot.c` line 55: `SoundPlay(SOUND_SPIT);`

```text
> stepWhile pc!=f95f      frame 34  line 238  cycle 15
F862  lda #$01
F864  jsr SoundPlay
A=01  X=00  Y=00  SP=F7  PC=F95F
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 2B C8 41 00 01 8A 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 49 F1 70 F1  *66 F8 1E F7 42 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_SPIT`. After that, the program goes on here. `SOUND_SPIT` is `1`: Eel spitting.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 238 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f893` to go on.

#### Step 315 of 473, `shot.c` line 66: `g_shot_xs[i] -= SPEED;`

```text
> stepWhile pc!=f8a8      frame 35  line 3  cycle 60
F893  lda #$d0
F895  ldx #$00
F897  ldy #$00
F899  clc
F89A  adc (c_sp),y
F89C  bcc $f89f
F89F  sta ptr1
F8A1  stx $8b
F8A3  lda (ptr1),y
F8A5  sec
F8A6  sbc #$03
A=28  X=00  Y=00  SP=F9  PC=F8A8
$80  27 00 EF 00 00 00 00 00   00 00*D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 2B C8 41 00 01 8A 00   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 73 F8 2D F7 16 F0
```

- **What:** Takes `SPEED` away from `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame.
- **RAM:** `ptr1` at `$8A` was 189 and is now **209**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 112.

#### Step 316 of 473, `shot.c` line 67: `else`

```text
> stepWhile pc!=f8c0      frame 35  line 3  cycle 63
F8A8  jmp $f8c0
A=28  X=00  Y=00  SP=F9  PC=F8C0
$80  27 00 EF 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 2B C8 41 00 01 8A 00   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 73 F8 2D F7 16 F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 121.

#### Step 317 of 473, `shot.c` line 68: `g_shot_xs[i] += SPEED;`

```text
> stepWhile pc!=f8c2      frame 35  line 3  cycle 69
F8C0  sta (ptr1),y
A=28  X=00  Y=00  SP=F9  PC=F8C2
$80  27 00 EF 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00*28 C8 41 00 01 8A 00   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 73 F8 2D F7 16 F0
```

- **What:** Adds `SPEED` to `g_shot_xs[i]`. `g_shot_xs`: Column of each shot. `SPEED` is `3`: Pixels a shot flies each frame.
- **RAM:** `g_shot_xs[1]` at `$D1` was 43 and is now **40**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 139.

The program runs through lines that you know. Type `stepWhile pc!=f910` to go on.

#### Step 318 of 473, `shot.c` line 98: `gap = g_shot_ys[SHOT_SPIT] - g_keeper_y;`

```text
> stepWhile pc!=f917      frame 35  line 4  cycle 50
F910  sec
F911  sbc g_keeper_y
F914  sta $00d7
A=03  X=00  Y=01  SP=F9  PC=F917
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 28 C8 41 00 01 8A*03   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `g_shot_ys[SHOT_SPIT] - g_keeper_y` into `gap`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `g_keeper_y`: Top row, 1 to 88.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 82.

#### Step 319 of 473, `shot.c` line 99: `if (gap <= HIT_ROWS) {`

```text
> stepWhile pc!=f91b      frame 35  line 4  cycle 54
F917  cmp #$08
F919  bcs $f937
A=03  X=00  Y=01  SP=F9  PC=F91B
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 28 C8 41 00 01 8A 03   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Is `gap <= HIT_ROWS` true? Then the next part runs. `HIT_ROWS` is `7`: Last row of a target that can be hit.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 94.

#### Step 320 of 473, `shot.c` line 100: `gap = g_shot_xs[SHOT_SPIT] + HIT_LEFT;`

```text
> stepWhile pc!=f924      frame 35  line 4  cycle 66
F91B  lda g_shot_xs+1
F91E  clc
F91F  adc #$03
F921  sta $00d7
A=2B  X=00  Y=01  SP=F9  PC=F924
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 28 C8 41 00 01 8A*2B   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `g_shot_xs[SHOT_SPIT] + HIT_LEFT` into `gap`. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `HIT_LEFT` is `3`: Pixels a shot may touch left of its target.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 130.

#### Step 321 of 473, `shot.c` line 101: `gap -= g_keeper_x;`

```text
> stepWhile pc!=f930      frame 35  line 5  cycle 6
F924  lda g_keeper_x
F927  eor #$ff
F929  sec
F92A  adc $00d7
F92D  sta $00d7
A=17  X=00  Y=01  SP=F9  PC=F930
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 28 C8 41 00 01 8A*17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 322 of 473, `shot.c` line 102: `if (gap <= HIT_KEEPER) {`

```text
> stepWhile pc!=f937      frame 35  line 5  cycle 11
F930  cmp #$0a
F932  bcs $f937
A=17  X=00  Y=01  SP=F9  PC=F937
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 00 00 00 00   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Is `gap <= HIT_KEEPER` true? Then the next part runs. `HIT_KEEPER` is `9`: Width in which a shot hits the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 323 of 473, `shot.c` line 107: `g_room_probe_x = g_shot_xs[SHOT_SPIT];`

```text
> stepWhile pc!=f93d      frame 35  line 5  cycle 19
F937  lda g_shot_xs+1
F93A  sta g_room_probe_x
A=28  X=00  Y=01  SP=F9  PC=F93D
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78*28 00 00 00   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `g_shot_xs[SHOT_SPIT]` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_shot_xs`: Column of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** `g_room_probe_x` at `$CC` was 0 and is now **40**.
- **Picture:** The beam is in line 5 after the vertical sync, in the dark part at the left.

#### Step 324 of 473, `shot.c` line 108: `g_room_probe_y = g_shot_ys[SHOT_SPIT];`

```text
> stepWhile pc!=f943      frame 35  line 5  cycle 27
F93D  lda g_shot_ys+1
F940  sta g_room_probe_y
A=41  X=00  Y=01  SP=F9  PC=F943
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28*41 00 00   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   7C F8 76 F8 2D F7 16 F0
```

- **What:** Puts `g_shot_ys[SHOT_SPIT]` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot.
- **RAM:** `g_room_probe_y` at `$CD` was 0 and is now **65**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 13.

#### Step 325 of 473, `shot.c` line 109: `if (RoomIsWall())`

```text
> stepWhile pc!=f784      frame 35  line 5  cycle 33
F943  jsr RoomIsWall
A=41  X=00  Y=01  SP=F7  PC=F784
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 00 00   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9  *45*F9 76 F8 2D F7 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 31.

### `RoomIsWall` in `room.c`

#### Step 326 of 473, `room.c` line 56: `unsigned char column = g_room_probe_x >> 2;`

```text
> stepWhile pc!=f78c      frame 35  line 5  cycle 45
F784  lda g_room_probe_x
F787  lsr a
F788  lsr a
F789  sta g_room_probe_y+1
A=0A  X=00  Y=01  SP=F7  PC=F78C
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41*0A 00   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Makes a small variable `column` for this function only, and puts `g_room_probe_x >> 2` into it. `g_room_probe_x`: Pixel column that RoomIsWall looks at.
- **RAM:** `g_room_probe_y[1]` at `$CE` was 0 and is now **10**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 67.

#### Step 327 of 473, `room.c` line 57: `unsigned char band = g_room_probe_y >> 3;`

```text
> stepWhile pc!=f795      frame 35  line 5  cycle 59
F78C  lda g_room_probe_y
F78F  lsr a
F790  lsr a
F791  lsr a
F792  sta M0002
A=08  X=00  Y=01  SP=F7  PC=F795
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A*08   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Makes a small variable `band` for this function only, and puts `g_room_probe_y >> 3` into it. `g_room_probe_y`: Row that RoomIsWall looks at.
- **RAM:** `M0002` at `$CF` was 0 and is now **8**.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 109.

#### Step 328 of 473, `room.c` line 59: `if (g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END)`

```text
> stepWhile pc!=f7ab      frame 35  line 5  cycle 72
F795  ldy g_room
F798  lda g_room_blocks,y
F79B  cmp #$01
F79D  bne $f7ab
A=99  X=00  Y=06  SP=F7  PC=F7AB
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 08   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_LEFT` is `1`: Column of the ball when it closes the left side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `LEFT_WALL_END` is `8`: First pixel past the left wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 148.

#### Step 329 of 473, `room.c` line 62: `if (g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL)`

```text
> stepWhile pc!=f7b5      frame 35  line 6  cycle 8
F7AB  ldy g_room
F7AE  lda g_room_blocks,y
F7B1  cmp #$99
F7B3  bne $f7c1
A=99  X=00  Y=06  SP=F7  PC=F7B5
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 08   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_RIGHT` is `153`: Column of the ball when it closes the right side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `RIGHT_WALL` is `152`: First pixel of the right wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, in the dark part at the left.

#### Step 330 of 473, `room.c` line 63: `if (g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL)`

```text
> stepWhile pc!=f7c1      frame 35  line 6  cycle 17
F7B5  lda g_room_probe_x
F7B8  cmp #$98
F7BA  bcc $f7c1
A=28  X=00  Y=06  SP=F7  PC=F7C1
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 08   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_RIGHT && g_room_probe_x >= RIGHT_WALL` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_RIGHT` is `153`: Column of the ball when it closes the right side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `RIGHT_WALL` is `152`: First pixel of the right wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, in the dark part at the left.

#### Step 331 of 473, `room.c` line 65: `band += g_room_first;`

```text
> stepWhile pc!=f7cb      frame 35  line 6  cycle 31
F7C1  lda g_room_first
F7C4  clc
F7C5  adc M0002
F7C8  sta M0002
A=80  X=00  Y=06  SP=F7  PC=F7CB
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A*80   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Adds `g_room_first` to `band`. `g_room_first`: First table entry of the current room.
- **RAM:** `M0002` at `$CF` was 8 and is now **128**.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 25.

#### Step 332 of 473, `room.c` line 66: `if (column >= HALF_COLUMNS)`

```text
> stepWhile pc!=f7db      frame 35  line 6  cycle 40
F7CB  lda g_room_probe_y+1
F7CE  cmp #$14
F7D0  bcc $f7db
A=0A  X=00  Y=06  SP=F7  PC=F7DB
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 80   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `column >= HALF_COLUMNS` true? Then the next part runs. `HALF_COLUMNS` is `20`: Playfield columns in half a screen.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 52.

#### Step 333 of 473, `room.c` line 68: `if (column < 4)`

```text
> stepWhile pc!=f7f1      frame 35  line 6  cycle 49
F7DB  lda g_room_probe_y+1
F7DE  cmp #$04
F7E0  bcs $f7f1
A=0A  X=00  Y=06  SP=F7  PC=F7F1
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 80   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `column < 4` true? Then the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 79.

#### Step 334 of 473, `room.c` line 70: `if (column < 12)`

```text
> stepWhile pc!=f7f8      frame 35  line 6  cycle 57
F7F1  lda g_room_probe_y+1
F7F4  cmp #$0c
F7F6  bcs $f807
A=0A  X=00  Y=06  SP=F7  PC=F7F8
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 80   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `column < 12` true? Then the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 103.

#### Step 335 of 473, `room.c` line 71: `return g_room_pf1[band] & g_column_bits[column];`

```text
> stepWhile pc!=f946      frame 35  line 7  cycle 7
F7F8  ldy M0002
F7FB  ldx #$00
F7FD  lda g_room_pf1,y
F800  ldy g_room_probe_y+1
F803  and g_column_bits,y
F806  rts
A=00  X=00  Y=0A  SP=F9  PC=F946
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 80   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Leaves the function and gives back `g_room_pf1[band] & g_column_bits[column]`. `g_room_pf1`: Walls in columns 4 to 11 of each band. `g_column_bits`: Playfield bit of each column in the left half.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

#### Step 336 of 473, `shot.c` line 109: `if (RoomIsWall())`

```text
> stepWhile pc!=f94e      frame 35  line 7  cycle 12
F946  tax
F947  beq $f94e
A=00  X=00  Y=0A  SP=F9  PC=F94E
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 2B
$A0  3E 01 03 20 00 20 EE 01   00 00 00 03 DB 04 02 05   07 06 2C 3E 28 C6 4C 20   24 78 2C 48 24 50 03 01
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 28 41 0A 80   00 28 C8 41 00 01 8A 17   0B 03 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 61 F9   45 F9 76 F8 2D F7 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f949` to go on.

#### Step 337 of 473, `shot.c` line 110: `g_shot_ys[SHOT_SPIT] = ROW_NONE;`

```text
> stepWhile pc!=f94e||a!=$c8      frame 38  line 7  cycle 17
F949  lda #$c8
F94B  sta g_shot_ys+1
A=C8  X=10  Y=07  SP=F9  PC=F94E
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 28
$A0  3E 01 03 23 00 20 F1 01   00 00 00 03 DB 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 01 14 3E 00   00 00 06 78 1F 41 07 80   00 1F C8*C8 00 01 8A 0E   08 06 01 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 01 01   00 00 00 00 49 F1 70 F1   45 F9 76 F8 2D F7 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[SHOT_SPIT]`. `g_shot_ys`: Row of each shot. `SHOT_SPIT` is `1`: Number of the eel's shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys[1]` at `$D3` was 65 and is now **200**.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

---

**Look to the left and blow the foghorn, away from the eel.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> joy0Fire 0  button is held
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $ad #1  g_item_held = 1
> ram $c5 #30  g_keeper_x = 30
> ram $c6 #40  g_keeper_y = 40
> ram $c7 #1  g_keeper_faces_left = 1
> stepWhile pc!=f49f  here the steps begin
```

#### Step 338 of 473, `item.c` line 154: `TIA.refp1 = FACE_LEFT;`

```text
> stepWhile pc!=f4a3      frame 3  line 14  cycle 47
F49F  lda #$08
F4A1  sta refp1
A=08  X=00  Y=01  SP=F5  PC=F4A3
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 1E 28 08 06 4C 1E   24 78 2C 28 24 50 01 00
$C0  01 04 00 00 04 1E 28 01   00 00 06 78 00 00 00 00   1E 00 2B C8 01 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `FACE_LEFT` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes a held item face left.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP1` gets `$08`.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 73.

#### Step 339 of 473, `item.c` line 155: `g_item_shown_x -= KEEPER_WIDTH;`

```text
> stepWhile pc!=f4a9      frame 3  line 14  cycle 55
F4A3  lda g_item_shown_x
F4A6  sec
F4A7  sbc #$08
A=16  X=00  Y=01  SP=F5  PC=F4A9
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 1E 28 08 06 4C 1E   24 78 2C 28 24 50 01 00
$C0  01 04 00 00 04 1E 28 01   00 00 06 78 00 00 00 00   1E 00 2B C8 01 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Takes `KEEPER_WIDTH` away from `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 97.

#### Step 340 of 473, `item.c` line 156: `} else {`

```text
> stepWhile pc!=f4b2      frame 3  line 14  cycle 58
F4A9  jmp $f4b2
A=16  X=00  Y=01  SP=F5  PC=F4B2
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06 1E 28 08 06 4C 1E   24 78 2C 28 24 50 01 00
$C0  01 04 00 00 04 1E 28 01   00 00 06 78 00 00 00 00   1E 00 2B C8 01 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 106.

#### Step 341 of 473, `item.c` line 157: `g_item_shown_x += KEEPER_WIDTH;`

```text
> stepWhile pc!=f4b5      frame 3  line 14  cycle 62
F4B2  sta g_item_shown_x
A=16  X=00  Y=01  SP=F5  PC=F4B5
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 E5 01 02 06   07 06*16 28 08 06 4C 1E   24 78 2C 28 24 50 01 00
$C0  01 04 00 00 04 1E 28 01   00 00 06 78 00 00 00 00   1E 00 2B C8 01 00 88 00   10 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Adds `KEEPER_WIDTH` to `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** `g_item_shown_x` at `$B2` was 30 and is now **22**.
- **Picture:** The beam is in line 14 after the vertical sync, at pixel 118.

The program runs through lines that you know. Type `stepWhile pc!=f8cc` to go on.

#### Step 342 of 473, `shot.c` line 71: `g_shot_ys[i] = ROW_NONE;`

```text
> stepWhile pc!=f8d6||a!=$c8||y!=$00      frame 14  line 3  cycle 27
F8CC  ldy #$00
F8CE  lda (c_sp),y
F8D0  tay
F8D1  lda #$c8
F8D3  sta g_shot_ys,y
A=C8  X=00  Y=00  SP=F9  PC=F8D6
$80  0F 00 EF 00 00 00 00 00   00 00 D0 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 42
$A0  3A 01 03 0B 00 00 E1 01   00 00 00 03 E5 01 02 06   07 06 78 50 18 00 4C 1E   24 78 2C 28 24 50 03 00
$C0  01 04 00 00 03 1E 28 01   00 00 06 78 00 00 00 00   FD 00*C8 C8 01 00 F0 00   05 14 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 49 F1 70 F1   7C F8 6E F8 2D F7 16 F0
```

- **What:** Puts `ROW_NONE` into `g_shot_ys[i]`. `g_shot_ys`: Row of each shot. `ROW_NONE` is `200`: Row that means there is no shot.
- **RAM:** `g_shot_ys` at `$D2` was 43 and is now **200**.
- **Picture:** The beam is in line 3 after the vertical sync, at pixel 13.

---

**Put a spit in front of the keeper.** Start the program again, and type:

```text
> stepWhile pc!=f86a  ShotUpdate
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #40  g_keeper_y = 40
> ram $d1 #24  g_shot_xs[1] = 24
> ram $d3 #43  g_shot_ys[1] = 43
> ram $d5 #1  g_lefts[1] = 1
> stepWhile pc!=f934  here the steps begin
```

#### Step 343 of 473, `shot.c` line 103: `EelCatchKeeper();`

```text
> stepWhile pc!=f104      frame 1  line 4  cycle 63
F934  jmp EelCatchKeeper
A=04  X=00  Y=01  SP=F9  PC=F104
$80  00 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 06 48 00 00 00 00   00 15 C8 2B 00 01 00 04   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   7C F8 76 F8 2D F7 16 F0
```

- **What:** Calls the function `EelCatchKeeper`: Sends the keeper back to the start and heals the eel. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 121.

### `EelCatchKeeper` in `eel.c`

#### Step 344 of 473, `eel.c` line 174: `EelInit();`

```text
> stepWhile pc!=f0ac      frame 1  line 4  cycle 69
F104  jsr EelInit
A=04  X=00  Y=01  SP=F7  PC=F0AC
$80  00 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 06 48 00 00 00 00   00 15 C8 2B 00 01 00 04   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *06*F1 76 F8 2D F7 16 F0
```

- **What:** Calls the function `EelInit`: Brings the eel to life. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 4 after the vertical sync, at pixel 139.

The program runs through lines that you know. Type `stepWhile pc!=f107` to go on.

#### Step 345 of 473, `eel.c` line 175: `RoomEnter(ROOM_ROCKS);`

```text
> stepWhile pc!=f752      frame 1  line 5  cycle 32
F107  lda #$00
F109  jsr RoomEnter
A=00  X=00  Y=01  SP=F7  PC=F752
$80  00 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 06 48 00 00 00 00   00 15 C8 C8 00 01 00 04   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *0B F1 76 F8 2D F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 5 after the vertical sync, at pixel 28.

The program runs through lines that you know. Type `stepWhile pc!=f10c` to go on.

#### Step 346 of 473, `eel.c` line 176: `KeeperInit();`

```text
> stepWhile pc!=f580      frame 1  line 6  cycle 68
F10C  jsr KeeperInit
A=00  X=00  Y=00  SP=F7  PC=F580
$80  00 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 00 00 00 00 00 00   00 15 C8 C8 00 01 00 04   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 54 F7  *0E F1 76 F8 2D F7 16 F0
```

- **What:** Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 136.

The program runs through lines that you know. Type `stepWhile pc!=f10f` to go on.

#### Step 347 of 473, `eel.c` line 177: `SoundPlay(SOUND_KEEPER_HIT);`

```text
> stepWhile pc!=f95f      frame 1  line 7  cycle 25
F10F  lda #$04
F111  jmp SoundPlay
A=04  X=00  Y=00  SP=F9  PC=F95F
$80  00 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 00 00 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 15 C8 C8 00 01 00 04   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 54 F7   0E F1 76 F8 2D F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_KEEPER_HIT`. After that, the program goes on here. `SOUND_KEEPER_HIT` is `4`: Keeper hit or bitten.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 7 after the vertical sync, at pixel 7.

---

**Put a spit into a wall.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> ram $d1 #4  g_shot_xs[1] = 4
> ram $d3 #8  g_shot_ys[1] = 8
> ram $d5 #0  g_lefts[1] = 0
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f7e2  here the steps begin
```

#### Step 348 of 473, `room.c` line 69: `return g_room_pf0[band] & g_column_bits[column];`

```text
> stepWhile pc!=f946      frame 3  line 6  cycle 12
F7E2  ldy M0002
F7E5  ldx #$00
F7E7  lda g_room_pf0,y
F7EA  ldy g_room_probe_y+1
F7ED  and g_column_bits,y
F7F0  rts
A=20  X=00  Y=01  SP=F9  PC=F946
$80  27 00 F0 00 00 00 00 00   00 00 D1 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 06 48 07 08 01 49   00 07 C8 08 00 00 C8 E0   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   45 F9 76 F8 2D F7 16 F0
```

- **What:** Leaves the function and gives back `g_room_pf0[band] & g_column_bits[column]`. `g_room_pf0`: Walls in columns 0 to 3 of each band. `g_column_bits`: Playfield bit of each column in the left half.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, in the dark part at the left.

---

**Stand to the right of the eel and below it.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $c5 #140  g_keeper_x = 140
> ram $c6 #80  g_keeper_y = 80
> stepWhile pc!=f168  here the steps begin
```

#### Step 349 of 473, `eel.c` line 76: `g_eel_left = 1;`

```text
> stepWhile pc!=f16b      frame 3  line 232  cycle 60
F168  sta g_eel_left
A=00  X=5F  Y=00  SP=F5  PC=F16B
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 49
$A0  40 00 03 01 00 00 00 00   00 00 00 03 53 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 8C 50 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 88   00 00 00 00 49 F1 B2 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Puts `1` into `g_eel_left`. `g_eel_left`: 1 if the eel faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 112.

The program runs through lines that you know. Type `stepWhile pc!=f17a` to go on.

#### Step 350 of 473, `eel.c` line 86: `++g_eel_y;`

```text
> stepWhile pc!=f17d      frame 3  line 233  cycle 57
F17A  inc g_eel_y
A=40  X=5F  Y=00  SP=F7  PC=F17D
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 49
$A0 *41 00 03 01 00 00 00 00   00 00 00 03 53 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 8C 50 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 50   00 00 00 00 49 F1 70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** Adds 1 to `g_eel_y`. `g_eel_y`: Top row.
- **RAM:** `g_eel_y` at `$A0` was 64 and is now **65**.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 103.

#### Step 351 of 473, `eel.c` line 87: `else if (g_eel_y > y)`

```text
> stepWhile pc!=f0e0      frame 3  line 233  cycle 74
F17D  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=40  X=5F  Y=00  SP=F9  PC=F0E0
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 49
$A0  41 00 03 01 00 00 00 00   00 00 00 03 53 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 8C 50 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 50   00 00 00 00 49 F1 70 F1   DF F0 1E F7 42 F7 16 F0
```

- **What:** If not, one more question: is `g_eel_y > y` true? Then the next part runs. `g_eel_y`: Top row.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 154.

---

**Let the eel catch the keeper.** Start the program again, and type:

```text
> stepWhile pc!=f28d  FrameWaitEnd
> ram $ca #6  g_room = 6
> ram $cb #72  g_room_first = 72
> ram $c5 #70  g_keeper_x = 70
> ram $c6 #62  g_keeper_y = 62
> stepWhile pc!=f20d  here the steps begin
```

#### Step 352 of 473, `eel.c` line 129: `gap = g_keeper_y + BITE_ROWS;`

```text
> stepWhile pc!=f216      frame 3  line 234  cycle 74
F20D  lda g_keeper_y
F210  clc
F211  adc #$05
F213  sta g_flash+2
A=43  X=5F  Y=00  SP=F7  PC=F216
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00*43 00   00 00 00 03 0D 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 46 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Puts `g_keeper_y + BITE_ROWS` into `gap`. `g_keeper_y`: Top row, 1 to 88. `BITE_ROWS` is `5`: Rows above or below the eel where it can bite.
- **RAM:** `g_flash[2]` at `$A6` was 4 and is now **67**.
- **Picture:** The beam is in line 234 after the vertical sync, at pixel 154.

#### Step 353 of 473, `eel.c` line 130: `gap -= g_eel_y;`

```text
> stepWhile pc!=f222      frame 3  line 235  cycle 14
F216  lda g_eel_y
F219  eor #$ff
F21B  sec
F21C  adc g_flash+2
F21F  sta g_flash+2
A=04  X=5F  Y=00  SP=F7  PC=F222
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00*04 00   00 00 00 03 0D 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 46 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Takes `g_eel_y` away from `gap`. `g_eel_y`: Top row.
- **RAM:** `g_flash[2]` at `$A6` was 67 and is now **4**.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 354 of 473, `eel.c` line 131: `return gap <= BITE_ROWS + BITE_ROWS;`

```text
> stepWhile pc!=f0e3      frame 3  line 235  cycle 32
F222  cmp #$0b
F224  jmp boolult
FB81  bcc ret1
FB6A  ldx #$00
FB6C  lda #$01
FB6E  rts
A=01  X=00  Y=00  SP=F9  PC=F0E3
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 04 00   00 00 00 03 0D 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 46 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `gap <= BITE_ROWS + BITE_ROWS`. `BITE_ROWS` is `5`: Rows above or below the eel where it can bite.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 28.

The program runs through lines that you know. Type `stepWhile pc!=f0e6` to go on.

#### Step 355 of 473, `eel.c` line 195: `EelCatchKeeper();`

```text
> stepWhile pc!=f104      frame 3  line 235  cycle 39
F0E6  jmp EelCatchKeeper
A=01  X=01  Y=00  SP=F9  PC=F104
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 47
$A0  3F 01 03 01 00 00 04 00   00 00 00 03 0D 04 02 05   07 06 78 50 18 C6 4C 20   24 78 2C 48 24 50 03 00
$C0  00 04 00 00 02 46 3E 00   00 00 06 78 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 3E   00 00 00 00 49 F1 70 F1   E2 F0 1E F7 42 F7 16 F0
```

- **What:** Calls the function `EelCatchKeeper`: Sends the keeper back to the start and heals the eel. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 49.

---

**Stand on the Pier, far away from the crab.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> ram $ca #1  g_room = 1
> ram $cb #12  g_room_first = 12
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f021  here the steps begin
```

#### Step 356 of 473, `crab.c` line 71: `Walk();`

```text
> stepWhile pc!=f056      frame 2  line 179  cycle 75
F021  jsr Walk
A=01  X=5F  Y=27  SP=F7  PC=F056
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *23*F0 1B F7 42 F7 16 F0
```

- **What:** Calls the function `Walk`: Walks back and forth. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 157.

### `Walk` in `crab.c`

#### Step 357 of 473, `crab.c` line 44: `if (g_x <= MIN_X)`

```text
> stepWhile pc!=f05d      frame 2  line 180  cycle 7
F056  lda g_x
F059  cmp #$29
F05B  bcs $f062
A=00  X=5F  Y=27  SP=F7  PC=F05D
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Is `g_x <= MIN_X` true? Then the next part runs. `g_x`: Left edge in pixels. `MIN_X` is `40`: Farthest left column of the crab.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 358 of 473, `crab.c` line 45: `g_left = 0;`

```text
> stepWhile pc!=f05f      frame 2  line 180  cycle 9
F05D  lda #$00
A=00  X=5F  Y=27  SP=F7  PC=F05F
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Puts `0` into `g_left`. `g_left`: Whether the crab walks left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 359 of 473, `crab.c` line 46: `else if (g_x == MAX_X)`

```text
> stepWhile pc!=f06b      frame 2  line 180  cycle 12
F05F  jmp $f06b
A=00  X=5F  Y=27  SP=F7  PC=F06B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** If not, one more question: is `g_x == MAX_X` true? Then the next part runs. `g_x`: Left edge in pixels. `MAX_X` is `104`: Farthest right column, as the crab is 16 pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 360 of 473, `crab.c` line 47: `g_left = 1;`

```text
> stepWhile pc!=f06e      frame 2  line 180  cycle 16
F06B  sta g_x+1
A=00  X=5F  Y=27  SP=F7  PC=F06E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Puts `1` into `g_left`. `g_left`: Whether the crab walks left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 361 of 473, `crab.c` line 48: `if (g_left)`

```text
> stepWhile pc!=f077      frame 2  line 180  cycle 23
F06E  lda g_x+1
F071  beq $f077
A=00  X=5F  Y=27  SP=F7  PC=F077
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Is `g_left` true? Then the next part runs. `g_left`: Whether the crab walks left.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 1.

#### Step 362 of 473, `crab.c` line 51: `++g_x;`

```text
> stepWhile pc!=f07a      frame 2  line 180  cycle 29
F077  inc g_x
A=00  X=5F  Y=27  SP=F7  PC=F07A
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*01 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Adds 1 to `g_x`. `g_x`: Left edge in pixels.
- **RAM:** `g_x` at `$9C` was 0 and is now **1**.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 19.

#### Step 363 of 473, `crab.c` line 52: `}`

```text
> stepWhile pc!=f024      frame 2  line 180  cycle 35
F07A  rts
A=00  X=5F  Y=27  SP=F9  PC=F024
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** The end of the function `Walk`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 37.

#### Step 364 of 473, `crab.c` line 72: `if (IsKeeperPinched()) {`

```text
> stepWhile pc!=f07b      frame 2  line 180  cycle 41
F024  jsr IsKeeperPinched
A=00  X=5F  Y=27  SP=F7  PC=F07B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *26 F0 1B F7 42 F7 16 F0
```

- **What:** Is `IsKeeperPinched()` true? Then the next part runs. `IsKeeperPinched`: Checks if the crab touches the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 55.

### `IsKeeperPinched` in `crab.c`

#### Step 365 of 473, `crab.c` line 59: `unsigned char gap = g_keeper_x + PINCH_LEFT;`

```text
> stepWhile pc!=f084      frame 2  line 180  cycle 53
F07B  lda g_keeper_x
F07E  clc
F07F  adc #$05
F081  sta g_x+2
A=19  X=5F  Y=27  SP=F7  PC=F084
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00*19 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Makes a small variable `gap` for this function only, and puts `g_keeper_x + PINCH_LEFT` into it. `g_keeper_x`: Left edge in pixels, 0 to 152. `PINCH_LEFT` is `5`: Pixels left of the crab where it can pinch.
- **RAM:** `g_x[2]` at `$9E` was 0 and is now **25**.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 91.

#### Step 366 of 473, `crab.c` line 60: `gap -= g_x;`

```text
> stepWhile pc!=f090      frame 2  line 180  cycle 69
F084  lda g_x
F087  eor #$ff
F089  sec
F08A  adc g_x+2
F08D  sta g_x+2
A=18  X=5F  Y=27  SP=F7  PC=F090
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00*18 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Takes `g_x` away from `gap`. `g_x`: Left edge in pixels.
- **RAM:** `g_x[2]` at `$9E` was 25 and is now **24**.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 139.

#### Step 367 of 473, `crab.c` line 61: `if (gap > PINCH_WIDTH)`

```text
> stepWhile pc!=f094      frame 2  line 180  cycle 73
F090  cmp #$13
F092  bcc $f098
A=18  X=5F  Y=27  SP=F7  PC=F094
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Is `gap > PINCH_WIDTH` true? Then the next part runs. `PINCH_WIDTH` is `18`: Width of the whole pinch, in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 151.

#### Step 368 of 473, `crab.c` line 62: `return 0;`

```text
> stepWhile pc!=f027      frame 2  line 181  cycle 7
F094  ldx #$00
F096  txa
F097  rts
A=00  X=00  Y=27  SP=F9  PC=F027
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 369 of 473, `crab.c` line 72: `if (IsKeeperPinched()) {`

```text
> stepWhile pc!=f037      frame 2  line 181  cycle 12
F027  tax
F028  beq $f037
A=00  X=00  Y=27  SP=F9  PC=F037
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Is `IsKeeperPinched()` true? Then the next part runs. `IsKeeperPinched`: Checks if the crab touches the keeper.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f53a` to go on.

#### Step 370 of 473, `item.c` line 197: `CrabShow();`

```text
> stepWhile pc!=f038      frame 3  line 10  cycle 15
F53A  jsr CrabShow
A=01  X=00  Y=00  SP=F5  PC=F038
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00*3C*F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Calls the function `CrabShow`: Gives the item sprite to the crab for this frame. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 10 after the vertical sync, in the dark part at the left.

### `CrabShow` in `crab.c`

#### Step 371 of 473, `crab.c` line 80: `g_item_shown_x = g_x;`

```text
> stepWhile pc!=f03e      frame 3  line 10  cycle 23
F038  lda g_x
F03B  sta g_item_shown_x
A=01  X=00  Y=00  SP=F5  PC=F03E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06*01 C8 00 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen, 0 to 152. `g_x`: Left edge in pixels.
- **RAM:** `g_item_shown_x` at `$B2` was 0 and is now **1**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 1.

#### Step 372 of 473, `crab.c` line 81: `g_item_shown_y = CRAB_Y;`

```text
> stepWhile pc!=f043      frame 3  line 10  cycle 29
F03E  lda #$38
F040  sta g_item_shown_y
A=38  X=00  Y=00  SP=F5  PC=F043
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01*38 00 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `CRAB_Y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen, or past the last row. `CRAB_Y` is `56`: Row of the crab, below the way in from the Rocks.
- **RAM:** `g_item_shown_y` at `$B3` was 200 and is now **56**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 19.

#### Step 373 of 473, `crab.c` line 82: `g_item_shown_art = ART_CRAB;`

```text
> stepWhile pc!=f048      frame 3  line 10  cycle 35
F043  lda #$30
F045  sta g_item_shown_art
A=30  X=00  Y=00  SP=F5  PC=F048
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38*30 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `ART_CRAB` into `g_item_shown_art`. `g_item_shown_art`: First picture row of the item on screen. `ART_CRAB` is `48`: First picture row of the crab in g_item_art.
- **RAM:** `g_item_shown_art` at `$B4` was 0 and is now **48**.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 37.

#### Step 374 of 473, `crab.c` line 83: `TIA.colup1 = COLOR_CRAB;`

```text
> stepWhile pc!=f04c      frame 3  line 10  cycle 40
F048  lda #$46
F04A  sta colup1
A=46  X=00  Y=00  SP=F5  PC=F04C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `COLOR_CRAB` into `TIA.colup1`. `TIA.colup1` is the color of the second sprite and its shot. `COLOR_CRAB` is `0x46`: Crab color, red.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `COLUP1` gets `$46`.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 52.

#### Step 375 of 473, `crab.c` line 84: `TIA.nusiz1 = SIZE_CRAB;`

```text
> stepWhile pc!=f050      frame 3  line 10  cycle 45
F04C  lda #$25
F04E  sta nusiz1
A=25  X=00  Y=00  SP=F5  PC=F050
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `SIZE_CRAB` into `TIA.nusiz1`. `TIA.nusiz1` is the size of the second sprite and its shot. `SIZE_CRAB` is `0x25`: Double width.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `NUSIZ1` gets `$25`.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 67.

#### Step 376 of 473, `crab.c` line 86: `TIA.refp1 = g_x;`

```text
> stepWhile pc!=f055      frame 3  line 10  cycle 52
F050  lda g_x
F053  sta refp1
A=01  X=00  Y=00  SP=F5  PC=F055
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_x` into `TIA.refp1`. `TIA.refp1` mirrors the second sprite. `g_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP1` gets `$01`.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 88.

#### Step 377 of 473, `crab.c` line 87: `}`

```text
> stepWhile pc!=f53d      frame 3  line 10  cycle 58
F055  rts
A=01  X=00  Y=00  SP=F7  PC=F53D
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** The end of the function `CrabShow`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 106.

#### Step 378 of 473, `item.c` line 198: `return 1;`

```text
> stepWhile pc!=f576      frame 3  line 10  cycle 68
F53D  ldx #$00
F53F  lda #$01
F541  rts
A=01  X=00  Y=00  SP=F9  PC=F576
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 18 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 06 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 3C F5   75 F5 B7 F3 33 F7 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 10 after the vertical sync, at pixel 136.

---

**Let the crab come to its right end.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> ram $ca #1  g_room = 1
> ram $cb #12  g_room_first = 12
> ram $9c #104  g_x = 104
> ram $c5 #20  g_keeper_x = 20
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f062  here the steps begin
```

#### Step 379 of 473, `crab.c` line 46: `else if (g_x == MAX_X)`

```text
> stepWhile pc!=f069      frame 2  line 180  cycle 16
F062  lda g_x
F065  cmp #$68
F067  bne $f06e
A=68  X=5F  Y=27  SP=F7  PC=F069
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 68 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** If not, one more question: is `g_x == MAX_X` true? Then the next part runs. `g_x`: Left edge in pixels. `MAX_X` is `104`: Farthest right column, as the crab is 16 pixels wide.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

#### Step 380 of 473, `crab.c` line 47: `g_left = 1;`

```text
> stepWhile pc!=f06e      frame 2  line 180  cycle 22
F069  lda #$01
F06B  sta g_x+1
A=01  X=5F  Y=27  SP=F7  PC=F06E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 68*01 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Puts `1` into `g_left`. `g_left`: Whether the crab walks left.
- **RAM:** `g_x[1]` at `$9D` was 0 and is now **1**.
- **Picture:** The beam is in line 180 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f073` to go on.

#### Step 381 of 473, `crab.c` line 49: `--g_x;`

```text
> stepWhile pc!=f076      frame 2  line 180  cycle 34
F073  dec g_x
A=01  X=5F  Y=27  SP=F7  PC=F076
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00*67 01 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** Takes 1 away from `g_x`. `g_x`: Left edge in pixels.
- **RAM:** `g_x` at `$9C` was 104 and is now **103**.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 34.

#### Step 382 of 473, `crab.c` line 50: `else`

```text
> stepWhile pc!=f024      frame 2  line 180  cycle 40
F076  rts
A=01  X=5F  Y=27  SP=F9  PC=F024
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 67 01 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 14 28 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   23 F0 1B F7 42 F7 16 F0
```

- **What:** If not, the next part runs.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 180 after the vertical sync, at pixel 52.

---

**Stand in the way of the crab.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> ram $ca #1  g_room = 1
> ram $cb #12  g_room_first = 12
> ram $9c #60  g_x = 60
> ram $c5 #62  g_keeper_x = 62
> ram $c6 #56  g_keeper_y = 56
> stepWhile pc!=f098  here the steps begin
```

#### Step 383 of 473, `crab.c` line 63: `gap = g_keeper_y + PINCH_ROWS;`

```text
> stepWhile pc!=f0a1      frame 2  line 181  cycle 11
F098  lda g_keeper_y
F09B  clc
F09C  adc #$05
F09E  sta g_x+2
A=3D  X=5F  Y=27  SP=F7  PC=F0A1
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00*3D 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 3E 38 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Puts `g_keeper_y + PINCH_ROWS` into `gap`. `g_keeper_y`: Top row, 1 to 88. `PINCH_ROWS` is `5`: Rows above or below the crab where it can pinch.
- **RAM:** `g_x[2]` at `$9E` was 6 and is now **61**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 384 of 473, `crab.c` line 64: `gap -= CRAB_Y;`

```text
> stepWhile pc!=f0a7      frame 2  line 181  cycle 19
F0A1  sec
F0A2  sbc #$38
F0A4  sta g_x+2
A=05  X=5F  Y=27  SP=F7  PC=F0A7
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00*05 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 3E 38 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Takes `CRAB_Y` away from `gap`. `CRAB_Y` is `56`: Row of the crab, below the way in from the Rocks.
- **RAM:** `g_x[2]` at `$9E` was 61 and is now **5**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 385 of 473, `crab.c` line 65: `return gap <= PINCH_ROWS + PINCH_ROWS;`

```text
> stepWhile pc!=f027      frame 2  line 181  cycle 37
F0A7  cmp #$0b
F0A9  jmp boolult
FB81  bcc ret1
FB6A  ldx #$00
FB6C  lda #$01
FB6E  rts
A=01  X=00  Y=27  SP=F9  PC=F027
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 05 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 3E 38 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   26 F0 1B F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `gap <= PINCH_ROWS + PINCH_ROWS`. `PINCH_ROWS` is `5`: Rows above or below the crab where it can pinch.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 43.

The program runs through lines that you know. Type `stepWhile pc!=f02a` to go on.

#### Step 386 of 473, `crab.c` line 73: `RoomEnter(ROOM_ROCKS);`

```text
> stepWhile pc!=f752      frame 2  line 181  cycle 49
F02A  lda #$00
F02C  jsr RoomEnter
A=00  X=01  Y=27  SP=F7  PC=F752
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 05 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 3E 38 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *2E F0 1B F7 42 F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `ROOM_ROCKS`. After that, the program goes on here. `ROOM_ROCKS` is `0`: Number of the Rocks room.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f02f` to go on.

#### Step 387 of 473, `crab.c` line 74: `KeeperInit();`

```text
> stepWhile pc!=f580      frame 2  line 183  cycle 9
F02F  jsr KeeperInit
A=00  X=01  Y=00  SP=F7  PC=F580
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 05 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 3E 38 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 54 F7  *31 F0 1B F7 42 F7 16 F0
```

- **What:** Calls the function `KeeperInit`: Puts the keeper at the start position. After that, the program goes on here.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 183 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f032` to go on.

#### Step 388 of 473, `crab.c` line 75: `SoundPlay(SOUND_KEEPER_HIT);`

```text
> stepWhile pc!=f95f      frame 2  line 183  cycle 42
F032  lda #$04
F034  jmp SoundPlay
A=04  X=01  Y=00  SP=F9  PC=F95F
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 3D 00 05 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 54 F7   31 F0 1B F7 42 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_KEEPER_HIT`. After that, the program goes on here. `SOUND_KEEPER_HIT` is `4`: Keeper hit or bitten.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 183 after the vertical sync, at pixel 58.

---

**Stand at the tower door with the key.** Start the program again, and type:

```text
> stepWhile pc!=f2a4  GateUpdate
> ram $ad #3  g_item_held = 3
> ram $c5 #76  g_keeper_x = 76
> ram $c6 #8  g_keeper_y = 8
> stepWhile pc!=f32b  here the steps begin
```

#### Step 389 of 473, `gate.c` line 52: `return g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN;`

```text
> stepWhile pc!=f345      frame 1  line 6  cycle 28
F32B  lda (c_sp,x)
F32D  tay
F32E  lda g_touch_rows,y
F331  cmp g_keeper_y
F334  bne $f33d
F336  lda g_open+4
F339  cmp #$27
F33B  bcc $f341
F341  lda #$01
F343  ldx #$00
A=01  X=00  Y=01  SP=F9  PC=F345
$80  00 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 01 13 03 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 08 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 C8 F2 30 F7 16 F0
```

- **What:** Leaves the function and gives back `g_item_held == g_openers[i] && g_keeper_y == g_touch_rows[i] && gap <= GATE_SPAN`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `g_openers`: Item that opens each gate. `g_keeper_y`: Top row, 1 to 88. `g_touch_rows`: Keeper's row while touching each gate. `GATE_SPAN` is `38`: Columns from there to the farthest right one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 6 after the vertical sync, at pixel 16.

The program runs through lines that you know. Type `stepWhile pc!=f2db` to go on.

#### Step 390 of 473, `gate.c` line 70: `SoundPlay(SOUND_GATE);`

```text
> stepWhile pc!=f95f      frame 1  line 7  cycle 0
F2DB  lda #$07
F2DD  jsr SoundPlay
A=07  X=01  Y=01  SP=F9  PC=F95F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 01 00 01 13 03 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 08 00   00 00 00 00 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3*DF F2 30 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_GATE`. After that, the program goes on here. `SOUND_GATE` is `7`: Gate opening.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 7 after the vertical sync, in the dark part at the left.

---

**Stand on the crank in the Boathouse, and press the button.** Start the program again, and type:

```text
> stepWhile pc!=f3af  ItemUpdate
> joy0Fire 0  button is held
> ram $ca #2  g_room = 2
> ram $cb #24  g_room_first = 24
> ram $c5 #76  g_keeper_x = 76
> ram $c6 #44  g_keeper_y = 44
> stepWhile pc!=f445  here the steps begin
```

#### Step 391 of 473, `item.c` line 121: `g_item_held = FindTouched();`

```text
> stepWhile pc!=f3ce      frame 1  line 8  cycle 6
F445  jsr FindTouched
A=04  X=00  Y=02  SP=F7  PC=F3CE
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *47*F4 B1 F3 33 F7 16 F0
```

- **What:** Puts `FindTouched()` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `FindTouched`: Finds an item that touches the keeper.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

### `FindTouched` in `item.c`

#### Step 392 of 473, `item.c` line 90: `for (i = 0; i < ITEM_COUNT; ++i) {`

```text
> stepWhile pc!=f3db      frame 1  line 8  cycle 22
F3CE  lda #$00
F3D0  sta g_button_down+2
F3D3  tax
F3D4  lda g_button_down+2
F3D7  cmp #$04
F3D9  bcs $f424
A=00  X=00  Y=02  SP=F7  PC=F3DB
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** A loop. It begins with `i = 0`. It goes on while `i < ITEM_COUNT` is true, and does `++i` after each round. `ITEM_COUNT` is `4`: Number of items.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 393 of 473, `item.c` line 91: `if (g_item_rooms[i] != g_room)`

```text
> stepWhile pc!=f3e4      frame 1  line 8  cycle 34
F3DB  ldy g_button_down+2
F3DE  lda g_item_rooms,y
F3E1  cmp g_room
A=02  X=00  Y=00  SP=F7  PC=F3E4
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Is `g_item_rooms[i] != g_room` true? Then the next part runs. `g_item_rooms`: Room of each item. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 34.

#### Step 394 of 473, `item.c` line 92: `continue;`

```text
> stepWhile pc!=f3e6      frame 1  line 8  cycle 36
F3E4  bne $f41e
A=02  X=00  Y=00  SP=F7  PC=F3E6
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Skips the rest of this round and goes on with the next one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 40.

#### Step 395 of 473, `item.c` line 94: `gap = g_xs[i] + REACH;`

```text
> stepWhile pc!=f3f2      frame 1  line 8  cycle 52
F3E6  ldy g_button_down+2
F3E9  lda g_xs,y
F3EC  clc
F3ED  adc #$07
F3EF  sta g_button_down+3
A=53  X=00  Y=00  SP=F7  PC=F3F2
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00*53 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_xs[i] + REACH` into `gap`. `g_xs`: Left edge of each item. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows.
- **RAM:** `g_button_down[3]` at `$C3` was 0 and is now **83**.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 88.

#### Step 396 of 473, `item.c` line 95: `gap -= g_keeper_x;`

```text
> stepWhile pc!=f3fe      frame 1  line 8  cycle 68
F3F2  lda g_keeper_x
F3F5  eor #$ff
F3F7  sec
F3F8  adc g_button_down+3
F3FB  sta g_button_down+3
A=07  X=00  Y=00  SP=F7  PC=F3FE
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00*07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Takes `g_keeper_x` away from `gap`. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** `g_button_down[3]` at `$C3` was 83 and is now **7**.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 136.

#### Step 397 of 473, `item.c` line 96: `if (gap > REACH + REACH)`

```text
> stepWhile pc!=f400      frame 1  line 8  cycle 70
F3FE  cmp #$0f
A=07  X=00  Y=00  SP=F7  PC=F400
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Is `gap > REACH + REACH` true? Then the next part runs. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 142.

#### Step 398 of 473, `item.c` line 97: `continue;`

```text
> stepWhile pc!=f402      frame 1  line 8  cycle 72
F400  bcs $f41e
A=07  X=00  Y=00  SP=F7  PC=F402
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Skips the rest of this round and goes on with the next one.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, at pixel 148.

#### Step 399 of 473, `item.c` line 98: `gap = g_ys[i] + REACH;`

```text
> stepWhile pc!=f40e      frame 1  line 9  cycle 12
F402  ldy g_button_down+2
F405  lda g_ys,y
F408  clc
F409  adc #$07
F40B  sta g_button_down+3
A=33  X=00  Y=00  SP=F7  PC=F40E
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00*33 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Puts `g_ys[i] + REACH` into `gap`. `g_ys`: Top row of each item. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows.
- **RAM:** `g_button_down[3]` at `$C3` was 7 and is now **51**.
- **Picture:** The beam is in line 9 after the vertical sync, in the dark part at the left.

#### Step 400 of 473, `item.c` line 99: `gap -= g_keeper_y;`

```text
> stepWhile pc!=f41a      frame 1  line 9  cycle 28
F40E  lda g_keeper_y
F411  eor #$ff
F413  sec
F414  adc g_button_down+3
F417  sta g_button_down+3
A=07  X=00  Y=00  SP=F7  PC=F41A
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00*07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Takes `g_keeper_y` away from `gap`. `g_keeper_y`: Top row, 1 to 88.
- **RAM:** `g_button_down[3]` at `$C3` was 51 and is now **7**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 16.

#### Step 401 of 473, `item.c` line 100: `if (gap <= REACH + REACH)`

```text
> stepWhile pc!=f41c      frame 1  line 9  cycle 30
F41A  cmp #$0f
A=07  X=00  Y=00  SP=F7  PC=F41C
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Is `gap <= REACH + REACH` true? Then the next part runs. `REACH` is `7`: Farthest that the keeper can reach, in pixels or rows.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 22.

#### Step 402 of 473, `item.c` line 101: `break;`

```text
> stepWhile pc!=f424      frame 1  line 9  cycle 33
F41C  bcc $f424
A=07  X=00  Y=00  SP=F7  PC=F424
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Leaves the loop now.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 31.

#### Step 403 of 473, `item.c` line 103: `return i;`

```text
> stepWhile pc!=f427      frame 1  line 9  cycle 37
F424  lda g_button_down+2
A=00  X=00  Y=00  SP=F7  PC=F427
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Leaves the function and gives back `i`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 43.

#### Step 404 of 473, `item.c` line 104: `}`

```text
> stepWhile pc!=f448      frame 1  line 9  cycle 43
F427  rts
A=00  X=00  Y=00  SP=F9  PC=F448
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** The end of the function `FindTouched`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 61.

#### Step 405 of 473, `item.c` line 121: `g_item_held = FindTouched();`

```text
> stepWhile pc!=f44b      frame 1  line 9  cycle 47
F448  sta g_item_held
A=00  X=00  Y=00  SP=F9  PC=F44B
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13*00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Puts `FindTouched()` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `FindTouched`: Finds an item that touches the keeper.
- **RAM:** `g_item_held` at `$AD` was 4 and is now **0**.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 73.

#### Step 406 of 473, `item.c` line 122: `if (g_item_held != ITEM_NONE)`

```text
> stepWhile pc!=f44f      frame 1  line 9  cycle 51
F44B  cmp #$04
F44D  beq $f476
A=00  X=00  Y=00  SP=F9  PC=F44F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Is `g_item_held != ITEM_NONE` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 85.

#### Step 407 of 473, `item.c` line 123: `SoundPlay(SOUND_PICK_UP);`

```text
> stepWhile pc!=f451      frame 1  line 9  cycle 53
F44F  lda #$05
A=05  X=00  Y=00  SP=F9  PC=F451
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_PICK_UP`. After that, the program goes on here. `SOUND_PICK_UP` is `5`: Item picked up.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 91.

#### Step 408 of 473, `item.c` line 124: `} else if (g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health) {`

```text
> stepWhile pc!=f95f      frame 1  line 9  cycle 56
F451  jmp SoundPlay
A=05  X=00  Y=00  SP=F9  PC=F95F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 07 00 4C 2C 00   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   47 F4 B1 F3 33 F7 16 F0
```

- **What:** If not, one more question: is `g_item_held == ITEM_HORN && g_room == ROOM_GROTTO && g_eel_health` true? Then the next part runs. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_HORN` is `1`: Number of the foghorn, which hurts the eel. `g_room`: Number of the current room, such as ROOM_ROCKS. `ROOM_GROTTO` is `6`: Number of the Grotto room. `g_eel_health`: Hits the eel can still take, 0 once it is dead.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 9 after the vertical sync, at pixel 100.

---

**Carry the crank, and press the button.** Start the program again, and type:

```text
> stepWhile pc!=f3af  ItemUpdate
> joy0Fire 0  button is held
> ram $ad #0  g_item_held = 0
> stepWhile pc!=f46c  here the steps begin
```

#### Step 409 of 473, `item.c` line 128: `g_item_held = ITEM_NONE;`

```text
> stepWhile pc!=f471      frame 1  line 8  cycle 16
F46C  lda #$04
F46E  sta g_item_held
A=04  X=00  Y=02  SP=F9  PC=F471
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13*04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 33 F7 16 F0
```

- **What:** Puts `ITEM_NONE` into `g_item_held`. `g_item_held`: Item the keeper carries, or ITEM_NONE. `ITEM_NONE` is `ITEM_COUNT`: Stands for no item.
- **RAM:** `g_item_held` at `$AD` was 0 and is now **4**.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

#### Step 410 of 473, `item.c` line 129: `SoundPlay(SOUND_DROP);`

```text
> stepWhile pc!=f95f      frame 1  line 8  cycle 21
F471  lda #$06
F473  jmp SoundPlay
A=06  X=00  Y=02  SP=F9  PC=F95F
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 00 00 00 4C 20   24 78 2C 48 24 50 00 00
$C0  01 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   03 F3 B1 F3 33 F7 16 F0
```

- **What:** Calls the function `SoundPlay`: Starts a sound, in place of the one playing. It gets `SOUND_DROP`. After that, the program goes on here. `SOUND_DROP` is `6`: Item dropped.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 8 after the vertical sync, in the dark part at the left.

---

**Carry the crank at the right edge, near the floor.** Start the program again, and type:

```text
> stepWhile pc!=f3af  ItemUpdate
> ram $ad #0  g_item_held = 0
> ram $c5 #152  g_keeper_x = 152
> ram $c6 #88  g_keeper_y = 88
> stepWhile pc!=f4fc  here the steps begin
```

#### Step 411 of 473, `item.c` line 179: `g_item_shown_y = LAST_Y;`

```text
> stepWhile pc!=f501      frame 1  line 12  cycle 49
F4FC  lda #$50
F4FE  sta g_item_shown_y
A=50  X=00  Y=00  SP=F7  PC=F501
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 00 05   07 06 98*50 00 00 98 20   24 78 58 48 24 50 00 01
$C0  00 04 00 00 01 98 58 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `LAST_Y` into `g_item_shown_y`. `g_item_shown_y`: Top row of the item on screen. `LAST_Y` is `80`: Lowest row of a sprite above the floor.
- **RAM:** `g_item_shown_y` at `$B3` was 88 and is now **80**.
- **Picture:** The beam is in line 12 after the vertical sync, at pixel 79.

The program runs through lines that you know. Type `stepWhile pc!=f4b9` to go on.

#### Step 412 of 473, `item.c` line 161: `g_item_shown_x = g_keeper_x;`

```text
> stepWhile pc!=f4bf      frame 1  line 13  cycle 55
F4B9  lda g_keeper_x
F4BC  sta g_item_shown_x
A=98  X=00  Y=00  SP=F5  PC=F4BF
$80  00 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 00 00 05   07 06*98 50 00 00 98 20   24 78 58 48 24 50 00 01
$C0  00 04 00 00 01 98 58 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 24 F5   6F F5 B7 F3 33 F7 16 F0
```

- **What:** Puts `g_keeper_x` into `g_item_shown_x`. `g_item_shown_x`: Left edge of the item on screen. `g_keeper_x`: Left edge in pixels, 0 to 152.
- **RAM:** `g_item_shown_x` at `$B2` was 160 and is now **152**.
- **Picture:** The beam is in line 13 after the vertical sync, at pixel 97.

---

**Stand at the left edge, and walk to the left.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Left 0  left is held
> ram $c5 #0  g_keeper_x = 0
> ram $c6 #44  g_keeper_y = 44
> stepWhile pc!=f600  here the steps begin
```

#### Step 413 of 473, `keeper.c` line 83: `TIA.refp0 = FACE_LEFT;`

```text
> stepWhile pc!=f604      frame 2  line 179  cycle 17
F600  lda #$08
F602  sta refp0
A=08  X=5F  Y=27  SP=F7  PC=F604
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 00 2C 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `FACE_LEFT` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite. `FACE_LEFT` is `0x08`: Sprite mirror bit, which makes the keeper face left.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP0` gets `$08`.
- **Picture:** The beam is in line 179 after the vertical sync, in the dark part at the left.

#### Step 414 of 473, `keeper.c` line 84: `g_keeper_faces_left = 1;`

```text
> stepWhile pc!=f609      frame 2  line 179  cycle 23
F604  lda #$01
F606  sta g_keeper_faces_left
A=01  X=5F  Y=27  SP=F7  PC=F609
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 00 2C*01   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `1` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** `g_keeper_faces_left` at `$C7` was 0 and is now **1**.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 1.

#### Step 415 of 473, `keeper.c` line 85: `if (g_keeper_x == LEFT_EDGE) {`

```text
> stepWhile pc!=f60e      frame 2  line 179  cycle 29
F609  lda g_keeper_x
F60C  bne $f61d
A=00  X=5F  Y=27  SP=F7  PC=F60E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 00 2C 01   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `g_keeper_x == LEFT_EDGE` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 19.

#### Step 416 of 473, `keeper.c` line 86: `RoomEnter(g_room_left[g_room]);`

```text
> stepWhile pc!=f752      frame 2  line 179  cycle 43
F60E  ldy g_room
F611  lda g_room_left,y
F614  jsr RoomEnter
A=02  X=5F  Y=00  SP=F5  PC=F752
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 00 2C 01   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00*16*F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_left[g_room]`. After that, the program goes on here. `g_room_left`: Room to the left of each room. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 61.

The program runs through lines that you know. Type `stepWhile pc!=f617` to go on.

#### Step 417 of 473, `keeper.c` line 87: `g_keeper_x = RIGHT_EDGE;`

```text
> stepWhile pc!=f61c      frame 2  line 181  cycle 4
F617  lda #$98
F619  sta g_keeper_x
A=98  X=5F  Y=02  SP=F7  PC=F61C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00*98 2C 01   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 54 F7 16 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `RIGHT_EDGE` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column.
- **RAM:** `g_keeper_x` at `$C5` was 0 and is now **152**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 418 of 473, `keeper.c` line 88: `} else if (IsColumnFree(g_keeper_x - 1)) {`

```text
> stepWhile pc!=f596      frame 2  line 181  cycle 10
F61C  rts
A=98  X=5F  Y=02  SP=F9  PC=F596
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 98 2C 01   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 02   00 00 00 00 54 F7 16 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f61d` to go on.

#### Step 419 of 473, `keeper.c` line 88: `} else if (IsColumnFree(g_keeper_x - 1)) {`

```text
> stepWhile pc!=f599      frame 3  line 230  cycle 44
F61D  lda g_keeper_x
F620  sec
F621  sbc #$01
F623  jsr IsColumnFree
A=97  X=5F  Y=27  SP=F5  PC=F599
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 54 F7*25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 64.

### `IsColumnFree` in `keeper.c`

#### Step 420 of 473, `keeper.c` line 55: `static unsigned char IsColumnFree(unsigned char x) {`

```text
> stepWhile pc!=f59c      frame 3  line 230  cycle 74
F599  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=97  X=5F  Y=00  SP=F5  PC=F59C
$80  27 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*97   00 00 00 00*9B*F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** The function `IsColumnFree` begins here. Checks a pixel column next to the keeper. It gets the number `x`: Pixel column to check. It gives back: 1 if the keeper can enter it, else 0.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 154.

#### Step 421 of 473, `keeper.c` line 56: `g_room_probe_x = x;`

```text
> stepWhile pc!=f5a3      frame 3  line 231  cycle 9
F59C  ldy #$00
F59E  lda (c_sp),y
F5A0  sta g_room_probe_x
A=97  X=5F  Y=00  SP=F5  PC=F5A3
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18*97 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 9B F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159.
- **RAM:** `g_room_probe_x` at `$CC` was 0 and is now **151**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 422 of 473, `keeper.c` line 57: `g_room_probe_y = g_keeper_y;`

```text
> stepWhile pc!=f5a9      frame 3  line 231  cycle 17
F5A3  lda g_keeper_y
F5A6  sta g_room_probe_y
A=2C  X=5F  Y=00  SP=F5  PC=F5A9
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97*2C 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 9B F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `g_keeper_y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `g_keeper_y`: Top row.
- **RAM:** `g_room_probe_y` at `$CD` was 0 and is now **44**.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 423 of 473, `keeper.c` line 58: `if (RoomIsWall())`

```text
> stepWhile pc!=f784      frame 3  line 231  cycle 23
F5A9  jsr RoomIsWall
A=2C  X=5F  Y=00  SP=F3  PC=F784
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 2C 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00*AB F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 1.

The program runs through lines that you know. Type `stepWhile pc!=f79f` to go on.

#### Step 424 of 473, `room.c` line 60: `if (g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END)`

```text
> stepWhile pc!=f7ab      frame 3  line 231  cycle 70
F79F  lda g_room_probe_x
F7A2  cmp #$08
F7A4  bcs $f7ab
A=97  X=5F  Y=02  SP=F3  PC=F7AB
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 2C 25 05   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 AB F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `g_room_blocks[g_room] == BLOCK_LEFT && g_room_probe_x < LEFT_WALL_END` true? Then the next part runs. `g_room_blocks`: Column of the wall that closes one side, or 0. `g_room`: Number of the current room. `BLOCK_LEFT` is `1`: Column of the ball when it closes the left side. `g_room_probe_x`: Pixel column that RoomIsWall looks at. `LEFT_WALL_END` is `8`: First pixel past the left wall.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 142.

The program runs through lines that you know. Type `stepWhile pc!=f7d2` to go on.

#### Step 425 of 473, `room.c` line 67: `column = LAST_COLUMN - column;`

```text
> stepWhile pc!=f7db      frame 3  line 232  cycle 41
F7D2  lda #$27
F7D4  sec
F7D5  sbc g_room_probe_y+1
F7D8  sta g_room_probe_y+1
A=02  X=5F  Y=02  SP=F3  PC=F7DB
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 2C*02 1D   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 AB F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `LAST_COLUMN - column` into `column`. `LAST_COLUMN` is `39`: Last playfield column of the whole screen.
- **RAM:** `g_room_probe_y[1]` at `$CE` was 37 and is now **2**.
- **Picture:** The beam is in line 232 after the vertical sync, at pixel 55.

The program runs through lines that you know. Type `stepWhile pc!=f5ac` to go on.

#### Step 426 of 473, `keeper.c` line 58: `if (RoomIsWall())`

```text
> stepWhile pc!=f5b5      frame 3  line 233  cycle 3
F5AC  tax
F5AD  beq $f5b5
A=00  X=00  Y=02  SP=F5  PC=F5B5
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 2C 02 1D   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 AB F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

#### Step 427 of 473, `keeper.c` line 60: `g_room_probe_y += KEEPER_HEIGHT - 1;`

```text
> stepWhile pc!=f5be      frame 3  line 233  cycle 15
F5B5  lda #$07
F5B7  clc
F5B8  adc g_room_probe_y
F5BB  sta g_room_probe_y
A=33  X=00  Y=02  SP=F5  PC=F5BE
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97*33 02 1D   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 AB F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Adds `KEEPER_HEIGHT - 1` to `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** `g_room_probe_y` at `$CD` was 44 and is now **51**.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

#### Step 428 of 473, `keeper.c` line 61: `return !RoomIsWall();`

```text
> stepWhile pc!=f784      frame 3  line 233  cycle 21
F5BE  jsr RoomIsWall
A=33  X=00  Y=02  SP=F3  PC=F784
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 33 02 1D   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00*C0 F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f5c1` to go on.

#### Step 429 of 473, `keeper.c` line 61: `return !RoomIsWall();`

```text
> stepWhile pc!=f5c6      frame 3  line 235  cycle 16
F5C1  jsr bnega
FB24  tax
FB25  bne $fb2a
FB27  lda #$01
FB29  rts
F5C4  ldx #$00
A=01  X=00  Y=02  SP=F5  PC=F5C6
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 33 02 1E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00*C3 F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 430 of 473, `keeper.c` line 62: `}`

```text
> stepWhile pc!=f626      frame 3  line 235  cycle 33
F5C6  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=01  X=00  Y=02  SP=F7  PC=F626
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 33 02 1E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 C3 F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** The end of the function `IsColumnFree`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 31.

#### Step 431 of 473, `keeper.c` line 88: `} else if (IsColumnFree(g_keeper_x - 1)) {`

```text
> stepWhile pc!=f629      frame 3  line 235  cycle 37
F626  tax
F627  beq $f65e
A=01  X=01  Y=02  SP=F7  PC=F629
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 98 2C 01   00 00 02 18 97 33 02 1E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 C3 F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsColumnFree(g_keeper_x - 1)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 43.

#### Step 432 of 473, `keeper.c` line 89: `--g_keeper_x;`

```text
> stepWhile pc!=f62c      frame 3  line 235  cycle 43
F629  dec g_keeper_x
A=01  X=01  Y=02  SP=F7  PC=F62C
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01*97 2C 01   00 00 02 18 97 33 02 1E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 C3 F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Takes 1 away from `g_keeper_x`. `g_keeper_x`: Left edge in pixels.
- **RAM:** `g_keeper_x` at `$C5` was 152 and is now **151**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 61.

#### Step 433 of 473, `keeper.c` line 91: `} else if (!(RIOT.swcha & JOY_RIGHT)) {`

```text
> stepWhile pc!=f596      frame 3  line 235  cycle 49
F62C  rts
A=01  X=01  Y=02  SP=F9  PC=F596
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 4C 2C 00 36 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 01 97 2C 01   00 00 02 18 97 33 02 1E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 97   00 00 00 00 C3 F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_RIGHT)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_RIGHT` is `0x80`: Joystick right bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 79.

---

**Stand at the right edge, and walk to the right.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Right 0  right is held
> ram $c5 #152  g_keeper_x = 152
> ram $c6 #44  g_keeper_y = 44
> stepWhile pc!=f634  here the steps begin
```

#### Step 434 of 473, `keeper.c` line 92: `TIA.refp0 = 0;`

```text
> stepWhile pc!=f636      frame 2  line 179  cycle 24
F634  sta refp0
A=00  X=5F  Y=27  SP=F7  PC=F636
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 98 2C 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `0` into `TIA.refp0`. `TIA.refp0` mirrors the first sprite.
- **RAM:** Nothing in the RAM changes.
- **Chips:** `REFP0` gets `$00`.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 4.

#### Step 435 of 473, `keeper.c` line 93: `g_keeper_faces_left = 0;`

```text
> stepWhile pc!=f639      frame 2  line 179  cycle 28
F636  sta g_keeper_faces_left
A=00  X=5F  Y=27  SP=F7  PC=F639
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 98 2C 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `0` into `g_keeper_faces_left`. `g_keeper_faces_left`: 1 if the keeper faces left, else 0.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 16.

#### Step 436 of 473, `keeper.c` line 94: `if (g_keeper_x == RIGHT_EDGE) {`

```text
> stepWhile pc!=f640      frame 2  line 179  cycle 36
F639  lda g_keeper_x
F63C  cmp #$98
F63E  bne $f64f
A=98  X=5F  Y=27  SP=F7  PC=F640
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 98 2C 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `g_keeper_x == RIGHT_EDGE` true? Then the next part runs. `g_keeper_x`: Left edge in pixels. `RIGHT_EDGE` is `152`: Farthest right column.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 40.

#### Step 437 of 473, `keeper.c` line 95: `RoomEnter(g_room_right[g_room]);`

```text
> stepWhile pc!=f752      frame 2  line 179  cycle 50
F640  ldy g_room
F643  lda g_room_right,y
F646  jsr RoomEnter
A=01  X=5F  Y=00  SP=F5  PC=F752
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 98 2C 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00*48*F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_right[g_room]`. After that, the program goes on here. `g_room_right`: Room to the right of each room. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 82.

The program runs through lines that you know. Type `stepWhile pc!=f649` to go on.

#### Step 438 of 473, `keeper.c` line 96: `g_keeper_x = LEFT_EDGE;`

```text
> stepWhile pc!=f64e      frame 2  line 181  cycle 11
F649  lda #$00
F64B  sta g_keeper_x
A=00  X=5F  Y=01  SP=F7  PC=F64E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00*00 2C 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 54 F7 48 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Puts `LEFT_EDGE` into `g_keeper_x`. `g_keeper_x`: Left edge in pixels. `LEFT_EDGE` is `0`: Farthest left column.
- **RAM:** `g_keeper_x` at `$C5` was 152 and is now **0**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 439 of 473, `keeper.c` line 97: `} else if (IsColumnFree(g_keeper_x + KEEPER_WIDTH)) {`

```text
> stepWhile pc!=f596      frame 2  line 181  cycle 17
F64E  rts
A=00  X=5F  Y=01  SP=F9  PC=F596
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 00 2C 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 54 F7 48 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

The program runs through lines that you know. Type `stepWhile pc!=f64f` to go on.

#### Step 440 of 473, `keeper.c` line 97: `} else if (IsColumnFree(g_keeper_x + KEEPER_WIDTH)) {`

```text
> stepWhile pc!=f599      frame 3  line 230  cycle 51
F64F  lda g_keeper_x
F652  clc
F653  adc #$08
F655  jsr IsColumnFree
A=08  X=5F  Y=27  SP=F5  PC=F599
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 F9 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 24 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 00 2C 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 54 F7*57*F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 85.

The program runs through lines that you know. Type `stepWhile pc!=f658` to go on.

#### Step 441 of 473, `keeper.c` line 97: `} else if (IsColumnFree(g_keeper_x + KEEPER_WIDTH)) {`

```text
> stepWhile pc!=f65b      frame 3  line 235  cycle 22
F658  tax
F659  beq $f65e
A=01  X=01  Y=02  SP=F7  PC=F65B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 F9 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 24 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 00 2C 00   00 00 01 0C 08 33 02 12   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 08   00 00 00 00 C3 F5 57 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsColumnFree(g_keeper_x + KEEPER_WIDTH)` true? Then the next part runs. `IsColumnFree`: Checks a pixel column next to the keeper. `g_keeper_x`: Left edge in pixels. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, in the dark part at the left.

#### Step 442 of 473, `keeper.c` line 98: `++g_keeper_x;`

```text
> stepWhile pc!=f65e      frame 3  line 235  cycle 28
F65B  inc g_keeper_x
A=01  X=01  Y=02  SP=F7  PC=F65E
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 01 00 F9 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 01 38 30 24 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00*01 2C 00   00 00 01 0C 08 33 02 12   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 08   00 00 00 00 C3 F5 57 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Adds 1 to `g_keeper_x`. `g_keeper_x`: Left edge in pixels.
- **RAM:** `g_keeper_x` at `$C5` was 0 and is now **1**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 16.

---

**Stand at the top edge, and walk up.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Up 0  up is held
> ram $c6 #1  g_keeper_y = 1
> stepWhile pc!=f666  here the steps begin
```

#### Step 443 of 473, `keeper.c` line 108: `if (g_keeper_y == TOP_EDGE) {`

```text
> stepWhile pc!=f66d      frame 2  line 179  cycle 47
F666  lda g_keeper_y
F669  cmp #$01
F66B  bne $f67c
A=01  X=5F  Y=27  SP=F9  PC=F66D
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 01 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `g_keeper_y == TOP_EDGE` true? Then the next part runs. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 73.

#### Step 444 of 473, `keeper.c` line 109: `RoomEnter(g_room_up[g_room]);`

```text
> stepWhile pc!=f752      frame 2  line 179  cycle 61
F66D  ldy g_room
F670  lda g_room_up,y
F673  jsr RoomEnter
A=03  X=5F  Y=00  SP=F7  PC=F752
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 01 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *75*F6 18 F7 42 F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_up[g_room]`. After that, the program goes on here. `g_room_up`: Room above each room. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 115.

The program runs through lines that you know. Type `stepWhile pc!=f676` to go on.

#### Step 445 of 473, `keeper.c` line 110: `g_keeper_y = BOTTOM_EDGE;`

```text
> stepWhile pc!=f67b      frame 2  line 181  cycle 21
F676  lda #$58
F678  sta g_keeper_y
A=58  X=5F  Y=03  SP=F9  PC=F67B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C*58 00   00 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 03   00 00 00 00 00 00 54 F7   75 F6 18 F7 42 F7 16 F0
```

- **What:** Puts `BOTTOM_EDGE` into `g_keeper_y`. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row.
- **RAM:** `g_keeper_y` at `$C6` was 1 and is now **88**.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

#### Step 446 of 473, `keeper.c` line 111: `} else if (IsRowFree(g_keeper_y - 1)) {`

```text
> stepWhile pc!=f719      frame 2  line 181  cycle 27
F67B  rts
A=58  X=5F  Y=03  SP=FB  PC=F719
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 03   00 00 00 00 00 00 54 F7   75 F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 13.

The program runs through lines that you know. Type `stepWhile pc!=f67c` to go on.

#### Step 447 of 473, `keeper.c` line 111: `} else if (IsRowFree(g_keeper_y - 1)) {`

```text
> stepWhile pc!=f5c9      frame 3  line 230  cycle 62
F67C  lda g_keeper_y
F67F  sec
F680  sbc #$01
F682  jsr IsRowFree
A=57  X=5F  Y=07  SP=F7  PC=F5C9
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 54 F7  *84*F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 118.

### `IsRowFree` in `keeper.c`

#### Step 448 of 473, `keeper.c` line 69: `static unsigned char IsRowFree(unsigned char y) {`

```text
> stepWhile pc!=f5cc      frame 3  line 231  cycle 16
F5C9  jsr pusha
FB92  ldy c_sp
FB94  beq $fb9d
FB96  dec c_sp
FB98  ldy #$00
FB9A  sta (c_sp),y
FB9C  rts
A=57  X=5F  Y=00  SP=F7  PC=F5CC
$80  27 00*EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00*57   00 00 00 00 00 00*CB*F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** The function `IsRowFree` begins here. Checks a row above or below the keeper. It gets the number `y`: Row to check. It gives back: 1 if the keeper can enter it, else 0.
- **RAM:** `c_sp` at `$82` was 240 and is now **239**. The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, in the dark part at the left.

#### Step 449 of 473, `keeper.c` line 70: `g_room_probe_y = y;`

```text
> stepWhile pc!=f5d3      frame 3  line 231  cycle 27
F5CC  ldy #$00
F5CE  lda (c_sp),y
F5D0  sta g_room_probe_y
A=57  X=5F  Y=00  SP=F7  PC=F5D3
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 00*57 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 CB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Puts `y` into `g_room_probe_y`. `g_room_probe_y`: Row that RoomIsWall looks at, 0 to 95.
- **RAM:** `g_room_probe_y` at `$CD` was 0 and is now **87**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 13.

#### Step 450 of 473, `keeper.c` line 71: `g_room_probe_x = g_keeper_x;`

```text
> stepWhile pc!=f5d9      frame 3  line 231  cycle 35
F5D3  lda g_keeper_x
F5D6  sta g_room_probe_x
A=4C  X=5F  Y=00  SP=F7  PC=F5D9
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24*4C 57 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 CB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Puts `g_keeper_x` into `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `g_keeper_x`: Left edge in pixels.
- **RAM:** `g_room_probe_x` at `$CC` was 0 and is now **76**.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 37.

#### Step 451 of 473, `keeper.c` line 72: `if (RoomIsWall())`

```text
> stepWhile pc!=f784      frame 3  line 231  cycle 41
F5D9  jsr RoomIsWall
A=4C  X=5F  Y=00  SP=F5  PC=F784
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 4C 57 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00*DB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 231 after the vertical sync, at pixel 55.

The program runs through lines that you know. Type `stepWhile pc!=f807` to go on.

#### Step 452 of 473, `room.c` line 72: `return g_room_pf2[band] & g_column_bits[column];`

```text
> stepWhile pc!=f815      frame 3  line 233  cycle 2
F807  ldy M0002
F80A  lda g_room_pf2,y
F80D  ldy g_room_probe_y+1
F810  and g_column_bits,y
F813  ldx #$00
A=00  X=00  Y=13  SP=F5  PC=F815
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 4C 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 DB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `g_room_pf2[band] & g_column_bits[column]`. `g_room_pf2`: Walls in columns 12 to 19 of each band. `g_column_bits`: Playfield bit of each column in the left half.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

#### Step 453 of 473, `room.c` line 73: `}`

```text
> stepWhile pc!=f5dc      frame 3  line 233  cycle 8
F815  rts
A=00  X=00  Y=13  SP=F7  PC=F5DC
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 4C 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 DB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** The end of the function `RoomIsWall`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

#### Step 454 of 473, `keeper.c` line 72: `if (RoomIsWall())`

```text
> stepWhile pc!=f5e5      frame 3  line 233  cycle 13
F5DC  tax
F5DD  beq $f5e5
A=00  X=00  Y=13  SP=F7  PC=F5E5
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 4C 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 DB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Is `RoomIsWall()` true? Then the next part runs. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 233 after the vertical sync, in the dark part at the left.

#### Step 455 of 473, `keeper.c` line 74: `g_room_probe_x += KEEPER_WIDTH - 1;`

```text
> stepWhile pc!=f5ee      frame 3  line 233  cycle 25
F5E5  lda #$07
F5E7  clc
F5E8  adc g_room_probe_x
F5EB  sta g_room_probe_x
A=53  X=00  Y=13  SP=F7  PC=F5EE
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24*53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 DB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Adds `KEEPER_WIDTH - 1` to `g_room_probe_x`. `g_room_probe_x`: Pixel column that RoomIsWall looks at, 0 to 159. `KEEPER_WIDTH` is `8`: Keeper width in pixels.
- **RAM:** `g_room_probe_x` at `$CC` was 76 and is now **83**.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 7.

#### Step 456 of 473, `keeper.c` line 75: `return !RoomIsWall();`

```text
> stepWhile pc!=f784      frame 3  line 233  cycle 31
F5EE  jsr RoomIsWall
A=53  X=00  Y=13  SP=F5  PC=F784
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00*F0 F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 233 after the vertical sync, at pixel 25.

The program runs through lines that you know. Type `stepWhile pc!=f5f1` to go on.

#### Step 457 of 473, `keeper.c` line 75: `return !RoomIsWall();`

```text
> stepWhile pc!=f5f6      frame 3  line 235  cycle 29
F5F1  jsr bnega
FB24  tax
FB25  bne $fb2a
FB27  lda #$01
FB29  rts
F5F4  ldx #$00
A=01  X=00  Y=13  SP=F7  PC=F5F6
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00*F3 F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `!RoomIsWall()`. `RoomIsWall`: Checks for a wall at the probe position.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 19.

#### Step 458 of 473, `keeper.c` line 76: `}`

```text
> stepWhile pc!=f685      frame 3  line 235  cycle 46
F5F6  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=01  X=00  Y=13  SP=F9  PC=F685
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 F3 F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** The end of the function `IsRowFree`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 70.

#### Step 459 of 473, `keeper.c` line 111: `} else if (IsRowFree(g_keeper_y - 1)) {`

```text
> stepWhile pc!=f688      frame 3  line 235  cycle 50
F685  tax
F686  beq $f6b8
A=01  X=01  Y=13  SP=F9  PC=F688
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 58 00   00 00 03 24 53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 F3 F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsRowFree(g_keeper_y - 1)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 82.

#### Step 460 of 473, `keeper.c` line 112: `--g_keeper_y;`

```text
> stepWhile pc!=f68b      frame 3  line 235  cycle 56
F688  dec g_keeper_y
A=01  X=01  Y=13  SP=F9  PC=F68B
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C*57 00   00 00 03 24 53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 F3 F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Takes 1 away from `g_keeper_y`. `g_keeper_y`: Top row.
- **RAM:** `g_keeper_y` at `$C6` was 88 and is now **87**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 100.

#### Step 461 of 473, `keeper.c` line 114: `} else if (!(RIOT.swcha & JOY_DOWN)) {`

```text
> stepWhile pc!=f719      frame 3  line 235  cycle 62
F68B  rts
A=01  X=01  Y=13  SP=FB  PC=F719
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 0A 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 57 00   00 00 03 24 53 57 13 2E   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 57   00 00 00 00 00 00 F3 F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `!(RIOT.swcha & JOY_DOWN)` true? Then the next part runs. `RIOT.swcha` has the four directions of the joystick, 0 while pressed. `JOY_DOWN` is `0x20`: Joystick down bit, 0 while pressed.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 118.

---

**Go to the Pier, stand at the bottom edge, and walk down.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Down 0  down is held
> ram $ca #1  g_room = 1
> ram $cb #12  g_room_first = 12
> ram $c6 #88  g_keeper_y = 88
> stepWhile pc!=f693  here the steps begin
```

#### Step 462 of 473, `keeper.c` line 115: `if (g_keeper_y == BOTTOM_EDGE) {`

```text
> stepWhile pc!=f69a      frame 2  line 179  cycle 56
F693  lda g_keeper_y
F696  cmp #$58
F698  bne $f6a9
A=58  X=5F  Y=27  SP=F9  PC=F69A
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 58 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   95 F5 18 F7 42 F7 16 F0
```

- **What:** Is `g_keeper_y == BOTTOM_EDGE` true? Then the next part runs. `g_keeper_y`: Top row. `BOTTOM_EDGE` is `88`: Lowest row.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 100.

#### Step 463 of 473, `keeper.c` line 116: `RoomEnter(g_room_down[g_room]);`

```text
> stepWhile pc!=f752      frame 2  line 179  cycle 70
F69A  ldy g_room
F69D  lda g_room_down,y
F6A0  jsr RoomEnter
A=04  X=5F  Y=01  SP=F7  PC=F752
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 58 00   00 00 01 0C 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00  *A2*F6 18 F7 42 F7 16 F0
```

- **What:** Calls the function `RoomEnter`: Enters a room and sets its colors. It gets `g_room_down[g_room]`. After that, the program goes on here. `g_room_down`: Room below each room. `g_room`: Number of the current room, such as ROOM_ROCKS.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 179 after the vertical sync, at pixel 142.

The program runs through lines that you know. Type `stepWhile pc!=f6a3` to go on.

#### Step 464 of 473, `keeper.c` line 117: `g_keeper_y = TOP_EDGE;`

```text
> stepWhile pc!=f6a8      frame 2  line 181  cycle 30
F6A3  lda #$01
F6A5  sta g_keeper_y
A=01  X=5F  Y=04  SP=F9  PC=F6A8
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C*01 00   00 00 04 30 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 04   00 00 00 00 00 00 54 F7   A2 F6 18 F7 42 F7 16 F0
```

- **What:** Puts `TOP_EDGE` into `g_keeper_y`. `g_keeper_y`: Top row. `TOP_EDGE` is `1`: Highest row.
- **RAM:** `g_keeper_y` at `$C6` was 88 and is now **1**.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 22.

#### Step 465 of 473, `keeper.c` line 118: `} else if (IsRowFree(g_keeper_y + KEEPER_HEIGHT)) {`

```text
> stepWhile pc!=f719      frame 2  line 181  cycle 36
F6A8  rts
A=01  X=5F  Y=04  SP=FB  PC=F719
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 01 00   00 00 04 30 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 04   00 00 00 00 00 00 54 F7   A2 F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 40.

The program runs through lines that you know. Type `stepWhile pc!=f6a9` to go on.

#### Step 466 of 473, `keeper.c` line 118: `} else if (IsRowFree(g_keeper_y + KEEPER_HEIGHT)) {`

```text
> stepWhile pc!=f5c9      frame 3  line 230  cycle 71
F6A9  lda g_keeper_y
F6AC  clc
F6AD  adc #$08
F6AF  jsr IsRowFree
A=09  X=5F  Y=27  SP=F7  PC=F5C9
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 08 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 01 00   00 00 04 6C 00 00 00 00   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 54 F7  *B1*F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** The other bytes with a star are the stack and the notes of the compiler.
- **Picture:** The beam is in line 230 after the vertical sync, at pixel 145.

The program runs through lines that you know. Type `stepWhile pc!=f6b2` to go on.

#### Step 467 of 473, `keeper.c` line 118: `} else if (IsRowFree(g_keeper_y + KEEPER_HEIGHT)) {`

```text
> stepWhile pc!=f6b5      frame 3  line 235  cycle 59
F6B2  tax
F6B3  beq $f6b8
A=01  X=01  Y=13  SP=F9  PC=F6B5
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 08 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C 01 00   00 00 04 6C 53 09 13 6D   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 09   00 00 00 00 00 00 F3 F5   B1 F6 18 F7 42 F7 16 F0
```

- **What:** If not, one more question: is `IsRowFree(g_keeper_y + KEEPER_HEIGHT)` true? Then the next part runs. `IsRowFree`: Checks a row above or below the keeper. `g_keeper_y`: Top row. `KEEPER_HEIGHT` is `8`: Keeper height in rows, SPRITE_HEIGHT in kernel.s.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 109.

#### Step 468 of 473, `keeper.c` line 119: `++g_keeper_y;`

```text
> stepWhile pc!=f6b8      frame 3  line 235  cycle 65
F6B5  inc g_keeper_y
A=01  X=01  Y=13  SP=F9  PC=F6B8
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 48
$A0  40 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 08 4C 20   24 78 2C 48 24 50 00 00
$C0  00 04 00 00 00 4C*02 00   00 00 04 6C 53 09 13 6D   00 00 C8 C8 00 00 88 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 09   00 00 00 00 00 00 F3 F5   B1 F6 18 F7 42 F7 16 F0
```

- **What:** Adds 1 to `g_keeper_y`. `g_keeper_y`: Top row.
- **RAM:** `g_keeper_y` at `$C6` was 1 and is now **2**.
- **Picture:** The beam is in line 235 after the vertical sync, at pixel 127.

---

**Stand below a rock, and walk up.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Up 0  up is held
> ram $c5 #28  g_keeper_x = 28
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f5df  here the steps begin
```

#### Step 469 of 473, `keeper.c` line 73: `return 0;`

```text
> stepWhile pc!=f685      frame 2  line 182  cycle 31
F5DF  ldx #$00
F5E1  txa
F5E2  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=00  X=00  Y=07  SP=F9  PC=F685
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 1C 28 00   00 00 00 60 1C 27 07 64   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 27   00 00 00 00 00 00 DB F5   84 F6 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 182 after the vertical sync, at pixel 25.

---

**Put the keeper to the left of a rock, and walk to the right.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Right 0  right is held
> ram $c5 #16  g_keeper_x = 16
> ram $c6 #24  g_keeper_y = 24
> stepWhile pc!=f5af  here the steps begin
```

#### Step 470 of 473, `keeper.c` line 59: `return 0;`

```text
> stepWhile pc!=f658      frame 2  line 182  cycle 20
F5AF  ldx #$00
F5B1  txa
F5B2  jmp incsp1
FB5B  inc c_sp
FB5D  bne $fb61
FB61  rts
A=00  X=00  Y=06  SP=F7  PC=F658
$80  27 00*F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 10 18 00   00 00 00 60 18 18 06 63   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 18   00 00 00 00 AB F5 57 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `0`.
- **RAM:** `c_sp` at `$82` was 239 and is now **240**.
- **Picture:** The beam is in line 182 after the vertical sync, in the dark part at the left.

---

**Put the keeper onto the Pier, at its closed right side, and walk to the right.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Right 0  right is held
> ram $ca #1  g_room = 1
> ram $cb #12  g_room_first = 12
> ram $c5 #144  g_keeper_x = 144
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f7bc  here the steps begin
```

#### Step 471 of 473, `room.c` line 64: `return 1;`

```text
> stepWhile pc!=f5ac      frame 2  line 181  cycle 23
F7BC  ldx #$00
F7BE  lda #$01
F7C0  rts
A=01  X=00  Y=01  SP=F5  PC=F5AC
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 90 28 00   00 00 01 0C 98 28 26 05   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 98   00 00 00 00 AB F5 57 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, at pixel 1.

---

**Put the keeper into the Boathouse, at its closed left side, and walk to the left.** Start the program again, and type:

```text
> stepWhile pc!=f593  KeeperUpdate
> joy0Left 0  left is held
> ram $ca #2  g_room = 2
> ram $cb #24  g_room_first = 24
> ram $c5 #8  g_keeper_x = 8
> ram $c6 #40  g_keeper_y = 40
> stepWhile pc!=f7a6  here the steps begin
```

#### Step 472 of 473, `room.c` line 61: `return 1;`

```text
> stepWhile pc!=f5ac      frame 2  line 181  cycle 3
F7A6  ldx #$00
F7A8  lda #$01
F7AA  rts
A=01  X=00  Y=02  SP=F5  PC=F5AC
$80  27 00 EF 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 08 28 01   00 00 02 18 07 28 01 05   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 07   00 00 00 00 AB F5 25 F6   95 F5 18 F7 42 F7 16 F0
```

- **What:** Leaves the function and gives back `1`.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 181 after the vertical sync, in the dark part at the left.

---

**Hold the reset switch.** Start the program again, and type:

```text
> stepWhile pc!=f287  FrameBeginOverscan
> swchb 3e  the reset switch is held
> stepWhile pc!=f70b  here the steps begin
```

#### Step 473 of 473, `main.c` line 41: `StartGame();`

```text
> stepWhile pc!=f6ef      frame 2  line 178  cycle 63
F70B  jmp StartGame
A=00  X=5F  Y=27  SP=FB  PC=F6EF
$80  27 00 F0 00 00 00 00 00   00 00 BD 00 9C 00 00 00   00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 00
$A0  00 00 03 00 00 00 00 00   00 00 00 03 13 04 02 05   07 06 00 C8 00 06 4C 20   24 78 2C 48 24 50 00 01
$C0  00 04 00 00 00 4C 44 00   00 00 00 60 00 00 00 00   00 00 C8 C8 00 00 C8 00   00 00 00 0F 00 00 00 00
$E0  00 00 00 00 00 00 00 00   00 00 00 00 00 00 00 01   00 00 00 00 00 00 00 00   75 F5 81 F2 42 F7 16 F0
```

- **What:** Calls the function `StartGame`: Starts a new game. After that, the program goes on here.
- **RAM:** Nothing in the RAM changes.
- **Picture:** The beam is in line 178 after the vertical sync, at pixel 121.

---

[Back to Week 67](WEEK67.md) | [All weeks](../README.md#syllabus)

# Research: C on the Atari 2600

What makes this hard, and the rule we follow for each problem.

The course builds four games. This page is about the biggest one,
Lampkeeper. The other three follow the same rules.

Each fact is marked with where it comes from:

- **[Measured]** seen on this project's own ROM
- **[Source]** from a page listed at the end
- **[To test]** widely known, but not yet confirmed here

## The game

Lampkeeper is an original game. A storm has put out a lighthouse. The
keeper finds a crank to open the sluice gate, fights a giant eel with
a foghorn, unlocks the tower and carries the lens back to its lamp. It has its own
map, art, creatures and music, and reuses no code or data from other
games.

## The assembly version

The same game exists in 6507 assembly for DASM. The course
[Hacking Atari](https://github.com/mytechnotalent/Hacking-Atari) builds
it step by step.

- **[Measured]** It uses 2788 bytes of ROM and 53 of RAM. The C version
  uses 3618 and 93.
- **[Measured]** Both ROMs were run side by side with the same input
  for more than 23,000 frames, including a won game. Game state, colors,
  positions, sound and every picture line matched.
- **[Measured]** A few picture stores land 1 or 2 cycles earlier than in
  C. They set up something that is not on screen yet, so nothing looks
  different.

## Hard limits

| Resource | Limit | Used after milestone 8 |
| --- | --- | --- |
| ROM | 4096 bytes | 3618 |
| RAM | 128 bytes | 93, plus 16 for the stack |
| CPU per scanline | 76 cycles | |
| Scanlines per frame | 262 (NTSC) | 262 |

**RAM is the tightest.** cc65's runtime takes 26 bytes and its default
stack takes 16, so 86 are left for the game. The game uses 67 of those
so far. The deepest calls use 12 of the 16 stack bytes, and cc65's own
stack for C needs 2 more. [Measured]

If that runs short, a custom startup file and linker config could win
back some of the 26, because the game will not need all of cc65's
helper variables. [To test]

## The frame

| Part | Lines | Who runs |
| --- | --- | --- |
| Vertical sync | 3 | `FrameBegin` |
| Vertical blank | 37 | C game logic |
| Picture | 192 | Assembly kernel |
| Overscan | 30 | C game logic |

The 70 lines outside the picture give about 5,320 cycles. [Source 1]
The busiest frames we found leave about 320 cycles free in vertical
blank and 450 in overscan.
[Measured]

## Problems and rules

### Rolling

The picture rolls when a frame is not exactly 262 lines. Game logic
takes a different time each frame, so counting lines by hand fails.

**Rules**

- Start the RIOT timer, run the logic, then wait for the timer.
- The timer must run out well inside a line, never near its end.
- `check_frame.py` runs in every build, with each input held.

We already hit this. An overscan timer of 35 looks right on paper
(30 * 76 / 64 = 35.6), but the wait loop slipped past the end of the
line and every frame had 263 lines. 34 is correct. [Measured]

We also turned vertical sync on 14 cycles late, which made it 2.78
lines long. Stella showed a `VSYNC!` warning. [Measured]

### Tearing

A register changed while the beam is drawing shows the old value on the
left and the new one on the right.

**Rules**

- Horizontal blank lasts 68 color clocks, about 22 CPU cycles.
  [Source 1] Change colors and sprites inside it.
- Load values before `WSYNC`, then store them right after it.
- Never write picture registers from C while the picture is drawn.

Our first kernel wrote the first line's color too late. Now all 192
writes land on cycle 3. [Measured]

Turning the screen on and off from C left thin colored lines above and
below the room. The kernel now does both during horizontal blank.
[Measured]

### Playfield timing

The playfield is 20 bits, for the left half of the screen. The right
half repeats or mirrors it. [Source 1] Drawing a different right half
means rewriting the registers in the middle of each line:

| Register | Left half: write before | Right half: write during |
| --- | --- | --- |
| PF0 | cycle 22 | cycles 28 to 49 |
| PF1 | cycle 28 | cycles 39 to 54 |
| PF2 | cycle 38 | cycles 50 to 65 |

These come from color clocks in [Source 2], divided by 3. The right
half column is for a repeated playfield, not a mirrored one. [To test]

**Rule:** use mirrored rooms. That needs three writes per line, not
six, and half the ROM. Break the symmetry with sprites.

A mirrored room opens on both sides or on neither. Joining rooms
sideways would then force them into loops, which feel wrong to walk
through. So when only one side has an exit, the hardware's ball,
eight pixels wide and as tall as the screen, walls off the other one.
It takes no drawing time. `pack_rooms.py` picks the side, and checks
that the rooms fit together as a flat map. [Measured]

Walls are in ROM, so they cannot change. A room that changes gets a
second drawing, marked `shut` in `rooms.txt`, and the game picks which
one to use. That costs 36 bytes of ROM and no drawing time. [Measured]

Bit order also differs. PF0 uses only bits 4 to 7, with bit 4 leftmost.
PF1 has bit 7 leftmost. PF2 has bit 0 leftmost. [Measured]

### Sprite position

There is no X register. A sprite appears where the beam is when
`RESP0` or `RESP1` is written, so a loop places it in steps of 15 color
clocks and `HMP0` or `HMP1` adjusts it by +7 to -8. [Source 1]

**Rules**

- Position sprites during vertical blank, one scanline for each.
- Write `HMOVE` right after `WSYNC`. [Source 1]
- Leave the `HMxx` registers alone for 24 cycles after it. [Source 1]
- The loop in `PlaceSprite` is exact at both side walls.
  [Measured]
- Do not use `HMOVE` during the picture. It can leave short black bars
  at the left edge. [To test]

### Two-line kernel

Two sprites and a playfield are a lot of work for 76 cycles. Spreading
it over two lines gives 152 cycles, at half the vertical detail.
`VDELP0` and `VDELP1` delay a sprite by one line, so it can still move
one line at a time. [Source 1, 3]

**Rule:** use a two-line kernel, 96 rows of two lines.

`VDELP1` also hides the item's next picture row until the keeper's row
is written, so both change together without using RAM. The busiest
line takes 69 of its 76 cycles. [Measured]

The two shots are missiles. The first line of a row works them out and
the second one shows them, so both lines are now nearly full.

The last band of the room is its floor. Walls do not change inside a
band, which frees the time to show the carried item there. Its column
comes from the moment RESP1 is written, with no fine move, because a
fine move in the picture leaves a black notch at the left edge.

### Page crossing

The CPU works in 256-byte pages. A branch or table read that crosses
one takes an extra cycle, which makes a kernel's timing change when
unrelated code moves. [Source 4]

**Rule:** align kernel code and its tables, and let the assembler stop
the build if a kernel loop crosses a page.

### Flicker

There are only two sprites. A room with more moving things must share
them between frames, which flickers.

Items in the same room take turns. The eel gets every second frame, so
it shows 30 times a second and the items share the rest.

**Rule:** at most two things per room besides the walls. One is the
keeper, the other is an item, the gate or the eel. The ball and
missiles can draw small extras.

## Writing C for cc65

- Use `unsigned char` for everything that fits. [Source 5]
- Use globals. The build also makes local variables static (`-Cl`),
  so they cost RAM all the time. Keep them few.
- Pass at most one parameter. One travels in a register, but more go
  through a slow stack in RAM. [Source 3]
- No recursion and shallow calls. The stack is 16 bytes, and
  `check_frame.py` prints how much is used.
- Use separate arrays, not arrays of structs, so an 8-bit index is
  enough. [Source 4]
- Write `++x`, not `x++`. [Source 5]
- Put constants together: `x + (A + B)`. [Source 5]
- Declare variables outside nested blocks. [Source 5]
- Avoid `int`, multiplication and division. Use tables.
- Mark tables `const`, or they are copied into RAM.
- cc65 supports C89 with some of C99, so there is no
  `for (int i = 0; ...)`.

### Joystick and button

Pressed reads as 0. Up, down, left and right for the left joystick are
bits 4, 5, 6 and 7 of `SWCHA`. Its button is bit 7 of `INPT4`.
[Source 1]

### Collisions

The hardware records overlaps between the sprites, ball, missiles and
playfield. Read them after the picture, then clear them with `CXCLR`.
[Source 1] They only report a hit after it was drawn, so using them
for walls would make the keeper shake.

**Rule:** check walls in C with `RoomIsWall` before moving. Items are
also checked in C, by distance, because an item that is taking its
turn off the screen cannot be hit.

`RoomIsWall` is checked at the keeper's corners, so walls must be at
least two columns wide.

## Code style

The rules are those of the tutorial and FPS_complete projects:

- `.clang-format` is an exact copy of the tutorial's, 64 columns
- MIT header on every file
- `/** ... */` on every global, macro and struct field
- `@brief`, `@param` and `@return` on every function. Public functions
  are documented in the header.
- `ModuleVerb` names for functions and `g_` for globals
- Small functions, one job per file

Assembly has no formatter, so `kernel.s` follows the same rules by hand
and uses the same `@brief` tags. The build fails if C is unformatted.

## Milestones

1. **Done:** tools, steady 262-line frame, C and assembly linked
2. **Done:** one mirrored room from ROM tables
3. **Done:** the keeper, smooth movement and wall collisions
4. **Done:** room map, 8 rooms joined at their edges
5. **Done:** items, pick up, carry and drop
6. **Done:** sluice gate and crank
7. **Done:** the eel, the crab, the foghorn and the key
8. **Done:** winning, losing, reset and sound
9. Fit to 4K, then test on random RAM and every input

Rooms are the first thing to cut if ROM runs out.

## Not confirmed yet

- Anything marked [To test], which we check as each milestone needs it
- Real hardware. Everything so far ran in Stella and a simulator.

## Sources

1. Stella Programmer's Guide:
   https://mail.atariage.com/2600/programming/2600_101/docs/stella.html
2. Asymmetrical playfields, Andrew Davie:
   https://www.randomterrain.com/atari-2600-memories-tutorial-andrew-davie-17.html
3. VCSLib, C programming for the Atari 2600:
   https://8bitworkshop.com/docs/posts/2023/vcslib-c-programming-for-atari-2600.html
4. Problems with C on 8-bit systems:
   https://8bitworkshop.com/docs/posts/2023/problems-with-c-and-8bits.html
5. cc65 coding hints: `tools\cc65\html\coding.html`
6. cc65 Atari 2600 target: https://cc65.github.io/doc/atari2600.html

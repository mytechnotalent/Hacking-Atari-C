---
key: frame
title: The heartbeat of the TV
week: The Heartbeat of the TV: One Frame with 262 Lines
line: Sixty pictures in every second
covers: how an old TV draws, scanlines and frames, vertical sync, vertical blank and overscan, the timer that keeps the picture steady, and a main loop
goals:
- say what a scanline and a frame are
- name the four parts of a frame
- explain why every frame needs 262 lines
- read the main loop that every game in this course has
---
@shot ch15.png | A steady blue picture, and now all of it is made by you. | 70

In {ch:hello} you painted the screen blue. But that program never told the TV where a picture begins. This week you do it right. Then all games of this course can stand on it.

## A beam of light

An old TV draws with one beam of light. It runs from left to right, jumps back, and draws the next line below. One such line is a [[scanline]]. When all lines are drawn, the beam goes back to the top. One whole picture is a [[frame]].

The TV wants **262 lines** for each frame, 60 times in each second. On most machines a chip takes care of that. On the Atari **your program** must do it. If a frame has 263 lines, the picture rolls or jumps.

## Four parts

@shot frame.svg | One frame. Only the middle part is a picture. | 80

| Part | About | What happens |
| **Vertical sync** | 3 lines | The TV hears: a new frame |
| **Vertical blank** | 37 lines | The beam goes back to the top. The screen is dark |
| **Picture** | 192 lines | The beam draws |
| **Overscan** | 30 lines | Lines below the edge of the screen |

While the beam draws, the 6507 is busy with the picture. So all thinking happens in the two dark parts.

Three places in the TIA help you:

| Name | What happens when you write to it |
| `TIA.wsync` | The 6507 sleeps until the beam starts the next line. The value does not matter |
| `TIA.vsync` | 2 tells the TV: here a new frame begins. 0 ends the signal |
| `TIA.vblank` | 2 makes the screen dark, and 0 makes it bright |

## The egg timer

A game does not always think for the same time. But the picture must start at exactly the right line. How?

Do what you do with an egg. You set a kitchen timer, do something else, and then you wait until it rings.

@list 0x000f_frame/frame.c | static void WaitTimer(void) { | }

Between the brackets of the loop there is **nothing**. The program only asks again and again: is the time up? When the timer goes below 0, bit 7 of `RIOT.timint` becomes 1.

`RIOT.tim64t` counts one down every 64 cycles. One line has 76 cycles. So 228 ticks are 228 times 64 divided by 76, and that is exactly 192 lines.

::: note Remember
It does not matter how long your game thinks, as long as it is ready before the timer. Then every frame has 262 lines.
:::

## The program

The file `frame.c` is a module with six small functions. All programs from here on use it, and you will never have to change it. `main.c` calls them in their order. This is the heartbeat of every game.

@all

## Run it

```term
> .\book\build_chapter.ps1 15 -Run
```

Before the window opens, you read this:

```plain
Frame check: 1680 frames of 262 lines
```

A test program has played your cartridge with all directions of the joystick, and it counted the lines of 1,680 frames. It does this every time you build.

Look at the upper left corner of the picture. The very first line begins a bit too late. The program needs some cycles to switch the light on, and the beam does not wait. You will feel this race again and again.

## Look inside

Start it with `-Step`, and run on with the command `frame`. At the top of the debugger there is _Frame_, and next to it _Scn Ln_, the number of the line. With each `frame` the variable `g_time` grows by 1. After 256 frames, about four seconds, it begins at 0 again. Nearly all movement in our games is made with this little clock.

## Break it on purpose

In `frame.c`, write 45 in place of 36 for `OVERSCAN_TICKS`.

### What happened

The frame check stops the build. The frame is about eight lines too long, because the last part takes more time. Stella would still show you a picture, because it is patient. A TV from 1977 is not.

A frame is like a day. It has 24 hours, and if you play longer, you sleep less. If you want more time for one part, take it from another one.

## Hack it

Change the blue to a dark red:

@hack main.c: TIA.colubk = MY_COLOR; | A9 94 | A9 42

## What you learned

- The TV draws 262 lines for each frame, 60 times in a second.
- Vertical sync, vertical blank, picture and overscan are the four parts.
- The game thinks while the screen is dark.
- The timer makes every frame equally long.
- The main loop goes around once for each frame.

## Your turn

### Where does it belong?

Vertical blank, picture or overscan: where would you put reading the joystick, changing the color in the middle of the screen, and adding points?

### Work it out

How many ticks of the 64-cycle timer are 20 lines?

### A slow glow

Let the color of the whole screen change slowly with the time.

## Review

1. How many lines has a frame, and who makes them?
2. What does `TIA.wsync = 0;` do?
3. Why do we use a timer, and do not count lines?
4. How often does the main loop go around in a second?

## Answers

**1.** The joystick and the points go into the dark parts. Our games do it in the overscan. The color must be changed while the picture is drawn.

**2.** 20 times 76 is 1,520. Divided by 64 it is 23.75. Take 23, because too late is worse than too early.

**3.** The color is `g_time` in place of a fixed number. `>> 1` makes the change half as fast:

@solution 0x000f_frame/glow

**Review**

1. 262. On the Atari your program makes them.
2. The program sleeps until the beam starts the next line.
3. The game does not always need the same time for thinking.
4. 60 times.

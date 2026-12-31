// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("frame", "Sixty pictures in every second", (
  [say what a scanline and a frame are],
  [name the four parts of a frame],
  [explain why every frame needs 262 lines],
  [read the main loop that every game in this course has],
))

#shot("ch15.png", width: 70%)[A steady blue picture, and now all of it is made by you.]

In #ch("hello") you painted the screen blue. But that program never told the TV where a picture begins. This week you do it right. Then all games of this course can stand on it.

== A beam of light

An old TV draws with one beam of light. It runs from left to right, jumps back, and draws the next line below. One such line is a #word[scanline];. When all lines are drawn, the beam goes back to the top. One whole picture is a #word[frame];.

The TV wants #strong[262 lines] for each frame, 60 times in each second. On most machines a chip takes care of that. On the Atari #strong[your program] must do it. If a frame has 263 lines, the picture rolls or jumps.

== Four parts

#shot("frame.svg", width: 80%)[One frame. Only the middle part is a picture.]

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Part]], [#strong[About]], [#strong[What happens]], [#strong[Vertical sync]], [3 lines], [The TV hears: a new frame], [#strong[Vertical blank]], [37 lines], [The beam goes back to the top. The screen is dark], [#strong[Picture]], [192 lines], [The beam draws], [#strong[Overscan]], [30 lines], [Lines below the edge of the screen])

While the beam draws, the 6507 is busy with the picture. So all thinking happens in the two dark parts.

#keep[Three places in the TIA help you:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Name]], [#strong[What happens when you write to it]], [#raw("TIA.wsync")], [The 6507 sleeps until the beam starts the next line. The value does not matter], [#raw("TIA.vsync")], [2 tells the TV: here a new frame begins. 0 ends the signal], [#raw("TIA.vblank")], [2 makes the screen dark, and 0 makes it bright])

== The egg timer

A game does not always think for the same time. But the picture must start at exactly the right line. How?

Do what you do with an egg. You set a kitchen timer, do something else, and then you wait until it rings.

#listing("0x000f_frame/frame.c", from: 32, to: 35)

Between the brackets of the loop there is #strong[nothing];. The program only asks again and again: is the time up? When the timer goes below 0, bit 7 of #raw("RIOT.timint") becomes 1.

#raw("RIOT.tim64t") counts one down every 64 cycles. One line has 76 cycles. So 228 ticks are 228 times 64 divided by 76, and that is exactly 192 lines.

#box-of("Remember", blue)[
It does not matter how long your game thinks, as long as it is ready before the timer. Then every frame has 262 lines.
]

== The program

The file #raw("frame.c") is a module with six small functions. All programs from here on use it, and you will never have to change it. #raw("main.c") calls them in their order. This is the heartbeat of every game.

#whole-code("0x000f_frame")

== Run it

#terminal("> .\\book\\build_chapter.ps1 15 -Run")

#keep[Before the window opens, you read this:]

#plain-text(("Frame check: 1680 frames of 262 lines",))

A test program has played your cartridge with all directions of the joystick, and it counted the lines of 1,680 frames. It does this every time you build.

Look at the upper left corner of the picture. The very first line begins a bit too late. The program needs some cycles to switch the light on, and the beam does not wait. You will feel this race again and again.

#shot("ch15.png", width: 80%)[A steady blue picture, and now all of it is made by you.]

== Look inside

Start it with #raw("-Step"), and run on with the command #raw("frame");. At the top of the debugger there is #emph[Frame], and next to it #emph[Scn Ln], the number of the line. With each #raw("frame") the variable #raw("g_time") grows by 1. After 256 frames, about four seconds, it begins at 0 again. Nearly all movement in our games is made with this little clock.

== Break it on purpose

In #raw("frame.c"), write 45 in place of 36 for #raw("OVERSCAN_TICKS");.

=== What happened

The frame check stops the build. The frame is about eight lines too long, because the last part takes more time. Stella would still show you a picture, because it is patient. A TV from 1977 is not.

A frame is like a day. It has 24 hours, and if you play longer, you sleep less. If you want more time for one part, take it from another one.

== Hack it

Change the blue to a dark red:

#hack(61545, ("$F069  A9 94     lda #$94",), ("$F069  A9 42     lda #$42",), "> .\\book\\build_chapter.ps1 15 -At 0x069 -Old \"A9 94\" -New \"A9 42\" -Run")

#every-step("0x000f_frame")

== What you learned

- The TV draws 262 lines for each frame, 60 times in a second.
- Vertical sync, vertical blank, picture and overscan are the four parts.
- The game thinks while the screen is dark.
- The timer makes every frame equally long.
- The main loop goes around once for each frame.

#your-turn

#task[Where does it belong?][
Vertical blank, picture or overscan: where would you put reading the joystick, changing the color in the middle of the screen, and adding points?
]

#task[Work it out][
How many ticks of the 64-cycle timer are 20 lines?
]

#task[A slow glow][
Let the color of the whole screen change slowly with the time.
]

== Review

+ How many lines has a frame, and who makes them?
+ What does #raw("TIA.wsync = 0;") do?
+ Why do we use a timer, and do not count lines?
+ How often does the main loop go around in a second?

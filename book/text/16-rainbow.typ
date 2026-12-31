// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("rainbow", "A trick that nobody had planned", (
  [give every line of the screen a color of its own],
  [let a picture move with the time],
  [say how many cycles one line of C may take],
))

#shots("ch16", [The rainbow after one second.], [One second later, every color has moved up by one line in each frame.], [It never stops, and it never looks the same.])

The TIA knows only #strong[one] color for the background. But look at the picture! This week you learn the most famous trick of the Atari.

== Change it on the way

The TIA has no memory for a picture. It only knows the line that the beam draws right now. If you change the color between two lines, the lines above keep the old color, because they are already on the glass.

So you wait for a line, change the color, wait for the next line, and change it again. The people who built the Atari did not plan 100 colors on one screen. The programmers found it.

== The program

#whole-code("0x0010_rainbow")

#raw("frame.c") and #raw("frame.h") are the same as last week.

== How it works

#raw("DrawRainbow") runs its loop 180 times. In each round it sleeps until a new line begins. Then it puts a new color into the TIA. After the last line it switches back to black.

The color is #raw("g_line + g_time");. #raw("g_line") gives each line another number. And because #raw("g_time") grows by 1 in each frame, all colors walk upwards. You have made your first #strong[moving] picture, with one plus sign.

A line has 76 cycles. One round of our loop takes 35, so there is room. If a round took more than 76 cycles, every color would cover two lines, and the picture would be too long.

== Run it

#terminal("> .\\book\\build_chapter.ps1 16 -Run")

#large-shots("ch16", [The rainbow after one second.], [One second later, every color has moved up by one line in each frame.], [It never stops, and it never looks the same.])

== Look inside

Start it with #raw("-Step"), and type #raw("scanLine #100");. This runs on for 100 lines. Now type #raw("scanLine #1") a few times. In the small picture at the top left, you see how the rainbow grows line by line.

== Break it on purpose

Take away the first #raw("TIA.wsync = 0;"), the one inside of the loop.

=== What happened

Now the loop does not wait for the beam. It runs as fast as it can, and several colors land in the #strong[same] line. You see a pattern of short pieces, and the rainbow is squeezed into the upper part. The frame still has 262 lines, because the timer takes care of it.

== Hack it

The loop ends when #raw("g_line") is 180, which is #raw("B4");. Let it end after 60 lines:

#hack(61547, ("$F06B  C9 B4     cmp #$b4",), ("$F06B  C9 3C     cmp #$3c",), "> .\\book\\build_chapter.ps1 16 -At 0x06B -Old \"C9 B4\" -New \"C9 3C\" -Run")

#every-step("0x0010_rainbow")

== What you learned

- The TIA knows only the line that is drawn right now.
- Change a color between two lines, and you see both colors.
- A number that grows in each frame makes a picture move.
- All work for one line must fit into 76 cycles.

#your-turn

#task[The other way][
Let the colors walk #strong[down];. You only have to change one sign.
]

#task[Broad bars][
Make bars that do not move, with 16 lines each. Tip: the mask #raw("0xF0") makes 16 numbers in a row equal.
]

#task[In your head][
The colors walk one line in each frame. How long does it take until the same picture comes again? The TIA does not look at bit 0 of a color.
]

== Review

+ How can one screen have more than one color for the background?
+ What happens if one round of the loop takes 80 cycles?
+ Which variable makes the rainbow move?

// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("ground", "Eight lanes, one loop, and a clock that never waits", (
  [explain what a kernel is],
  [divide a screen into lanes],
  [count the cycles of one scanline],
  [say what happens in which part of a frame],
))

#shots("ch29", [The title. Press the button.], [Your catcher stands on the ground and looks at the sky.])

This week the stage is built: a night sky, the ground, and the catcher on it.

== The kernel

The code that draws the picture, line by line, has a name: the #word[kernel];. While the beam crosses the screen, the kernel must hand the TIA new numbers, always in time. One line has 76 cycles. Whoever is late gets a broken picture.

C is too slow for this kernel. So it is written in assembly, in the file #raw("kernel.s");. The rest of the game is C. This is how it is done to this day: a few lines that must be very fast, and all the rest in a comfortable language.

Do not worry. You will not have to write assembly by yourself. But you can read it, because each line only does one small thing.

== Eight lanes

#keep[The screen is cut into eight lanes. They all have the same height, 22 scanlines. Lane 0 is at the top, and lane 7 is the ground.]

#plain-text(("the score        16 lines and a small gap", "lane 0           22 lines   sky", "lane 1           22 lines   sky", "...", "lane 6           22 lines   sky", "lane 7           22 lines   ground",))

#keep[So the kernel needs a program for only one lane, and it runs eight times. In each lane it does this:]

+ Is the catcher in this lane? Then take its picture. If not, take the empty picture.
+ Is it the ground? Then take green. If not, take the color of the sky.
+ Draw eight rows, two scanlines each.
+ Make everything black.

The empty picture is a little trick. The kernel #strong[always] draws a catcher in each lane. Mostly it has no pixels. So each lane takes the same time.

== The program

#whole-code("0x001d_ground")

== How it works

#strong[Counting cycles.] Numbers like #raw("; 14, must be before 24") are the most important comments in this file. They say: at this place, 14 cycles of the line have passed. The visible part begins after about 23 cycles. The picture of the catcher must be there before it.

#keep[#strong[One frame of the game.] Look at #raw("RunFrame");. This function is the heart of the game, and it hardly changes any more:]

#table(columns: (1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Part of the frame]], [#strong[What happens]], [The dark lines at the top], [#raw("Prepare"): sound, and the text for the score], [The picture], [#raw("KernelDraw"): nothing else has time], [The dark lines at the bottom], [#raw("UpdateGame"): the rules of the game])

#strong[Pictures with poses.] In #raw("g_art") the catcher has two pictures, one behind the other: the feet together, and the feet apart. The first has the number 8, the next one 16. Next to them you already see the star and the rock. They come next week.

== Run it

#terminal("> .\\book\\build_chapter.ps1 29 -Run")

Press the space bar, and you stand in your game. Not much is going on? Right. But the score is there, your three lives are there, and F2 starts again.

#large-shots("ch29", [The title. Press the button.], [Your catcher stands on the ground and looks at the sky.])

== Break it on purpose

In #raw("kernel.s"), write 9 in place of 8 in the line of #raw("LANE_COUNT");.

=== What happened

#plain-text(("FAILED holding button, 119 of 120 frames are wrong, such as 284.00 lines.",))

The kernel draws one lane more, so the picture has 22 lines too many: 262 + 22 = 284. An old television would roll. On the Atari the height of the picture is not a setting. It is simply how long your program takes.

== Hack it

The catcher starts in lane 7. Move it into the top lane:

#hack(61818, ("$F17A  A9 07     lda #$07",), ("$F17A  A9 00     lda #$00",), "> .\\book\\build_chapter.ps1 29 -At 0x17A -Old \"A9 07\" -New \"A9 00\" -Run")

Now it floats high up in the sky.

#every-step("0x001d_ground")

== What you learned

- A kernel draws the picture while the beam is moving.
- A lane is drawn by one piece of code that runs eight times.
- An empty picture is better than an #raw("if"), because the time stays the same.
- The rules of the game run in the dark parts of the frame.

#your-turn

#task[Count the lines][
How many scanlines do all eight lanes have together? How many are left for the rest, if the picture has 192?
]

#task[A hat][
Give the catcher a hat. Its picture begins at the bottom, so the hat is at the end of each row of numbers. Remember: there are two poses.
]

#task[Which lane?][
How would you write in C that the catcher stands in the lane in the middle of the sky?
]

== Review

+ What is a kernel?
+ How many cycles does one scanline have?
+ Why does each lane draw a catcher, even if nobody is there?
+ In which part of the frame do the rules of the game run?

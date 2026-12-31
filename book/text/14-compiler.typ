// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("compiler", "Measure your code with a stopwatch", (
  [say how many cycles fit into one line of the TV],
  [measure a piece of C with the timer],
  [choose the fast way to write something],
  [doubt a measurement],
))

In the next part you will draw. Then every moment counts, because the TV does not wait. This week you learn what a line of C costs.

== The clock ticks

The chip has a clock that ticks 1,193,182 times in a second. One tick is a #word[cycle];. Every step of the chip takes between 2 and 7 of them.

While the TV draws one line, the clock ticks #strong[76 times];. That is all you have for one line. A whole picture has 262 lines, so it is 19,912 cycles.

== The stopwatch

The RIOT has a #word[timer];. You put a number into it, and it counts down to 0 on its own, while your program works. With #raw("RIOT.tim8t") it counts one down in every 8 cycles.

#listing("0x000e_compiler/main.c", from: 23, to: 27)

Start at 255, do the work, and read in #raw("RIOT.intim") what is left. 255 minus the rest is the time that is over.

== Two ways to 81

#keep[Both functions work out 9 times 9.]

- #raw("SlowWay") uses the sign for times. The 6507 #strong[cannot multiply], so the compiler calls a little program from its library. It goes through all eight bits.
- #raw("FastWay") uses a shift. #raw("g_number << 3") is 8 times 9, and one more 9 makes 81. This works only for 9. But if you know that you want 9 times, it is all you need.

== The program

#whole-code("0x000e_compiler")

== Run it

#see(14, "pc!=f05f", (
  (154, "g_number", 9),
  (155, "g_slow", 81),
  (156, "g_fast", 81),
  (157, "g_slow_time", 36),
  (158, "g_fast_time", 4),
))

Both results are 81. But look at the times: 36 and 4. So the slow way takes about 36 times 8 cycles. That is 288, nearly #strong[four lines] of the TV! The fast way takes about 32, and the stopwatch itself is a part of that.

Look at the steps near the end of this chapter. The fast way has seven of them. The slow way fills more than a page.

#shot("end/0x000e_compiler.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== The price list

#keep[We have measured these lines on their own, without the stopwatch:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[C]], [#strong[Cycles]], [#raw("++x;")], [6], [#raw("x /= 8;")], [14, because it becomes a shift], [#raw("x *= 10;")], [22, because it becomes shifts and one plus], [#raw("x *= 7;")], [70], [#raw("x *= x;")], [284], [#raw("x /= 10;")], [578])

Dividing by 10 takes more than #strong[seven whole lines] of the TV. None of the games in this course does it.

#box-of("How to write fast C for the Atari", blue)[
+ Use #raw("unsigned char");.
+ Use global #raw("static") variables, and at most one parameter.
+ Multiply and divide by 2, 4, 8 and 16.
+ If you need the result of something slow, put all results into a table.
]

Number 4 is a secret of all old games. Jumps, curves, the ways of enemies: somebody has worked them out before, and the game only looks them up.

== Break it on purpose

Write #raw("RIOT.tim1t") in place of #raw("RIOT.tim8t"), in both functions. This timer counts #strong[every] cycle, so it should be more exact.

=== What happened

Now the fast way shows 28, and the slow way shows 27! Is the slow way faster? No. 284 cycles do not fit into a byte. The timer ran down to 0, wrapped around, and went on counting. The number looks fine, and it is nonsense.

This is a lesson about measuring, not about C. Ask yourself for each result: #strong[can this be true?]

== Hack it

The fast way shifts three times, and each shift is the byte #raw("0A");. Replace the last one by #raw("EA");. This is the step #raw("nop"), #emph[no operation];. It does nothing, and it takes just as long:

#hack(61504, ("$F040  0A        asl a", "$F041  0A        asl a", "$F042  0A        asl a",), ("$F040  0A        asl a", "$F041  0A        asl a", "$F042  EA        nop",), "> .\\book\\build_chapter.ps1 14 -At 0x040 -Old \"0A 0A 0A\" -New \"0A 0A EA\" -Run")

Now it is 4 times 9, plus 9, so 45. The debugger shows #raw("2D");. #raw("EA") is the best friend of all hackers. It switches a step off, and everything behind it stays at its place.

#every-step("0x000e_compiler")

== What you learned

- One line of the TV is 76 cycles.
- The timer of the RIOT counts while your program works.
- Shifts are fast. Real multiplying and dividing is very slow.
- A table is faster than working something out.
- A measurement can be wrong. Think about it.

#your-turn

#task[How many fit?][
How many times does #raw("++x;") fit into one line of the TV? And how many times does #raw("x /= 10;") fit into 4,500 cycles, the time that a game has for thinking in each picture?
]

#task[Which is faster?][
Which one would you take, and why? #raw("x * 16") or #raw("x * 15"); an #raw("unsigned int") or an #raw("unsigned char") for the lives; #raw("x / 8") or #raw("x / 10");.
]

#task[Times ten][
Change both ways so that they work out 9 times 10. The fast way needs two shifts. Compare the times. You will be surprised.
]

== Review

+ How many cycles does a line of the TV have?
+ What does #raw("RIOT.tim8t") count?
+ Why do old games have so many tables?
+ What does #raw("EA") do?

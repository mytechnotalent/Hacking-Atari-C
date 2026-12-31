// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("math", "What happens when 250 gets 10 more", (
  [change a variable with #raw("+") and #raw("-")],
  [use the short forms #raw("+="), #raw("-="), #raw("++") and #raw("--")],
  [say what happens at 255 and at 0],
  [see how the chip adds],
))

Points go up, lives go down. A game counts all the time. This week your boxes learn to count.

== A box on both sides

#plain-text(("g_score = g_score + 10;",))

In math this would be nonsense. In C it is an order: read the box, add 10, and put the result back into the same box. The old number is gone, and the new one is 10 bigger.

#keep[This happens so often that C has short forms for it:]

#table(columns: (auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Short]], [#strong[Long]], [#raw("a += 5;")], [#raw("a = a + 5;")], [#raw("a -= 5;")], [#raw("a = a - 5;")], [#raw("++a;")], [#raw("a = a + 1;")], [#raw("--a;")], [#raw("a = a - 1;")])

== The program

#whole-code("0x0005_math")

== Run it

#see(5, "pc!=f04f", (
  (154, "g_score", 28),
  (155, "g_lives", 2),
  (156, "g_over", 4),
  (157, "g_under", 254),
))

Go through the lines with a pencil. 8, then 18, then 28 points. 3 lives, then 2. But the last two boxes are strange.

#shot("end/0x0005_math.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== Over the edge

250 + 10 is 260. But a byte ends at 255. So the number starts again at 0, and 4 is left: 260 - 256 = 4. Nobody warns you.

It works in the other direction, too. 3 - 5 goes below 0 and comes back from the top: 254. Now think of a game. The player has 3 coins and pays 5. Suddenly the player is rich! Real games had this bug.

#box-of("Remember", blue)[
Before you subtract, ask if there is enough. Before you add, ask if there is room.
]

Next week you learn a box that is big enough for 260. And in #ch("questions") you learn to ask.

== What the chip does

#keep[Look at the black boxes near the end of this chapter. Here is what the compiler made of three lines:]

#table(columns: (auto, 1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[C]], [#strong[Steps of the chip]], [], [#raw("g_score = 5 + 3;")], [#raw("lda #$08") and #raw("sta g_score")], [The compiler has done the math already], [#raw("g_score += 10;")], [#raw("lda #$0a"), #raw("clc"), #raw("adc g_score"), #raw("sta g_score")], [Load the 10, forget the old carry, add the points, store], [#raw("--g_lives;")], [#raw("dec g_lives")], [One step is enough])

There is no #raw("5 + 3") in the cartridge. If a sum has only fixed numbers, it costs nothing. So write what is easy to understand: #raw("60 * 5") is better than #raw("300"), if you mean five seconds.

The #word[carry] is a note that the chip makes for itself: #emph[the last sum was too big, one is left over];. #raw("clc") clears this note before a new sum. You do the same when you add on paper.

== Break it on purpose

#keep[Forget the #raw("=") in the short form, and write #raw("g_score + 10;"):]

#plain-text(("main.c:22: Error: Statement has no effect",))

=== What happened

The line works out a sum and throws it away. For C this is allowed. But our script turns every warning into an error, because nearly always a real mistake is behind it.

== Hack it

Ten points for each star are not much. Find the line #raw("g_score += 10;") in the cartridge. It begins with #raw("A9"), and the #raw("0A") behind it is the 10:

#hack(61477, ("$F025  A9 0A     lda #$0a",), ("$F025  A9 64     lda #$64",), "> .\\book\\build_chapter.ps1 5 -At 0x025 -Old \"A9 0A\" -New \"A9 64\" -Run")

#raw("64") is 100. Now the box shows 118, which is #raw("76");.

#every-step("0x0005_math")

== What you learned

- #raw("+="), #raw("-="), #raw("++") and #raw("--") change the number in a box.
- A byte wraps around at both ends, without a message.
- The compiler works out sums of fixed numbers by itself.
- #raw("adc") adds, #raw("dec") takes 1 away.

#your-turn

#task[At the edge][
All variables are bytes. What is the result? #raw("200 + 100"), #raw("0 - 1"), #raw("128 + 128"), #raw("10 - 20")
]

#task[Shop][
A player has 100 coins, finds 25, buys a sword for 60 and loses 1. Write the program with #raw("g_score");. What is left?
]

#task[The way around][
You want to go from 250 to 5 with one #raw("+=");. Which number do you add?
]

== Review

+ What is the long form of #raw("++a;")?
+ What is 255 + 1 in a byte?
+ Why does #raw("60 * 5") cost no time?
+ What is the carry?

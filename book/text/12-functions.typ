// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("functions", "Give a piece of work a name", (
  [write a function and call it],
  [give it a number, and get one back],
  [say what #raw("void") means],
  [explain how the chip finds its way back],
))

#raw("main") gets longer and longer. If you need the same work at three places, do you write it three times? No. You give it a name. This week you make your own commands.

== A piece of work with a name

A #word[function] is a group of lines with a name. You write it once, and then you use its name like a new command. To use it means to #word[call] it.

#listing("0x000c_functions/main.c", from: 33, to: 37)

#keep[Read the first line like this:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Word]], [#strong[Meaning]], [#raw("static")], [Only this file uses the function], [#raw("void")], [It gives nothing back], [#raw("__fastcall__")], [A word of cc65: hand the number over in a register. That is the fastest way], [#raw("AddPoints")], [The name], [#raw("unsigned char points")], [The number that you give to the function: its #word[parameter]])

#raw("AddPoints(60)") runs these lines, with 60 in #raw("points");. The function has one job: it adds, and it takes care that the score never goes over 99. No other line of the program has to think about that again.

== Getting something back

#listing("0x000c_functions/main.c", from: 20, to: 27)

The first word is not #raw("void") but #raw("unsigned char"): this function gives a number back. #raw("return points;") ends the function, and hands the number over.

#raw("unsigned char points = 0;") stands #strong[inside] of the function. It is a #word[local variable];. Nobody outside can see it. Its name can be the same as the parameter of #raw("AddPoints"), and they still have nothing to do with each other.

You can put one call into another one. #raw("AddPoints(PointsFor(3))") first works out the points for three stars, and then adds them.

== The program

#whole-code("0x000c_functions")

== Run it

#see(12, "pc!=f076", (
  (154, "g_score", 99),
  (155, "g_stars", 20),
  (156, "g_stars[1]", 30),
))

20 points for two stars, 30 for three, and 60 more: this would be 110. But #raw("AddPoints") stops at 99.

#shot("end/0x000c_functions.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== There and back

How does the chip know where to go on after a function? The step #raw("jsr"), #emph[jump to subroutine], does two things. It writes down the address of the way back, and then it jumps. The step #raw("rts"), #emph[return from subroutine], reads this address and jumps back.

These notes lie at the upper end of the RAM, on the #word[stack];. It works like a pile of plates: the last one that you put on is the first one that you take off. Each call needs two bytes. If a function calls a function that calls a function, six bytes are gone. Of 128!

#box-of("Watch out", red)[
The debugger shows the stack at the end of the RAM, near #raw("$FF");. Watch how two bytes appear there with each #raw("jsr");.
]

You also see #raw("pusha") near the end of this chapter. This is a small helper from the library of cc65. It stores the parameter in the RAM. It takes time, so later we will write functions with no parameter where speed matters.

== Break it on purpose

#keep[Remove the line #raw("return points;"):]

#plain-text(("main.c:27: Error: Control reaches end of non-void function [-Wreturn-type]",))

=== What happened

You have promised a number, and the function ends without one. The compiler points at the closing #raw("}"), the place where the program would fall out of the function.

#keep[Now put it back, and give one number too many: #raw("AddPoints(60, 1);")]

#plain-text(("main.c:46: Error: Too many arguments in function call",))

The compiler knows what each function wants. That is a reason to write functions: mistakes are found at the door.

== Hack it

The function #raw("PointsFor") is used two times. If you change it, #strong[all] places change that call it. Make each star worth 1 point:

#hack(61477, ("$F025  A9 0A     lda #$0a",), ("$F025  A9 01     lda #$01",), "> .\\book\\build_chapter.ps1 12 -At 0x025 -Old \"A9 0A\" -New \"A9 01\" -Run")

One byte, but #raw("g_stars") is 2 now, and the score is 65: 2 + 3 + 60.

#every-step("0x000c_functions")

== What you learned

- A function is a piece of work with a name.
- A parameter goes in, and #raw("return") gives a number back.
- #raw("void") means: nothing.
- A local variable lives only in its function.
- #raw("jsr") jumps there, #raw("rts") jumps back, and the stack remembers the way.

#your-turn

#task[What comes back?][
What does #raw("PointsFor(4)") give back? And #raw("PointsFor(0)")? And #raw("PointsFor(30)")? Be careful.
]

#task[The bigger one][
Write a function #raw("Bigger") that gets two numbers and gives the bigger one back. Try it with 12 and 40.
]

#task[A hidden bug][
#raw("AddPoints") is not perfect. The score is 90, and you add 200 points. What happens? Repair it.
]

== Review

+ What is the difference between a parameter and a result?
+ Who can use a local variable?
+ What does #raw("jsr") write to the stack?
+ Why is it good to have only one place that changes the score?

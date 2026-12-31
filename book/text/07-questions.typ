// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("questions", "Now the program can choose", (
  [make a program choose with #raw("if") and #raw("else")],
  [compare two numbers],
  [put several lines into one block],
  [turn a question around in a finished cartridge],
))

Until now our programs were like a train: always along the same track. Now we build a switch.

== Yes or no

#plain-text(("if (g_lives == 0)", "    g_is_over = 1;", "else", "    g_is_over = 0;",))

In the brackets stands a question. If the answer is yes, the next line runs. If it is no, the line behind #raw("else") runs. Never both.

#keep[You can ask these questions:]

#table(columns: (auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[C]], [#strong[Is true when]], [#raw("a == b")], [both are equal], [#raw("a != b")], [they are not equal], [#raw("a < b")], [a is smaller], [#raw("a <= b")], [a is smaller or equal], [#raw("a > b")], [a is bigger], [#raw("a >= b")], [a is bigger or equal])

#raw("else") is optional. If there is nothing to do for #emph[no], leave it out.

If more than one line belongs to a question, put #raw("{") and #raw("}") around them. Such a group of lines is a #word[block];.

== The program

Every game ends with two questions: is it over? And is this a new record?

#whole-code("0x0007_questions")

== Run it

#see(7, "pc!=f04d", (
  (154, "g_lives", 0),
  (155, "g_score", 0),
  (156, "g_best", 70),
  (157, "g_is_over", 1),
))

There are no lives left, so the game is over. 70 points are more than 50, so 70 is the new best score, and the points go back to 0.

#shot("end/0x0007_questions.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== How the chip chooses

#keep[The chip has no word for #raw("if");. It has two steps for it: one compares, and the other one #strong[jumps];. For #raw("if (g_lives == 0)") the compiler makes this:]

#plain-text(("lda g_lives      load the lives", "bne ...          not 0? Then jump over the next part",))

#raw("bne") means #emph[branch if not equal];. A #word[branch] is a jump that happens only sometimes. Its brother #raw("beq") jumps #emph[if equal];. Every decision in every game of this machine is made of a few such steps.

== Break it on purpose

Write a single #raw("=") in the first question: #raw("if (g_lives = 0)").

=== What happened

There is no message! But #raw("g_is_over") is 0 now: the game never ends. The line does not ask, it #strong[puts] 0 into the lives. And then C looks at this 0 and says: 0 means no.

#box-of("Watch out", red)[
#raw("==") asks, #raw("=") changes. This is the most famous mistake in C.
]

An answer is a number, too: no is 0, and yes is everything else. So #raw("if (g_lives)") means: if there are lives left.

== Hack it

#raw("bne") is the byte #raw("D0"), and #raw("beq") is #raw("F0");. If you put one in place of the other, the answer turns around. The byte behind it says how far to jump, and it stays as it is:

#hack(61484, ("$F02C  D0 05     bne $f033",), ("$F02C  F0 05     beq $f033",), "> .\\book\\build_chapter.ps1 7 -At 0x02C -Old \"D0 05\" -New \"F0 05\" -Run")

No lives, and the game is not over! Such a change of one single byte is the oldest trick for copy protection and for endless lives.

#every-step("0x0007_questions")

== What you learned

- #raw("if") asks a question, and #raw("else") is the other way.
- #raw("==") asks, #raw("=") changes a box.
- 0 means no, and every other number means yes.
- Brackets #raw("{ }") put several lines together.
- The chip compares, and then it jumps or it does not.

#your-turn

#task[Yes or no?][
#raw("a") is 5 and #raw("b") is 9. Which are true? #raw("a < b"), #raw("a == 9"), #raw("a != b"), #raw("b <= 9"), #raw("a")
]

#task[Tickets][
A ticket costs 5 for children below 14, and 9 for everybody else. Put the age into #raw("g_lives") and the price into #raw("g_score");.
]

#task[Not enough][
A player has 3 coins and wants to pay 5. Write it so that nobody gets rich: take the coins only if there are enough.
]

== Review

+ What is the difference between #raw("=") and #raw("==")?
+ When do you need #raw("{") and #raw("}")?
+ What does #raw("if (x)") ask?
+ What does #raw("bne") do?

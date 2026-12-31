// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("loops", "Ten rounds with three lines", (
  [repeat lines with #raw("for")],
  [repeat as long as something is true with #raw("while")],
  [say how many rounds a loop does],
  [find out why a loop does not stop],
))

Add all numbers from 1 to 10. You could write ten lines. And from 1 to 100? A computer never gets bored, so let it do the work. This week you learn to repeat.

== The loop with for

#plain-text(("for (g_round = 1; g_round <= 10; ++g_round) {", "    g_sum += g_round;", "}",))

#keep[A #word[loop] runs the same lines several times. The brackets of #raw("for") have three parts with a #raw(";") between them:]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Part]], [#strong[When]], [#strong[Here]], [Start], [once, at the beginning], [#raw("g_round") becomes 1], [Question], [before #strong[every] round], [is #raw("g_round") at most 10?], [Step], [after every round], [add 1 to #raw("g_round")])

In the first round #raw("g_round") is 1, in the second one 2, and in the last one 10. Then the step makes it 11, the question says no, and the program goes on below the loop.

== The loop with while

#plain-text(("while (g_double < 100) {", "    g_double += g_double;", "}",))

#raw("while") has only the question. Use it if you do not know the number of rounds before. Here a number doubles, as long as it is below 100: 1, 2, 4, 8, 16, 32, 64, 128. How many rounds was that? The program does not have to know.

== The program

#whole-code("0x0009_loops")

== Run it

#see(9, "pc!=f04b", (
  (154, "g_round", 11),
  (155, "g_sum", 55),
  (156, "g_double", 128),
))

The sum of 1 to 10 is 55. The debugger shows it as #raw("37");. And look at #raw("g_round"): it is #strong[11], not 10. The loop only ends when the question says no, and it says no to 11.

You can watch the rounds. Near the end of this chapter, you see the same three lines again and again, and each time the RAM has changed a little.

#shot("end/0x0009_loops.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== Break it on purpose

Write #raw("--g_round") in place of #raw("++g_round");. Now the loop counts down from 1. Does it end?

=== What happened

It ends, with #raw("g_sum") at 1 and #raw("g_round") at 255. The rounds were 1 and 0. Then the byte wrapped around to 255, and 255 is more than 10. Without the wrapping, the loop would never stop.

#keep[Now put the #raw("++") back, and write 255 in place of 10:]

#plain-text(("main.c:19: Error: Result of comparison is always true",))

A byte is #strong[always] at most 255. So the question can never say no. The compiler has noticed it. A loop that never ends by mistake is one of the most famous bugs. The computer hangs, and you can only pull the plug.

We use one on purpose: #raw("for (;;)") has no question at all, so it runs forever.

== Hack it

The question in the cartridge is #raw("cmp #$0b"): is it already 11? Write 21 there, which is #raw("15"), and the loop does twenty rounds:

#hack(61479, ("$F027  C9 0B     cmp #$0b",), ("$F027  C9 15     cmp #$15",), "> .\\book\\build_chapter.ps1 9 -At 0x027 -Old \"C9 0B\" -New \"C9 15\" -Run")

The sum of 1 to 20 is 210, and the debugger shows #raw("D2");.

#every-step("0x0009_loops")

== What you learned

- #raw("for") has a start, a question and a step.
- #raw("while") has only a question.
- The question is asked before each round, also before the first one.
- After the loop, the counter is one step further than in the last round.
- A question that never says no makes a loop without an end.

#your-turn

#task[How many rounds?][
#plain-text(("for (i = 0; i < 10; ++i)", "for (i = 1; i <= 10; ++i)", "for (i = 10; i; --i)", "for (i = 5; i < 5; ++i)",))
]

#task[Only the even ones][
Add 2 + 4 + 6 and so on up to 20. Change only the brackets of the first loop.
]

#task[Times without times][
The 6507 cannot multiply. But 7 times 6 is the same as adding 7 six times. Do it with a loop.
]

== Review

+ What are the three parts of #raw("for")?
+ When do you take #raw("while")?
+ What is the value of the counter after #raw("for (i = 0; i < 8; ++i)")?
+ Can a loop run zero times?

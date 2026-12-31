// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("logic", "The key in your hand and the door in front of you", (
  [put questions together with #raw("&&"), #raw("||") and #raw("!")],
  [choose one of three ways with #raw("else if")],
  [read a long question aloud],
  [move a door in a finished cartridge],
))

A door opens if you have the key #strong[and] you stand in front of it. One question is not enough for this. This week you put questions together.

== Three little signs

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Sign]], [#strong[Say]], [#strong[True when]], [#raw("a && b")], [a #strong[and] b], [both are true], [#raw("a || b")], [a #strong[or] b], [at least one is true, or both], [#raw("!a")], [#strong[not] a], [a is false])

You find #raw("|") on your keyboard near the Enter key or near the left Shift key. It is called #emph[pipe];.

Read such a line aloud. #raw("if (g_has_key && g_x == 80)") is: #emph[if there is a key, and x is equal to 80];.

A name that begins with #raw("g_has_") or #raw("g_is_") holds an answer: 1 for yes, 0 for no. With such names a question reads like a sentence.

== One of three

#plain-text(("if (g_x < 50)", "    g_side = 0;", "else if (g_x < 110)", "    g_side = 1;", "else", "    g_side = 2;",))

C asks these questions from top to bottom, and stops at the first yes. The second question is only asked if the first answer was no. So there you know already that #raw("g_x") is 50 or more, and you do not have to ask for it again.

== The program

#whole-code("0x0008_logic")

== Run it

#see(8, "pc!=f05e", (
  (154, "g_has_key", 1),
  (155, "g_x", 80),
  (156, "g_is_open", 1),
  (157, "g_side", 1),
  (158, "g_is_dark", 0),
))

The player has the key and stands at 80, so the door is open. 80 lies between 50 and 110, so the side is 1, the middle. The door is open, and the player is not at the right side. So it is not dark.

#shot("end/0x0008_logic.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== The chip is lazy

#keep[The chip cannot ask two questions at once. For #raw("g_has_key && g_x == 80") it does this:]

#plain-text(("lda g_has_key    is there a key?", "beq ...          no: jump over everything", "lda g_x          where is the player?", "cmp #$50         is it 80?", "bne ...          no: jump over everything",))

#raw("cmp") means #emph[compare];. If there is no key, the chip never looks at the place of the player. The answer is no anyway. That saves time, and you can use it: put the question that is #strong[most often no] first.

== Break it on purpose

Take the key away from the player, with #raw("g_has_key = 0;"), and write #raw("||") in place of #raw("&&");.

#box-of("Stop and predict", blue)[
Does the door open?
]

=== What happened

It opens. One yes is enough for #emph[or], and the player stands at the right place. The compiler has nothing to complain about. In a real game, somebody would find this door after a week, and tell the whole world.

== Hack it

The door is at 80, which is #raw("50") as a hex number. #raw("C9") is the step #raw("cmp");. Move the door one place to the right:

#hack(61484, ("$F02C  C9 50     cmp #$50",), ("$F02C  C9 51     cmp #$51",), "> .\\book\\build_chapter.ps1 8 -At 0x02C -Old \"C9 50\" -New \"C9 51\" -Run")

The player stands at 80 and has the key. But now #raw("g_is_open") is 0, and #raw("g_is_dark") is 1.

#every-step("0x0008_logic")

== What you learned

- #raw("&&") is and, #raw("||") is or, #raw("!") is not.
- #raw("else if") asks the next question only if the last answer was no.
- C stops asking as soon as the answer is clear.
- Names such as #raw("g_is_open") turn a question into a sentence.

#your-turn

#task[Yes or no?][
#raw("a") is 5 and #raw("b") is 9. Which are true? #raw("a != b && b > 8"), #raw("!(a < b)"), #raw("a > 7 || b > 7"), #raw("a > 7 && b > 7"), #raw("!a")
]

#task[In words][
Write this in C: #emph[the game is over if there are no lives left or if the time is 0];. Use the names #raw("g_lives") and #raw("g_time");.
]

#task[A wide door][
The door should open for a player anywhere between 71 and 89. Let the player stand at 75.
]

#task[Brackets][
What is the difference between #raw("!g_is_open || g_side == 2") and #raw("!(g_is_open || g_side == 2)")? Try it with an open door and the side 1.
]

== Review

+ When is #raw("a || b") false?
+ How many of the three lines of the chain with #raw("else if") run?
+ Why should the question that is most often no stand first in #raw("&&")?

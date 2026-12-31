// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("two-guards", "Quickly one, quickly the other", (
  [show two guards with only one sprite],
  [explain where flicker comes from],
  [keep the numbers of several figures in tables],
  [give each figure a character of its own],
))

#shots("ch41", [Now there are two: a red one and a purple one.], [They come from two sides.], [Caught by the second one.])

One guard is not enough. But the TIA has only two sprites, and you are one of them. In Star Catch each lane had its own thing, but guards go wherever they like. Both can be in the same row. What now?

== The trick of the flicker

In frame 0 you draw the red guard. In frame 1 the pink one. In frame 2 the red one again. Each of them is there 30 times in a second. Your eye, and an old television that glows for a moment, put them together.

It flickers a little. This is why the ghosts in many old Atari games flicker. Now you know the reason: #strong[two figures share one sprite.]

== Tables for all

#keep[One guard had #raw("g_guard_x");. Two guards have a table: #raw("g_xs[0]") and #raw("g_xs[1]");. The same with the rows and the ways. #raw("g_guard") says whose turn it is.]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Function]], [#strong[What it does]], [#raw("Load")], [Takes the numbers of this guard out of the tables], [#raw("TakeAim"), #raw("Step")], [Think and walk, as before], [#raw("Save")], [Puts the numbers back])

So the thinking is written only once. With three guards you would have to change two tables, one number, and the way the turns are counted.

== Two characters

#keep[If both did the same, they would soon run one behind the other, and you would have only one enemy. So the second one gets another idea:]

- The #strong[red] one always follows you.
- The #strong[pink] one follows you half of the time. In the other half, it goes to the #strong[coin] and waits there. You want to go there, too!

Only #raw("TakeAim") is new for this. Everything else stays the same.

== The program

#whole-code("0x0029_two-guards")

== How it works

#strong[Whose turn is it?] #raw("g_time & 1") is 0, 1, 0, 1. The guard that is shown is also the one that thinks and walks in this frame. So each one moves in every second frame, as fast as before, and the program never has more to do than for one guard.

#strong[Fair touches.] The TIA only sees who is drawn. A guard that is not shown cannot catch you, but it is back after one frame. Nobody notices.

#strong[When does the pink one change its mind?] #raw("g_time & 0x80") is 0 for 128 frames, then 1 for 128 frames. So it changes about every two seconds.

== Run it

#terminal("> .\\book\\build_chapter.ps1 41 -Run")

Which of the two is more dangerous?

#large-shots("ch41", [Now there are two: a red one and a purple one.], [They come from two sides.], [Caught by the second one.])

== Break it on purpose

In #raw("GuardShow"), write #raw("g_guard = 1;") in place of #raw("g_guard = g_time & 1;");.

=== What happened

The red guard is gone. There is no flicker any more. And the pink one is twice as fast, because now every frame is its turn. You see here that three things hang on one number: who is shown, who thinks, and how fast they are.

== Hack it

Both colors are in one table. Give the guards new clothes:

#hack(64554, ("$FC2A  46 5A",), ("$FC2A  C8 1E",), "> .\\book\\build_chapter.ps1 41 -At 0xC2A -Old \"46 5A\" -New \"C8 1E\" -Run")

#every-step("0x0029_two-guards")

== What you learned

- Two figures can share one sprite, in turns. Then they flicker.
- Tables keep the numbers of several figures.
- Load, work, save: so the code is written only once.
- Another aim makes another character.

#your-turn

#task[Three guards][
How often in one second would each guard be shown if there were three?
]

#task[The keeper][
Let the pink guard #strong[always] go to the coin.
]

#task[A third idea][
Invent an aim for a third guard that is neither you nor the coin.
]

== Review

+ Why do the guards flicker?
+ What does #raw("g_guard") say?
+ Why do both guards need different aims?
+ What do #raw("Load") and #raw("Save") do?

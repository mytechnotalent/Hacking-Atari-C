// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("swarm", "One sprite, eighteen enemies", (
  [show eighteen enemies with one sprite],
  [store who is still there in three bits],
  [turn these bits into copies and columns with tables],
  [find the lowest enemy],
))

#shots("ch47", [Eighteen enemies, and only one sprite.], [You can fly and shoot. They stand still and look at you.])

This is the biggest trick in the whole book. The TIA has two sprites, and one is your ship. The other one has to be eighteen enemies.

== 3 times 6

#keep[You know both tricks already:]

+ #strong[Three copies side by side.] The TIA can draw a sprite three times in a line, with gaps (#ch("banner")).
+ #strong[Six lanes one below the other.] After each lane, the sprite is free again (#ch("things")).

3 times 6 is 18. That is all!

== Who is still there?

#keep[When you hit one, a hole must appear. So each lane has a number with three bits:]

#plain-text(("bit 0 = left, bit 1 = middle, bit 2 = right", "", "111 = 7    all three", "101 = 5    a hole in the middle", "100 = 4    only the right one", "000 = 0    nobody",))

#keep[Eight values for all cases. But how does the TIA draw them?]

#table(columns: (auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Value]], [#strong[Who]], [#strong[Copies, for #raw("NUSIZ1")]], [#strong[Starts at]], [1], [left], [0: only one], [\+ 0], [2], [middle], [0: only one], [\+ 32], [3], [left, middle], [2: two], [\+ 0], [4], [right], [0: only one], [\+ 64], [5], [left, right], [4: two, far apart], [\+ 0], [6], [middle, right], [2: two], [\+ 32], [7], [all], [6: three], [\+ 0])

The TIA has exactly the kinds of copies that we need. So two tables with 8 numbers each do everything: #raw("g_lane_sizes") and #raw("g_lane_shifts");. There is no #raw("if") for all these cases, and in a kernel this is worth gold.

== The program

#whole-code("0x002f_swarm")

== How it works

#strong[DrawLanes] is #raw("DrawEnemy") from last week in a loop. After each lane, #raw("inc KERNEL_LANE") goes on to the next one, and #raw("FindPlace") works out its column.

#strong[Lane 0] lies above the swarm. It stays empty for now. The saucer will fly there in #ch("saucer");. So #raw("DrawLanes") is called twice: first for lane 0 only, then the gap comes, then lanes 1 to 6.

#strong[Where does the swarm end?] If the lowest lane is empty, the kernel need not draw it. #raw("FindEnd") looks from the bottom up for the first lane with somebody in it. This also matters for the rules: only a lane with enemies can land.

#strong[Three kinds.] Moths, beetles, squids: each lane takes its picture and its color from a table.

== Run it

#terminal("> .\\book\\build_chapter.ps1 47 -Run")

They stand still and look at you.

#large-shots("ch47", [Eighteen enemies, and only one sprite.], [You can fly and shoot. They stand still and look at you.])

== Break it on purpose

In #raw("SwarmInit"), write #raw("g_swarm_x = 100;");.

=== What happened

The right column has left the screen and stands at the #strong[left] edge now. The third copy begins 64 pixels to the right: 100 + 64 = 164, and the screen ends at 160. For the TIA, the line is a ring. What goes out on the right comes in on the left.

So the swarm must turn around early enough. That is for next week.

== Hack it

New colors for the whole swarm, two lanes each:

#hack(63716, ("$F8E4  5A 5A 2A 2A CA CA",), ("$F8E4  46 46 1E 1E 9C 9C",), "> .\\book\\build_chapter.ps1 47 -At 0x8E4 -Old \"5A 5A 2A 2A CA CA\" -New \"46 46 1E 1E 9C 9C\" -Run")

#every-step("0x002f_swarm")

== What you learned

- Copies side by side, lanes one below the other: many things from one sprite.
- Three bits say who is still there.
- Tables turn bits into a picture, without any question.
- For the TIA, a line is a ring.

#your-turn

#task[Read the bits][
A lane has the value 6. Who is there?
]

#task[A pattern][
Let the swarm begin like a chessboard: two enemies, then one, then two. Remember to change the number of enemies, too.
]

#task[Four in a row?][
Why can this swarm not have four enemies side by side?
]

== Review

+ How do eighteen enemies come from one sprite?
+ What does the value 5 mean?
+ What does #raw("g_lane_shifts") hold?
+ What does #raw("FindEnd") do?

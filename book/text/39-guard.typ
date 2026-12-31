// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("guard", "It has no plan yet", (
  [move a second figure with the same functions],
  [let it choose a way at each corner],
  [explain why the way back is forbidden],
  [know what a dead end would do],
))

#shots("ch39", [The guard. It strolls, and it does not see you.], [A little later, in the middle.], [It does not care about the runner, or about the coin.])

A vault needs a guard. This week it only goes for a walk. Next week it will look for you.

== Old code, new figure

Here you get your reward for #ch("runner");. The functions #raw("MazeWalk"), #raw("MazeIsOnCell") and #raw("MazeIsOpen") do not know who is walking. So the guard only puts its place into #raw("g_walk_x") and #raw("g_walk_y"), and everything works. Walls, tunnel, edges: all for free.

== Which way?

#keep[The runner has you. The guard must decide by itself. At each cell it does this:]

+ Roll a direction.
+ Is it closed, or does it lead back? Then take the next direction, and ask again.
+ Go.

Why not back? Without this rule, the guard would turn around all the time. It would tremble on one spot and get nowhere. With it, it goes through long ways and looks as if it had a plan. Remember this: a #strong[small rule] can look very clever.

== Half as fast

#raw("GuardUpdate") starts with #raw("if (g_time & 1) return;"). So the guard moves only in every second frame. You are twice as fast. This gives you a chance.

== The program

#whole-code("0x0027_guard")

== How it works

#strong[The next direction.] #raw("(g_walk_way + 1) & 3") counts 0, 1, 2, 3, 0, 1. The #raw("&") brings the 4 back to 0.

#strong[Two sprites at the start of a line.] The kernel must now write two pictures and three walls, all before the beam comes. That is too much! Here helps a register you know from #ch("banner"), #raw("VDELP1");. The picture of the guard is written early, and it #strong[waits] inside the TIA. When #raw("GRP0") is written, both appear in the same moment. One store, two sprites.

#strong[Nothing happens yet] if you touch the guard. The two run right through each other.

#box-of("Dead ends", gray)[
A guard in a dead end has only one open way: back. But this is forbidden. The loop in #raw("FindWay") would search forever, and the game would freeze. You have two choices: write more code for this case, or never build a dead end. We take the second one. A clear rule for the maze is cheaper than code. Look at the drawing in #ch("maze"): there is no dead end.
]

== Run it

#terminal("> .\\book\\build_chapter.ps1 39 -Run")

Watch the guard for a minute. Does it look as if it was thinking?

#large-shots("ch39", [The guard. It strolls, and it does not see you.], [A little later, in the middle.], [It does not care about the runner, or about the coin.])

== Break it on purpose

In #raw("FindWay"), remove #raw("^ GO_BACK"), so the line is #raw("unsigned char back = g_walk_way;");.

=== What happened

Now the way #strong[straight on] is forbidden, and back is allowed. The guard goes one cell, turns, and comes back. It walks around in its corner and never gets far. It is only one small sign, but the guard looks stupid now.

== Hack it

Take away your advantage. #raw("29 01") asks for the odd frames. #raw("29 00") is never true:

#hack(62216, ("$F308  29 01     and #$01",), ("$F308  29 00     and #$00",), "> .\\book\\build_chapter.ps1 39 -At 0x308 -Old \"29 01\" -New \"29 00\" -Run")

Now the guard is as fast as you are.

#every-step("0x0027_guard")

== What you learned

- Good functions can be used again for new figures.
- A guard chooses at each cell, and never goes back.
- A figure that moves in every second frame is half as fast.
- #raw("VDELP1") lets two sprites appear with one store.

#your-turn

#task[Count around][
#raw("g_walk_way") is 3. What is #raw("(g_walk_way + 1) & 3")?
]

#task[A tired guard][
Let the guard move only in every fourth frame.
]

#task[More than one road][
How many ways can the guard choose from, at most, when it comes to a crossing with four roads?
]

== Review

+ Which functions do the runner and the guard share?
+ Why does the guard not turn back?
+ Why can the maze have no dead end?
+ What does #raw("VDELP1") do?

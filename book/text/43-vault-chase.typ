// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("vault-chase", "Six vaults, and it gets faster and faster", (
  [put several mazes into one table],
  [make guards faster in small steps],
  [write down rules for a good maze],
  [finish your second game],
))

#shots("ch43", [The title of the complete game.], [A magic coin is taken, and both guards run away.], [Level 3 has other walls and other colors.], [Game over, with 460 points.])

All parts are there. Now they become a game with levels.

== What gets harder?

#table(columns: (auto, 1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[What]], [#strong[Level 1]], [#strong[From level 9 on]], [The maze], [The first one], [Six mazes, one after the other], [Speed of the guards], [A little more than half of yours], [Nearly as fast as you], [Fear], [Nearly four seconds], [Less than two seconds])

The guards never get as fast as you. If you make no mistake, you can always get away. This is important. Players do not mind losing, but they want to know that it was #strong[their] mistake.

== A second step, sometimes

#keep[A guard has one step in every second frame. How do you make it only a #strong[little] faster? With the money box from #ch("moving");. #raw("g_hurry") grows by a number from a table. If it goes over 255, there is a second step in this turn.]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Level]], [#strong[Number]], [#strong[A second step in]], [1], [40], [one of six turns], [5], [130], [half of the turns], [9], [215], [five of six turns])

== Six mazes

All mazes lie one behind the other in the same three tables. Maze 0 has the lines 0 to 10, maze 1 has the lines 11 to 21, and so on. #raw("g_firsts") has the first line of each one, and this is all that the kernel must know.

Level 7 shows maze 0 again, but with faster guards. So six mazes are enough for 99 levels.

== The program

#whole-code("0x002b_vault-chase")

== How it works

#strong[The level is BCD.] For the score, that was handy. Here we must calculate with it, so #raw("MazeInit") makes a normal number out of it: the tens times 10, and the ones. For level 12, #raw("0x12"), this is 1 times 10 and 2.

#strong[Divide with minus.] Which maze is it? The rest of a division by 6. The chip has no division, so the loop takes 6 away until the rest is small enough.

#strong[Six colors.] Each maze has its own color. It costs six bytes, and the player feels: I am somewhere else now.

#box-of("Rules for your own maze", gray)[
+ No dead ends. A guard there finds no way. Its list of four ways is over, and it reads whatever lies behind it. Then nobody knows where it goes.
+ Every open place can be reached.
+ The cells in the corners at the top, in column 1 and line 1, are open. The guards start there.
+ The place in line 9, column 9 is open. The runner starts there.
+ A tunnel must be open on both sides. The mirror does this for you.

We have not checked these rules by eye. A small program did it for all six mazes.
]

== Run it

#terminal("> .\\book\\build_chapter.ps1 43 -Run")

How far do you get? Level 7 is already something to be proud of.

#large-shots("ch43", [The title of the complete game.], [A magic coin is taken, and both guards run away.], [Level 3 has other walls and other colors.], [Game over, with 460 points.])

== Test it like a tester

- Run through each tunnel, in both directions, with a guard behind you.
- Take a coin and touch a guard in the same moment.
- Send both guards home with one magic coin.
- Lose the last life while the guards are blue.
- Press F2 while the runner falls.

Our robot did all of this, again and again, in the first levels and in the late ones. It played more than 30 million frames. A person would need more than five days for that, day and night.

== Break it on purpose

In #raw("StartRunner"), remove the line #raw("g_ready = LEVEL_TIME;");.

=== What happened

The program still works. No tool finds anything wrong. But play it: the maze appears, and the guards are already running. You never see the number of the level. You are caught, and before you have understood it, the next hunt begins. The game is correct, and it is no fun.

A second and a half of quiet makes the difference. You find such things only by playing, best with somebody who does not know the game.

== Hack it

The guards of level 1 get the number of level 9, #raw("28") becomes #raw("D7"):

#hack(65150, ("$FE7E  28",), ("$FE7E  D7",), "> .\\book\\build_chapter.ps1 43 -At 0xE7E -Old \"28\" -New \"D7\" -Run")

Good luck.

#every-step("0x002b_vault-chase")

== What you learned

- Several mazes lie in one table, one behind the other.
- A box that gets full now and then makes a figure a little faster.
- A game must be fair, and it must give you a moment to breathe.
- Your second complete game is ready!

#your-turn

#task[Which maze?][
Which maze does level 15 show, and which color does it have?
]

#task[Backwards][
Let the game begin with the last maze and end with the first. The colors should stay with their mazes.
]

#task[For your little sister][
Make the game easier: in the first two levels, the guards never hurry, and later the fear lasts longer.
]

== Review

+ Why do the guards never get as fast as you?
+ What does the kernel need to know about the maze?
+ Why is a dead end not allowed?
+ How does the program divide by 6?

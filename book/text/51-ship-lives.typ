// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("ship-lives", "A crash needs time", (
  [react to a hit by a bomb],
  [show an explosion in three parts],
  [tell apart two ways to lose],
  [write down what must be put in order again],
))

#shots("ch51", [That was one bomb too many. Two ships are left.], [They are very low. If one of them lands, the game is over.], [Game over.])

You have done this twice before: in #ch("star-hits") and in #ch("chase");. Try it yourself before you read on! What do you need when the ship is hit?

#keep[Perhaps your list looks like this:]

+ Notice that the bomb and the ship touch.
+ Take one life.
+ Show the explosion for a while, and let everything else stand still.
+ Put the ship back, and take away the bombs.
+ No life left? Then the game is over.

This is exactly the program of this week. You think like a game programmer now.

== Two ways to lose

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[What happened]], [#strong[What it means]], [A bomb hits you], [One life], [The swarm lands], [The game is over, no matter how many lives you have])

The second one needs a little trick. #raw("CheckGround") sets the lives to 1 and then calls #raw("ShipBreak"), which takes one away. So 0 are left, and everything else goes its usual way: explosion, end, title. We did not have to write a second end.

== The program

#whole-code("0x0033_lives")

== How it works

#keep[#strong[An explosion in three parts.] #raw("g_ship_broken") counts from 90 to 0:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Frames]], [#strong[What you see]], [90 to 30], [Two pictures of broken pieces, in turns, every 8 frames], [30 to 0], [Nothing. The ship is gone])

This short time without a ship is important. It says: something was lost.

#strong[First the bombs.] #raw("ShipBreak") calls #raw("BombClear") at once. Imagine a second bomb was just above you. It would hit the new ship in its first moment.

#strong[Who is asked first?] In #raw("Play"), the broken ship comes first, then the number of enemies. If the last enemy and your ship break at the same moment, you first see your explosion, and then the new swarm comes.

== Run it

#terminal("> .\\book\\build_chapter.ps1 51 -Run")

Lose one life by a bomb. Then let the swarm land, with two lives left.

#large-shots("ch51", [That was one bomb too many. Two ships are left.], [They are very low. If one of them lands, the game is over.], [Game over.])

== Break it on purpose

In #raw("ShowLoss"), remove the two lines with #raw("if (!g_ship_broken)") and #raw("StartShip();").

=== What happened

After the explosion the game goes on, but your ship is #strong[invisible];. You can still fly and shoot, and the shots come out of nothing. Nobody has put the picture back. #raw("g_ship_art") is still #raw("ART_EMPTY");.

After every crash, all numbers that were changed must be right again. This is why each game has a function like #raw("ShipInit"), in which #strong[everything] is set.

== Hack it

The question about the bomb is an #raw("and") with #raw("40");. With #raw("00") the answer is always no:

#hack(62575, ("$F46F  29 40     and #$40",), ("$F46F  29 00     and #$00",), "> .\\book\\build_chapter.ps1 51 -At 0x46F -Old \"29 40\" -New \"29 00\" -Run")

The bombs go right through you. But watch the ground.

#every-step("0x0033_lives")

== What you learned

- Write down the list before you write the code.
- An explosion is a counter and some pictures.
- Two ways to lose can share one end.
- After a crash, everything must be set again.

#your-turn

#task[How long?][
How many seconds does the whole explosion take?
]

#task[A second chance][
When the swarm lands, only one life should be lost, and a new swarm should come.
]

#task[In the same moment][
What happens if the last life and the last enemy are lost at the same moment?
]

== Review

+ Which two ways are there to lose?
+ Why does #raw("ShipBreak") remove the bombs?
+ Why is there nothing to see in the last 30 frames?
+ What does #raw("ShipInit") have to do?

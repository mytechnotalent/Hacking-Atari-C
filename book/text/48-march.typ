// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("march", "Step by step, and faster and faster", (
  [move a group in steps],
  [find the outer columns that still have somebody],
  [turn around and come down at the edge],
  [let the number of enemies set the speed],
))

#shots("ch48", [The march begins.], [At the left edge the whole swarm comes lower.], [Much lower already. They turn and march to the other side.])

Until now the swarm was a picture. This week it becomes a danger.

== Steps, not gliding

The swarm does not glide. It #strong[steps]: two pixels, then a pause. With each step the wings move, and you hear a deep tone. Left, right, left, right. This rhythm is why shooters like this are so exciting.

#keep[The pause is the clever part:]

#plain-text(("pause = (enemies + 7) / 2",))

With 18 enemies it is 12 frames. With one enemy it is 4. So the swarm gets faster and faster while you hit more and more of them, all by itself. The better you are, the harder it gets.

== The edge

Before each step comes a question: would we go too far?

This is about the #strong[outer enemy that is still there], not about the swarm. If the whole left column is gone, the swarm can go further to the left. #raw("FindColumns") puts all six lanes on top of each other with #raw("|");. What is left are the columns in which somebody still is. Then the tables from last week tell how far away the outer one is.

At the edge, two things happen: the direction turns around, and the gap grows by 3. The swarm comes down.

== The program

#whole-code("0x0030_march")

== How it works

#strong[Turning around with a minus.] #raw("g_swarm_move") is 2 or 254. #raw("0 - 2") is 254, and #raw("0 - 254") is 2 again. One line for both directions.

#strong[The wings.] #raw("g_wings") grows by 8 in each step. Its bit 3 is 0, 1, 0, 1, and it chooses the first or the second picture, for all 18 at once.

#strong[Landed?] #raw("g_rows_below") knows the last row of each lane. If the lowest enemy comes too near to the ship, the swarm has landed. For this week, a new swarm just begins at the top. In three weeks it will be the end of the game.

== Run it

#terminal("> .\\book\\build_chapter.ps1 48 -Run")

Do nothing and count how often it turns before it is at the bottom.

#large-shots("ch48", [The march begins.], [At the left edge the whole swarm comes lower.], [Much lower already. They turn and march to the other side.])

== Break it on purpose

In #raw("Step"), remove the line #raw("g_swarm_move = 0 - g_swarm_move;");.

=== What happened

The swarm goes to the right edge, and there it falls straight down, three rows with every step. Between two and three seconds later it is at the ground. The program still finds the edge, but it does not turn. So in the next step it is at the edge again, and comes down again.

== Hack it

The pause is made from the number of enemies and 7. Take the 7 away:

#hack(63386, ("$F79A  69 07     adc #$07",), ("$F79A  69 00     adc #$00",), "> .\\book\\build_chapter.ps1 48 -At 0x79A -Old \"69 07\" -New \"69 00\" -Run")

With 18 enemies you hardly notice it. But the last one now runs like mad.

#every-step("0x0030_march")

== What you learned

- Steps with a pause make a rhythm.
- The number of enemies can set the speed.
- Only the enemies that are still there count for the edge.
- #raw("0 - x") turns a direction around.

#your-turn

#task[The pause][
How long is the pause with 9 enemies?
]

#task[In a hurry][
Let the pause be only half of the number of enemies. Do it in C this time.
]

#task[The edge][
The left column is gone. How many pixels further can the swarm go to the left?
]

== Review

+ Why does the swarm get faster?
+ What does #raw("FindColumns") find out?
+ What happens at the edge?
+ How do 18 enemies move their wings at the same time?

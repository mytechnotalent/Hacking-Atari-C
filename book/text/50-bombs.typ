// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("bombs", "Who drops it, and from where?", (
  [use the ball as a bomb],
  [show two bombs with one ball],
  [find the lowest enemy in a column],
  [learn why somebody must look at the screen],
))

#shots("ch50", [The swarm is quiet for a moment.], [The small yellow line below the swarm is a bomb.], [Only the lowest one of a column drops a bomb.])

So far you had nothing to fear. That is over now.

== The last object

The TIA has five movable things. The ship, the swarm and the shot take three of them. For the bombs we take the #word[ball];. It is a small square, too, like a missile.

The ball always has the color of the playfield, #raw("COLUPF");. We have no playfield in this game, but we still have to choose its color. Remember this sentence. It will be important below.

== Two bombs, one ball

There can be two bombs in the air. You know what comes now, from #ch("two-guards"): they take turns. In one frame you see the first one, in the next frame the second one. If there is only one, it is shown all the time and does not flicker.

== Where does it fall from?

+ Roll a column: left, middle or right.
+ Look for the lowest enemy in this column. Only this one has a free way down.
+ Nobody there? Then no bomb this time.

#raw("FindLowest") begins at the bottom lane and goes up until it finds the bit of the column.

== The program

#whole-code("0x0032_bombs")

== How it works

#strong[Now and then.] #raw("Random() & BOMB_CHANCE") is 0 only in one of 32 cases. So a new bomb comes after half a second to a second on average, not in a rhythm. You cannot get used to it.

#strong[#raw("||") as a guard.] Look at the question in #raw("TryDrop");. There are three parts. If the first one is true, the others are not even asked. So #raw("SwarmFindBomber"), which takes the most time, only runs if it is really needed.

#strong[One row in each frame.] The bombs are slow. You can always get away, if you look.

Nothing happens yet if a bomb hits you. This comes next week.

== Run it

#terminal("> .\\book\\build_chapter.ps1 50 -Run")

Watch from which enemies the bombs fall.

#large-shots("ch50", [The swarm is quiet for a moment.], [The small yellow line below the swarm is a bomb.], [Only the lowest one of a column drops a bomb.])

== Break it on purpose

In #raw("BombClear"), remove the line #raw("TIA.colupf = COLOR_BOMB;");.

=== What happened

There are no bombs. Or are there? They fall, they have a column and a row, and in the debugger you can see their numbers. But they are #strong[black on black];.

This is a true story. We wrote this game and forgot this line. Our robot played millions of frames and found no mistake, because it reads the numbers and not the screen. For the robot, the bombs were there. Only when we looked at pictures for this book did we ask: where are the bombs? Players would have been killed by something that they cannot see.

Since then a new test counts each pixel that has the same color as its background. But the best test is still the oldest one: #strong[sit down and look.]

== Hack it

One of 32 becomes one of 4. #raw("1F") becomes #raw("03"):

#hack(62327, ("$F377  29 1F     and #$1f",), ("$F377  29 03     and #$03",), "> .\\book\\build_chapter.ps1 50 -At 0x377 -Old \"29 1F\" -New \"29 03\" -Run")

It is raining bombs.

#every-step("0x0032_bombs")

== What you learned

- The ball is the fifth object of the TIA, in the color of the playfield.
- Two bombs share it in turns.
- Only the lowest enemy of a column can drop a bomb.
- A test finds only what it looks for.

#your-turn

#task[How often?][
How often does a bomb come, on average, if #raw("BOMB_CHANCE") is #raw("0x07")?
]

#task[Faster bombs][
Let the bombs fall two rows in each frame.
]

#task[Three bombs][
What would three bombs look like, with only one ball?
]

== Review

+ Which color does the ball have?
+ Why does only the lowest enemy drop bombs?
+ When does a bomb not flicker?
+ Why did the robot not find our mistake?

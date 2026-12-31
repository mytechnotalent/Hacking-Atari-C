// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("swarm-hits", "Which one was it?", (
  [find out which of eighteen enemies was hit],
  [remove one bit from a number],
  [show a burst without a new sprite],
  [notice when the last one is gone],
))

#shots("ch49", [One is gone, and the next shot is on its way.], [Hit! The shot bursts into a flash.], [Big holes in the swarm. Now there is a way through.])

The shot flies through all enemies. This week it stops doing that.

== Who was it?

The TIA says: #emph[missile 0 touches sprite 1];. But sprite 1 is eighteen enemies! The chip cannot know which one. So we have to work it out ourselves, from the place of the shot.

#keep[#strong[The lane.] The first lane of the swarm begins below the gap. Each lane is 6 rows high. So we take away 6 again and again, and count how often it goes:]

#plain-text(("row below the start of the swarm: 20", "20 - 6 = 14     lane 2", "14 - 6 = 8      lane 3", " 8 - 6 = 2      lane 4, and stop",))

#strong[The column.] The columns are 32 pixels apart. Dividing by 32 is a shift by 5 places. That is why we chose 32.

You did the same in #ch("stop"): from a pixel to a cell. In games you need this all the time.

== Take one out

Each lane has three bits. #raw("g_column_bits") gives the right one, and #raw("^") flips it. 7 becomes 5, and there is a hole. The kernel draws it from the next frame on. We do not have to tell anybody.

== The program

#whole-code("0x0031_hits")

== How it works

#strong[A burst for free.] The shot gets four times as wide for 6 frames, and stands still. It looks like a small explosion, and it needs no picture. Nobody can shoot in this time. So a hit costs you a tenth of a second.

#strong[The points.] The higher the lane, the more points: 10, 20, 30. It is harder to hit the ones at the top.

#strong[A second check.] #raw("if (g_lanes[g_lane] & enemy)") asks if there really is somebody. Without this, a touch at the very edge could remove an enemy that is not there. With #raw("^") it would even come #strong[back]!

#strong[All gone?] #raw("g_swarm_count") goes down with each hit. At 0 comes a new swarm.

== Run it

#terminal("> .\\book\\build_chapter.ps1 49 -Run")

Make a hole in the middle, and then shoot through it.

#large-shots("ch49", [One is gone, and the next shot is on its way.], [Hit! The shot bursts into a flash.], [Big holes in the swarm. Now there is a way through.])

== Break it on purpose

In #raw("TakeEnemy"), remove the line #raw("--g_swarm_count;");.

=== What happened

At first everything looks right. But the swarm does not get faster. You hit the last one, and then you are alone in an empty sky, forever. The program still believes in 18 enemies.

One number is used in two places here, for the speed and for the end of the wave. If it is wrong, two things are wrong that seem to have nothing to do with each other.

== Hack it

The points of the lanes 1 to 6 are in a table. 90 for everybody!

#hack(64384, ("$FB80  30 30 20 20 10 10",), ("$FB80  90 90 90 90 90 90",), "> .\\book\\build_chapter.ps1 49 -At 0xB80 -Old \"30 30 20 20 10 10\" -New \"90 90 90 90 90 90\" -Run")

#every-step("0x0031_hits")

== What you learned

- The TIA says that there was a touch. The program finds out who it was.
- Taking away again and again is a division.
- #raw("^") flips one bit, and the enemy is gone.
- Check before you flip.

#your-turn

#task[Work it out][
The shot is 37 pixels to the right of the first column. Which column is it? Add the 8 pixels of #raw("COLUMN_ROOM") first.
]

#task[An arrow of steel][
Let the shot fly on after a hit, so it can hit a whole column. You only have to remove one line.
]

#task[How many points?][
How many points are in one whole swarm?
]

== Review

+ Why does the TIA not know which enemy was hit?
+ How does the program find the lane?
+ What does #raw("^") do here?
+ Why is the distance between the columns 32?

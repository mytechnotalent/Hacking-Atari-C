// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("runner", "Four directions, four numbers", (
  [store a direction as a number from 0 to 3],
  [move with two small tables],
  [mirror a sprite with one bit],
  [explain why the kernel works one line ahead],
))

#shots("ch36", [The runner is in the maze.], [Out on one side, and back in on the other.], [Right through the walls. They do not stop anybody yet.])

The vault is open. This week you go in, and you run right through the walls. The walls come next week: one thing at a time.

== Pushed once, runs on

In Star Catch, the catcher stopped when you let go. In a maze, that is no fun: your thumb would hurt after one minute. So the runner keeps on running. The joystick only changes the direction.

#keep[For this the program must #strong[remember] the direction. It is a number:]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Number]], [#strong[Direction]], [#strong[Name]], [0], [up], [#raw("GO_UP")], [1], [right], [#raw("GO_RIGHT")], [2], [down], [#raw("GO_DOWN")], [3], [left], [#raw("GO_LEFT")])

They go around like the hands of a clock. Next week this order will be very useful.

== Tables in place of questions

#keep[What is a step to the left? Column - 1, row + 0. You could write four times #raw("if");. Two small tables are better:]

#plain-text(("g_step_xs[] = {0, 1, 0, 255};", "g_step_ys[] = {255, 0, 1, 0};",))

#keep[And one step in #strong[any] direction is just two lines:]

#plain-text(("g_walk_x += g_step_xs[g_walk_way];", "g_walk_y += g_step_ys[g_walk_way];",))

== One function for all

#raw("MazeWalk") does not know who is walking. It takes what is in #raw("g_walk_x"), #raw("g_walk_y") and #raw("g_walk_way");. The runner puts its numbers there, calls the function, and takes them back. In four weeks the guards will do the same, with the same code.

== The program

#whole-code("0x0024_runner")

== How it works

#strong[The joystick.] #raw("RunnerReadStick") asks four times, once for each direction. The table #raw("g_stick_bits") has the bit for each one. If nothing is pressed, nothing changes, so the runner runs on.

#strong[Left and right.] There is only one picture, and it looks to the right. The TIA can mirror a sprite: write 8 to #raw("REFP0");. That saves 8 bytes for each picture.

#strong[The kernel works ahead.] The left edge of the picture is only a few cycles after the start of a line. There is no time to find the picture of the runner and to write three walls. So the kernel finds the picture in the line #strong[before], keeps it in the register A, and only writes it down at the start of the next line: #raw("sta GRP0"), 3 cycles.

#strong[Rows and pictures.] #raw("row - g_runner_y") is the row inside the picture. Is it 0 to 7? Then the runner is here. If the runner is further down, the result is below 0, so it is a very big number for a byte. So one single question is enough for both cases.

== Run it

#terminal("> .\\book\\build_chapter.ps1 36 -Run")

Push once in each direction. Run out on the left. You come back on the right.

#large-shots("ch36", [The runner is in the maze.], [Out on one side, and back in on the other.], [Right through the walls. They do not stop anybody yet.])

== Break it on purpose

In #raw("RunnerUpdate"), remove the two lines with #raw("if (g_walk_y > LOWEST)"). Then run down.

=== What happened

The runner leaves the maze at the bottom, and is gone. You wait. After three seconds it comes back in at the top. Where was it? The row is a byte, and it went on counting: 81, 82, 83, up to 255, and then 0. The kernel only draws the rows 0 to 87. The runner has run through more than a hundred rows that do not exist.

To the side, #raw("MazeWalk") takes care of the edge. Up and down, somebody else has to do it.

== Hack it

A step to the right is 1. Make it 2:

#hack(63414, ("$F7B6  01",), ("$F7B6  02",), "> .\\book\\build_chapter.ps1 36 -At 0x7B6 -Old \"01\" -New \"02\" -Run")

To the right you now run twice as fast as to the left.

#every-step("0x0024_runner")

== What you learned

- A direction can be a number from 0 to 3.
- Two tables turn a direction into a step.
- One function can move everybody.
- The TIA can mirror a sprite.
- A kernel gets things ready one line before.

#your-turn

#task[Which way?][
#raw("g_walk_way") is 2. Which numbers do the two tables give?
]

#task[Fast shoes][
Let the runner go two pixels in each step, in all four directions. Only two tables change.
]

#task[A slant][
How could the tables look if there were also the four slanted directions? How many numbers would each one have?
]

== Review

+ Why does the runner go on when you let go of the joystick?
+ What does 255 do in the tables?
+ Which register mirrors sprite 0?
+ Why is there only one picture for left and right?

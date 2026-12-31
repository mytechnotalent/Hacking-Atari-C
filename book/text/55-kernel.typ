// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("kernel", "76 cycles, and not one more", (
  [say what a sprite is and how the TIA places it],
  [explain why the kernel is not written in C],
  [call a function in assembly from C],
  [tell the kernel what it should draw],
))

#shot("ch55.png", width: 70%)[A room, the keeper, a key and two shots.]

== The things that move

#keep[The TIA has five small objects that can stand anywhere in a line. You have met all of them. In this game each one gets a job:]

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Object]], [#strong[How many]], [#strong[In our game]], [Player, a #word[sprite]], [2], [The keeper, and one item or enemy], [Missile], [2], [The blast of the horn, and the spit of the eel], [Ball], [1], [The extra wall that closes one side of a room])

You know how it works: a sprite is 8 pixels wide, and the TIA gets #strong[one byte] for it: the row that is on this line. So the program must give it a new byte in every row.

== Why C loses

In each row the program must set three bytes of walls, two bytes of sprites and two missiles. And everything must be in the TIA before the beam comes to that place. One line is 76 cycles.

Last week our C needed 36 cycles for the walls alone. There is no time for the rest. The compiler is good, but it does not know the beam.

So we do what professionals do, also today: #strong[write 90 percent in C, and the tiny part that must be fast in assembly.] The drawing loop of an Atari game is called the #word[kernel];. Ours is in #raw("kernel.s"), and in this game it is the only file in assembly.

#box-of("Is that cheating?", blue)[
No. Operating systems, games and the software in cars are made in this way. It is important to know where the fast part must be, and to keep it small.
]

== Two functions

For C, the kernel is only two more words:

#listing("0x0037_kernel/kernel.h", from: 27, to: 27)

How does the compiler find them? A function #raw("KernelDraw") in C has the name #raw("_KernelDraw") in assembly. cc65 always puts a line in front. #raw(".export") makes a name visible for others, and #raw(".import") asks for a name from others:

#listing("0x0037_kernel/kernel.s", from: 25, to: 34)

== The contract

#keep[The C code and the kernel share some variables. C writes them before the picture, and the kernel only reads them. This is like a letter: you put in what you want, and the kernel draws it.]

#table(columns: (1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Variable]], [#strong[What it says]], [#raw("g_room_first")], [Which walls], [#raw("g_keeper_x"), #raw("g_keeper_y")], [Where the keeper stands], [#raw("g_keeper_art")], [The picture of the keeper], [#raw("g_item_shown_x"), #raw("g_item_shown_y")], [Where the second sprite stands], [#raw("g_item_shown_art")], [Where its picture begins in the table #raw("g_item_art")], [#raw("g_shot_xs"), #raw("g_shot_ys")], [Where both shots are], [#raw("g_item_held"), #raw("g_item_floor_color")], [Which item to show in the floor, and its color])

From now on you can forget how the picture is made. You change some boxes, and the screen changes. In our program the function #raw("SetScene") fills in the letter:

#listing("0x0037_kernel/main.c", from: 26, to: 36)

#raw("ITEM_KEY << 3") is 3 times 8: each picture has 8 bytes, so the key begins at place 24.

== Rows of two lines

Even in assembly 76 cycles are not enough for everything. So the kernel does the same as in your other games: one #word[row] is #strong[two] lines. In the first line it changes the walls and shows the sprites. In the second it does the shots and works out the next sprites. So the screen has 96 rows for us, and #raw("y") goes from 0 to 95.

#shot("scanline.svg", width: 90%)[One line of the TV: 68 clocks of darkness, then 160 pixels.]

== Where is x?

You have seen this in #ch("place");. You cannot tell the TIA: put the sprite at column 76. There is only #raw("RESP0"), which means: put it #strong[here, where the beam is now];. So the kernel must wait for the right moment:

#listing("0x0037_kernel/kernel.s", from: 100, to: 115)

The loop #raw("PlaceSprite_Divide") takes 5 cycles for each round. In this time the beam moves 15 pixels. So the program subtracts 15 from the column until nothing is left. The more rounds, the further the beam has moved. The rest is at most 14 pixels, and #raw("HMP0") moves the sprite by a few pixels to the left or right.

It is one of the most beautiful tricks of the Atari. Go through it once more, slowly.

== The numbers behind the lines

Many lines in #raw("kernel.s") have a number in the comment, such as #raw("(cycle 22, before 28)"). It is the cycle at which this line is done, and the last moment at which it would still be right. Somebody has counted all of them by hand. If you add one step in the wrong place, a wall gets a hole.

You find all lines of the kernel below, one by one.

== The program

#whole-code("0x0037_kernel")

== Run it

#terminal("> .\\book\\build_chapter.ps1 55 -Run")

You see the keeper, a key of brass and two small dashes. The yellow dash is the blast. It has the color of the keeper, because missile 0 always shares its color with player 0. The other one has the color of the key, for the same reason.

#shot("ch55.png", width: 80%)[A room, the keeper, a key and two shots.]

== Break it on purpose

Change #raw("g_item_shown_art = ITEM_KEY << 3;") to #raw("ITEM_KEY * 8 + 4");. Then the picture starts in the middle of the key.

Then open #raw("kernel.s"), and find the line #raw("and #7") in #raw("_KernelDraw");. Write five lines with #raw("nop") in front of it. #raw("nop") means #emph[no operation]: do nothing for 2 cycles.

=== What happened

The frame check stops the build: frames with 263 lines. Ten cycles of doing nothing were too many. One row did not fit into its two lines any more, the next #raw("WSYNC") came too late, and it waited for a whole extra line.

This is what the numbers in the comments are for.

== Hack it

The size of the keeper is #raw("20");. The last three bits choose the width, and 5 means #emph[twice as wide]:

#hack(61552, ("$F070  A9 20     lda #$20",), ("$F070  A9 25     lda #$25",), "> .\\book\\build_chapter.ps1 55 -At 0x070 -Old \"A9 20\" -New \"A9 25\" -Run")

A wide keeper. The program still believes that the keeper is 8 pixels wide. Remember that in two weeks, when the walls come.

#every-step("0x0037_kernel")

== What you learned

- The TIA has two sprites, two missiles and a ball. It knows only the current line.
- The drawing loop is called the kernel. It is in assembly, because every cycle counts.
- C and assembly share functions and variables. In assembly their names begin with #raw("_");.
- To draw something, you only change the variables that the kernel reads.
- A sprite is placed by waiting for the beam.

#your-turn

#task[Fill in the letter][
What must you write into which variables to show the foghorn (number 1) at column 20 and row 30?
]

#task[Rounds][
How many rounds does the loop #raw("PlaceSprite_Divide") make for column 47? Subtract 15 until you are below 0, and count.
]

#task[The falling key][
Let the key fall slowly from the top to the bottom, again and again.
]

#task[Your own hero][
Draw a robot, a cat or yourself in 8 times 8 squares, and put it into #raw("g_keeper_art");.
]

== Review

+ How wide is a sprite?
+ Why is the kernel written in assembly?
+ What is the name of the C function #raw("KernelDraw") in assembly?
+ How many lines has one row of our kernel?
+ What does writing to #raw("RESP0") do?

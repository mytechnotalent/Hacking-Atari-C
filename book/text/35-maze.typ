// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("maze", "Eleven lines of bytes become walls", (
  [draw a maze on squared paper and turn it into bytes],
  [explain what a cell is],
  [say why the right half costs nothing],
  [show another part of a table with one number],
))

#shots("ch35", [The title of your second game.], [The first vault. Nobody is inside yet.])

Your second game is called #strong[Vault Chase];. You are in a vault full of coins, two guards are after you, and every now and then a coin turns the hunters into the hunted.

== The plan

- Run through the maze. You cannot go through walls.
- There is always one coin. Take it, and the next one appears somewhere else.
- The ninth and last coin of a level is a diamond.
- A guard catches you: one life is gone.
- Two coins of each level are magic. Take one, and the guards are afraid. Now #strong[you] catch #strong[them];.

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Week]], [#strong[What comes in]], [35], [The maze], [36], [The runner], [37], [Walls that stop you], [38], [Coins], [39], [A guard who strolls around], [40], [A guard who hunts you], [41], [Two guards, with one sprite], [42], [Magic coins], [43], [Six mazes and levels: the finished game])

You take a lot with you from Star Catch: the title, the score, the sounds, the main loop. Good programmers do not start from zero.

== Squared paper

The maze has 20 cells side by side and 11 lines. A #word[cell] is a square of the paper: a wall or open.

#keep[You only draw the left half. The TIA mirrors it, so the right half comes for free:]

#plain-text(("##########", "#.........", "#.#.#.#.##", "#.....#...", "#.#.#.#.##", "....#.....        the tunnel", "#.#.#.#.##", "#.........", "#.#.#.#.##", "#.....#...", "##########",))

Each sign is two bits of the playfield, so 8 pixels. That is exactly as wide as a sprite. This is no accident: the runner must fit through.

== From paper to bytes

#keep[You did this in #ch("blocks"): #raw("PF0") has the first two cells, #raw("PF1") the next four, and #raw("PF2") the last four. Take the line #raw("#.#.#.#.##"):]

#table(columns: (auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Place]], [#strong[Cells]], [#strong[Bits]], [#strong[Byte]], [#raw("PF0")], [#raw("#.")], [backwards, only four bits], [#raw("0x30")], [#raw("PF1")], [#raw("#.#.")], [#raw("1100 1100")], [#raw("0xCC")], [#raw("PF2")], [#raw("#.##")], [backwards: #raw("1111 0011")], [#raw("0xF3")])

Three bytes for one line, 33 bytes for a whole maze. Six mazes will fit into 198 bytes.

== The program

#whole-code("0x0023_maze")

== How it works

#strong[The kernel is smaller now.] There are no lanes any more. In each second scanline the kernel writes #raw("PF0"), #raw("PF1") and #raw("PF2"), and all three must be there before the beam comes. X counts the rows, and Y is the line of the maze. #raw("and #7") is 0 in every eighth row, and then Y goes to the next line.

#strong[Where does the maze begin?] #raw("g_maze_first") is the first line in the table. Today it is 0. In #ch("vault-chase") one single number will switch to another maze.

#strong[New times.] This maze is a little higher than the sky of Star Catch. So #raw("frame.c") gives less time to the dark parts.

== Run it

#terminal("> .\\book\\build_chapter.ps1 35 -Run")

Compare the screen with the drawing above, line by line.

#large-shots("ch35", [The title of your second game.], [The first vault. Nobody is inside yet.])

== Break it on purpose

In #raw("maze.c"), change #raw("PLAYFIELD_MODE") from #raw("0x01") to #raw("0x00");.

=== What happened

The right half is not mirrored any more. It is the left half once more. In the middle, two pieces meet that do not fit, and the tunnel on the right is a wall. One bit in one register decides this.

== Hack it

#raw("84") is blue. Turn the vault red:

#hack(61966, ("$F20E  A9 84     lda #$84",), ("$F20E  A9 44     lda #$44",), "> .\\book\\build_chapter.ps1 35 -At 0x20E -Old \"A9 84\" -New \"A9 44\" -Run")

#every-step("0x0023_maze")

== What you learned

- A maze is a table of bits.
- One cell is as wide as a sprite.
- The TIA mirrors the left half, if you want.
- One number says where a maze begins in the table.

#your-turn

#task[Close the tunnel][
Close the tunnel at both sides, and paint the walls green. Which byte is it?
]

#task[From paper to bytes][
Write the line #raw("#...##...#") as three bytes.
]

#task[Count][
How many bytes would a maze need if the right half was not a mirror?
]

== Review

+ How many cells does the maze have side by side?
+ Which half of the maze is in the tables?
+ Why is a cell exactly 8 pixels wide?
+ How many bytes does one line need?

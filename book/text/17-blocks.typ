// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("blocks", "Twenty bits for half a line", (
  [say what the playfield is],
  [turn a row of blocks into three bytes],
  [draw walls from tables in the ROM],
  [explain what the mirror does],
))

#shot("ch17.png", width: 70%)[Walls, and maybe a face.]

A maze needs walls. This week you draw with big blocks.

== Twenty blocks

The TIA has a pattern of blocks for each line, the #word[playfield];. It has 20 bits for the left half of the line. Each bit is a block that is 4 pixels wide.

The right half has no bits of its own. The TIA draws the left half again, either the same or as a mirror image. We take the mirror. Bit 0 of #raw("TIA.ctrlpf") switches it on.

#shot("playfield.svg", width: 90%)[Three registers, and three different directions.]

#keep[The 20 bits are in three places, and their order is, let us say, historic:]

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Register]], [#strong[Bits]], [#strong[Direction]], [#raw("TIA.pf0")], [only 4, bit 4 to bit 7], [backwards], [#raw("TIA.pf1")], [8], [normal: bit 7 is at the left], [#raw("TIA.pf2")], [8], [backwards: bit 0 is at the left])

Nobody planned this for you. It saved a few wires in the chip.

== From a drawing to bytes

#keep[Take the row with the mouth: an outer wall, and the lower lip. As blocks it looks like this:]

#plain-text(("#... ....#### ########", "pf0  pf1      pf2",))

- #raw("pf0"): only the first block is on. Backwards, that is bit 4, so #raw("0x10");.
- #raw("pf1"): the last four blocks are on: #raw("00001111"), so #raw("0x0F");.
- #raw("pf2"): all eight blocks are on: #raw("0xFF");.

Look for these three numbers in the tables. They are all at place 8, because the tables count the rows from 0.

== The program

Three tables hold the walls: one for each register, with a byte for each of the 11 rows. Each row is 16 scanlines high.

#whole-code("0x0011_walls")

== How it works

#raw("DrawRow") waits for a new line. Then it stores the three bytes of its row, as fast as it can, because the beam is already on its way. After that it only waits for the other 15 lines. The playfield stays as it is until somebody changes it.

#raw("DrawWalls") goes through all rows, and at the end it clears the three registers. Else the last row would go on down to the edge of the screen.

== Run it

#terminal("> .\\book\\build_chapter.ps1 17 -Run")

#shot("ch17.png", width: 80%)[Walls, and maybe a face.]

== Break it on purpose

Remove the line #raw("TIA.ctrlpf = MIRROR;");.

#box-of("Stop and predict", blue)[
What happens to the right half?
]

=== What happened

The left half is #strong[repeated], not mirrored. The outer wall of the right side is now in the middle of the screen, and the mouth is broken. For a skyline this can be nice. For a maze we want the mirror.

== Hack it

The eyes are in the table #raw("g_pf1");. Give the face sleepy eyes: take away the uppermost row of them:

#hack(61710, ("$F10E  18",), ("$F10E  00",), "> .\\book\\build_chapter.ps1 17 -At 0x10E -Old \"18\" -New \"00\" -Run")

#every-step("0x0011_walls")

== What you learned

- The playfield has 20 blocks for half a line, in three registers.
- PF0 and PF2 are backwards, and PF1 is normal.
- The right half is a copy or a mirror image.
- A drawing becomes a table, and a small loop draws it.

#your-turn

#task[Three bytes][
Which bytes make this row? #raw("##.. ##....## ........")
]

#task[A door][
Open the outer wall at the left and the right side, in row 5. A tunnel for a maze!
]

#task[A picture of your own][
Draw a picture with 11 rows and 20 blocks on squared paper. Turn it into the three tables.
]

== Review

+ How wide is one block of the playfield?
+ Which register has only four bits?
+ Which bit of #raw("TIA.pf2") is at the left?
+ Why does #raw("DrawWalls") clear the registers at the end?

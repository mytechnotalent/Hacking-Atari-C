// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("ship", "A new game begins with one small ship", (
  [plan the third game],
  [say which files you can use again],
  [find a sprite in a kernel that counts rows],
  [explain what happens below the last row],
))

#shots("ch44", [A ship, the ground, and a sky without enemies.], [The left edge.], [The right edge.])

The third game is a space shooter: #strong[Sky Swarm];. Eighteen creatures march across the sky, come lower and lower, and drop bombs. You have one ship and one button.

== The plan

- The ship flies to the left and to the right, at the bottom.
- The button shoots. Only one shot can be in the air.
- The swarm marches sideways. At the edge it comes down, and it turns around.
- The fewer there are, the faster they get.
- If one of them reaches the ground, the game is over.
- Now and then a red saucer flies across the top. It is worth a lot.

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Week]], [#strong[What comes in]], [44], [The ship], [45], [The shot], [46], [One enemy], [47], [The whole swarm, 18 at once], [48], [The march], [49], [Hits and points], [50], [Bombs], [51], [Three lives], [52], [The saucer], [53], [Waves: the finished game])

== What you already have

Count the files that are nearly the same as in your other games: #raw("frame.c"), #raw("banner.s"), #raw("text.c"), #raw("score.c"), #raw("sound.c"), #raw("random.c"), #raw("screen.c");. Only words, colors and sounds are different. So a new game does not start with an empty page. It starts in the middle.

New are the kernel and the ship.

== A kernel that counts rows

#keep[Star Catch had lanes, Vault Chase had lines of a maze. Here the sky is free. So the kernel only counts rows, 0 to 87, two scanlines each. In every row it asks: is the ship here?]

#plain-text(("row - SHIP_Y        is it 0 to 7?", "yes: take this row of the picture", "no:  take 0, which is empty",))

The ship is always in the rows 80 to 87. Below them the ground begins.

== The program

#whole-code("0x002c_ship")

== How it works

#strong[The ground costs nothing.] It is not a playfield. After the last row, the kernel makes the #strong[background] green for a few lines, and then black again. The simplest solution is often the best one.

#strong[One row ahead.] You know this from #ch("runner");. The picture for the next row is worked out in this one, and it waits in #raw("line");.

#strong[ShipUpdate] is old and good: the joystick, and two edges. You could write it in your sleep by now.

== Run it

#terminal("> .\\book\\build_chapter.ps1 44 -Run")

Fly to both edges. The button does nothing yet.

#large-shots("ch44", [A ship, the ground, and a sky without enemies.], [The left edge.], [The right edge.])

== Break it on purpose

In #raw("kernel.s"), write 84 in place of 80 in the line of #raw("SHIP_Y");.

=== What happened

Only the tip of the ship looks out of the ground. The kernel draws 88 rows, 0 to 87. From row 84 on, there are only four rows left, and the ship has eight. The rest is simply never drawn.

== Hack it

#raw("9C") is the light blue of the ship:

#hack(61682, ("$F0F2  A9 9C     lda #$9c",), ("$F0F2  A9 46     lda #$46",), "> .\\book\\build_chapter.ps1 44 -At 0x0F2 -Old \"A9 9C\" -New \"A9 46\" -Run")

A red ship looks faster. It is not, but it looks like it.

#every-step("0x002c_ship")

== What you learned

- A new game begins with the files of the old ones.
- A kernel for a free sky counts rows.
- The ground can be the color of the background.
- What lies below the last row is not drawn.

#your-turn

#task[How high?][
How many scanlines high is the ship? And how high is the whole sky?
]

#task[A rocket][
Draw a rocket in place of the ship. It is line 11 of the big table in #raw("art.c");. In this game the #strong[top] row comes first.
]

#task[Which files?][
Which file must you change if the title should have another word?
]

== Review

+ How many rows does the sky have?
+ Why is the ship still there in the next frame, although nobody has drawn it "for ever"?
+ How is the ground made?
+ Which files are nearly the same in all your games?

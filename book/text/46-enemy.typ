// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("enemy", "First one, then eighteen", (
  [divide a kernel into parts],
  [place a sprite between two rows],
  [keep the number of rows right],
  [begin with one before you build many],
))

#shots("ch46", [A moth. It does not know yet what is coming.], [The shot is on its way.], [The shot flies on, and the moth does not care. Not yet.])

Eighteen enemies are the goal. A good programmer builds #strong[one] first. If one works, eighteen are only a loop.

== Three parts

#keep[The picture of the sky now has three parts:]

#table(columns: (auto, 1fr, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Part]], [#strong[What it does]], [#strong[Rows]], [The gap], [Nothing but the shot], [#raw("g_sky_gap") and one more], [The enemy], [Places the sprite, moves it, draws it], [6], [The ground part], [The ship, up to row 87], [the rest])

All three parts begin each row with #raw("RowTop");. So the shot flies through all of them, and nobody has to think about it.

If the gap is bigger, the enemy is lower. This is how the swarm will come down later: only one number changes.

== Six rows for four

#keep[The picture of an enemy has 8 lines, so 4 rows. Why does it need 6?]

+ In the first row, the sprite is placed.
+ In the second row, it gets its fine move.
+ Only then can it be drawn.

You cannot place a sprite and draw it in the same line. The time that placing takes #strong[is] the way of the beam.

== The program

#whole-code("0x002e_enemy")

== How it works

#strong[Two lines of the picture in one row.] An enemy is more finely drawn than the ship: each scanline has its own line of the picture. #raw("RowTop") writes the first one, which was ready in #raw("KERNEL_PICTURE");. Then #raw("DrawEnemy") writes the second one, and gets the next one ready.

#strong[The rows must be right.] X counts all rows. The last part runs until X is 88. So the picture always has the same height, no matter how big the gap is.

#strong[The enemy] only flies to the right, and begins again at the left. That is enough for a test.

== Run it

#terminal("> .\\book\\build_chapter.ps1 46 -Run")

Shoot at it. The shot flies right through. That is right for now.

#large-shots("ch46", [A moth. It does not know yet what is coming.], [The shot is on its way.], [The shot flies on, and the moth does not care. Not yet.])

== Break it on purpose

In #raw("SwarmInit"), write #raw("g_sky_gap = 100;");.

=== What happened

#plain-text(("FAILED holding button, 119 of 120 frames are wrong, such as 774.00 lines.",))

The gap alone is longer than the whole sky. When the last part begins, X is already more than 88. It waits for exactly 88, and so it counts on: up to 255, then 0, and then up to 88. This picture has 774 lines in place of 262, and the television loses it.

Remember: a loop that waits for #strong[exactly] one number must be sure that this number still comes.

== Hack it

The gap is 20, #raw("14");. Let the enemy fly low:

#hack(62995, ("$F613  A9 14     lda #$14",), ("$F613  A9 32     lda #$32",), "> .\\book\\build_chapter.ps1 46 -At 0x613 -Old \"A9 14\" -New \"A9 32\" -Run")

#every-step("0x002e_enemy")

== What you learned

- Build one before you build many.
- A kernel can have parts, one below the other.
- Placing a sprite takes a line of its own.
- The number of rows must always be the same.

#your-turn

#task[Count][
The gap is 20. In which row does the first line of the enemy appear? Remember the two rows for placing it.
]

#task[The other way][
Let the enemy fly to the left.
]

#task[Why not in C?][
Why is #raw("DrawEnemy") in the file #raw("kernel.s") and not in #raw("swarm.c")?
]

== Review

+ Which three parts does the sky have?
+ Why does an enemy need two rows more than its picture?
+ What does every row begin with?
+ How do you move the enemy down?

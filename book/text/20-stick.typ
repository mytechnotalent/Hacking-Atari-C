// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("stick", "Four wires and four bits", (
  [read the four directions of the joystick],
  [explain why a pushed direction is a 0],
  [move a sprite in all four directions],
  [stop it at the edges of the screen],
))

#shots("ch20", [In the middle, before you touch the joystick.], [The joystick was pushed to the right.], [Then up. Go wherever you like.])

Until now you only watched. This week you take the joystick, and the face goes where #strong[you] want.

== Four wires

#keep[The joystick has four switches, one for each direction. The RIOT puts them into one byte, #raw("RIOT.swcha"):]

#table(columns: (auto, auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Bit]], [#strong[7]], [#strong[6]], [#strong[5]], [#strong[4]], [Direction], [right], [left], [down], [up], [Mask], [#raw("0x80")], [#raw("0x40")], [#raw("0x20")], [#raw("0x10")])

The other four bits belong to the second joystick.

#keep[And now the strange part: a bit is #strong[0 while the stick is pushed], and 1 while nobody touches it. So the question #emph[is it pushed to the left?] needs a #raw("!"):]

#plain-text(("if (!(RIOT.swcha & JOY_LEFT))",))

Read it from the inside. Keep only bit 6. Is the result 0? Then yes, it is pushed. You know masks from #ch("bits"), and here is why you learned them.

#box-of("Look deeper", gray)[
Why upside down? A pushed joystick connects the wire with the ground, and that means 0. With nobody there, a small resistor pulls the wire up to 1. It was the cheapest way to build it.
]

== The program

#whole-code("0x0014_joystick")

== How it works

#raw("MoveSideways") asks two questions for each direction: is it pushed, #strong[and] is there still room? #raw("&& g_x") is short for \_and g\_x is not 0\_. Without it, 0 would become 255.

#raw("MoveUpDown") does the same with #raw("g_y");. This is the number of lines above the sprite. A smaller number is higher on the screen, so #strong[up] makes it smaller.

The four questions are independent. If you push left and up at the same time, both are true, and the face goes diagonally. You did not write a single line for that!

== Run it

#terminal("> .\\book\\build_chapter.ps1 20 -Run")

The arrow keys of your keyboard are the joystick.

#large-shots("ch20", [In the middle, before you touch the joystick.], [The joystick was pushed to the right.], [Then up. Go wherever you like.])

== Look inside

#keep[Start the program with a held direction. #raw("-Hold L") holds the joystick to the left:]

#terminal("> .\\book\\build_chapter.ps1 20 -Step -Hold L")

== Break it on purpose

Remove one pair of brackets: #raw("if (!RIOT.swcha & JOY_LEFT && g_x)")

=== What happened

It builds without a message, but the face does not go to the left any more. C does the #raw("!") first, before the #raw("&");. #raw("!RIOT.swcha") is 0, because the byte is not 0. And #raw("0 & JOY_LEFT") is 0, so the answer is always no.

#box-of("Remember", blue)[
Put brackets around #raw("&") and #raw("|"), always. They cost nothing.
]

== Hack it

The mask for left is #raw("40"), and the mask for right is #raw("80");. Exchange the first one, and the face has a mind of its own:

#hack(61657, ("$F0D9  29 40     and #$40",), ("$F0D9  29 80     and #$80",), "> .\\book\\build_chapter.ps1 20 -At 0x0D9 -Old \"29 40\" -New \"29 80\" -Run")

Now #emph[right] means right #strong[and] left at the same time, so the face stands still. And #emph[left] does nothing at all.

#every-step("0x0014_joystick")

== What you learned

- #raw("RIOT.swcha") has the four directions in its upper four bits.
- A pushed direction is a 0.
- Before you move, ask if there is room.
- Put brackets around a mask.

#your-turn

#task[Which direction?][
What does the player do if the joystick byte is #raw("0x7F"), #raw("0xEF"), #raw("0xFF") or #raw("0xAF")?
]

#task[Twice as fast][
Let the face go two pixels in each frame to the left and to the right. Be careful at the edges!
]

#task[Around the world][
When the face leaves the screen at the left, it should come back at the right, and the other way round.
]

== Review

+ Which bits belong to the first joystick?
+ What is the value of these bits when nobody touches it?
+ Why does #emph[up] make #raw("g_y") smaller?
+ What does #raw("&& g_x") do?

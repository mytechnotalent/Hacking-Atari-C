// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("sprite", "Eight pixels in one byte", (
  [turn a drawing with 8 times 8 pixels into eight bytes],
  [draw a sprite row by row],
  [say what the TIA calls a player],
  [change the size and the color of a sprite],
))

#shot("ch18.png", width: 70%)[Eight bytes with a smile.]

Blocks are good for walls. But a hero made of blocks looks like a wall. This week you draw a fine little picture.

== Two little pictures

The TIA has two small pictures that can stand anywhere in a line. Each one is 8 pixels wide. We call such a picture a #word[sprite];. The TIA calls it a #word[player], because in the first games it was the player.

#keep[One byte is one row of the sprite. A 1 is a pixel, and a 0 is a hole:]

#align(center, dots(0x3C, 0x7E, 0xDB, 0xFF, 0xFF, 0xDB, 0x66, 0x3C))

Read the first row: two empty squares, four full ones, two empty ones. That is #raw("00111100"), so #raw("0x3C");.

#keep[These are the registers for the first sprite:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Name]], [#strong[What it does]], [#raw("TIA.grp0")], [The 8 pixels that are drawn now], [#raw("TIA.colup0")], [The color], [#raw("TIA.nusiz0")], [The size: 0 is normal, 5 is double, 7 is four times as wide], [#raw("TIA.resp0")], [Puts the sprite to the place where the beam is #strong[now]])

The second sprite has the same registers with a 1 at the end.

== The program

#whole-code("0x0012_sprite")

== How it works

The TIA knows only one line. So you do the same as with the rainbow: wait for a line, and put the next byte into #raw("TIA.grp0");. Each byte stays for eight lines, because the sprite is four times as wide, and small pixels would look strange. After the last row we store a 0. Else the last row would go on to the bottom of the screen.

#raw("Skip") is a small helper: it lets some lines go by.

And why does the sprite stand at the left? There is no register for the column! You can only say #emph[here], while the beam is running. In #raw("main"), we wait for a new line and say #emph[here] at once. So it lands at the left edge. Next week we do that better.

== Run it

#terminal("> .\\book\\build_chapter.ps1 18 -Run")

#shot("ch18.png", width: 80%)[Eight bytes with a smile.]

== Break it on purpose

Remove the last line of #raw("DrawSprite"), the one with #raw("TIA.grp0 = 0;");.

=== What happened

The chin gets a long, long beard. The last row, #raw("0x3C"), is drawn again and again, down to the end of the picture. And in the next frame the beard is also above the head. The TIA does not forget. It draws what it has, until you give it something else.

== Hack it

The face is a table, #raw("g_art");. The mouth is in the rows 5 and 6. Turn the smile into a straight line:

#hack(61730, ("$F122  DB 66",), ("$F122  FF 42",), "> .\\book\\build_chapter.ps1 18 -At 0x122 -Old \"DB 66\" -New \"FF 42\" -Run")

The two rows lie next to each other in the table, so you can change both at once.

#every-step("0x0012_sprite")

== What you learned

- A sprite is 8 pixels wide. One byte is one row.
- The TIA has two of them, and calls them players.
- You draw a sprite row by row, while the beam goes down.
- After the last row, clear the sprite.
- There is no register for the column.

#your-turn

#task[Read a sprite][
Draw these eight bytes on squared paper: #raw("18 3C 7E FF 18 18 18 18");. What is it?
]

#task[A heart][
Draw a red heart.
]

#task[Twice as wide][
Make the sprite double as wide, not four times. How many lines should each row have now, if the pixels should be nearly square? One pixel is about 1.8 times as wide as a line is high.
]

== Review

+ How many sprites does the TIA have?
+ Which byte draws a full row?
+ Why is the sprite cleared after the last row?
+ What does #raw("TIA.resp0 = 0;") do?

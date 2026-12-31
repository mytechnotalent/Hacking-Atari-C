// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("sizes", "Two boxes for one number", (
  [pick the right type for a number],
  [take a big number apart into two bytes],
  [explain how a byte can hold a number below zero],
  [say what a second byte costs],
))

A byte ends at 255. But a player can have 5,000 points, and it can be 3 degrees below zero. This week you learn other kinds of boxes.

== Three kinds of boxes

#keep[A box for a number has a #word[type];. The type says how big the box is, and how to read the bits in it:]

#table(columns: (auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Type]], [#strong[Bytes]], [#strong[Smallest]], [#strong[Biggest]], [#raw("unsigned char")], [1], [0], [255], [#raw("signed char")], [1], [\-128], [127], [#raw("unsigned int")], [2], [0], [65,535])

#raw("int") comes from #emph[integer], a whole number.

== Two bytes

#raw("g_big") is 300 at the end. How does this fit into two bytes? The upper byte counts how many times 256 fits, and the lower byte is the rest: 300 is 1 times 256, plus 44.

#keep[The program takes the number apart:]

- #raw("g_low = g_big;") cuts off the upper byte. 44 is left.
- #raw("g_high = g_big >> 8;") moves all bits eight places to the right. Now the upper byte stands at the bottom. The sign #raw(">>") is explained in #ch("bits");.

== Below zero

#raw("g_cold") is 2, and we take 5 away. As an #raw("unsigned char") the result would be 253. As a #raw("signed char") it is -3. #strong[The bits are the same.] The type only says how you want to read them.

The trick is that -3 is the number that gives 0 when you add 3. And 253 + 3 is 256, which wraps around to 0. So the chip needs no extra steps for numbers below zero.

== The program

#whole-code("0x0006_sizes")

== Run it

#see(6, "pc!=f04b", (
  (154, "g_big", 44),
  (155, "g_big[1]", 1),
  (156, "g_low", 44),
  (157, "g_high", 1),
  (158, "g_cold", 253),
))

#raw("g_big") needs two boxes. The lower byte #raw("2C") comes first, and then the upper byte #raw("01");. All chips of this family store big numbers in this order, with the small end first. Remember it for the day when you look for a score in a game.

The debugger shows #raw("FD") for #raw("g_cold"), which is 253. It does not know that you want to read it as -3.

#shot("end/0x0006_sizes.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== Which one should you take?

On the Atari the answer is nearly always #raw("unsigned char");. The chip can only add one byte at a time. Look at the steps for #raw("g_big += 50;") near the end of this chapter: it adds the lower byte, and then it must care for the upper one. A number with two bytes needs twice the RAM, and about twice the time.

#box-of("Remember", blue)[
Use #raw("unsigned char") until you have a good reason for something else. None of the four games in this course has a single #raw("int");.
]

And how do they count 9,999 points? You will see in #ch("score");. There is a nice trick.

== Break it on purpose

Turn #raw("static unsigned int g_big;") into #raw("static unsigned char g_big;");. What will be in the boxes?

=== What happened

#raw("g_low") is still 44. But #raw("g_high") is 0. The upper byte has gone, because the box has no place for it any more. There was no message.

So the compiler finds wrong #strong[names];. Wrong #strong[sizes] you must find yourself.

== Hack it

It is too warm. Change the 2 degrees to 4 degrees below zero. As a byte this is 256 - 4 = 252, or #raw("FC"):

#hack(61502, ("$F03E  A9 02     lda #$02",), ("$F03E  A9 FC     lda #$fc",), "> .\\book\\build_chapter.ps1 6 -At 0x03E -Old \"A9 02\" -New \"A9 FC\" -Run")

At the end there is #raw("F7") in the box: 247, or 9 degrees below zero.

#every-step("0x0006_sizes")

== What you learned

- A type says how big a box is, and how to read its bits.
- #raw("unsigned int") has two bytes, with the lower one first.
- #raw("signed char") can be below zero.
- #raw("unsigned char") is the best choice on the Atari.
- The compiler does not warn you when a number does not fit.

#your-turn

#task[Which type?][
Which type would you take for: the lives of a player, a temperature in winter, points up to 9,999, the column of a sprite from 0 to 159?
]

#task[Apart][
Which two bytes are in the RAM for 1,000, and in which order?
]

#task[Coins][
A player has 200 coins, finds 100, and pays 20. Change the program with #raw("g_big");. Which numbers are in #raw("g_low") and #raw("g_high")?
]

== Review

+ How many bytes has an #raw("unsigned int")?
+ What does #raw("x >> 8") give you, if #raw("x") has two bytes?
+ Which byte is -1?
+ Why do we avoid #raw("int") on the Atari?

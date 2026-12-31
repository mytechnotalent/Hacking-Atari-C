// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("banner", "The best trick of the old masters", (
  [explain how two sprites can show six digits],
  [say what nusiz0 can do besides the size],
  [read an address as two bytes],
  [use the banner like a tool],
))

#shot("ch22.png", width: 70%)[Six digits, and the TIA has only two sprites.]

A score of 9,999 needs four digits. But there are only two sprites! This week you see one of the most clever tricks of the Atari. All great games of that time used it.

#box-of("Remember", blue)[
This is the hardest page of the whole course. You do not have to understand each cycle. Read it, admire it, and use it as a tool. From next week on you just write words.
]

== Three copies

The TIA can draw a sprite three times in the same line. This is one of the numbers for #raw("NUSIZ0"): 3 means #emph[three copies, close together];. The copies are 16 pixels apart, so there is a gap of 8 pixels between them.

#keep[Now put the second sprite into the gaps:]

#plain-text(("sprite 0:  A   A   A", "sprite 1:    B   B   B", "line:      A B A B A B",))

Six places without a gap! But all A are the same, and all B are the same.

== Change it between two copies

You know the answer already: #strong[change it while the beam draws.] After the beam has drawn the first A, store the next picture for the A, before the beam comes to the second one. The beam needs 16 pixels from A to A. That is 5 cycles, and one store takes 3. So the time is enough for exactly one store after the other, without a pause.

The TIA helps with a small waiting room. With #raw("VDELP0") on, a new byte for sprite 0 waits until sprite 1 gets its next byte. So one store changes two things at the same moment.

All six bytes must be ready before it begins. The chip has only three registers. So the fourth byte waits in the RAM, and two bytes are already in the waiting rooms. It fits by a hair.

== Where is the letter?

For each of the six places, the program needs the #strong[address] of a picture. An address has two bytes: the low one, and the high one. A box with an address in it is a #word[pointer]: it points at something.

#raw("g_banner") has room for six pointers, so 12 bytes. The low byte comes first:

#listing("0x0016_banner/main.c", from: 38, to: 46)

- The low byte is #raw("g_digit << 3");. You know this from last week. It is only so simple because the font begins at an address that ends with #raw("00");.
- #raw("(unsigned)g_font >> 8") is the high byte of the address of the font. The word in brackets says: read this address as a number.

256 bytes with the same high byte are called a #word[page];. Reading over the end of a page costs one more cycle, and here nobody can pay for it. That is why the font has its place at the beginning of a page.

== The program

#whole-code("0x0016_banner")

== Run it

#terminal("> .\\book\\build_chapter.ps1 22 -Run")

#shot("ch22.png", width: 80%)[Six digits, and the TIA has only two sprites.]

== Break it on purpose

In #raw("main.c"), remove the line #raw("TIA.colup1 = COLOR_DIGITS;");.

=== What happened

Only 0, 2 and 4 are left. The other three are there, too, but they are black on black. Now you can #strong[see] which sprite draws which place.

== Hack it

The loop in #raw("WriteDigits") ends when #raw("g_digit") is 6. Let it end at 4:

#hack(61679, ("$F0EF  C9 06     cmp #$06",), ("$F0EF  C9 04     cmp #$04",), "> .\\book\\build_chapter.ps1 22 -At 0x0EF -Old \"C9 06\" -New \"C9 04\" -Run")

Only the digits 0 to 3 are written. The last two pointers are never filled, so they are still 0. They point at the address 0. There is no picture, but the registers of the TIA. So you see garbage at these two places. A pointer that nobody has filled is a famous mistake in C, too.

#every-step("0x0016_banner")

== What you learned

- One sprite can have three copies in a line.
- Two sprites with three copies make six places.
- The picture of a sprite can change between two copies.
- A pointer is an address in two bytes, with the low one first.
- #raw("BannerPlace"), #raw("BannerDraw") and #raw("BannerDrawTall") are your new tools.

#your-turn

#task[Low and high][
The font is at the address #raw("$F000");. What are the two bytes for the digit 3?
]

#task[Backwards][
Write the digits as 543210.
]

#task[Why not eight?][
Could two sprites show eight letters in the same way? Give a reason.
]

== Review

+ What does the value 3 in #raw("NUSIZ0") do?
+ What is a pointer?
+ How many bytes does the banner need for its six pointers?
+ Why is this part written in assembly?

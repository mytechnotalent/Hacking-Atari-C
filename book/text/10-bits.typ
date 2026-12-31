// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("bits", "Reach into a byte and move one switch", (
  [set, clear and test one bit],
  [say what a mask is],
  [multiply and divide by 2, 4 and 8 with shifts],
  [tell #raw("&") from #raw("&&")],
))

A backpack can hold a key and a lamp. You could take one byte for each thing. But 128 bytes are not many, and a yes or a no needs only one #strong[bit];. So eight things fit into one byte. This week you learn to move a single switch.

== The signs for bits

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Sign]], [#strong[Name]], [#strong[What it does with each bit]], [#raw("&")], [and], [1 if both bits are 1], [#raw("|")], [or], [1 if at least one bit is 1], [#raw("^")], [exclusive or], [1 if the bits are different], [#raw("~")], [not], [0 becomes 1, and 1 becomes 0], [#raw("<<")], [shift left], [Moves all bits to the left], [#raw(">>")], [shift right], [Moves all bits to the right])

#box-of("Watch out", red)[
#raw("&") and #raw("&&") are not the same. #raw("&&") asks about two whole numbers and answers with 0 or 1. #raw("&") works on all eight pairs of bits, one by one.
]

== Masks

A number that picks bits is called a #word[mask];. Think of the tape that a painter puts on a wall: it protects some parts and leaves others open. #raw("HAS_KEY") is #raw("0x01"), so it picks bit 0. #raw("HAS_LAMP") is #raw("0x08"), so it picks bit 3.

#keep[#strong[Put something in] with #raw("|");. Where the mask has a 1, the result is 1:]

#plain-text(("  00000001    the key is in the backpack", "| 00001000    HAS_LAMP", "  00001001    both are in it",))

#keep[#strong[Look] with #raw("&");. Where the mask has a 0, the result is 0:]

#plain-text(("  00001001    both are in it", "& 00001000    HAS_LAMP", "  00001000    not 0, so the lamp is there",))

#keep[#strong[Take something out] with #raw("&") and #raw("~");. First #raw("~") turns the mask around, and then #raw("&") keeps all the others:]

#plain-text(("  00001001    both are in it", "& 11111110    ~HAS_KEY", "  00001000    only the lamp is left",))

#strong[Flip] bits with #raw("^");. Where the mask has a 1, the bit changes. With #raw("0xFF") all eight change.

== Shifts

#keep[In our own numbers you multiply by ten when you move all digits one place to the left: 42 becomes 420. In binary you multiply by #strong[two];.]

- #raw("5 << 2") moves two places: 5 becomes 10, then 20. It is 5 times 4.
- #raw("20 >> 1") moves one place to the right: 20 becomes 10. It is 20 divided by 2.

The bits that fall over the edge are lost. This is the fastest way to multiply and divide on the 6507.

== The program

#whole-code("0x000a_bits")

== Run it

#see(10, "pc!=f047", (
  (154, "g_things", 8),
  (155, "g_lamp", 8),
  (156, "g_key", 0),
  (157, "g_left", 20),
  (158, "g_right", 245),
))

Follow the first box: 0, then 1, then 9, then 8. The key went in, the lamp went in, and the key went out. #raw("g_lamp") is 8, not 1! It is #emph[not 0], and that is all that an #raw("if") wants to know.

#raw("g_right") was 10, which is #raw("00001010");. After the flip it is #raw("11110101"), so 245.

#shot("end/0x000a_bits.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== Break it on purpose

Forget the #raw("~"), and write #raw("g_things &= HAS_KEY;");.

=== What happened

Now the #strong[lamp] is gone, and the key is still there. The mask was not turned around, so #raw("&") kept the key and threw everything else away. There is no message. Such a mistake is easy to make, and it is hard to see. When a thing in your game disappears, look for a missing #raw("~");.

== Hack it

#raw("29") is the step #raw("and"), and the byte behind it is the mask. In the line for the key, change the mask to #raw("08"):

#hack(61492, ("$F034  29 01     and #$01",), ("$F034  29 08     and #$08",), "> .\\book\\build_chapter.ps1 10 -At 0x034 -Old \"29 01\" -New \"29 08\" -Run")

The backpack has only the lamp in it. But the program looks at the wrong switch, and believes that you have the key. #raw("g_key") is 8.

#every-step("0x000a_bits")

== What you learned

- #raw("|") switches bits on, #raw("& ~") switches them off, #raw("&") looks, #raw("^") flips.
- A mask is a number that picks bits.
- #raw("<< 1") is times 2, and #raw(">> 1") is divided by 2.
- One byte has room for eight answers.

#your-turn

#task[On paper][
Work these out in binary: #raw("0x3C & 0x0F"), #raw("0x3C | 0x81"), #raw("0xFF ^ 0x3C"), #raw("5 << 3"), #raw("100 >> 2")
]

#task[A map][
Add a third thing: the map, in bit 2. Put all three into the backpack, and take only the lamp out.
]

#task[Count the ones][
Write a loop that counts how many bits of #raw("0xB6") are 1. Look at bit 0, shift to the right, and repeat until nothing is left.
]

== Review

+ How do you keep only the lower four bits of #raw("x")?
+ How do you switch on bit 7 and leave the others alone?
+ What is #raw("x << 4"), as a multiplication?
+ What is the difference between #raw("&") and #raw("&&")?

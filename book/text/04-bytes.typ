// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("bytes", "Eight switches in a row", (
  [read a binary number],
  [say why a byte ends at 255],
  [turn hex numbers into normal ones],
  [find a number in the debugger again],
))

You put a 25 into a box, and the debugger showed #raw("19");. Is it broken? No. It counts in another way, and this week you learn how.

== Two digits are enough

You count with ten digits, because you have ten fingers. A chip has no fingers. It has wires, and a wire has a voltage or it has none. So a chip has only two digits: 1 and 0.

One such digit is a #word[bit];. Eight bits together are a #word[byte];.

#keep[In our numbers each place is worth ten times as much as the one to its right: 1, 10, 100. With two digits each place is worth #strong[twice] as much:]

#table(columns: (auto, auto, auto, auto, auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[128]], [#strong[64]], [#strong[32]], [#strong[16]], [#strong[8]], [#strong[4]], [#strong[2]], [#strong[1]], [0], [0], [1], [0], [1], [0], [1], [0])

To read the number, add the places that have a 1: 32 + 8 + 2 = 42. Counting with two digits is called #word[binary];.

The bits have numbers, too. The one at the right is #emph[bit 0], and the one at the left is #emph[bit 7];.

== The biggest byte

If all eight switches are on, you get 128 + 64 + 32 + 16 + 8 + 4 + 2 + 1 = 255. That is the biggest number that fits into a byte. With 0 there are 256 different ones.

== Hex: sixteen digits

#keep[Binary numbers are long, and it is easy to lose your place. So programmers write bytes with the #word[hex] digits, which count to sixteen:]

#table(columns: (auto, auto, auto, auto, auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Decimal]], [#strong[0 to 9]], [#strong[10]], [#strong[11]], [#strong[12]], [#strong[13]], [#strong[14]], [#strong[15]], [Hex], [0 to 9], [A], [B], [C], [D], [E], [F])

#keep[Why sixteen? Because four bits have exactly 16 possible values. So one hex digit is always four bits, and a byte is always two hex digits:]

#plain-text(("0010 1010", "   2    A     ->  2A",))

The left digit counts sixteens, the right one counts ones: 2 times 16, plus 10, is 42.

In C a hex number begins with #raw("0x");. So #raw("0x2A") and #raw("42") are the same number. Stella writes #raw("$2A"), and so do most books about the Atari. In the RAM of the debugger, all numbers are hex, without any sign in front of them.

== The program

#whole-code("0x0004_bytes")

== Run it

#see(4, "pc!=f02c", (
  (154, "g_normal", 42),
  (155, "g_hex", 42),
  (156, "g_biggest", 255),
  (157, "g_one_bit", 128),
))

Compare the last two columns of the table. And look at the first two rows: 42 and #raw("0x2A") are the same byte. The compiler does not care how you write a number. Use the form that is easier to read: 42 for an amount, and #raw("0x2A") when you think of the bits.

#raw("0x80") is a special one. It is 128, so only bit 7 is a 1. You will meet it again and again.

#shot("end/0x0004_bytes.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== Break it on purpose

Write #raw("g_biggest = 256;");. This is one more than a byte can hold.

#box-of("Stop and predict", blue)[
What will be in the box? Think of the counter of an old car that shows 99999, and then drives one more mile.
]

=== What happened

There is no message at all, and the box holds 0! The number 256 needs nine bits. The box has eight, so the ninth one falls away. This is called #word[wrapping around], and the next chapter needs it.

#box-of("Remember", blue)[
C believes that you know what you are doing. It does not protect you from numbers that are too big.
]

== Hack it

You can read the bytes of a cartridge now, because they are hex numbers. Put #raw("FF") where the 42 was:

#hack(61466, ("$F01A  A9 2A     lda #$2a",), ("$F01A  A9 FF     lda #$ff",), "> .\\book\\build_chapter.ps1 4 -At 0x01A -Old \"A9 2A\" -New \"A9 FF\" -Run")

Look at the first two boxes in the debugger. You have changed one byte, but #strong[both] boxes show #raw("FF")! Why? For the compiler #raw("42") and #raw("0x2A") are the same number. So it loads the number only once, and stores it two times. Here you have the proof that hex is only another way to write.

#every-step("0x0004_bytes")

== What you learned

- A bit is 0 or 1. Eight bits are a byte.
- A byte goes from 0 to 255.
- One hex digit is four bits. C writes hex numbers with #raw("0x");.
- The debugger shows all numbers as hex numbers.
- A number that is too big wraps around, without a message.

#your-turn

#task[Fill the table][
#keep[Turn each number into the two other forms, without a calculator.]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Decimal]], [#strong[Binary]], [#strong[Hex]], [12], [], [], [], [#raw("11000011")], [], [], [], [#raw("0x64")], [200], [], [])
]

#task[Read the bits][
Without adding: which of these are odd? Which are 128 or more? #raw("00110100"), #raw("10000001"), #raw("01111111"), #raw("11111110")
]

#task[Hundred][
Write 100 as a hex number into the program, and put it into #raw("g_hex");. Which two signs does the debugger show?
]

== Review

+ How much is #raw("0x2A")? Show how you got it.
+ Why does a byte end at 255?
+ How many hex digits has a byte?
+ What does the debugger show for the number 16?

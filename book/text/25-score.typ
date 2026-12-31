// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("score", "Two digits in one byte", (
  [say why a normal number is bad for a score],
  [read a decimal byte such as 0x25],
  [add points with a carry],
  [notice the moment in which a button goes down],
))

#shots("ch25", [No press yet.], [One press, 25 points.], [Five presses, 125 points.], [Twelve presses. 300 is a decimal number, right from the memory.])

You have 125 points. How do you get the digits 1, 2 and 5 out of the number 125? You divide by 10, again and again. But one division takes 578 cycles, as you know from #ch("compiler");. There is a much better way.

== A hex number that looks decimal

Look at the byte #raw("0x25");. As a number it is 37. But its two #strong[halves] are 2 and 5. So we just agree: this means twenty-five. Each half of the byte is one decimal digit. This is called #word[BCD], #emph[binary coded decimal];.

#raw("TextDigits(0x25)") writes both digits with one shift and one mask. No division!

There is one problem. #raw("0x25 + 0x08") is #raw("0x2D"), and there is no digit D. It should be #raw("0x33");. The 6507 knows about this. It has a #strong[decimal mode]: after the step #raw("sed"), it adds the halves as digits. #raw("0x25 + 0x08") is then #raw("0x33");. The step #raw("cld") switches it off again.

C does not know decimal mode, so #raw("decimal.s") has a tiny function for it. It is only six steps long.

== Four digits

One byte has two digits, so it ends at 99. For four digits we take two bytes. #raw("g_score[0]") has the last two digits, and #raw("g_score[1]") has the first two.

When the last two digits go over 99, they wrap around to 0. How do we notice it? With a trick:

#listing("0x0019_score/score.c", from: 28, to: 37)

If the new number is #strong[smaller] than the old one, it has wrapped around. 80 + 25 is 5, and 5 is less than 80. Then one hundred more goes to the other byte.

And at 9,999? #raw("AddHundred") keeps the number at 99 99. A score that jumps from 9,999 to 0 is a sad thing.

== Once for each press

Your finger is on the button for maybe 10 frames. Without care you would get the points 10 times. So the program remembers how the button was in the frame #strong[before]:

#listing("0x0019_score/main.c", from: 41, to: 46)

Points come only if the button is down now #strong[and] was up before. This moment is called an #word[edge];.

== The program

#whole-code("0x0019_score")

== Run it

#terminal("> .\\book\\build_chapter.ps1 25 -Run")

#large-shots("ch25", [No press yet.], [One press, 25 points.], [Five presses, 125 points.], [Twelve presses. 300 is a decimal number, right from the memory.])

== Look inside

Start it with #raw("-Step");. Type #raw("run"), press the button four times, and press the key below Esc to get back into the debugger. #raw("g_score") shows #raw("00"), and the box behind it shows #raw("01"): 100 points. You can read decimal bytes directly. In the debugger that is a great help.

== Break it on purpose

In #raw("CheckButton"), remove the line #raw("g_button = button;");.

=== What happened

#raw("g_button") stays 0 forever. The program believes that the button was always pressed before. So there is never an edge, and there are never any points.

== Hack it

You want 99 points for one press? In a decimal byte that is simply #raw("99"):

#hack(61813, ("$F175  A9 25     lda #$25",), ("$F175  A9 99     lda #$99",), "> .\\book\\build_chapter.ps1 25 -At 0x175 -Old \"A9 25\" -New \"A9 99\" -Run")

And with #raw("A9 0A")? That is not a decimal byte at all. Try it, and you see what decimal mode does with nonsense.

#every-step("0x0019_score")

== What you learned

- In BCD each half of a byte is one digit.
- Decimal mode adds such bytes in the right way.
- If a sum is smaller than before, it has wrapped around.
- An edge is the moment in which something changes.

#your-turn

#task[Add in decimal][
What are these sums in decimal mode, and which ones go over the edge? #raw("0x19 + 0x01"), #raw("0x99 + 0x01"), #raw("0x45 + 0x55")
]

#task[No edge][
Let the points come as long as the button is held. How long does it take to 9,999?
]

#task[How many bytes?][
How many bytes do you need for a score up to 999,999?
]

== Review

+ Which number does the BCD byte #raw("0x47") stand for?
+ Why do we not divide by 10?
+ How does #raw("ScoreAdd") notice that it needs one hundred more?
+ What is an edge?

// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("text", "HELLO ATARI", (
  [write a word with numbers],
  [add a word to the program],
  [use the loop with #raw("do") and #raw("while")],
  [explain why small functions are good],
))

#shot("ch23.png", width: 70%)[Your Atari can speak.]

Last week you built the machine. This week you write with it. At the end you change the text to your own name, if the letters are there.

== Letters are numbers

#keep[The font has more pictures now: after the ten digits come a space and fifteen letters. Each one has a number:]

#table(columns: (auto, auto, auto, auto, auto, auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[0 to 9]], [#strong[10]], [#strong[11]], [#strong[12]], [#strong[13]], [#strong[14]], [#strong[15]], [#strong[16]], [#strong[17]], [digits], [space], [N], [S], [T], [A], [R], [C], [H])

#table(columns: (auto, auto, auto, auto, auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[18]], [#strong[19]], [#strong[20]], [#strong[21]], [#strong[22]], [#strong[23]], [#strong[24]], [#strong[25]], [F], [I], [E], [G], [M], [O], [V], [L])

Why only these? They are the letters that our games need, and each one costs 8 bytes. A whole alphabet would be 208 bytes. A cartridge has only 4,096, and we rather use them for the game.

HELLO is 17, 20, 25, 25, 23. A line has six places, so we put a space in front: 10, 17, 20, 25, 25, 23.

== A module for text

#keep[#raw("text.c") has three functions, and each one uses the one before:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Function]], [#strong[What it does]], [#raw("TextLetter(17)")], [Puts one letter into the next place], [#raw("TextDigits(0x25)")], [Puts two digits into the next two places], [#raw("TextWord(TEXT_HELLO)")], [Puts a whole word into the banner])

#raw("TextDigits") is clever: the left half of #raw("0x25") is a 2, and the right half is a 5. With a shift and a mask it gets both digits. In two weeks you will see why this is so useful.

== A loop that asks at the end

#listing("0x0017_text/text.c", from: 34, to: 40)

#raw("do") and #raw("while") make a loop that asks #strong[after] each round. So it always runs at least once. Take it if you know that there is something to do. It saves the first question.

#raw("word") is a parameter, and still the function changes it. That is allowed. It is a copy that belongs to the function.

== The program

#whole-code("0x0017_text")

#raw("main.c") draws two words. Between them it gives the sprites a new color. That works because the first word is already on the glass.

== Run it

#terminal("> .\\book\\build_chapter.ps1 23 -Run")

#shot("ch23.png", width: 80%)[Your Atari can speak.]

== Break it on purpose

In the table, write 9 numbers for HELLO in place of 6, for example with three spaces more at the front.

=== What happened

The first line ends with HE, and the second one says LLO AT. #raw("TEXT_ATARI") is still 12, but now there is something else at place 12. The constant says at which #strong[place of the table] the word begins. So the table and the constants must fit together. A computer does not see a mistake there. A comment behind each line helps #strong[you] to see it.

== Hack it

The words are data in the ROM. The second word begins at place 12 with a space, an A and a T: #raw("0A"), #raw("0E") and #raw("0D");. No header knows the table, but the debugger does: #raw("g_words");. Change three letters:

#hack(62263, ("$F337  0A 0E 0D",), ("$F337  0C 0E 12",), "> .\\book\\build_chapter.ps1 23 -At 0x337 -Old \"0A 0E 0D\" -New \"0C 0E 12\" -Run")

Look up the numbers in the table of the letters. Can you read the new word before you start the program?

#every-step("0x0017_text")

== What you learned

- A letter is a number, and a word is a table of numbers.
- Small functions build on each other.
- #raw("do") and #raw("while") ask at the end of each round.
- One line of text has six places.

#your-turn

#task[Read it][
Which word is 10, 18, 19, 15, 20, 10?
]

#task[Your name][
Write a name with at most six letters. Use only the letters of the font.
]

#task[Why a space?][
HELLO has five letters and stands a bit to the right. Why can it not stand exactly in the middle?
]

== Review

+ How many bytes does one letter need?
+ When does a loop with #raw("do") ask its question?
+ What does #raw("TEXT_ATARI") count?
+ Which two halves does #raw("TextDigits") use?

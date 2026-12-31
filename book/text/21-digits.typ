// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("digits", "Choose a picture with a number", (
  [find the right eight bytes for a digit],
  [explain why the bottom row comes first],
  [count seconds with the frames],
))

#shots("ch21", [After two seconds.], [After five seconds.], [After the 9, it begins again with the 0.])

A game needs points, lives and levels. So it must be able to write numbers. This week you show one digit. It counts the seconds.

== Ten pictures in a row

The TIA has no letters and no digits. For it, a 7 is only a little picture. So somebody has to draw all ten digits, 8 rows for each. Such a set of pictures is called a #word[font];.

All ten lie in one table, one behind the other. The 0 has the places 0 to 7, the 1 has 8 to 15, the 2 has 16 to 23. Where does digit number 5 begin? At 5 times 8.

#keep[Times 8 is a shift by 3 places, and that is very fast:]

#plain-text(("g_place = (g_digit << 3) + DIGIT_ROWS;",))

And why the #raw("+ DIGIT_ROWS")? In our table the #strong[bottom row comes first];. So the loop begins behind the last row and counts down. The chip likes to count down to 0, and next week a much faster drawing program will need it like this.

== The table

The font is in a file of its own, #raw("font.s");. This is assembly, but there is only data in it. #raw(".byte") means: put these bytes here. The segment with the name #raw("STARTUP") comes first in the cartridge, and we need this next week.

C does not know what is in #raw("font.s");. So #raw("main.c") announces the table with #raw("extern");.

== The program

#whole-code("0x0015_digits")

== How it works

#raw("Count") waits for one second. One second has 60 frames, so it sets #raw("g_wait") to 59 and counts down. While #raw("g_wait") is not 0, the function ends early, with #raw("return");. After the 9 comes the 0 again.

You will meet this pattern everywhere: #strong[a counter that goes down once in each frame];. It can hold a door open, make a hero blink, or end a song.

== Run it

#terminal("> .\\book\\build_chapter.ps1 21 -Run")

Take a watch. Is the program right? An Atari makes 59.94 frames in a second, not quite 60. After one hour it is about three and a half seconds late.

#large-shots("ch21", [After two seconds.], [After five seconds.], [After the 9, it begins again with the 0.])

== Break it on purpose

Write 11 in place of 10 in #raw("if (g_digit == 10)").

=== What happened

After the 9 there comes a strange picture, or nothing at all. The program looks for digit number 10, which does not exist. It reads the bytes #strong[behind] the table and draws them. They are code, or something else that lies there. Pictures full of garbage nearly always mean this: a wrong place in a table.

== Hack it

Make the program four times as fast. 59 is #raw("3B"):

#hack(61708, ("$F10C  A9 3B     lda #$3b",), ("$F10C  A9 0E     lda #$0e",), "> .\\book\\build_chapter.ps1 21 -At 0x10C -Old \"A9 3B\" -New \"A9 0E\" -Run")

#raw("0E") is 14, so each digit now stays for 15 frames, a quarter of a second.

#every-step("0x0015_digits")

== What you learned

- A font is a table of little pictures.
- Picture number n begins at n times the number of its rows.
- A shift by 3 is times 8.
- A counter that goes down in each frame measures time.

#your-turn

#task[Where is it?][
At which places of the table are the rows of the 7? Which one is its top row?
]

#task[Countdown][
Let the digits run backwards: 9, 8, 7 and so on, and after the 0 the 9 again.
]

#task[Half a second][
What must you change so that each digit stays for half a second?
]

== Review

+ What is a font?
+ Why is #raw("g_digit << 3") better than #raw("g_digit * 8")?
+ Why does a wrong number show garbage?

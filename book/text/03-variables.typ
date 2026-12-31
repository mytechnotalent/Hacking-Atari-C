// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("variables", "A name is easier than a number", (
  [say what a variable is and where it lives],
  [read a line such as #raw("static unsigned char g_lives;")],
  [copy one variable into another],
  [name the registers A, X and Y],
))

A game must remember things: the lives, the coins, the place of the hero. This week you learn how a program remembers.

== A box with a name

The RAM is a row of 128 boxes. Each box holds one byte. Each box has a number, its #word[address];. The first one is box #raw("$80"), and the last one is box #raw("$FF");.

You could say: put 3 into box 154. But who remembers what box 154 is for? In C you give the box a name. A box with a name is a #word[variable];. The compiler picks an address for it.

#keep[Read #raw("static unsigned char g_lives;") from right to left:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Word]], [#strong[Meaning]], [#raw("g_lives")], [The name. We begin the names of such variables with #raw("g_")], [#raw("char")], [The box is one byte big], [#raw("unsigned")], [The number is never below 0], [#raw("static")], [Only this file uses the variable])

#raw("char") comes from #emph[character], because one letter fits into one byte. For us it is just the word for "one byte".

== The sign = is an order

In math, #raw("=") says that two sides are equal. In C it is an order: #emph[take what stands at the right, and put it into the box at the left];.

The right side can be another box. #raw("g_before = g_coins;") reads the coins and puts #strong[the same number] into the other box. It is a copy. The coins keep their number.

== The program

#whole-code("0x0003_variables")

== Run it

#see(3, "pc!=f02c", (
  (154, "g_lives", 3),
  (155, "g_coins", 25),
  (156, "g_before", 10),
))

Look at #raw("g_before");. It holds 10, but #raw("g_coins") is 25 now. When line #raw("g_before = g_coins;") ran, there were 10 coins. What happened to the coins later does not change the copy.

#box-of("Remember", blue)[
A variable is not a rule. It is a box. It keeps its number until somebody puts in another one.
]

#shot("end/0x0003_variables.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== The workbench of the chip

#keep[The 6507 cannot move a number from box to box directly. It takes the number in its hand first. It has three hands, the #word[registers]:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Register]], [#strong[What the compiler uses it for]], [#strong[A]], [Nearly all math, and all copying], [#strong[X] and #strong[Y]], [Counting, and picking from tables])

#keep[So a copy such as #raw("g_before = g_coins;") needs two steps:]

#plain-text(("lda g_coins      put the coins into A", "sta g_before     put A into the box g_before",))

#raw("lda") is short for #emph[load A], and #raw("sta") for #emph[store A];.

Now look at this line in the debugger, or in the black boxes near the end of this chapter. There is only the second step! The line above it has just put 10 into the coins, so the 10 is still in A. The compiler saw this, and left the first step out. It does such things all the time, and #ch("compiler") is about that. You do not have to write them. But whoever hacks a game must be able to read them.

== Break it on purpose

#keep[Write #raw("g_coinz") in the last line, with a wrong letter:]

#plain-text(("main.c:21: Error: Undeclared identifier 'g_coinz'",))

=== What happened

An #emph[identifier] is a name, and #emph[undeclared] means: nobody told me about it. You must introduce every variable before you use it. That is a little work, but look what you get for it: the compiler finds your typing mistakes.

== Hack it

You have 3 lives. Would you like 99? The number stands behind a load step again:

#hack(61466, ("$F01A  A9 03     lda #$03",), ("$F01A  A9 63     lda #$63",), "> .\\book\\build_chapter.ps1 3 -At 0x01A -Old \"A9 03\" -New \"A9 63\" -Run")

This is how people have cheated in games since there are games. In #ch("star-catch") you will do the same with a real one.

#every-step("0x0003_variables")

== What you learned

- A variable is a box in the RAM with a name.
- #raw("=") takes the right side and puts it into the left side.
- A copy does not change when the original changes.
- The chip moves numbers with its registers A, X and Y.
- #emph[Undeclared identifier] nearly always means a typing mistake.

#your-turn

#task[On paper][
#keep[What is in the boxes after each line? At the start both are 0.]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Line]], [#strong[#raw("g_a")]], [#strong[#raw("g_b")]], [#raw("g_a = 5;")], [], [], [#raw("g_b = g_a;")], [], [], [#raw("g_a = 9;")], [], [], [#raw("g_a = g_b;")], [], [])
]

#task[Keys][
Add a variable #raw("g_keys") with 7 keys. Where in the RAM does it lie?
]

#task[Swap][
Put 10 into #raw("g_coins") and 25 into #raw("g_before");. Now make both change places. It does not work with only two boxes. Why not?
]

== Review

+ What is a variable?
+ What does #raw("unsigned char") mean?
+ What is the difference between #raw("=") in math and in C?
+ What does #raw("lda") do?

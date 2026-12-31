// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("tables", "A row of boxes, and one number that picks", (
  [make a table and read from it],
  [say what #raw("const") changes],
  [walk through a table with a loop],
  [explain why writing past the end is dangerous],
))

A game has five levels, and each level has some coins. Five variables? Then you could not say "the next one" in a loop. This week you put many numbers under one name.

== A row of boxes

#plain-text(("static const unsigned char g_coins[LEVEL_COUNT] = {3, 5, 4, 9, 7};",))

#keep[A #word[table] is a row of boxes with one name. Other books call it an #emph[array];. The number in the brackets says how many boxes there are. They have places, and #strong[the first place is 0]:]

#table(columns: (auto, auto, auto, auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Place]], [#strong[0]], [#strong[1]], [#strong[2]], [#strong[3]], [#strong[4]], [Coins], [3], [5], [4], [9], [7])

#raw("g_coins[3]") is 9. The number in the brackets is called the #word[index];. And here is the important part: #strong[the index can be a variable.] #raw("g_coins[g_level]") means: the coins of the level that we are in.

== ROM or RAM?

The word #raw("const") means: this never changes. For us it means even more. The linker puts such a table into the #strong[ROM];. There we have 4,096 bytes. In the RAM we have 128.

#raw("g_found") has no #raw("const"), because the player changes it. So it lies in the RAM, and it takes five bytes there.

#box-of("Remember", blue)[
If a table never changes, it gets a #raw("const");.
]

== The program

This program walks through all levels. In each one, the player finds all coins except one. It also adds all coins, and it looks for the level with the most.

#whole-code("0x000b_tables")

How do you find the biggest number? You do it as with a pile of cards. Take a card, compare it with the best one so far, and keep the better one. After the last card you have the best of all.

== Run it

#see(11, "pc!=f024||*g_level!=5", (
  (154, "g_found", 2),
  (155, "g_found[1]", 4),
  (156, "g_found[2]", 3),
  (157, "g_found[3]", 8),
  (158, "g_found[4]", 6),
  (159, "g_level", 5),
  (160, "g_all", 28),
  (161, "g_most", 9),
))

This program comes past the address #raw("f024") in every round of its loop. So the command also waits until #raw("g_level") is 5. In the debugger, #raw("||") means "or", and #raw("*g_level") is the number in the box #raw("g_level");.

The table #raw("g_found") lies in five boxes in a row, from #raw("$9A") to #raw("$9E");. And right behind it lies #raw("g_level");. Remember that!

#shot("end/0x000b_tables.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== What the chip does

#keep[The 6507 has the perfect step for tables:]

#plain-text(("ldy g_level      the index goes into Y", "lda g_coins,y    take the byte at g_coins plus Y",))

The register Y is made for this. But it has only one byte, so the index ends at 255. Tables with up to 256 bytes are fast.

== Break it on purpose

Write #raw("g_level <= LEVEL_COUNT") in place of #raw("g_level != LEVEL_COUNT");. The loop does six rounds now, from 0 to 5. But the table has only the places 0 to 4.

=== What happened

#keep[It builds without a message. But look at the RAM:]

#table(columns: (auto, auto, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Variable]], [#strong[Right]], [#strong[Now]], [#raw("g_level")], [5], [255], [#raw("g_all")], [28], [27], [#raw("g_most")], [9], [255])

In the sixth round the program reads #raw("g_coins[5]");. This place does not exist. So it takes the byte that happens to lie behind the table, and here it is 255. Then it #strong[writes] to #raw("g_found[5]");. This place does not exist either. Another variable lives there: #raw("g_level"), the counter of the loop itself!

#box-of("Watch out", red)[
C does not check the index. A program that writes past the end of a table destroys something else, and you see the damage at a very different place. Many of the famous security holes of the world are exactly this mistake.
]

== Hack it

A table in the ROM is the best place for a hacker. There are no steps to understand, only data. Give level 2 a treasure of 99 coins:

#hack(61594, ("$F09A  04",), ("$F09A  63",), "> .\\book\\build_chapter.ps1 11 -At 0x09A -Old \"04\" -New \"63\" -Run")

#raw("g_found[2]") is 98 now, and #raw("g_most") is 99.

#every-step("0x000b_tables")

== What you learned

- A table is a row of boxes with one name.
- The first place has the number 0. A table with 5 numbers ends at 4.
- #raw("const") puts a table into the ROM.
- The index can be a variable, and a loop can walk through the table.
- C never checks if the index is too big.

#your-turn

#task[Pick a number][
The table #raw("t") is #raw("{5, 10, 15, 20}") and #raw("i") is 1. What are #raw("t[i]"), #raw("t[i + 2]"), #raw("t[i] + 2") and #raw("t[0]")?
]

#task[Find the bug][
#keep[This should add five numbers. What is wrong?]

#plain-text(("for (i = 1; i <= 5; ++i)", "    sum += t[i];",))
]

#task[The poor level][
Find the level with the #strong[fewest] coins. Tip: which number must you start with?
]

== Review

+ Which index has the last number of a table with 12 numbers?
+ Where does the linker put a #raw("const") table?
+ Why should a table have at most 256 bytes on this machine?
+ What happens if you write to #raw("t[8]"), but the table has 8 places?

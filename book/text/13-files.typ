// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("files", "A drawer for everything that belongs together", (
  [split a program into two C files],
  [write a header],
  [tell the messages of the compiler from those of the linker],
  [say what #raw("static") hides],
))

The last game of this course has twelve C files. In one single file you would search all day. This week you put things into drawers.

== Three files

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[File]], [#strong[What is in it]], [#raw("player.c")], [Everything that the player can do. Such a file is a #word[module]], [#raw("player.h")], [A list of what others may use from #raw("player.c");. This is the #word[header]], [#raw("main.c")], [The program. It uses the player])

A header is like the menu of a restaurant. It tells you what you can order. How the kitchen makes it, you do not see, and you do not have to.

#listing("0x000d_files/player.h", from: 13, to: 25)

There are two new things in it. #raw("extern") means: this variable lives in another file, but you may use it. And a line such as #raw("void PlayerInit(void);") has a #raw(";") in place of the brackets. It is only the announcement of the function, its #word[prototype];.

== The program

#whole-code("0x000d_files")

The first and the last line of the header, with #raw("#ifndef") and #raw("#endif"), make sure that the compiler reads the header only once, also if two files ask for it.

== Run it

#see(13, "pc!=f02e", (
  (154, "g_rounds", 3),
  (155, "g_lives", 0),
  (156, "g_lost", 3),
))

The player begins with 3 lives and loses one in each round. After the third one, #raw("PlayerLose") gives back 0, and the loop ends.

#shot("end/0x000d_files.png", width: 100%)[The debugger at the end of the program. The RAM at the top right holds the numbers of the table.]

== From text to cartridge

#keep[The compiler works on #strong[one] C file at a time. It knows nothing about the others. That is why it needs the header. At the end another tool puts all pieces together, the #word[linker]:]

#plain-text(("main.c   --> compiler --> main.o   --+", "                                     +--> linker --> main.bin", "player.c --> compiler --> player.o --+",))

The linker gives every piece its address, and fills the rest of the 4,096 bytes. It also adds a small piece that you never wrote, the #emph[startup code];. When the Atari is switched on, it clears the RAM. Then it calls #raw("main");. This is why our variables begin at 0.

To turn text into a cartridge is called #word[building];.

== Break it on purpose

#keep[First remove the line #raw("#include \"player.h\"") from #raw("main.c"):]

#plain-text(("main.c:16: Error: Call to undeclared function 'PlayerInit'",))

#keep[You know this message. The #strong[compiler] does not know the name. Now put the line back, and write the name of the function wrong in #raw("player.c"): #raw("void PlayerInitt(void) {")]

#plain-text(("Warning: Unresolved external '_PlayerInit'",))

=== What happened

This message is a different one. The compiler was happy, because the header promises a #raw("PlayerInit");. But then the #strong[linker] searched for it in all files, and did not find it. #emph[Unresolved external] means: somebody has promised this, and nobody has written it.

#box-of("Remember", blue)[
#emph[Undeclared]: look at the headers. #emph[Unresolved external]: look for a function that is missing or has another name.
]

== Hack it

In the cartridge there are no files any more, only bytes. But they still lie together. Give the player 5 lives:

#hack(61489, ("$F031  A9 03     lda #$03",), ("$F031  A9 05     lda #$05",), "> .\\book\\build_chapter.ps1 13 -At 0x031 -Old \"A9 03\" -New \"A9 05\" -Run")

#raw("g_rounds") and #raw("g_lost") are 5 at the end.

#every-step("0x000d_files")

== What you learned

- A module is a C file with everything that belongs together.
- The header says what others may use.
- #raw("static") hides a name in its file, and #raw("extern") announces one.
- The compiler works file by file, and the linker puts everything together.
- Names in our modules begin with the name of the module, such as #raw("PlayerLose");.

#your-turn

#task[Who sees it?][
#raw("g_lost") is #raw("static");. What happens if #raw("main.c") writes #raw("g_lost = 0;")?
]

#task[Into which drawer?][
You write a space shooter. Which modules would you make? Find at least five.
]

#task[One life more][
Add a function #raw("PlayerGain") that gives the player one more life, but never more than 5. Call it once, right after #raw("PlayerInit");.
]

== Review

+ What belongs into a header?
+ What does the linker do?
+ What does #raw("extern") mean?
+ Which tool writes #emph[Unresolved external]?

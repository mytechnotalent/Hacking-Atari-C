// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("your-game", "Now it is your turn", (
  [start a new game from tested parts],
  [draw your own rooms and sprites],
  [change a game in small steps],
  [know where to go from here],
))

#shots("ch68", [A starter: catch nine stars.], [On the way to the first star.], [Caught! The floor shows a 1, and the next star is there.])

== Do not begin with nothing

No professional begins with an empty file. You have four complete games, and each one can be the start of yours: Star Catch for something with lanes, Vault Chase for a maze, Sky Swarm for a shooter, and Lampkeeper for an adventure. We take the last one, because it has the most parts that work: frame, kernel, keeper, room and sound. This week puts them together into a very small game. Nine stars appear one after the other, and the floor shows how many you have. After the ninth the song plays.

Seven files are the same as in #emph[Lampkeeper];. New are only #raw("star.c"), a room with a new drawing, and other pictures.

#keep[Make a copy for yourself, and work there:]

#terminal("> Copy-Item -Recurse WEEK68\\0x0044_your-game mygame\n> .\\book\\build_chapter.ps1 -Folder mygame -Run")

== The new part

#listing("0x0044_your-game/star.c", from: 83, to: 90)

The number of the next star is the same as the number of stars that you have. So one box is enough for both. And the kernel shows the picture with this number in the floor. In #emph[Lampkeeper] it is the item in the hand. Here the first ten pictures are the digits from 0 to 9, and so the same kernel shows a #strong[score];. It never knew the difference.

#listing("0x0044_your-game/star.c", from: 92, to: 102)

== Five small changes

#keep[Change one thing at a time, and run it after each one:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Change]], [#strong[Where]], [The color of the keeper], [#raw("COLOR_COAT") in #raw("keeper.c")], [The picture of the keeper], [#raw("g_keeper_art") in #raw("keeper.c")], [The places of the stars], [#raw("g_star_xs") and #raw("g_star_ys") in #raw("star.c")], [The drawing of the room], [#raw("room_data.c"), or with #raw("pack_rooms.py")], [The song], [#raw("g_notes") and #raw("g_beats") in #raw("sound.c")])

== Five bigger changes

#keep[You have seen all of this in this book:]

+ #strong[More rooms.] Draw them in a text file, and let #raw("pack_rooms.py") make the tables. The stars already have a table with their room.
+ #strong[An enemy.] Take #raw("crab.c") from #ch("crab");. The sprite must take turns, as in #ch("sharing");.
+ #strong[A clock.] Give the player 30 seconds. A counter for frames and one for seconds are enough.
+ #strong[Something to shoot at.] Take #raw("shot.c") from #ch("shots");.
+ #strong[States.] A title at the beginning and an end, as in #ch("lamp");.

== How to make a game that gets finished

#keep[Most games are never finished. It is not because they are too hard. It is because they are too big. Here is a plan that works:]

+ #strong[Say it in one sentence.] "You catch stars, but a crab steals them." If you need three sentences, make it smaller.
+ #strong[Make it playable on the first day.] Ugly is fine. A square can be the hero.
+ #strong[Ask every day: is it fun?] If not, change the rule, not the colors.
+ #strong[Let somebody else play.] Do not explain anything, and do not help. Only watch. It hurts, and you learn everything.
+ #strong[Stop.] Finished is better than perfect.

== The program

#whole-code("0x0044_your-game")

== Run it

#terminal("> .\\book\\build_chapter.ps1 68 -Run")

#large-shots("ch68", [A starter: catch nine stars.], [On the way to the first star.], [Caught! The floor shows a 1, and the next star is there.])

== Break it on purpose

Write 10 instead of 9 for #raw("STAR_COUNT") in #raw("star.h"), and catch them all.

=== What happened

It builds, and nine stars work as before. But the tables have only 9 places. For the tenth star the game reads behind the end of them, and gets the column, the row and the room from numbers that belong to something else. Maybe the star is in a wall or in a room that does not exist, and then you can never win. And the picture number 10 for the score is not a digit. It is the star itself.

If you want ten stars, three tables must grow, and the score needs an idea. One change often needs another one. Now you see it before you try it.

== Hack it

A star is 8 pixels wide. With #raw("27") it is four times as wide:

#hack(62383, ("$F3AF  A9 20     lda #$20",), ("$F3AF  A9 27     lda #$27",), "> .\\book\\build_chapter.ps1 68 -At 0x3AF -Old \"A9 20\" -New \"A9 27\" -Run")

It looks easier now. But is it? The program still asks for the first 8 pixels.

== What comes next?

#keep[You can now read and write C, you know what a CPU, an address and a stack are, and you have seen the machine from inside. Very few programmers can say that. Some ideas:]

- #strong[Assembly for the Atari.] The book #emph[Hacking Atari] builds the same game in 6507 assembly. You already know the plan of it, so now you can look only at the language.
- #strong[C on your computer.] Everything in this book works there, too. You have more memory than you will ever need, and #raw("printf") to write text.
- #strong[Small computers.] An Arduino or a Raspberry Pi Pico costs only a few dollars, and you program it in C. Its chips have addresses for lamps and motors, just like the TIA.
- #strong[Other consoles.] cc65 can also make programs for the NES, the Commodore 64 and the Apple II.
- #strong[Other people.] The forum #emph[AtariAge] is full of people who still make new games for the Atari. Some of them sell real cartridges.

#every-step("0x0044_your-game")

== What you learned

- Tested parts are the best beginning.
- The same kernel can show other pictures and even a score.
- Change one thing, run it, then change the next.
- A small game that is finished is worth more than a big one that is not.

#your-turn

#task[One sentence][
Write down the idea of your game in one sentence. Then cross out the half that you do not need for the first version.
]

#task[A heart][
Change the star into a red heart.
]

#task[Hop!][
If you are too slow, the star hops to its next place. Give the player 180 frames for each star.
]

#task[Your game][
Make it. Give it a name. Show it to somebody.
]

== Review

+ Why is it good to start with parts that already work?
+ How does the kernel show the score?
+ Which tables must change for a tenth star?
+ What should you do before you add a second new thing?
+ What is your next project?

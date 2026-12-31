// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("items", "Four things, one hand", (
  [describe a thing in the game with several tables],
  [find out which item the keeper touches],
  [make a button act once for each press],
  [carry an item from room to room],
))

#shots("ch59", [The crank lies in the Boathouse.], [The crank is in the hand. You see it in the floor.], [Dropped in another room. It stays there.])

== What is an item?

For the program, an item is only a few numbers: in which room it lies, and at which column and row. There are four items, so there are three tables with four places each:

#listing("0x003b_items/item.c", from: 39, to: 44)

#table(columns: (auto, auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Index]], [#strong[Item]], [#strong[What it is for]], [0], [Crank], [Opens the gate in the Sluice], [1], [Foghorn], [Hurts the eel], [2], [Lens], [Belongs in the lamp], [3], [Key], [Opens the tower door])

#raw("g_xs[2]"), #raw("g_ys[2]") and #raw("g_item_rooms[2]") together describe the lens. The same index in all tables means the same thing.

The tables must be in the RAM, because items move. But the start places never change, so they are in the ROM. #raw("ItemInit") copies them at the beginning of each game:

#listing("0x003b_items/item.c", from: 159, to: 168)

If you press reset, everything is back in its place. This is the reason why each part of the game has an #raw("Init") function.

== What does the keeper touch?

#listing("0x003b_items/item.c", from: 75, to: 92)

The loop asks each item three questions: is it in this room? Is it near from left to right? Is it near from top to bottom? You know the trick with #raw("gap") from #ch("questions");.

#keep[Two new words steer the loop:]

#table(columns: (auto, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[Word]], [#strong[Meaning]], [#raw("continue")], [This one is not right. Go on with the next round], [#raw("break")], [Found it! Leave the loop at once])

And what comes back if nothing was found? Then the loop ends by itself, and #raw("i") is 4. There is no item with the number 4. So #raw("ITEM_NONE") is 4, and it means #emph[nothing];. The end of the loop gives the right answer without an extra line.

== One press, one action

You press the button for a fifth of a second. That feels short. But in this time the game has drawn 12 frames! If the program only asked "is the button down?", it would pick up, drop, pick up, drop...

#listing("0x003b_items/item.c", from: 99, to: 112)

You need the same memory as for the button in your other games. The game remembers in #raw("g_button_down") that it has already seen this press. Only when you let go, the box becomes 0 again, and the next press counts. This is called #word[debouncing] in some books, and every keyboard and every elevator does it.

== Carry it

#listing("0x003b_items/item.c", from: 120, to: 126)

A carried item goes where the keeper goes: same room, same column, same row. When you drop it, nobody changes its numbers any more, and so it stays exactly there. There is no line in the program that says "put the item down". It just stops moving.

== Show it

#listing("0x003b_items/item.c", from: 132, to: 141)

This is the letter to the kernel. #raw("i << 3") is the place of the picture. While an item is carried, the kernel also shows it in black in the floor.

== The program

#whole-code("0x003b_items")

== Run it

#terminal("> .\\book\\build_chapter.ps1 59 -Run")

Get the crank from the Boathouse with Space, take it for a walk, and drop it in another room. Come back later. It is still there.

#large-shots("ch59", [The crank lies in the Boathouse.], [The crank is in the hand. You see it in the floor.], [Dropped in another room. It stays there.])

== Break it on purpose

#keep[Remove these two lines in #raw("UseButton"), and try to pick up the crank:]

#plain-text(("if (g_button_down)", "    return;",))

=== What happened

Now it is pure luck. In each frame the item is picked up or dropped, 60 times in a second. If you let go after an even number of frames, you have nothing. The symbol in the floor flickers.

A player would say: the button is broken. A programmer knows better.

== Hack it

Four bytes say in which room each thing lies at the beginning. The last one is the key, in the Grotto, #raw("06");. Bring it to the first room:

#hack(62931, ("$F5D3  02 05 07 06",), ("$F5D3  02 05 07 00",), "> .\\book\\build_chapter.ps1 59 -At 0x5D3 -Old \"02 05 07 06\" -New \"02 05 07 00\" -Run")

It lies down at the right, right after the start. In the finished game this would save you half of the way.

#every-step("0x003b_items")

== What you learned

- One index in several tables describes one thing.
- Start values are in the ROM and are copied into the RAM.
- #raw("continue") goes to the next round, and #raw("break") leaves the loop.
- A button needs a memory, so that one press is one action.
- A number that no item has can mean #emph[nothing];.

#your-turn

#task[Read the start places][
In which room does item 1 begin, and at which column and row? Look into #raw("item.c");.
]

#task[What does it cost?][
How many bytes of RAM and how many bytes of ROM would a fifth item need? Do not forget the picture.
]

#task[What if?][
What would #raw("FindTouched") return, if two items lie at the same place?
]

#task[A treasure hunt][
Put the crank next to the start place in the Rocks, and the key into the Pier.
]

== Review

+ Which three numbers describe an item?
+ What is the difference between #raw("continue") and #raw("break")?
+ Why does the loop return 4 when nothing was found?
+ Why does the button need a memory?
+ What happens to the numbers of an item when you drop it?

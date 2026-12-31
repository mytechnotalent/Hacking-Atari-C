// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("gates", "Closed, until you bring the right thing", (
  [change the walls of a room while the game runs],
  [check several conditions for a gate],
  [remember which gates are open],
  [explain why the order of functions matters],
))

#shots("ch62", [The Sluice. The gate is closed, and you see its teeth.], [With the crank in the hand, the gate opens.])

== A wall that is not there any more

How do you open a gate? You could change the bytes of the wall. But they are in the ROM, and there nobody can change anything.

So there are #strong[two drawings] of such a room: one with the gate open, and one with the gate shut. In #raw("rooms.txt") the second one comes after the word #raw("shut");. The game only decides which one the kernel should draw. That is one number: #raw("g_room_first");.

This is a trick you should remember. #strong[Do not change the thing. Change which thing you use.]

And it does more than change the picture. #raw("RoomIsWall") uses the same number. So a closed gate is also solid, without one extra line.

== Three gates

#listing("0x003e_gates/gate.c", from: 27, to: 39)

#table(columns: (auto, 1fr, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Gate]], [#strong[Room]], [#strong[What opens it]], [0], [Sluice], [The crank], [1], [Rocks, at the tower door], [The key], [2], [Grotto, the lair of the eel], [The end of the eel])

== Is somebody at the gate?

#listing("0x003e_gates/gate.c", from: 47, to: 53)

Three things must be true: the right item is in the hand, the keeper stands in the row directly before the gate, and the column is in the middle of the room. The column is checked with the wrap around trick again. #raw("gap") is #raw("x - 57");. If #raw("x") is smaller than 57, the result is a big number.

The row is checked with #raw("==");. Is that safe? Yes, because the closed gate stops the keeper. So the keeper always stands in exactly this row when trying to go through.

== The work in each frame

#listing("0x003e_gates/gate.c", from: 61, to: 76)

If you enter a room, #raw("RoomEnter") always takes the open walls. A moment later, still before the picture is drawn, #raw("GateUpdate") corrects this if the gate is shut. So the order in the main loop matters:

#listing("0x003e_gates/main.c", from: 46, to: 60)

#raw("GateUpdate") must be #strong[before] #raw("KernelDraw");. If it came after it, you would see the open gate for one frame each time you enter the room. Players notice such things, even if they cannot say what it was.

== The eel is missing

The third gate asks for #raw("g_eel_health");. There is no eel yet. So this week has a tiny file #raw("eel.c") with only this variable, and it is 0: the lair is open at once. Programmers call such a stand-in a #word[stub];. It lets you test one part before the other is ready.

== The program

#whole-code("0x003e_gates")

== Run it

#terminal("> .\\book\\build_chapter.ps1 62 -Run")

Take the crank from the Boathouse, go to the Pier and down to the Sluice. Walk down to the wall.

#large-shots("ch62", [The Sluice. The gate is closed, and you see its teeth.], [With the crank in the hand, the gate opens.])

== Break it on purpose

In #raw("GateUpdate"), remove #raw("g_open[i] ||") from the first question, so that open gates are checked again and again. What will change?

=== What happened

The gate still opens, and it stays open. But while you stand there with the crank, the sound of the gate starts again in each frame. It never gets past its first moment, and you hear a constant buzz.

There is a difference between a #strong[state] (the gate is open) and an #strong[event] (the gate opens now). A sound belongs to the event. The line that you removed made sure that it happens only once. The memory for the button did the same.

== Hack it

#raw("g_openers") says which thing opens which gate: #raw("00") is the crank. But what is 4? It is #raw("ITEM_NONE"), empty hands:

#hack(63316, ("$F754  00 03",), ("$F754  04 03",), "> .\\book\\build_chapter.ps1 62 -At 0x754 -Old \"00 03\" -New \"04 03\" -Run")

The gate in the Sluice now opens only if you carry #strong[nothing];. That would even be a nice riddle.

#every-step("0x003e_gates")

== What you learned

- For a change of the world, switch to another table.
- The picture and the walls use the same number, so they always fit.
- A gate needs the right item, the right row and the right column.
- An event happens once. A state stays.
- A stub stands in for a part that does not exist yet.

#your-turn

#task[Which columns?][
With which columns does the keeper touch a gate? #raw("GATE_LEFT") is 57, and #raw("GATE_SPAN") is 38.
]

#task[How many bytes?][
How many bytes of ROM do the three closed drawings need?
]

#task[The order][
What would you see if #raw("GateUpdate") was called after #raw("KernelDraw")?
]

#task[It breaks][
The crank should break when it has opened the gate: it disappears from the hand and from the world. Tip: put it into a room that does not exist.
]

== Review

+ Why can the program not change the walls directly?
+ Which one number switches a gate?
+ Why is #raw("==") enough for the row?
+ What is a stub?
+ What is the difference between a state and an event?

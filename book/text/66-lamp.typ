// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("lamp", "Light over Sallow Holm", (
  [decide when the game is won],
  [switch the game into another state],
  [make a color glow],
  [say which kind of flashing is dangerous],
))

#shots("ch66", [The keeper stands in the Tower with the lens.], [Up at the lamp. It begins to glow.], [The light shines, and the song plays. You have won!])

== Three things for a victory

When is the game won? When the keeper is in the Tower, carries the lens, and stands high enough, at the lamp:

#listing("0x0042_lamp/lamp.c", from: 32, to: 38)

After so much code this is really all. Good parts make the last step easy.

== Another state

After the victory the world should stand still. No walking, no eel. There is only the light and the song. The game is in another #word[state]:

#listing("0x0042_lamp/main.c", from: 39, to: 52)

The box #raw("g_lamp_lit") decides. If it is 1, only #raw("LampShine") runs, and #raw("return") skips the rest.

Look at the order. The question for the reset switch comes #strong[first];. If it came after the lamp, you could never start again after winning. Such mistakes are only found when somebody plays to the end. So play to the end!

Big games have many states: title, playing, pause, map, game over. It is always the same idea. One number says where you are, and the main loop asks it.

== The glow

#listing("0x0042_lamp/lamp.c", from: 40, to: 44)

#keep[A color has two parts: the upper four bits are the hue, and bits 1 to 3 are the brightness. This line puts them together:]

+ #raw("g_time >> 2") makes the time four times slower.
+ #raw("& BRIGHTNESS") keeps bits 1 to 3. This number goes through 0, 2, 4 up to 14, and then begins again.
+ #raw("| COLOR_LIGHT") adds the yellow.

So the light grows from dark to bright, again and again, about once in a second.

#box-of("Watch out", red)[
#strong[Fast flashing can hurt people.] For some people, flashes that come more than three times in a second can start a seizure. So the light grows slowly, and never flashes. Think of this in every game that you make.
]

== The song at last

#raw("SoundPlaySong()") sets the first note, and #raw("UpdateSong") from #ch("sound") does the rest. It was waiting all the time.

== The program

#whole-code("0x0042_lamp")

== Run it

#terminal("> .\\book\\build_chapter.ps1 66 -Run")

#keep[Now you can win. The long way is in #raw("PLAYTHROUGH.md");. The short way for a test is the debugger. Start with #raw("-Step"), and give yourself what you need. The addresses are in #raw("build\\main.sym"):]

#table(columns: (1fr, 1fr,), fill: (x, y) => if y == 0 { pale },
  [#strong[What]], [#strong[Command]], [Go to the first frame], [#raw("frame")], [Put 2, the lens, into the hand], [#raw("ram"), the address of #raw("g_item_held"), and #raw("#2")], [Go on], [#raw("run")])

Then walk up from the Rocks... and you will see that the tower door is still shut. How could you open it with one more command?

#large-shots("ch66", [The keeper stands in the Tower with the lens.], [Up at the lamp. It begins to glow.], [The light shines, and the song plays. You have won!])

== Break it on purpose

#keep[Remove two of the three conditions, so that only the lens is needed:]

#plain-text(("if (g_item_held == ITEM_LENS) {",))

=== What happened

The game is won at the moment when you pick up the lens, deep below in the Wreck. The background of the Wreck glows yellow. It is no crash, and no test program can find it: all frames have 262 lines. Only a person can say that this is wrong.

Tests find many mistakes. They do not replace playing.

== Hack it

The color of the light is #raw("10"), yellow. Take another one, such as #raw("C0"):

#hack(63210, ("$F6EA  09 10     ora #$10",), ("$F6EA  09 C0     ora #$c0",), "> .\\book\\build_chapter.ps1 66 -At 0x6EA -Old \"09 10\" -New \"09 C0\" -Run")

A green light over Sallow Holm. The sailors will wonder.

#every-step("0x0042_lamp")

== What you learned

- The end of the game is one more question in each frame.
- A state is a number that says what the main loop should do.
- Check the reset switch before everything else.
- Shifts, #raw("&") and #raw("|") can make a color glow.
- Flashing must be slow, because fast flashing is dangerous.

#your-turn

#task[How long is a glow?][
The brightness has 8 steps, and each step takes 8 frames. How long is one glow?
]

#task[A title screen][
Which states would a game with a title and a pause need? Draw them as circles, with arrows for what brings you from one to the other.
]

#task[What is forgotten?][
Why does #raw("LampInit") set #raw("g_lamp_lit") to 0, though the RAM is full of zeros at the beginning?
]

#task[Red light][
Let the lamp shine red, and only half as fast.
]

== Review

+ What are the three conditions for winning?
+ What is a state?
+ Why does the question for reset come first?
+ What does #raw("| COLOR_LIGHT") do?
+ How many flashes in a second can be dangerous?

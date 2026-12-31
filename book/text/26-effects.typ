// Made by make_text.py from book/chapters. Do not edit.
#import "style.typ": *
#import "session.typ": every-step, hack, see, solution, whole-code

#chapter("effects", "A sound is four numbers", (
  [name the three registers of a voice],
  [describe a sound with four numbers],
  [explain how a tone can rise],
  [make a sound of your own],
))

#shots("ch26", [Joystick up: the sound of a star.], [Down: the last star of a level.], [Left: a crash.], [Right: a new life.])

Play a game without sound, and it feels dead. This week your Atari learns to beep, to buzz and to explode.

== Two voices

#keep[The TIA has two voices. Each one has three places:]

#table(columns: (auto, 1fr, auto,), fill: (x, y) => if y == 0 { pale },
  [#strong[Place]], [#strong[What it does]], [#strong[Numbers]], [#raw("audc0")], [The type: a clean tone, a buzz, or noise], [0 to 15], [#raw("audf0")], [The pitch. A #strong[bigger] number sounds #strong[lower]], [0 to 31], [#raw("audv0")], [The volume], [0 to 15])

The second voice has a 1 at the end of its names. We use voice 0 for sounds, and next week voice 1 for music.

You write a number once, and the tone goes on. It does not stop by itself. So the program must watch the time, frame by frame.

== Four numbers

#keep[Each sound has a number, and four tables say how it goes:]

- the type
- the first pitch
- the #strong[slide]: this number is added to the pitch in every frame, so a tone falls or rises
- the length in frames

For a new sound you do not write new code. You add one number to each table. This is a big idea: #strong[the program stays, the data changes.]

A slide of 255? The pitch is a byte, so + 255 is the same as - 1. The number gets smaller, and the tone rises.

== The program

#whole-code("0x001a_effects")

The letters #raw("? :") in #raw("SoundUpdate") are a short form of #raw("if");. #raw("question ? a : b") is #raw("a") if the answer is yes, and #raw("b") if it is no.

== How it works

#raw("SoundPlay") only fills some boxes, and it is ready at once. The work is done a little at a time, in each frame. That is #raw("SoundUpdate");.

The volume is the time that is left, but at most 15. So in the last 15 frames each sound gets quieter: 15, 14, 13. It fades out like a bell. One line, and it sounds much better.

== Run it

#terminal("> .\\book\\build_chapter.ps1 26 -Run")

Push the joystick in all four directions. Up is a star. Down is the last star of a level. Left is a crash. Right is a new life. You will hear all of them again in #ch("star-catch");.

#large-shots("ch26", [Joystick up: the sound of a star.], [Down: the last star of a level.], [Left: a crash.], [Right: a new life.])

== Break it on purpose

In #raw("SoundUpdate"), remove the two lines with #raw("if (!g_left)") and #raw("return;");.

=== What happened

After the last frame, #raw("g_left") goes from 0 to 255. The sound begins again with full volume, and it never ends. Take the headphones off first!

== Hack it

A crash is noise: type 8. Make it a clean tone. The tables are in the ROM, and the crash has the number 3:

#hack(62375, ("$F3A7  08",), ("$F3A7  04",), "> .\\book\\build_chapter.ps1 26 -At 0x3A7 -Old \"08\" -New \"04\" -Run")

Now the crash is a falling whistle, as in an old cartoon.

#every-step("0x001a_effects")

== What you learned

- A voice has a type, a pitch and a volume.
- A sound is four numbers in four tables.
- A slide makes a tone rise or fall.
- The time that is left can be the volume, so the sound fades out.

#your-turn

#task[Up or down?][
A sound has the pitch 10 and the slide 2. Does it rise or fall?
]

#task[Your own crash][
Make the crash longer and deeper. Tip: change only the tables.
]

#task[A siren][
How could a tone go up and down again and again? Describe it, without writing the program.
]

== Review

+ Which number of the pitch sounds higher, 5 or 20?
+ What does a slide of 255 do?
+ Why must the program stop a tone?
+ How long is a sound with the length 30?

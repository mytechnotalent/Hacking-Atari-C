---
key: lamp
title: The lamp and the winning song
week: The Lamp and the Winning Song: An End for the Game
line: Light over Sallow Holm
covers: winning the game, states of a game, a slow glow made with bits, and safe flashing
goals:
- decide when the game is won
- switch the game into another state
- make a color glow
- say which kind of flashing is dangerous
---
@shots ch66 | The keeper stands in the Tower with the lens. | Up at the lamp. It begins to glow. | The light shines, and the song plays. You have won!

## Three things for a victory

When is the game won? When the keeper is in the Tower, carries the lens, and stands high enough, at the lamp:

@list 0x0042_lamp/lamp.c | void LampUpdate(void) { | }

After so much code this is really all. Good parts make the last step easy.

## Another state

After the victory the world should stand still. No walking, no eel. There is only the light and the song. The game is in another [[state]]:

@list 0x0042_lamp/main.c | static void UpdateGame(void) { | }

The box `g_lamp_lit` decides. If it is 1, only `LampShine` runs, and `return` skips the rest.

Look at the order. The question for the reset switch comes **first**. If it came after the lamp, you could never start again after winning. Such mistakes are only found when somebody plays to the end. So play to the end!

Big games have many states: title, playing, pause, map, game over. It is always the same idea. One number says where you are, and the main loop asks it.

## The glow

@list 0x0042_lamp/lamp.c | void LampShine(void) { | }

A color has two parts: the upper four bits are the hue, and bits 1 to 3 are the brightness. This line puts them together:

1. `g_time >> 2` makes the time four times slower.
2. `& BRIGHTNESS` keeps bits 1 to 3. This number goes through 0, 2, 4 up to 14, and then begins again.
3. `| COLOR_LIGHT` adds the yellow.

So the light grows from dark to bright, again and again, about once in a second.

::: watch
**Fast flashing can hurt people.** For some people, flashes that come more than three times in a second can start a seizure. So the light grows slowly, and never flashes. Think of this in every game that you make.
:::

## The song at last

`SoundPlaySong()` sets the first note, and `UpdateSong` from {ch:sound} does the rest. It was waiting all the time.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 66 -Run
```

Now you can win. The long way is in `PLAYTHROUGH.md`. The short way for a test is the debugger. Start with `-Step`, and give yourself what you need. The addresses are in `build\main.sym`:

| What | Command |
| Go to the first frame | `frame` |
| Put 2, the lens, into the hand | `ram`, the address of `g_item_held`, and `#2` |
| Go on | `run` |

Then walk up from the Rocks... and you will see that the tower door is still shut. How could you open it with one more command?

## Break it on purpose

Remove two of the three conditions, so that only the lens is needed:

```plain
if (g_item_held == ITEM_LENS) {
```

### What happened

The game is won at the moment when you pick up the lens, deep below in the Wreck. The background of the Wreck glows yellow. It is no crash, and no test program can find it: all frames have 262 lines. Only a person can say that this is wrong.

Tests find many mistakes. They do not replace playing.

## Hack it

The color of the light is `10`, yellow. Take another one, such as `C0`:

@hack lamp.c: TIA.colubk = ((g_time >> 2) & BRIGHTNESS) | 09 10 | 09 C0

A green light over Sallow Holm. The sailors will wonder.

## What you learned

- The end of the game is one more question in each frame.
- A state is a number that says what the main loop should do.
- Check the reset switch before everything else.
- Shifts, `&` and `|` can make a color glow.
- Flashing must be slow, because fast flashing is dangerous.

## Your turn

### How long is a glow?

The brightness has 8 steps, and each step takes 8 frames. How long is one glow?

### A title screen

Which states would a game with a title and a pause need? Draw them as circles, with arrows for what brings you from one to the other.

### What is forgotten?

Why does `LampInit` set `g_lamp_lit` to 0, though the RAM is full of zeros at the beginning?

### Red light

Let the lamp shine red, and only half as fast.

## Review

1. What are the three conditions for winning?
2. What is a state?
3. Why does the question for reset come first?
4. What does `| COLOR_LIGHT` do?
5. How many flashes in a second can be dangerous?

## Answers

**1.** 8 times 8 is 64 frames, a little more than a second.

**2.** For example: title, playing, pause, won. The button goes from the title to playing. A switch goes from playing to pause and back. The lens goes from playing to won. Reset goes from everywhere to the title.

**3.** After winning, reset starts a new game. Then the box is still 1, and somebody must set it to 0.

**4.** Another hue and another shift:

@solution 0x0042_lamp/red_light

**The tower door:** Give yourself the key instead (item 3), open the door, and then change the item in your hand to the lens. Or write a 1 into the second box of `g_open`.

**Review**

1. The keeper is in the Tower, carries the lens, and stands at the lamp.
2. A number that says what the game is doing at the moment.
3. Otherwise you could not start again after winning.
4. It sets the bits of the hue.
5. More than three.

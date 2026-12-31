---
key: your-game
title: Your own game
week: Your Own Game: A Starter and a Plan
line: Now it is your turn
covers: a small game to start from, reusing the parts of Lampkeeper, making it your own step by step, and what to learn next
goals:
- start a new game from tested parts
- draw your own rooms and sprites
- change a game in small steps
- know where to go from here
---
@shots ch68 | A starter: catch nine stars. | On the way to the first star. | Caught! The floor shows a 1, and the next star is there.

## Do not begin with nothing

No professional begins with an empty file. You have four complete games, and each one can be the start of yours: Star Catch for something with lanes, Vault Chase for a maze, Sky Swarm for a shooter, and Lampkeeper for an adventure. We take the last one, because it has the most parts that work: frame, kernel, keeper, room and sound. This week puts them together into a very small game. Nine stars appear one after the other, and the floor shows how many you have. After the ninth the song plays.

Seven files are the same as in *Lampkeeper*. New are only `star.c`, a room with a new drawing, and other pictures.

Make a copy for yourself, and work there:

```term
> Copy-Item -Recurse WEEK68\0x0044_your-game mygame
> .\book\build_chapter.ps1 -Folder mygame -Run
```

## The new part

@list 0x0044_your-game/star.c | void StarUpdate(void) { | }

The number of the next star is the same as the number of stars that you have. So one box is enough for both. And the kernel shows the picture with this number in the floor. In *Lampkeeper* it is the item in the hand. Here the first ten pictures are the digits from 0 to 9, and so the same kernel shows a **score**. It never knew the difference.

@list 0x0044_your-game/star.c | void StarShow(void) { | }

## Five small changes

Change one thing at a time, and run it after each one:

| Change | Where |
| The color of the keeper | `COLOR_COAT` in `keeper.c` |
| The picture of the keeper | `g_keeper_art` in `keeper.c` |
| The places of the stars | `g_star_xs` and `g_star_ys` in `star.c` |
| The drawing of the room | `room_data.c`, or with `pack_rooms.py` |
| The song | `g_notes` and `g_beats` in `sound.c` |

## Five bigger changes

You have seen all of this in this book:

1. **More rooms.** Draw them in a text file, and let `pack_rooms.py` make the tables. The stars already have a table with their room.
2. **An enemy.** Take `crab.c` from {ch:crab}. The sprite must take turns, as in {ch:sharing}.
3. **A clock.** Give the player 30 seconds. A counter for frames and one for seconds are enough.
4. **Something to shoot at.** Take `shot.c` from {ch:shots}.
5. **States.** A title at the beginning and an end, as in {ch:lamp}.

## How to make a game that gets finished

Most games are never finished. It is not because they are too hard. It is because they are too big. Here is a plan that works:

1. **Say it in one sentence.** "You catch stars, but a crab steals them." If you need three sentences, make it smaller.
2. **Make it playable on the first day.** Ugly is fine. A square can be the hero.
3. **Ask every day: is it fun?** If not, change the rule, not the colors.
4. **Let somebody else play.** Do not explain anything, and do not help. Only watch. It hurts, and you learn everything.
5. **Stop.** Finished is better than perfect.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 68 -Run
```

## Break it on purpose

Write 10 instead of 9 for `STAR_COUNT` in `star.h`, and catch them all.

### What happened

It builds, and nine stars work as before. But the tables have only 9 places. For the tenth star the game reads behind the end of them, and gets the column, the row and the room from numbers that belong to something else. Maybe the star is in a wall or in a room that does not exist, and then you can never win. And the picture number 10 for the score is not a digit. It is the star itself.

If you want ten stars, three tables must grow, and the score needs an idea. One change often needs another one. Now you see it before you try it.

## Hack it

A star is 8 pixels wide. With `27` it is four times as wide:

@hack star.c: TIA.nusiz1 = SIZE_STAR; | A9 20 | A9 27

It looks easier now. But is it? The program still asks for the first 8 pixels.

## What comes next?

You can now read and write C, you know what a CPU, an address and a stack are, and you have seen the machine from inside. Very few programmers can say that. Some ideas:

- **Assembly for the Atari.** The book _Hacking Atari_ builds the same game in 6507 assembly. You already know the plan of it, so now you can look only at the language.
- **C on your computer.** Everything in this book works there, too. You have more memory than you will ever need, and `printf` to write text.
- **Small computers.** An Arduino or a Raspberry Pi Pico costs only a few dollars, and you program it in C. Its chips have addresses for lamps and motors, just like the TIA.
- **Other consoles.** cc65 can also make programs for the NES, the Commodore 64 and the Apple II.
- **Other people.** The forum _AtariAge_ is full of people who still make new games for the Atari. Some of them sell real cartridges.

## What you learned

- Tested parts are the best beginning.
- The same kernel can show other pictures and even a score.
- Change one thing, run it, then change the next.
- A small game that is finished is worth more than a big one that is not.

## Your turn

### One sentence

Write down the idea of your game in one sentence. Then cross out the half that you do not need for the first version.

### A heart

Change the star into a red heart.

### Hop!

If you are too slow, the star hops to its next place. Give the player 180 frames for each star.

### Your game

Make it. Give it a name. Show it to somebody.

## Review

1. Why is it good to start with parts that already work?
2. How does the kernel show the score?
3. Which tables must change for a tenth star?
4. What should you do before you add a second new thing?
5. What is your next project?

## Answers

**1.** Every idea is allowed. Is there a verb in your sentence, such as _catch_, _hide_, _carry_ or _build_? If not, the player has nothing to do.

**2.** The last eight bytes of the pictures, and the color:

@dots 66 FF FF FF 7E 3C 18 00

@solution 0x0044_your-game/heart

**3.** The place in the table and the score are now two different things, so there is a new box `g_place`. The table with the rooms is not needed any more:

@solution 0x0044_your-game/hop

**4.** Congratulations. You are a game programmer now.

**Review**

1. If something goes wrong, it must be in the new part.
2. The pictures 0 to 9 are digits, and the kernel shows the picture with the number in `g_item_held`.
3. The tables for the rooms, the columns and the rows of the stars.
4. Run the program and test the first one.
5. Only you know that.

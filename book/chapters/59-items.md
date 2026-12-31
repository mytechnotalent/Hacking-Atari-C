---
key: items
title: Picking up items
week: Picking Up Items: One Press, One Action
line: Four things, one hand
covers: tables that belong together, finding what the keeper touches, a button that acts once for each press, and carrying an item
goals:
- describe a thing in the game with several tables
- find out which item the keeper touches
- make a button act once for each press
- carry an item from room to room
---
@shots ch59 | The crank lies in the Boathouse. | The crank is in the hand. You see it in the floor. | Dropped in another room. It stays there.

## What is an item?

For the program, an item is only a few numbers: in which room it lies, and at which column and row. There are four items, so there are three tables with four places each:

@list 0x003b_items/item.c | /** Room of each item. */ | static unsigned char g_ys[ITEM_COUNT];

| Index | Item | What it is for |
| 0 | Crank | Opens the gate in the Sluice |
| 1 | Foghorn | Hurts the eel |
| 2 | Lens | Belongs in the lamp |
| 3 | Key | Opens the tower door |

`g_xs[2]`, `g_ys[2]` and `g_item_rooms[2]` together describe the lens. The same index in all tables means the same thing.

The tables must be in the RAM, because items move. But the start places never change, so they are in the ROM. `ItemInit` copies them at the beginning of each game:

@list 0x003b_items/item.c | void ItemInit(void) { | }

If you press reset, everything is back in its place. This is the reason why each part of the game has an `Init` function.

## What does the keeper touch?

@list 0x003b_items/item.c | static unsigned char FindTouched(void) { | }

The loop asks each item three questions: is it in this room? Is it near from left to right? Is it near from top to bottom? You know the trick with `gap` from {ch:questions}.

Two new words steer the loop:

| Word | Meaning |
| `continue` | This one is not right. Go on with the next round |
| `break` | Found it! Leave the loop at once |

And what comes back if nothing was found? Then the loop ends by itself, and `i` is 4. There is no item with the number 4. So `ITEM_NONE` is 4, and it means _nothing_. The end of the loop gives the right answer without an extra line.

## One press, one action

You press the button for a fifth of a second. That feels short. But in this time the game has drawn 12 frames! If the program only asked "is the button down?", it would pick up, drop, pick up, drop...

@list 0x003b_items/item.c | static void UseButton(void) { | }

You need the same memory as for the button in your other games. The game remembers in `g_button_down` that it has already seen this press. Only when you let go, the box becomes 0 again, and the next press counts. This is called [[debouncing]] in some books, and every keyboard and every elevator does it.

## Carry it

@list 0x003b_items/item.c | static void CarryHeld(void) { | }

A carried item goes where the keeper goes: same room, same column, same row. When you drop it, nobody changes its numbers any more, and so it stays exactly there. There is no line in the program that says "put the item down". It just stops moving.

## Show it

@list 0x003b_items/item.c | static void ShowItem(unsigned char i) { | }

This is the letter to the kernel. `i << 3` is the place of the picture. While an item is carried, the kernel also shows it in black in the floor.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 59 -Run
```

Get the crank from the Boathouse with Space, take it for a walk, and drop it in another room. Come back later. It is still there.

## Break it on purpose

Remove these two lines in `UseButton`, and try to pick up the crank:

```plain
if (g_button_down)
    return;
```

### What happened

Now it is pure luck. In each frame the item is picked up or dropped, 60 times in a second. If you let go after an even number of frames, you have nothing. The symbol in the floor flickers.

A player would say: the button is broken. A programmer knows better.

## Hack it

Four bytes say in which room each thing lies at the beginning. The last one is the key, in the Grotto, `06`. Bring it to the first room:

@hack g_start_rooms | 02 05 07 06 | 02 05 07 00

It lies down at the right, right after the start. In the finished game this would save you half of the way.

## What you learned

- One index in several tables describes one thing.
- Start values are in the ROM and are copied into the RAM.
- `continue` goes to the next round, and `break` leaves the loop.
- A button needs a memory, so that one press is one action.
- A number that no item has can mean _nothing_.

## Your turn

### Read the start places

In which room does item 1 begin, and at which column and row? Look into `item.c`.

### What does it cost?

How many bytes of RAM and how many bytes of ROM would a fifth item need? Do not forget the picture.

### What if?

What would `FindTouched` return, if two items lie at the same place?

### A treasure hunt

Put the crank next to the start place in the Rocks, and the key into the Pier.

## Review

1. Which three numbers describe an item?
2. What is the difference between `continue` and `break`?
3. Why does the loop return 4 when nothing was found?
4. Why does the button need a memory?
5. What happens to the numbers of an item when you drop it?

## Answers

**1.** Item 1 is the foghorn. It lies in the Cave, at column 32 and row 72.

**2.** 3 bytes of RAM: room, column and row. In the ROM: 3 start values, 1 color and 8 bytes for the picture, together 12.

**3.** The one with the smaller number, because the loop finds it first.

**4.** The tables with the start places change:

@solution 0x003b_items/treasure

**Review**

1. Its room, its column and its row.
2. `continue` goes on with the next round. `break` ends the loop.
3. The loop counts to 4 and then ends. 4 is no item, so it means nothing.
4. Otherwise one press would act in every frame.
5. Nothing. That is why it stays there.

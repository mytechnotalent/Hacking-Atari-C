---
key: sharing
title: Sharing one sprite
week: Sharing One Sprite: The Art of Flicker
line: Two things, one sprite, and your lazy eyes
covers: showing several things with one sprite by taking turns, a loop that goes on where it stopped, and an item in the hand of the keeper
goals:
- explain why old games flicker
- let several things take turns
- write a loop that goes around in a circle
- hold an item in front of the keeper
---
@shots ch60 | The keeper holds the key. | Turned around: the key changes the side, too. | The key and the crank in one room. They share one sprite, and take turns.

## Too few sprites

The TIA has two sprites. The keeper needs one. The other one must show **everything** else: items on the floor, the item in the hand, the crab, the eel.

What if two items lie in the same room? The program of last week showed only the first one. The other was invisible, but you could pick it up. Not nice.

The solution of all Atari programmers: **take turns**. Your two guards did it in {ch:two-guards}, and the bombs in {ch:bombs}. Now it is for any number of things. In one frame you see the first item, in the next frame the second. Each one is there 30 times in a second. Your eye is slow, and so is the glass of an old TV. You see both, but they flicker a little.

The ghosts in the Atari version of _Pac-Man_ are famous for this. There were four of them with one sprite.

## Whose turn is it?

@list 0x003c_sharing/item.c | static unsigned char ShowNextItem(void) { | }

`g_shown` is the number of the item that was on the screen last. It is a `static` variable of the file, so it keeps its number until the next frame. The function begins with the item **after** it.

`if (++g_shown >= ITEM_COUNT) g_shown = 0;` goes in a circle: 0, 1, 2, 3, 0, 1... First 1 is added, then the question is asked.

Why is there a second counter `tries`? If no item is in the room, the circle would never end. After four tries every item was asked once, and the function gives up. It returns 0, and the caller hides the sprite:

@list 0x003c_sharing/item.c | static void ShowSprite(void) { | }

::: watch
Each loop on the Atari needs an end that is **sure to come**. A loop that waits forever stops the picture, too.
:::

## In front of the keeper

Until now the carried item lay on top of the keeper. Now the keeper holds it in the hand:

@list 0x003c_sharing/item.c | static void HoldOut(void) { | }

If the keeper looks to the left, the item is 8 pixels further to the left, and it is mirrored. Else it is 8 pixels to the right.

At the edge there is not enough room. Then the number is more than 152. And if it went below 0? It wraps around to a big number, so it is **also** more than 152. One question is enough for both edges. You have seen this trick before.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 60 -Run
```

Carry two items into one room, and watch them flicker. Then carry one and turn around.

## Break it on purpose

In `ShowNextItem`, remove the line `TIA.refp1 = 0;`

### What happened

At first you see nothing wrong. Then you carry an item to the left, and drop it. It should lie there normally, but it stays mirrored, and all others are mirrored, too. The TIA keeps the last value **forever**, until somebody writes a new one.

The sprite is used by many. So everybody who uses it must set **everything**: column, row, picture, color, width and mirror. Leave the kitchen as you would like to find it.

## Hack it

The thing in the hand is 8 pixels away from the keeper. Make it 20, `14`:

@hack item.c: g_item_shown_x += KEEPER_WIDTH; | A9 08 | A9 14

If the keeper looks to the right, the thing floats in the air. To the left it is in the hand as before, because that is another line.

## What you learned

- Several things can share a sprite by taking turns. It flickers a little.
- A counter that goes back to 0 walks in a circle.
- A second counter makes sure that the loop ends.
- The TIA keeps its values. If you share something, set all of it.

## Your turn

### How often?

Three items lie in one room. How many times in a second is each one drawn?

### Follow the circle

`g_shown` is 2. The items 1 and 2 are in this room. Which one is shown in the next frame? Which numbers does `g_shown` have on the way?

### Think about it

Would it be better to draw the two items beside each other in the same frame? What would the kernel need for that?

### Slow motion

Give each item 16 frames before it is the turn of the next one. Now you can see how it works, and you see why it must be fast.

## Review

1. Why do sprites flicker in old games?
2. Why must `g_shown` keep its value between two frames?
3. What is `tries` for?
4. Which bit mirrors the second sprite?
5. What is the danger if many parts of a program use the same sprite?

## Answers

**1.** 60 / 3 is 20 times.

**2.** It goes to 3 (not in this room), then to 0 (not in this room), then to 1. So item 1 is shown.

**3.** It could work if one stands higher than the other, because the program could give the TIA a new picture and a new place in between. But moving a sprite takes a whole line, and our kernel has no time left. Some games do it.

**4.** The item only changes when the lower four bits of the time are 0, and that is every 16th frame:

@solution 0x003c_sharing/slow

**Review**

1. Several things take turns with one sprite, so each one is missing in some frames.
2. Otherwise it would always begin with the same item.
3. The loop ends after four tries, also if no item is there.
4. Bit 3 of `REFP1`, the mask `0x08`.
5. One forgets to set something, and the next one gets the old value.

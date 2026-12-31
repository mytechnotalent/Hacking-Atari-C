---
key: gates
title: Gates and keys
week: Gates and Keys: Walls That Change
line: Closed, until you bring the right thing
covers: a second set of walls for closed gates, checking the item, the row and the column at once, and remembering what is open
goals:
- change the walls of a room while the game runs
- check several conditions for a gate
- remember which gates are open
- explain why the order of functions matters
---
@shots ch62 | The Sluice. The gate is closed, and you see its teeth. | With the crank in the hand, the gate opens.

## A wall that is not there any more

How do you open a gate? You could change the bytes of the wall. But they are in the ROM, and there nobody can change anything.

So there are **two drawings** of such a room: one with the gate open, and one with the gate shut. In `rooms.txt` the second one comes after the word `shut`. The game only decides which one the kernel should draw. That is one number: `g_room_first`.

This is a trick you should remember. **Do not change the thing. Change which thing you use.**

And it does more than change the picture. `RoomIsWall` uses the same number. So a closed gate is also solid, without one extra line.

## Three gates

@list 0x003e_gates/gate.c | /** Room of each gate | FIRST_GROTTO_SHUT};

| Gate | Room | What opens it |
| 0 | Sluice | The crank |
| 1 | Rocks, at the tower door | The key |
| 2 | Grotto, the lair of the eel | The end of the eel |

## Is somebody at the gate?

@list 0x003e_gates/gate.c | static unsigned char IsOpenerAtGate(unsigned char i) { | }

Three things must be true: the right item is in the hand, the keeper stands in the row directly before the gate, and the column is in the middle of the room. The column is checked with the wrap around trick again. `gap` is `x - 57`. If `x` is smaller than 57, the result is a big number.

The row is checked with `==`. Is that safe? Yes, because the closed gate stops the keeper. So the keeper always stands in exactly this row when trying to go through.

## The work in each frame

@list 0x003e_gates/gate.c | void GateUpdate(void) { | }

If you enter a room, `RoomEnter` always takes the open walls. A moment later, still before the picture is drawn, `GateUpdate` corrects this if the gate is shut. So the order in the main loop matters:

@list 0x003e_gates/main.c | void main(void) { | }

`GateUpdate` must be **before** `KernelDraw`. If it came after it, you would see the open gate for one frame each time you enter the room. Players notice such things, even if they cannot say what it was.

## The eel is missing

The third gate asks for `g_eel_health`. There is no eel yet. So this week has a tiny file `eel.c` with only this variable, and it is 0: the lair is open at once. Programmers call such a stand-in a [[stub]]. It lets you test one part before the other is ready.

## The program

@all

## Run it

```term
> .\book\build_chapter.ps1 62 -Run
```

Take the crank from the Boathouse, go to the Pier and down to the Sluice. Walk down to the wall.

## Break it on purpose

In `GateUpdate`, remove `g_open[i] ||` from the first question, so that open gates are checked again and again. What will change?

### What happened

The gate still opens, and it stays open. But while you stand there with the crank, the sound of the gate starts again in each frame. It never gets past its first moment, and you hear a constant buzz.

There is a difference between a **state** (the gate is open) and an **event** (the gate opens now). A sound belongs to the event. The line that you removed made sure that it happens only once. The memory for the button did the same.

## Hack it

`g_openers` says which thing opens which gate: `00` is the crank. But what is 4? It is `ITEM_NONE`, empty hands:

@hack g_openers | 00 03 | 04 03

The gate in the Sluice now opens only if you carry **nothing**. That would even be a nice riddle.

## What you learned

- For a change of the world, switch to another table.
- The picture and the walls use the same number, so they always fit.
- A gate needs the right item, the right row and the right column.
- An event happens once. A state stays.
- A stub stands in for a part that does not exist yet.

## Your turn

### Which columns?

With which columns does the keeper touch a gate? `GATE_LEFT` is 57, and `GATE_SPAN` is 38.

### How many bytes?

How many bytes of ROM do the three closed drawings need?

### The order

What would you see if `GateUpdate` was called after `KernelDraw`?

### It breaks

The crank should break when it has opened the gate: it disappears from the hand and from the world. Tip: put it into a room that does not exist.

## Review

1. Why can the program not change the walls directly?
2. Which one number switches a gate?
3. Why is `==` enough for the row?
4. What is a stub?
5. What is the difference between a state and an event?

## Answers

**1.** From 57 to 57 + 38 = 95.

**2.** 3 times 12 bands times 3 bytes is 108.

**3.** When you come in, the gate would look open for one frame and then shut.

**4.** No room has the number 255, so nobody will ever find the item again:

@solution 0x003e_gates/fragile

**Review**

1. They are in the ROM.
2. `g_room_first`
3. The closed gate stops the keeper in exactly this row.
4. A small stand-in for a part that is not written yet.
5. A state stays for a while. An event happens at one moment.

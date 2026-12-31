// The four games at the beginning of the book, one page for each, with screenshots of Stella.
#import "style.typ": *

// One picture with its words.
#let screen(name, words) = {
  image("/art/" + name + ".png", width: 100%)
  v(-4pt)
  align(center, text(11pt, fill: rgb("#c9d8d2"), words))
}

// One page: number, name, chapters and kind of the game, and its four pictures.
#let game(number, name, chapters, about, art, ..words) = page(margin: (x: 26pt, y: 40pt), fill: night, header: none, footer: none, {
  set text(fill: white)
  text(12pt, font: mono, fill: bright)[THE FOUR GAMES #h(1fr) #number OF 4]
  v(2pt)
  text(34pt, weight: "bold", name)
  v(-14pt)
  text(13pt, fill: rgb("#c9d8d2"))[#about You build it in chapters #chapters.]
  v(14pt)
  let pictures = words.pos().enumerate(start: 1).map(((place, it)) => screen(art + "_" + str(place), it))
  grid(columns: (1fr, 1fr), column-gutter: 14pt, row-gutter: 24pt, ..pictures)
  v(1fr)
  align(center, text(10.5pt, fill: rgb("#8fa39b"))[Real screenshots from Stella, the emulator that you will use.])
})

#game(1, "Star Catch", "28 to 34", [Hop through seven lanes in the sky, catch the stars, and do not touch a rock.], "ch34",
  [The title], [Up between the rocks], [Level 2, with another sky], [Game over])
#game(2, "Vault Chase", "35 to 43", [Take the coins in six mazes, and run from two guards.], "ch43",
  [The title], [A magic coin: the guards run away], [Level 3, with other walls], [Game over])
#game(3, "Sky Swarm", "44 to 53", [Shoot eighteen enemies before they land.], "ch53",
  [The title], [The first hit], [A saucer, a bomb and a hit], [Game over])
#game(4, "Lampkeeper", "54 to 67", [An adventure in eight rooms: bring the light back to the tower.], "ch67",
  [The start, on the Rocks], [The crank in the Boathouse], [The fight with the eel], [The lamp is lit])

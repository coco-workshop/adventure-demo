# The Long Dusk

*A hex-map adventure for the Tandy Color Computer 3*

![Millbrook, at dusk](docs/images/intro.png)

> Once, the sun never rose. The old folk call that time the Long Dusk. Then the Sunstone was lit, and there was day.
>
> Now a dragon has stolen it. The shadows are growing, and monsters roam the land. Millbrook needs a hero, while there is light.

The Long Dusk is a complete role-playing game for a 512K CoCo 3: roll a hero, explore, fight, and find out what's behind it all. It's written in 6809 assembly, and it fits on one floppy disk.

![The map, just begun](docs/images/fog.png)

*The Green Isle, a few towns from home. Towns are white, and the flashing box is you. Fog hides the rest until you've been there.*

This guide has no spoilers.

## Pictures

| | |
|---|---|
| ![Walking near a town](docs/images/map.png) | ![A town](docs/images/town.png) |
| ![A battle](docs/images/battle.png) | ![Your gear](docs/images/inventory.png) |
| ![A dungeon](docs/images/dungeon.png) | ![Camping](docs/images/camp.png) |
| ![The Burning Sands](docs/images/desert.png) | ![The Frozen North](docs/images/north.png) |
| ![The Ashlands](docs/images/ash.png) | ![A hill fort's shop](docs/images/fort.png) |

## What's in it

- **Four lands** to explore by land and sea, each 128×128 hexes, with its own scenery, towns and monsters
- **Over fifty towns**, with inns, shops, gossip and people who need help
- **Dungeons** with traps, secret doors, treasure and something nasty guarding it
- **A main story** that takes you a long way from home, and **twenty side quests**
- **Six stats, twenty levels, five spells**, ten places to wear things, and more than forty things to wear in them
- **Roads** between many towns, with forks, dead ends and things buried, and **dangerous places** off the beaten track
- **Food, hunting, camping, boats**, isles to find, and things that come out at night, or up from the sea
- **Smooth scrolling** in 320×200 and 16 colours, with sound effects, and two-voice music in towns, dungeons, camps and battles

## Getting started

**You need** a CoCo 3 with **512K**, and a disk drive, CoCoSDC or emulator. An RGB monitor shows the colours as they should be.

1. Download [release/DUSK.dsk](release/DUSK.dsk).
2. Put it in drive 0:
   - **VCC:** insert it in the FD-502's drive 0, with 512K of memory or more.
   - **XRoar:** choose a CoCo 3 with 512K and an RGB monitor, and insert it in drive 1 (XRoar counts from 1).
   - **CoCoSDC:** copy it to the card, and type `DRIVE 0,"DUSK.DSK"`.
   - **A real drive:** write it to a 35-track disk.
3. Type `LOADM"DUSK"`. The game starts by itself.

Don't write-protect the disk: your game is saved on it. RESET quits to BASIC.

## Your first hour

1. **Roll your hero.** Press R until you like the numbers, then Space. STR and CON make for an easier start.
2. **Talk to the folk of Millbrook** (Space to go in, then 3). They'll tell you where to go first.
3. **Stay near home** until you reach level 3 or so. Wolves, goblins and spiders are about your size. Trolls and ogres, up in the hills and mountains, are not.
4. **Buy a better weapon,** then a shield and armor. Press I to see what you're wearing.
5. **Sleep at an inn** when you're hurt. It costs 5 gold, and makes you well.
6. **Save often** (K).

## Keys

| Key | What it does |
|---|---|
| Q W E / A S D | walk northwest, north, northeast / southwest, south, southeast |
| Arrows | walk too: hold two for diagonals |
| Space | go into a town or dungeon, or leave |
| 1 to 8 | choose from a menu |
| I | your hero: stats, gear and pack |
| J | journal: what you're meant to be doing |
| B | spellbook |
| M or Z | the whole map, as far as you've seen |
| H | hunt, forage or fish |
| F | eat a ration |
| C | camp for the night |
| X | search a dungeon, or dig outdoors |
| K / L | save / load |
| F1 or Enter | menu |
| ? | help |
| N | music on or off |
| Y / N | yes or no, when asked (buying, selling, camping...) |
| T | smooth or coarse scrolling |

The right joystick walks, too, once you've pressed its button.

In the inventory: arrows to choose, Space to put something on or take it off, R to put it in your right hand, X to drop it, P to drink a potion, E to eat, I when you're done.

## How to play

### Your hero

You have six stats. 10 or 11 is average, and every 2 points above or below that is worth +1 or -1.

| Stat | Each +1 gives you |
|---|---|
| Strength | 1 more damage |
| Dexterity | 5% more chance to hit, dodge and run away |
| Intelligence | 5% more chance of a critical hit, and 2 more magic |
| Constitution | 3 more health |
| Wisdom | better potions, healing and hunting, and safer camping |
| Charisma | 5% off in shops |

Each level gives you more health and magic. Even levels let you raise a stat, and odd ones add to your damage.

### Fighting

Walk into a monster to fight it, or wait for one to walk into you. You can attack, drink a potion, run or cast a spell. Some monsters have tricks: spiders poison you, bandits pick your pocket, ogres can hit twice as hard, and trolls heal as you fight. Monsters get tougher as you do, and some lands are harder than others.

If you lose, all is not lost: you wake up in town the next morning, with half your gold.

### Gear

Things you find go straight on if you've nothing there, and otherwise in your pack. **Defense** makes monsters miss more. **Armor** makes their hits hurt less. A second weapon, in your right hand instead of a shield, adds to your damage. Shops buy things back at half price (8 in a shop).

Villages have simple things. Harbours have cloaks, boots and charms. Hill forts have the best weapons and armor. Now and then, by day, you may meet a traveling merchant.

### Magic

| Spell | From level | Costs | What it does |
|---|---|---|---|
| Heal | 1 | 3 | heals you |
| Fireball | 2 | 4 | burns a monster |
| Light | 3 | 2 | shows traps and secret doors nearby |
| Freeze | 4 | 5 | a monster misses two turns |
| Teleport Home | 5 | 8 | takes you back to town |

An inn gives you back all your magic, and camping half.

### Food and rest

Eat at least once a day. After 24 hours without, you're hungry, and camping won't help you; after 48, you're starving, and every step hurts. The bottom left of the map will tell you. Buy rations in any shop, or hunt for them: forests are best, and you can do it once in each place.

Camping takes eight hours and a ration, and gives you back half your health. Something may find you in the night.

### Getting about

Grass and towns are quick to cross, sand and forest slower, hills slower still, and mountains slowest of all. You can slip in the mountains, too. Roads are quickest of all. Monsters that come out at night are worse.

Where a road just stops, it's worth digging (X). Some places feel wrong as you walk in, and a red skull shows in the status bar while you're there: they're more dangerous, and more rewarding.

Harbours sell a folding **boat**. With one, just walk out onto the water, but you're not alone out there, and the little isles offshore are guarded. They also sell passage on a **ship** to other lands. The sea is wide: you'll want to be stronger before you go.

### Dungeons

Bring potions. Step onto a chest to open it, but somebody may object. Monsters down there don't come back once they're dead, at least until you next start the game.

You may notice **traps** and **secret doors** as you walk by. Searching (X) finds more. Step on a trap you've spotted and you'll try to disarm it.

### Helping people

Talk to the folk in every town. Some need a hand. The journal (J) keeps track, in the land you're in, and good deeds have a way of being remembered.

## Saving

There's one saved game, `DUSK.SAV`, on the game disk. It holds everything but the monsters you aren't near and what you've seen of the strangest places.

**Moving to a newer version?** Copy `DUSK.SAV` from your old disk to the new one, in place of the one there. From a version before 0.20, when the game was called HEXMAP, delete `DUSK.SAV` from the new disk and copy `HEXMAP.SAV` there instead. Saved games from 0.14 on will load. The first page shows which version you have, and loading a game says which version saved it.

## If something's wrong

| What you see | What to do |
|---|---|
| `CAN'T LOAD DUSK.DAT` | Use the whole disk, not `DUSK.BIN` by itself. |
| THE GAME DISK ISN'T IN THE DRIVE | Put back the disk you started the game from: lands can't be loaded from another version's. |
| DISK ERROR | Is it write-protected? Is `DUSK.SAV` from before 0.14? |
| THERE'S NO SAVED GAME YET | You haven't saved on this disk, or the saved game's from before 0.14. |
| Odd colours | Set the monitor to RGB. |

## For programmers

How it works (scrolling, sound, memory banks, compression and the disk) is in the [technical brief](docs/TRICKS.md), which has no spoilers. How to build and change it is in [docs/TECHNICAL.md](docs/TECHNICAL.md). That page, the source and the [changelog](CHANGELOG.md) are **full of spoilers**.

Found a bug? Please open an issue.

## Credits

Made for the [coco-workshop](https://github.com/coco-workshop) by BlueTip, in conversation with Claude AI.

GPL-3.0-or-later: see [LICENSE](LICENSE).

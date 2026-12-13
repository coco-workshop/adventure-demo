# Changelog

**Spoilers!** This gives away the story. The [player's guide](README.md) doesn't.

All notable changes to this project are documented here. The project uses
vMAJOR.MINOR.PATCH versions (see [VERSION](VERSION)).

## [0.22.1] - 2026-12-13

### Changed
- **A faster music player:** it takes a fifth of the CPU while music plays, down from a quarter (measured in a town), and the music sounds the same. The tune now moves on from the GIME's vertical border interrupt, 60 times a second, and each voice's phase and step live in the player's own instructions, an idea from Simon Jonassen's DIPOLE. Dungeons scroll a little more smoothly (96% of steps on time, from 95%).

## [0.22.0] - 2026-12-13

### Added
- Buying and selling ask first: "BUY X FOR N GOLD? Y OR N", "SELL IT FOR N GOLD? Y OR N". What you can't afford is refused at once.
- A red skull next to the terrain's name in the status bar while you're in a dangerous place.

### Changed
- **No music outdoors**, only effects. With nothing to play, the music's timer is stopped there, which gives walking about a fifth of the CPU back: 96% of steps now take their 12 frames. "Greensleeves" and the lands' outdoor tunes are gone.
- The music in towns, dungeons, camps and battles is a bit over half as loud.
- A message in the status bar gives way to the status again after 4 seconds, if you stand still.

## [0.21.1] - 2026-12-09

### Changed
- **Road tiles:** the commonest bends of road in each land are now whole tiles of their own, with the trees and hills moved off the road instead of painted over. They're quicker to draw, so steps along roads are smoother.
- The disk is now full: all 68 granules are used.

## [0.21.0] - 2026-12-09

### Added
- **Roads**: winding roads join many of the towns, with forks and a few dead ends. Walking on one takes an hour a hex, and monsters keep off them while you can see them.
- **Secrets**: something's buried at each dead end and somewhere in each dangerous place. Search (X) outdoors to dig.
- **Dangerous places**: three in each land. You're warned as you go in; monsters there are tougher and drop loot more often.
- **Monsters in the sea**: a sea serpent, a sea spider or a drowned sailor may come up while you're in a boat.
- **Isles**: three or four small islands off each land, each with a chest, and something in the water guarding it.
- The version is on the first page, and loading a game says which version saved it (or "an older version").

### Changed
- The numbers on the hero page line up, right-aligned against the boxes.
- `DUSK.DAT` is now packed, leaving room on the disk for all this. Saves from 0.14 on still load.

## [0.20.0] - 2026-12-08

### Changed
- **The game's called The Long Dusk**, and the story now tells you why. Type `LOADM"DUSK"` to play. Its files are `DUSK.BIN`, `.DAT`, `.LND` and `.SAV`, but it can still use a saved game called `HEXMAP.SAV`.

## [0.19.0] - 2026-12-08

### Added
- **The Shadow Realm:** the stair under the dragon's hoard now leads to a land of its own. Four gates bar the way to the Shadow King, each opened by a stone and guarded by the shadow of someone you've beaten.
- **Allies:** for every two side quests you've finished, the Shadow King is a little weaker.

## [0.18.0] - 2026-12-08

### Added
- A second page to the story at the start, about the four lands.
- More clues: the keeper of the harbour where you land has something to say before the Sunstone's home, and the journal says which stones you still need.

## [0.17.0] - 2026-12-08

### Added
- **The four stones:** the story goes on after the Sunstone's home. Talk to the elder of Millbrook. It leads through all four lands, to a new last battle and ending.

### Changed
- **Balance.** Each land now has its own range of difficulty: the Green Isle stays easier once you've outgrown it, and the Burning Sands, Frozen North and Ashlands get harder in that order, whatever your level. Monsters there hit more often, so good armor no longer makes you untouchable.
- Those that guard dungeons, and the dragon, are much tougher.
- Spiders' poison and trolls' healing grow with them, from 1 a turn to 5.
- Potions heal 1 more for each level.
- Levels 12 to 20 take more experience, and side quests in the other lands give more. So do the monsters there, and they drop better things.

### Fixed
- Some chests in the Ashlands' dungeons couldn't be seen (in 0.16.0).

## [0.16.0] - 2026-12-08

### Added
- **Two more lands: the Frozen North and the Ashlands**, where rivers of lava bar the way. Ships sail between all four. Each has twelve towns, its own monsters and music, two dungeons, four side quests, three shrines and three treasures.
- Six more magic things.

### Changed
- The journal lists the side quests of the land you're in.
- Saved games hold all four lands. Games saved by 0.14 and 0.15 can still be loaded.

### Fixed
- Loading a game or sailing with another version's disk in the drive could have crashed the game. Now it says the game disk isn't there.

## [0.15.0] - 2026-12-08

### Changed
- Tighter text, 53 letters to a line rather than 40, and every screen laid out again to suit.

## [0.14.3] - 2026-12-08

### Fixed
- From day 100, the day ran into the hour, and with 100 health or more, that would have run into your gold.

## [0.14.2] - 2026-12-08

### Fixed
- The screen no longer flashes black in dungeons when you step on a trap or find a secret door.

## [0.14.1] - 2026-12-08

### Fixed
- Scraps of a town, battle or inventory screen could be left on the map, in two places north and south.

## [0.14.0] - 2026-12-08

### Added
- **Another land: the Burning Sands.** Take a ship there from any harbour, for 50 gold, and back again. It has its own map, twelve towns, scenery, monsters (mummies, scorpions, djinn) and music.
- Three dungeons there: a pyramid, a buried tomb and lost ruins.
- Four side quests, four magic things, three shrines and three treasures there.

### Changed
- `HEXMAP.SAV` is bigger, since it holds what you have explored in each land. Games saved by earlier versions can't be loaded, and an old `HEXMAP.SAV` can't be saved to.
- More monsters in the dungeons (46), and fewer above ground (66).

## [0.13.1] - 2026-12-08

### Changed
- Monsters get tougher as you go up in level, and are worth more experience.

## [0.13.0] - 2026-12-08

### Changed
- You can go up to level 20, rather than 10.

## [0.12.1] - 2026-12-08

### Removed
- The map's colours no longer change at dusk and by night, which was distracting.

## [0.12.0] - 2026-12-08

### Added
- **Magic:** five spells, learned as you go up in level. **B** opens your spellbook, and 4 casts in battle.
- **Livelier battles:** their own music, flashes and shakes, and monsters with tricks of their own.
- **Day and night:** the map darkens, and worse monsters come out.
- **Boats**, sold in harbours; **four islands** to sail to; and fishing.
- **Shrines, forgotten treasures and travelling merchants** out on the map, and four new magic items.

### Changed
- Prices line up in shops.
- 70 monsters at a time, rather than 72.
- Games saved by earlier versions can't be loaded.

## [0.11.2] - 2026-12-08

### Removed
- Starting with `DOS` or `RUN"HEXMAP"`, and automatically on a CoCoSDC. `LOADM"HEXMAP"` is all you need.

## [0.11.1] - 2026-12-08

### Added
- `LOADM"HEXMAP"` starts the game by itself: no need for `EXEC`.

### Changed
- RESET starts BASIC afresh.

## [0.11.0] - 2026-12-08

### Added
- **An easier start:** type `DOS` or `RUN"HEXMAP"`. A CoCoSDC can start the game when it's turned on.
- A title and dots while it loads.

## [0.10.0] - 2026-12-08

### Added
- **Music for each place:** a jig in towns, something lurking in dungeons, and a lullaby when you camp under the stars. Outdoors it's still Greensleeves.

## [0.9.0] - 2026-12-08

### Added
- **Dungeons:** four to explore, each with chests and a boss, and the dragon's lair is now one too.
- **Traps and secret doors** in them. You may spot them, or search with **X**.
- **Side quests:** eight, from townsfolk, and a journal (**J**).
- **Six new magic items**, found only in dungeons.
- **A game menu** (**F1** or **Enter**): save, load, help, journal, music and scrolling.
- **Pictures that move:** firelight and twinkling stars at camp, smoke, waves and a forge in towns.

### Changed
- Help is on **?**, and lists saving and loading separately.
- The map's screen memory is smaller, to make room. 72 monsters at a time, rather than 78.
- Games saved by 0.8.0 can't be loaded.

## [0.8.0] - 2026-12-08

### Added
- **Help** (**?** or **F1** on the map): three pages, on the keys, your gear and staying alive.

## [0.7.0] - 2026-12-08

### Added
- **Rations and hunger:** eat (**F**, or **E** in the inventory) at least once a day. Every shop sells food.
- **Hunting and foraging** (**H**), which depends on the terrain and your WIS.
- **Camping** (**C**) to rest, with a chance of being attacked in the night.

### Changed
- In shops, 8 sells things.
- 78 monsters at a time, rather than 80, to make room in the saved game.
- Games saved by 0.6.0 can't be loaded.

## [0.6.0] - 2026-12-08

### Added
- **Six stats:** STR, DEX, INT, CON, WIS and CHA, rolled when you start. Each changes how you fight, heal or shop, and you raise one at every even level.
- **An inventory screen** (**I**), with ten slots for what you wear, a pack of fifteen, your stats and your quest. You can drink potions there, too.
- **24 things to wear or wield**, with pictures. Each sort of town has two kinds of shop, now selling six things, and shops buy what you don't want. Monsters sometimes have treasure.
- Critical hits.

### Changed
- What you wear decides your chances in battle, rather than a sword, shield and mail you did or didn't have.
- The dragon is tougher: 120 health, and hits for up to 22.
- The status bar no longer has pages for gear, experience and the quest, which are on the inventory screen.
- 80 monsters again.
- Games saved by 0.5.0 can't be loaded.

## [0.5.0] - 2026-12-08

### Added
- **A quest:** a dragon has stolen the Sunstone. Find out where it is, win it back and bring it home. There is a story at the start and an ending, and you can play on afterwards.
- **Levels:** battles earn experience, for ten levels of more health and harder hits.
- **Four new monsters:** spider, bandit, ogre, and the dragon. Tougher ones appear as you go up in level.
- **New gear:** a battle axe and chain mail.
- **Harbours and hill forts:** towns by the sea or the hills have their own pictures, and sell different things.

### Changed
- **I** steps through inventory, experience and the quest.
- Towns, battles and pictures are now in a second file, `HEXMAP.DAT`, which must be on the disk and takes a few seconds more to load.
- The messages that end a battle wait for space, so mashing 1 doesn't skip them.
- 72 monsters at a time, rather than 80, and a smaller screen buffer, to make room.
- Games saved by 0.4.0 can't be loaded.

## [0.4.0] - 2026-12-07

### Added
- **Fog of war:** the zoomed-out map starts dark, and shows only what has been on the close-up screen, with a fuzzy edge. It is saved with your game.

### Changed
- **Mountains can be crossed.** Each takes 5 hours, 1 time in 4 you slip and lose a point of health (never your last), and trolls live there.
- Games saved by 0.3.0 can't be loaded, as they have no fog.

## [0.3.0] - 2026-12-07

### Added
- **Saved games:** **K** saves and **L** loads, to a file called `HEXMAP.SAV` on the game disk. One game is kept. The game only ever writes to that file, and refuses a save that is damaged or from a different map.

## [0.2.0] - 2026-12-07

### Changed
- **A bigger world:** a new island on a 128×128 map, four times the size, with 20 towns and 80 monsters (was 9 and 24).
- **Screen memory wraps in both directions**, so the map can be taller than the buffer. Hexes near a seam in the buffer are drawn twice.
- **The map is packed on disk** and unpacked into its own two pages at the start, which frees room in the main program. Any `map.txt` that packs to 4096 bytes or less will do.
- The zoomed-out map shows each hex 2 pixels wide and 1½ tall, with towns in white.
- Monsters draw faster, and take their turn in time that was idle.

### Fixed
- Losing a battle could draw the map over the battle screen while it was still showing.

## [0.1.0] - 2026-12-07

First version in this repository (the test disk called HEXMAP10).

### Added
- **Map:** a 64×64 hex island that scrolls in every direction with the GIME's scroll registers, and a player who walks from hex to hex. Smooth or coarse scrolling (**T**).
- **Zoom:** the whole island on one screen (**Z** or **M**); you can walk while zoomed out.
- **Sound:** two-voice background music ("Greensleeves", **N** for on and off) and eight sound effects.
- **Status bar:** terrain, day and hour, health and gold, shown while you stand still; **I** shows what you are carrying.
- **Towns:** nine, each with an inn, a shop and a rumour of where another town lies.
- **Monsters:** wolves, goblins, skeletons and trolls that roam the map and chase you, with battles on their own screen.

# The Long Dusk — a hex-map adventure for the Tandy Color Computer 3

Once, the sun never rose: the Long Dusk. Then the Sunstone was lit, and there was day. Now a dragon has stolen it. Explore an island of hexes, visit its towns, fight what you meet on the way, and bring the stone home. Written in 6809 assembly for the CoCo 3, in conversation with Claude AI.

![The story so far](docs/images/intro.png)
![Monsters near a town](docs/images/map.png)
![A town](docs/images/town.png)
![A hill fort](docs/images/fort.png)
![The dragon](docs/images/dragon.png)
![The inventory](docs/images/inventory.png)
![Camping](docs/images/camp.png)
![A dungeon](docs/images/dungeon.png)
![An island](docs/images/island.png)
![The Burning Sands](docs/images/desert.png)
![The Frozen North](docs/images/north.png)
![The Ashlands](docs/images/ash.png)
![The Shadow Realm](docs/images/realm.png)
![A merchant](docs/images/merchant.png)
![The island, partly explored](docs/images/fog.png)

## What it is

- **Graphics:** 320×200, 16 colours. The hardware does the scrolling, so walking uses about half the CPU with music playing.
- **The quest:** talk to the folk of Millbrook, where you start, to learn where to go first. The inventory screen reminds you. When the Sunstone is home, talk to the elder again: there are three more stones to find, one in each of the other lands, and then whoever sent the dragon, in a land of shadows. Those you've helped will help you there: every two side quests you finish make the last enemy weaker.
- **The island:** 128×128 hexes, sea included, of sand, grass, forest, hills, mountains and water. Water can't be crossed. Mountains take 5 hours, hills 3, sand and forest 2, grass and towns 1. In the mountains, 1 time in 4 you slip and lose a point of health.
- **Fog of war:** the zoomed-out map shows only what you have seen.
- **Towns:** twenty: villages, harbours and hill forts. Rest at the inn (restores health, with supper, and sleeps until 8 AM), shop, or hear which way another town lies. All sell potions; villages have simple gear, harbours cloaks, boots and charms, and forts the best weapons and armor.
- **Monsters:** 66 at a time, and 64 in the dungeons. They act when you take a step; those nearby chase you, and dead ones are replaced in time. They keep out of towns.

  | Monster | Found in | Health | Hits for | Gold | Experience |
  |---|---|---|---|---|---|
  | Wolf | grass, forest | 6 | 1-3 | 2-5 | 2 |
  | Spider | sand, forest | 7 | 1-4 | 1-4 | 3 |
  | Goblin | anywhere but mountains | 8 | 1-4 | 4-11 | 3 |
  | Skeleton | sand, hills, mountains | 12 | 1-5 | 8-15 | 5 |
  | Bandit | sand, grass, forest | 14 | 1-5 | 12-27 | 6 |
  | Troll | hills, mountains | 20 | 1-7 | 20-35 | 10 |
  | Ogre | hills, mountains | 28 | 1-9 | 30-45 | 16 |
  | Goblin King | goblin warren | 38 | 1-12 | 50-81 | 25 |
  | Spider Queen | spider den | 44 | 1-11 | 40-71 | 30 |
  | Bone King | crypt | 48 | 1-12 | 50-81 | 35 |
  | Ogre Chief | old mine | 50 | 1-12 | 60-91 | 40 |
  | Dragon | its lair | 170 | 1-31 | 200-263 | 100 |

- **Another land:** ships sail from any harbour to the Burning Sands, or any other land, for 50 gold. It's as big as the island, with twelve towns and three dungeons (a pyramid, a buried tomb and lost ruins). Some monsters look different there: jackals, gnolls, scorpions, mummies, djinn and sand giants fight like wolves, goblins, spiders, skeletons, trolls and ogres. The dungeons' guards are the Pharaoh, the Scorpion King and the Djinn Lord.
- **And two more:** the Frozen North (white wolves, yetis and frost giants; an ice cavern and Frosthold) and the Ashlands (hellhounds, flame spirits and salamanders; lava tubes and the Fire Temple), where not even a boat can cross the lava.
- **Side quests:** eight on the island and four in each other land, from townsfolk who need wolves slain, letters carried or treasures found. **J** shows your journal.
- **Dungeons:** an old mine, a crypt, a spider den, a goblin warren and the dragon's lair. Press Space to go in, and at the way out to leave. Each has chests, one of them well guarded, and monsters that don't come back. Time passes slowly: an hour every 4 steps.
- **Traps and secret doors:** you may spot a trap (40%) or secret door (20%) next to you as you go, or search (**X**) for those within 2 hexes (70% and 65%); WIS helps you notice them and INT search. Stepping on a trap you've spotted tries to disarm it (65%), and on one you haven't, to jump clear (35%), both helped by DEX. Otherwise it costs you 2-9 health, though never your last. Secret doors lead to rooms you can't otherwise see.
- **Magic:** you have 4 magic, and 2 more for each level and each point of INT bonus. An inn restores it all, and camping half.

  | Spell | Level | Magic | What it does |
  |---|---|---|---|
  | Heal | 1 | 3 | restores 8 health, and more by level and WIS |
  | Fireball | 2 | 4 | 6-15 damage, and more by level and INT (in battle) |
  | Light | 3 | 2 | finds traps and secret doors within 4 hexes |
  | Freeze | 4 | 5 | a monster misses two turns (in battle) |
  | Teleport Home | 5 | 8 | takes you to Millbrook (or the port you came to) |

- **Boats:** harbours sell a folding boat. With one, you can walk out onto the water, and fish there. Four islands are waiting.
- **Shrines and treasures:** six of each on the mainland and the islands, and three of each in every other land. Each shrine raises a stat by 2, once, and makes you well.
- **Merchants:** 1 step in 90, by day, you meet one, with rings and charms to sell.
- **Night:** monsters that turn up between 8 PM and 6 AM are worse.
- **Your hero:** you roll six stats at the start, four dice each less the lowest. 10 or 11 is average, and every 2 points above or below is worth +1 or -1 (the bonus).

  | Stat | Each bonus point gives |
  |---|---|
  | STR | 1 more damage |
  | DEX | 5% more chance to hit, dodge and run away |
  | INT | 5% more chance of a critical hit, for double damage (5% to begin with) |
  | CON | 3 health |
  | WIS | 2 more health from a potion (10, and 1 a level, to begin with), better hunting and safer camping |
  | CHA | 5% off in shops |

- **Gear:** ten slots (a ring on each hand, gloves, helmet, left weapon, right weapon or shield, armor, boots, necklace and cloak) and a pack of fifteen. 44 things to find or buy, listed in [tools/genitems.py](tools/genitems.py). Each point of defense makes monsters 5% less likely to hit, and each of armor takes 1 off a hit. A weapon in the right hand adds half its least damage. Shops buy things at half price.
- **Food:** carry up to 20 rations, sold everywhere. Eat at least once a day: after 24 hours you're hungry, and camping does you no good; after 48 you're starving, and each step costs a point of health, though never your last. A meal also restores 2 health.
- **Hunting and foraging:** takes 4 hours, once in each place. Forest is easiest, then grass, sand and hills, with mountains hardest, and WIS helps. Done well, it's two rations. 1 time in 8, something hunts you instead.
- **Camping:** 8 hours' sleep, anywhere but a town or a way into a dungeon. With a ration for supper, it restores half your health; without, a quarter. There's a 25% chance of being attacked in the night, or 40% in forest, hills and mountains, less 5% for each point of WIS bonus.
- **Battles:** with no bonuses you hit 75% of the time and monsters 65%, though never less than 20%. Running away works 60% of the time, but never from the dragon, which is also better at hitting. 1 time in 3, when they hit, spiders poison you (1 to 5 health a turn for the rest of the battle), bandits steal 8 gold, ogres hit twice as hard, and the dragon breathes fire, which armor can't stop. Trolls heal 1 to 5 health a turn. 1 monster in 5 may have treasure, except wolves. If you lose, you wake in Millbrook (or the port you came to) next morning with half your gold.
- **Levels:** twenty. You need 10, 25, 45, 75, 115, 165, 225, 300 and 400 experience for levels 2 to 10, then 510, 640, 800, 1000, 1250, 1550, 1850, 2250, 2700 and 3300. Each adds 4 health, or 2 after the tenth. Even levels let you raise a stat by 1, and odd ones add 1 to your damage.
- **How monsters grow:** with each level you gain after the second, they get a quarter more of the health, damage and experience listed above, and 3% more chance to hit. But each land has its limits: from 0 to 8 times on the Green Isle, 8 to 11 in the Burning Sands, 11 to 14 in the Frozen North and 14 to 17 in the Ashlands, and 15 to 18 in the Shadow Realm. Those that guard dungeons grow half as much.
- **Sound:** two-voice music (one tune outdoors, and others for towns, dungeons, camping and battles) and eight effects, played through the DAC from the GIME's timer interrupt.
- **Saved games:** one, in `DUSK.SAV` on the game disk. Your position, stats and belongings are saved, the monsters, and what you have explored.

## Running it

The game needs a **CoCo 3 with 512K** and a disk drive, CoCoSDC or emulator. An RGB monitor shows the colours as intended.

| File | Use |
|---|---|
| [release/DUSK.dsk](release/DUSK.dsk) | RS-DOS disk. Type `LOADM"DUSK"`, and the game starts by itself. |
| [release/DUSK.BIN](release/DUSK.BIN) | The main program as a plain DECB binary. It needs `DUSK.DAT` and `DUSK.LND` from the disk above, and `DUSK.SAV` for saving. |

On a CoCoSDC, first type `DRIVE 0,"DUSK.DSK"`. RESET quits the game and starts BASIC afresh.

### Keys

| Key | Action |
|---|---|
| Q W E / A S D | walk NW, N, NE / SW, S, SE |
| Arrows | walk: hold two for diagonals; ← or → alone zigzags along a row |
| Walk into a monster | fight it |
| 1 to 8 | choose from a menu, in towns and battles |
| Space | enter or leave a town or dungeon |
| I | your stats, gear and quest: arrows or WASD to choose, Space to put on or take off, R for the right hand, X to drop, P to drink a potion, E to eat, I when done |
| C | camp (Y to confirm) |
| F | eat |
| H | hunt or forage |
| X | search, in a dungeon |
| B | spellbook |
| J | journal |
| F1 or Enter | menu: save, load, help, journal, music and scrolling |
| ? | help |
| K / L | save / load (Y to confirm) |
| Z or M | zoom out to the island map, or back in |
| N | music on or off |
| T | smooth or coarse scrolling |

The right joystick also walks, once you have pressed its button, which zooms too. Reading it can make the sound tick faintly, as both use the DAC.

## How it works

- **Scrolling:** the screen is the GIME's 256-byte-wide virtual screen. Columns wrap round every 256 bytes, and rows every 984, and are redrawn as they come into view. The GIME can't wrap rows itself, so hexes in the first screenful after a seam are drawn twice, there and 984 rows on, and the view can run straight over it. A margin of hexes is kept drawn just off the screen, so a move in any direction can start at once; the new margin is drawn during the move, a few hexes a frame.
- **Moving pictures:** the fire, stars, smoke and water are colour cycling. Each picture keeps a few of the 16 colours for it.
- **Status bar:** the GIME scrolls the whole screen, so the bar is drawn over the map only while you stand still, and what was under it is put back before you move.
- **Town and battle screens:** drawn on four pages of the map's screen memory that are far from the view, and so free.
- **Fog of war:** walking only notes what has been seen, a bit for each hex. The zoomed-out map is brought up to date when you zoom.
- **Saving:** done with Disk BASIC's own disk routine (DSKCON), so it should work with any drive BASIC can use. BASIC stays in memory in pages `$3C-$3F`, and the game leaves its variables alone.
- **Lands:** `DUSK.LND` holds each land's packed map, and everything else that's different there: tiles, names, monsters, pictures, the tune. The build makes the whole game once for each land, finds the bytes that differ, and those are what's loaded over the top when you sail.
- **Monsters:** a monster's hex has bit 7 set in the map, so it is drawn along with its hex.
- **Starting up:** the last thing `LOADM` loads is a jump to the game, in a RAM hook that BASIC calls to print `OK`.
- **Banks:** towns, battles, the inventory, dungeons and pictures are in `DUSK.DAT`. The game's first act is to load it, through DSKCON, into pages of its own, and it swaps them in at `$6000` as needed.
- **Memory:**

  | Where | What |
  |---|---|
  | `$0E00-$4FFF` | main program, starting with the music player in its own direct page |
  | `$5000-$5FFF` | the packed map and start-up code when loaded; then wave tables |
  | `$6000-$7FFF` | monsters and fog; or bank B, E, F or G |
  | pages `$00-$26` | the map's screen |
  | page `$27` | what has been seen of each land |
  | page `$28` | bank B: towns, battles and camping |
  | pages `$29-$2A` | packed pictures, and monsters drawn in battle |
  | page `$2B` | bank E: the inventory, and rolling your hero |
  | page `$2C` | bank F: chests, traps, side quests, the journal, the menu and the tunes |
  | pages `$2D-$2E` | the dungeons, all on one 128x128 map |
  | page `$2F` | bank G: magic, shrines, treasures, help, and saving, loading and sailing |
  | pages `$30-$31` | the map |
  | pages `$32-$35` | the zoomed-out map |
  | page `$36` | the status bar's work space |
  | page `$37` | fog of war |
  | pages `$38-$3B` | the program |
  | pages `$3C-$3F` | BASIC, for saving games |

## Building

Python 3 is all you need. The assembler is included.

```
python3 tools/build.py                # generate, assemble, write release/
gcc -O2 -w -o test/emu test/emu.c     # the test emulator
python3 test/walk.py                  # random walks, checking the screens
```

| To change | Edit |
|---|---|
| the maps | [src/map.txt](src/map.txt) and [src/desert.txt](src/desert.txt), [north.txt](src/north.txt), [ash.txt](src/ash.txt) and [realm.txt](src/realm.txt) (128×128, as below), or make new ones with `python3 tools/genmap.py SEED`, or `desert`, `north`, `ash` or `realm` before the seed |
| what lands there are | [tools/lands.py](tools/lands.py) |
| tiles, the player, time to cross each terrain | [tools/gengfx.py](tools/gengfx.py) |
| monsters | [tools/genmon.py](tools/genmon.py); how they behave: [src/mon.asm](src/mon.asm); battles: [src/battle.asm](src/battle.asm) |
| towns | [tools/gentown.py](tools/gentown.py) (pictures and names); prices, the quest and text: [src/town.asm](src/town.asm) |
| things to own, shops and treasure | [tools/genitems.py](tools/genitems.py) |
| dungeons and side quests | [tools/gendung.py](tools/gendung.py); traps and searching: [src/bankf.asm](src/bankf.asm) |
| the story of the four stones | [tools/genstory.py](tools/genstory.py) and [src/story.asm](src/story.asm) |
| spells | [src/magic.asm](src/magic.asm) |
| what stats do | [src/hero.asm](src/hero.asm) |
| levels | `xptab` in [src/status.asm](src/status.asm), and [src/battle.asm](src/battle.asm) |
| music and effects | [tools/genmusic.py](tools/genmusic.py) and [tools/gensfx.py](tools/gensfx.py) |

In `map.txt`: `~` deep water, `-` shallows, `s` sand, `.` grass, `f` forest, `h` hills, `m` mountain, `T` town, `@` the town you start in, `W` the warden's town, `C` the dragon's lair, `1` to `4` the other dungeons (one each of those), `+` a shrine, `X` a treasure (six each). In the others, there's no `W` or `C`, `@` is the port, and there are three each of `+` and `X`. The dungeons are `5` to `7` in `desert.txt`, `8` and `9` in `north.txt`, and `A` and `B` in `ash.txt`, where `-` is lava. In `realm.txt`, `-` is the void, and the `+`s are, from the top, the Shadow King, four gates and the stair back. The edge must be water.

The `.asm` files that say "Generated" at the top are rewritten by every build.

## Licence

GPL-3.0-or-later; see [LICENSE](LICENSE).

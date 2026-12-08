# HEXMAP — a hex-map adventure demo for the Tandy Color Computer 3

A dragon has stolen the Sunstone. Explore an island of hexes, visit its towns, fight what you meet on the way, and bring the stone home. Written in 6809 assembly for the CoCo 3, in conversation with Claude AI.

![Monsters near a town](docs/images/map.png)
![A town](docs/images/town.png)
![A hill fort](docs/images/fort.png)
![The dragon](docs/images/dragon.png)
![The island, partly explored](docs/images/fog.png)

## What it is

- **Graphics:** 320×200, 16 colours. The hardware does the scrolling, so walking uses about half the CPU with music playing.
- **The quest:** talk to the folk of Millbrook, where you start, to learn where to go first. The **I** key reminds you. It ends when the Sunstone is home, but you can play on.
- **The island:** 128×128 hexes, sea included, of sand, grass, forest, hills, mountains and water. Water can't be crossed. Mountains take 5 hours, hills 3, sand and forest 2, grass and towns 1. In the mountains, 1 time in 4 you slip and lose a point of health.
- **Fog of war:** the zoomed-out map shows only what you have seen.
- **Towns:** twenty: villages, harbours and hill forts. Rest at the inn (restores health, and sleeps until 8 AM), shop, or hear which way another town lies. All sell potions; villages sell swords and shields, harbours battle axes and shields, and forts battle axes and chain mail.
- **Monsters:** 72 at a time. They act when you take a step; those nearby chase you, and dead ones are replaced in time. They keep out of towns.

  | Monster | Found in | Health | Hits for | Gold | Experience |
  |---|---|---|---|---|---|
  | Wolf | grass, forest | 6 | 1-3 | 2-5 | 2 |
  | Spider | sand, forest | 7 | 1-4 | 1-4 | 3 |
  | Goblin | anywhere but mountains | 8 | 1-4 | 4-11 | 3 |
  | Skeleton | sand, hills, mountains | 12 | 1-5 | 8-15 | 5 |
  | Bandit | sand, grass, forest | 14 | 1-5 | 12-27 | 6 |
  | Troll | hills, mountains | 20 | 1-7 | 20-35 | 10 |
  | Ogre | hills, mountains | 28 | 1-9 | 30-45 | 16 |
  | Dragon | its cave | 90 | 1-20 | 200-263 | 100 |

- **Battles:** you hit 3 times in 4, for 1-4 with your knife, 3-8 with a sword or 5-12 with a battle axe. Monsters hit 65% of the time, or 45% if you have a shield, and chain mail takes 2 off each hit. A potion restores 10 health, and running away works 6 times in 10, but never from the dragon. If you lose, you wake in Millbrook next morning with half your gold.
- **Levels:** ten. You need 10, 25, 45, 75, 115, 165, 225, 300 and 400 experience for levels 2 to 10. Each adds 4 health, and every second one adds 1 to your hits. Monsters met later are tougher as you go up.
- **Sound:** two-voice music and eight effects, played through the DAC from the GIME's timer interrupt.
- **Saved games:** one, in `HEXMAP.SAV` on the game disk. Your position, stats and belongings are saved, the monsters, and what you have explored.

## Running it

The game needs a **CoCo 3 with 512K** and a disk drive, CoCoSDC or emulator. An RGB monitor shows the colours as intended.

| File | Use |
|---|---|
| [release/HEXMAP.dsk](release/HEXMAP.dsk) | RS-DOS disk. Type `LOADM"HEXMAP":EXEC`. |
| [release/HEXMAP.BIN](release/HEXMAP.BIN) | The main program as a plain DECB binary. It needs `HEXMAP.DAT` from the disk above, and `HEXMAP.SAV` for saving. |

On a CoCoSDC, first type `DRIVE 0,"HEXMAP.DSK"`. RESET quits the game; to play again, `LOADM` it again.

### Keys

| Key | Action |
|---|---|
| Q W E / A S D | walk NW, N, NE / SW, S, SE |
| Arrows | walk: hold two for diagonals; ← or → alone zigzags along a row |
| Walk into a monster | fight it |
| 1 2 3 4 | choose from a menu, in towns and battles |
| Space | enter or leave a town, or go into the cave |
| I | on the status bar: inventory, then experience, then the quest |
| K / L | save / load (Y to confirm) |
| Z or M | zoom out to the island map, or back in |
| N | music on or off |
| T | smooth or coarse scrolling |

The right joystick also walks, once you have pressed its button, which zooms too. Reading it can make the sound tick faintly, as both use the DAC.

## How it works

- **Scrolling:** the screen is the GIME's 256-byte-wide virtual screen. Columns wrap round every 256 bytes, and rows every 1152, and are redrawn as they come into view. The GIME can't wrap rows itself, so hexes in the first screenful after a seam are drawn twice, there and 1152 rows on, and the view can run straight over it. A margin of hexes is kept drawn just off the screen, so a move in any direction can start at once; the new margin is drawn during the move, a few hexes a frame.
- **Status bar:** the GIME scrolls the whole screen, so the bar is drawn over the map only while you stand still, and what was under it is put back before you move.
- **Town and battle screens:** drawn on four pages of the map's screen memory that are far from the view, and so free.
- **Fog of war:** walking only notes what has been seen, a bit for each hex. The zoomed-out map is brought up to date when you zoom.
- **Saving:** done with Disk BASIC's own disk routine (DSKCON), so it should work with any drive BASIC can use. BASIC stays in memory in pages `$3C-$3F`, and the game leaves its variables alone.
- **Monsters:** a monster's hex has bit 7 set in the map, so it is drawn along with its hex.
- **Banks:** towns, battles and pictures are in `HEXMAP.DAT`. The game's first act is to load it, through DSKCON, into pages of its own, and it swaps them in at `$6000` as needed.
- **Memory:**

  | Where | What |
  |---|---|
  | `$0E00-$4FFF` | main program, starting with the music player in its own direct page |
  | `$5000-$5FFF` | the packed map when loaded; then wave tables, built at the start |
  | `$6000-$7FFF` | monsters, fog, saving and loading; or bank B |
  | pages `$00-$2B` | the map's screen |
  | page `$2C` | bank B: towns, battles and the quest |
  | pages `$2D-$2E` | packed town pictures, and monsters drawn in battle |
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
| the map | [src/map.txt](src/map.txt) (128×128, as below), or make a new island with `python3 tools/genmap.py SEED` |
| tiles, the player, time to cross each terrain | [tools/gengfx.py](tools/gengfx.py) |
| monsters | [tools/genmon.py](tools/genmon.py); how they behave: [src/mon.asm](src/mon.asm); battles: [src/battle.asm](src/battle.asm) |
| towns | [tools/gentown.py](tools/gentown.py) (pictures and names); prices, the quest and text: [src/town.asm](src/town.asm) |
| levels | `xptab` in [src/status.asm](src/status.asm), and [src/battle.asm](src/battle.asm) |
| music and effects | [tools/genmusic.py](tools/genmusic.py) and [tools/gensfx.py](tools/gensfx.py) |

In `map.txt`: `~` deep water, `-` shallows, `s` sand, `.` grass, `f` forest, `h` hills, `m` mountain, `T` town, `@` the town you start in, `W` the warden's town, `C` the dragon's cave (one each of those three). The edge must be water.

The `.asm` files that say "Generated" at the top are rewritten by every build.

## Licence

GPL-3.0-or-later; see [LICENSE](LICENSE).

# The Long Dusk: how it works, and how to change it

**Spoilers!** This page, the source and the [changelog](../CHANGELOG.md) give away the story. If you want to play it first, go back to the [player's guide](../README.md).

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
| the maps | [src/map.txt](../src/map.txt) and [src/desert.txt](../src/desert.txt), [north.txt](../src/north.txt), [ash.txt](../src/ash.txt) and [realm.txt](../src/realm.txt) (128×128, as below), or make new ones with `python3 tools/genmap.py SEED`, or `desert`, `north`, `ash` or `realm` before the seed |
| what lands there are | [tools/lands.py](../tools/lands.py) |
| tiles, the player, time to cross each terrain | [tools/gengfx.py](../tools/gengfx.py) |
| monsters | [tools/genmon.py](../tools/genmon.py); how they behave: [src/mon.asm](../src/mon.asm); battles: [src/battle.asm](../src/battle.asm) |
| towns | [tools/gentown.py](../tools/gentown.py) (pictures and names); prices, the quest and text: [src/town.asm](../src/town.asm) |
| things to own, shops and treasure | [tools/genitems.py](../tools/genitems.py) |
| dungeons and side quests | [tools/gendung.py](../tools/gendung.py); traps and searching: [src/bankf.asm](../src/bankf.asm) |
| the story of the four stones | [tools/genstory.py](../tools/genstory.py) and [src/story.asm](../src/story.asm) |
| spells | [src/magic.asm](../src/magic.asm) |
| what stats do | [src/hero.asm](../src/hero.asm) |
| levels | `xptab` in [src/status.asm](../src/status.asm), and [src/battle.asm](../src/battle.asm) |
| music and effects | [tools/genmusic.py](../tools/genmusic.py) and [tools/gensfx.py](../tools/gensfx.py) |

In `map.txt`: `~` deep water, `-` shallows, `s` sand, `.` grass, `f` forest, `h` hills, `m` mountain, `T` town, `@` the town you start in, `W` the warden's town, `C` the dragon's lair, `1` to `4` the other dungeons (one each of those), `+` a shrine, `X` a treasure (six each). In the others, there's no `W` or `C`, `@` is the port, and there are three each of `+` and `X`. The dungeons are `5` to `7` in `desert.txt`, `8` and `9` in `north.txt`, and `A` and `B` in `ash.txt`, where `-` is lava. In `realm.txt`, `-` is the void, and the `+`s are, from the top, the Shadow King, four gates and the stair back. The edge must be water.

The `.asm` files that say "Generated" at the top are rewritten by every build.

## The numbers

- **Traps and secret doors:** you may spot a trap (40%) or secret door (20%) next to you as you go, or search (**X**) for those within 2 hexes (70% and 65%); WIS helps you notice them and INT search. Stepping on a trap you've spotted tries to disarm it (65%), and on one you haven't, to jump clear (35%), both helped by DEX. Otherwise it costs you 2-9 health, though never your last. Secret doors lead to rooms you can't otherwise see.
- **Battles:** with no bonuses you hit 75% of the time and monsters 65%, though never less than 20%. Running away works 60% of the time, but never from the dragon, which is also better at hitting. 1 time in 3, when they hit, spiders poison you (1 to 5 health a turn for the rest of the battle), bandits steal 8 gold, ogres hit twice as hard, and the dragon breathes fire, which armor can't stop. Trolls heal 1 to 5 health a turn. 1 monster in 5 may have treasure, except wolves. If you lose, you wake in Millbrook (or the port you came to) next morning with half your gold.
- **Levels:** twenty. You need 10, 25, 45, 75, 115, 165, 225, 300 and 400 experience for levels 2 to 10, then 510, 640, 800, 1000, 1250, 1550, 1850, 2250, 2700 and 3300. Each adds 4 health, or 2 after the tenth. Even levels let you raise a stat by 1, and odd ones add 1 to your damage.
- **How monsters grow:** with each level you gain after the second, they get a quarter more of the health, damage and experience listed above, and 3% more chance to hit. But each land has its limits: from 0 to 8 times on the Green Isle, 8 to 11 in the Burning Sands, 11 to 14 in the Frozen North and 14 to 17 in the Ashlands, and 15 to 18 in the Shadow Realm. Those that guard dungeons grow half as much.

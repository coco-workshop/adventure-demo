# The Long Dusk: building it, and changing it

**Spoilers!** This page, the source and the [changelog](../CHANGELOG.md) give away the story. If you want to play it first, go back to the [player's guide](../README.md).

How it works (graphics, sound, banks, memory, compression and disk) is in the [technical brief](TRICKS.md).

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
| roads, dangerous places, what's buried and what's on the isles; road tiles | [tools/genroads.py](../tools/genroads.py); digging: [src/finds.asm](../src/finds.asm) |
| monsters | [tools/genmon.py](../tools/genmon.py); how they behave: [src/mon.asm](../src/mon.asm); battles: [src/battle.asm](../src/battle.asm) |
| towns | [tools/gentown.py](../tools/gentown.py) (pictures and names); prices, the quest and text: [src/town.asm](../src/town.asm) |
| things to own, shops and treasure | [tools/genitems.py](../tools/genitems.py) |
| dungeons and side quests | [tools/gendung.py](../tools/gendung.py); traps and searching: [src/bankf.asm](../src/bankf.asm) |
| the story of the four stones | [tools/genstory.py](../tools/genstory.py) and [src/story.asm](../src/story.asm) |
| spells | [src/magic.asm](../src/magic.asm) |
| what stats do | [src/hero.asm](../src/hero.asm) |
| levels | `xptab` in [src/status.asm](../src/status.asm), and [src/battle.asm](../src/battle.asm) |
| music and effects | [tools/genmusic.py](../tools/genmusic.py) and [tools/gensfx.py](../tools/gensfx.py) |

In `map.txt`: `~` deep water, `-` shallows, `s` sand, `.` grass, `f` forest, `h` hills, `m` mountain, `T` town, `@` the town you start in, `W` the warden's town, `C` the dragon's lair, `1` to `4` the other dungeons (one each of those), `+` a shrine, `X` a treasure (six each), `Y` an isle's chest. In the others, there's no `W` or `C`, `@` is the port, and there are three each of `+` and `X`. The dungeons are `5` to `7` in `desert.txt`, `8` and `9` in `north.txt`, and `A` and `B` in `ash.txt`, where `-` is lava. In `realm.txt`, `-` is the void, and the `+`s are, from the top, the Shadow King, four gates and the stair back. The edge must be water.

The `.asm` files that say "Generated" at the top are rewritten by every build.

## The numbers

- **Traps and secret doors:** you may spot a trap (40%) or secret door (20%) next to you as you go, or search (**X**) for those within 2 hexes (70% and 65%); WIS helps you notice them and INT search. Stepping on a trap you've spotted tries to disarm it (65%), and on one you haven't, to jump clear (35%), both helped by DEX. Otherwise it costs you 2-9 health, though never your last. Secret doors lead to rooms you can't otherwise see.
- **Roads, digging and danger:** a road hex takes an hour to cross, whatever's under it. Monsters keep off roads that are in view. Digging (**X** outdoors) takes an hour, and finds what's buried at each dead end of a road and in the middle of each dangerous place: gold or a thing, once. In a dangerous place (three per land, up to 5 hexes from the middle) monsters have 4 more steps of growth (below) and have treasure 1 time in 2. On the sea in a boat, 1 step in 30 brings a sea serpent, sea spider or drowned sailor; each isle's chest is guarded by one of them.
- **Battles:** with no bonuses you hit 75% of the time and monsters 65%, though never less than 20%. Running away works 60% of the time, but never from the dragon, which is also better at hitting. 1 time in 3, when they hit, spiders poison you (1 to 5 health a turn for the rest of the battle), bandits steal 8 gold, ogres hit twice as hard, and the dragon breathes fire, which armor can't stop. Trolls heal 1 to 5 health a turn. 1 monster in 5 may have treasure, except wolves. If you lose, you wake in Millbrook (or the port you came to) next morning with half your gold.
- **Levels:** twenty. You need 10, 25, 45, 75, 115, 165, 225, 300 and 400 experience for levels 2 to 10, then 510, 640, 800, 1000, 1250, 1550, 1850, 2250, 2700 and 3300. Each adds 4 health, or 2 after the tenth. Even levels let you raise a stat by 1, and odd ones add 1 to your damage.
- **How monsters grow:** with each level you gain after the second, they get a quarter more of the health, damage and experience listed above, and 3% more chance to hit. But each land has its limits: from 0 to 8 times on the Green Isle, 8 to 11 in the Burning Sands, 11 to 14 in the Frozen North and 14 to 17 in the Ashlands, and 15 to 18 in the Shadow Realm. Those that guard dungeons grow half as much.

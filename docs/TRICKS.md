# The Long Dusk: technical brief

How a 1.79 MHz 8-bit computer gets a scrolling world, music and five maps' worth of game out of 512K and one floppy disk. (No spoilers. To build or change the game, see [TECHNICAL.md](TECHNICAL.md), which has some.)

| | |
|---|---|
| Machine | CoCo 3: 6809 at 1.79 MHz, GIME graphics, 512K, no sprites, no blitter, no sound chip |
| Screen | 320×200, 16 colours, 60 frames a second |
| Walking | 12 frames a hex, 96% of the time (measured) |
| Music | two voices and effects, about 4,000 samples a second, in software; outdoors, only effects |
| Disk | 156K; the game fills all but one granule |

**Contents:** [Graphics](#graphics) · [Sound](#sound) · [Memory and banks](#memory) · [Compression](#compression) · [Disk](#disk) · [Odds and ends](#odds-and-ends) · [Tools](#tools)

## Graphics

**Let the hardware scroll.** The GIME can start the screen anywhere in memory, and can pretend that each row is 256 bytes long when only 160 are shown. Moving the view is three register writes. All the CPU ever draws is the new edge.

**Wrap a world bigger than memory.** A map is 3,072 pixels square. Columns wrap for free every 256 bytes. Rows don't: the GIME can't wrap top to bottom. So the buffer is 984 rows, and everything in the 200 rows after the seam is drawn twice, there and 984 rows on. The view runs straight over the seam, then jumps back to the copy while nobody's looking.

**Draw ahead.** A ring of hexes just off the screen is always ready, so a step in any direction can start at once. The next ring is drawn during the step, three hexes a frame. The work is spread out so that no frame is late.

**Hexes without masks.** Hexes overlap as rectangles, which normally means slow masking. Here each is stored as four vertical strips cut to its slanted edge, so neighbours fit exactly and nothing's masked or drawn twice. A Python script writes the drawing code, fully unrolled: pull up to four bytes off the user stack, store them, next row.

**Borrow memory that's out of sight.** Towns, battles and menus need a 32K screen. There isn't one to spare, so they use whichever end of the scrolling buffer is far from the view. When you leave, the map is still there.

**A status bar on a screen that scrolls whole.** The bar is drawn over the map only while you stand still. What was under it is saved, and put back before you move.

**Animation for nothing.** Fires, stars, smoke and water are colour cycling: nothing's redrawn, only the palette. The intro's sunset is the ordinary town picture with five colours changed.

## Sound

**A software synthesizer in one page.** The GIME's timer interrupts 4,000 times a second. Each time, two 16-bit phases step through wave tables, a sound effect is added, and one sample goes to the 6-bit DAC. It uses the FIRQ, which saves only two registers, and the code rewrites its own instructions so as not to need more: each voice's phase and step live in the operands of its own `ldd` and `addd`, and the two waves are added straight from their tables (ideas from Simon Jonassen's DIPOLE). Moving the tune on is left to the GIME's vertical border IRQ, 60 times a second, so a sample is all the FIRQ does. The whole player fits in 256 bytes, so it can be the direct page, where every variable is a byte shorter and a cycle faster. It takes a fifth of the CPU while it runs (measured), down from a quarter.

**No pops.** Volume is sixteen wave tables, not a multiplication. A change of volume waits until the wave crosses zero.

**Quiet outdoors.** There's music in towns, dungeons, camps and battles, but not on the map. There, the timer is stopped, and only an effect (a footstep, a chime) starts it, for as long as it lasts. So walking gets the player's fifth of the CPU back.

## Memory

The 6809 can only see 64K at a time. The GIME's MMU shows it any eight of the machine's 64 pages, of 8K each. All 64 are spoken for.

### What the 6809 sees

| Address | What's there |
|---|---|
| `$0000-$0DFF` | BASIC's variables, left alone for the disk routines, and our stack |
| `$0E00-$0EFF` | the music player, which is also the direct page |
| `$0F00-$4CA1` | the main program: always here |
| `$4CA2-$4F6A` | its variables (149 bytes are left) |
| `$5000-$5FFF` | the music's wave tables |
| `$6000-$7FFF` | **the bank window**: one of five programs (below) |
| `$8000-$FDFF` | **the work window**: screen memory, maps, or whatever's being worked on |
| `$FE00-$FFFF` | interrupt vectors and hardware |

### What's in the 64 pages

| Pages | Size | What |
|---|---|---|
| `$00-$26` | 312K | the scrolling screen buffer. Parts that are out of sight are also used for towns, battles and menus, and for loading lands |
| `$27` | 8K | what you've seen of every land, a bit for each hex |
| `$28` | 8K | **bank B** |
| `$29` | 8K | **bank C** (pictures) |
| `$2A` | 8K | **bank D** (pictures) |
| `$2B` | 8K | **bank E** |
| `$2C` | 8K | **bank F** |
| `$2D-$2E` | 16K | the dungeons, all on one map |
| `$2F` | 8K | **bank G** |
| `$30-$31` | 16K | the map of the land you're in, a byte for each hex |
| `$32-$35` | 32K | the zoomed-out map |
| `$36` | 8K | the status bar, and what's under it; this land's road tiles |
| `$37` | 8K | fog of war, for the land you're in |
| `$38-$3B` | 32K | the main program, and **bank A** |
| `$3C-$3F` | 32K | BASIC, kept for its disk routines |

More than half is screen buffer. That's the price of smooth scrolling.

### The banks

Five are programs, each assembled on its own to run at `$6000`. Two are just pictures, and are looked at through the work window.

| Bank | Bytes | What's in it |
|---|---|---|
| A | 7,113 | what's needed while walking: monsters, fog, roads, going in and out of things, hunting. It's in the window unless something else is wanted |
| B | 7,914 | towns, shops, battles, camping, merchants |
| C | 8,167 | packed pictures of villages and forts; pages of story |
| D | 8,072 | packed pictures of harbours and camps; monsters, for battles |
| E | 7,854 | rolling your hero, the inventory, pictures of things |
| F | 6,551 | chests, traps, secret doors, side quests, the journal, the menu, the tunes; laying roads, and finding a road hex's tile |
| G | 7,049 | magic, shrines, treasure, digging, help, the story, and everything to do with the disk |

A call to another bank goes through the main program, which is always there:

```
CallB   ldb     #BNKB           which page
cl_go   lda     ovlcur+1        remember the one that's there now
        pshs    a
        stb     ovlcur+1
        stb     $FFA3           switch
        jsr     ,x              call it
        puls    b
        stb     ovlcur+1
        stb     $FFA3           and switch back
        rts
```

The old page goes on the stack, so banks can call banks: a chest (F) starts a battle (B), which casts a spell (G), and each comes back to the right one. Every bank starts with a table of jumps, so the rest needn't know where things are inside.

The build assembles the main program first, then gives all its labels to the banks, so they can call it directly. It checks that no bank uses a label from another's window.

### Saving memory

**Use the same bytes twice.** The start-up code and the first map, packed, are loaded where the wave tables will go; once they've been used, the tables are built over the top. The dungeons' map is loaded, packed, where the outdoor one is about to be. The disk buffers double as story pages.

**One bit per monster.** A monster's hex has its top bit set in the map. So drawing the map needn't look through a list of 66 for every hex, and checking whether a hex is free is a single test.

**One bit per hex seen.** What you've seen of a land takes 2K, not 16K. Walking only sets bits. The zoomed-out map is brought up to date when you look at it, and only the rows that changed.

**One bit per letter's dot.** The font is 7 bytes a letter. It's turned into 16 colours by a 16-entry table, and any colour is one AND away.

## Compression

There are two packers, for two jobs. Both are done in Python when the game's built, and only undone on the CoCo.

| What | Unpacked | Packed | On disk | In memory |
|---|---|---|---|---|
| Map of each land | 16K | 1.9-2.9K | packed | **unpacked**: every step looks things up in it |
| Map of the dungeons | 16K | 2.3K | packed | **unpacked**, once, at the start |
| Four town and camp pictures | 68K | 10.5K | packed | **stay packed**, and are unpacked straight to the screen each time |
| A land's changes (see below), road tiles included | 23K | 11-13K | packed | packed in spare screen memory for a moment, then gone |
| Monsters in a saved game | 4 bytes each | 2½ bytes each | packed | unpacked |
| Code banks B to G and the pictures' banks | 45K | 36K | packed | **unpacked**, once, at the start |
| Tiles, monsters, sprites | | not packed | as they are | as they are: they're drawn too often to wait |
| Program and text | | not packed | as they are | as they are |

On disk, the lands would take about 190K unpacked: more than the whole floppy. They take 75K. In memory, keeping the pictures packed saves 57K.

### The picture packer: runs, and the row above

Maps and pictures are wide, flat, and much like the line above. So:

| Byte | Means |
|---|---|
| 1 to 63 | that many of the next byte |
| 64 + n | n bytes, the same as those one row back |
| 128 + n | the next n bytes, as they are |
| 0 | the end |

"One row back" is 160 bytes for a picture and 128 for a map. It unpacks in one pass, straight to where it's going, fast enough that a town appears at once.

### The land packer: LZ

A land's changes are scraps of code, text, art and tables, which have no rows. They use a small LZ77:

| Bytes | Means |
|---|---|
| n (1 to 127) | the next n bytes, as they are |
| 128 + n, distance | n + 3 bytes, the same as those that far back (two bytes) |
| 0 | the end |

The packer works backwards from the end, to find the cheapest way to say everything. The unpacker's nothing much:

```
UnLz    lda     ,u+             U from, X to
        beq     ul_x
        bmi     ul_cpy
ul_lit  ldb     ,u+             as they are
        stb     ,x+
        deca
        bne     ul_lit
        bra     UnLz
ul_cpy  suba    #125            how many
        sta     lleft
        tfr     x,d
        subd    ,u++            how far back
        tfr     d,y
ul_lp   lda     ,y+
        sta     ,x+
        dec     lleft
        bne     ul_lp
        bra     UnLz
ul_x    rts
```

## Disk

A 35-track floppy has 68 granules of 2,304 bytes. The game uses 67.

| File | Granules | What | When it's read |
|---|---|---|---|
| `DUSK.BIN` | 12 | the main program, bank A, the first map (packed) and start-up code | `LOADM` |
| `DUSK.DAT` | 17 | banks B to G, the dungeons' map and the first land's road tiles, all packed | once, at the start |
| `DUSK.LND` | 34 | the lands: a packed map and packed changes for each | when you sail, or load a game from another land |
| `DUSK.SAV` | 4 | your saved game, near the directory so the head hasn't far to go | when you save or load |

### Starting up

1. `LOADM` loads `DUSK.BIN`. The last three bytes go to a hook that BASIC calls when it's about to print `OK`: they're a jump to the game.
2. While BASIC's still in charge, the game uses it to load `DUSK.DAT` into pages `$28-$30`, and the first land's road tiles into `$36`. A dot's printed every eight sectors.
3. It takes over: all RAM, 1.79 MHz, 320×200.
4. The dungeons' map is unpacked from page `$30` to `$2D-$2E`; then the first land's, over the top of it, to `$30-$31`.
5. Monsters are scattered, and the wave tables are built over the start-up code, which isn't needed again.

### Lands are patches

This is the big one. Each land has its own tiles, monsters, towns, quests, music and rules. Rather than write code to load all that, the build script **builds the entire game once per land**, compares the results byte by byte, and saves the differences: 137 scraps, 23K in all. Every table is padded to the size of the biggest land's, so that nothing else moves.

To sail:

1. Read the land's sectors into screen memory that's out of sight.
2. Unpack its map over the old one.
3. Unpack the changes, up to 8K at a time, into another spare page. Each is a page, an address, a length and some bytes: copy them in.
4. Scatter new monsters, and draw.

Even constants inside instructions change. The game doesn't know that it's been altered, and adding a land takes almost no 6809 code.

Each land carries the game's version number, so a disk from another version can't scramble it.

### Let BASIC do the driving

The game keeps Disk BASIC in memory, and calls its DSKCON routine for everything. So floppies, CoCoSDC and emulators all work, without any code for them. For each call it puts BASIC's pages back in the upper 32K, slows to 0.89 MHz for real drives, and hushes the music, whose interrupt needs the direct page.

### The saved game

| Sector | What |
|---|---|
| 0 | a signature, which maps it's for, where you are, which version saved it, 97 bytes of everything you are, have and have done, and a checksum |
| 1 to 32 | what you've seen: 8 sectors for each land |
| 33 | the monsters |

Files are found by name, and followed through the disk's allocation table, so a save that's been copied about still works. Saves from older versions are rearranged as they're loaded.

## Odds and ends

**One byte a hex.** Each map byte's low four bits are the terrain. Bit 4 is a road, bit 6 a dangerous place, bit 7 a monster standing there. Roads and dangerous places aren't in the packed map at all: a short list of road strokes is laid over it after it's unpacked. What's buried is a table, not map bits.

**Road tiles.** The commonest ways a road goes through a hex, 17 for each land (about 80-88% of road hexes), are whole tiles of their own, made when the game's built: the trees and hills that would be under the road are moved aside. They live in page $36, after the status bar's work space, and come with each land. Drawing a road hex looks at its six neighbours (fixed offsets in the map, with the map in the work window), finds the tile, and draws it like any other. Rarer bends are a plain tile plus spurs, one toward each road neighbour: three shapes, drawn upside down or mirrored for the other three. While the map scrolls, spurs only join a queue and are drawn with what's left of each frame.

**Random numbers.** A multiply-with-carry generator: one `MUL` by 249, one add. It's stirred while the game waits for a key, so luck depends on your timing.

**Division by tables and shifts.** The 6809 can multiply but not divide. A stat's bonus is a shift; a fraction of something is a multiplication by 256ths, keeping the top byte.

**Keeping to time.** Only one monster moves each step, and only those within seven hexes are even considered, so a step takes the same time however many there are.

**Keyboard.** Read straight from the PIA. The first of two arrow keys waits two frames for the second, so diagonals work.

**Interrupts.** Only the music's: the FIRQ for samples and an IRQ, once a frame, for the tune. The stack pointer's always good, so they can happen anywhere but inside the disk routines, where they're off; any IRQ then is BASIC's, and goes on to it.

## Tools

Everything's built by Python scripts in the repository, with no other tools needed:

- **Its own 6809 assembler**, in under 150 lines.
- **Generators** for nearly everything: tiles and monsters drawn as text, maps, dungeons, pictures of towns, music, quests, even directions ("to the northeast") worked out from the map.
- **A test emulator** that's stricter than the real machine. It stops if the game writes where it shouldn't, or calls the disk when the machine isn't ready for it.
- **Robot players.** One walks at random for thousands of frames, and checks every pixel of the screen against what Python says should be there. Others shop, fight, save, sail and finish the story.
- **A battle simulator** that fights thousands of battles at each stage of the game. That's how the difficulty was set.

## What we learned

- Scrolling smoothness is about the *worst* frame, not the average.
- Generate code and data. It's easier to change a script than a thousand bytes.
- Test on something that complains. A real CoCo will carry on, with a hole in its memory, and crash an hour later.

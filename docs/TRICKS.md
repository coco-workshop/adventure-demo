# The Long Dusk: tricks and techniques

How a 1.79 MHz 8-bit computer gets a scrolling world, music and five maps' worth of game out of 512K and one floppy disk. (No spoilers. For the details, there's [TECHNICAL.md](TECHNICAL.md), which has some.)

| | |
|---|---|
| Machine | CoCo 3: 6809 at 1.79 MHz, GIME graphics, 512K, no sprites, no blitter, no sound chip |
| Screen | 320×200, 16 colours, 60 frames a second |
| Walking | 12 frames a hex, 97% of the time (measured) |
| Music | two voices and effects, about 4,000 samples a second, in software |
| Disk | 156K; the game fills all but 2K of it |

## Graphics

**Let the hardware scroll.** The GIME can start the screen anywhere in memory, and can pretend that each row is 256 bytes long when only 160 are shown. Moving the view is three register writes. All the CPU ever draws is the new edge.

**Wrap a world bigger than memory.** A map is 3,072 pixels square. Columns wrap for free every 256 bytes. Rows don't: the GIME can't wrap top to bottom. So the buffer is 984 rows, and everything in the 200 rows after the seam is drawn twice, there and 984 rows on. The view runs straight over the seam, then jumps back to the copy while nobody's looking.

**Draw ahead.** A ring of hexes just off the screen is always ready, so a step in any direction can start at once. The next ring is drawn during the step, three hexes a frame. The work is spread out so that no frame is late.

**Hexes without masks.** Hexes overlap as rectangles, which normally means slow masking. Here each is stored as four vertical strips cut to its slanted edge, so neighbours fit exactly and nothing's masked or drawn twice. A Python script writes the drawing code, fully unrolled: pull up to four bytes off the user stack, store them, next row.

**Borrow memory that's out of sight.** Towns, battles and menus need a 32K screen. There isn't one to spare, so they use whichever end of the scrolling buffer is far from the view. When you leave, the map is still there.

**A status bar on a screen that scrolls whole.** The bar is drawn over the map only while you stand still. What was under it is saved, and put back before you move.

**Animation for nothing.** Fires, stars, smoke and water are colour cycling: nothing's redrawn, only the palette. The intro's sunset is the ordinary town picture with five colours changed.

## Sound

**A software synthesizer in one page.** The GIME's timer interrupts 4,000 times a second. Each time, two 16-bit phases step through wave tables, a sound effect is added, and one sample goes to the 6-bit DAC. It uses the FIRQ, which saves only two registers, and the code rewrites its own instructions so as not to need more. The whole player fits in 256 bytes, so it can be the direct page, where every variable is a byte shorter and a cycle faster.

**No pops.** Volume is sixteen wave tables, not a multiplication. A change of volume waits until the wave crosses zero.

## Memory

**Five programs in one window.** The 6809 sees 64K. Towns and battles, the inventory, dungeons, magic and so on are each assembled separately to run at `$6000`, and the MMU swaps one in to be called. The main program, below, is always there, and looks after the swapping.

**Use the same bytes twice.** The start-up code and the packed map are loaded where the music's wave tables will go. Once they've run, the tables are built over the top. The dungeons' map is loaded where the outdoor one is about to be. The disk buffers double as story pages.

**One bit per monster.** A monster's hex has its top bit set in the map. So drawing the map needn't look through a list of 66 for every hex, and checking whether a hex is free is a single test.

**Lazy fog.** Walking only sets bits for what's been seen. The zoomed-out map is brought up to date when you look at it, and only the rows that changed.

## Disk

**Lands are patches.** This is the big one. Each land has its own tiles, monsters, towns, quests, music and rules. Rather than write code to load all that, the build script **builds the entire game once per land**, compares the results byte by byte, and saves the differences: about 130 patches. Sailing just reads the new land's and pokes them in. Even constants inside instructions change. The game doesn't know that it's been altered, and adding a land took almost no 6809 code.

**Two kinds of packing.** Maps and pictures use runs and "same as the row above", which suits them: 16,384 hexes pack to between 1,900 and 2,900 bytes. The patches use a small LZ packer. Its unpacker is about 40 bytes.

**LOADM that runs itself.** The last thing in the file is three bytes: a jump, placed in a hook that BASIC calls when it's about to print `OK`. So it never does.

**Let BASIC do the driving.** The game keeps Disk BASIC in memory, and calls its DSKCON routine for everything. So floppies, CoCoSDC and emulators all work, without any code for them.

**Saves that last.** Files are found by name, and followed through the disk's allocation table, so a save that's been copied about still works. Old formats are converted as they're loaded. Each land's patches carry a version number, so the wrong disk can't corrupt the game.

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

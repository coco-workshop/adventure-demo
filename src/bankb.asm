********************************************************************
* Bank B: towns, battles and the quest. This is a separate assembly,
* loaded from HEXMAP.DAT into its own 8K page, and run at $6000 in
* place of fog.asm, save.asm and mon.asm. It can use the main program
* ($0E00-$4FFF), but nothing of theirs. See CallB in hexmap.asm.
*
* Its screens are drawn at $8000-$FCFF, on four pages of the map's
* screen memory that are nowhere near the view: they get redrawn if we
* ever walk there.
********************************************************************
        org     $6000
        jmp     TownIn          BTOWN
        jmp     Battle          BBATTLE
        jmp     Intro           BINTRO
        jmp     CaveIn          BCAVE
        include town.asm
        include battle.asm
        include townb.asm
        include monb.asm
        include pictab.asm
bend    rmb     1
wclr    rmb     2
ttype   rmb     1
titem   rmb     1
tid     rmb     1
tprice  rmb     2
tpage   rmb     1
mdef    rmb     2
fmsg    rmb     2
mhp     rmb     1
pdmg    rmb     1
mdmg    rmb     1
mgold   rmb     1
fsnd    rmb     1
newlev  rmb     1

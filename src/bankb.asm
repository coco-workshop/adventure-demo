********************************************************************
* Bank B: towns, battles and the quest. This is a separate assembly,
* loaded from DUSK.DAT into its own 8K page, and run at $6000 in
* place of fog.asm, save.asm and mon.asm. It can use the main program
* ($0E00-$4FFF), but nothing of theirs. See CallB in hexmap.asm.
********************************************************************
        org     $6000
        jmp     TownIn          BTOWN
        jmp     Battle          BBATTLE
        jmp     Intro           BINTRO
        jmp     CaveIn          BCAVE
        jmp     Camp            BCAMP
        jmp     Merch           BMERCH
* names of the stats, 4 bytes each (also in banks E and G)
stnam   fcc     "STR"
        fcb     0
        fcc     "DEX"
        fcb     0
        fcc     "INT"
        fcb     0
        fcc     "CON"
        fcb     0
        fcc     "WIS"
        fcb     0
        fcc     "CHA"
        fcb     0
        include town.asm
        include battle.asm
        include campb.asm
        include townb.asm
        include monb.asm
        include pictab.asm
        include shops.asm
bend    rmb     1
ttype   rmb     1
titem   rmb     1
tid     rmb     1
tprice  rmb     2
tscol   rmb     1
tsrow   rmb     1
mdef    rmb     2
fmsg    rmb     2
mhp     rmb     1
pdmg    rmb     1
mdmg    rmb     1
mgold   rmb     1
fsnd    rmb     1
newlev  rmb     1
oldlev  rmb     1
supper  rmb     1
frozen  rmb     1
mrow    rmb     7               what it's like (see mtab)
mgrow   rmb     1
mven    rmb     1
dngr    rmb     1
macc    rmb     1
poison  rmb     1
spell   rmb     1
mlook   rmb     1
mverb   rmb     2
merch   rmb     1

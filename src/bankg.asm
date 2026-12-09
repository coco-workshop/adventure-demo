********************************************************************
* Bank G: magic, shrines and treasure, help, and the disk. Like the others, it's a
* separate assembly, run at $6000. See CallG
********************************************************************
        org     $6000
        jmp     Help            GHELP
        jmp     Cast            GCAST
        jmp     Book            GBOOK
        jmp     Find            GFIND
        jmp     Spr             GSPR
        jmp     GSync           GSYNC
        jmp     GSave           GSAVE
        jmp     GLoad           GLOAD
        jmp     GLoad2          GLOAD2
        jmp     GSail           GSAIL
        jmp     Tale            GTALE
        jmp     Final           GFINAL
        jmp     Lands           GLANDS
        jmp     Dig             GDIG

* --- Help: three pages of it
Help    jsr     TnPage
        ldx     #t_hlp1
        bsr     hl_pg
        ldx     #t_hlp2
        bsr     hl_pg
        ldx     #t_hlp3
        bsr     hl_pg
        ldx     #t_hlp4
        bsr     hl_pg
        rts
hl_pg   pshs    x
        jsr     WaitV
        clra
        ldb     #LINES
        jsr     Wipe
        puls    x
        jsr     PutList
        jsr     TnShow
hl_key  jsr     TnKey
        cmpa    #8              SPACE: the next
        beq     hl_x
        puls    x               (skip the rest)
hl_x    rts

* names of the stats, 4 bytes each (also in banks B and E)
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
        include magic.asm
        include finds.asm
        include disk.asm
        include story.asm
        include storyg.asm
t_hlp1  fcb     4,19,$EE
        fcc     "HELP: YOUR KEYS"
        fcb     0,18,1,$77
        fcc     "QWE ASD"
        fcb     0,18,13,$CC
        fcc     "WALK. ARROWS WORK TOO"
        fcb     0,28,1,$77
        fcc     "SPACE"
        fcb     0,28,13,$CC
        fcc     "ENTER A TOWN OR DUNGEON"
        fcb     0,38,1,$77
        fcc     "I"
        fcb     0,38,13,$CC
        fcc     "INVENTORY AND STATS"
        fcb     0,48,1,$77
        fcc     "J"
        fcb     0,48,13,$CC
        fcc     "JOURNAL OF YOUR QUESTS"
        fcb     0,58,1,$77
        fcc     "B"
        fcb     0,58,13,$CC
        fcc     "SPELLBOOK"
        fcb     0,68,1,$77
        fcc     "H"
        fcb     0,68,13,$CC
        fcc     "HUNT, FORAGE OR FISH FOR FOOD"
        fcb     0,78,1,$77
        fcc     "F"
        fcb     0,78,13,$CC
        fcc     "EAT A RATION"
        fcb     0,88,1,$77
        fcc     "C"
        fcb     0,88,13,$CC
        fcc     "CAMP AND REST"
        fcb     0,98,1,$77
        fcc     "M OR Z"
        fcb     0,98,13,$CC
        fcc     "SEE THE WHOLE MAP"
        fcb     0,108,1,$77
        fcc     "X"
        fcb     0,108,13,$CC
        fcc     "SEARCH: DUNGEONS, OR WHERE A ROAD ENDS"
        fcb     0,118,1,$77
        fcc     "K"
        fcb     0,118,13,$CC
        fcc     "SAVE YOUR GAME"
        fcb     0,128,1,$77
        fcc     "L"
        fcb     0,128,13,$CC
        fcc     "LOAD YOUR SAVED GAME"
        fcb     0,138,1,$77
        fcc     "N"
        fcb     0,138,13,$CC
        fcc     "MUSIC ON OR OFF"
        fcb     0,148,1,$77
        fcc     "T"
        fcb     0,148,13,$CC
        fcc     "SMOOTH SCROLLING ON OR OFF"
        fcb     0,158,1,$77
        fcc     "F1"
        fcb     0,158,13,$CC
        fcc     "MENU, OR ENTER. ?: THIS HELP"
        fcb     0,173,1,$CC
        fcc     "TO FIGHT, WALK INTO A MONSTER."
        fcb     0,188,1,$77
        fcc     "SPACE: MORE     1: DONE"
        fcb     0,255
t_hlp2  fcb     4,19,$EE
        fcc     "HELP: YOUR GEAR"
        fcb     0,22,1,$CC
        fcc     "PRESS I ON THE MAP, THEN:"
        fcb     0,37,1,$77
        fcc     "ARROWS"
        fcb     0,37,13,$CC
        fcc     "CHOOSE SOMETHING"
        fcb     0,49,1,$77
        fcc     "SPACE"
        fcb     0,49,13,$CC
        fcc     "PUT IT ON, OR TAKE IT OFF"
        fcb     0,61,1,$77
        fcc     "R"
        fcb     0,61,13,$CC
        fcc     "PUT IT IN YOUR RIGHT HAND"
        fcb     0,73,1,$77
        fcc     "X"
        fcb     0,73,13,$CC
        fcc     "DROP IT, FOR GOOD"
        fcb     0,85,1,$77
        fcc     "P, E"
        fcb     0,85,13,$CC
        fcc     "DRINK A POTION, EAT"
        fcb     0,97,1,$77
        fcc     "I"
        fcb     0,97,13,$CC
        fcc     "BACK TO THE MAP"
        fcb     0,116,1,$CC
        fcc     "NEW THINGS GO STRAIGHT ON IF YOU HAVE NOTHING"
        fcb     0,126,1,$CC
        fcc     "THERE, OR ELSE IN YOUR PACK."
        fcb     0,141,1,$CC
        fcc     "DEFENSE: MONSTERS MISS YOU MORE."
        fcb     0,151,1,$CC
        fcc     "ARMOR: THEY HURT YOU LESS."
        fcb     0,166,1,$CC
        fcc     "YOUR QUEST IS SHOWN THERE, TOO."
        fcb     0,188,1,$77
        fcc     "SPACE: MORE     1: DONE"
        fcb     0,255
t_hlp3  fcb     4,17,$EE
        fcc     "HELP: STAYING ALIVE"
        fcb     0,22,1,$CC
        fcc     "EAT EVERY DAY. THE BOTTOM LEFT OF THE MAP SAYS IF"
        fcb     0,32,1,$CC
        fcc     "YOU ARE HUNGRY. STARVING COSTS YOU HEALTH."
        fcb     0,47,1,$CC
        fcc     "CAMPING USES A RATION, AND HEALS HALF YOUR HEALTH."
        fcb     0,57,1,$CC
        fcc     "AN INN HEALS IT ALL."
        fcb     0,72,1,$CC
        fcc     "WATCH OUT: MONSTERS MAY FIND YOU WHEN YOU CAMP OR"
        fcb     0,82,1,$CC
        fcc     "HUNT."
        fcb     0,110,1,$77
        fcc     "STR"
        fcb     0,110,6,$CC
        fcc     "HIT HARDER"
        fcb     0,121,1,$77
        fcc     "DEX"
        fcb     0,121,6,$CC
        fcc     "HIT, DODGE AND FLEE"
        fcb     0,132,1,$77
        fcc     "INT"
        fcb     0,132,6,$CC
        fcc     "CRITICAL HITS"
        fcb     0,143,1,$77
        fcc     "CON"
        fcb     0,143,6,$CC
        fcc     "MORE HEALTH"
        fcb     0,154,1,$77
        fcc     "WIS"
        fcb     0,154,6,$CC
        fcc     "POTIONS, HUNTING, SAFER CAMPS"
        fcb     0,165,1,$77
        fcc     "CHA"
        fcb     0,165,6,$CC
        fcc     "LOWER PRICES"
        fcb     0,188,1,$77
        fcc     "SPACE: MORE     1: DONE"
        fcb     0,255
t_hlp4  fcb     4,16,$EE
        fcc     "HELP: FARTHER AFIELD"
        fcb     0,22,1,$CC
        fcc     "MAGIC: B OPENS YOUR SPELLBOOK, AND IN BATTLE, 4"
        fcb     0,32,1,$CC
        fcc     "CASTS A SPELL. SLEEP BRINGS YOUR MAGIC BACK. INT"
        fcb     0,42,1,$CC
        fcc     "GIVES YOU MORE."
        fcb     0,57,1,$CC
        fcc     "BOATS ARE SOLD IN HARBOURS. WITH ONE, JUST WALK OUT"
        fcb     0,67,1,$CC
        fcc     "ONTO THE WATER. THERE ARE ISLANDS. SHIPS GO TO"
        fcb     0,77,1,$CC
        fcc     "OTHER LANDS."
        fcb     0,92,1,$CC
        fcc     "SHRINES MAKE YOU STRONGER, ONCE EACH."
        fcb     0,107,1,$CC
        fcc     "NIGHT BRINGS OUT WORSE MONSTERS."
        fcb     0,122,1,$CC
        fcc     "DUNGEONS HAVE TRAPS AND SECRET DOORS."
        fcb     0,132,1,$CC
        fcc     "TO DISARM A TRAP YOU CAN SEE, STEP ON IT. DEX"
        fcb     0,142,1,$CC
        fcc     "HELPS."
        fcb     0,188,1,$77
        fcc     "SPACE: DONE"
        fcb     0,255
        include findsg.asm
        include hidg.asm
bend    rmb     1
gi      rmb     1
gptr    rmb     2
gwhich  rmb     2               which bits say what's been found
gmode   rmb     1
grow    rmb     1
gnum    rmb     1
gpick   rmb     8
derr    rmb     1
dsec    rmb     1
dname   rmb     2
dgran   rmb     1
dland   rmb     1
newl    rmb     1
lsec    rmb     2
fsec    rmb     2
lleft   rmb     1
lnum    rmb     1
rsec    rmb     2
rgran   rmb     1
stg     rmb     1
cgend   rmb     2
fatb    rmb     68
sbuf    rmb     256
hbuf    rmb     256
mbuf    rmb     256
oldsv   rmb     1
gend    rmb     1

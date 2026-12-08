********************************************************************
* Monsters. They act when the player takes a step. A monster's hex
* has bit 7 set in the map, so it's drawn whenever its hex is.
********************************************************************
NMON    equ     70
MSTUN   equ     4               turns one misses if you get away

* a monster: column (255 = dead), row, kind, turns to wait

* MonInit: place all the monsters
MonIniU ldx     #mons+4*UNMON
        bra     mi_go
MonInit ldx     #monend
mi_go   stx     monlim
        ldx     #0
        stx     fight
        ldx     #mons
mi_dead lda     #255
        sta     ,x
        leax    4,x
        cmpx    #monend
        blo     mi_dead
        ldx     #mons
        stx     mfirst
mi_put  jsr     Spawn
        lda     ,x              (keep trying)
        cmpa    #255
        beq     mi_put
        leax    4,x
        cmpx    monlim
        blo     mi_put
        rts

* Spawn: try once to put monster X somewhere out of sight
Spawn   stx     mcur
        jsr     Rand
        anda    #MAPW-1
        sta     hcol
        jsr     Rand
        anda    #MAPW-1
        sta     hrow
        jsr     Free
        bne     sw_x
        jsr     InWin
        beq     sw_x
        lda     hcol            nor too near, at the start
        suba    pcol
        bpl     sw_1
        nega
sw_1    cmpa    #6
        bhi     sw_ok
        lda     hrow
        suba    prow
        bpl     sw_2
        nega
sw_2    cmpa    #5
        bls     sw_x
sw_ok   bsr     PickMon
        ldx     mcur
        stb     2,x
        clr     3,x
        lda     hcol
        ldb     hrow
        std     ,x
        jsr     MFlag
sw_x    ldx     mcur
        rts

* PickMon: B = a kind that lives on terrain terr2
PickMon lda     #10             the better you are, the worse they get
        jsr     Rnd
        ldb     light           and more so by night
        lsrb
        beq     sw_4
        suba    #3
        bpl     sw_4
        clra
sw_4    clrb
        cmpa    level
        bhs     sw_3
        ldb     #2
sw_3    stb     tmp
        jsr     Rand
        anda    #1
        ora     tmp
        ldb     terr2
        lslb
        lslb
        pshs    b
        adda    ,s+
        ldx     #mhome
        ldb     a,x
        rts

* Free: can a monster go to hcol,hrow? Z set if so; terr2 = terrain
Free    lda     hcol
        ldb     hrow
        cmpa    #MAPW
        bhs     fr_no
        cmpb    #MAPW
        bhs     fr_no
        jsr     HexAt
        sta     terr2
        tst     hraw            one there already?
        bmi     fr_no
        cmpa    #T_TOWN
        beq     fr_no
        cmpa    #T_CAVE
        beq     fr_no
        cmpa    #T_CHEST
        beq     fr_no
        cmpa    #T_SHRINE
        beq     fr_no
        ldx     #passtab
        lda     a,x
        beq     fr_no
        clra
        rts
fr_no   lda     #1
        rts

* InWin: is hcol,hrow in the window that's drawn? Z set if so
InWin   lda     hcol
        cmpa    oc0
        blo     fr_no
        cmpa    oc1
        bhi     fr_no
        lda     hrow
        cmpa    or0
        blo     fr_no
        cmpa    or1
        bhi     fr_no
        clra
        rts

* --- MonTurn: the monsters' turn. Those nearby act, but only one is
*     moved each turn, to keep the drawing down. They take it in
*     turns to go first. The one whose turn it is to go first, if it's
*     dead, is replaced. --------------------------------------------
MonTurn jsr     Reveal
        lda     #1
        sta     mbud
        ldx     mfirst
        leax    4,x
        cmpx    #monend
        blo     mt_1
        ldx     #mons
mt_1    stx     mfirst
        lda     ,x
        cmpa    #255
        bne     mt_lp
        tst     under           (but not in dungeons)
        bne     mt_lp
        jsr     Spawn
        ldx     mfirst
mt_lp   lda     ,x              near? (this has to be quick)
        suba    pcol
        adda    #7
        cmpa    #14
        bls     mt_near
mt_nx   leax    4,x
        cmpx    #monend
        bne     mt_2
        ldx     #mons
mt_2    cmpx    mfirst
        bne     mt_lp
mt_x    rts
mt_near lda     1,x
        suba    prow
        adda    #5
        cmpa    #10
        bhi     mt_nx
        lda     ,x              (dead ones can seem near)
        cmpa    #255
        beq     mt_nx
        tst     3,x
        beq     mt_go
        dec     3,x
        bra     mt_nx
mt_go   tst     mbud
        beq     mt_x
        stx     mcur
        jsr     MonAct
        ldx     fight
        bne     mt_x
        ldx     mcur
        bra     mt_nx

* MonAct: monster mcur steps towards the player, or now and then (or
* if it's blocked) any old way
MonAct  jsr     Rand
        cmpa    #32
        blo     ma_any
        ldx     mcur            which way is the player?
        lda     1,x             half-rows: 2 * row + odd column
        lsla
        ldb     ,x
        andb    #1
        pshs    b
        adda    ,s+
        sta     tmp
        lda     prow
        lsla
        ldb     pcol
        andb    #1
        pshs    b
        adda    ,s+
        suba    tmp             A = how far south it is
        ldb     pcol
        subb    ,x              B = how far east
        beq     ma_ns
        bmi     ma_w
        tsta                    east: NE or SE
        bmi     ma_ne
        lda     #2
        bra     ma_try
ma_ne   lda     #1
        bra     ma_try
ma_w    tsta
        bmi     ma_nw
        lda     #4
        bra     ma_try
ma_nw   lda     #5
        bra     ma_try
ma_ns   tsta
        bmi     ma_n
        lda     #3
        bra     ma_try
ma_n    clra
ma_try  jsr     MonGo
        beq     ma_x
ma_any  lda     #6
        jsr     Rnd
        jsr     MonGo
ma_x    rts

* MonGo: monster mcur goes in direction A. Z set if it did
MonGo   lsla
        sta     tmp
        ldu     #deltae
        ldx     mcur
        lda     ,x
        lsra
        bcc     mg_ev
        ldu     #deltao
mg_ev   ldb     tmp
        leau    b,u
        lda     ,x
        adda    ,u
        ldb     1,x
        addb    1,u
        sta     hcol
        stb     hrow
        cmpd    pcol            the player's hex: attack!
        bne     mg_mv
        stx     fight
        clra
        rts
mg_mv   jsr     Free
        bne     mg_x
        ldx     mcur
        ldd     ,x
        ldu     hcol            (and hrow)
        stu     ,x
        std     hcol
        jsr     MFlag           off the old hex...
        jsr     InWin
        bne     mg_1
        clr     mbud
        jsr     DrawHex
mg_1    ldx     mcur
        ldd     ,x
        std     hcol
        jsr     MFlag           ...and onto the new
        jsr     InWin
        bne     mg_2
        clr     mbud
        jsr     DrawHex
mg_2    clra
mg_x    rts

* MonAt: X = the monster at hcol,hrow
MonAt   ldx     #mons-4
        ldd     hcol
mo_lp   leax    4,x
        cmpd    ,x
        bne     mo_lp
        rts

* DrawMon: draw the monster at hcol,hrow, on the copy of its hex at
* buffer row hy
DrawMon jsr     MonAt
        jsr     MonPic
        ldd     hy
        addd    #SPRY
        jsr     MapRow
        ldb     hpos+1
        addb    #SPRX
        std     tmp
        lda     #4              strips 2 bytes wide, as for the player
        sta     cnt
dm_col  ldy     tmp
        lda     #SPRH
        sta     cnt2
dm_row  ldd     ,y
        anda    ,u+
        andb    ,u+
        ora     ,u+
        orb     ,u+
        std     ,y
        leay    256,y
        dec     cnt2
        bne     dm_row
        ldd     tmp
        addb    #2              (wraps at 256, as the screen does)
        std     tmp
        dec     cnt
        bne     dm_col
        rts

* MonPic: U = picture of monster X
MonPic  ldb     2,x             kind * 320
        lda     #160
        mul
        lslb
        rola
        addd    #monart
        tfr     d,u
        rts

* --- Fight: monster fight has met us (or we it) --------------------
Fight   jsr     BarOff
        ldx     fight
        stx     mcur
        lda     2,x
        sta     mkind
        ldx     #BBATTLE
        jsr     CallB
        ldx     #0
        stx     fight
        ldx     mcur
        lda     fres
        beq     fi_away
        deca
        bne     GoHome
        ldd     ,x              it's dead: take it off the map
        std     hcol
        lda     #255
        sta     ,x
        jsr     MFlag
        jsr     InWin
        bne     Leave
        jsr     DrawHex
        jmp     Leave
fi_away lda     #MSTUN
        sta     3,x

* Leave: back to the map from another screen
Leave   jsr     Show
        jsr     MapPal
        jsr     TuneHere
KeyUp   jsr     WaitV           wait until no key's down
        clr     $FF02
        lda     $FF00
        ora     #$80
        inca
        bne     KeyUp
        rts

* GoHome: carried back to the first town
GoHome  tst     under
        beq     gh_1
        jsr     Swap
gh_1    lda     #STARTC
        ldb     #STARTR
        std     pcol
        jsr     Reveal
        jsr     OvSync
        jsr     WaitV           show the zoomed-out map while the
        ldd     #OVV            close-up is drawn
        std     $FF9D
        clr     $FF9F
        jsr     Recam
        jsr     MapPal
        bra     KeyUp

* GoTown: into one
GoTown  jsr     BarOff
        ldx     #BTOWN
        jsr     CallB
        tst     qmark           told where the cave is?
        beq     Leave
        clr     qmark
        ldd     pcol
        pshs    d
        ldd     #CAVEC*256+CAVER
        std     pcol
        jsr     Reveal
        puls    d
        std     pcol
        jmp     Leave
GoHelp  jsr     BarOff
        ldx     #GHELP
        jsr     CallG
        jmp     Leave
GoInv   ldx     #EINV
gi_go   pshs    x
        jsr     BarOff
        puls    x
        jsr     CallE
        jmp     Leave
* TownNam: X = name of the town we're in
TownNam ldx     #tnames
        ldd     pcol
tm_lp   cmpd    ,x
        beq     tm_x
        leax    4,x
        bra     tm_lp
tm_x    ldx     2,x
        rts

        include camp.asm
        include dungeon.asm
        include wild.asm
        include mondat.asm
ovlend  rmb     1               (end of what's loaded)
mons    rmb     4*NMON
monend  rmb     1
monlim  rmb     2
mfirst  rmb     2
mcur    rmb     2
mbud    rmb     1
terr2   rmb     1
derr    rmb     1
dsec    rmb     1
dtrk    rmb     2
dname   rmb     2
dgran   rmb     1
dsn     rmb     1
dcnt    rmb     8
dbk     rmb     1
dpg     rmb     1
dleft   rmb     1
fatb    rmb     68
rvb     rmb     1               (see fog.asm)
rvr2    rmb     1
rvrow   rmb     1
rvcol   rmb     1
rvn     rmb     1
rvbit   rmb     1
fogr1   rmb     1
fogr2   rmb     1
rvnew   rmb     18
rvtmp   rmb     16
svn     rmb     1
fsum    rmb     2
sbuf    rmb     256

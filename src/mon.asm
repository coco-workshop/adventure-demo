********************************************************************
* Monsters. They act when the player takes a step. A monster's hex
* has bit 7 set in the map, so it's drawn whenever its hex is.
********************************************************************
NMON    equ     66
MSTUN   equ     4               turns one misses if you get away

* a monster: column (255 = dead), row, kind, turns to wait

* MonInit: place all the monsters
MonIniU ldx     #mons+4*UNMON
        bra     mi_go
MonInit ldx     #mons+4*LMON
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
        ldb     hraw            they keep off roads while in view
        bitb    #$10
        beq     fr_1
        jsr     InWin
        beq     fr_no
fr_1    lda     terr2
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
        lda     land            (or the Shadow Realm)
        cmpa    #NLAND
        bhs     mt_lp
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

* DrawRd: draw roads from the hex at hcol,hrow to those next to it, on the
* copy of it at buffer row hy. (Not in towns, where there isn't room)
* Roads. While the map scrolls (rqon), a road hex only notes its
* spurs in rdq, and DrawSome draws them one at a time, as there's
* time: otherwise they're drawn at once. A = the hex's terrain
RdPut   cmpu    #$C000          (not if it had a tile of its own)
        bhs     rp_x
        anda    #15
        cmpa    #T_TOWN
        bhs     rp_x
        ldb     rqn
        lda     #6
        mul
        addd    #rdq
        tfr     d,x
        ldd     hcol
        std     ,x
        ldd     hy
        std     2,x
        lda     hpos+1
        clrb
        std     4,x
        inc     rqn
        tst     hraw            (not under a monster)
        bmi     rp_now
        tst     rqon
        beq     rp_now
        lda     rqn
        cmpa    #RQN
        bls     rp_x
rp_now  ldb     hraw            (the queue's full: draw them now)
        pshs    b
rp_lp   bsr     RdOne
        lda     rdn
        cmpa    #6
        blo     rp_lp
        puls    b
        stb     hraw
rp_x    rts
* RdSome: draw spurs from rdq while hleft lasts
RdSome  tst     rqn             (one spur's free: there's time)
        beq     ro_x
        bsr     RdOne
rs_lp   tst     rqn
        beq     ro_x
        bsr     RdOne
        dec     hleft
        bgt     rs_lp
        rts
* RdOne: the next spur from the end of rdq
RdOne   ldb     rqn
        decb
        lda     #6
        mul
        addd    #rdq
        tfr     d,x
        pshs    x
        ldd     ,x
        std     rcol
        ldd     2,x
        std     ry
        ldd     4,x
        sta     rpos
        stb     rdn
        bsr     RdNext
        puls    x
        lda     rdn
        sta     5,x
        cmpa    #6
        blo     ro_x
        dec     rqn
ro_x    rts
* RdNext: draw the next spur from rdn on, if any. rdn goes past it
RdNext  ldb     rdn             is there a road that way?
        cmpb    #6
        bhs     ro_x
        inc     rdn
        lslb
        ldx     #deltae
        lda     rcol
        lsra
        bcc     rr_ev
        ldx     #deltao
rr_ev   abx
        ldd     ,x
        adda    rcol
        addb    rrow
        jsr     HexAt
        lda     hraw
        bita    #$10
        beq     RdNext
        ldd     ry              yes
        jsr     MapRow
        sta     rdtop
        ldb     rdn
        decb
        lda     #5
        mul
        addd    #rdtab
        tfr     d,y
        ldu     ,y
        lda     4,y
        sta     rdrows
        lda     2,y
        adda    rdtop
        ldb     #$80            X = the middle of the row, and B goes
        tfr     d,x             from -128 to 127, so columns wrap
rr_row  ldb     rpos          at 256, as the screen does
        addb    ,u+
        eorb    #$80
        lda     ,u+
        sta     rdw
        bpl     rr_1
        lda     b,x             half a byte
        anda    #$F0
        ora     ,u+
        sta     b,x
        incb
rr_1    lda     rdw             whole ones
        anda    #$3F
        beq     rr_3
        sta     rdat
rr_2    lda     ,u+
        sta     b,x
        incb
        dec     rdat
        bne     rr_2
rr_3    lda     rdw             and half
        bita    #$40
        beq     rr_4
        lda     b,x
        anda    #$0F
        ora     ,u+
        sta     b,x
rr_4    lda     3,y             the next row
        clrb
        leax    d,x
        dec     rdrows
        bne     rr_row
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
        lda     sail            off to sea?
        beq     gt_1
        clr     sail
        jmp     GoSail
gt_1    tst     qmark           told where the cave is?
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

        include townn.asm
        include camp.asm
        include dungeon.asm
        include wild.asm
        include roadart.asm
        include mondat.asm
ovlend  rmb     1               (end of what's loaded)
mons    rmb     4*NMON
monend  rmb     1
monlim  rmb     2
mfirst  rmb     2
mcur    rmb     2
mbud    rmb     1
terr2   rmb     1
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
rdtop   rmb     1               (see DrawRd)
rcol    rmb     1
rrow    rmb     1
ry      rmb     2
rpos    rmb     1
rqon    rmb     1
rqn     rmb     1
rdq     rmb     6*RQN+6
rdn     rmb     1
rdrows  rmb     1
rdat    rmb     2
rdw     rmb     1
dang    rmb     1               somewhere dangerous?
lmsg    rmb     40              GAME LOADED... (see LdMsg)

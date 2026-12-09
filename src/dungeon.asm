********************************************************************
* Dungeons. They're all on one map of their own, in pages UNDPG up.
* There are two lists of monsters, too: the one that's not in use is
* kept in bank F
********************************************************************
UNMON   equ     64              monsters underground

* Swap: down to the dungeons' map, or back up
Swap    lda     #BNKF
        sta     $FFA4
        ldx     #mons
        ldu     #WIN+OTHERS-$6000
sw_lp   lda     ,x
        ldb     ,u
        sta     ,u+
        stb     ,x+
        cmpx    #monend
        blo     sw_lp
        lda     #UNDPG
        ldb     under
        eorb    #1
        stb     under
        bne     sw_dn
        lda     #MAPPG
sw_dn   sta     ovlcur
        lda     #$FF            nothing that's drawn is right
        sta     oc0
        clr     oc1
        rts

* GoCave: into a dungeon, or out of it
GoCave  jsr     BarOff
        jsr     FindD
        tst     under
        bne     gc_out
        cmpx    #dungtab        the dragon's is locked
        bne     gc_in
        lda     quest
        cmpa    #2
        bhs     gc_in
        ldx     #BCAVE
        jsr     CallB
        jmp     Leave
gc_in   ldd     2,x
        bra     gc_go
gc_out  ldd     ,x
gc_go   std     pcol
        jsr     Swap
        lda     #FXWHOO
        jsr     Sfx

* Redraw: draw it all, in the dark
Redraw  bsr     Black
        lda     #$FF
        sta     oc0
        clr     oc1
        jsr     Recam
        jsr     MapPal
        jmp     KeyUp

* Black: all the colours
Black   ldx     #$FFB0
rd_blk  clr     ,x+
        cmpx    #$FFC0
        blo     rd_blk
        rts

* FindD: X = the dungeon whose way in (or out) this is
FindD   ldx     #dungtab-6
fd_lp   leax    6,x
        ldd     ,x
        tst     under
        beq     fd_1
        ldd     2,x
fd_1    cmpd    pcol
        bne     fd_lp
        rts

* DungNam: X = what the status bar calls it
DungNam bsr     FindD
        ldx     4,x
        tst     under
        beq     dg_x
        ldx     #s_out
dg_x    rts
s_out   fcc     "WAY OUT"
        fcb     0

* GoChest: we've stepped on one
GoChest jsr     BarOff
        ldx     #FCHEST
        jsr     CallF
        lda     #T_FLOOR
        sta     terr
        lda     fres
        cmpa    #2
        lbeq    GoHome
        bra     Redraw

* GoStep: we've stepped somewhere new. GoLook: we're searching
GoLook  tst     under
        lbeq    GoDig
        ldx     #FLOOK
        bra     gs_go
GoStep  tst     under
        lbeq    OutStep
        ldd     pcol            the stair to the Shadow King?
        jsr     HexAt
        cmpa    #T_SHRINE
        bne     gs_st
        jsr     BarOff
        ldx     #GFINAL
        jsr     CallG
        jmp     GoDark2
gs_st
        ldx     #FSTEP
gs_go   jsr     CallF
        tsta                    anything?
        lbeq    gs_x
        pshs    a
        jsr     BarOff
        lda     ,s              trap spotted: just draw that. (9 is
        cmpa    #7              nothing)
        beq     gs_spot
        cmpa    #9
        beq     gs_msg
        cmpa    #8
        beq     gs_room
        jsr     WaitV           a trap's gone: draw the hex we're on
        jsr     Unsprite
        ldd     pcol
        std     hcol
        jsr     DrawHex
        jsr     Sprite
        bra     gs_msg
gs_room lda     #$FF            there's a new room: draw it all, over the
        sta     oc0             top
        clr     oc1
        jsr     DrawNew
        jsr     Show
        bra     gs_msg
gs_spot tst     chgn
        beq     gs_msg
        dec     chgn
        ldb     chgn
        lslb
        ldx     #chg
        abx
        ldd     ,x
        std     hcol
        jsr     InWin
        bne     gs_spot
        jsr     DrawHex
        bra     gs_spot
gs_msg  lda     ,s
        ldb     #FXCHIM
        cmpa    #5
        bhs     gs_1
        inc     barfood         (with your health)
        inc     barfood
        ldb     #FXTHUD
gs_1    cmpa    #9
        bne     gs_2
        ldb     #FXGRAS
gs_2    tfr     b,a
        jsr     Sfx
        puls    a
        deca
        lsla
        ldx     #tmsg
        ldx     a,x
        stx     barmsg
        jsr     BarOn
        jmp     KeyUp
gs_x    rts
tmsg    fdb     s_tr1,s_tr2,s_tr3,s_tr4,s_tr5,s_tr6,s_tr7,s_tr8,s_tr9
s_tr1   fcc     "A PIT OPENS UNDER YOU!"
        fcb     0
s_tr2   fcc     "DARTS FLY FROM THE WALL!"
        fcb     0
s_tr3   fcc     "A BLADE SWINGS DOWN!"
        fcb     0
s_tr4   fcc     "POISON GAS!"
        fcb     0
s_tr5   fcc     "A TRAP! BUT YOU JUMP CLEAR."
        fcb     0
s_tr6   fcc     "YOU DISARM THE TRAP."
        fcb     0
s_tr7   fcc     "YOU SPOT A TRAP!"
        fcb     0
s_tr8   fcc     "YOU FIND A SECRET DOOR!"
        fcb     0
s_tr9   fcc     "YOU SEARCH, BUT FIND NOTHING."
        fcb     0

GoDig   lda     #1              out of doors
        jsr     AddHrs
        jsr     BarOff
        ldx     #GDIG
        jsr     CallG
        tsta
        lbne    Redraw
        ldx     #s_tr9
        jmp     MsgUp

GoDark  ldx     #s_dark
        jmp     MsgUp
s_dark  fcc     "YOU CAN'T SEE THE MAP DOWN HERE."
        fcb     0

GoJour  jsr     BarOff
        ldx     #FJOUR
        jsr     CallF
        jmp     Leave

        include dung.asm

* --- Find: the shrine or treasure we've come to
Find    lda     land
        cmpa    #NLAND
        lbeq    Realm
        ldx     #shrs
        clr     gi
fi_sh   ldd     pcol
        cmpd    ,x
        lbeq    Shrine
        leax    2,x
        inc     gi
        cmpx    #shrs+2*NSHR
        blo     fi_sh
        ldx     #trs
        stx     gwhich
        ldx     #trez
        clr     gi
fi_tr   ldd     pcol
        cmpd    ,x
        lbeq    Trez
        leax    5,x
        inc     gi
        cmpx    #trez+5*NTREZ
        blo     fi_tr
        bsr     Secr            on an isle, then, and guarded
        ldx     #hidden+4*NHID
        lda     #NHID
        sta     gi
fi_is   ldd     pcol
        cmpd    ,x
        beq     fi_isl
        leax    4,x
        inc     gi
        bra     fi_is
fi_isl  pshs    x
        lda     #K_SEA
        jsr     Foe
        puls    x
        lbeq    Trez
        lda     fres
        rts

* Dig: look for something hidden nearby. A = 0 if there isn't, or we don't
Dig     bsr     Secr
        clr     gi
        ldx     #hidden
dg_lp   lda     ,x              within a hex?
        suba    pcol
        inca
        cmpa    #2
        bhi     dg_nx
        lda     1,x
        suba    prow
        inca
        cmpa    #2
        bhi     dg_nx
        pshs    x
        ldx     gwhich
        lda     gi
        jsr     GBit
        bita    ,x
        puls    x
        bne     dg_nx
        lda     #20             65%, and INT helps
        jsr     Rnd
        adda    smod+2
        cmpa    #7
        lbge    Trez
dg_nx   leax    4,x
        inc     gi
        lda     gi
        cmpa    #NHID
        blo     dg_lp
        clra
        rts
Secr    ldx     #secr
        ldb     land
        abx
        abx
        stx     gwhich
        rts

* Shrine: the first time, 2 more on a stat, and you're made well
Shrine  ldu     #shrart
        jsr     Scene
        lda     #118
        jsr     Yell
        ldx     #t_shr
        jsr     PutStr
        ldb     gi
        jsr     Mod6
        lslb
        ldx     #shrnam
        abx
        ldx     ,x
        jsr     PutStr
        lda     gi
        ldx     #shr
        jsr     GBit
        bita    ,x
        bne     sr_old
        ora     ,x
        sta     ,x
        ldx     #stats
        ldb     gi
        jsr     Mod6
        abx
        lda     ,x
        adda    #2
        cmpa    #MAXST
        bls     sr_1
        lda     #MAXST
sr_1    sta     ,x
        jsr     Recalc
        lda     hpmax
        sta     hp
        lda     mpmax
        sta     mp
        lda     #136
        ldb     #1
        jsr     GLine
        ldb     gi
        jsr     Mod6
        lslb
        lslb
        ldx     #stnam
        abx
        jsr     PutStr
        ldx     #t_rise
        jsr     PutStr
        ldx     #t_well
        lda     #146
        bra     sr_2
sr_old  ldx     #t_quie
        lda     #136
sr_2    pshs    x
        ldb     #1
        jsr     GLine
        puls    x
        jsr     PutStr
gf_end  ldx     #t_spc
        jsr     PutList
        jsr     TnShow
        lda     #FXCHIM
        jsr     Sfx
        jmp     SpcKey

* Mod6: B, less as many 6s as it can be
Mod6    cmpb    #6
        blo     md_x
        subb    #6
        bra     Mod6
md_x    rts

* Yell: text at row A, in yellow
Yell    ldb     #1
        jsr     GLine
        lda     #$EE
        sta     tclr
        rts

* Scene: you, outdoors, and picture U
Scene   pshs    u
        jsr     TnPage
        ldd     #$3333
        std     wclr
        clra
        ldb     #64
        jsr     Fill
        ldd     #$5555
        std     wclr
        lda     #64
        ldb     #108
        jsr     Fill
        lda     #108
        ldb     #LINES
        jsr     Wipe
        ldu     #sprdat
        ldx     #TSCR+18*STRIDE+32
        jsr     Big
        puls    u
        ldx     #TSCR+18*STRIDE+96
        jmp     Big

Trez    stx     gptr
        ldu     #trzart
        jsr     Scene
        lda     #118
        jsr     Yell
        ldx     #t_trz
        jsr     PutStr
        lda     #136
        ldb     #1
        jsr     GLine
        ldx     gptr
        lda     2,x
        bne     tz_item
        clra
        ldb     3,x
        jsr     PutNum
        ldx     #t_gold
        jsr     PutStr
        ldx     gptr
        clra
        ldb     3,x
        addd    gold
        jsr     Cap
        std     gold
        bra     tz_got
tz_item lda     3,x
        jsr     ItemX
        ldx     ,x
        jsr     PutStr
        lda     #146
        ldb     #1
        jsr     GLine
        ldx     gptr
        lda     3,x
        jsr     Give
        ldx     #t_wear
        tsta
        beq     tz_say
        ldx     #t_pack
        deca
        beq     tz_say
        ldx     #t_full
        jsr     PutStr
        jmp     gf_end
tz_say  jsr     PutStr
tz_got  lda     gi
        ldx     gwhich
        bsr     GBit
        ora     ,x
        sta     ,x
        bsr     GSync
        jmp     gf_end

* GBit: X, A = byte and bit for number A of those at X
GBit    tfr     a,b
        lsrb
        lsrb
        lsrb
        abx
        anda    #7
        ldu     #gbits
        lda     a,u
        rts
gbits   fcb     1,2,4,8,16,32,64,128

* GSync: put the treasures on the map, or not
GSync   lda     ovlcur
        pshs    a
        lda     #MAPPG
        sta     ovlcur
        lda     land
        cmpa    #NLAND
        bne     gy_0
        jsr     ReSync
        bra     gy_end
gy_0    ldy     #trez
        clr     gnum
gy_lp   lda     4,y             (only this land's)
        cmpa    land
        bne     gy_nx
        lda     gnum
        ldx     #trs
        bsr     GBit
        ldb     #T_CHEST
        bita    ,x
        beq     gy_1
        ldb     #T_BARE
gy_1    bsr     gy_put
gy_nx   leay    5,y
        inc     gnum
        cmpy    #trez+5*NTREZ
        blo     gy_lp
        jsr     Secr            and on isles
        ldy     #hidden+4*NHID
        lda     #NHID
        sta     gnum
gy_is   lda     ,y
        inca
        beq     gy_end
        lda     gnum
        ldx     gwhich
        jsr     GBit
        ldb     #T_CHEST
        bita    ,x
        beq     gy_i1
        ldb     #T_BARE
gy_i1   bsr     gy_put
        leay    4,y
        inc     gnum
        lda     gnum
        cmpa    #NHID+4
        blo     gy_is
gy_end  puls    a
        sta     ovlcur
        rts
gy_put  stb     grow
        ldd     ,y
        jsr     HexAt
        lda     hraw
        anda    #$F0
        ora     grow
        jmp     SetHex

* --- Spr: swap your picture for the one in the boat, or back
Spr     ldx     #sprdat
        ldu     #boatspr
sx_lp   lda     ,x
        ldb     ,u
        sta     ,u+
        stb     ,x+
        cmpx    #sprdat+320
        blo     sx_lp
        rts

shrnam  fdb     sn_0,sn_1,sn_2,sn_3,sn_4,sn_5
sn_0    fcc     "MIGHT."
        fcb     0
sn_1    fcc     "GRACE."
        fcb     0
sn_2    fcc     "WITS."
        fcb     0
sn_3    fcc     "LIFE."
        fcb     0
sn_4    fcc     "WISDOM."
        fcb     0
sn_5    fcc     "CHARM."
        fcb     0
t_shr   fcc     "YOU COME TO THE SHRINE OF "
        fcb     0
t_rise  fcc     " GOES UP BY 2!"
        fcb     0
t_well  fcc     "YOUR WOUNDS CLOSE. MAGIC FILLS YOU."
        fcb     0
t_quie  fcc     "ALL IS STILL. ITS BLESSING IS SPENT."
        fcb     0
t_trz   fcc     "YOU FIND A FORGOTTEN TREASURE!"
        fcb     0
t_gold  fcc     " GOLD"
        fcb     0
t_wear  fcc     "YOU PUT IT ON."
        fcb     0
t_pack  fcc     "IT'S IN YOUR PACK."
        fcb     0
t_full  fcc     "YOUR PACK'S FULL. YOU LEAVE IT THERE."
        fcb     0
t_spc   fcb     186,1,$77
        fcc     "PRESS SPACE"
        fcb     0,255

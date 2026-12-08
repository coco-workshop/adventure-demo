********************************************************************
* Monsters. They act when the player takes a step. A monster's hex
* has bit 7 set in the map, so it's drawn whenever its hex is.
********************************************************************
NMON    equ     24
MRESP   equ     60              steps until a dead one is replaced
MSTUN   equ     4               turns one misses if you get away

* a monster: column (255 = dead), row, kind, turns to wait

* MonInit: clear the map of monsters, then place them all
MonInit ldx     #0
        stx     fight
        ldx     #map
mi_clr  lda     ,x
        anda    #$7F
        sta     ,x+
        cmpx    #map+4096
        blo     mi_clr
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
        cmpx    #monend
        blo     mi_put
        rts

* Spawn: try once to put monster X somewhere out of sight
Spawn   stx     mcur
        jsr     Rand
        anda    #63
        sta     hcol
        jsr     Rand
        anda    #63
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
sw_ok   jsr     Rand
        anda    #1
        ldb     terr2
        lslb
        pshs    b
        adda    ,s+
        ldx     #mhome
        ldb     a,x
        ldx     mcur
        stb     2,x
        clr     3,x
        lda     hcol
        ldb     hrow
        std     ,x
        jsr     MFlag
sw_x    ldx     mcur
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
        tst     ,x              one there already?
        bmi     fr_no
        cmpa    #T_TOWN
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

* MFlag: switch the monster flag of hcol,hrow
MFlag   lda     hcol
        ldb     hrow
        jsr     HexAt
        lda     ,x
        eora    #$80
        sta     ,x
        rts

* Rand: A, B = two random bytes. Rnd: A = 0 to A-1
Rand    lda     seed+1
        ldb     #249
        mul
        addb    seed
        bcc     ra_1
        inca
ra_1    std     seed
        eora    seed+1
        rts
Rnd     pshs    a
        jsr     Rand
        puls    b
        mul
        rts

* --- MonTurn: the monsters' turn. Those nearby act, but only one is
*     moved each turn, to keep the drawing down. They take it in
*     turns to go first. --------------------------------------------
MonTurn lda     #1
        sta     mbud
        lda     #NMON
        sta     mcnt
        ldx     mfirst
        leax    4,x
        cmpx    #monend
        blo     mt_1
        ldx     #mons
mt_1    stx     mfirst
mt_lp   lda     ,x
        cmpa    #255
        bne     mt_live
        dec     3,x             dead: time for another?
        bne     mt_nx
        inc     3,x
        jsr     Spawn
        bra     mt_nx
mt_live tst     3,x
        beq     mt_go
        dec     3,x
        bra     mt_nx
mt_go   suba    pcol            near?
        bpl     mt_2
        nega
mt_2    cmpa    #7
        bhi     mt_nx
        lda     1,x
        suba    prow
        bpl     mt_3
        nega
mt_3    cmpa    #5
        bhi     mt_nx
        tst     mbud
        beq     mt_nx
        stx     mcur
        jsr     MonAct
        ldx     fight
        bne     mt_x
        ldx     mcur
mt_nx   leax    4,x
        cmpx    #monend
        blo     mt_4
        ldx     #mons
mt_4    dec     mcnt
        bne     mt_lp
mt_x    rts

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

* DrawMon: draw the monster at hcol,hrow, on its hex
DrawMon jsr     MonAt
        ldb     2,x
        lda     #160
        mul
        addd    #monart
        tfr     d,u
        ldd     hcol
        jsr     HexPos
        stx     tmp
        addd    #SPRY
        jsr     MapRow
        ldb     tmp+1
        addb    #SPRX
        std     tmp
        lda     #8
        sta     cnt
dm_col  ldy     tmp
        lda     #SPRH
        sta     cnt2
dm_row  lda     ,u+             two pixels: either, both or neither
        cmpa    #MKEY*17        may be see-through
        beq     dm_nx
        tfr     a,b
        andb    #$F0
        cmpb    #MKEY*16
        beq     dm_r
        tfr     a,b
        andb    #$0F
        cmpb    #MKEY
        bne     dm_st
        anda    #$F0
        ldb     ,y
        andb    #$0F
        bra     dm_or
dm_r    anda    #$0F
        ldb     ,y
        andb    #$F0
dm_or   pshs    b
        ora     ,s+
dm_st   sta     ,y
dm_nx   leay    256,y
        dec     cnt2
        bne     dm_row
        inc     tmp+1           (wraps at 256, as the screen does)
        dec     cnt
        bne     dm_col
        rts

********************************************************************
* Battle
********************************************************************
Fight   jsr     BarOff
        ldx     fight
        stx     mcur
        ldb     2,x             its numbers
        lda     #6
        mul
        addd    #mtab
        std     mdef
        tfr     d,y
        lda     2,y
        sta     mhp
        jsr     TnPage
        lda     #$33            sky
        sta     wclr
        sta     wclr+1
        clra
        ldb     #64
        jsr     Fill
        ldd     pcol            ground
        jsr     HexAt
        ldx     #mground
        lda     a,x
        sta     wclr
        sta     wclr+1
        lda     #64
        ldb     #TOWNH
        jsr     Fill
        lda     #TOWNH
        ldb     #LINES
        jsr     Wipe
        ldu     #heroart
        ldx     #TSCR+18*STRIDE+32
        jsr     Big
        ldx     mcur
        ldb     2,x
        lda     #160
        mul
        addd    #monart
        tfr     d,u
        ldx     #TSCR+18*STRIDE+96
        jsr     Big
        ldx     #t_fmen
        jsr     PutList
        jsr     Clean
        jsr     Line1
        ldx     #f_face
        jsr     PutStr
        jsr     MName
        ldx     #f_bang
        jsr     PutStr
        jsr     TnShow
        lda     #FXTHUD
        jsr     Sfx

ft_key  jsr     TnKey
        tsta
        beq     ft_att
        deca
        lbeq    ft_pot
        deca
        lbeq    ft_run
        bra     ft_key

Line1   lda     #MSGY           start message line 1, or 2
        bra     ln_go
Line2   lda     #MSGY+10
ln_go   jsr     TextY
        lda     #1
        sta     tcol
        lda     #$77
        sta     tclr
        rts
MName   ldx     mdef            print its name
        ldx     ,x
        jmp     PutStr
* Clean: clear the messages, show both sides' health
Clean   ldx     #t_none
        jsr     Say
        lda     #TITLEY
        ldb     #TITLEY+8
        jsr     Wipe
        lda     #TITLEY
        jsr     ln_go
        lda     #9
        sta     tcol
        lda     #$EE
        sta     tclr
        jsr     MName
        ldx     #f_hp
        jsr     PutStr
        clra
        ldb     mhp
        jmp     PutNum

ft_att  clr     pdmg            you: 3 in 4 to hit
        lda     #FXGRAS
        sta     fsnd
        ldx     #f_miss
        stx     fmsg
        lda     #4
        jsr     Rnd
        tsta
        beq     ft_mon
        lda     sword           1 to 4, or 3 to 8 with a sword
        bne     ft_swd
        lda     #4
        jsr     Rnd
        inca
        bra     ft_hit
ft_swd  lda     #6
        jsr     Rnd
        adda    #3
ft_hit  sta     pdmg
        lda     #FXSTON
        sta     fsnd
        ldx     #f_hit
        stx     fmsg
        lda     mhp
        suba    pdmg
        lbls    ft_win
        sta     mhp
        bra     ft_mon

ft_pot  lda     potions
        bne     ft_p1
        jsr     Clean
        jsr     Line1
        ldx     #f_none
        jsr     PutStr
        jmp     ft_key
ft_p1   dec     potions
        lda     hp
        adda    #10
        cmpa    hpmax
        bls     ft_p2
        lda     hpmax
ft_p2   sta     hp
        clr     pdmg
        lda     #FXCHIM
        sta     fsnd
        ldx     #f_pot
        stx     fmsg

ft_mon  clr     mdmg            it: hits on 7-19 of 0-19, or 11-19 if
        lda     #20             you have a shield
        jsr     Rnd
        ldb     #7
        tst     shield
        beq     ft_m1
        ldb     #11
ft_m1   stb     tmp
        cmpa    tmp
        blo     ft_say
        ldy     mdef
        lda     3,y
        jsr     Rnd
        inca
        sta     mdmg
        lda     #FXTHUD
        sta     fsnd
        lda     hp
        suba    mdmg
        bhi     ft_m2
        clr     hp
        jmp     ft_dead
ft_m2   sta     hp
ft_say  jsr     Turn            say what happened
        jmp     ft_key

* Turn: the two lines for a turn, and its sound
Turn    lda     fsnd
        jsr     Sfx
        jsr     Clean
        jsr     Line1
        ldx     fmsg
        jsr     PutStr
        ldb     pdmg
        beq     tu_1
        clra
        jsr     PutNum
        ldx     #f_dot
        jsr     PutStr
tu_1    jsr     Line2
        ldx     #f_the
        jsr     PutStr
        jsr     MName
        ldx     #f_mmis
        ldb     mdmg
        beq     tu_2
        ldx     #f_mhit
        jsr     PutStr
        clra
        ldb     mdmg
        jsr     PutNum
        ldx     #f_dot
tu_2    jmp     PutStr

ft_run  lda     #10             run: 6 in 10
        jsr     Rnd
        cmpa    #6
        blo     ft_away
        clr     pdmg
        lda     #FXGRAS
        sta     fsnd
        ldx     #f_stuk
        stx     fmsg
        jmp     ft_mon
ft_away ldx     mcur
        lda     #MSTUN
        sta     3,x
        lda     #FXWHOO
        jsr     Sfx
        jsr     Clean
        jsr     Line1
        ldx     #f_away
        jsr     PutStr
        bra     ft_end

ft_win  clr     mhp
        lda     #FXCHIM
        jsr     Sfx
        ldy     mdef
        jsr     Rand
        anda    5,y
        adda    4,y
        sta     mgold
        tfr     a,b
        clra
        addd    gold
        cmpd    #999
        bls     fw_1
        ldd     #999
fw_1    std     gold
        ldx     mcur            it's gone
        ldd     ,x
        std     hcol
        lda     #255
        sta     ,x
        lda     #MRESP
        sta     3,x
        jsr     MFlag
        jsr     Clean
        jsr     Line1
        ldx     #f_win
        jsr     PutStr
        jsr     MName
        ldx     #f_bang
        jsr     PutStr
        jsr     Line2
        ldx     #f_find
        jsr     PutStr
        clra
        ldb     mgold
        jsr     PutNum
        ldx     #f_gold
        jsr     PutStr
        jsr     ft_wait
        jsr     InWin           take it off the map
        bne     ft_out
        jsr     DrawHex
        bra     ft_out
ft_end  jsr     ft_wait
ft_out  ldx     #0
        stx     fight
        jmp     TnLeave
ft_wait lda     #MENUY          "press space" in place of the menu
        ldb     #MSGY-2
        jsr     Wipe
        ldx     #t_fgo
        jsr     PutList
        jmp     TnKey

ft_dead jsr     Turn
        jsr     ft_wait
        ldd     gold            you lose half your gold, and wake at
        lsra                    home next morning
        rorb
        std     gold
        lda     hpmax
        sta     hp
        jsr     Morning
        jsr     Clean
        jsr     Line1
        ldx     #f_dead
        jsr     PutStr
        jsr     Line2
        ldx     #f_wake
        jsr     PutStr
        ldx     towntab+2
        jsr     PutStr
        ldx     #f_half
        jsr     PutStr
        jsr     ft_wait
        ldx     #0
        stx     fight
        lda     #STARTC
        ldb     #STARTR
        std     pcol
        lda     #$3F
        sta     $FFA7
        jsr     Recam
        jmp     tn_up

* Big: picture U at X, each pixel 4 x 4
Big     lda     #8
        sta     cnt
bg_col  pshs    x
        lda     #20
        sta     cnt2
bg_row  lda     ,u
        lsra
        lsra
        lsra
        lsra
        jsr     bg_px
        leax    2,x
        lda     ,u+
        anda    #15
        jsr     bg_px
        leax    4*STRIDE-2,x
        dec     cnt2
        bne     bg_row
        puls    x
        leax    4,x
        dec     cnt
        bne     bg_col
        rts
bg_px   cmpa    #MKEY
        beq     bg_x
        ldb     #17
        mul
        tfr     b,a
        std     ,x
        std     STRIDE,x
        std     2*STRIDE,x
        std     3*STRIDE,x
bg_x    rts

t_fmen  fcb     MENUY,6,$CC
        fcc     "1  ATTACK"
        fcb     0,MENUY+10,6,$CC
        fcc     "2  DRINK A POTION"
        fcb     0,MENUY+20,6,$CC
        fcc     "3  RUN AWAY"
        fcb     0,255
t_fgo   fcb     MENUY,6,$CC
        fcc     "PRESS SPACE"
        fcb     0,255
f_face  fcc     "YOU FACE A "
        fcb     0
f_bang  fcc     "!"
        fcb     0
f_hp    fcc     " HP "
        fcb     0
f_miss  fcc     "YOU MISS."
        fcb     0
f_hit   fcc     "YOU HIT FOR "
        fcb     0
f_dot   fcc     "."
        fcb     0
f_pot   fcc     "YOU DRINK A POTION."
        fcb     0
f_none  fcc     "YOU HAVE NO POTIONS."
        fcb     0
f_the   fcc     "THE "
        fcb     0
f_mmis  fcc     " MISSES YOU."
        fcb     0
f_mhit  fcc     " HITS YOU FOR "
        fcb     0
f_stuk  fcc     "YOU CAN'T GET AWAY!"
        fcb     0
f_away  fcc     "YOU GET AWAY!"
        fcb     0
f_win   fcc     "YOU DEFEAT THE "
        fcb     0
f_find  fcc     "YOU FIND "
        fcb     0
f_gold  fcc     " GOLD."
        fcb     0
f_dead  fcc     "YOU ARE CARRIED FROM THE FIELD."
        fcb     0
f_wake  fcc     "YOU WAKE IN "
        fcb     0
f_half  fcc     ", POORER."
        fcb     0

        include mondat.asm
ovlend  rmb     1               (end of what's loaded)
mons    rmb     4*NMON
monend  rmb     1
mfirst  rmb     2
mcur    rmb     2
mdef    rmb     2
fmsg    rmb     2
mbud    rmb     1
mcnt    rmb     1
terr2   rmb     1
mhp     rmb     1
pdmg    rmb     1
mdmg    rmb     1
mgold   rmb     1
fsnd    rmb     1
wclr    rmb     2

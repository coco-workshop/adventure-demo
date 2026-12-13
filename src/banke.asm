********************************************************************
* Bank E: the inventory, and rolling a new hero. Like bank B, it's a
* separate assembly, run at $6000. See CallE in hexmap.asm.
********************************************************************
        org     $6000
        jmp     Inv             EINV
        jmp     Sell            ESELL
        jmp     NewHero         EHERO
        jmp     LdMsg           ELDMSG

ROW1    equ     12              pixel row of the first boxes
PITCH   equ     26              rows from each to the next
INFOY   equ     157             text: the thing chosen, what it does,
HELPY   equ     174             what you can do with it,
KEYSY   equ     183             other keys,
QSTY    equ     192             and the quest

* --- the inventory: five columns of five boxes. The first two are
*     what's worn, the rest the pack
Sell    lda     #1
        bra     in_go
Inv     clra
in_go   sta     selling
        jsr     Recalc
        ldd     #$0200          start at the first in the pack
        std     curc
        jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        ldx     #t_inv
        jsr     PutList
        lda     #QSTY
        ldb     #1
        jsr     TextAt
        ldx     #qtab
        lda     quest
        lsla
        ldx     a,x
        jsr     PutStr
        ldu     #sprdat
        ldx     #TSCR+36*STRIDE+62
        jsr     Big
        jsr     DrawAll
        ldx     #0
        stx     imsg
        jsr     Info
        jsr     TnShow

in_lp   lda     #$EE            box the one chosen
        jsr     Box
        jsr     InvKey
        cmpa    #4
        bhs     in_act
        pshs    a
        lda     #$AA
        jsr     Box
        ldx     #0
        stx     imsg
        puls    a
        ldx     #curr           up, down: the row
        lsra
        bcs     in_plus
        tsta
        beq     in_dec
        ldx     #curc
in_dec  dec     ,x
        bpl     in_mvd
        lda     #4
        sta     ,x
        bra     in_mvd
in_plus tsta
        beq     in_inc
        ldx     #curc
in_inc  lda     ,x
        inca
        cmpa    #5
        blo     in_set
        clra
in_set  sta     ,x
in_mvd  jsr     Info
        bra     in_lp

in_act  suba    #4
        beq     in_spc
        deca
        beq     in_r
        deca
        lbeq    in_x
        deca
        lbeq    in_pot
        deca
        beq     in_eat
        rts                     I: done

in_eat  jsr     Eat
        ldx     #t_ate
        tsta
        lbeq    in_chg
        ldx     #t_nofd
        deca
        lbeq    in_bad
        ldx     #t_nohg
        jmp     in_bad

in_r    lda     #1
        bra     in_use
in_spc  clra
in_use  sta     right
        jsr     CurIdx
        ldx     #gear
        abx
        lda     ,x
        lbeq    in_lp
        cmpb    #NSLOT
        bhs     in_pack
        ldu     #gear+NSLOT     worn: take it off, if there's room
in_fr   tst     ,u
        beq     in_off
        leau    1,u
        cmpu    #gear+NGEAR
        blo     in_fr
        ldx     #t_full
        jmp     in_bad
in_off  ldb     ,u              swap them
        sta     ,u
        stb     ,x
        ldx     #0
        jmp     in_chg
in_pack tst     selling
        bne     in_sell
        pshs    x               in the pack: put it on
        jsr     ItemX
        lda     2,x
        cmpa    #3              a weapon?
        bne     in_w1
        ldb     #4
        addb    right
        bra     in_wear
in_w1   ldx     #slotty         which slot takes it?
        ldb     #255
in_w2   incb
        cmpa    b,x
        bne     in_w2
        tsta                    a ring?
        bne     in_wear
        ldb     right
        bne     in_wear
        tst     gear            left hand, unless only the right's
        beq     in_wear         free
        tst     gear+1
        bne     in_wear
        incb
in_wear ldu     #gear
        leau    b,u
        puls    x
        lda     ,x
        ldb     ,u
        sta     ,u
        stb     ,x
        ldx     #0
        jmp     in_chg
in_sell pshs    x               sure?
        lda     #HELPY
        ldb     #HELPY+9
        jsr     Wipe
        lda     #HELPY
        ldb     #1
        jsr     TextAt
        lda     #$77
        sta     tclr
        lda     iid
        jsr     Half
        clra
        ldx     #t_sell
        jsr     AskGold
        puls    x
        beq     in_sold
        ldx     #0
        jmp     in_chg
in_sold lda     ,x              sell it
        clr     ,x
        jsr     Half
        clra
        addd    gold
        jsr     Cap
        std     gold
        lda     #FXCHIM
        jsr     Sfx
        ldx     #t_sold
        jmp     in_chg

in_x    jsr     CurIdx          X: drop it (twice, to be sure)
        cmpb    #NSLOT
        lblo    in_lp
        ldx     #gear
        abx
        tst     ,x
        lbeq    in_lp
        pshs    x
        ldx     #t_sure
        stx     imsg
        jsr     Info
        jsr     InvKey
        puls    x
        cmpa    #6
        beq     in_drop
        ldx     #0
        stx     imsg
        jsr     Info
        jmp     in_lp
in_drop clr     ,x
        ldx     #t_gone
        bra     in_chg

in_pot  ldx     #t_npot         P: drink a potion
        lda     potions
        beq     in_bad
        ldx     #t_well
        lda     hp
        cmpa    hpmax
        bhs     in_bad
        jsr     Drink
        lda     #FXCHIM
        jsr     Sfx
        ldx     #t_bett
in_chg  stx     imsg            something's changed, with message X
        jsr     Recalc
        jsr     DrawAll
        jsr     Info
        jmp     in_lp
in_bad  stx     imsg
        lda     #FXTHUD
        jsr     Sfx
        jsr     Info
        jmp     in_lp

* Half: B = what thing A sells for
Half    jsr     ItemX
        ldb     3,x
        lsrb
        rts

* CurIdx: B = where in gear the one chosen is. CellIdx: or the one at
* column A, row B
CurIdx  ldd     curc
CellIdx cmpa    #2
        bhs     ci_pk
        ldx     #cells
        tsta
        beq     ci_1
        addb    #5
ci_1    ldb     b,x
        rts
ci_pk   pshs    a
        lda     #3
        mul
        addb    ,s+
        addb    #NSLOT-2
        rts
cells   fcb     3,8,4,0,2       helmet, necklace, weapon, ring, gloves
        fcb     9,6,5,1,7       cloak, armor, shield, ring, boots

* CellX: X = screen address of the box at column A, row B
CellX   pshs    a
        lda     #PITCH
        mul
        addb    #ROW1
        lda     #STRIDE
        mul
        addd    #TSCR
        tfr     d,x
        ldu     #colx
        puls    a
        ldb     a,u
        abx
        rts
colx    fcb     44,100,120,133,146

* Box: draw the box of the one chosen, in colour A
Box     sta     bclr
        ldd     curc
DoBox   jsr     CellX
        lda     bclr
        bsr     bx_bar
        lda     #22
        sta     cnt
        lda     bclr
        anda    #$F0
        ldb     bclr
        andb    #$0F
bx_lp   sta     ,x
        stb     11,x
        leax    STRIDE,x
        dec     cnt
        bne     bx_lp
        lda     bclr
bx_bar  ldb     #12
bx_br   decb
        sta     b,x
        tstb
        bne     bx_br
        leax    STRIDE,x
        rts

* DrawAll: the numbers, and all the boxes
DrawAll jsr     Panel
        clr     dcol
da_col  clr     drow
da_row  jsr     Cell
        inc     drow
        lda     drow
        cmpa    #5
        blo     da_row
        inc     dcol
        lda     dcol
        cmpa    #5
        blo     da_col
        rts

Cell    lda     #$AA
        sta     bclr
        ldd     dcol
        jsr     DoBox
        ldd     dcol
        jsr     CellIdx
        stb     dslot
        ldd     dcol
        jsr     CellX
        leax    4*STRIDE+2,x
        ldu     #gear
        ldb     dslot
        clr     ghost
        lda     b,u
        bne     ic_got
        cmpb    #NSLOT          nothing in the pack here: black
        bhs     ic_blk
        inc     ghost           nothing worn: the shape of something
        ldu     #ghosts         that could be
        lda     b,u
ic_got  deca
        ldu     #icpic
        lda     a,u
        ldb     #128
        mul
        addd    #icons
        tfr     d,u
        lda     #16
        sta     cnt
ic_row  ldb     #8
        stb     cnt2
ic_byt  lda     ,u+
        tst     ghost
        beq     ic_put
        clrb
        bita    #$F0
        beq     ic_1
        ldb     #$A0
ic_1    bita    #$0F
        beq     ic_2
        orb     #$0A
ic_2    tfr     b,a
ic_put  sta     ,x+
        dec     cnt2
        bne     ic_byt
        leax    STRIDE-8,x
        dec     cnt
        bne     ic_row
        rts
ic_blk  lda     #16
        sta     cnt
ic_b1   ldb     #8
ic_b2   clr     ,x+
        decb
        bne     ic_b2
        leax    STRIDE-8,x
        dec     cnt
        bne     ic_b1
        rts
ghosts  fcb     21,21,12,11,2,5,7,14,18,16

* TextAt: text at row A, column B, in white
TextAt  stb     tcol
        ldb     #$CC
        stb     tclr
        jmp     TextY

* Panel: the numbers down the left
Panel   clr     dcol
pn_st   lda     dcol
        ldb     #10
        mul
        tfr     b,a
        adda    #ROW1
        ldb     #1
        jsr     TextAt
        lda     dcol
        ldb     #4
        mul
        ldx     #stnam
        abx
        jsr     PutStr
        lda     #$EE
        sta     tclr
        lda     #5
        sta     tcol
        ldx     #estat
        ldb     dcol
        abx
        clra
        ldb     ,x
        jsr     PutNum
        jsr     Gap
        lda     #9
        sta     tcol
        ldx     #smod
        ldb     dcol
        abx
        lda     ,x
        jsr     PutSgn
        jsr     Gap
        inc     dcol
        lda     dcol
        cmpa    #6
        blo     pn_st
        ldx     #t_panl
        jsr     PutList
        lda     #ROW1+64        LEVEL
        ldb     #7
        jsr     ValAt
        ldb     level
        jsr     PutNB
        lda     #ROW1+72        XP n/n
        ldb     #4
        jsr     ValAt
        ldd     xp
        jsr     PutNum
        lda     level
        cmpa    #MAXLEV
        bhs     pn_top
        ldx     #xptab-2
        lsla
        ldd     a,x
        pshs    d
        lda     #$2F
        jsr     PutCh
        puls    d
        jsr     PutNum
pn_top  jsr     RAlign
        lda     #ROW1+80        HP n/n
        ldb     #4
        jsr     ValAt
        clra
        ldb     hp
        jsr     PutNum
        lda     #$2F
        jsr     PutCh
        ldb     hpmax
        jsr     PutNB
        lda     #ROW1+88        MP n/n
        ldb     #4
        jsr     ValAt
        clra
        ldb     mp
        jsr     PutNum
        lda     #$2F
        jsr     PutCh
        ldb     mpmax
        jsr     PutNB
        lda     #ROW1+96        GOLD
        ldb     #6
        jsr     ValAt
        ldd     gold
        jsr     PutNum
        jsr     RAlign
        lda     #ROW1+104       POTIONS
        ldb     #9
        jsr     ValAt
        ldb     potions
        jsr     PutNB
        lda     #ROW1+112       RATIONS
        ldb     #9
        jsr     ValAt
        ldb     rations
        jsr     PutNB
        lda     #ROW1+120       HITS n-n
        ldb     #6
        jsr     ValAt
        lda     wmin
        adda    pbon
        bgt     pn_1
        lda     #1
pn_1    tfr     a,b
        clra
        jsr     PutNum
        lda     #$2D
        jsr     PutCh
        lda     wmin
        adda    wrng
        deca
        adda    pbon
        bgt     pn_2
        lda     #1
pn_2    tfr     a,b
        jsr     PutNB
        lda     #ROW1+128       DEFENSE, as it counts
        ldb     #9
        jsr     ValAt
        lda     mthr
        suba    #7
        bsr     PutInt
        jsr     RAlign
        lda     #ROW1+136       ARMOR
        ldb     #7
        jsr     ValAt
        ldb     parm
        bsr     PutNB
        bra     RAlign
* PutNB: number B, then right-align it (RAlign)
PutNB   clra
        jsr     PutNum
* RAlign: move the number just put, from column vstart, to end at the
* boxes (column 14). Each column is 3 bytes
RAlign  lda     #14
        suba    tcol
        bls     ra_x
        ldb     #3
        mul
        stb     rak
        lda     tcol
        ldb     #3
        mul
        stb     raend
        lda     vstart
        ldb     #3
        mul
        stb     rabeg
        ldx     tbase
        lda     #7
        sta     cnt
ra_row  ldb     raend
ra_cp   decb
        lda     b,x
        pshs    b
        addb    rak
        sta     b,x
        puls    b
        cmpb    rabeg
        bhi     ra_cp
        lda     rak
ra_cl   clr     b,x
        incb
        deca
        bne     ra_cl
        leax    STRIDE,x
        dec     cnt
        bne     ra_row
        lda     #14
        sta     tcol
ra_x    rts
* ValAt: TextAt, for a number to right-align
ValAt   stb     vstart
        jmp     TextAt
* Gap: spaces up to the boxes
Gap     lda     tcol            (up to the boxes)
        cmpa    #14
        bhs     gp_x
        lda     #32
        jsr     PutCh
        bra     Gap
gp_x    rts
* PutInt: number A, maybe negative
PutInt  tfr     a,b
        tsta
        bpl     pi_b
        pshs    a
        lda     #$2D
        jsr     PutCh
        puls    b
        negb
pi_b    clra
        jmp     PutNum

* PutSgn: number A, with a + or a -
PutSgn  pshs    a
        ldb     #$2B
        tsta
        bpl     sg_1
        ldb     #$2D
sg_1    tfr     b,a
        jsr     PutCh
        puls    b
        tstb
        bpl     sg_2
        negb
sg_2    clra
        jmp     PutNum

* Info: what's chosen, or message imsg, and what can be done
Info    jsr     WaitV
        lda     #INFOY
        ldb     #KEYSY
        jsr     Wipe
        lda     #INFOY
        ldb     #1
        jsr     TextAt
        jsr     CurIdx
        stb     dslot
        ldx     #gear
        abx
        lda     ,x
        sta     iid
        cmpb    #NSLOT
        bhs     if_1
        ldx     #t_slot         where it is
        lslb
        abx
        ldx     ,x
        jsr     PutStr
        ldx     #t_col
        jsr     PutStr
if_1    lda     #$EE
        sta     tclr
        ldx     #t_no
        lda     iid
        beq     if_2
        jsr     ItemX
        ldx     ,x
if_2    jsr     PutStr
        ldx     imsg
        beq     if_wht
        pshs    x
        lda     #INFOY+9
        ldb     #1
        jsr     TextAt
        lda     #$77
        sta     tclr
        puls    x
        jmp     PutStr
if_wht  lda     iid
        bne     if_3
        rts
if_3    lda     #INFOY+9       what it does
        ldb     #1
        jsr     TextAt
        lda     iid
        jsr     ItemX
        stx     irec
        lda     2,x
        cmpa    #3
        bne     if_4
        ldx     #t_hits
        jsr     PutStr
        ldx     irec
        clra
        ldb     4,x
        jsr     PutNum
        lda     #$2D
        jsr     PutCh
        ldx     irec
        ldb     4,x
        addb    5,x
        decb
        clra
        jsr     PutNum
        bra     if_help
if_4    lda     4,x
        beq     if_5
        pshs    a
        ldx     #t_def
        jsr     PutStr
        puls    a
        jsr     PutSg2
if_5    ldx     irec
        lda     5,x
        beq     if_6
        pshs    a
        ldx     #t_arm
        jsr     PutStr
        puls    a
        jsr     PutSg2
if_6    ldx     irec
        lda     6,x
        bmi     if_help
        ldb     #4
        mul
        ldx     #stnam
        abx
        jsr     PutStr
        inc     tcol
        ldx     irec
        lda     7,x
        jsr     PutSgn
if_help lda     #HELPY
        ldb     #1
        jsr     TextAt
        lda     #$77
        sta     tclr
        lda     dslot
        ldx     #t_hoff
        cmpa    #NSLOT
        blo     if_say
        tst     selling
        bne     if_sell
        ldx     irec
        lda     2,x
        ldx     #t_hlr          rings and weapons go in either hand
        tsta
        beq     if_say
        cmpa    #3
        beq     if_say
        ldx     #t_hon
if_say  jmp     PutStr
if_sell ldx     #t_hsel
        jsr     PutStr
        lda     iid
        jsr     Half
        clra
        jsr     PutNum
        ldx     #t_gld
        jmp     PutStr
PutSg2  jsr     PutSgn
        lda     #2
        adda    tcol
        sta     tcol
        rts

* --- NewHero: roll until we like it
NewHero jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        ldx     #t_roll
        jsr     PutList
nh_roll clr     dcol
nh_st   lda     #4              four dice
        sta     cnt2
        clr     rsum
        lda     #6
        sta     rlow
nh_die  lda     #6
        jsr     Rnd
        inca
        cmpa    rlow
        bhs     nh_1
        sta     rlow
nh_1    adda    rsum
        sta     rsum
        dec     cnt2
        bne     nh_die
        suba    rlow            less the lowest
        ldx     #stats
        ldb     dcol
        abx
        sta     ,x
        inc     dcol
        lda     dcol
        cmpa    #6
        blo     nh_st
        jsr     Recalc
        jsr     WaitV
        clr     dcol            show them
nh_put  lda     dcol
        ldb     #20
        mul
        addb    #36
        tfr     b,a
        ldb     #20
        jsr     TextAt
        lda     #$EE
        sta     tclr
        ldx     #stats
        ldb     dcol
        abx
        clra
        ldb     ,x
        jsr     PutNum
        lda     #32
        jsr     PutCh
        lda     #24
        sta     tcol
        ldx     #smod
        ldb     dcol
        abx
        lda     ,x
        jsr     PutSgn
        inc     dcol
        lda     dcol
        cmpa    #6
        blo     nh_put
        jsr     TnShow
nh_key  jsr     InvKey
        cmpa    #5              R: again
        lbeq    nh_roll
        cmpa    #4              SPACE: go
        bne     nh_key
        jsr     Recalc
        lda     hpmax
        sta     hp
        lda     mpmax
        sta     mp
        rts

* LdMsg: lmsg = GAME LOADED, and which version saved it
LdMsg   lda     #BNKG           which version saved it (bank G's hbuf)
        sta     $FFA4
        ldd     HBUFG+$2000+252
        pshs    d
        lda     #OVLPG          lmsg is in the overlay: there at $8000
        sta     $FFA4
        ldu     #lmsg+$2000
        ldx     #t_ldd
        bsr     lm_cp
        puls    d
        cmpd    #0
        bne     lm_v
        ldx     #t_lold
        bsr     lm_cp
        bra     lm_x
lm_v    pshs    d               major, minor and patch: 4, 6 and 6 bits
        tfr     a,b
        lsrb
        lsrb
        lsrb
        lsrb
        bsr     lm_n
        ldd     ,s
        lsra
        rorb
        lsra
        rorb
        lsra
        rorb
        lsra
        rorb
        lsra
        rorb
        lsra
        rorb
        bsr     lm_n2
        puls    d
        bsr     lm_n2
        lda     #$2E
        sta     ,u+
lm_x    clr     ,u
        lda     #$3C
        sta     $FFA4
        rts
lm_n2   lda     #$2E            .
        sta     ,u+
        andb    #63
lm_n    lda     #$2F            B, in digits
lm_t    inca
        subb    #10
        bcc     lm_t
        addb    #$3A
        cmpa    #$30
        beq     lm_1
        sta     ,u+
lm_1    stb     ,u+
        rts
lm_cp   lda     ,x+
        beq     lm_r
        sta     ,u+
        bra     lm_cp
lm_r    rts
t_ldd   fcc     "GAME LOADED, SAVED BY "
        fcb     0
t_lold  fcc     "AN OLDER VERSION."
        fcb     0

* InvKey: wait for all keys up, then for one of keytab's. A = which
InvKey  jsr     WaitV
        jsr     InvScan
        bpl     InvKey
ik_dn   jsr     Rand            (so that luck depends on your timing)
        jsr     WaitV
        jsr     InvScan
        bmi     ik_dn
        rts
InvScan ldx     #keytab
ik_lp   lda     ,x+
        beq     ik_no
        jsr     KeyCol
        anda    ,x+
        bne     ik_got
        leax    1,x
        bra     ik_lp
ik_got  lda     ,x
        rts
ik_no   lda     #255
        rts
* column, row, which: 0 up, 1 down, 2 left, 3 right
keytab  fcb     $F7,8,0         arrows
        fcb     $EF,8,1
        fcb     $DF,8,2
        fcb     $BF,8,3
        fcb     $7F,4,0         W
        fcb     $F7,4,1         S
        fcb     $FD,1,2         A
        fcb     $EF,1,3         D
        fcb     $7F,8,4         SPACE
        fcb     $FB,4,5         R
        fcb     $FE,8,6         X
        fcb     $FE,4,7         P
        fcb     $DF,1,8         E
        fcb     $FD,2,9         I
        fcb     0

t_inv   fcb     1,2,$77
        fcc     "YOUR HERO"
        fcb     0,1,20,$77
        fcc     "WEARING"
        fcb     0,1,44,$77
        fcc     "PACK"
        fcb     0,KEYSY,1,$CC
        fcc     "ARROWS: LOOK P: POTION E: EAT I: DONE"
        fcb     0,255
t_panl  fcb     ROW1+64,1,$CC
        fcc     "LEVEL"
        fcb     0,ROW1+72,1,$CC
        fcc     "XP"
        fcb     0,ROW1+80,1,$CC
        fcc     "HP"
        fcb     0,ROW1+88,1,$CC
        fcc     "MP"
        fcb     0,ROW1+96,1,$CC
        fcc     "GOLD"
        fcb     0,ROW1+104,1,$CC
        fcc     "POTIONS"
        fcb     0,ROW1+112,1,$CC
        fcc     "RATIONS"
        fcb     0,ROW1+120,1,$CC
        fcc     "HITS"
        fcb     0,ROW1+128,1,$CC
        fcc     "DEFENSE"
        fcb     0,ROW1+136,1,$CC
        fcc     "ARMOR"
        fcb     0,255
t_slot  fdb     ts_lr,ts_rr,ts_gl,ts_he,ts_lw,ts_rw,ts_ar,ts_bo,ts_ne,ts_cl
ts_lr   fcc     "LEFT RING"
        fcb     0
ts_rr   fcc     "RIGHT RING"
        fcb     0
ts_gl   fcc     "GLOVES"
        fcb     0
ts_he   fcc     "HELMET"
        fcb     0
ts_lw   fcc     "LEFT WEAPON"
        fcb     0
ts_rw   fcc     "RIGHT WEAPON OR SHIELD"
        fcb     0
ts_ar   fcc     "ARMOR"
        fcb     0
ts_bo   fcc     "BOOTS"
        fcb     0
ts_ne   fcc     "NECKLACE"
        fcb     0
ts_cl   fcc     "CLOAK"
        fcb     0
t_col   fcc     ": "
        fcb     0
t_no    fcc     "EMPTY"
        fcb     0
t_hits  fcc     "HITS FOR "
        fcb     0
t_def   fcc     "DEFENSE "
        fcb     0
t_arm   fcc     "ARMOR "
        fcb     0
t_hoff  fcc     "SPACE: TAKE IT OFF"
        fcb     0
t_hon   fcc     "SPACE: PUT IT ON  X: DROP IT"
        fcb     0
t_hlr   fcc     "SPACE: LEFT HAND  R: RIGHT  X: DROP IT"
        fcb     0
t_hsel  fcc     "SPACE: SELL FOR "
        fcb     0
t_gld   fcc     " GOLD"
        fcb     0
t_sell  fcc     "SELL IT FOR "
        fcb     0

t_full  fcc     "YOUR PACK IS FULL."
        fcb     0
t_sure  fcc     "PRESS X AGAIN TO DROP IT FOR GOOD."
        fcb     0
t_gone  fcc     "YOU LEAVE IT BEHIND."
        fcb     0
t_sold  fcc     "SOLD!"
        fcb     0
t_npot  fcc     "YOU HAVE NO POTIONS."
        fcb     0
t_well  fcc     "YOU'RE IN PERFECT HEALTH."
        fcb     0
t_ate   fcc     "YOU EAT A MEAL."
        fcb     0
t_nofd  fcc     "YOU HAVE NO FOOD."
        fcb     0
t_nohg  fcc     "YOU'RE NOT HUNGRY."
        fcb     0
t_bett  fcc     "YOU FEEL BETTER."
        fcb     0
t_roll  fcb     12,19,$EE
        fcc     "ROLL YOUR HERO"
        fcb     0,36,1,$CC
        fcc     "STRENGTH"
        fcb     0,56,1,$CC
        fcc     "DEXTERITY"
        fcb     0,76,1,$CC
        fcc     "INTELLIGENCE"
        fcb     0,96,1,$CC
        fcc     "CONSTITUTION"
        fcb     0,116,1,$CC
        fcc     "WISDOM"
        fcb     0,136,1,$CC
        fcc     "CHARISMA"
        fcb     0,36,29,$77
        fcc     "HIT HARDER"
        fcb     0,56,29,$77
        fcc     "HIT, DODGE, FLEE"
        fcb     0,76,29,$77
        fcc     "CRITICAL HITS"
        fcb     0,96,29,$77
        fcc     "MORE HEALTH"
        fcb     0,116,29,$77
        fcc     "BETTER POTIONS"
        fcb     0,136,29,$77
        fcc     "LOWER PRICES"
        fcb     0,166,1,$CC
        fcc     "R: ROLL AGAIN     SPACE: BEGIN"
        fcb     0,186,1,$77
        fcc     "FOR HELP, PRESS ? ON THE MAP."
        fcb     0,255
        include icons.asm

bend    rmb     1
selling rmb     1
vstart  rmb     1               (see RAlign)
rak     rmb     1
raend   rmb     1
rabeg   rmb     1
curc    rmb     1               column and row chosen
curr    rmb     1
right   rmb     1
imsg    rmb     2
bclr    rmb     1
dcol    rmb     1
drow    rmb     1
dslot   rmb     1
ghost   rmb     1
iid     rmb     1
irec    rmb     2
rsum    rmb     1
rlow    rmb     1

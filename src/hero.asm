********************************************************************
* The hero: six stats, ten things worn and fifteen carried, and what
* they all add up to
********************************************************************
MAXLEV  equ     20
MAXST   equ     30              a stat can't go higher
NSLOT   equ     10              worn: see slotty in items.asm
NGEAR   equ     25              worn and carried
NPOT    equ     9               most potions
MAXRAT  equ     20              and rations
HUNGRY  equ     24              hours since a meal before you're hungry,
STARVE  equ     48              and before it hurts

* ItemX: X = what there is to know about thing A (1 up)
ItemX   ldb     #8
        mul
        addd    #items-8
        tfr     d,x
        rts

* Recalc: work everything out again, after any change
Recalc  ldx     #stats
        ldu     #estat          stats, with what's worn
        ldb     #6
rc_cp   lda     ,x+
        sta     ,u+
        decb
        bne     rc_cp
        clr     pdef
        clr     parm
        clr     poff
        ldd     #$0102          fists hit for 1 or 2
        std     wmin
        clr     rcs
rc_lp   ldx     #gear
        ldb     rcs
        abx
        lda     ,x
        beq     rc_nx
        jsr     ItemX
        ldb     6,x             a stat it changes
        bmi     rc_ns
        ldu     #estat
        lda     b,u
        adda    7,x
        sta     b,u
rc_ns   lda     2,x
        cmpa    #3              a weapon?
        bne     rc_def
        lda     rcs
        cmpa    #4
        bne     rc_off
        ldd     4,x             in the left hand: its damage
        std     wmin
        bra     rc_nx
rc_off  lda     4,x             in the right: half its least
        inca
        lsra
        sta     poff
        bra     rc_nx
rc_def  ldd     4,x
        adda    pdef
        addb    parm
        std     pdef
rc_nx   inc     rcs
        lda     rcs
        cmpa    #NSLOT
        blo     rc_lp
        ldx     #estat          what they're worth: 10 or 11 is 0, and
        ldu     #smod           each 2 more is 1 more
rc_mod  lda     ,x+
        lsra
        suba    #5
        sta     ,u+
        cmpx    #estat+6
        blo     rc_mod

        lda     #3              CON: 3 health
        ldb     smod+3
        mul
        pshs    b
        lda     level           each level: 4, or 2 after the tenth
        cmpa    #10
        bls     rc_lv
        lsla
        adda    #36
        bra     rc_l2
rc_lv   lsla
        lsla
        adda    #16
rc_l2   adda    ,s+
        sta     hpmax
        cmpa    hp
        bhs     rc_hp
        sta     hp
rc_hp   lda     smod+2          INT: 2 magic, and 2 each level
        adda    level
        lsla
        adda    #4
        bgt     rc_mp
        lda     #2
rc_mp   sta     mpmax
        cmpa    mp
        bhs     rc_st
        sta     mp
rc_st   lda     level           STR, and every second level: damage
        deca
        lsra
        adda    poff
        adda    smod
        sta     pbon
        lda     #5              DEX: of 20, what you need to hit,
        suba    smod+1
        bgt     rc_1
        lda     #1
rc_1    sta     pthr
        lda     #12             to run away,
        adda    smod+1
        sta     prun
        lda     #7              and for them to hit you
        adda    pdef
        adda    smod+1
        cmpa    #16
        ble     rc_2
        lda     #16
rc_2    sta     mthr
        lda     smod+2          INT: to hit twice as hard
        inca
        bpl     rc_3
        clra
rc_3    sta     pcrit
        lda     smod+4          WIS, and your level: what a potion does
        lsla
        adda    #10
        adda    level
        sta     pheal
        rts

* Give: you get thing A. A = 0 if you put it straight on, 1 if it's in
* your pack, or 2 if there's no room and you can't have it
Give    sta     gvid
        jsr     ItemX
        lda     2,x
        sta     gvty
        ldx     #slotty
        ldu     #gear
gv_lp   lda     ,x+
        cmpa    gvty
        bne     gv_nx
        tst     ,u
        beq     gv_on
gv_nx   leau    1,u
        cmpx    #slotty+NSLOT
        blo     gv_lp
gv_pk   tst     ,u+
        beq     gv_in
        cmpu    #gear+NGEAR
        blo     gv_pk
        lda     #2
        rts
gv_in   lda     gvid
        sta     0-1,u
        lda     #1
        rts
gv_on   lda     gvid
        sta     ,u
        jsr     Recalc
        clra
        rts

* Drink: a potion
Drink   dec     potions
        lda     hp
        adda    pheal
        cmpa    hpmax
        bls     dk_1
        lda     hpmax
dk_1    sta     hp
        rts

* Eat: a meal, if it's been 8 hours. A = 0, or 1 if there's no food, or
* 2 if you're not hungry
Eat     lda     hunger
        cmpa    #8
        blo     ea_not
        lda     rations
        beq     ea_none
        dec     rations
        clr     hunger
        lda     hp              worth 2 health, too
        adda    #2
        cmpa    hpmax
        bls     ea_1
        lda     hpmax
ea_1    sta     hp
        lda     #FXCHIM
        jsr     Sfx
        clra
        rts
ea_none lda     #1
        rts
ea_not  lda     #2
        rts

* XCap: D (experience) is at most 9999. Cap: D (gold) at most 999
XCap    cmpd    #9999
        bls     cap_x
        ldd     #9999
        rts
Cap     cmpd    #999
        bls     cap_x
        ldd     #999
cap_x   rts

* names of the stats, 4 bytes each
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

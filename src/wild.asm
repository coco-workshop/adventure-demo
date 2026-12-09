********************************************************************
* Out of doors: boats, shrines, treasure, travellers and nightfall; and
* casting spells
********************************************************************
* OutStep: we've stepped somewhere new
OutStep ldd     pcol
        jsr     HexAt
        sta     terr2
        lda     hraw            somewhere dangerous?
        anda    #$40
        cmpa    dang
        sta     dang
        bls     ow_0
        ldx     #s_dang
        jsr     MsgUp
ow_0    lda     terr2
        clrb
        cmpa    #2              on water: we're in the boat
        bhs     ow_1
        incb
ow_1    cmpb    inboat
        beq     ow_2
        stb     inboat
        ldx     #GSPR
        jsr     CallG
        jsr     Unsprite
        jsr     Sprite
ow_2    jsr     LightNow        has it got dark, or light?
        sta     light
        lda     terr2
        cmpa    #T_SHRINE
        beq     ow_find
        cmpa    #T_CHEST
        beq     ow_find
        cmpa    #2
        blo     ow_sea
        cmpa    #T_TOWN
        bhs     ow_x
        lda     land            (none in the Shadow Realm)
        cmpa    #NLAND
        bhs     ow_x
        tst     light           1 step in 90 by day, a travelling
        bne     ow_x            merchant
        lda     #90
        jsr     Rnd
        tsta
        bne     ow_x
        jsr     BarOff
        ldx     #BMERCH
        jsr     CallB
        jmp     Leave
ow_find jsr     BarOff
        ldx     #GFIND
        jsr     CallG
        clr     terr            2 is if we lost a fight, and 3 if we're
        cmpa    #2              leaving the Shadow Realm
        lbeq    GoHome
        cmpa    #3
        lbeq    GoOut
        jmp     Redraw
ow_sea  lda     #30             1 step in 30 at sea, something comes up
        jsr     Rnd
        tsta
        bne     ow_x
        lda     #3
        jsr     Rnd
        adda    #K_SEA
        jmp     Amb2
s_dang  fcc     "THIS IS A BAD PLACE. KEEP YOUR SWORD DRAWN."
        fcb     0
ow_x    rts

* BookGo: the spellbook
BookGo  jsr     BarOff
        ldx     #GBOOK
        jsr     CallG
        pshs    a
        jsr     Leave
        puls    a
        cmpa    #5
        lbeq    GoHome
        cmpa    #3
        bne     ow_x
        ldx     #FLIGHT         light
        tst     under
        lbne    gs_go
        ldx     #s_lite
        jmp     MsgUp
s_lite  fcc     "IT'S A LITTLE BRIGHTER FOR A MOMENT."
        fcb     0

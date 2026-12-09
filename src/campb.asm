********************************************************************
* Camping: 8 hours' sleep, if nothing finds you. mkind = what might.
* fres is as after a battle
********************************************************************
CAMPHRS equ     8

Camp    jsr     TnPage
        tst     under
        beq     cp_out
        jsr     Dark
        bra     cp_in
cp_out  lda     #3
        jsr     SetTune
        lda     #3
        jsr     DrawPic
cp_in   ldx     #c_camp
        jsr     PutList
        ldx     #c_hung         supper, if there is any
        clr     supper
        lda     rations
        beq     cp_1
        dec     rations
        clr     hunger
        inc     supper
        ldx     #c_eat
cp_1    jsr     Say
        jsr     TnShow
        jsr     SpcKey
        lda     #5              5 times in 20, less your WIS; more in
        suba    smod+4          forest, hills and mountains
        pshs    a
        ldd     pcol
        jsr     HexAt
        cmpa    #T_GRASS
        puls    a
        bls     cp_2
        adda    #3
cp_2    cmpa    #1
        bge     cp_3
        lda     #1
cp_3    sta     tmp2
        lda     #20
        jsr     Rnd
        cmpa    tmp2
        blo     cp_amb

        lda     #CAMPHRS
        jsr     AddHrs
        clrb                    half your health back; a quarter, with
        lda     hunger          no supper; none, if you're hungry
        cmpa    #HUNGRY
        bhs     cp_4
        ldb     hpmax
        lsrb
        lda     supper
        bne     cp_4
        lsrb
cp_4    pshs    b               and half your magic
        lda     mpmax
        lsra
        adda    mp
        cmpa    mpmax
        bls     cp_mp
        lda     mpmax
cp_mp   sta     mp
        puls    b
        tfr     b,a
        adda    hp
        cmpa    hpmax
        bls     cp_5
        lda     hpmax
cp_5    sta     hp
        ldx     #c_wake
        tstb
        bne     cp_6
        ldx     #c_cold
cp_6    jsr     Good
        lda     #1
        sta     fres
        jmp     SpcKey

cp_amb  lda     #CAMPHRS-2      they wake you in the night
        jsr     Rnd
        inca
        jsr     AddHrs
        ldx     #c_amb
        jsr     Bad
        jsr     SpcKey
        clra                    (clear the fire away, before its colours
        ldb     #LINES          are put right)
        jsr     Wipe
        jsr     TuneHere
        jmp     Battle

c_camp  fcb     TITLEY,20,$EE
        fcc     "YOU MAKE CAMP"
        fcb     0,MENUY,8,$CC
        fcc     "PRESS SPACE"
        fcb     0,255
c_eat   fcb     MSGY,1,$77
        fcc     "YOU EAT SUPPER BY THE FIRE."
        fcb     0,255
c_hung  fcb     MSGY,1,$77
        fcc     "YOU HAVE NO SUPPER."
        fcb     0,255
c_wake  fcb     MSGY,1,$77
        fcc     "YOU SLEEP 8 HOURS, AND FEEL BETTER."
        fcb     0,255
c_cold  fcb     MSGY,1,$77
        fcc     "YOU'RE TOO HUNGRY TO SLEEP WELL."
        fcb     0,255
c_amb   fcb     MSGY,1,$77
        fcc     "YOU WAKE: SOMETHING IS IN YOUR CAMP!"
        fcb     0,255

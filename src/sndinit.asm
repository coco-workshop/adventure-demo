* --- SndInit: build the wave tables, install the FIRQ, start -------
SndInit ldx     #wave1
        ldu     #WAVES
        jsr     si_v
        ldx     #wave2
        jsr     si_v
        lda     #$7E            JMP Firq where the ROM's vector goes
        sta     $FEF4
        ldx     #Firq
        stx     $FEF5
        ldx     $FEF8           and Irq, which passes on what isn't ours
        stx     irq_b+1          to BASIC's
        lda     #$7E
        sta     $FEF7
        ldx     #Irq
        stx     $FEF8
        lda     #$3C            sound on, from the DAC
        sta     $FF23
        lda     #8              an IRQ at the vertical border
        sta     $FF92
        lda     #$7C            let the GIME send FIRQs and IRQs, and take
        sta     $FF90            them
        andcc   #$AF
        bra     MusOn
* --- Irq: the GIME's vertical border, 60 times a second: Tick. While the
*     disk's in use that's off (DskOn), and BASIC's IRQs go to BASIC ----
Irq     lda     $FF92           (reading it acknowledges it)
        bita    #8
        beq     irq_b
        lda     #$0E
        tfr     a,dp
        jsr     Tick
        rti
irq_b   jmp     $0000           (BASIC's own, put here by SndInit)
* --- MusOn, MusOff: music on or off. MusSet: play it if it's on and
*     there's a tune here (there's none outdoors). With no music, the
*     timer only runs while an effect is playing, so there's no cost
*     the rest of the time ----
MusOn   lda     #1
        sta     muson
MusSet  lda     tune
        beq     ms_off
        lda     muson
        beq     ms_off
        sta     mplay
SndRun  lda     #$20            start the timer, running at 3.58 MHz
        sta     $FF91
        lda     #SNDPER-SNDPER/256*256
        sta     $FF95
        lda     #SNDPER/256
        sta     $FF94           (this starts it)
        lda     #$20            FIRQs from it
        sta     $FF93
        sta     sndrun
        rts
MusOff  clr     muson
ms_off  pshs    cc
        orcc    #$50
        clr     mplay
        lda     #WAVES/256      both voices silent
        sta     spg1
        sta     sf1+1
        adda    #8
        sta     spg2
        sta     sf2+1
        lda     sfxlen          (an effect stops the timer when it ends)
        bne     mo_x
        sta     sndrun
        sta     $FF93
mo_x    puls    cc
        rts

* --- Sfx: play effect A (FX...), in place of any that's playing ----
Sfx     deca
        ldb     #3
        mul
        addd    #sfxlst
        tfr     d,x
        ldb     2,x
        ldx     ,x
        lda     #$21
        pshs    cc
        orcc    #$50            (the player is held off very briefly)
        stx     sfxp+1
        stb     sfxlen
        sta     sgate
        puls    cc
        tst     sndrun
        beq     SndRun
        rts

* one voice: wave at X -> 8 tables of 256 at U, volume 0 to 7, all
* centred on 63
si_v    clr     tmp             volume * 36
si_vol  clr     cnt
si_lp   ldb     cnt
        lsrb
        lsrb
        lda     b,x
        sta     tmp+1
        bpl     si_pos
        nega
si_pos  ldb     tmp
        mul                     A = size at this volume
        tst     tmp+1
        bpl     si_add
        nega
si_add  adda    #63
        sta     ,u+
        inc     cnt
        bne     si_lp
        lda     tmp
        adda    #36
        sta     tmp
        cmpu    #WAVES+$800
        beq     si_x
        cmpu    #WAVES+$1000
        bne     si_vol
si_x    rts

* TuneHere: the music for where we are, outdoors or underground.
* SetTune: tune A: 0 outdoors, 1 in town, 2 underground,
* 3 camping
TuneHere clra
        tst     under
        beq     SetTune
        lda     #2
SetTune cmpa    tune
        beq     su_tx
        sta     tune
        ldx     #FTUNE
        jmp     CallF
su_tx   rts

********************************************************************
* K saves the game, and L loads it. Bank G does the work: see disk.asm.
* So it does when we sail to another land
********************************************************************
FileKey lda     #$F7
        jsr     KeyCol
        anda    #2
        bne     SavGame
        lda     #$EF
        jsr     KeyCol
        anda    #2
        bne     LodGame
        jmp     CampKey

SavGame ldx     #s_asks
        jsr     Ask
        bne     sg_no
        ldx     #s_busy
        jsr     Msg
        ldx     #GSAVE
        jsr     CallG
        ldx     #s_saved
        tsta
        lbeq    Msg
DskErr  ldx     #s_nof          what went wrong
        deca
        lbeq    Msg
        ldx     #s_bad
        deca
        lbeq    Msg
        ldx     #s_nod
        deca
        lbeq    Msg
        ldx     #s_none
        bra     Msg
sg_no   jmp     BarOff

LodGame ldx     #s_askl
        jsr     Ask
        bne     sg_no
        ldx     #s_busy
        jsr     Msg
        ldx     #GLOAD
        jsr     CallG
        tsta
        beq     lg_ok
        pshs    a
        jsr     BarOff
        jsr     Redraw
        puls    a
        bra     DskErr
lg_ok   jsr     BarOff
        jsr     Black
        lda     ldund           saved in a dungeon?
        cmpa    under
        beq     lg_1
        jsr     Swap
lg_1    jsr     MFlags          take the monsters off the map
        ldx     #GLOAD2
        jsr     CallG
        sta     ldund
        bita    #1              another land, and we're in a dungeon?
        beq     lg_2            then who's up there?
        tst     under
        beq     lg_2
        jsr     Swap
        jsr     MonInit
        jsr     Swap
lg_2    jsr     FogAll
        lda     ldund
        bita    #2
        bne     lg_old
        jsr     MFlags          and put the others on
        bra     lg_3
lg_old  tst     under           (or make some)
        bne     lg_und
        jsr     MonInit
        bra     lg_3
lg_und  jsr     MonIniU
lg_3
        jsr     Recalc
        jsr     NewLand
        ldx     #s_load

* Msg: message X on the status bar, until we move
Msg     pshs    x
        jsr     BarOff
        puls    x
        stx     barmsg
        jmp     BarOn

* NewLand: we're somewhere else: draw it all again
NewLand clr     terr
        ldx     #FSYNC
        jsr     CallF
        ldx     #GSYNC
        jsr     CallG
        ldx     #$FFFF
        stx     lastp
        ldx     #0
        stx     fight
        lda     #255            (its music may be different)
        sta     tune
        jmp     Redraw

* GoSail: from a harbour, to another land
GoSail  deca
        bsr     ToLand
        bne     gl_err
        lda     #24             two days, with meals
        jsr     AddHrs
        lda     #24
        jsr     AddHrs
        clr     hunger
Arrive  ldd     #PORTC*256+PORTR
arr_at  std     pcol
        jsr     Black
        jsr     Reveal
        jsr     FogAll
        jsr     MonInit
        jmp     NewLand
* ToLand: get land A. Z set if we can
ToLand  sta     ldund
        ldx     #GSAIL
        jsr     CallG
        tsta
        rts
* GoDark2: down the stair to the Shadow Realm. GoOut: back to the isle
GoDark2 jsr     Swap
        lda     #NLAND
        bsr     ToLand
        beq     Arrive
        pshs    a
        jsr     Swap
        bra     go_no
GoOut   clra
        bsr     ToLand
        bne     go_err
        ldd     #CAVEC*256+CAVER
        bra     arr_at
go_err  pshs    a
go_no   jsr     Redraw
        puls    a
        jmp     DskErr
gl_err  pshs    a
        ldd     gold            your money back
        addd    #FARE
        jsr     Cap
        std     gold
        jsr     Redraw
        puls    a
        jmp     DskErr

* Ask: question X. Z set for yes
Ask     jsr     Msg
ak_lp   jsr     WaitV
        lda     #$FD            Y
        jsr     KeyCol
        anda    #8
        bne     ak_yes
        lda     #$BF            N
        jsr     KeyCol
        anda    #2
        beq     ak_lp
        lda     #1
        bra     ak_got
ak_yes  clra
ak_got  pshs    a
ak_up   jsr     WaitV           wait for the key to be let go
        clr     $FF02
        lda     $FF00
        ora     #$80
        inca
        bne     ak_up
        puls    a
        tsta
        rts

* MFlags: switch the flags of all the monsters
MFlags  ldx     #mons
mf_lp   ldd     ,x
        cmpa    #255
        beq     mf_nx
        std     hcol
        pshs    x
        jsr     MFlag
        puls    x
mf_nx   leax    4,x
        cmpx    #monend
        blo     mf_lp
        rts

s_asks  fcc     "SAVE YOUR GAME? Y OR N"
        fcb     0
s_askl  fcc     "LOAD YOUR SAVED GAME? Y OR N"
        fcb     0
s_busy  fcc     "ONE MOMENT..."
        fcb     0
s_saved fcc     "GAME SAVED."
        fcb     0
s_load  fcc     "GAME LOADED."
        fcb     0
s_nof   fcc     "THE GAME DISK ISN'T IN THE DRIVE."
        fcb     0
s_bad   fcc     "DISK ERROR. PLEASE CHECK THE DISK."
        fcb     0
s_nod   fcc     "NO DISK DRIVE FOUND."
        fcb     0
s_none  fcc     "THERE'S NO SAVED GAME YET."
        fcb     0

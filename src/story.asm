* --- the story of the four stones. quest is 4 when the Sunstone's home; 5
*     when we're after the others; 6, the Shadow King; 7 when he's beaten;
*     8 when that's told
* Tale: we're talking to the elder, or in a port. A = 0 if there's none of
* that to tell
Tale    lda     quest
        tst     land
        bne     tl_port
        cmpa    #7
        lbeq    tl_end
        lbhi    tl_no
        cmpa    #6
        beq     tl_seen
        lda     #5
        sta     quest
        ldx     #stones         all found?
        ldb     #3
tl_chk  jsr     Stone
        beq     tl_four
        decb
        bne     tl_chk
        inc     quest
        ldx     #FSYNC          there's a stair in the lair now
        jsr     CallF
        lda     #FXCHIM
        jsr     Sfx
tl_seen ldx     #t_seen
tl_page jsr     Page
        jsr     SpcKey
        lda     #1
        rts
tl_four ldx     #t_four
        jsr     Page
        ldx     #stones         say which are
        lda     #112
tl_lp   sta     grow
        jsr     Stone
        beq     tl_nx
        pshs    x
        lda     grow
        ldb     #34
        jsr     GLine
        lda     #$EE
        sta     tclr
        ldx     #t_found
        jsr     PutStr
        puls    x
tl_nx   lda     grow
        adda    #14
        cmpa    #154
        blo     tl_lp
        jsr     SpcKey
        lda     #1
        rts
tl_port cmpa    #4              in another land
        blo     tl_hint
        cmpa    #5
        bne     tl_no
        ldx     #stones-2
        ldb     land
        abx
        abx
        jsr     Stone
        bne     tl_no
        ldx     #t_port
        bra     tl_page
tl_hint ldx     #t_hint
        jsr     PageX
        jsr     SpcKey
        lda     #1
        rts
tl_no   clra
        rts

tl_end  inc     quest
        lda     #FXCHIM
        jsr     Sfx
        ldx     #t_last
        jsr     Page
        lda     #136
        jsr     Yell
        ldx     #t_did
        jsr     PutStr
        ldd     day
        jsr     PutNum
        ldx     #t_days
        jsr     PutStr
        clra
        ldb     level
        jsr     PutNum
        jsr     SpcKey
        lda     #1
        rts

* Stone: Z clear if we have the stone X is about. On to the next
Stone   ldu     #opened
        lda     ,x+
        leau    a,u
        lda     ,x+
        bita    ,u
        rts

* Lands: the second page of the story so far
Lands   ldx     #t_lands
        lda     #TALEPG+1
        bsr     Page1
        jmp     SpcKey

* Page: show page X. They're kept in page TALEPG, so get it from there
Page    lda     #TALEPG
Page1   sta     $FFA4
        ldu     #sbuf
pg_lp   ldd     ,x++
        std     ,u++
        cmpu    #sbuf+768
        blo     pg_lp
        ldx     #sbuf
PageX   pshs    x               (or if it's here)
        jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        puls    x
        jsr     PutList
        jmp     TnShow

* Final: down the stair
Final   ldx     #t_fin1
        bsr     Page
        jmp     SpcKey

* Realm: a gate, or something, in the Shadow Realm. A = 0, or 2 if we lost,
* or 3 if we're leaving
Realm   ldx     #gates
        clr     gi
re_lp   ldd     ,x++
        cmpd    pcol
        beq     re_got
        leax    1,x
        inc     gi
        bra     re_lp
re_got  lda     ,x
        lbeq    re_out          the stair
        ldb     gi
        beq     re_king
        pshs    a
        ldx     #t_gate
        jsr     PageX
        jsr     SpcKey
        puls    a
        jsr     Foe
        bne     re_lost
        ldb     gi              that's open
        ldx     #gbits+3
        abx
        lda     ,x
        ora     doors+1
        sta     doors+1
        jsr     GSync
        clra
        rts
re_lost lda     fres
        bne     re_x
        ldd     #PORTC*256+PORTR
        std     pcol            (ran away: to the start)
        clra
re_x    rts
re_king lda     hpmax
        sta     hp
        lda     mpmax
        sta     mp
        ldx     #sq             everyone we've helped helps us
        clr     allies
        ldb     #20
re_al   lda     ,x+
        inca
        bne     re_an
        inc     allies
re_an   decb
        bne     re_al
        ldx     #t_fin2
        jsr     Page
        lda     allies
        beq     re_go
        lda     #110
        jsr     Yell
        clra
        ldb     allies
        jsr     PutNum
        ldx     #t_ally
        jsr     PutStr
re_go   jsr     SpcKey
        lda     #K_SKING
        jsr     Foe
        bne     re_lost
        inc     quest
        lda     #FXCHIM
        jsr     Sfx
        ldx     #t_fin3
        jsr     Page
        jsr     SpcKey
re_out  lda     #3
        rts

* ReSync: take away gates that are open
ReSync  ldy     #gates+3
        lda     #$10
        sta     grow
rs_lp   lda     grow
        bita    doors+1
        beq     rs_nx
        ldd     ,y
        jsr     HexAt
        lda     hraw
        anda    #$80
        ora     #T_GRASS
        jsr     SetHex
rs_nx   leay    3,y
        lsl     grow
        bne     rs_lp
        rts
t_ally  fcc     " OF THOSE YOU HELPED HAVE COME TO FIGHT BY YOU!"
        fcb     0
Foe     sta     mkind
        ldx     #BBATTLE
        jsr     CallB
        lda     fres
        cmpa    #1
        rts
t_did   fcc     "YOU DID IT IN "
        fcb     0
t_days  fcc     " DAYS, AT LEVEL "
        fcb     0

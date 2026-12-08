* --- Cast: choose a spell, in a battle. Book: or out of one. A = 0 if we
*     don't, or which it was. Heal's done; spdmg = a fireball's damage
NSPELL  equ     5
spells  fdb     sp_heal         name; level you learn it, what it costs,
        fcb     1,3,3           and where: 1 battle, 2 not, 3 both
        fdb     sp_fire
        fcb     2,4,1
        fdb     sp_lite
        fcb     3,2,2
        fdb     sp_frz
        fcb     4,5,1
        fdb     sp_home
        fcb     5,8,2
sp_heal fcc     "HEAL"
        fcb     0
sp_fire fcc     "FIREBALL"
        fcb     0
sp_lite fcc     "LIGHT"
        fcb     0
sp_frz  fcc     "FREEZE"
        fcb     0
sp_home fcc     "TELEPORT HOME"
        fcb     0

Cast    lda     #1
        sta     gmode
        lda     #126
        ldb     #169
        jsr     Wipe
        lda     #126
        sta     grow
        lda     #156
        ldb     #23
        bra     sp_go
Book    lda     #2
        sta     gmode
        jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        ldx     #t_book
        jsr     PutList
        lda     #60
        sta     grow
        lda     #34
        ldb     #6
sp_go   jsr     GLine           MP n/n
        ldx     #t_mp0
        jsr     PutStr
        clra
        ldb     mp
        jsr     PutNum
        lda     #$2F
        jsr     PutCh
        clra
        ldb     mpmax
        jsr     PutNum
        clr     gi
        clr     gnum
        ldx     #spells
sp_lp   stx     gptr
        lda     2,x
        cmpa    level
        bhi     sp_nx
        lda     4,x
        anda    gmode
        beq     sp_nx
        ldu     #gpick
        ldb     gnum
        lda     gi
        sta     b,u
        inc     gnum
        lda     grow
        ldb     #6
        jsr     GLine
        lda     gnum
        adda    #$30
        jsr     PutCh
        inc     tcol
        inc     tcol
        ldx     gptr
        ldx     ,x
        jsr     PutStr
        lda     #23
        sta     tcol
        ldx     gptr
        clra
        ldb     3,x
        jsr     PutNum
        ldx     #t_mp
        jsr     PutStr
        lda     grow
        adda    #10
        ldb     gmode
        cmpb    #1
        beq     sp_rw
        adda    #8
sp_rw   sta     grow
sp_nx   ldx     gptr
        leax    5,x
        inc     gi
        lda     gi
        cmpa    #NSPELL
        blo     sp_lp
        lda     grow
        ldb     #6
        jsr     GLine
        ldx     #t_bk
        jsr     PutStr
        lda     gmode
        cmpa    #1
        beq     sp_key
        jsr     TnShow
sp_key  jsr     TnKey
        cmpa    #8
        beq     sp_no
        cmpa    gnum
        bhs     sp_key
        ldu     #gpick
        lda     a,u
        sta     gi
        ldb     #5
        mul
        addd    #spells
        tfr     d,x
        lda     mp
        suba    3,x
        bhs     sp_ok
        lda     #FXTHUD         not enough
        jsr     Sfx
        bra     sp_key
sp_no   clra
        rts
sp_ok   sta     mp
        lda     gi
        beq     sp_hl
        deca
        bne     sp_x
        lda     #10             a fireball: 6 to 15, and your level and INT
        jsr     Rnd
        adda    #6
        adda    level
        adda    smod+2
        sta     spdmg
sp_x    lda     gi
        inca
        rts
sp_hl   lda     smod+4          heal: 8, and your level and WIS
        lsla
        adda    level
        adda    #8
        adda    hp
        cmpa    hpmax
        bls     sp_h1
        lda     hpmax
sp_h1   sta     hp
        lda     #FXCHIM
        jsr     Sfx
        bra     sp_x

* GLine: text at row A, column B, in white
GLine   stb     tcol
        ldb     #$CC
        stb     tclr
        jmp     TextY
t_book  fcb     12,15,$EE
        fcc     "SPELLBOOK"
        fcb     0,150,1,$77
        fcc     "YOU LEARN MORE SPELLS AS YOU GO UP IN"
        fcb     0,160,1,$77
        fcc     "LEVEL. SLEEP TO REGAIN YOUR MAGIC."
        fcb     0,255
t_mp0   fcc     "MAGIC "
        fcb     0
t_mp    fcc     " MAGIC"
        fcb     0
t_bk    fcc     "SPACE: BACK"
        fcb     0

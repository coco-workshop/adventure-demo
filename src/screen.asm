********************************************************************
* Whole screens: towns, battles and the inventory. They're drawn at
* TSCR, on four pages of the map's screen memory that are nowhere near
* the view: those get redrawn if we ever walk there.
********************************************************************
TSCR    equ     $8000
* TnPage: find four pages for a screen, and map them: the first four,
* unless the view (or its twin past the seam) is near either end of
* the buffer; then four in the middle
TnPage  clrb
        ldx     vrow
        cmpx    #300
        blo     tn_mid
        cmpx    #900
        bls     tn_pg
tn_mid  ldb     #$12
tn_pg   stb     tpage
        ldx     #$FFA4
tn_map  stb     ,x+
        incb
        cmpx    #$FFA8
        blo     tn_map
        rts

* TnShow: show that screen
TnShow  jsr     WaitV
        lda     tpage
        lsla
        lsla
        clrb
        std     $FF9D
        clr     $FF9F
        rts

* Wipe: black from pixel row A up to row B. Fill: colour wclr
Wipe    clr     wclr
        clr     wclr+1
Fill    pshs    b
        ldb     #STRIDE
        mul
        addd    #TSCR
        tfr     d,x
        puls    a
        ldb     #STRIDE
        mul
        addd    #TSCR
        std     tmp
        ldd     wclr
wp_lp   std     ,x++
        cmpx    tmp
        blo     wp_lp
        rts

* TextY: text goes at pixel row A
TextY   ldb     #STRIDE
        mul
        addd    #TSCR
        std     tbase
        rts

* PutList: X -> row, column, colour, string, 0; ... ; 255
PutList lda     ,x+
        cmpa    #255
        beq     pl_x
        jsr     TextY
        lda     ,x+
        sta     tcol
        lda     ,x+
        sta     tclr
        jsr     PutStr
        jmp     PutList
pl_x    rts

* SpcKey: wait for SPACE
SpcKey  jsr     TnKey
        cmpa    #8
        bne     SpcKey
        rts

* TnKey: wait for all keys up, then for 1-8 or SPACE. A = 0-7, or 8
TnKey   jsr     WaitV
        jsr     TnScan
        bpl     TnKey
tk_dn   jsr     Rand            (so that luck depends on your timing)
        jsr     WaitV
        jsr     TnScan
        bmi     tk_dn
        rts
TnScan  ldd     #$FD00
ts_lp   pshs    d
        jsr     KeyCol
        anda    #$10            the number keys are all in this row
        puls    d
        bne     ts_got
        lsla                    next column: FD FB F7...
        inca
        incb
        cmpb    #7
        blo     ts_lp
        lda     #$FE            8's in the next
        jsr     KeyCol
        ldb     #7
        anda    #$20
        bne     ts_got
        lda     #$7F
        jsr     KeyCol
        ldb     #8
        anda    #8
        bne     ts_got
        ldb     #255
ts_got  tfr     b,a
        tsta
        rts


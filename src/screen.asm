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
        cmpx    #780
        bls     tn_pg
tn_mid  ldb     #$12
tn_pg   stb     tpage
        lda     #255            (no changing colours, unless DrawPic's
        sta     anpic           called)
        jsr     Pal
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
        bsr     Pal
        bsr     an_pic          with its changing colours
        lbmi    an_x
        lda     anoff
        jsr     an_set
        leax    6,x
        lda     anoff2
        bra     an_set

* LightNow: A = how light it is (see light)
LightNow clra
        tst     under
        bne     ln_x
        ldb     hour
        cmpb    #6
        blo     ln_2
        beq     ln_1
        cmpb    #18
        blo     ln_x
        cmpb    #20
        blo     ln_1
ln_2    inca
ln_1    inca
ln_x    rts

* MapPal: the colours for the map, by day or night. Pal: the usual ones
MapPal  bsr     LightNow
        sta     light
        ldx     #duskpal
        deca
        beq     pa_go
        ldx     #nightpal
        deca
        beq     pa_go
Pal     ldx     #palette
pa_go   ldu     #$FFB0
pa_lp   lda     ,x+
        sta     ,u+
        cmpu    #$FFC0
        blo     pa_lp
        rts

* an_pic: X = colours for picture anpic; N set if there's none
an_pic  ldb     anpic
        lda     #12
        mul
        ldx     #anims
        abx
        tst     anpic
        rts

* Anim: change the colours in picture anpic, if it's time. Each frame
Anim    bsr     an_pic
        lbmi    an_x
        inc     antick
        lda     antick
        anda    #7
        bne     an_x
        lda     anoff
        inca
        cmpa    #3
        blo     an_1
        clra
an_1    sta     anoff
        jsr     an_set
        leax    6,x             the second set's slower
        lda     antick
        bita    #8
        bne     an_x
        lda     anoff2
        inca
        cmpa    #3
        blo     an_2
        clra
an_2    sta     anoff2
an_set  adda    #3              A = which is first
        pshs    a
        clrb
an_lp   ldu     #$FFB0
        lda     b,x
        leau    a,u
        pshs    b
        lda     1,s
        ldb     a,x
        stb     ,u
        inca
        cmpa    #6
        blo     an_3
        lda     #3
an_3    sta     1,s
        puls    b
        incb
        cmpb    #3
        blo     an_lp
        puls    a
an_x    rts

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
        jsr     Anim
        jsr     TnScan
        bpl     TnKey
tk_dn   jsr     Rand            (so that luck depends on your timing)
        jsr     WaitV
        jsr     Anim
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


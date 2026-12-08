********************************************************************
* Fog of war: the zoomed-out map shows only what has been on the
* close-up screen, with a fuzzy edge: one more hex all round is half
* drawn.
*
* All we do as we walk is note what's been seen, a bit for each hex,
* 16 bytes a row. The map itself is brought up to date (OvSync) when
* it's wanted, looking only at rows that have changed.
********************************************************************
FOGPG   equ     $37             an 8K page, for:
FOG     equ     $C000           what's been seen,
FOGSIZ  equ     MAPW*MAPW/8
FOGLD   equ     FOG+FOGSIZ      room to load that (see save.asm),
FOGDR   equ     FOG+2*FOGSIZ    what's been drawn,
FOGHF   equ     FOG+3*FOGSIZ    and what's been half drawn
SEEC    equ     6               how far we see: columns,
SEER    equ     4               rows

* FogInit: hide everything. FogClr: just forget what's drawn
FogInit ldx     #FOG
        bsr     fi_go
os_none lda     #255            no rows have changed
        sta     fogr1
        clr     fogr2
        rts
FogClr  ldx     #FOGDR
fi_go   lda     #FOGPG
        sta     $FFA6
        ldd     #0
fi_lp   std     ,x++
        cmpx    #FOGHF+FOGSIZ
        blo     fi_lp
        lda     #1              every row needs looking at
        sta     fogr1
        lda     #MAPW-2
        sta     fogr2
        rts

* Reveal: note what can be seen from here
rv_no   rts
Reveal  tst     under           (not in dungeons)
        bne     rv_no
        lda     #FOGPG
        sta     $FFA6
        lda     pcol            first column
        suba    #SEEC
        bcc     rv_1
        clra
rv_1    cmpa    #MAPW-1-2*SEEC
        bls     rv_2
        lda     #MAPW-1-2*SEEC
rv_2    tfr     a,b
        anda    #7              its place in a byte: 3 bytes of mask
        ldu     #rvmask
        leau    a,u
        lsla
        leau    a,u
        lsrb                    which byte of the row
        lsrb
        lsrb
        stb     rvb
        lda     prow            last and first rows (the edges of the map
        adda    #SEER           are always sea)
        cmpa    #MAPW-2
        bls     rv_3
        lda     #MAPW-2
rv_3    sta     rvrow
        cmpa    fogr2
        bls     rv_4
        sta     fogr2
rv_4    lda     prow
        suba    #SEER
        bgt     rv_5
        lda     #1
rv_5    cmpa    fogr1
        bhs     rv_6
        sta     fogr1
rv_6    ldb     #16
        pshs    a
        mul
        addb    rvb
        adda    #FOG/256
        tfr     d,x
        puls    a
rv_row  ldb     ,u
        orb     ,x
        stb     ,x
        ldb     1,u
        orb     1,x
        stb     1,x
        ldb     2,u
        beq     rv_7            (may be off the end)
        orb     2,x
        stb     2,x
rv_7    leax    16,x
        inca
        cmpa    rvrow
        bls     rv_row
        rts

* OvSync: bring the zoomed-out map up to date. Leaves it mapped
OvSync  lda     fogr1           rows fogr1 to fogr2 have changed; those
        cmpa    fogr2           next to them may be fuzzy
        bhi     os_done
        deca
        bne     os_1
        inca
os_1    sta     rvrow
        lda     fogr2
        inca
        cmpa    #MAPW-2
        bls     os_2
        lda     #MAPW-2
os_2    sta     rvr2
        clr     rvb
os_row  bsr     FogRow
        jsr     Fuzzy
        lda     #1
        sta     ovhalf
        jsr     os_draw
        bsr     FogRow
        ldy     #rvnew+1        what's newly clear
        ldb     #16
os_new  lda     FOGDR-FOG,x
        coma
        anda    ,x
        sta     ,y+
        ora     FOGDR-FOG,x
        sta     FOGDR-FOG,x
        leax    1,x
        decb
        bne     os_new
        clr     ovhalf
        jsr     os_draw
        inc     rvrow
        lda     rvrow
        cmpa    rvr2
        bls     os_row
        jsr     os_none
os_done jmp     OvMap
os_draw jsr     OvMap
        ldy     #rvnew+1
        lda     #16
        jmp     RvDraw

* FogRow: X = the fog of row rvrow
FogRow  lda     #FOGPG
        sta     $FFA6
        lda     rvrow
        ldb     #16
        mul
        addd    #FOG
        tfr     d,x
        rts

* Fuzzy: rvnew+1 = hexes that are newly fuzzy in the row at X: next to
* some that have been seen, but not seen themselves
Fuzzy   clr     rvnew
        clr     rvnew+17
        ldy     #rvnew+1        this row, and those above and below
        ldb     #16
fz_up   lda     ,x
        ora     0-16,x
        ora     16,x
        sta     ,y+
        leax    1,x
        decb
        bne     fz_up
        leax    0-16,x
        ldu     #rvtmp          and a hex to the left and right
        ldy     #rvnew+1
        lda     #16
        sta     rvn
fz_lr   lda     0-1,y
        lsra
        ldb     ,y
        rorb
        orb     ,y
        stb     rvcol
        lda     1,y
        lsla
        ldb     ,y+
        rolb
        orb     rvcol
        stb     ,u+
        dec     rvn
        bne     fz_lr
        ldu     #rvtmp          less those seen, or already fuzzy
        ldy     #rvnew+1
        ldb     #16
fz_new  lda     ,x
        ora     FOGHF-FOG,x
        coma
        anda    ,u+
        sta     ,y+
        ora     FOGHF-FOG,x
        sta     FOGHF-FOG,x
        leax    1,x
        decb
        bne     fz_new
        rts

* RvDraw: A bytes of hexes at Y, from byte rvb of row rvrow
RvDraw  sta     rvn
        lda     rvb
        lsla
        lsla
        lsla
        sta     rvcol
rd_byte ldb     ,y+
        beq     rd_none
        lda     #8
        sta     rvbit
rd_bit  lslb
        bcc     rd_nx
        pshs    b,y
        ldb     #$FF
        lda     ovhalf          half drawn: left or right pixels
        beq     rd_all
        ldb     #$F0
        lda     rvcol
        eora    rvrow
        lsra
        bcc     rd_all
        ldb     #$0F
rd_all  stb     ovmask
        lda     rvcol
        ldb     rvrow
        jsr     OvHex
        puls    b,y
rd_nx   inc     rvcol
        dec     rvbit
        bne     rd_bit
        bra     rd_nb
rd_none lda     rvcol
        adda    #8
        sta     rvcol
rd_nb   dec     rvn
        bne     rd_byte
        rts

* FogAll: draw the whole zoomed-out map again
FogAll  jsr     OvInit
        jsr     FogClr
        jmp     OvSync

* Slip: mountains are hard going. 1 time in 4 you lose a point of
* health, though never your last
Slip    jsr     Rand
        anda    #3
        bne     sl_x
        lda     hp
        cmpa    #2
        blo     sl_x
        dec     hp
        lda     #FXTHUD
        jmp     Sfx
sl_x    rts

* 2 * SEEC + 1 bits, starting at each bit of a byte
rvmask  fcb     $FF,$F8,$00
        fcb     $7F,$FC,$00
        fcb     $3F,$FE,$00
        fcb     $1F,$FF,$00
        fcb     $0F,$FF,$80
        fcb     $07,$FF,$C0
        fcb     $03,$FF,$E0
        fcb     $01,$FF,$F0

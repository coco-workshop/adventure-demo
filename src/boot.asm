********************************************************************
* The boot track. Disk BASIC's DOS command loads track 34 at $2600, and
* runs it if it starts with OS. This loads HEXMAP.BIN and runs that. It
* moves itself out of the way first.
********************************************************************
BOOT    equ     $5A00           where it moves to
BUF     equ     $5F00           a sector of the file
FAT     equ     $5E00           the disk's map of what follows what
CHROUT  equ     $A002           BASIC: print A (an address to call)
PRINT   equ     $B99C           print the string after X
CLS     equ     $A928
READY   equ     $AC73           back to OK
DSKCON  equ     $C004
DCOPC   equ     $EA
DCDRV   equ     $EB
DCTRK   equ     $EC
DCBPT   equ     $EE
DCSTA   equ     $F0
DEFDRV  equ     $95A

        org     BOOT
        fcc     "OS"
* (some say the next two bytes are an address to go to, and some that
* they're code. $2604 is also BNE, which isn't taken)
        fcb     $26,$04
        bra     go
        fcb     0,0
go      ldx     #$2600
        ldu     #BOOT
mv      ldd     ,x++
        std     ,u++
        cmpx    #$2900
        blo     mv
        jmp     Main

Main    jsr     CLS
        ldx     #title-1
        jsr     PRINT
        lda     #2
        sta     DCOPC
        lda     DEFDRV
        anda    #3
        sta     DCDRV
        lda     #17
        ldb     #2
        ldx     #FAT
        jsr     Sector
        ldb     #3              find it in the directory
dr_sec  stb     sec
        lda     #17
        ldx     #BUF
        jsr     Sector
        ldx     #BUF
dr_ent  lda     ,x
        cmpa    #255
        beq     Fail
        ldu     #name
        clrb
dr_cmp  lda     b,x
        cmpa    ,u+
        bne     dr_nx
        incb
        cmpb    #11
        blo     dr_cmp
        lda     13,x
        sta     gran
        clr     sec             sectors read of this granule
        ldx     #BUF+256        (so that the first is read first)
        stx     ptr

part    bsr     Byte            each part: 0, length, address, and it
        tsta
        bne     last
        bsr     Word
        std     len
        bsr     Word
        tfr     d,u
pt_lp   bsr     Byte
        sta     ,u+
        ldx     len
        leax    0-1,x
        stx     len
        bne     pt_lp
        bra     part
last    bsr     Word            255, 0, and where to start
        bsr     Word
        tfr     d,x
        jmp     ,x

dr_nx   leax    32,x
        cmpx    #BUF+256
        blo     dr_ent
        ldb     sec
        incb
        cmpb    #11
        bls     dr_sec
Fail    ldx     #oops-1
        jsr     PRINT
        jmp     READY

* Word: D = the next two bytes. Byte: A = the next one
Word    bsr     Byte
        pshs    a
        bsr     Byte
        tfr     a,b
        puls    a
        rts
Byte    ldx     ptr
        cmpx    #BUF+256
        blo     by_1
        pshs    u
        lda     sec             9 sectors to a granule
        cmpa    #9
        blo     by_2
        clr     sec
        ldx     #FAT
        ldb     gran
        abx
        lda     ,x
        sta     gran
by_2    lda     gran            granule -> track, sector
        ldb     #1
        lsra
        bcc     by_3
        ldb     #10
by_3    cmpa    #17
        blo     by_4
        inca
by_4    addb    sec
        inc     sec
        ldx     #BUF
        bsr     Sector
        lda     sec             a dot now and then
        anda    #7
        bne     by_5
        lda     #$2E
        ldx     CHROUT
        jsr     ,x
by_5    puls    u
        ldx     #BUF
by_1    lda     ,x+
        stx     ptr
        rts

* Sector: read track A, sector B to X
Sector  std     DCTRK
        stx     DCBPT
        ldx     DSKCON
        jsr     ,x
        lda     DCSTA
        bne     Fail
        rts

name    fcc     "HEXMAP  BIN"
title   fcb     13,13
        fcc     "          THE SUNSTONE"
        fcb     13,13
        fcc     "      A HEX-MAP ADVENTURE"
        fcb     13
        fcc     "   FOR A COCO 3 WITH 512K"
        fcb     13,13,13
        fcc     " LOADING"
        fcb     0
oops    fcb     13
        fcc     "CAN'T READ HEXMAP.BIN"
        fcb     13,0
sec     fcb     0
gran    fcb     0
ptr     fdb     0
len     fdb     0
bootend rmb     1

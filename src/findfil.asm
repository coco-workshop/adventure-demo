* Sector: read or write track A, sector B, at X. Z set, A = 0 if all's
* well; otherwise A = 2
Sector  std     DCTRK
        stx     DCBPT
        lda     DEFDRV
        anda    #3
        sta     DCDRV
        ldx     DSKCON
        jsr     ,x
        lda     DCSTA
        beq     se_x
        lda     #2
se_x    rts

* FindFil: find the file named X. Z set and dgran = its first granule; or
* A = 1 not there, 2 disk error, 3 no disk drive
FindFil stx     dname
        ldd     $C000           Disk BASIC begins with DK
        cmpd    #$444B
        bne     fs_nod
        lda     #2
        sta     DCOPC
        lda     #3              directory: track 17, sectors 3-11
        sta     dsec
fs_sec  lda     #17
        ldb     dsec
        ldx     #sbuf
        bsr     Sector
        bne     se_x
        ldx     #sbuf
fs_ent  lda     ,x
        cmpa    #255            (none after this)
        beq     fs_not
        ldu     dname
        clrb
fs_cmp  lda     b,x
        cmpa    ,u+
        bne     fs_nx
        incb
        cmpb    #11
        blo     fs_cmp
        lda     13,x            found
        sta     dgran
        clra
        rts
fs_nx   leax    32,x
        cmpx    #sbuf+256
        blo     fs_ent
        inc     dsec
        lda     dsec
        cmpa    #11
        bls     fs_sec
fs_not  lda     #1
        rts
fs_nod  lda     #3
        rts

* Granule: track A and sector B of granule A
Granule ldb     #1
        lsra
        bcc     fs_1
        ldb     #10
fs_1    cmpa    #17
        blo     fs_2
        inca
fs_2    rts

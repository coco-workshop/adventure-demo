********************************************************************
* Saving and loading, with Disk BASIC's own disk routine (DSKCON), so
* that any drive it can use, we can. BASIC is still there, in pages
* $3C-$3F; its variables, below $0E00, are left alone by the game.
*
* The game is kept in a file, HEXMAP.SAV, that's already on the disk.
* It's always looked for in the directory, so nothing else on a disk
* can be written over.
********************************************************************
CHROUT  equ     $A002           BASIC: print A (an address to call)
DCOPC   equ     $EA             DSKCON: 2 = read, 3 = write
DCDRV   equ     $EB             drive
DCTRK   equ     $EC             track, sector
DCBPT   equ     $EE             buffer
DCSTA   equ     $F0             error if not 0
DSKCON  equ     $C004           its address is here
DEFDRV  equ     $095A           BASIC's default drive
DRGRAM  equ     $0986           what BASIC last put in...
DSKREG  equ     $FF40           ...the drive control register
STATS   equ     61              bytes of stats, from day on

* K: save. L: load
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
        jsr     DskOn
        ldx     #s_file
        jsr     FindFil
        bne     sg_end
        jsr     Gather
        jsr     PutSav
sg_end  sta     derr
        jsr     DskOff
        ldx     #s_saved
        lda     derr
        beq     Msg
DskErr  ldx     #s_nof          what went wrong
        deca
        beq     Msg
        ldx     #s_bad
        deca
        beq     Msg
        ldx     #s_nod
        deca
        beq     Msg
        ldx     #s_none
        bra     Msg
sg_no   jmp     BarOff

LodGame ldx     #s_askl
        jsr     Ask
        bne     sg_no
        ldx     #s_busy
        bsr     Msg
        jsr     DskOn
        ldx     #s_file
        jsr     FindFil
        bne     lg_end
        jsr     GetSav
lg_end  sta     derr
        jsr     DskOff
        lda     derr
        bne     DskErr
        jsr     Check           is it a saved game?
        lda     #4
        bcs     DskErr
        jsr     BarOff
        jsr     Scatter
        ldx     #s_load

* Msg: message X on the status bar, until we move
Msg     pshs    x
        jsr     BarOff
        puls    x
        stx     barmsg
        jmp     BarOn

* Ask: question X. Z set for yes
Ask     bsr     Msg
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

* --- the saved game: 9 sectors ------------------------------------
* First HXS7, MAPID, position, stats, monsters, ..., sum of the fog, sum
* of all that. Then 8 sectors of fog
Gather  jsr     FogSum
        std     fsum
        ldx     #sbuf
ga_clr  clr     ,x+
        cmpx    #sbuf+256
        blo     ga_clr
        ldu     #sbuf
        ldd     #$4858
        std     ,u++
        ldd     #$5337
        std     ,u++
        ldd     #MAPID
        std     ,u++
        ldd     pcol
        std     ,u++
        ldx     #day
ga_st   lda     ,x+
        sta     ,u+
        cmpx    #day+STATS
        blo     ga_st
        ldx     #mons           monsters, in pairs: column, row; column,
ga_mon  ldd     ,x              row; both kinds
        std     ,u++
        ldd     4,x
        std     ,u++
        ldb     6,x
        andb    #15
        lda     2,x
        lsla
        lsla
        lsla
        lsla
        pshs    b
        adda    ,s+
        sta     ,u+
        leax    8,x
        cmpx    #monend
        blo     ga_mon
        ldd     fsum
        std     sbuf+252
        jsr     Sum
        std     sbuf+254
        rts

* Sum: D = sum of the first 254 bytes. FogSum: of the fog (or, at X,
* of some just loaded)
Sum     ldx     #sbuf
        ldy     #sbuf+254
        bra     su_go
FogSum  ldx     #FOG
FogSumX lda     #FOGPG
        sta     $FFA6
        leay    FOGSIZ,x
su_go   sty     tmp
        ldd     #0
su_lp   addb    ,x+
        bcc     su_1
        inca
su_1    cmpx    tmp
        blo     su_lp
        pshs    d               (put BASIC back)
        lda     #$3E
        sta     $FFA6
        puls    d
        rts

* Check: carry set if it's not a game saved on this map
Check   ldd     sbuf
        cmpd    #$4858
        bne     ck_no
        ldd     sbuf+2
        cmpd    #$5337
        bne     ck_no
        ldd     sbuf+4
        cmpd    #MAPID
        bne     ck_no
        jsr     Sum
        cmpd    sbuf+254
        bne     ck_no
        ldx     #FOGLD          the fog's been put past the real one
        jsr     FogSumX
        cmpd    sbuf+252
        bne     ck_no
        andcc   #$FE
        rts
ck_no   orcc    #1
        rts

* Scatter: put everything back, and go there
Scatter jsr     WaitV           show the zoomed-out map meanwhile
        ldd     #OVV
        std     $FF9D
        clr     $FF9F
        lda     sbuf+8+under-day in a dungeon?
        cmpa    under
        beq     sc_1
        jsr     Swap
sc_1    jsr     MFlags          take the monsters off the map
        ldu     #sbuf+6
        ldd     ,u++
        std     pcol
        ldx     #day
sc_st   lda     ,u+
        sta     ,x+
        cmpx    #day+STATS
        blo     sc_st
        ldx     #mons
sc_mon  ldd     ,u++
        std     ,x
        ldd     ,u++
        std     4,x
        lda     ,u
        lsra
        lsra
        lsra
        lsra
        clrb
        std     2,x
        lda     ,u+
        anda    #15
        std     6,x
        leax    8,x
        cmpx    #monend
        blo     sc_mon
        lda     #FOGPG          and the fog
        sta     $FFA6
        ldx     #FOGLD
        ldu     #FOG
sc_fog  ldd     ,x++
        std     ,u++
        cmpu    #FOG+FOGSIZ
        blo     sc_fog
        jsr     FogAll
        bsr     MFlags          and put the others on
        jsr     Recalc
        clr     terr
        ldx     #FSYNC
        jsr     CallF
        ldx     #0
        stx     fight
        lda     #$FF            nothing that's drawn is right
        sta     oc0
        clr     oc1
        jmp     Recam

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

* --- disk ---------------------------------------------------------
* DskOn: make the machine as DSKCON expects it. DskOff: and back
DskOn   orcc    #$50
        clr     $FF93           no timer: the music waits, since its
        lda     $FF93           interrupt needs our direct page
        ldx     #$FFA4          BASIC at $8000 up
        lda     #$3C
do_lp   sta     ,x+
        inca
        cmpx    #$FFA8
        blo     do_lp
        sta     $FFD8           0.89 MHz, for real drives
        clra
        tfr     a,dp
        rts
DskOff  orcc    #$50
        clr     DSKREG          motor off
        clr     DRGRAM
        lda     #$0E
        tfr     a,dp
        sta     $FFD9
        lda     sndrun          music (or an effect) back on
        beq     df_1
        lda     #$20
        sta     $FF93
df_1    andcc   #$BF
        rts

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

* PutSav, GetSav: write or read the saved game, all 9 sectors. The fog
* goes by way of sbuf, as DSKCON can't have its page in
PutSav  lda     #3
        sta     DCOPC
        ldd     dtrk
        ldx     #sbuf
        jsr     Sector
        lbne    se_x
        clr     svn
ps_lp   ldx     #FOG
        ldu     #sbuf
        jsr     sv_copy
        bsr     sv_sec
        lbne    se_x
        inc     svn
        lda     svn
        cmpa    #FOGSIZ/256
        blo     ps_lp
        clra
        rts

GetSav  lda     #2
        sta     DCOPC
        clr     svn             the fog first, so that sbuf is left
gs_lp   bsr     sv_sec          with the rest
        lbne    se_x
        ldx     #sbuf
        ldu     #FOGLD
        jsr     sv_copy
        inc     svn
        lda     svn
        cmpa    #FOGSIZ/256
        blo     gs_lp
        ldd     dtrk
        ldx     #sbuf
        jmp     Sector

* fog sector svn, to or from sbuf
sv_sec  ldd     dtrk
        incb
        addb    svn
        ldx     #sbuf
        jmp     Sector
* copy 256 bytes from X to U, with sector svn of whichever is fog
sv_copy lda     #FOGPG
        sta     $FFA6
        cmpx    #sbuf
        beq     sc_to
        lda     svn
        clrb
        leax    d,x
        bra     sc_go
sc_to   lda     svn
        clrb
        leau    d,u
sc_go   clrb
sc_cp   lda     ,x+
        sta     ,u+
        decb
        bne     sc_cp
        lda     #$3E
        sta     $FFA6
        rts

* FindFil: find the file named X. Z set and dtrk = its track and sector; or A =
* 1 not there, 2 disk error, 3 no disk drive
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
        jsr     Sector
        lbne    se_x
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
        bsr     Granule
        std     dtrk
        clra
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

* --- LoadDat: load HEXMAP.DAT into the banks from BNKB up. Its first
*     sector says how many more there are for each. A = 0 if all's well.
*     This is called by BASIC, before the game has touched anything.
LoadDat ldx     #s_dat
        bsr     FindFil
        lbne    ld_x
        lda     #17             the disk's map of what follows what
        ldb     #2
        ldx     #sbuf
        jsr     Sector
        lbne    ld_x
        ldx     #sbuf
        ldu     #fatb
        ldb     #68
ld_fat  lda     ,x+
        sta     ,u+
        decb
        bne     ld_fat
        clr     dsn
        bsr     NextSec
        lbne    ld_x
        ldd     sbuf
        std     dcnt
        ldd     sbuf+2
        std     dcnt+2
        ldd     sbuf+4
        std     dcnt+4
        ldd     sbuf+6
        std     dcnt+6
        clr     dbk
ld_bank ldx     #dcnt
        ldb     dbk
        abx
        lda     ,x
        beq     ld_nb
        sta     dleft
        clr     dpg
ld_sec  lda     dpg             a dot now and then
        anda    #7
        bne     ld_go
        lda     #$2E
        ldx     CHROUT
        jsr     ,x
ld_go   bsr     NextSec
        lbne    ld_x
        orcc    #$50            BASIC mustn't notice
        lda     #BNKB
        adda    dbk
        sta     $FFA4
        lda     dpg
        adda    #$80
        clrb
        tfr     d,u
        ldx     #sbuf
ld_cp   lda     ,x+
        sta     ,u+
        decb
        bne     ld_cp
        lda     #$3C
        sta     $FFA4
        andcc   #$AF
        inc     dpg
        dec     dleft
        bne     ld_sec
ld_nb   inc     dbk
        lda     dbk
        cmpa    #8
        blo     ld_bank
        clra
ld_x    rts

* NextSec: read the next sector of it into sbuf
NextSec lda     dsn             9 sectors to a granule
        cmpa    #9
        blo     ns_1
        clr     dsn
        ldx     #fatb
        ldb     dgran
        abx
        lda     ,x
        sta     dgran
ns_1    lda     dgran
        jsr     Granule
        addb    dsn
        inc     dsn
        ldx     #sbuf
        jmp     Sector

s_dat   fcc     "HEXMAP  DAT"
s_nodat fcc     "CAN'T LOAD HEXMAP.DAT"
        fcb     13,0
s_file  fcc     "HEXMAP  SAV"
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

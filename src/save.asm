********************************************************************
* Saving and loading, with Disk BASIC's own disk routine (DSKCON), so
* that any drive it can use, we can. BASIC is still there, in pages
* $3C-$3F; its variables, below $0E00, are left alone by the game.
*
* The game is kept in a file, HEXMAP.SAV, that's already on the disk.
* It's always looked for in the directory, so nothing else on a disk
* can be written over.
********************************************************************
DCOPC   equ     $EA             DSKCON: 2 = read, 3 = write
DCDRV   equ     $EB             drive
DCTRK   equ     $EC             track, sector
DCBPT   equ     $EE             buffer
DCSTA   equ     $F0             error if not 0
DSKCON  equ     $C004           its address is here
DEFDRV  equ     $095A           BASIC's default drive
DRGRAM  equ     $0986           what BASIC last put in...
DSKREG  equ     $FF40           ...the drive control register
STATS   equ     10              bytes of stats, from day on

* K: save. L: load
FileKey lda     #$F7
        jsr     KeyCol
        anda    #2
        bne     SavGame
        lda     #$EF
        jsr     KeyCol
        anda    #2
        bne     LodGame
        rts

SavGame ldx     #s_asks
        jsr     Ask
        bne     sg_no
        ldx     #s_busy
        jsr     Msg
        jsr     DskOn
        jsr     FindSav
        bne     sg_end
        jsr     Gather
        lda     #3
        jsr     TwoSec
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
        jsr     FindSav
        bne     lg_end
        lda     #2
        jsr     TwoSec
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

* --- the saved game: 512 bytes ------------------------------------
* HXS1, MAPID, position, stats, monsters, ..., sum of it all
Gather  ldx     #sbuf
ga_clr  clr     ,x+
        cmpx    #sbuf+512
        blo     ga_clr
        ldu     #sbuf
        ldd     #$4858
        std     ,u++
        ldd     #$5331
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
        ldx     #mons
ga_mon  ldd     ,x++
        std     ,u++
        cmpx    #monend
        blo     ga_mon
        bsr     Sum
        std     sbuf+510
        rts

* Sum: D = sum of the first 510 bytes
Sum     ldx     #sbuf
        ldd     #0
su_lp   addb    ,x+
        bcc     su_1
        inca
su_1    cmpx    #sbuf+510
        blo     su_lp
        rts

* Check: carry set if it's not a game saved on this map
Check   ldd     sbuf
        cmpd    #$4858
        bne     ck_no
        ldd     sbuf+2
        cmpd    #$5331
        bne     ck_no
        ldd     sbuf+4
        cmpd    #MAPID
        bne     ck_no
        bsr     Sum
        cmpd    sbuf+510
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
        bsr     MFlags          take the monsters off the map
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
        std     ,x++
        cmpx    #monend
        blo     sc_mon
        bsr     MFlags          and put the others on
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

* TwoSec: read (A = 2) or write (3) the saved game
TwoSec  sta     DCOPC
        ldd     dtrk
        ldx     #sbuf
        bsr     Sector
        bne     se_x
        ldd     dtrk
        incb
        ldx     #sbuf+256
        bra     Sector

* FindSav: find the file. Z set and dtrk = its track and sector; or A =
* 1 not there, 2 disk error, 3 no disk drive
FindSav ldd     $C000           Disk BASIC begins with DK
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
        ldu     #s_file
        clrb
fs_cmp  lda     b,x
        cmpa    ,u+
        bne     fs_nx
        incb
        cmpb    #11
        blo     fs_cmp
        lda     13,x            found: granule -> track, sector
        ldb     #1
        lsra
        bcc     fs_1
        ldb     #10
fs_1    cmpa    #17
        blo     fs_2
        inca
fs_2    std     dtrk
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

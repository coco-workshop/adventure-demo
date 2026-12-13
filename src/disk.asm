* --- saving, loading and sailing ----------------------------------
* BASIC is still there, in pages $3C-$3F, for its disk routine; its
* variables, below $0E00, are left alone by the game. Files are always
* looked for in the directory, so nothing else on a disk can be written
* over.
*
* DUSK.SAV, the saved game, is already on the disk. Its first sector is
* HXSA, MAPID, position, stats, ..., sum of all that. Then there are 8
* sectors of fog for each land, and one of monsters. (Versions 0.14 and
* 0.15 had HXS9, two lands, shorter lists of what's been done, and the
* monsters after them: see Update)
OLDID   equ     5270            their MAPID
MONSEC  equ     8*NLAND+1
*
* DUSK.LND has the lands. Its first sector gives the first sector and
* length of each. A land is its map, packed, and then changes to make to
* memory, in parts: 1, and then, packed, pages, addresses (as if they're at
* $8000), lengths and bytes, to a page of 255. Then 0. (tools/build.py makes the changes, by building the game for each
* land, and finding the differences.)
FOGS    equ     $27             page for the fog of all the lands
SCRAT   equ     $0E             a page to unpack them into
STAGE   equ     $08             pages to read a land into: screen memory
*                               that's nowhere near a town's picture

GSave   bsr     FogOut
        jsr     DskOn
        jsr     OpenSav
        lbne    gv_x
        lda     #2              long enough? (it may be an old one)
        sta     DCOPC
        ldd     #MONSEC
        jsr     RwSec
        lbne    gv_x
        jsr     Gather
        lda     #3
        sta     DCOPC
        ldd     #0
        jsr     RwSec
        lbne    gv_x
        ldd     #1
        std     lsec
gv_lp   jsr     FogSec
        ldx     fsec
        ldu     #sbuf
        bsr     Cp256
        lda     #$3C
        sta     $FFA4
        ldd     lsec
        jsr     RwSec
        lbne    gv_x
        ldd     lsec
        addd    #1
        std     lsec
        cmpd    #8*NLAND
        bls     gv_lp
        jsr     GathMon
        ldd     #MONSEC
        jsr     RwSec
        bne     gv_x
        clra
gv_x    sta     derr
        jsr     DskOff
        lda     derr
        rts

Cp256   clrb
c2_lp   lda     ,x+
        sta     ,u+
        decb
        bne     c2_lp
        rts

* FogOut: put this land's fog with the others. FogIn: get it
FogOut  lda     land            (not the last one's)
        cmpa    #NLAND
        bhs     fg_x
        bsr     FogSet
fo_lp   ldd     ,x++
        std     ,u++
        cmpx    #FOG+FOGSIZ
        blo     fo_lp
        rts
FogIn   bsr     FogSet
        lda     land
        cmpa    #NLAND
        bhs     fi_none
fi_lp   ldd     ,u++
        std     ,x++
        cmpx    #FOG+FOGSIZ
        blo     fi_lp
fg_x    rts
fi_none clr     ,x+
        cmpx    #FOG+FOGSIZ
        blo     fi_none
        rts
FogSet  lda     #FOGPG
        sta     $FFA6
        lda     #FOGS
        sta     $FFA4
        lda     land
        ldb     #FOGSIZ/256
        mul
        tfr     b,a
        adda    #$80
        clrb
        tfr     d,u
        ldx     #FOG
        rts

* FogSec: map in fog sector lsec, at fsec
FogSec  lda     #FOGS
        sta     $FFA4
        lda     lsec+1
        adda    #$7F
        clrb
        std     fsec
        rts

* GLoad: read the saved game. GLoad2: use it
GLoad   jsr     DskOn
        jsr     OpenSav
        lbne    gv_x
        lda     #2
        sta     DCOPC
        ldd     #0
        jsr     RwSec
        lbne    gv_x
        jsr     Check           is it a saved game?
        lda     #4
        bcc     gd_sav
        jmp     gv_x
gd_sav
        ldx     #sbuf
        ldu     #hbuf
        jsr     Cp256
        jsr     Update
        ldd     #1
        std     lsec
gd_lp   lda     lsec+1
        tst     oldsv           (an old one has fog for two lands)
        beq     gd_rd
        cmpa    #16
        bls     gd_rd
        jsr     Blank
        bra     gd_got
gd_rd   ldd     lsec
        jsr     RwSec
        lbne    gv_x
gd_got
        jsr     FogSec
        ldx     #sbuf
        ldu     fsec
        jsr     Cp256
        lda     #$3C
        sta     $FFA4
        ldd     lsec
        addd    #1
        std     lsec
        cmpd    #8*NLAND
        bls     gd_lp
        tst     oldsv
        bne     gd_nm
        ldd     #MONSEC
        jsr     RwSec
        lbne    gv_x
        ldx     #sbuf
        ldu     #mbuf
        jsr     Cp256
gd_nm
        lda     hbuf+8+under-day
        sta     ldund
        lda     hbuf+8+land-day in another land?
        cmpa    land
        beq     gd_ok
        ldx     #$FFB0          (in the dark)
gd_blk  clr     ,x+
        cmpx    #$FFC0
        blo     gd_blk
        jsr     RdLand
        lbra    gv_x
gd_ok   clra
        lbra    gv_x

GLoad2  lda     oldsv           A = 1 if it's another land, and 2 more if
        lsla                    there are no monsters
        sta     newl
        lda     hbuf+8+land-day
        cmpa    land
        beq     g2_1
        sta     land
        inc     newl
        jsr     Change
g2_1    ldu     #hbuf+6
        ldd     ,u++
        std     pcol
        ldx     #day
g2_st   lda     ,u+
        sta     ,x+
        cmpx    #day+STATS
        blo     g2_st
        tst     oldsv
        bne     g2_x
        lda     #OVLPG
        sta     $FFA4
        ldu     #mbuf
        ldx     #mons+$2000
g2_mon  ldd     ,u++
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
        cmpx    #monend+$2000
        blo     g2_mon
g2_x    jsr     FogIn
        lda     newl
        rts

* GSail: to land ldund. A = 0 if we can
GSail   jsr     FogOut
        jsr     DskOn
        lda     ldund
        jsr     RdLand
        sta     derr
        jsr     DskOff
        lda     derr
        bne     gs_x
        lda     ldund
        sta     land
        bsr     Change
        jsr     FogIn
        clra
gs_x    rts

* Change: make this the land that's been read in
Change  lda     #STAGE
        sta     stg
        sta     $FFA6
        inca
        sta     $FFA7
        lda     #MAPPG
        sta     $FFA4
        inca
        sta     $FFA5
        ldu     #$C002
        ldx     #WIN
        ldd     #MAPW
        jsr     Unpack
        ldu     #$C002
        ldd     $C000
        leau    d,u
cg_lp   cmpu    #$E000          (a window on it, 8K at a time)
        blo     cg_1
        leau    0-$2000,u
        inc     stg
        lda     stg
        sta     $FFA6
        inca
        sta     $FFA7
cg_1    lda     ,u+
        beq     cg_x
        lda     #SCRAT
        sta     $FFA5
        ldx     #$A000
        bsr     UnLz
        pshs    u
        ldu     #$A000
cg_rec  lda     ,u+
        cmpa    #255
        beq     cg_end
        sta     $FFA4
        ldx     ,u++
        ldd     ,u++
        leay    d,x
        sty     cgend
cg_cp   lda     ,u+
        sta     ,x+
        cmpx    cgend
        blo     cg_cp
        bra     cg_rec
cg_end  puls    u
        bra     cg_lp
cg_x    ldx     #FDECK          and roads, and so on
        jmp     CallF

* UnLz: unpack U to X (see tools/lz.py)
UnLz    lda     ,u+
        beq     ul_x
        bmi     ul_cpy
ul_lit  ldb     ,u+
        stb     ,x+
        deca
        bne     ul_lit
        bra     UnLz
ul_cpy  suba    #125
        sta     lleft
        tfr     x,d
        subd    ,u++
        tfr     d,y
ul_lp   lda     ,y+
        sta     ,x+
        dec     lleft
        bne     ul_lp
        bra     UnLz
ul_x    rts

* RdLand: read land A into pages STAGE up. A = 0 if all's well
RdLand  sta     dland
        ldx     #s_lnd
        jsr     Open
        bne     rl_x
        lda     #2
        sta     DCOPC
        ldd     #0
        jsr     RwSec
        bne     rl_x
        lda     #1              (from another version of the game?)
        ldx     sbuf+254
        cmpx    #VERID
        bne     rl_x
        ldb     dland
        lslb
        lslb
        ldx     #sbuf
        abx
        ldd     ,x
        std     lsec
        lda     3,x
        sta     lleft
        clr     lnum
rl_lp   ldd     lsec
        jsr     RwSec
        bne     rl_x
        lda     lnum            32 sectors to a page
        lsra
        lsra
        lsra
        lsra
        lsra
        adda    #STAGE
        sta     $FFA4
        lda     lnum
        anda    #31
        adda    #$80
        clrb
        tfr     d,u
        ldx     #sbuf
        jsr     Cp256
        lda     #$3C
        sta     $FFA4
        inc     lnum
        ldd     lsec
        addd    #1
        std     lsec
        dec     lleft
        bne     rl_lp
        clra
rl_x    rts

* Gather: what's saved, into sbuf
Gather  jsr     Blank
        ldu     #sbuf
        ldd     #$4858
        std     ,u++
        ldd     #$5341
        std     ,u++
        ldd     #MAPID
        std     ,u++
        ldd     pcol
        std     ,u++
        ldd     #VERID          (which version saved it: from 0.21.0)
        std     sbuf+252
        ldx     #day
ga_st   lda     ,x+
        sta     ,u+
        cmpx    #day+STATS
        blo     ga_st
        jsr     Sum
        std     sbuf+254
        rts

* Blank: clear sbuf
Blank   ldx     #sbuf
ga_clr  clr     ,x+
        cmpx    #sbuf+256
        blo     ga_clr
        rts

* GathMon: the monsters, into sbuf
GathMon jsr     Blank
        ldu     #sbuf
        lda     #OVLPG
        sta     $FFA4
        ldx     #mons+$2000     monsters, in pairs: column, row; column,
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
        cmpx    #monend+$2000
        blo     ga_mon
        lda     #$3C
        sta     $FFA4
        rts

* Sum: D = sum of the first 254 bytes
Sum     ldx     #sbuf
        ldd     #0
su_lp   addb    ,x+
        bcc     su_1
        inca
su_1    cmpx    #sbuf+254
        blo     su_lp
        rts

* Check: carry set if it's not a game saved on this map
Check   ldd     sbuf
        cmpd    #$4858
        bne     ck_no
        clr     oldsv
        ldd     sbuf+2
        ldx     sbuf+4
        cmpd    #$5341
        bne     ck_old
        cmpx    #MAPID
        bne     ck_no
        bra     ck_sum
ck_old  inc     oldsv
        cmpd    #$5339
        bne     ck_no
        cmpx    #OLDID
        bne     ck_no
ck_sum
        jsr     Sum
        cmpd    sbuf+254
        bne     ck_no
        andcc   #$FE
        rts
ck_no   orcc    #1
        rts

* Update: if it's an old one, put what's in hbuf where it is now
Update  tst     oldsv
        beq     up_x
        jsr     Blank
        ldy     #uptab
up_seg  ldx     ,y++
        beq     up_cp
        ldu     ,y++
        ldb     ,y+
up_lp   lda     ,x+
        sta     ,u+
        decb
        bne     up_lp
        bra     up_seg
up_cp   ldx     #sbuf
        ldu     #hbuf
        jmp     Cp256
up_x    rts
* from, to, how much: all up to the side quests; chests; traps; secret doors;
* the rest
uptab   fdb     hbuf,sbuf
        fcb     40
        fdb     hbuf+40,sbuf+8+opened-day
        fcb     5
        fdb     hbuf+45,sbuf+8+tgone-day
        fcb     4
        fdb     hbuf+49,sbuf+8+doors-day
        fcb     1
        fdb     hbuf+50,sbuf+8+land-day
        fcb     33
        fdb     0

* DskOn: make the machine as DSKCON expects it. DskOff: and back
DskOn   orcc    #$50
        clr     $FF93           no timer, and no IRQ of ours: the music
        lda     $FF93           waits, since its interrupts need our
        clr     $FF92           direct page
        lda     $FF92
        pshs    x
        ldx     #$FFA4          BASIC at $8000 up
        lda     #$3C
do_lp   sta     ,x+
        inca
        cmpx    #$FFA8
        blo     do_lp
        puls    x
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
        lda     #8              our IRQ back
        sta     $FF92
        lda     sndrun          music (or an effect) back on
        beq     df_1
        lda     #$20
        sta     $FF93
df_1    andcc   #$AF
        rts

* OpenSav: find the saved game
OpenSav ldx     #s_sav
        bsr     Open
        beq     op_x
        ldx     #s_osav
* Open: find the file named X. Z set, A = 0 if it's there
Open    bsr     FindFil
        bne     op_x
        lda     #17             the disk's map of what follows what
        ldb     #2
        ldx     #sbuf
        jsr     Sector
        bne     op_x
        ldx     #sbuf
        ldu     #fatb
        ldb     #68
op_fat  lda     ,x+
        sta     ,u+
        decb
        bne     op_fat
        clra
op_x    rts

* RwSec: read or write sector D of it, in sbuf
RwSec   std     rsec
        lda     dgran
        sta     rgran
rw_lp   ldd     rsec            9 to a granule
        subd    #9
        blo     rw_1
        std     rsec
        ldx     #fatb
        ldb     rgran
        abx
        lda     ,x
        sta     rgran
        cmpa    #68             (past the end)
        bhs     rw_no
        bra     rw_lp
rw_1    lda     rgran
        jsr     Granule
        addb    rsec+1
        ldx     #sbuf
        jsr     Sector
        orcc    #$50            (DSKCON lets them happen)
        rts
rw_no   lda     #2
        rts
        include findfil.asm
s_sav   fcc     "DUSK    SAV"
s_osav  fcc     "HEXMAP  SAV"     (what it was called, up to 0.19)
s_lnd   fcc     "DUSK    LND"

********************************************************************
* Starting up. This is only needed once, so it's loaded with the packed
* map, where the wave tables will go. (So it can't be what builds them)
********************************************************************
* LOADM starts this by itself: the last thing it loads is a jump to here
* at PRHOOK, which BASIC calls when it's about to print OK. (EXEC comes
* straight here)
PRHOOK  equ     $0167
start   lda     #$39            RTS: print as usual from now on
        sta     PRHOOK
        clr     $71             and RESET's to start BASIC afresh
        jsr     LoadDat         the rest of the program, from disk,
        tsta                    while BASIC's still here to help
        beq     st_go
        ldx     #s_nodat-1      (or say what's wrong, and go back to it)
        jsr     $B99C
        jmp     $AC73
st_go   orcc    #$50            no interrupts: we own the machine
        lds     #$0E00
        sta     $FFDF           all RAM
        lda     #$0E            direct page: the music player's
        tfr     a,dp
        sta     $FFD9           1.79 MHz

        clr     $FF01           PIA 0: rows in, columns out
        clr     $FF03
        clr     $FF00
        lda     #$FF
        sta     $FF02
        lda     #$34
        sta     $FF01
        sta     $FF03

        lda     #$30            PIA 1: 6-bit DAC out, for the joystick
        sta     $FF21
        lda     #$FC
        sta     $FF20
        lda     #$34
        sta     $FF21
        sta     $FF23           (sound off)
        clr     joyon
        clr     bumped
        clr     baron
        clr     barcnt
        ldx     #0
        stx     barmsg
        ldd     #1              the player's beginnings
        std     day
        lda     #8
        sta     hour
        ldd     #50
        std     gold
        clr     potions
        ldx     #gear
st_gear clr     ,x+             just a knife
        cmpx    #gear+NGEAR+8   (and secr)
        blo     st_gear
        lda     #I_KNIFE
        sta     gear+4
        clr     quest
        ldx     #sq             (and opened, under)
st_sq   clr     ,x+
        cmpx    #under
        bls     st_sq
        clr     terr
        ldd     #0
        std     tknow
        std     tknow+2
        std     tknow+4
        clr     sail
        clr     hunger
        clr     barfood
        lda     #3
        sta     rations
        ldd     #0
        std     hunted
        clr     qmark
        clr     inboat
        clr     dang
        clr     light
        std     lastp
        lda     #1
        sta     level
        ldd     #0
        std     xp
        ldd     #MAPPG*256+OVLPG
        std     ovlcur
        clr     jwake
        lda     #$FF            start with coarse scrolling ($00 for
        sta     coarse          smooth)

        ldx     #$FFB0          all black until the map is drawn
st_blk  clr     ,x+
        cmpx    #$FFC0
        blo     st_blk
        lda     #$4C            CoCo 3 mode, MMU on
        sta     $FF90
        clr     $FF91           MMU task 0
        clr     $FF92
        clr     $FF93
        lda     #$39            our own RAM at $2000-$7FFF
        sta     $FFA1
        inca
        sta     $FFA2
        inca
        sta     $FFA3
        lda     #$80            graphics, 1 line per row
        sta     $FF98
        lda     #$3E            200 lines, 160 bytes, 16 colours
        sta     $FF99
        clr     $FF9A           border
        clr     $FF9B           video in the first 512K
        clr     $FF9C           (vertical scroll is by start address)

        lda     #STARTC         put the player on the map
        sta     pcol
        ldb     #STARTR
        stb     prow
        jsr     HexPos
        std     py
        stx     px
        lda     #$FF            nothing drawn yet: an empty window
        sta     oc0
        clr     oc1
        clr     spron
        lda     #1
        sta     idle
        ldd     $0112           BASIC's timer, to start the random
        orb     #1              numbers off
        std     seed
        jsr     LoadUnd         the dungeons
        jsr     LoadMap
        ldx     #FDECK          and roads, and so on
        jsr     CallF
        lda     #$27            (FOGS: see disk.asm) no land's been seen
        sta     $FFA4
        ldx     #WIN
        ldd     #0
st_fog  std     ,x++
        cmpx    #WIN+8192
        blo     st_fog
        jsr     OvInit
        jsr     FogInit
        jsr     Reveal
        jsr     MonInit
        jsr     Swap            and what's in the dungeons
        jsr     MonIniU
        jsr     Swap
        ldx     #FSYNC
        jsr     CallF
        jsr     CalcCam
        jsr     DrawNew
        jsr     Show
        jsr     Pal
        clr     antick
        clr     anoff
        clr     anoff2
        jmp     Begin

* --- LoadDat: load DUSK.DAT into the banks from BNKB up. Its first
*     sector says how many more there are for each. A = 0 if all's well.
*     This is called by BASIC, before the game has touched anything.
TMPPG   equ     $01             (a page of the screen, for now)
LoadDat ldx     #s_dat
        jsr     FindFil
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
        jsr     NextSec
        lbne    ld_x
        ldx     #sbuf           (how long each is)
        ldu     #dcnt
ld_cnt  lda     ,x+
        sta     ,u+
        cmpu    #dcnt+NDAT
        blo     ld_cnt
        clr     dbk
ld_bank ldx     #dcnt
        ldb     dbk
        abx
        lda     ,x
        lbeq    ld_nb
        sta     dleft
        clr     dpg
ld_sec  lda     dpg             a dot now and then
        anda    #7
        bne     ld_go
        lda     #$2E
        ldx     CHROUT
        jsr     ,x
ld_go   jsr     NextSec
        lbne    ld_x
        orcc    #$50            BASIC mustn't notice
        lda     #TMPPG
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
        orcc    #$50            that's a bank: unpack it
        lda     #TMPPG          (as UnLz in disk.asm)
        sta     $FFA4
        lda     #BNKB
        adda    dbk
        sta     $FFA5
        ldu     #$8000
        ldx     #$A000
uz_lp   lda     ,u+
        beq     uz_x
        bmi     uz_cpy
uz_lit  ldb     ,u+
        stb     ,x+
        deca
        bne     uz_lit
        bra     uz_lp
uz_cpy  suba    #125
        sta     dleft
        tfr     x,d
        subd    ,u++
        tfr     d,y
uz_c    lda     ,y+
        sta     ,x+
        dec     dleft
        bne     uz_c
        bra     uz_lp
uz_x    ldd     #$3C3D
        sta     $FFA4
        stb     $FFA5
        andcc   #$AF
ld_nb   inc     dbk
        lda     dbk
        cmpa    #NDAT
        lblo    ld_bank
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

s_dat   fcc     "DUSK    DAT"
s_nodat fcc     "CAN'T LOAD DUSK.DAT"
        fcb     13,0
        include findfil.asm
dsec    fcb     0
dname   fdb     0
dgran   fcb     0
dsn     fcb     0
NDAT    equ     15              banks B to G, the dungeons, and page $36's road tiles
dcnt    rmb     NDAT
dbk     fcb     0
dpg     fcb     0
dleft   fcb     0
fatb    equ     tunebuf         68 bytes, which nothing needs yet
sbuf    equ     $5F00           256

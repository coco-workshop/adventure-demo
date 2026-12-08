********************************************************************
* HEXMAP.ASM - a hex-map adventure game for the CoCo 3 (512K)
* SPDX-License-Identifier: GPL-3.0-or-later
*
* 320x200, 16 colours, GIME hardware scrolling in both directions.
*
* Hexes are flat-topped, 32x24 pixels. Columns are 24 pixels (12
* bytes) apart; odd columns sit 12 rows lower. The map is 128x128,
* one byte a hex, in pages $30-$31.
*
* Files: status.asm (status bar), mon.asm (monsters), fog.asm, save.asm,
*        sound.asm and sndinit.asm; and, separately, bankb.asm. The rest are generated.
*
* Screen memory: the GIME's 256-byte-wide virtual screen, in pages
* $00-$27: 1280 rows. A map byte column X is at X AND 255, so columns
* wrap round, and are redrawn as they come into view. Only newly
* exposed hexes are drawn.
*
* Rows wrap round too: map pixel row Y is at buffer row
* RINGO + (Y + RINGS) MOD RING. The GIME can't wrap rows, so hexes near the
* seam, the first screenful after each wrap, are drawn twice: there
* and RING rows further on. The view can then run straight over it.
*
* A margin of hexes is kept drawn just off the screen, enough for a
* move in any direction to start scrolling at once. The new margin is
* drawn during the move, a few hexes every video frame.
*
* Keys:  Q W E     NW N NE      or the arrows (hold two for the
*        A S D     SW S SE      diagonals; LEFT/RIGHT alone zigzag)
*
*        or the right joystick, 8 ways; its button zooms
*        SPACE     go into a town (then 1-4)
*        I         inventory
*        C F H     camp, eat, hunt
*        J         journal
*        X         search
*        F1, ENTER a menu: save, load and so on
*        ?         help
*        K, L      save and load
*        Z or M    zoom out to the whole map, and back in (you can
*                  walk while zoomed out)
*
* The zoomed-out map is a second screen in pages $32-$35, filled in
* as we explore: each hex is 2 pixels wide and 1 1/2 tall.
*
*        N         music on / off
*        T         compare scrolling: smooth (up and down every video
*                  frame) or coarse (every second; the default)
*
* Build: python3 tools/build.py
* Run:   LOADM"HEXMAP":EXEC        Exit: RESET
********************************************************************
STRIDE  equ     160
LINES   equ     200             screen height
MAPW    equ     128             map size in hexes, both ways
MAPPG   equ     $30             8K pages the map is in
OVLPG   equ     $3B             the page at $6000 the rest of the time,
BNKB    equ     $28             or this: bank B, loaded from HEXMAP.DAT
*                               with those after it, which hold pictures
BTOWN   equ     $6000           ways into bank B: see bankb.asm
BBATTLE equ     $6003
BINTRO  equ     $6006
BCAVE   equ     $6009
BCAMP   equ     $600C
BNKE    equ     BNKB+3          and into bank E: see banke.asm
EINV    equ     $6000
ESELL   equ     $6003
EHERO   equ     $6006
EHELP   equ     $6009
BNKF    equ     BNKB+4          and into bank F: see bankf.asm
FCHEST  equ     $6000
FTALK   equ     $6003
FSAY    equ     $6006
FKILL   equ     $6009
FJOUR   equ     $600C
FSYNC   equ     $600F
FMENU   equ     $6012
FSTEP   equ     $6015
FLOOK   equ     $6018
FTUNE   equ     $601B
OTHERS  equ     $7D00           monsters on the map we're not on
UNDPG   equ     BNKB+5          2 pages: the dungeons' map
RING    equ     43*24           rows before the screen buffer wraps
RINGO   equ     24              spare rows at the start of it
RINGS   equ     24              shift: the seams are at hex rows 42 and
*                               85, well away from the first town
WIN     equ     $8000           16K window on screen memory
FRAMES  equ     12              video frames a move takes (even)
HEXES   equ     3               hexes drawn in each of them, or in one
HEXES2  equ     5               when nothing scrolls (a move exposes 28
*                               at most, or 55 counting those drawn
*                               twice at a seam)
SPRH    equ     20              player sprite: 8 bytes x 20 rows
SPRX    equ     4               its place in a hex: bytes across,
SPRY    equ     2               rows down
CXMIN   equ     4               camera limits: X in bytes...
CXMAX   equ     MAPW*12-160
CYMIN   equ     12              ...Y in rows
CYMAX   equ     MAPW*24-LINES
OVP     equ     $32             zoomed-out screen: first 8K page,
OVV     equ     $C800           GIME start address ($64000 / 8),
OVS     equ     $8000           where it is mapped to draw on it
OVH     equ     OVS+16+4*STRIDE map's top left there
OVWAIT  equ     12              frames per step when zoomed out

        org     $0E00
        include sound.asm
        org     $0F00
* LOADM starts this by itself: the last thing it loads is a jump to here
* at PRHOOK, which BASIC calls when it's about to print OK. (EXEC, and the
* boot track, come straight here)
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
        cmpx    #gear+NGEAR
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
        sta     tknow+2
        clr     hunger
        clr     barfood
        lda     #3
        sta     rations
        ldd     #0
        std     hunted
        clr     qmark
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
        jsr     LoadMap
        jsr     OvInit
        jsr     FogInit
        jsr     Reveal
        jsr     MonInit
        jsr     LoadUnd         the dungeons, and what's in them
        jsr     Swap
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

        lda     #255
        sta     tune
        jsr     TuneHere
        jsr     SndInit
        ldx     #BINTRO         the story so far
        jsr     CallB
        ldx     #EHERO          and who you are
        jsr     CallE
        jsr     Leave

* --- main loop ----------------------------------------------------
main    ldx     fight           a monster?
        beq     mn_peac
        jsr     Fight
        jmp     mn_idle
mn_peac tst     under           a new place in a dungeon?
        beq     mn_up
        ldd     pcol
        cmpd    lastp
        beq     mn_up
        std     lastp
        jsr     GoStep
mn_up   lda     terr            stepped on a chest?
        cmpa    #T_CHEST
        bne     mn_nch
        jsr     GoChest
        jmp     mn_idle
mn_nch  jsr     ZKey
        beq     mn_dir
        tst     under
        beq     mn_zm
        jsr     GoDark
        jmp     mn_idle
mn_zm   jsr     Zoom
        jmp     mn_idle
mn_dir  lda     #$EF            T: change the scrolling
        jsr     KeyCol
        anda    #4
        beq     mn_dr2
        com     coarse
mn_rel  jsr     WaitV
        lda     #$EF
        jsr     KeyCol
        anda    #4
        bne     mn_rel
mn_dr2  lda     #$BF            N: music on / off
        jsr     KeyCol
        anda    #2
        beq     mn_dr3
        tst     muson
        bne     mn_off
        jsr     MusOn
        bra     mn_nr
mn_off  jsr     MusOff
mn_nr   jsr     WaitV
        lda     #$BF
        jsr     KeyCol
        anda    #2
        bne     mn_nr
mn_dr3  lda     #$FD            I: inventory
        jsr     KeyCol
        anda    #2
        beq     mn_dr5
        jsr     GoInv
        jmp     mn_idle
mn_dr5  jsr     FileKey         K, L: save, load
        lda     #$7F            SPACE in a town: go in
        jsr     KeyCol
        anda    #8
        beq     mn_dr4
        ldd     pcol
        jsr     HexAt
        cmpa    #T_CAVE
        beq     mn_cave
        cmpa    #T_TOWN
        bne     mn_dr4
        jsr     GoTown
        jmp     mn_idle
mn_cave jsr     GoCave
        jmp     mn_idle
mn_dr4  jsr     GetDir          A = direction 0-5, or $FF for none
        tsta
        bpl     mn_key
mn_idle jsr     Rand            (so that luck depends on your timing)
        lda     #1
        sta     idle
        tst     baron           stood still a little while? status bar
        bne     mn_wait
        inc     barcnt
        lda     barcnt
        cmpa    #BARWT
        blo     mn_wait
        jsr     BarOn
mn_wait jsr     WaitV
        jmp     main
mn_key  tst     idle            first press: give a second arrow key
        beq     mn_go           two frames to arrive
        clr     idle
        jsr     Second
mn_go   jsr     Move
        tsta
        bne     mn_wait         blocked
        jmp     main

* --- Step: put the player one hex over in direction A, if we can
*     go there. Returns A = 0 if so. Nothing is drawn. --------------
* Directions: 0 N, 1 NE, 2 SE, 3 S, 4 SW, 5 NW
Step    tfr     a,b
        lslb                    (2 bytes per table entry)
        stb     dir2
        ldx     #deltae         neighbours differ for even/odd columns
        lda     pcol
        lsra
        bcc     mv_ev
        ldx     #deltao
mv_ev   ldb     dir2
        abx
        lda     pcol
        adda    ,x
        ldb     prow
        addb    1,x
        cmpa    #MAPW           on the map? (-1 is 255, so off too)
        bhs     mv_no
        cmpb    #MAPW
        bhs     mv_no
        std     ncol
        jsr     HexAt           A = terrain there
        sta     terr
        tst     hraw            a monster? attack it
        bpl     mv_mon
        ldd     ncol
        std     hcol
        jsr     MonAt
        stx     fight
        bra     mv_no
mv_mon  ldx     #passtab
        tst     a,x
        beq     mv_blk
        ldd     ncol
        std     pcol            (and prow)
        clr     bumped
        jsr     TerSfx          footstep
        jsr     PassTime
        lda     terr
        cmpa    #T_MTN
        bne     mv_ok
        jsr     Slip
mv_ok   clra
        rts
mv_blk  tst     bumped          blocked: splash or thud, once for each
        bne     mv_no           press
        inc     bumped
        bsr     TerSfx
mv_no   lda     #1
        rts
TerSfx  lda     terr
        ldx     #sfxter
        lda     a,x
        jmp     Sfx

* --- Move: step in direction A and scroll there. A = 0 if we moved -
Move    jsr     Step
        tsta
        lbne    mv_x
        jsr     BarOff
        ldd     px              remember where we are drawn, and look
        std     svx             ahead to where we are going
        ldd     py
        std     svy
        ldd     pcol
        jsr     HexPos
        std     py
        stx     px
        jsr     CalcCam
        jsr     DrawBeg         get ready to draw the new margin
        ldd     svx
        std     px
        ldd     svy
        std     py

        lda     #FRAMES
        sta     step
mv_lp   ldb     dir2
        ldx     #stepx
        abx
        abx
        lda     step
        lsra
        bcs     mv_odd
        ldd     px              every second frame: across. The GIME
        addd    ,x              can't scroll less than 2 bytes
        std     px
        tst     coarse
        beq     mv_y
        ldd     py              (coarse: two frames' worth at once)
        addd    2,x
        std     py
        bra     mv_y
mv_odd  tst     coarse
        beq     mv_y
        lda     step
        cmpa    #1
        beq     mv_last
        jsr     WaitV           (coarse: nothing moves this frame)
        lda     #HEXES2
        jsr     DrawN
        bra     mv_dr2
mv_y    ldd     py              every frame: up or down
        addd    2,x
        std     py
        jsr     CalcCam
        jsr     Show
mv_dr   jsr     DrawSome        a few hexes each frame
mv_dr2  dec     step
        bne     mv_lp
        jsr     DrawRest        (normally all done by now)
        jsr     MonTurn
        clra
        rts
* coarse, with one frame to go: we have arrived, so the monsters can
* have the rest of this frame as well as all of the last
mv_last lda     $FF02           (forget the last vertical blank)
        jsr     DrawRest
        jsr     MonTurn
mv_lw   lda     $FF03           (the next may have been and gone)
        bpl     mv_lw
        clra
mv_x    rts

* --- Zoom: the whole map, until Z or M is pressed again -----------
Zoom    jsr     BarOff
        jsr     OvSync
        lda     #$CC            white marker
        jsr     OvMark
        jsr     WaitV
        ldd     #OVV
        std     $FF9D
        clr     $FF9F           plain 160-byte rows, no scroll
        lda     #FXWHOO
        jsr     Sfx
        clr     blink
        jsr     ZRel
zm_lp   jsr     WaitV
        ldx     fight
        lbne    zm_out
        inc     blink
        lda     blink           flash it white / red
        anda    #15
        bne     zm_key
        lda     #$CC
        ldb     blink
        andb    #16
        beq     zm_mk
        lda     #$DD
zm_mk   jsr     OvMark
zm_key  jsr     ZKey
        lbne    zm_out
        jsr     GetDir
        tsta
        bmi     zm_lp
        jsr     Second          time for a second arrow key
        ldx     pcol
        stx     zold
        jsr     Step
        tsta
        lbne    zm_lp
        lda     #$FF            the close-up will all need drawing,
        sta     oc0             since the monsters move too
        clr     oc1
        jsr     MonTurn
        jsr     OvSync
        jsr     WaitV
        ldd     zold            move the marker
        jsr     OvErase
        lda     #$CC
        jsr     OvMark
        lda     #OVWAIT-3       (three frames have gone already)
        sta     wcnt
zm_wt   jsr     WaitV
        dec     wcnt
        bne     zm_wt
        jmp     zm_lp

zm_out  lda     #FXWHOO
        jsr     Sfx
        ldd     pcol            take the marker off for next time,
        jsr     OvErase         and bring the close-up to the player
        jsr     Recam
ZRel    jsr     WaitV           wait for the zoom key to be let go
        jsr     ZKey
        bne     ZRel
        rts

* Recam: move the close-up to the player's hex
Recam   jsr     TuneHere
        jsr     Reveal
        jsr     Unsprite        (before drawing: if we walked, its
        clr     spron           memory may be used for other hexes)
        ldd     pcol
        jsr     HexPos
        std     py
        stx     px
        jsr     CalcCam
        jsr     DrawNew
        jmp     Show

ZKey    lda     #$FB            Z
        jsr     KeyCol
        anda    #8
        bne     zk_x
        lda     #$DF            M
        jsr     KeyCol
        anda    #2
        bne     zk_x
        lda     #$FF            no column: only the joystick button
        jsr     KeyCol
        anda    #1
        beq     zk_x
        sta     jwake           (see Joy)
zk_x    rts

* OvMap: map the zoomed-out screen in at $8000-$FCFF
OvMap   ldx     #$FFA4
        lda     #OVP
om_lp   sta     ,x+
        inca
        cmpx    #$FFA8
        blo     om_lp
        rts

* OvInit: clear the zoomed-out map
OvInit  jsr     OvMap
        ldx     #OVS
        ldd     #0              (all hidden: see fog.asm)
oi_clr  std     ,x++
        cmpx    #OVS+LINES*STRIDE
        blo     oi_clr
        rts

* OvErase: redraw column A, row B and those round it, under the marker
OvErase ldx     #$FF00          (all of each hex)
        stx     ovmask
        deca
        sta     ecol
        subb    #3
        stb     hrow
        lda     #7
        sta     cnt
oe_row  lda     ecol
        sta     hcol
        lda     #3
        sta     cnt2
oe_col  lda     hcol
        ldb     hrow
        jsr     OvHex
        inc     hcol
        dec     cnt2
        bne     oe_col
        inc     hrow
        dec     cnt
        bne     oe_row
        rts

* OvAddr: X = screen address of column A, row B: (3 * row + odd) / 2
OvAddr  pshs    a
        lda     #3
        mul
        std     tmp
        lda     ,s
        anda    #1
        adda    tmp+1
        tfr     a,b
        lda     tmp
        bcc     oa_1
        inca
oa_1    lsra
        rorb
        lda     #STRIDE
        mul
        addd    #OVH
        tfr     d,x
        puls    b
        abx
        rts

* OvHex: draw column A, row B: one screen row, or two if A+B is odd
OvHex   pshs    d
        jsr     HexAt
        ldx     #minis
        lda     a,x
        anda    ovmask
        sta     mcol2
        ldd     ,s
        bsr     OvAddr
        lda     mcol2
        sta     ,x
        puls    d
        pshs    b
        eora    ,s+
        lsra
        bcc     oh_x
        lda     mcol2
        sta     STRIDE,x
oh_x    rts

* OvMark: a box, 6x6 pixels, round the player's hex. A = colour twice
OvMark  sta     mcol
        ldd     pcol
        bsr     OvAddr
        leax    0-321,x         2 rows up, 1 byte left
        lda     mcol
        tfr     a,b
        std     ,x              top and bottom
        sta     2,x
        std     5*STRIDE,x
        sta     5*STRIDE+2,x
        sta     2*STRIDE+1,x    and a block in the middle
        sta     3*STRIDE+1,x
        lda     #4
        sta     cnt
ov_sd   leax    STRIDE,x        sides
        lda     mcol
        anda    #$F0
        sta     tmp
        lda     ,x
        anda    #$0F
        ora     tmp
        sta     ,x
        lda     mcol
        anda    #$0F
        sta     tmp
        lda     2,x
        anda    #$F0
        ora     tmp
        sta     2,x
        dec     cnt
        bne     ov_sd
        rts

* --- HexAt: terrain of column A, row B -> A. hraw = its byte in the
*     map (bit 7: a monster's there). The map is put at $6000 just
*     long enough to look, so this must not be up there itself.
HexAt   pshs    a
        lda     #MAPW
        mul
        orb     ,s+
        ldx     ovlcur          (its high byte is MAPPG)
        bita    #$20
        beq     ha_1
        leax    256,x
ha_1    anda    #$1F
        ora     #$60
        exg     d,x             X = address; A, B = pages
        sta     mappg
        sta     $FFA3
        lda     ,x
        stb     $FFA3
        sta     hraw
        anda    #$7F
        rts

* MFlag: switch the monster flag of hcol,hrow
MFlag   lda     hcol
        ldb     hrow
        jsr     HexAt
        lda     hraw
        eora    #$80
* SetHex: the hex HexAt just found is now A
SetHex  ldb     mappg
        stb     $FFA3
        sta     ,x
        ldb     ovlcur+1
        stb     $FFA3
        rts

* LoadMap: unpack the map (from where the wave tables will go)
LoadMap lda     #MAPPG
        sta     $FFA4
        inca
        sta     $FFA5
        ldu     #mapz
        ldx     #WIN
        ldd     #MAPW
        jmp     Unpack

* LoadUnd: and the dungeons' map, from with the pictures
LoadUnd lda     #UNDPG
        sta     $FFA4
        inca
        sta     $FFA5
        lda     #BNKB+1
        sta     $FFA3
        ldu     #UNDZ
        ldx     #WIN
        ldd     #MAPW
        jsr     Unpack
        jmp     bk_back

* CallB, CallE, CallF: call X in bank B, E or F. (A comes back)
CallF   ldb     #BNKF
        bra     cl_go
CallE   ldb     #BNKE
        bra     cl_go
CallB   ldb     #BNKB
cl_go   lda     ovlcur+1
        pshs    a
        stb     ovlcur+1
        stb     $FFA3
        jsr     ,x
        puls    b
        stb     ovlcur+1
        stb     $FFA3
        rts

* BankUnp: unpack a picture U, in bank picbk, to X. BankBig: draw one
* big, likewise
BankUnp ldb     picbk
        stb     $FFA3
        ldd     #STRIDE
        jsr     Unpack
        bra     bk_back
BankBig ldb     picbk
        stb     $FFA3
        jsr     Big
bk_back ldb     ovlcur+1
        stb     $FFA3
        rts

* Unpack: packed data U to X, rows of D bytes. See tools/pack.py
Unpack  std     tmp
        tfr     x,d
        subd    tmp
        tfr     d,y             Y = a row back from X
un_lp   ldb     ,u+
        beq     un_x
        bmi     un_lit
        subb    #64
        bhi     un_cpy
        addb    #64
        lda     ,u+
un_run  sta     ,x+
        leay    1,y
        decb
        bne     un_run
        bra     un_lp
un_cpy  lda     ,y+
        sta     ,x+
        decb
        bne     un_cpy
        bra     un_lp
un_lit  andb    #$7F
un_l2   lda     ,u+
        sta     ,x+
        leay    1,y
        decb
        bne     un_l2
        bra     un_lp
un_x    rts

* --- HexPos: column A, row B -> X = byte column, D = pixel row ----
HexPos  pshs    d
        ldb     #12
        mul
        tfr     d,x
        ldb     1,s
        lda     #24
        mul
        lsr     ,s              odd column: half a hex lower
        bcc     hp_ev
        addd    #12
hp_ev   leas    2,s
        rts

* --- CalcCam: camera centred on the player, kept on the map -------
CalcCam ldd     px
        subd    #72
        cmpd    #CXMIN
        bge     cc_1
        ldd     #CXMIN
cc_1    cmpd    #CXMAX
        ble     cc_2
        ldd     #CXMAX
cc_2    std     camx
        lsrb                    horizontal offset, 2 bytes a step,
        orb     #$80            with the 256-byte virtual screen on
        stb     hoff
        ldd     py
        subd    #LINES/2-12
        cmpd    #CYMIN
        bge     cc_3
        ldd     #CYMIN
cc_3    cmpd    #CYMAX
        ble     cc_4
        ldd     #CYMAX
cc_4    std     camy
        addd    #RINGS          where that is in the buffer
        bra     cc_6
cc_5    subd    #RING
cc_6    cmpd    #RING
        bhs     cc_5
        addd    #RINGO
        std     vrow
        lslb                    video start = row * 256 / 8
        rola
        lslb
        rola
        lslb
        rola
        lslb
        rola
        lslb
        rola
        std     vstart
        rts

* --- Show: at the next vertical blank, scroll and move the sprite -
Show    jsr     WaitV
        ldd     vstart
        std     $FF9D
        lda     hoff
        sta     $FF9F
        jsr     Unsprite
        jmp     Sprite

* --- Drawing the map. The window is every hex in view at camx,camy
*     plus a margin of one column and one row all round. Hexes that
*     were in the last window are already there, and are skipped.
*       DrawNew   draw all of it now
*       DrawBeg   just work out what's needed...
*       DrawSome  ...then draw the next HEXES of them,
*       DrawRest  or all that are left
DrawNew bsr     DrawBeg
DrawRest tst    dact
        beq     dr_x
        bsr     DrawSome
        bra     DrawRest
dr_x    rts

DrawBeg ldd     #12
        std     divs
        ldd     #12*16
        std     divs16
        ldd     camx
        subd    #4
        jsr     Div
        tstb
        beq     dn_3
        decb
dn_3    stb     wc0
        ldd     camx
        addd    #159
        jsr     Div
        incb
        cmpb    #MAPW
        blo     dn_4
        ldb     #MAPW-1
dn_4    stb     wc1
        ldd     #24
        std     divs
        ldd     #24*16
        std     divs16
        ldd     camy
        subd    #12
        jsr     Div
        tstb
        beq     dn_1
        decb
dn_1    stb     wr0
        ldd     camy
        addd    #LINES-1
        jsr     Div
        incb
        cmpb    #MAPW
        blo     dn_2
        ldb     #MAPW-1
dn_2    stb     wr1

        lda     wc0             start at the top left
        sta     hcol
        ldb     wr0
        stb     hrow
        lda     #1
        sta     dact
        rts

DrawSome lda    #HEXES
DrawN   sta     hleft
ds_lp   tst     dact
        beq     ds_x
        lda     hcol
        cmpa    wc1
        bls     ds_tst
        lda     wc0             end of a row: on to the next
        sta     hcol
        inc     hrow
        ldb     hrow
        cmpb    wr1
        bls     ds_tst
        clr     dact            all done: this is now the window drawn
        ldd     wc0
        std     oc0
        ldd     wr0
        std     or0
ds_x    rts
ds_tst  ldb     hrow            in the old window?
        cmpb    or0
        blo     ds_drw
        cmpb    or1
        bhi     ds_drw
        cmpa    oc0
        blo     ds_drw
        cmpa    oc1
        bhi     ds_drw
        lda     oc1             yes: skip to its right-hand side
        inca
        sta     hcol
        bra     ds_lp
ds_drw  lda     hcol            a hex with a monster counts as three,
        ldb     hrow            as it takes longer
        jsr     HexAt
        tst     hraw
        bpl     ds_go
        lda     hleft
        cmpa    #3
        blo     ds_x2
        suba    #2
        sta     hleft
ds_go   jsr     DrawHex
        inc     hcol
        lda     hleft           (it may have been drawn twice)
        suba    hdone
        sta     hleft
        bgt     ds_lp
ds_x2   rts

* Div: B = D / divs (quotient under 256). divs16 = 16 * divs
Div     ldx     #-1
dv_16   cmpd    divs16
        blo     dv_lp
        subd    divs16
        leax    16,x
        bra     dv_16
dv_lp   leax    1,x
        subd    divs
        bcc     dv_lp
        tfr     x,d
        rts

* MapRow: pixel row D -> screen window mapped, A = high byte of the
* row's address in it (the low byte is the byte column)
MapRow  pshs    b
        lslb
        rola
        lslb
        rola
        lslb
        rola                    A = row / 32 = 8K page
        sta     $FFA4
        inca
        sta     $FFA5
        puls    a
        anda    #31
        ora     #WIN/256
        rts

* --- DrawHex: the hex at hcol,hrow, as four strips 4 bytes wide. A
*     hex's byte column is a multiple of 4, so no strip is split by
*     the wrap at 256. Strip code is generated: see blit.asm --------
*     Near a seam in the buffer it's drawn twice.
DrawHex lda     #1
        sta     hdone
        lda     hcol
        ldb     hrow
        jsr     HexPos          X = byte column, D = pixel row
        stx     hpos
        clr     tmp
        addd    #RINGS
dh_mod  cmpd    #RING           row in the ring
        blo     dh_in
        subd    #RING
        inc     tmp
        bra     dh_mod
dh_in   addd    #RINGO
        std     hy
        ldb     tmp
        pshs    b
        jsr     DrawOne
        puls    b
        ldx     hy
        cmpx    #RINGO+RING-24  hangs over the end? it's also at the
        bls     dh_2            beginning
        leax    0-RING,x
        bra     dh_agn
dh_2    tstb                    just after a seam? also after the end
        beq     dh_x
        cmpx    #RINGO+LINES
        bhs     dh_x
        leax    RING,x
dh_agn  stx     hy
        inc     hdone

* DrawOne: one copy, at buffer row hy, byte column hpos
DrawOne lda     hcol
        ldb     hrow
        jsr     HexAt
        lsla
        ldx     #tiletab
        ldu     a,x             U = tile data
        ldd     hy
        jsr     MapRow
        ldb     hpos+1
        std     tmp             screen address
        tfr     d,y
        jsr     Strip0          left point
        lda     #2
        sta     cnt
dh_lp   ldd     tmp
        addb    #4
        std     tmp
        tfr     d,y
        jsr     Strip1          the two middle strips
        dec     cnt
        bne     dh_lp
        ldd     tmp
        addb    #4
        tfr     d,y
        jsr     Strip3          right point
        lda     hraw
        bpl     dh_x
        jmp     DrawMon         and any monster
dh_x    rts

* Big: picture U at X, each pixel 4 x 4
Big     lda     #4
        sta     cnt
bg_col  pshs    x
        lda     #20
        sta     cnt2
bg_row  jsr     bg_two
        jsr     bg_two
        leau    2,u
        leax    4*STRIDE-8,x
        dec     cnt2
        bne     bg_row
        puls    x
        leax    8,x
        dec     cnt
        bne     bg_col
        rts
bg_two  lda     2,u             two pixels: the left,
        lsra
        lsra
        lsra
        lsra
        ldb     ,u
        bitb    #$F0
        jsr     bg_px
        lda     2,u             and the right
        anda    #15
        ldb     ,u+
        bitb    #$0F
bg_px   bne     bg_x            (see-through)
        ldb     #17
        mul
        tfr     b,a
        std     ,x
        std     STRIDE,x
        std     2*STRIDE,x
        std     3*STRIDE,x
bg_x    leax    2,x
        rts

* Rand: A, B = two random bytes. Rnd: A = 0 to A-1
Rand    lda     seed+1
        ldb     #249
        mul
        addb    seed
        bcc     ra_1
        inca
ra_1    std     seed
        eora    seed+1
        rts
Rnd     pshs    a
        jsr     Rand
        puls    b
        mul
        rts

* --- player sprite: 4 strips, 2 bytes x SPRH rows -----------------
Sprite  ldd     py
        addd    #SPRY
        subd    camy
        addd    vrow
        std     spry
        jsr     MapRow
        ldb     px+1
        addb    #SPRX
        std     spra
        std     tmp
        ldu     #sprdat
        ldx     #sprbuf
        lda     #4
        sta     cnt
sp_st   ldy     tmp
        lda     #SPRH
        sta     cnt2
sp_row  ldd     ,y
        std     ,x++            save what's underneath
        anda    ,u+             cut the hole,
        andb    ,u+
        ora     ,u+             fill it in
        orb     ,u+
        std     ,y
        leay    256,y
        dec     cnt2
        bne     sp_row
        ldd     tmp
        addb    #2              (wraps at 256, as the screen does)
        std     tmp
        dec     cnt
        bne     sp_st
        lda     #1
        sta     spron
        rts

Unsprite tst    spron
        beq     us_x
        ldd     spry
        jsr     MapRow
        ldd     spra
        std     tmp
        ldx     #sprbuf
        lda     #4
        sta     cnt
us_st   ldy     tmp
        lda     #SPRH
        sta     cnt2
us_row  ldd     ,x++
        std     ,y
        leay    256,y
        dec     cnt2
        bne     us_row
        ldd     tmp
        addb    #2
        std     tmp
        dec     cnt
        bne     us_st
us_x    rts

* --- WaitV: wait for the next vertical blank ----------------------
WaitV   lda     $FF02           clear the flag...
wv_lp   lda     $FF03           ...and wait for it
        bpl     wv_lp
        rts

* --- Joy: right joystick as arrow keys. Ignored until it has been
*     seen centred, as a port with nothing in it may read hard over -
*     This borrows the DAC from the music, so it's kept quick, with
*     the music held off and the DAC put back after
*     as it can be heard, the stick is left alone
*     until its button has been pressed once, then read now and then
Joy     tst     jwake
        bne     jy_wk
        rts
jy_wk   lda     jax
        cmpa    #1
        bne     jy_go
        cmpa    jay
        bne     jy_go
        dec     jskip
        bne     jy_off
jy_go   lda     #6
        sta     jskip
        pshs    cc
        orcc    #$50
        lda     $FF20
        pshs    a
        lda     #16*4+2         a quarter of the way up
        sta     $FF20
        nop                     (time for the comparator to settle)
        nop
        nop
        ldb     $FF00           bit 7: stick is above it
        stb     jax
        lda     #47*4+2         three quarters
        sta     $FF20
        nop
        nop
        nop
        ldb     $FF00
        stb     jax+1
        lda     #$3C            the other axis
        sta     $FF01
        nop
        nop
        nop
        ldb     $FF00
        stb     jay+1
        lda     #16*4+2
        sta     $FF20
        nop
        nop
        nop
        ldb     $FF00
        stb     jay
        lda     #$34
        sta     $FF01
        puls    a
        sta     $FF20
        puls    cc
        ldd     jax             A = 0 low, 1 middle, 2 high
        bsr     Axis
        sta     jax
        ldd     jay
        bsr     Axis
        sta     jay
        cmpa    #1
        bne     jy_off
        cmpa    jax
        bne     jy_off
        sta     joyon
jy_off  tst     joyon
        beq     jy_x
        ldx     #k3
        lda     jay
        bsr     Axkey
        ldx     #k5
        lda     jax
Axkey   cmpa    #1              low sets the key at X, high the next
        beq     jy_x
        bcs     ak_lo
        leax    1,x
ak_lo   lda     ,x
        ora     #8
        sta     ,x
jy_x    rts

Axis    anda    #$80
        andb    #$80
        pshs    b
        lsla                    count the two top bits
        ldb     #0
        bcc     ax_1
        incb
ax_1    tst     ,s+
        bpl     ax_2
        incb
ax_2    tfr     b,a
        rts

* --- GetDir: A = direction wanted, $FF if none --------------------
* Second: direction A was just pressed; allow two frames for a second
* arrow key. If it has been let go by then (a quick tap), A stands.
Second  sta     fdir
        jsr     WaitV
        jsr     WaitV
        jsr     GetDir
        tsta
        bpl     sc_x
        lda     fdir
sc_x    rts

KeyCol  sta     $FF02           A = column mask; returns A = rows down
        nop                     let the lines settle (real keyboards)
        nop
        nop
        nop
        lda     $FF00
        coma
        rts

GetDir  lda     #$FF            the joystick button looks like a whole
        jsr     KeyCol          row of keys (A, D, E): ignore that row
        coma                    while it's down
        ora     #$FE
        sta     kmask
        lda     #$FD            Q A
        jsr     KeyCol
        anda    kmask
        sta     k1
        lda     #$F7            UP S
        jsr     KeyCol
        anda    kmask
        sta     k3
        lda     #$EF            DOWN D
        jsr     KeyCol
        anda    kmask
        sta     k4
        lda     #$DF            LEFT E
        jsr     KeyCol
        anda    kmask
        sta     k5
        lda     #$7F            W
        jsr     KeyCol
        anda    kmask
        sta     k7
        lda     #$BF            RIGHT
        jsr     KeyCol
        sta     k6
        jsr     Joy             (adds to the arrow keys)
        lda     k6
        bita    #8
        bne     gd_rt
        lda     k5
        bita    #8
        bne     gd_lf
        lda     k3
        bita    #8
        bne     gd_n
        lda     k4
        bita    #8
        bne     gd_s
        lda     k7
        bita    #4              W
        bne     gd_n
        lda     k3
        bita    #4              S
        bne     gd_s
        lda     k1
        bita    #4              Q
        bne     gd_nw
        bita    #1              A
        bne     gd_sw
        lda     k5
        bita    #1              E
        bne     gd_ne
        lda     k4
        bita    #1              D
        bne     gd_se
        clr     bumped          no key down
        lda     #$FF
        rts

gd_rt   lda     k3
        bita    #8
        bne     gd_ne
        lda     k4
        bita    #8
        bne     gd_se
        lda     pcol            alone: stay on the same map row
        lsra
        bcc     gd_se
gd_ne   lda     #1
        rts
gd_lf   lda     k3
        bita    #8
        bne     gd_nw
        lda     k4
        bita    #8
        bne     gd_sw
        lda     pcol
        lsra
        bcc     gd_sw
gd_nw   lda     #5
        rts
gd_se   lda     #2
        rts
gd_sw   lda     #4
        rts
gd_n    clra
        rts
gd_s    lda     #3
        rts

        include sndinit.asm
        include status.asm
        include font.asm

* --- tables -------------------------------------------------------
*               N    NE   SE   S    SW   NW     (column, row)
deltae  fcb     0,-1,1,-1,1,0,0,1,-1,0,-1,-1
deltao  fcb     0,-1,1,0,1,1,0,1,-1,1,-1,0
* bytes across every second frame, rows down every frame
stepx   fdb     0,-2,2,-1,2,1,0,2,-2,1,-2,-1

* --- generated: strip drawing code, tiles and sprite, map ---------
        include blit.asm
        include music.asm
        include sfx.asm
        include gfx.asm
        include map.asm
        include und.asm
        include towna.asm
        include hero.asm
        include items.asm
        include screen.asm

* --- variables ----------------------------------------------------
pcol    rmb     1               player's hex (keep these two together)
prow    rmb     1
ncol    rmb     2               hex being moved to
px      rmb     2               hex position drawn: byte column,
py      rmb     2               pixel row
svx     rmb     2
svy     rmb     2
camx    rmb     2               camera: byte column,
camy    rmb     2               pixel row
vstart  rmb     2               GIME values for it
hoff    rmb     1
wc0     rmb     1               window of hexes wanted...
wc1     rmb     1
wr0     rmb     1
wr1     rmb     1
oc0     rmb     1               ...and the one drawn last
oc1     rmb     1
or0     rmb     1
or1     rmb     1
hcol    rmb     1               hex being drawn
hrow    rmb     1
hraw    rmb     1
fight   rmb     2               monster to fight, or 0
seed    rmb     2
dact    rmb     1               drawing still to do?
hleft   rmb     1
divs    rmb     2
divs16  rmb     2
vrow    rmb     2               camera's buffer row
hdone   rmb     1               copies drawn by DrawHex
hpos    rmb     2
hy      rmb     2
mappg   rmb     1
tmp     rmb     2
cnt     rmb     1
cnt2    rmb     1
step    rmb     1
wcnt    rmb     1
fdir    rmb     1
dir2    rmb     1
coarse  rmb     1
idle    rmb     1
k1      rmb     1
k3      rmb     1
k4      rmb     1
k5      rmb     1
k6      rmb     1               (k3-k6 in order: up down left right)
k7      rmb     1
kmask   rmb     1
joyon   rmb     1
jax     rmb     2
jay     rmb     2
terr    rmb     1
bumped  rmb     1
day     rmb     2               stats
hour    rmb     1
hp      rmb     1
hpmax   rmb     1
gold    rmb     2
potions rmb     1
level   rmb     1
xp      rmb     2
quest   rmb     1               0 at first; 1 told about the warden, 2 has
*                               the key, 3 has the Sunstone, 4 won
rations rmb     1
hunger  rmb     1               hours since you ate
stats   rmb     6               STR, DEX, INT, CON, WIS, CHA
sq      rmb     8               side quests, and chests: see bankf.asm
opened  rmb     3
tgone   rmb     3               traps set off or disarmed,
doors   rmb     1               and secret doors found
under   rmb     1               in a dungeon?
gear    rmb     NGEAR           things worn, then those in the pack
statend rmb     1
estat   rmb     6               stats, with what's worn
smod    rmb     6               what each is worth
pdef    rmb     1               defense and armor (in order)
parm    rmb     1
wmin    rmb     1               weapon's least damage, and how many
wrng    rmb     1               different amounts it does
poff    rmb     1               from what's in the other hand
pbon    rmb     1               added to damage
pthr    rmb     1               of 20: to hit,
mthr    rmb     1               be hit,
pcrit   rmb     1               hit twice as hard,
prun    rmb     1               and run
pheal   rmb     1
rcs     rmb     1
gvid    rmb     1
gvty    rmb     1
wclr    rmb     2
dstep   rmb     1
tune    rmb     1               which tune it is,
tunebuf rmb     TUNELEN         and the notes
tknow   rmb     3               traps spotted
lastp   rmb     2               where we were last in a dungeon
chgn    rmb     1               hexes that need drawing
chg     rmb     16
anpic   rmb     1               picture whose colours change, or 255
antick  rmb     1
anoff   rmb     1
anoff2  rmb     1
hunted  rmb     2               where we last hunted
barfood rmb     1               show food on the status bar?
tmp2    rmb     1
qmark   rmb     1               cave to be marked on the map?
ovlcur  rmb     2               MAPPG, and the page at $6000 now
picbk   rmb     1
mkind   rmb     1               see battle.asm
fres    rmb     1
tbase   rmb     2               text: screen address of its row,
tclr    rmb     1               colour (twice)
tpage   rmb     1
baron   rmb     1               status bar showing?
barcnt  rmb     1
barmsg  rmb     2               a message to show on it
bary    rmb     2
bara    rmb     2
tcol    rmb     1
num     rmb     2
numd    rmb     2
numc    rmb     1
numz    rmb     1
jskip   rmb     1
jwake   rmb     1
spron   rmb     1
blink   rmb     1
zold    rmb     2
ecol    rmb     1
mcol    rmb     1
mcol2   rmb     1
ovmask  rmb     1               (see fog.asm)
ovhalf  rmb     1
spry    rmb     2
spra    rmb     2
sprbuf  rmb     SPRH*8
ramend  rmb     1
        org     $6000
        include fog.asm
        include save.asm
        include mon.asm
        include mapz.asm
        end     start

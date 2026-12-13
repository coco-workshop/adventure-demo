********************************************************************
* Bank F: dungeons' chests, side quests and the journal. Like banks B
* and E, it's a separate assembly, run at $6000. See CallF.
*
* opened has a bit for each chest. sq has a byte for each side quest: 0
* if you've not been asked; how many to go; $80 when it's time to go
* back; $FF when it's done
********************************************************************
        org     $6000
        jmp     Chest           FCHEST
        jmp     Talk            FTALK
        jmp     TalkSay         FSAY
        jmp     Killed          FKILL
        jmp     Journal         FJOUR
        jmp     Sync            FSYNC
        jmp     Menu            FMENU
        jmp     Step            FSTEP
        jmp     Look            FLOOK
        jmp     Tune            FTUNE
        jmp     Light           FLIGHT
        jmp     Deck            FDECK
        jmp     RTile           FRTILE
        jmp     Compose         FCOMP

QLEN    equ     14

* --- RTile: U = the tile to draw for the hex HexAt has just looked at
*     (hraw). A road has a tile of its own, in page $36, if it's one of
*     the commonest ways through (tools/genroads.py chose them). If not,
*     it's the plain tile, and RdPut adds the road to it. The map's
*     looked at through the work window, which DrawOne sets again after
RTPG    equ     $36             (after the status bar's work space there)
RTKEYS  equ     $CC80           NRT pairs: terrain, the ways it goes
NRT     equ     17
RTILES  equ     RTKEYS+2*NRT    and their tiles, 288 bytes each
RTile   ldb     hraw
        andb    #15
        cmpb    #T_TOWN
        lbhs    rt_pl
        lda     ovlcur          the map
        sta     $FFA4
        inca
        sta     $FFA5
        lda     #RTPG
        sta     $FFA6
        lda     hrow
        ldb     #MAPW
        mul
        addb    hcol
        adda    #$80            (no carry: B was 0 or 128)
        tfr     d,x             X = this hex
        ldy     #rtwev          the ways, as map offsets
        lda     hcol
        lsra
        bcc     rt_1
        ldy     #rtwod
rt_1    ldb     #1              (this way's bit)
        pshs    b
        clrb                    B = a bit for each way there's road
rt_w    pshs    b
        ldd     ,y++
        lda     d,x
        puls    b
        bita    #$10
        beq     rt_n
        orb     ,s
rt_n    lsl     ,s
        lda     ,s
        cmpa    #64
        blo     rt_w
        leas    1,s
rt_key  lda     hraw
        anda    #15
        ldx     #RTKEYS
        ldu     #RTILES
rt_lp   cmpd    ,x++
        beq     rt_x
        leau    288,u
        cmpx    #RTKEYS+2*NRT
        blo     rt_lp
rt_pl   ldb     hraw            not one of those: the plain tile
        andb    #15
        lslb
        ldx     #tiletab
        ldu     b,x
rt_x    rts
rtwev   fdb     -128,-127,1,128,-1,-129     N, NE, SE, S, SW, NW: even columns
rtwod   fdb     -128,1,129,128,127,-1       and odd


* --- Chest: open the one we're on, if we beat what guards it. fres is as
*     after a battle
Chest   ldx     #chests
        clr     ci
ch_lp   ldd     pcol
        cmpd    ,x
        beq     ch_got
        leax    5,x
        inc     ci
        cmpx    #chests+5*NCHEST
        blo     ch_lp
        clr     fres
        rts
ch_got  stx     cptr
        lda     #1
        sta     fres
        lda     2,x             guarded?
        beq     ch_open
        cmpa    #7              (by the dragon?)
        bne     ch_boss
        ldx     #BCAVE
        jsr     CallB
        lda     fres
        cmpa    #1
        bne     ch_x
        jmp     Mark
ch_boss sta     mkind
        ldx     #BBATTLE
        jsr     CallB
        lda     fres
        cmpa    #1
        beq     ch_open
ch_x    rts

ch_open jsr     Mark
        jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        ldd     #$AAAA
        std     wclr
        lda     #64
        ldb     #108
        jsr     Fill
        ldu     #sprdat
        ldx     #TSCR+18*STRIDE+32
        jsr     Big
        ldu     #chstart
        ldx     #TSCR+18*STRIDE+96
        jsr     Big
        ldx     #t_open
        jsr     PutList
        lda     #136
        jsr     Line
        ldx     #t_find
        jsr     PutStr
        ldx     cptr
        lda     3,x
        beq     ch_gold
        deca
        beq     ch_item
        clra                    potions
        ldb     4,x
        jsr     PutNum
        ldx     #t_pots
        jsr     PutStr
        ldx     cptr
        lda     4,x
        adda    potions
        cmpa    #NPOT
        bls     ch_p1
        lda     #NPOT
ch_p1   sta     potions
        bra     ch_rel
ch_gold clra
        ldb     4,x
        jsr     PutNum
        ldx     #t_gold
        jsr     PutStr
        ldx     cptr
        clra
        ldb     4,x
        addd    gold
        jsr     Cap
        std     gold
        bra     ch_rel
ch_item lda     4,x
        jsr     ItemX
        ldx     ,x
        jsr     PutStr
        lda     #146
        jsr     Line
        ldx     cptr
        lda     4,x
        jsr     Give
        ldx     #t_on
        tsta
        beq     ch_say
        ldx     #t_pack
        deca
        beq     ch_say
        lda     ci              no room: leave it there
        jsr     BitOf
        coma
        anda    ,x
        sta     ,x
        jsr     Sync
        ldx     #t_full
        jsr     PutStr
        bra     ch_go
ch_say  jsr     PutStr
ch_rel  ldx     #qsts           what someone's after?
ch_rl   lda     1,x
        cmpa    #1
        bne     ch_rn
        lda     2,x
        cmpa    ci
        bne     ch_rn
        pshs    x
        lda     #160
        jsr     Line
        ldx     #t_and
        jsr     PutStr
        puls    x
        ldx     6,x
        jsr     PutStr
        bra     ch_go
ch_rn   leax    QLEN,x
        cmpx    #qsts+NQ*QLEN
        blo     ch_rl
ch_go   ldx     #bosses         one of the four stones?
ch_st   lda     ,x
        beq     ch_end
        cmpa    ci
        beq     ch_is
        leax    3,x
        bra     ch_st
ch_is   pshs    x
        lda     #172
        jsr     Yellow
        ldx     #t_ston
        jsr     PutStr
        puls    x
        ldx     1,x
        jsr     PutStr
        lda     #$21
        jsr     PutCh
ch_end  lda     #FXCHIM
        jsr     Sfx
        jsr     TnShow
        jmp     SpcKey

* Mark: chest ci's been opened. Sync: put the chests on the map, or not
Mark    lda     ci
        jsr     BitOf
        ora     ,x
        sta     ,x
Sync    lda     ovlcur
        pshs    a
        lda     #UNDPG
        sta     ovlcur
        ldu     #chests
        clr     si
sy_lp   lda     si
        pshs    u
        jsr     BitOf
        puls    u
        ldb     #T_CHEST
        bita    ,x
        beq     sy_1
        ldb     #T_FLOOR
        lda     si              (the dragon's: a stair now?)
        bne     sy_1
        lda     quest
        cmpa    #6
        bne     sy_1
        ldb     #T_SHRINE
sy_1    lda     si              in a secret room? (32 to 38 and 55 on:
        cmpa    #39             see order in gendung.py)
        blo     sy_old
        suba    #55-7
        cmpa    #7
        blo     sy_0
        bra     sy_sec
sy_old  suba    #32
        blo     sy_0
sy_sec
        pshs    b
        bsr     IsOpen
        puls    b
        bne     sy_0
        ldb     #T_ROCK
sy_0    stb     sval
        ldd     ,u
        jsr     HexAt
        lda     hraw            (keep any monster's flag)
        anda    #$80
        ora     sval
        jsr     SetHex
        leau    5,u
        inc     si
        cmpu    #chests+5*NCHEST
        blo     sy_lp
        ldu     #traps          traps, if they've been spotted
        clr     si
sy_tr   lda     si
        pshs    u
        ldx     #tgone
        jsr     BitAt
        ldb     #T_FLOOR
        bita    ,x
        bne     sy_2
        bita    tknow-tgone,x
        beq     sy_2
        ldb     #T_TRAP
sy_2    puls    u
        bsr     Put
        cmpu    #traps+2*NTRAP
        blo     sy_tr
        ldu     #hid            and secret doors and rooms, if they've
sy_dr   lda     2,u             been found
        bsr     IsOpen
        bne     sy_flr
        ldb     #T_ROCK
        bra     sy_3
sy_flr  ldb     #T_FLOOR
sy_3    bsr     Put
        leau    1,u
        cmpu    #hid+3*NHID
        blo     sy_dr
        puls    a
        sta     ovlcur
        rts

* IsOpen: has secret door A been found? Z clear if so
IsOpen  pshs    u
        ldx     #doors
        jsr     BitAt
        puls    u
        bita    ,x
        rts

* Put: the hex at U is now terrain B. On to the next
Put     stb     sval
        ldd     ,u++
        inc     si
        jsr     HexAt
        lda     hraw
        anda    #$80
        ora     sval
        jmp     SetHex

* --- Step: we've stepped somewhere new in a dungeon. A = 0, or a message
*     (see dungeon.asm). Look: we've searched
Step    clr     chgn
        ldx     #traps          is there a trap here?
        clr     si
st_lp   ldd     pcol
        cmpd    ,x
        beq     st_trap
        inc     si
        leax    2,x
        cmpx    #traps+2*NTRAP
        blo     st_lp
st_spot lda     #1              perhaps we'll notice something nearby
        ldx     #13*256+17
        ldb     smod+4          (WIS)
        jmp     Scan
Look    clr     chgn
        inc     dstep           (it takes time)
        lda     dstep
        anda    #3
        bne     lk_1
        lda     #1
        jsr     AddHrs
lk_1    lda     #2
        ldx     #7*256+8
        ldb     smod+2          (INT)
        jsr     Scan
        tsta
        bne     lk_x
        lda     #9
lk_x    rts

Light   clr     chgn            a spell: it finds everything within 4
        lda     #4
        ldx     #0
        ldb     #30
        jsr     Scan
        tsta
        bne     lk_x
        lda     #9
        rts

st_trap lda     si
        ldx     #tgone
        jsr     BitAt
        bita    ,x
        bne     st_spot
        tfr     a,b             it's a live one
        orb     ,x
        stb     ,x
        ldb     #14             to jump clear,
        bita    tknow-tgone,x
        beq     st_1
        ldb     #8              or disarm it, if we know it's there
st_1    stb     sval
        lda     #20
        jsr     Rnd
        adda    smod+1
        cmpa    sval
        blt     st_2
        ldb     #5
        lda     sval
        cmpa    #8
        bne     st_4
        ldd     xp
        addd    #3
        jsr     XCap
        std     xp
        ldb     #6
        bra     st_4
st_2    lda     #8              it hurts: 2 to 9, though never your last
        jsr     Rnd
        adda    #2
        sta     sval
        lda     hp
        suba    sval
        bhi     st_3
        lda     #1
st_3    sta     hp
        ldb     si
        andb    #3
        incb
st_4    pshs    b
        jsr     Sync
        puls    a
        rts

* Scan: look for things up to A hexes away. B = a bonus; X = what we need
* (of 20) for traps, and for doors
Scan    sta     nrad
        lsla
        sta     nrad2
        stb     bonus
        stx     need
        clr     found
        ldu     #traps
        clr     si
sn_tr   jsr     Near
        bhi     sn_tn
        ldx     #tgone
        bsr     BitSi
        bita    ,x
        bne     sn_tn
        leax    tknow-tgone,x
        bita    ,x
        bne     sn_tn
        ldb     need
        bsr     Try
        blt     sn_tn
        lda     #7
        bsr     Found
sn_tn   inc     si
        leau    2,u
        cmpu    #traps+2*NTRAP
        blo     sn_tr
        ldu     #sdoors
        clr     si
sn_dr   bsr     Near
        bhi     sn_dn
        ldx     #doors
        bsr     BitSi
        bita    ,x
        bne     sn_dn
        ldb     need+1
        bsr     Try
        blt     sn_dn
        lda     #8
        bsr     Found
sn_dn   inc     si
        leau    2,u
        cmpu    #sdoors+2*NDOOR
        blo     sn_dr
        lda     found
        beq     sn_x
        jsr     Sync
        lda     found
sn_x    rts

Near    lda     ,u              is the hex at U near? If so, not HI
        suba    pcol
        adda    nrad
        cmpa    nrad2
        bhi     nr_x
        lda     1,u
        suba    prow
        adda    nrad
        cmpa    nrad2
nr_x    rts
BitSi   lda     si
        pshs    u
        jsr     BitAt
        puls    u
        sta     sbit
        rts
Try     stb     sval            a roll against B: not LT if it's enough
        lda     #20
        jsr     Rnd
        adda    bonus
        cmpa    sval
        rts
Found   sta     found           found the thing at U: set its bit
        lda     sbit
        ora     ,x
        sta     ,x
        ldb     chgn
        cmpb    #8
        bhs     fo_x
        inc     chgn
        lslb
        ldx     #chg
        abx
        ldd     ,u
        std     ,x
fo_x    rts

* BitAt: X, A = byte and bit for number A of those at X. BitOf: of opened,
* for chest A
BitAt   tfr     a,b
        lsrb
        lsrb
        lsrb
        bra     bo_go
BitOf   tfr     a,b
        lsrb
        lsrb
        lsrb
        ldx     #opened
bo_go   abx
        anda    #7
        ldu     #bits
        lda     a,u
        rts
bits    fcb     1,2,4,8,16,32,64,128

* --- Talk: is there a side quest to do with this town? A = 0 if not;
*     or else TalkSay says what they say
Talk    clr     tix             which town's it?
        ldx     #tnames
        ldd     pcol
ta_lp   cmpd    ,x
        beq     ta_got
        leax    4,x
        inc     tix
        bra     ta_lp
ta_got  ldx     #qsts
        ldu     #sq+SQ0
ta_q    lda     1,x
        cmpa    #2              something we were to bring here?
        bne     ta_giv
        lda     2,x
        cmpa    tix
        bne     ta_giv
        lda     ,u
        beq     ta_giv
        bpl     ta_done
ta_giv  lda     ,x
        cmpa    tix
        bne     ta_nx
        lda     ,u
        cmpa    #255
        beq     ta_nx
        cmpa    #$80
        beq     ta_done
        tsta
        bne     ta_old
        lda     3,x             a new one
        sta     ,u
        bra     ta_ask
ta_old  lda     1,x             got what they want?
        cmpa    #1
        bne     ta_ask
        pshs    x,u
        lda     2,x
        jsr     BitOf
        anda    ,x
        puls    x,u
        bne     ta_done
ta_ask  ldx     10,x
ta_yes  stx     qmsg
        lda     #1
        rts
ta_nx   leax    QLEN,x
        leau    1,u
        cmpx    #qsts+NQ*QLEN
        blo     ta_q
        clra
        rts

ta_done pshs    x,u             the reward
        lda     5,x
        beq     ta_gold
        jsr     Give
        cmpa    #2
        bne     ta_gold
        puls    x,u
        ldx     #t_come
        bra     ta_yes
ta_gold ldx     ,s
        clra
        ldb     4,x
        addd    gold
        jsr     Cap
        std     gold
        ldd     xp
        addd    #QXP
        jsr     XCap
        std     xp
        lda     #FXCHIM
        jsr     Sfx
        puls    x,u
        lda     #255
        sta     ,u
        ldx     12,x
        bra     ta_yes

TalkSay ldx     qmsg
        jmp     PutList

* --- Killed: we've beaten one of mkind
Killed  ldx     #qsts
        ldu     #sq+SQ0
ki_lp   lda     1,x
        bne     ki_nx
        lda     2,x
        cmpa    mkind
        bne     ki_nx
        lda     ,u
        ble     ki_nx           (not asked, or done)
        dec     ,u
        bne     ki_nx
        lda     #$80
        sta     ,u
ki_nx   leax    QLEN,x
        leau    1,u
        cmpx    #qsts+NQ*QLEN
        blo     ki_lp
        rts

* --- Journal: what we're up to
Journal jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        ldx     #t_jour
        jsr     PutList
        lda     #22
        jsr     Line
        ldx     #qtab
        lda     quest
        lsla
        ldx     a,x
        jsr     PutStr
        lda     quest           after the stones?
        cmpa    #5
        bne     jo_side
        lda     #31
        jsr     Line
        ldx     #t_need
        jsr     PutStr
        ldx     #bosses
jo_st   lda     ,x
        beq     jo_side
        pshs    x
        jsr     BitOf
        anda    ,x
        puls    x
        bne     jo_got
        pshs    x
        ldx     1,x
        jsr     PutStr
        inc     tcol
        puls    x
jo_got  leax    3,x
        bra     jo_st
jo_side lda     #44
        sta     jrow
        ldx     #qsts
        ldu     #sq+SQ0
jo_lp   stx     qptr
        stu     sptr
        lda     ,u
        beq     jo_nx
        lda     jrow
        jsr     Line
        lda     #$EE
        sta     tclr
        ldx     qptr
        ldx     6,x
        jsr     PutStr
        lda     #22
        sta     tcol
        lda     #$CC
        sta     tclr
        bsr     Status
        lda     jrow
        adda    #12
        sta     jrow
jo_nx   ldx     qptr
        ldu     sptr
        leax    QLEN,x
        leau    1,u
        cmpx    #qsts+NQ*QLEN
        blo     jo_lp
        lda     jrow
        cmpa    #44
        bne     jo_key
        jsr     Line
        ldx     #t_noq
        jsr     PutStr
jo_key  jsr     TnShow
        jmp     SpcKey

Status  ldu     sptr
        ldx     #t_done
        lda     ,u
        cmpa    #255
        beq     js_str
        cmpa    #$80
        beq     js_back
        ldx     qptr
        lda     1,x
        beq     js_kill
        cmpa    #1
        bne     js_what
        lda     2,x
        jsr     BitOf
        anda    ,x
        bne     js_back
js_what ldx     qptr
        ldx     8,x
js_str  jmp     PutStr
js_kill clra
        ldb     ,u
        jsr     PutNum
        ldx     #t_togo
        bra     js_str
js_back ldx     #t_back
        jsr     PutStr
        ldx     qptr
        ldb     ,x
        lslb
        lslb
        ldx     #tnames
        abx
        ldx     2,x
        bra     js_str

* --- Menu: A = 0 to save, 1 load, 2 help, 3 journal, or something else
*     for none of them
Menu    jsr     TnPage
        clra
        ldb     #LINES
        jsr     Wipe
        ldx     #t_menu
        jsr     PutList
me_put  lda     #116
        jsr     Line
        lda     #18
        sta     tcol
        ldx     #t_mon
        tst     muson
        bne     me_1
        ldx     #t_moff
me_1    jsr     PutStr
        lda     #132
        jsr     Line
        lda     #22
        sta     tcol
        ldx     #t_fast
        tst     coarse
        bne     me_2
        ldx     #t_smoo
me_2    jsr     PutStr
        jsr     TnShow
        jsr     TnKey
        cmpa    #4
        beq     me_mus
        cmpa    #5
        beq     me_scr
        rts
me_scr  com     coarse
        bra     me_put
me_mus  tst     muson
        bne     me_off
        jsr     MusOn
        bra     me_put
me_off  jsr     MusOff
        bra     me_put

* --- Tune: play tune number tune, in place of any other. Interrupts read
*     it, so it has to be in the main program's memory
Tune    ldb     tune
        lbeq    Compose         (outdoors: made up as it goes)
        ldx     #gtune
        ldu     #voice1         how each voice fades
        jsr     cg_v
        ldu     #voice2
        jsr     cg_v
        ldb     tune
        lda     #10
        mul
        addd    #tunes
        tfr     d,y
        pshs    cc
        orcc    #$50
        lda     #250            hush: each voice fades out, and waits
        sta     voice1+4
        sta     voice2+4
        clr     voice1+5
        clr     voice2+5
        lda     #WAVES/256
        sta     spg1
        adda    #8
        sta     spg2
        puls    cc
        ldx     ,y
        ldd     2,y
        leau    d,x
        stu     qptr
        ldu     #tunebuf
tu_cp   lda     ,x+
        sta     ,u+
        cmpx    qptr
        blo     tu_cp
        pshs    cc
        orcc    #$50
        ldd     #tunebuf
        std     voice1+2
        addd    4,y
        std     voice1+12
        ldd     #tunebuf
        addd    6,y
        std     voice2+2
        ldd     #tunebuf
        addd    8,y
        std     voice2+12
        lda     #1
        sta     voice1+4
        sta     voice2+4
        puls    cc
        rts
gtune   fcb     3,2,4,3,1,3     for the other tunes

* --- Compose: make up a piece for outdoors, in tunebuf: slow, soft, and
*     never the same twice. Two kinds, in turn: a melody with its echo a
*     beat and a half behind and a few cents sharp, which shimmers; or a
*     slow drone that swells, with notes like bells above it. A piece is
*     eight bars, then a few seconds' rest. Each voice ends on a rest that
*     loops, and when the first gets there, the main loop asks for the
*     next (see main). Keys and scales for each land: tools/genmusic.py
BEAT    equ     30              ticks: half a second
Compose ldb     land            this land's scale, over two octaves
        lslb
        ldx     #gland
        abx
        lda     ,x
        sta     groot
        ldy     #gpent
        ldb     1,x
        leay    b,y
        ldu     #gsc
        suba    #12
        jsr     cm_oct
        lda     groot
        jsr     cm_oct
        jsr     Rand            a gap after it of 2 to 4 seconds
        anda    #127
        adda    #120
        sta     ggap
        ldu     #tunebuf
        stu     gv1
        com     gkind
        lbmi    Drone
* the melody, and its echo
        lda     #4
        sta     gi
        lda     #8
        sta     gbar
ec_bar  lda     #6              a rhythm
        jsr     Rnd
        lsla
        lsla
        ldx     #grhy
        leax    a,x
ec_nt   ldb     ,x+
        beq     ec_end
        pshs    x,b
        lda     #8              a step up or down the scale
        jsr     Rnd
        ldx     #gstep
        lda     a,x
        adda    gi
        bpl     ec_1
        clra
ec_1    cmpa    #9
        bls     ec_2
        lda     #9
ec_2    sta     gi
        ldx     #gsc
        lda     a,x
        sta     gn
        puls    b
        lda     #BEAT
        mul
        lda     gn
        jsr     GPut
        puls    x
        bra     ec_nt
ec_end  jsr     Rand            and a rest, now and then
        cmpa    #90
        bhs     ec_nx
        jsr     Rand
        ldb     #4*BEAT
        tsta
        bpl     ec_r
        ldb     #8*BEAT
ec_r    clra
        jsr     GPut
ec_nx   dec     gbar
        bne     ec_bar
        lda     groot
        ldb     #8*BEAT
        jsr     GPut
        stu     gmend
        clra                    (the echo starts later)
        ldb     #BEAT*3/2
        jsr     GPut
        jsr     GTail
        stx     gl1
        stu     gv2
        clra
        ldb     #BEAT*3/2
        jsr     GPut
        ldx     gv1
ec_cp   lda     ,x+             the same, a little sharp
        beq     ec_c1
        adda    #DBASE-DLO-GBASE+GLO
ec_c1   ldb     ,x+
        std     ,u++
        cmpx    gmend
        blo     ec_cp
        jsr     GTail
        stx     gl2
        ldx     #gecho
        jmp     cm_go
* GPut: note A (or 0, a rest) for B ticks
GPut     tsta
        beq     pu_1
        adda    #GBASE-GLO
pu_1    std     ,u++
        rts
* GTail: the gap, then the rest that loops; X = it
GTail    clra
        ldb     ggap
        jsr     GPut
        tfr     u,x
        ldd     #255            a rest of 255 ticks, and back to it
        std     ,u++
        stb     ,u+
        rts
* cm_oct: five notes of the scale at Y, up from A
cm_oct  sta     gn
        ldb     #5
        pshs    y
co_lp   lda     ,y+
        adda    gn
        sta     ,u+
        decb
        bne     co_lp
        puls    y,pc
* the drone, and bells
Drone   lda     #8
        sta     gbar
dr_bar  lda     #8
        sta     gi              beats left in the bar
dr_b    jsr     Rand
        cmpa    #115
        bhs     dr_rst
        lda     #3              a bell, of 2 to 4 beats
        jsr     Rnd
        adda    #2
        bsr     dr_len
        lda     #10
        jsr     Rnd
        ldx     #gsc
        lda     a,x
        bra     dr_put
dr_rst  jsr     Rand            or a rest of 2 or 4
        anda    #2
        adda    #2
        bsr     dr_len
        clra
dr_put  pshs    a
        lda     gn
        ldb     #BEAT
        mul
        puls    a
        jsr     GPut
        lda     gi
        suba    gn
        sta     gi
        bne     dr_b
        dec     gbar
        bne     dr_bar
        clra
        ldb     #8*BEAT
        jsr     GPut
        jsr     GTail
        stx     gl1
        stu     gv2
        lda     #9              the drone: a note a bar, and home
        sta     gbar
dr_pad  lda     #6
        jsr     Rnd
        ldx     #gpad
        lda     a,x
        dec     gbar
        bne     dr_p1
        clra
dr_p1   adda    groot
        suba    #24
        ldb     #8*BEAT
        jsr     GPut
        tst     gbar
        bne     dr_pad
        jsr     GTail
        stx     gl2
        ldx     #gdrone
        jmp     cm_go
* dr_len: gn = A beats, but no more than are left in the bar
dr_len  cmpa    gi
        bls     dl_1
        lda     gi
dl_1    sta     gn
        rts
* cm_go: play it. X = how each voice fades or swells: ticks a step,
* the volume it goes to, and its volume at the start of a note
cm_go   pshs    cc
        orcc    #$50
        ldd     gv1
        std     voice1+2
        ldd     gl1
        std     voice1+12
        ldd     gv2
        std     voice2+2
        ldd     gl2
        std     voice2+12
        ldu     #voice1
        jsr     cg_v
        ldu     #voice2
        jsr     cg_v
        puls    cc,pc
cg_v    ldd     ,x++
        std     7,u
        lda     ,x+
        sta     14,u
        lda     #1
        sta     4,u
        rts
gecho   fcb     5,2,6,6,2,6     melody: fades; its echo too
gdrone  fcb     4,0,6,10,6,2    bells fade; the drone swells
grhy    fcb     4,4,0,0,6,2,0,0,8,0,0,0,2,6,0,0,3,5,0,0,4,2,2,0
gstep   fcb     -2,-1,-1,1,1,2,3,-3
groot   rmb     1
gkind   rmb     1
ggap    rmb     1
gi      rmb     1
gn      rmb     1
gbar    rmb     1
gv1     rmb     2
gl1     rmb     2
gv2     rmb     2
gl2     rmb     2
gmend   rmb     2
gsc     rmb     10

* --- Deck: put roads and dangerous places on the map. A hex has bit 4 set
*     for one, and bit 6 for the other
Deck    lda     ovlcur
        pshs    a
        lda     #MAPPG
        sta     ovlcur
        ldy     #roads
dk_rd   ldd     ,y++
        std     hcol
        inca
        beq     dk_dng
        lda     ,y+
        sta     ci              steps
        clr     si
        lda     #$10
        sta     sval
        jsr     DkSet
dk_st   ldb     ,y              two to a byte
        com     si
        bne     dk_hi
        leay    1,y
        andb    #15
        bra     dk_go
dk_hi   lsrb
        lsrb
        lsrb
        lsrb
dk_go   lslb
        ldx     #deltae
        lda     hcol
        lsra
        bcc     dk_ev
        ldx     #deltao
dk_ev   abx
        ldd     ,x
        adda    hcol
        addb    hrow
        std     hcol
        jsr     DkSet
        dec     ci
        bne     dk_st
        tst     si              (half a byte over?)
        beq     dk_rd
        leay    1,y
        bra     dk_rd
dk_dng  lda     #$40            six or so hexes round each place
        sta     sval
dk_pl   lda     ,y
        inca
        beq     dk_x
        lda     #0-5
        sta     si
dk_row  lda     #0-5
        sta     ci
dk_col  lda     ci
        bpl     dk_1
        nega
dk_1    ldb     si
        bpl     dk_2
        negb
dk_2    pshs    b
        adda    ,s+
        cmpa    #7
        bhi     dk_nx
        ldd     ,y
        adda    ci
        addb    si
        std     hcol
        jsr     DkSet
dk_nx   inc     ci
        lda     ci
        cmpa    #5
        ble     dk_col
        inc     si
        lda     si
        cmpa    #5
        ble     dk_row
        leay    2,y
        bra     dk_pl
dk_x    puls    a
        sta     ovlcur
        rts
DkSet   ldd     hcol
        jsr     HexAt
        lda     hraw
        ora     sval
        jmp     SetHex

* Line: text at row A, column 1, in white. Yellow: or yellow
Yellow  bsr     Line
        lda     #$EE
        sta     tclr
        rts
Line    jsr     TextY
        lda     #1
        sta     tcol
        lda     #$CC
        sta     tclr
        rts

t_menu  fcb     20,22,$EE
        fcc     "GAME MENU"
        fcb     0,52,8,$CC
        fcc     "1  SAVE YOUR GAME"
        fcb     0,68,8,$CC
        fcc     "2  LOAD YOUR SAVED GAME"
        fcb     0,84,8,$CC
        fcc     "3  HELP"
        fcb     0,100,8,$CC
        fcc     "4  JOURNAL"
        fcb     0,116,8,$CC
        fcc     "5  MUSIC:"
        fcb     0,132,8,$CC
        fcc     "6  SCROLLING:"
        fcb     0,170,8,$77
        fcc     "SPACE: BACK TO THE GAME"
        fcb     0,255
t_mon   fcc     "ON "
        fcb     0
t_moff  fcc     "OFF"
        fcb     0
t_fast  fcc     "COARSE"
        fcb     0
t_smoo  fcc     "SMOOTH"
        fcb     0
t_open  fcb     118,1,$EE
        fcc     "YOU OPEN THE CHEST."
        fcb     0,186,1,$77
        fcc     "PRESS SPACE"
        fcb     0,255
t_find  fcc     "INSIDE: "
        fcb     0
t_gold  fcc     " GOLD"
        fcb     0
t_pots  fcc     " HEALING POTIONS"
        fcb     0
t_on    fcc     "YOU PUT IT ON."
        fcb     0
t_pack  fcc     "IT'S IN YOUR PACK."
        fcb     0
t_full  fcc     "YOUR PACK'S FULL. YOU LEAVE IT THERE."
        fcb     0
t_ston  fcc     "AND SOMETHING THAT GLOWS! IT'S THE "
        fcb     0
t_and   fcc     "AND, BESIDE IT, "
        fcb     0
t_come  fcb     171,1,$77
        fcc     "WELL DONE! BUT YOUR PACK IS FULL. MAKE ROOM, AND"
        fcb     0,181,1,$77
        fcc     "COME BACK FOR YOUR REWARD."
        fcb     0,255
t_jour  fcb     6,23,$EE
        fcc     "JOURNAL"
        fcb     0,186,1,$77
        fcc     "PRESS SPACE"
        fcb     0,255
t_need  fcc     "STONES STILL TO FIND: "
        fcb     0
t_noq   fcc     "MANY TOWNSFOLK NEED HELP. TALK TO THEM."
        fcb     0
t_done  fcc     "DONE"
        fcb     0
t_togo  fcc     " TO GO"
        fcb     0
t_back  fcc     "GO BACK TO "
        fcb     0
        include townn.asm
        include dungf.asm
        include tunes.asm
        include deckf.asm
bend    rmb     1
ci      rmb     1
si      rmb     1
sval    rmb     1
cptr    rmb     2
tix     rmb     1
qmsg    rmb     2
qptr    rmb     2
sptr    rmb     2
jrow    rmb     1
nrad    rmb     1
nrad2   rmb     1
bonus   rmb     1
need    rmb     2
found   rmb     1
sbit    rmb     1

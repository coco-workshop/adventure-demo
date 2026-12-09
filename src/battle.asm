********************************************************************
* Battles. mkind = what we're fighting; on the way out, fres = 0 if we
* got away, 1 if we won, 2 if we lost
********************************************************************
DRAGON  equ     7
DRAGSK  equ     6               it's this much better at hitting you
GUARDSK equ     3               those that guard dungeons (and it) are, too
LASTSK  equ     13              and those at the end
KINGSK  equ     17              and the last, unless you've friends

Battle  ldb     mkind           its numbers
        lda     #7
        mul
        addd    #mtab
        tfr     d,x
        ldu     #mrow
        stu     mdef
        ldb     #7
bt_cp   lda     ,x+
        sta     ,u+
        decb
        bne     bt_cp
        bsr     Harder
        lda     mrow+2
        sta     mhp
        clr     frozen
        clr     poison
        lda     #4
        jsr     SetTune
        jsr     TnPage
        tst     under
        beq     bt_out
        jsr     Dark
        bra     bt_mon
bt_out  jsr     Outdoor
bt_mon  lda     #LINES          (a row more, for when it shakes)
        ldb     #LINES+1
        jsr     Wipe
        ldb     mkind           the monster: what it looks like * 320
        ldx     #mart
        ldb     b,x
        lda     #160
        mul
        lslb
        rola
        addd    #bigart
        tfr     d,u
        lda     #ARTBK
        sta     picbk
        ldx     #TSCR+18*STRIDE+96
        jsr     BankBig
        ldx     #t_fmen
        jsr     PutList
        jsr     Clean
        jsr     Line1
        ldx     #f_face
        lda     mkind
        cmpa    #DRAGON
        blo     bt_face
        ldx     #f_facd
bt_face jsr     PutStr
        jsr     MName
        ldx     #f_bang
        jsr     PutStr
        jsr     TnShow
        lda     #FXTHUD
        jsr     Sfx

        jmp     ft_key

* Harder: monsters grow with you, but only so far in each land: see GROWTH
* in genmon.py. Each level past the second is worth a quarter more health,
* damage and experience, and 3% more chance to hit. Those that guard dungeons
* grow half as fast, but hit 15% more. The dragon only grows if you're past
* level 10, and the last two don't
Harder  ldd     pcol
        jsr     HexAt
        lda     hraw
        anda    #$40
        sta     dngr
        clr     mgrow
        lda     #LASTSK
        sta     macc
        ldb     mkind
        cmpb    #K_SKING        everyone who's with you makes the Shadow
        bne     hd_0            King weaker
        lda     allies
        lsra
        sta     allies
        nega
        tfr     a,b
        adda    mrow+3
        sta     mrow+3
        lslb
        lslb
        addb    mrow+2
        stb     mrow+2
        lda     #KINGSK*4
        suba    allies
        lsra
        lsra
        sta     macc
        rts
hd_0    cmpb    #K_SEA
        bhs     hd_n
        cmpb    #K_SDRAG
        bhs     hd_x
hd_n
        lda     level
        cmpb    #DRAGON
        bne     hd_1
        suba    #8
hd_1    suba    #2
        bcc     hd_2
        clra
hd_2    cmpa    #GROWMX
        bls     hd_3
        lda     #GROWMX
hd_3    cmpa    #GROWMN
        bhs     hd_4
        lda     #GROWMN
hd_4    tst     dngr            (more so in dangerous places)
        beq     hd_6
        adda    #4
hd_6    sta     mgrow
        tfr     a,b             poison, and trolls' healing
        lsrb
        lsrb
        incb
        stb     mven
        ldb     #160
        mul
        sta     macc
        ldb     mkind
        cmpb    #DRAGON
        blo     hd_5
        lsr     mgrow
        adda    #GUARDSK
        sta     macc
hd_5    ldx     #mrow+2
        bsr     Grow
        ldx     #mrow+3
        bsr     Grow
        ldx     #mrow+6
Grow    lda     mgrow
        adda    #4
        ldb     ,x
        mul
        lsra
        rorb
        lsra
        rorb
        tsta
        beq     gw_1
        ldb     #250
gw_1    stb     ,x
hd_x    rts

* Outdoor: sky, ground and you
Outdoor ldd     #SKY
        ldx     #SKYN           (dark at night)
        tst     light
        beq     od_1
        tfr     x,d
od_1    std     wclr
        clra
        ldb     #64
        jsr     Fill
        ldd     pcol            ground
        jsr     HexAt
        ldb     mkind           (what's from the sea is in it)
        subb    #K_SEA
        cmpb    #3
        bhs     od_2
        clra
od_2    ldx     #mground
        lda     a,x
        sta     wclr
        sta     wclr+1
        lda     #64
        ldb     #TOWNH
        jsr     Fill
        lda     #TOWNH
        ldb     #LINES
        jsr     Wipe
        ldu     #sprdat
        ldx     #TSCR+18*STRIDE+32
        jmp     Big

ft_key  jsr     TnKey
        tsta
        lbeq    ft_att
        deca
        lbeq    ft_pot
        deca
        lbeq    ft_run
        deca
        bne     ft_key
        ldx     #GCAST          cast a spell
        jsr     CallG
        sta     spell
        lda     #MENUY
        ldb     #MSGY-2
        jsr     Wipe
        ldx     #t_fmen
        jsr     PutList
        clr     pdmg
        lda     #FXCHIM
        sta     fsnd
        ldx     #f_heal
        lda     spell
        beq     ft_key
        deca
        beq     ft_sp
        deca
        bne     ft_frz
        lda     spdmg           a fireball
        sta     pdmg
        lda     #FXWHOO
        sta     fsnd
        ldx     #f_fire
        stx     fmsg
        lda     #RED
        jsr     Flash
        jmp     ft_dmg
ft_frz  lda     #2
        sta     frozen
        ldx     #f_frz
ft_sp   stx     fmsg
        jmp     ft_mon

Line1   lda     #MSGY           start message line 1, or 2
        bra     ln_go
Line2   lda     #MSGY+10
ln_go   jsr     TextY
        lda     #1
        sta     tcol
        lda     #$77
        sta     tclr
        rts
MName   ldx     mdef            print its name
        ldx     ,x
        jmp     PutStr
* Clean: clear the messages, show both sides' health
Clean   ldx     #t_none
        jsr     Say
        lda     #TITLEY
        ldb     #TITLEY+8
        jsr     Wipe
        lda     #TITLEY
        jsr     ln_go
        lda     #16
        sta     tcol
        lda     #$EE
        sta     tclr
        jsr     MName
        ldx     #f_hp
        jsr     PutStr
        clra
        ldb     mhp
        jmp     PutNum

ft_att  clr     pdmg            you
        lda     #FXGRAS
        sta     fsnd
        ldx     #f_miss
        stx     fmsg
        lda     #20
        jsr     Rnd
        cmpa    pthr
        lblo    ft_mon
        ldx     #f_hit
        stx     fmsg
        lda     wrng            what the weapon does, and then some
        jsr     Rnd
        adda    wmin
        adda    pbon
        bgt     ft_a1
        lda     #1
ft_a1   sta     pdmg
        lda     #20             a critical hit?
        jsr     Rnd
        cmpa    pcrit
        bhs     ft_a2
        lsl     pdmg
        ldx     #f_crit
        stx     fmsg
        lda     #$3F
        jsr     Flash
ft_a2   lda     #FXSTON
        sta     fsnd
ft_dmg  lda     mhp
        suba    pdmg
        lbls    ft_win
        sta     mhp
        bra     ft_mon

ft_pot  lda     potions
        bne     ft_p1
        jsr     Clean
        jsr     Line1
        ldx     #f_none
        jsr     PutStr
        jmp     ft_key
ft_p1   jsr     Drink
        clr     pdmg
        lda     #FXCHIM
        sta     fsnd
        ldx     #f_pot
        stx     fmsg

ft_mon  clr     mdmg            it
        ldb     mkind           trolls heal
        ldx     #mart
        ldb     b,x
        stb     mlook
        ldy     mdef
        cmpb    #3
        bne     ft_mn1
        lda     mhp
        adda    mven
        bcs     ft_mn0
        cmpa    2,y
        bls     ft_mnh
ft_mn0  lda     2,y
ft_mnh  sta     mhp
ft_mn1  ldx     #f_ice          frozen?
        stx     mverb
        lda     frozen
        beq     ft_mn2
        dec     frozen
        jmp     ft_say
ft_mn2  ldx     #f_mmis
        stx     mverb
        lda     #20
        jsr     Rnd
        ldb     mkind
        cmpb    #DRAGON
        bne     ft_m1
        adda    #DRAGSK
ft_m1   adda    macc
        cmpa    mthr
        lblo    ft_say
        ldy     mdef
        lda     3,y
        jsr     Rnd
        inca
        suba    parm            armor takes some off, down to 1
        bgt     ft_m3
        lda     #1
ft_m3   jsr     Special
        lda     #FXTHUD
        sta     fsnd
        lda     hp
        suba    mdmg
        bhi     ft_m2
        clr     hp
        jmp     ft_dead
ft_m2   sta     hp
ft_say  lda     poison          poisoned?
        beq     ft_say2
        lda     hp              (never your last)
        suba    mven
        bhi     ft_psn
        lda     #1
ft_psn  sta     hp
ft_say2 jsr     Turn            say what happened
        jmp     ft_key

* Turn: the two lines for a turn, and its sound
Turn    lda     fsnd
        jsr     Sfx
        lda     mdmg
        beq     tu_0
        jsr     Shake
tu_0    jsr     Clean
        jsr     Line1
        ldx     fmsg
        jsr     PutStr
        ldb     pdmg
        beq     tu_1
        clra
        jsr     PutNum
        ldx     #f_dot
        jsr     PutStr
tu_1    jsr     Line2
        ldx     #f_the
        jsr     PutStr
        jsr     MName
        ldx     mverb
        ldb     mdmg
        beq     tu_2
        jsr     PutStr
        clra
        ldb     mdmg
        jsr     PutNum
        ldx     #f_dot
tu_2    jmp     PutStr

* Special: it hits for A. Some can do worse. mdmg, mverb = what it does
Special sta     mdmg
        ldx     #f_mhit
        stx     mverb
        lda     #3              1 time in 3
        jsr     Rnd
        tsta
        bne     sc_x
        lda     mlook
        suba    #4
        beq     sc_spid
        deca
        beq     sc_band
        deca
        beq     sc_ogre
        deca
        bne     sc_x
        lda     #14             the dragon: armor's no use against fire
        jsr     Rnd
        adda    #8
        sta     mdmg
        ldx     #f_mfir
        lda     #RED
        bsr     Flash0
        bra     sc_set
sc_spid inc     poison          a spider's poison
        ldx     #f_mpoi
        bra     sc_set
sc_band ldd     gold            a bandit's light fingers
        subd    #8
        bcs     sc_x
        std     gold
        ldx     #f_mrob
        bra     sc_set
sc_ogre lsl     mdmg            an ogre's strength
        ldx     #f_mcru
sc_set  stx     mverb
sc_x    lda     mdmg
        rts

* Flash: everything's colour A for a moment. (Flash0 keeps X)
RED     equ     $24
Flash0  pshs    x
        bsr     Flash
        puls    x
        rts
Flash   ldx     #$FFB0
fl_lp   sta     ,x+
        cmpx    #$FFC0
        blo     fl_lp
        jsr     WaitV
        jsr     WaitV
        jsr     WaitV
        jmp     Pal

* Shake: the screen
Shake   lda     #6
        sta     cnt
sk_lp   jsr     WaitV
        lda     cnt
        anda    #1
        ldb     #20             a row
        mul
        stb     $FF9E
        dec     cnt
        bne     sk_lp
        rts

ft_run  ldx     #f_stuk
        lda     mkind           you can't run from a dragon
        cmpa    #DRAGON
        beq     ft_caut
        lda     #20
        jsr     Rnd
        cmpa    prun
        blo     ft_away
ft_caut clr     pdmg
        lda     #FXGRAS
        sta     fsnd
        ldx     #f_stuk
        stx     fmsg
        jmp     ft_mon
ft_away lda     #FXWHOO
        jsr     Sfx
        jsr     Clean
        jsr     Line1
        ldx     #f_away
        jsr     PutStr
        clr     fres
        jmp     ft_wait

ft_win  clr     mhp
        ldx     #FKILL
        jsr     CallF
        lda     #1
        sta     fres
        lda     #FXCHIM
        jsr     Sfx
        ldy     mdef
        jsr     Rand
        anda    5,y
        adda    4,y
        sta     mgold
        tfr     a,b
        clra
        addd    gold
        jsr     Cap
        std     gold
        ldb     6,y             experience
        clra
        addd    xp
        jsr     XCap
        std     xp
        clr     newlev
        lda     level
        sta     oldlev
fw_lev  lda     level           enough for a new level, or more?
        cmpa    #MAXLEV
        bhs     fw_say
        ldx     #xptab-2
        lsla
        leax    a,x
        ldd     xp
        cmpd    ,x
        blo     fw_say
        inc     level
        inc     newlev
        bsr     Better
        bra     fw_lev
fw_say  jsr     Clean
        jsr     Line1
        ldx     #f_win
        jsr     PutStr
        jsr     MName
        ldx     #f_bang
        jsr     PutStr
        jsr     Line2
        ldx     #f_find
        jsr     PutStr
        clra
        ldb     mgold
        jsr     PutNum
        ldx     #f_gold
        jsr     PutStr
        jsr     ft_wait
        jsr     Loot
        tst     newlev
        beq     fw_x
        lda     #FXCHIM
        jsr     Sfx
        jsr     Clean
        jsr     Line1
        ldx     #f_lev
        jsr     PutStr
        clra
        ldb     level
        jsr     PutNum
        ldx     #f_lev2
        jsr     PutStr
        jsr     ft_wait
fw_pt   lda     oldlev          each even level is a point for a stat
        cmpa    level
        bhs     fw_x
        inc     oldlev
        bita    #1
        beq     fw_pt
        bsr     Raise
        bra     fw_pt
fw_x    rts

* Better: something's gone up. If you've more health for it, you have it
* now
Better  lda     hpmax
        pshs    a
        jsr     Recalc
        lda     hpmax
        suba    ,s+
        adda    hp
        sta     hp
        rts

* Raise: choose a stat to go up by one
Raise   lda     #MENUY
        ldb     #MSGY-2
        jsr     Wipe
        jsr     Clean
        jsr     Line1
        ldx     #f_rais
        jsr     PutStr
        clr     titem
rs_lp   lda     titem           1 STR n ...
        clr     tscol
        cmpa    #3
        blo     rs_1
        suba    #3
        ldb     #18
        stb     tscol
rs_1    ldb     #10
        mul
        addb    #MENUY
        tfr     b,a
        jsr     TextY
        lda     #$CC
        sta     tclr
        lda     tscol
        adda    #8
        sta     tcol
        lda     titem
        adda    #$31
        jsr     PutCh
        inc     tcol
        inc     tcol
        lda     titem
        ldb     #4
        mul
        ldx     #stnam
        abx
        jsr     PutStr
        inc     tcol
        ldx     #stats
        ldb     titem
        abx
        clra
        ldb     ,x
        jsr     PutNum
        inc     titem
        lda     titem
        cmpa    #6
        blo     rs_lp
rs_key  jsr     TnKey
        cmpa    #6
        bhs     rs_key
        ldx     #stats
        leax    a,x
        lda     ,x
        cmpa    #MAXST
        bhs     rs_key
        inc     ,x
        lda     #FXCHIM
        jsr     Sfx
        jmp     Better

* Loot: one time in 5, it had something. The dragon always does
Loot    lda     mkind
        cmpa    #DRAGON
        beq     lo_1
        bhi     lo_x
        lda     #5
        ldb     dngr
        beq     lo_0
        lda     #2              (1 in 2, in a dangerous place)
lo_0    jsr     Rnd
        tsta
        bne     lo_x
lo_1    jsr     Rand
        anda    #3
        ldb     mkind
        lslb
        lslb
        pshs    b
        adda    ,s+
        ldx     #drops
        lda     a,x
        beq     lo_x
        sta     tid
        jsr     Clean
        jsr     Line1
        ldx     #f_had
        jsr     PutStr
        lda     tid
        jsr     ItemX
        ldx     ,x
        jsr     PutStr
        lda     tid
        jsr     Give
        pshs    a
        jsr     Line2
        puls    a
        ldx     #f_on
        tsta
        beq     lo_say
        ldx     #f_pack
        deca
        beq     lo_say
        ldx     #f_full
lo_say  jsr     PutStr
        lda     #FXCHIM
        jsr     Sfx
        jmp     ft_wait
lo_x    rts

ft_wait lda     #MENUY          "press space" in place of the menu
        ldb     #MSGY-2
        jsr     Wipe
        ldx     #t_fgo
        jsr     PutList
        jmp     SpcKey

ft_dead lda     #2
        sta     fres
        jsr     Turn
        jsr     ft_wait
        ldd     gold            you lose half your gold, and wake at
        lsra                    home next morning
        rorb
        std     gold
        lda     hpmax
        sta     hp
        clr     hunger
        jsr     Morning
        jsr     Clean
        jsr     Line1
        ldx     #f_dead
        jsr     PutStr
        jsr     Line2
        ldx     #f_wake
        jsr     PutStr
        ldx     towntab+2
        jsr     PutStr
        ldx     #f_half
        jsr     PutStr
        bra     ft_wait

t_fmen  fcb     MENUY,8,$CC
        fcc     "1  ATTACK"
        fcb     0,MENUY+10,8,$CC
        fcc     "2  DRINK A POTION"
        fcb     0,MENUY+20,8,$CC
        fcc     "3  RUN AWAY"
        fcb     0,MENUY+30,8,$CC
        fcc     "4  CAST A SPELL"
        fcb     0,255
t_fgo   fcb     MENUY,8,$CC
        fcc     "PRESS SPACE"
        fcb     0,255
f_facd  fcc     "YOU FACE THE "
        fcb     0
f_lev   fcc     "YOU ARE NOW LEVEL "
        fcb     0
f_lev2  fcc     "! YOU FEEL STRONG."
        fcb     0
f_face  fcc     "YOU FACE A "
        fcb     0
f_bang  fcc     "!"
        fcb     0
f_hp    fcc     " HP "
        fcb     0
f_miss  fcc     "YOU MISS."
        fcb     0
f_crit  fcc     "CRITICAL HIT FOR "
        fcb     0
f_rais  fcc     "WHICH WILL YOU IMPROVE?"
        fcb     0
f_had   fcc     "IT HAD A TREASURE: "
        fcb     0
f_on    fcc     "YOU PUT IT ON."
        fcb     0
f_pack  fcc     "IT'S IN YOUR PACK."
        fcb     0
f_full  fcc     "BUT YOUR PACK IS FULL."
        fcb     0
f_hit   fcc     "YOU HIT FOR "
        fcb     0
f_dot   fcc     "."
        fcb     0
f_pot   fcc     "YOU DRINK A POTION."
        fcb     0
f_none  fcc     "YOU HAVE NO POTIONS."
        fcb     0
f_the   fcc     "THE "
        fcb     0
f_mmis  fcc     " MISSES YOU."
        fcb     0
f_heal  fcc     "YOUR WOUNDS HEAL."
        fcb     0
f_fire  fcc     "YOUR FIREBALL HITS FOR "
        fcb     0
f_frz   fcc     "YOU CAST FREEZE."
        fcb     0
f_ice   fcc     " IS FROZEN."
        fcb     0
f_mfir  fcc     " BREATHES FIRE FOR "
        fcb     0
f_mpoi  fcc     " POISONS YOU FOR "
        fcb     0
f_mrob  fcc     " ROBS YOU, AND HITS FOR "
        fcb     0
f_mcru  fcc     " CRUSHES YOU FOR "
        fcb     0
f_mhit  fcc     " HITS YOU FOR "
        fcb     0
f_stuk  fcc     "YOU CAN'T GET AWAY!"
        fcb     0
f_away  fcc     "YOU GET AWAY!"
        fcb     0
f_win   fcc     "YOU DEFEAT THE "
        fcb     0
f_find  fcc     "YOU FIND "
        fcb     0
f_gold  fcc     " GOLD."
        fcb     0
f_dead  fcc     "YOU ARE CARRIED FROM THE FIELD."
        fcb     0
f_wake  fcc     "YOU WAKE IN "
        fcb     0
f_half  fcc     ", POORER."
        fcb     0


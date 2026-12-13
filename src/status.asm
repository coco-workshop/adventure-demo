********************************************************************
* Status bar: the bottom BARH rows of the screen. The GIME scrolls
* the whole screen, so the bar is only there while we stand still:
* it's drawn over the map, and what was under it is put back before
* the next move. Nothing here runs while we're walking.
********************************************************************
BARH    equ     10              rows: line, gap, 7 of text, gap
BARPG   equ     $36             8K page for its work space...
BARSV   equ     $C000           ...the map under it
BARBUF  equ     $C640           ...and the bar, drawn as 160-byte rows
BARWT   equ     10              frames standing still before it shows
MSGWT   equ     240             and a message stays, if you stand still

BarOn   lda     #BARPG
        sta     $FFA6
        ldx     #BARBUF         grey line along the top, then black
        ldd     #$BBBB
bn_ln   std     ,x++
        cmpx    #BARBUF+STRIDE
        blo     bn_ln
        ldd     #0
bn_cl   std     ,x++
        cmpx    #BARBUF+BARH*STRIDE
        blo     bn_cl

        lda     #1              where we are
        sta     tcol
        lda     #$CC            (white)
        sta     tclr
        ldd     #BARBUF+2*STRIDE
        std     tbase
        ldx     barmsg
        beq     bn_nomg
        jsr     PutStr
        lda     barfood
        beq     bn_mg
        deca
        beq     bn_fd
        inc     tcol            (or health)
        ldx     #s_hp
        jsr     PutStr
        clra
        ldb     hp
        jsr     PutNum
        bra     bn_mg
bn_fd   ldx     #s_food
        jsr     PutStr
        clra
        ldb     rations
        jsr     PutNum
bn_mg   jmp     bn_put
bn_nomg ldd     pcol
        jsr     HexAt
        cmpa    #T_TOWN
        lbeq    bn_twn
        cmpa    #T_CAVE
        beq     bn_cav
        ldx     #s_strv         (the terrain, unless you're hungry)
        ldb     hunger
        cmpb    #STARVE
        bhs     bn_nam
        ldx     #s_hung
        cmpb    #HUNGRY
        bhs     bn_nam
        lsla
        ldx     #nametab
        ldx     a,x
bn_nam  jsr     PutStr
        lda     hraw            somewhere dangerous: a red skull
        bita    #$40
        beq     bn_clk
        inc     tcol
        lda     #$DD
        sta     tclr
        lda     #'#             (# is a skull, in our font)
        jsr     PutCh
        lda     #$CC
        sta     tclr
bn_clk  jsr     PutClock
        bra     bn_wl
bn_cav  jsr     DungNam
        bra     bn_in
bn_twn  jsr     TownNam         a town: its name, and how to go in
bn_in   jsr     PutStr
        lda     #14
        sta     tcol
        ldx     #s_ent
        jsr     PutStr
bn_wl   jsr     PutWlth

bn_put  ldd     vrow            put it on the screen
        addd    #LINES-BARH
        std     bary
        jsr     MapRow
        ldb     camx+1
        std     bara
        std     tmp
        ldx     #BARSV
        ldu     #BARBUF
        jsr     WaitV
bn_st   ldy     tmp             strips 2 bytes wide, as for the player
        lda     #BARH
        sta     cnt
bn_row  ldd     ,y
        std     ,x++            save the map
        ldd     ,u
        std     ,y
        leau    STRIDE,u
        leay    256,y
        dec     cnt
        bne     bn_row
        leau    0-1598,u        back to the top, 2 bytes on
        ldd     tmp
        addb    #2              (wraps at 256, as the screen does)
        std     tmp
        cmpx    #BARSV+BARH*STRIDE
        blo     bn_st
        lda     #1
        sta     baron
        rts

BarOff  clr     barcnt
        clr     barfood
        ldx     #0
        stx     barmsg
        tst     baron
        beq     bf_x
        clr     baron
        lda     #BARPG
        sta     $FFA6
        ldd     bary
        jsr     MapRow
        ldd     bara
        std     tmp
        ldx     #BARSV
bf_st   ldy     tmp
        lda     #BARH
        sta     cnt
bf_row  ldd     ,x++
        std     ,y
        leay    256,y
        dec     cnt
        bne     bf_row
        ldd     tmp
        addb    #2
        std     tmp
        cmpx    #BARSV+BARH*STRIDE
        blo     bf_st
bf_x    rts

* PutClock, PutWlth: the day and hour; health and gold
PutClock
        lda     #14             DAY n
        sta     tcol
        ldx     #s_day
        jsr     PutStr
        ldd     day
        jsr     PutNum
        lda     #23             hour, as 8AM
        sta     tcol
        clra
        ldb     hour
        cmpb    #12
        blo     bn_am
        subb    #12
bn_am   tstb
        bne     bn_hr
        ldb     #12
bn_hr   jsr     PutNum
        ldx     #s_am
        lda     hour
        cmpa    #12
        blo     bn_ap
        ldx     #s_pm
bn_ap   jmp     PutStr
PutWlth
        lda     #30             HP n/n
        sta     tcol
        ldx     #s_hp
        jsr     PutStr
        clra
        ldb     hp
        jsr     PutNum
        lda     #$2F            /
        jsr     PutCh
        clra
        ldb     hpmax
        jsr     PutNum
        lda     #44             GOLD n
        sta     tcol
        ldx     #s_gold
        jsr     PutStr
        ldd     gold
        jmp     PutNum

* PutStr: the string at X, ending in 0, at text column tcol
PutStr  lda     ,x+
        beq     ps_x
        pshs    x
        jsr     PutCh
        puls    x
        bra     PutStr
ps_x    rts

* PutNum: D, 0 to 9999
PutNum  std     num
        clr     numz            no leading zeros
        ldx     #1000
        bsr     pn_dig
        ldx     #100
        bsr     pn_dig
        ldx     #10
        bsr     pn_dig
        lda     num+1
        bra     pn_out
pn_dig  stx     numd
        lda     #255
        sta     numc
        ldd     num
pn_sub  inc     numc
        std     num
        subd    numd
        bcc     pn_sub
        lda     numc
        bne     pn_nz
        tst     numz
        beq     ps_x
pn_nz   inc     numz
pn_out  adda    #$30

* PutCh: character A at tcol, which moves on
PutCh   clrb                    find its place in the font
        cmpa    #32
        beq     pc_got
        tfr     a,b
        subb    #64             letters ($41 up) are 1 to 26
        bhi     pc_got
        addb    #43             digits ($30 up) are 27 to 36
        cmpa    #$30
        blo     pc_pun
        cmpa    #$39
        bls     pc_got
pc_pun  ldx     #punct          then punctuation
        ldb     #36
pc_pl   incb
        cmpa    ,x+
        bne     pc_pl
pc_got  lda     #7
        mul
        addd    #font
        tfr     d,u
        lda     tcol
        inc     tcol
        ldb     #3
        mul
        addd    tbase
        tfr     d,x
        ldy     #spread
        lda     #7
        sta     cnt
pc_row  lda     ,u              left four pixels
        lsra
        lsra
        anda    #$1E
        ldd     a,y
        anda    tclr
        andb    tclr
        std     ,x
        lda     ,u+             right two
        anda    #6
        lsla
        lsla
        lda     a,y
        anda    tclr
        sta     2,x
        leax    STRIDE,x
        dec     cnt
        bne     pc_row
        rts

* four font pixels -> four screen ones, to be ANDed with the colour
spread  fdb     $0000,$000F,$00F0,$00FF,$0F00,$0F0F,$0FF0,$0FFF
        fdb     $F000,$F00F,$F0F0,$F0FF,$FF00,$FF0F,$FFF0,$FFFF
s_ent   fcc     "HIT SPACE"
        fcb     0
s_pots  fcc     "POTIONS "
        fcb     0
s_food  fcc     " FOOD "
        fcb     0
s_hung  fcc     "HUNGRY"
        fcb     0
* AskGold: string X, number D, then " GOLD? Y OR N", and YesNo
AskGold pshs    d
        jsr     PutStr
        puls    d
        jsr     PutNum
        ldx     #s_gyn
        jsr     PutStr
* YesNo: wait for Y or N, and for it to be let go. Z set for Y
YesNo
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
s_gyn   fcc     " GOLD? Y OR N"
        fcb     0
s_strv  fcc     "STARVING"
        fcb     0
* experience needed for level 2, 3...
xptab   fdb     10,25,45,75,115,165,225,300,400
        fdb     510,640,800,1000,1250,1550,1850,2250,2700,3300
s_day   fcc     "DAY "
        fcb     0
s_am    fcc     "AM"
        fcb     0
s_pm    fcc     "PM"
        fcb     0
s_hp    fcc     "HP "
        fcb     0
s_gold  fcc     "GOLD "
        fcb     0

* PassTime: time taken to cross the terrain just stepped onto
PassTime lda    under           in dungeons, an hour every 4 steps
        beq     pt_up
        inc     dstep
        lda     dstep
        anda    #3
        bne     pt_r
pt_up   lda     terr
        ldx     #passtab
        lda     a,x
        ldb     hraw            a road's quick
        bitb    #$10
        beq     pt_nr
        lda     #1
pt_nr   tsta
        bne     pt_ln
        lda     #2              (by boat)
pt_ln   bsr     AddHrs
        lda     hunger          starving: each step hurts, though it
        cmpa    #STARVE         won't kill you
        blo     pt_r
        lda     hp
        cmpa    #2
        blo     pt_r
        dec     hp
pt_r    rts

* AddHrs: A hours go by, up to 24
AddHrs  pshs    a
        adda    hunger
        bcc     pt_h
        lda     #255
pt_h    sta     hunger
        puls    a
        adda    hour
        cmpa    #24
        blo     pt_x
        suba    #24
        ldx     day
        leax    1,x
        stx     day
pt_x    sta     hour
        rts

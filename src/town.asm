********************************************************************
* Towns. This and the monsters are loaded at $6000, in 8K page $3B.
* The town screen is drawn
* at $8000-$FCFF, on four pages of the map's screen memory that are
* nowhere near the view: they get redrawn if we ever walk there.
********************************************************************
        org     $6000
TSCR    equ     $8000
TITLEY  equ     112             text rows: town's name,
MENUY   equ     126             menu (4 lines, 10 apart),
MSGY    equ     171             message (2 lines),
STATY   equ     192             stats

* prices
P_INN   equ     5
P_POT   equ     10
P_SWD   equ     40
P_SHD   equ     30

* TownFind: X = towntab entry for the player's hex
TownFind ldx    #towntab
        ldd     pcol
tf_lp   cmpd    ,x
        beq     tf_x
        leax    6,x
        bra     tf_lp
tf_x    rts

* TnPage: find four pages for a screen, and map them
TnPage  clrb
        ldx     camy
        cmpx    #768
        bhs     tn_pg
        ldb     #$2C
tn_pg   stb     tpage
        ldx     #$FFA4
tn_map  stb     ,x+
        incb
        cmpx    #$FFA8
        blo     tn_map
        rts

* TnShow: show that screen. TnLeave: back to the map
TnShow  jsr     WaitV
        lda     tpage
        lsla
        lsla
        clrb
        std     $FF9D
        clr     $FF9F
        rts
TnLeave lda     #$3F
        sta     $FFA7
        jsr     Show
tn_up   jsr     WaitV           (let go of the key first, or SPACE
        jsr     TnScan          would bring us straight back)
        bpl     tn_up
        rts

* Morning: on to 8 AM
Morning lda     hour
        cmpa    #8
        blo     mn_8
        ldx     day
        leax    1,x
        stx     day
mn_8    lda     #8
        sta     hour
        rts

TownIn  jsr     TnPage
        ldu     #townpic        unpack the picture
        ldx     #TSCR
tp_lp   ldb     ,u+
        beq     tp_done
        bmi     tp_lit
        subb    #64
        bhi     tp_cpy
        addb    #64
        lda     ,u+
tp_run  sta     ,x+
        decb
        bne     tp_run
        bra     tp_lp
tp_cpy  lda     0-STRIDE,x      same as the row above
        sta     ,x+
        decb
        bne     tp_cpy
        bra     tp_lp
tp_lit  andb    #$7F
tp_l2   lda     ,u+
        sta     ,x+
        decb
        bne     tp_l2
        bra     tp_lp
tp_done lda     #TOWNH          black below it
        ldb     #LINES
        jsr     Wipe
        ldx     #t_wel          WELCOME TO ...
        jsr     PutList
        jsr     TownFind
        ldx     2,x
        jsr     PutStr
        ldx     #t_menu
        jsr     PutList
        ldx     #t_none
        jsr     Say
        jsr     TnShow

* --- the town's menu ----------------------------------------------
tn_key  jsr     TnKey
        tsta
        beq     tn_rest
        deca
        beq     tn_shop
        deca
        beq     tn_talk
        jmp     TnLeave

tn_rest ldd     #P_INN
        jsr     Pay
        bcs     tn_poor
        lda     hpmax
        sta     hp
        jsr     Morning
        ldx     #t_rest
        bra     tn_good
tn_talk ldx     #t_talk
        jsr     Say
        jsr     TownFind
        ldx     4,x
        jsr     PutStr
        jmp     tn_key
tn_poor ldx     #t_poor
        jsr     Bad
        jmp     tn_key
tn_good bsr     Good
        jmp     tn_key

tn_shop ldx     #t_shop
        ldu     #t_look
        jsr     Menu
sh_key  jsr     TnKey
        tsta
        beq     sh_pot
        deca
        beq     sh_swd
        deca
        beq     sh_shd
        ldx     #t_menu         back to the street
        ldu     #t_none
        jsr     Menu
        jmp     tn_key
sh_pot  lda     potions
        cmpa    #9
        bhs     sh_full
        ldd     #P_POT
        jsr     Pay
        bcs     sh_poor
        inc     potions
        bra     sh_ok
sh_swd  lda     sword
        bne     sh_have
        ldd     #P_SWD
        jsr     Pay
        bcs     sh_poor
        inc     sword
        bra     sh_ok
sh_shd  lda     shield
        bne     sh_have
        ldd     #P_SHD
        jsr     Pay
        bcs     sh_poor
        inc     shield
sh_ok   ldx     #t_sold
        jsr     Good
        bra     sh_key
sh_full ldx     #t_full
        bra     sh_no
sh_have ldx     #t_have
        bra     sh_no
sh_poor ldx     #t_poor
sh_no   bsr     Bad
        bra     sh_key

* Good, Bad: message X with a chime or a thud. Say: just the message.
Good    lda     #FXCHIM
        bra     gb_x
Bad     lda     #FXTHUD
gb_x    pshs    x
        jsr     Sfx
        puls    x
Say     pshs    x
        jsr     WaitV
        lda     #MSGY-2
        ldb     #LINES
        jsr     Wipe
        lda     #STATY          stats along the bottom
        jsr     TextY
        lda     #$CC
        sta     tclr
        lda     #1
        sta     tcol
        ldx     #t_pots
        jsr     PutStr
        clra
        ldb     potions
        jsr     PutNum
        jsr     PutClock
        jsr     PutWlth
        puls    x
        jmp     PutList

* Menu: menu X, message U
Menu    pshs    x,u
        jsr     WaitV
        lda     #MENUY
        ldb     #MSGY-2
        jsr     Wipe
        puls    x
        jsr     PutList
        puls    x
        jmp     Say

* Pay: D gold. Carry set, and nothing taken, if we haven't got it
Pay     std     num
        ldd     gold
        subd    num
        bcs     pay_x
        std     gold            (leaves the carry clear)
pay_x   rts

* Wipe: black from pixel row A up to row B. Fill: colour wclr
Wipe    clr     wclr
        clr     wclr+1
Fill    pshs    b
        ldb     #STRIDE
        mul
        addd    #TSCR
        tfr     d,x
        puls    a
        ldb     #STRIDE
        mul
        addd    #TSCR
        std     tmp
        ldd     wclr
wp_lp   std     ,x++
        cmpx    tmp
        blo     wp_lp
        rts

* TextY: text goes at pixel row A
TextY   ldb     #STRIDE
        mul
        addd    #TSCR
        std     tbase
        rts

* PutList: X -> row, column, colour, string, 0; ... ; 255
PutList lda     ,x+
        cmpa    #255
        beq     pl_x
        jsr     TextY
        lda     ,x+
        sta     tcol
        lda     ,x+
        sta     tclr
        jsr     PutStr
        jmp     PutList
pl_x    rts

* TnKey: wait for all keys up, then for 1-4 or SPACE. A = 0-3; SPACE is 3
TnKey   jsr     WaitV
        jsr     TnScan
        bpl     TnKey
tk_dn   jsr     WaitV
        jsr     TnScan
        bmi     tk_dn
        rts
TnScan  ldd     #$FD00
ts_lp   pshs    d
        jsr     KeyCol
        anda    #$10            the number keys are all in this row
        puls    d
        bne     ts_got
        lsla                    next column: FD FB F7 EF
        inca
        incb
        cmpb    #4
        blo     ts_lp
        lda     #$7F
        jsr     KeyCol
        ldb     #3
        anda    #8
        bne     ts_got
        ldb     #255
ts_got  tfr     b,a
        tsta
        rts

t_wel   fcb     TITLEY,9,$EE
        fcc     "WELCOME TO "
        fcb     0,255
t_menu  fcb     MENUY,6,$CC
        fcc     "1  REST AT THE INN, 5 GOLD"
        fcb     0,MENUY+10,6,$CC
        fcc     "2  VISIT THE SHOP"
        fcb     0,MENUY+20,6,$CC
        fcc     "3  TALK TO THE TOWNSFOLK"
        fcb     0,MENUY+30,6,$CC
        fcc     "4  LEAVE TOWN"
        fcb     0,255
t_shop  fcb     MENUY,6,$CC
        fcc     "1  HEALING POTION, 10 GOLD"
        fcb     0,MENUY+10,6,$CC
        fcc     "2  SWORD, 40 GOLD"
        fcb     0,MENUY+20,6,$CC
        fcc     "3  SHIELD, 30 GOLD"
        fcb     0,MENUY+30,6,$CC
        fcc     "4  BACK TO THE STREET"
        fcb     0,255
t_none  fcb     255
t_look  fcb     MSGY,1,$77
        fcc     "WHAT CAN I GET YOU, TRAVELER?"
        fcb     0,255
t_rest  fcb     MSGY,1,$77
        fcc     "YOU SLEEP WELL, AND WAKE REFRESHED."
        fcb     0,255
t_talk  fcb     MSGY,1,$77
        fcc     "AN OLD FARMER SAYS:"
        fcb     0,MSGY+10,1,$77,0,255
t_poor  fcb     MSGY,1,$77
        fcc     "YOU CAN'T AFFORD THAT."
        fcb     0,255
t_sold  fcb     MSGY,1,$77
        fcc     "A FINE CHOICE. SAFE TRAVELS!"
        fcb     0,255
t_full  fcb     MSGY,1,$77
        fcc     "YOU CAN'T CARRY ANY MORE."
        fcb     0,255
t_have  fcb     MSGY,1,$77
        fcc     "YOU ALREADY HAVE ONE."
        fcb     0,255
t_pots  fcc     "POTIONS "
        fcb     0

        include towndat.asm

********************************************************************
* Towns, the cave, and the beginning and end of the quest
********************************************************************
TITLEY  equ     112             text rows: town's name,
MENUY   equ     126             menu (4 lines, 10 apart),
MSGY    equ     171             message (2 lines),
STATY   equ     192             stats
P_INN   equ     5               price of a night at the inn

* TownFind: X = towntab entry for the player's hex
TownFind ldx    #towntab
        ldd     pcol
tf_lp   cmpd    ,x
        beq     tf_x
        leax    7,x
        bra     tf_lp
tf_x    rts

* DrawPic: picture A, and black below it
DrawPic pshs    a
        ldb     #3
        mul
        addd    #pictab
        tfr     d,x
        lda     ,x
        sta     picbk
        ldu     1,x
        ldx     #TSCR
        jsr     BankUnp
        lda     #TOWNH
        ldb     #LINES
        jsr     Wipe
        puls    a
        sta     anpic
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

* --- a town -------------------------------------------------------
TownIn  clr     merch
        lda     #1
        jsr     SetTune
        jsr     TnPage
tn_agn  jsr     TownFind
        lda     6,x             what sort it is
        sta     ttype
        jsr     DrawPic
        jsr     TownFind
        cmpx    #towntab        home, with the Sunstone?
        bne     tn_in
        lda     quest
        cmpa    #7              or victory?
        beq     tn_tale
        cmpa    #3
        bne     tn_in
        jsr     Ending
        bra     tn_in
tn_tale ldx     #GTALE
        jsr     CallG
        jmp     tn_agn
tn_in   ldx     #t_wel          WELCOME TO ...
        jsr     PutList
        jsr     TownFind
        ldx     2,x
        jsr     PutStr
        ldx     #t_menu
        jsr     PutList
        jsr     Ships
        ldx     #t_none
        jsr     Say
        jsr     TnShow

tn_key  jsr     TnKey
        tsta
        beq     tn_rest
        deca
        lbeq    tn_shop
        deca
        lbeq    tn_talk
        deca
        beq     tn_x            4 or SPACE: leave
        cmpa    #1
        beq     tn_sail
        cmpa    #5
        bne     tn_key
tn_x    rts

* a ship to another land, from harbours
Ships   lda     ttype
        cmpa    #1
        bne     tn_x
        ldx     #t_ship
        jmp     PutList
tn_sail lda     ttype
        cmpa    #1
        bne     tn_key
        ldx     #t_sail
        jsr     Say
        jsr     TnKey
        cmpa    #NLAND-1
        bhs     ts_no
        ldx     #dests
        lda     a,x
        sta     titem
        ldd     #FARE
        jsr     Pay
        bcs     tn_poor
        lda     titem
        inca
        sta     sail
        ldx     #t_sea
        jsr     Say
        rts
ts_no   ldx     #t_none
        jsr     Say
        jmp     tn_key

tn_rest ldd     #P_INN
        jsr     Pay
        bcs     tn_poor
        lda     hpmax
        sta     hp
        lda     mpmax
        sta     mp
        clr     hunger          (with supper)
        jsr     Morning
        ldx     #t_rest
        jsr     Good
        jmp     tn_key
tn_poor ldx     #t_poor
        jsr     Bad
        jmp     tn_key

* the shop: seven things, depending on the sort of town
tn_shop jsr     Wares
        ldx     #t_look
        jsr     Say
        jmp     sh_key

Wares   jsr     WaitV           what's for sale
        lda     #MENUY
        ldb     #MSGY-2
        jsr     Wipe
        clr     titem
        lda     #1
        sta     tscol
        lda     #MENUY
        sta     tsrow
sh_lst  lda     tsrow
        jsr     TextY
        lda     #$CC
        sta     tclr
        lda     tscol
        sta     tcol
        lda     titem
        adda    #$31
        jsr     PutCh
        inc     tcol
        jsr     Goods
        jsr     ItemX
        ldx     ,x
        jsr     PutStr
        lda     tscol           (prices line up on the right)
        adda    #21
        ldx     tprice
        cmpx    #10
        blo     sh_pr
        deca
        cmpx    #100
        blo     sh_pr
        deca
sh_pr   sta     tcol
        lda     #$EE
        sta     tclr
        ldd     tprice
        jsr     PutNum
        lda     tsrow
        adda    #10
        sta     tsrow
        inc     titem
        lda     titem
        cmpa    #7
        beq     sh_end
        cmpa    #4              second column
        bne     sh_lst
        lda     #28
        sta     tscol
        lda     #MENUY
        sta     tsrow
        bra     sh_lst
sh_end  ldx     #t_back
        jmp     PutList

sh_key  jsr     TnKey
        cmpa    #8
        bne     sh_1
        tst     merch
        bne     sh_out
        ldx     #t_menu         back to the street
        ldu     #t_none
        jsr     Menu
        jsr     Ships
        jmp     tn_key
sh_1    cmpa    #7
        bne     sh_buy
        ldx     #ESELL          sell something
        jsr     CallE
        tst     merch
        lbne    mc_agn
        jmp     tn_agn
sh_out  rts
sh_buy  sta     titem
        jsr     Goods
        ldd     gold
        cmpd    tprice
        lblo    sh_poor
        jsr     Say0            sure?
        lda     #MSGY
        jsr     TextY
        lda     #1
        sta     tcol
        lda     #$77
        sta     tclr
        ldx     #t_buy1
        jsr     PutStr
        lda     tid
        jsr     ItemX
        ldx     ,x
        jsr     PutStr
        ldx     #t_buy2
        ldd     tprice
        jsr     AskGold
        beq     sh_yes
        jsr     Say0
        jmp     sh_key
sh_yes  jsr     Goods
        cmpa    #I_POT
        bne     sh_2
        lda     potions
        cmpa    #NPOT
        bhs     sh_full
        bsr     sh_pay
        bcs     sh_poor
        inc     potions
        bra     sh_ok
sh_2    cmpa    #I_BOAT
        bne     sh_5
        ldx     #t_have
        tst     boat
        bne     sh_no
        bsr     sh_pay
        bcs     sh_poor
        inc     boat
        ldx     #t_boat
        bra     sh_good
sh_5    cmpa    #I_RAT
        bne     sh_4
        lda     rations
        cmpa    #MAXRAT
        bhs     sh_full
        bsr     sh_pay
        bcs     sh_poor
        inc     rations
        ldx     #t_rats
        jsr     Good
        clra
        ldb     rations
        jsr     PutNum
        jmp     sh_key
sh_4    bsr     sh_pay
        bcs     sh_poor
        lda     tid
        jsr     Give
        tsta
        bne     sh_3
        jsr     Wares           (wearing it may change the prices)
        ldx     #t_on
        bra     sh_good
sh_3    ldx     #t_pack
        deca
        beq     sh_good
        ldd     gold            no room: have it back
        addd    tprice
        std     gold
sh_full ldx     #t_full
sh_no   jsr     Bad
        jmp     sh_key
sh_ok   ldx     #t_sold
sh_good jsr     Good
        jmp     sh_key
sh_pay  ldd     tprice
        jmp     Pay
sh_poor ldx     #t_poor
        bra     sh_no

* --- Merch: a travelling merchant
Merch   lda     #1
        sta     merch
        lda     #3
        sta     ttype
mc_agn  jsr     TnPage
        jsr     Outdoor
        ldu     #merart
        ldx     #TSCR+18*STRIDE+96
        jsr     Big
        ldx     #t_mer
        jsr     PutList
        jsr     Wares
        ldx     #t_look
        jsr     Say
        jsr     TnShow
        jmp     sh_key

* Goods: A, tid = the shop's thing titem; tprice = its price, which is
* 5% off (or on) for each point CHA is worth
Goods   lda     ttype
        lsla
        ldb     prow
        andb    #1
        pshs    b
        adda    ,s+
        ldb     #7
        mul
        addb    titem
        ldx     #shops
        abx
        lda     ,x
        sta     tid
        jsr     ItemX
        ldb     3,x
        lda     #20
        suba    smod+5
        mul
        ldx     #0              over 20
gd_div  subd    #20
        bcs     gd_x
        leax    1,x
        bra     gd_div
gd_x    stx     tprice
        lda     tid
        rts

* talking. Home and the warden's town have to do with the quest
tn_talk jsr     TownFind
        cmpx    #towntab
        beq     tk_home
        cmpx    #towntab+7*WARDEN
        beq     tk_ward
tk_rum  ldx     #FTALK          a side quest, perhaps
        jsr     CallF
        tsta
        beq     tk_old
        ldx     #t_none
        jsr     Say
        ldx     #FSAY
        jsr     CallF
        jmp     tn_key
tk_old  ldx     #t_talk
        jsr     Say
        jsr     TownFind
        ldx     4,x
        jsr     PutStr
        jmp     tn_key
tk_home lda     quest
        cmpa    #4
        blo     tk_h1
        ldx     #GTALE
        jsr     CallG
        tsta
        lbne    tn_agn
        ldx     #q_hail
        bra     tk_say
tk_h1
        ldx     #q_hcav
        cmpa    #2
        beq     tk_say
        lda     #1
        sta     quest
        ldx     #q_home
        bra     tk_say
tk_ward tst     land            (in other lands, it's the port)
        beq     tk_w1
        ldx     #GTALE
        jsr     CallG
        tsta
        lbne    tn_agn
        bra     tk_rum
tk_w1   lda     quest
        cmpa    #3
        bhs     tk_rum
        ldx     #q_wcav
        cmpa    #2
        beq     tk_say
        lda     #2              the key! and the cave is put on the map
        sta     quest
        sta     qmark
        ldx     #q_key
        jsr     Good
        jmp     tn_key
tk_say  jsr     Say
        jmp     tn_key

* --- the beginning, the cave and the end --------------------------
Intro   jsr     TnPage
        clra
        jsr     DrawPic
        ldx     #t_intr
        jsr     PutList
        jsr     TnShow
        lda     #255            at dusk: no smoke, a purple sky and dark
        sta     anpic           grass
        ldd     #5*256+2
        sta     $FFB1
        sta     $FFB2
        sta     $FFB3
        sta     $FFB6
        stb     $FFB5
        jmp     SpcKey

Ending  lda     #4
        sta     quest
        ldx     #t_end
        jsr     PutList
        lda     #156
        jsr     TextY
        lda     #1
        sta     tcol
        ldx     #t_end2         YOU DID IT IN n DAYS, AT LEVEL n
        jsr     PutStr
        ldd     day
        jsr     PutNum
        ldx     #t_end3
        jsr     PutStr
        clra
        ldb     level
        jsr     PutNum
        ldx     #t_end4
        jsr     PutStr
        jsr     TnShow
        lda     #FXCHIM
        jsr     Sfx
        jsr     SpcKey
        lda     #TOWNH
        ldb     #LINES
        jmp     Wipe

CaveIn  jsr     TnPage
        clr     fres
        jsr     Dark
        ldx     #t_lock
        lda     quest
        cmpa    #2
        blo     cv_say
        beq     cv_figh
        ldx     #t_mt
        bra     cv_say
cv_figh ldx     #t_wake
        bsr     cv_say
        lda     #7              the dragon
        sta     mkind
        jsr     Battle
        lda     fres
        cmpa    #1
        bne     cv_x
        lda     #3              it's dead
        sta     quest
        jsr     Dark
        lda     #FXCHIM
        jsr     Sfx
        ldx     #t_sun
cv_say  pshs    x
        jsr     Say0
        puls    x
        jsr     PutList
        jsr     TnShow
        jmp     SpcKey
cv_x    rts

* Dark: the inside of the cave
Dark    ldd     #0
        std     wclr
        clra
        ldb     #64
        jsr     Fill
        ldd     #$AAAA
        std     wclr
        lda     #64
        ldb     #TOWNH
        jsr     Fill
        lda     #TOWNH
        ldb     #LINES
        jsr     Wipe
        ldu     #sprdat
        ldx     #TSCR+18*STRIDE+32
        jmp     Big
Say0    ldx     #t_none
        jmp     Say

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
        ldx     #s_pots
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

t_wel   fcb     TITLEY,16,$EE
        fcc     "WELCOME TO "
        fcb     0,255
t_menu  fcb     MENUY,8,$CC
        fcc     "1  REST AT THE INN, 5 GOLD"
        fcb     0,MENUY+10,8,$CC
        fcc     "2  VISIT THE SHOP"
        fcb     0,MENUY+20,8,$CC
        fcc     "3  TALK TO THE TOWNSFOLK"
        fcb     0,MENUY+30,8,$CC
        fcc     "4  LEAVE TOWN"
        fcb     0,255
t_ship  fcb     MENUY+30,28,$CC
        fcc     "5  TAKE A SHIP"
        fcb     0,255
t_sea   fcb     MSGY,1,$77
        fcc     "YOU SET SAIL! TWO DAYS LATER..."
        fcb     0,255
t_back  fcb     MENUY+30,28,$CC
        fcc     "8 SELL THINGS"
        fcb     0,255
t_rats  fcb     MSGY,1,$77
        fcc     "SOLD! RATIONS YOU HAVE: "
        fcb     0,255
t_on    fcb     MSGY,1,$77
        fcc     "SOLD! YOU PUT IT ON."
        fcb     0,255
t_pack  fcb     MSGY,1,$77
        fcc     "SOLD! IT'S IN YOUR PACK. WHEN YOU LEAVE TOWN, PRESS"
        fcb     0,MSGY+10,1,$77
        fcc     "I TO PUT IT ON."
        fcb     0,255
t_none  fcb     255
t_mer   fcb     TITLEY,6,$EE
        fcc     "YOU MEET A TRAVELING MERCHANT"
        fcb     0,255
t_have  fcb     MSGY,1,$77
        fcc     "YOU ALREADY HAVE ONE."
        fcb     0,255
t_boat  fcb     MSGY,1,$77
        fcc     "A FINE CRAFT! UNFOLD IT BY THE WATER, AND SAIL"
        fcb     0,MSGY+10,1,$77
        fcc     "WHERE YOU LIKE."
        fcb     0,255
t_look  fcb     MSGY,1,$77
        fcc     "WHAT CAN I GET YOU? SPACE: LEAVE"
        fcb     0,255
t_rest  fcb     MSGY,1,$77
        fcc     "YOU SLEEP WELL, AND WAKE REFRESHED."
        fcb     0,255
t_talk  fcb     MSGY,1,$77
        fcc     "AN OLD FARMER SAYS:"
        fcb     0,MSGY+10,1,$77,0,255
t_buy1  fcc     "BUY "
        fcb     0
t_buy2  fcc     " FOR "
        fcb     0
t_poor  fcb     MSGY,1,$77
        fcc     "YOU CAN'T AFFORD THAT."
        fcb     0,255
t_sold  fcb     MSGY,1,$77
        fcc     "A FINE CHOICE. SAFE TRAVELS!"
        fcb     0,255
t_full  fcb     MSGY,1,$77
        fcc     "YOU CAN'T CARRY ANY MORE."
        fcb     0,255
t_intr  fcb     112,20,$EE
        fcc     "THE LONG DUSK"
        fcb     0,124,1,$CC
        fcc     "ONCE, THE SUN NEVER ROSE. THE OLD FOLK CALL THAT"
        fcb     0,134,1,$CC
        fcc     "TIME THE LONG DUSK. THEN THE SUNSTONE WAS LIT, AND"
        fcb     0,144,1,$CC
        fcc     "THERE WAS DAY. NOW A DRAGON HAS STOLEN IT. THE"
        fcb     0,154,1,$CC
        fcc     "SHADOWS ARE GROWING, AND MONSTERS ROAM THE LAND."
        fcb     0,172,1,$CC
        fcc     "MILLBROOK NEEDS A HERO, WHILE THERE IS LIGHT."
        fcb     0,188,1,$77
        fcc     "PRESS SPACE"
        fcb     0,188,46,$77
        fcc     "V0.21.1"
        fcb     0,255
t_end   fcb     112,16,$EE
        fcc     "THE SUNSTONE IS HOME!"
        fcb     0,126,1,$CC
        fcc     "BELLS RING OUT ACROSS THE ISLAND. THE MONSTERS"
        fcb     0,136,1,$CC
        fcc     "SLINK AWAY INTO THE DARK, AND YOUR NAME WILL BE"
        fcb     0,146,1,$CC
        fcc     "SUNG FOREVER."
        fcb     0,181,1,$77
        fcc     "BUT THE ELDER LOOKS WORRIED. PRESS SPACE."
        fcb     0,255
t_end2  fcc     "YOU DID IT IN "
        fcb     0
t_end3  fcc     " DAYS, AT LEVEL "
        fcb     0
t_end4  fcc     "."
        fcb     0
t_lock  fcb     MSGY-30,1,$77
        fcc     "AN IRON DOOR BARS THE CAVE."
        fcb     0,MSGY-20,1,$77
        fcc     "IT'S LOCKED. SOMEONE MUST HAVE A KEY."
        fcb     0,MSGY,1,$CC
        fcc     "PRESS SPACE"
        fcb     0,255
t_mt    fcb     MSGY-30,1,$77
        fcc     "THE CAVE IS EMPTY NOW."
        fcb     0,MSGY,1,$CC
        fcc     "PRESS SPACE"
        fcb     0,255
t_wake  fcb     MSGY-30,1,$77
        fcc     "THERE, ON A HEAP OF GOLD, IN THE DARK, A DRAGON"
        fcb     0,MSGY-20,1,$77
        fcc     "OPENS ITS EYES..."
        fcb     0,MSGY,1,$CC
        fcc     "PRESS SPACE"
        fcb     0,255
t_sun   fcb     MSGY-30,1,$77
        fcc     "IT FALLS. THE SUNSTONE IS YOURS!"
        fcb     0,MSGY-20,1,$77
        fcc     "TAKE IT HOME TO MILLBROOK."
        fcb     0,MSGY,1,$CC
        fcc     "PRESS SPACE"
        fcb     0,255

********************************************************************
* Towns, the cave, and the beginning and end of the quest
********************************************************************
TSCR    equ     $8000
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

* TnPage: find four pages for a screen, and map them: the first four,
* unless the view (or its twin past the seam) is near either end of
* the buffer; then four in the middle
TnPage  clrb
        ldx     vrow
        cmpx    #300
        blo     tn_mid
        cmpx    #900
        bls     tn_pg
tn_mid  ldb     #$12
tn_pg   stb     tpage
        ldx     #$FFA4
tn_map  stb     ,x+
        incb
        cmpx    #$FFA8
        blo     tn_map
        rts

* TnShow: show that screen
TnShow  jsr     WaitV
        lda     tpage
        lsla
        lsla
        clrb
        std     $FF9D
        clr     $FF9F
        rts

* DrawPic: picture A, and black below it
DrawPic ldb     #3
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
        jmp     Wipe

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
TownIn  jsr     TnPage
        jsr     TownFind
        lda     6,x             what sort it is
        sta     ttype
        jsr     DrawPic
        jsr     TownFind
        cmpx    #towntab        home, with the Sunstone?
        bne     tn_in
        lda     quest
        cmpa    #3
        bne     tn_in
        jsr     Ending
tn_in   ldx     #t_wel          WELCOME TO ...
        jsr     PutList
        jsr     TownFind
        ldx     2,x
        jsr     PutStr
        ldx     #t_menu
        jsr     PutList
        ldx     #t_none
        jsr     Say
        jsr     TnShow

tn_key  jsr     TnKey
        tsta
        beq     tn_rest
        deca
        beq     tn_shop
        deca
        lbeq    tn_talk
        rts

tn_rest ldd     #P_INN
        jsr     Pay
        bcs     tn_poor
        lda     hpmax
        sta     hp
        jsr     Morning
        ldx     #t_rest
        jsr     Good
        bra     tn_key
tn_poor ldx     #t_poor
        jsr     Bad
        bra     tn_key

* the shop: three things, depending on the sort of town
tn_shop jsr     WaitV
        lda     #MENUY
        ldb     #MSGY-2
        jsr     Wipe
        clr     titem
sh_lst  lda     titem
        ldb     #10
        mul
        addb    #MENUY
        tfr     b,a
        jsr     TextY
        lda     #6
        sta     tcol
        lda     #$CC
        sta     tclr
        lda     titem
        adda    #$31
        jsr     PutCh
        lda     #9
        sta     tcol
        jsr     Item
        ldx     ,y
        jsr     PutStr
        ldx     #t_com
        jsr     PutStr
        ldd     tprice
        jsr     PutNum
        ldx     #t_gld
        jsr     PutStr
        inc     titem
        lda     titem
        cmpa    #3
        blo     sh_lst
        ldx     #t_back
        jsr     PutList
        ldx     #t_look
        jsr     Say
sh_key  jsr     TnKey
        cmpa    #3
        bne     sh_buy
        ldx     #t_menu         back to the street
        ldu     #t_none
        jsr     Menu
        jmp     tn_key
sh_buy  sta     titem
        jsr     Item
        lda     tid
        bne     sh_1
        lda     potions         a potion
        cmpa    #9
        bhs     sh_full
        bsr     sh_pay
        bcs     sh_poor
        inc     potions
        bra     sh_ok
sh_1    cmpa    #3
        bhs     sh_3
        ldx     #sword          1 sword, 2 axe
        bra     sh_2
sh_3    ldx     #shield         3 shield, 4 mail
        suba    #3
        leax    a,x
        lda     #1
sh_2    cmpa    ,x              got one, or better?
        bls     sh_have
        pshs    a,x
        bsr     sh_pay
        puls    a,x             (carry survives)
        bcs     sh_poor
        sta     ,x
sh_ok   ldx     #t_sold
        jsr     Good
        bra     sh_key
sh_full ldx     #t_full
        bra     sh_no
sh_have ldx     #t_have
sh_no   jsr     Bad
        bra     sh_key
sh_pay  ldd     tprice
        jmp     Pay
sh_poor ldx     #t_poor
        bra     sh_no

* Item: Y = the shop's item titem; tid = which it is; tprice
Item    lda     ttype
        ldb     #3
        mul
        addb    titem
        ldx     #shops
        abx
        lda     ,x
        sta     tid
        ldb     #4
        mul
        addd    #itab
        tfr     d,y
        ldx     2,y
        stx     tprice
        rts
shops   fcb     0,1,3           village: potion, sword, shield
        fcb     0,2,3           harbour: potion, axe, shield
        fcb     0,2,4           hill fort: potion, axe, mail
itab    fdb     i_pot,10
        fdb     i_swd,40
        fdb     i_axe,120
        fdb     i_shd,30
        fdb     i_mail,100
i_pot   fcc     "HEALING POTION"
        fcb     0
i_swd   fcc     "SWORD"
        fcb     0
i_axe   fcc     "BATTLE AXE"
        fcb     0
i_shd   fcc     "SHIELD"
        fcb     0
i_mail  fcc     "CHAIN MAIL"
        fcb     0

* talking. Home and the warden's town have to do with the quest
tn_talk jsr     TownFind
        cmpx    #towntab
        beq     tk_home
        cmpx    #towntab+7*WARDEN
        beq     tk_ward
tk_rum  ldx     #t_talk
        jsr     Say
        jsr     TownFind
        ldx     4,x
        jsr     PutStr
        jmp     tn_key
tk_home ldx     #q_hail
        lda     quest
        cmpa    #4
        beq     tk_say
        ldx     #q_hcav
        cmpa    #2
        beq     tk_say
        lda     #1
        sta     quest
        ldx     #q_home
        bra     tk_say
tk_ward lda     quest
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

* SpcKey: wait for SPACE (4 will do)
SpcKey  jsr     TnKey
        cmpa    #3
        bne     SpcKey
        rts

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
t_back  fcb     MENUY+30,6,$CC
        fcc     "4  BACK TO THE STREET"
        fcb     0,255
t_com   fcc     ", "
        fcb     0
t_gld   fcc     " GOLD"
        fcb     0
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
t_intr  fcb     112,14,$EE
        fcc     "THE SUNSTONE"
        fcb     0,126,1,$CC
        fcc     "FOR A HUNDRED YEARS THE SUNSTONE KEPT"
        fcb     0,136,1,$CC
        fcc     "THIS ISLAND SAFE. NOW A DRAGON HAS"
        fcb     0,146,1,$CC
        fcc     "STOLEN IT, AND MONSTERS ROAM THE LAND."
        fcb     0,161,1,$CC
        fcc     "THE FOLK OF MILLBROOK NEED A HERO."
        fcb     0,181,1,$77
        fcc     "PRESS SPACE TO BEGIN."
        fcb     0,255
t_end   fcb     112,10,$EE
        fcc     "THE SUNSTONE IS HOME!"
        fcb     0,126,1,$CC
        fcc     "BELLS RING OUT ACROSS THE ISLAND. THE"
        fcb     0,136,1,$CC
        fcc     "MONSTERS SLINK AWAY INTO THE DARK, AND"
        fcb     0,146,1,$CC
        fcc     "YOUR NAME WILL BE SUNG FOREVER."
        fcb     0,181,1,$77
        fcc     "THE END. PRESS SPACE TO PLAY ON."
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
        fcc     "THE IRON KEY TURNS. IN THE DARKNESS,"
        fcb     0,MSGY-20,1,$77
        fcc     "A DRAGON OPENS ITS EYES..."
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

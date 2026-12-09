********************************************************************
* Living off the land: C camps, F eats, and H hunts or forages. ? helps
********************************************************************
HUNTHRS equ     4               hours it takes

CampKey lda     #$FE            X
        jsr     KeyCol
        anda    #8
        lbne    GoLook
        lda     #$FB            J
        jsr     KeyCol
        anda    #2
        lbne    GoJour
        lda     #$7F            ?
        jsr     KeyCol
        anda    #$20
        lbne    GoHelp
        lda     #$DE            F1 or ENTER
        jsr     KeyCol
        anda    #$40
        bne     GoMenu
        lda     #$FE            H
        jsr     KeyCol
        anda    #2
        lbne    Hunt
        lda     #$FF            the joystick button looks like a whole
        jsr     KeyCol          row of keys, these two among them
        bita    #1
        bne     ck_x
        lda     #$BF            F
        jsr     KeyCol
        anda    #1
        bne     EatKey
        lda     #$FB            B
        jsr     KeyCol
        anda    #1
        lbne    BookGo
        lda     #$F7            C
        jsr     KeyCol
        anda    #1
        bne     CampGo
ck_x    rts

GoMenu  jsr     BarOff
        ldx     #FMENU
        jsr     CallF
        pshs    a
        jsr     Leave
        puls    a
        tsta
        lbeq    SavGame
        deca
        lbeq    LodGame
        deca
        lbeq    GoHelp
        deca
        lbeq    GoJour
        rts

EatKey  jsr     Eat
        ldx     #s_ate
        tsta
        beq     MsgFood
        ldx     #s_nofd
        deca
        lbeq    MsgUp
        ldx     #s_nohg
MsgUp   jsr     Msg             message X, and wait for the key to be
        jmp     KeyUp           let go
MsgFood pshs    x               the same, with how much food there is
        jsr     BarOff
        puls    x
        inc     barfood
        stx     barmsg
        jsr     BarOn
        jmp     KeyUp

CampGo  jsr     Wild
        ldx     #s_inn
        bcs     MsgUp
        lda     terr2
        cmpa    #2
        blo     MsgUp
        ldx     #s_ask
        jsr     Ask
        bne     cg_no
        jsr     PickMon
        stb     mkind           what might find us
        jsr     BarOff
        ldx     #BCAMP
        jsr     CallB
        bra     cg_end
cg_no   jmp     BarOff

* Ambush: fight whatever lives here
Ambush  jsr     PickMon
        tfr     b,a
Amb2    sta     mkind
        jsr     BarOff
        ldx     #BBATTLE
        jsr     CallB
cg_end  lda     fres
        cmpa    #2
        lbeq    GoHome
        jmp     Leave

* Wild: A, terr2 = the terrain here. Carry set if it's a town or the cave
Wild    ldd     pcol
        jsr     HexAt
        sta     terr2
        ldx     #finds
        ldb     a,x
        cmpb    #1              (those have 0)
        rts

* Hunt: 4 hours, and once in each place. It depends on the terrain and
* your WIS. 1 time in 8, something hunts you
Hunt    bsr     Wild
        ldx     #s_not
        bcs     MsgUp
        incb
        lbeq    MsgUp
        ldx     #s_over
        ldd     pcol
        cmpd    hunted
        lbeq    MsgUp
        std     hunted
        lda     #HUNTHRS
        jsr     AddHrs
        lda     terr2           (nothing hunts you at sea)
        cmpa    #2
        blo     hu_try
        lda     #8
        jsr     Rnd
        tsta
        beq     hu_bad
hu_try  lda     #20
        jsr     Rnd
        adda    smod+4
        bmi     hu_none
        ldx     #finds
        ldb     terr2
        abx
        suba    ,x
        blo     hu_none
        ldb     #1              done well: 2 days' food
        cmpa    #7
        blo     hu_1
        incb
hu_1    addb    rations
        cmpb    #MAXRAT
        bls     hu_2
        ldb     #MAXRAT
hu_2    stb     rations
        lda     #FXCHIM
        jsr     Sfx
        ldx     #findtab
        lda     terr2
        lsla
        ldx     a,x
        jmp     MsgFood
hu_none lda     #FXGRAS
        jsr     Sfx
        ldx     #s_find
        jmp     MsgUp
hu_bad  ldx     #s_hunt
        jsr     Msg
        lda     #FXTHUD
        jsr     Sfx
        lda     #75
        sta     cnt
hu_wt   jsr     WaitV
        dec     cnt
        bne     hu_wt
        jmp     Ambush

* on each terrain: what you need of 20, and what you find. The order's
* the tiles' (see gengfx.py): water, shallows, sand, grass, forest,
* hills, mountains, town, cave; rock, dungeon and chest. (You can camp
* where it's 255, but not hunt)
finds   fcb     7,7,10,9,6,10,15,0,0,0,255,255,255,0
findtab fdb     s_fish,s_fish,s_clam,s_rab,s_nuts,s_goat,s_bird,0,0
s_fish  fcc     "YOU CATCH SOME FISH."
        fcb     0
s_clam  fcc     "YOU DIG UP SOME CLAMS."
        fcb     0
s_rab   fcc     "YOU SNARE A RABBIT."
        fcb     0
s_nuts  fcc     "YOU PICK NUTS AND BERRIES."
        fcb     0
s_goat  fcc     "YOU BRING DOWN A GOAT."
        fcb     0
s_bird  fcc     "YOU CATCH A BIRD."
        fcb     0
s_find  fcc     "YOU HUNT, BUT FIND NOTHING."
        fcb     0
s_over  fcc     "THERE'S NO MORE FOOD HERE. MOVE ON."
        fcb     0
s_not   fcc     "THERE'S NO HUNTING HERE."
        fcb     0
s_hunt  fcc     "SOMETHING IS HUNTING YOU!"
        fcb     0
s_ate   fcc     "YOU EAT A MEAL."
        fcb     0
s_nofd  fcc     "YOU HAVE NO FOOD. TRY H TO HUNT."
        fcb     0
s_nohg  fcc     "YOU'RE NOT HUNGRY."
        fcb     0
s_inn   fcc     "YOU CAN'T CAMP HERE."
        fcb     0
s_ask   fcc     "CAMP HERE FOR 8 HOURS? Y OR N"
        fcb     0

********************************************************************
* Music player. Everything here must fit in the page $0E00-$0EFF,
* which is the direct page, for speed.
*
* A GIME timer FIRQ plays one sample about 4000 times a second: two
* voices, each a wave table stepped through by a 16-bit phase, plus
* a sound effect if there is one. Every
* SNDTCK samples it also moves the tune on. Only A and B are used
* for a sample, and the stack is always valid, so the rest of the
* program needn't know about it.
********************************************************************
WAVES   equ     $5000           wave tables: 2 voices x 8 volumes x 256

* a voice: (the offsets are used in vtick)
voice1  fdb     0               0  phase step
        fdb     tunebuf         2  place in the tune
        fcb     1               4  ticks left in this note
        fcb     0               5  volume now, 0-7
        fcb     1               6  ticks to next fade step
        fcb     3               7  ticks per fade step
        fcb     2               8  volume it fades (or swells) to
        fcb     WAVES/256       9  wave tables, high byte
        fdb     spg1            10 where to put the one wanted
        fdb     tunebuf         12 loop point
        fcb     4               14 volume at the start of a note
voice2  fdb     0
        fdb     tunebuf
        fcb     1,0,1,3,1,WAVES/256+8
        fdb     spg2
        fdb     tunebuf
        fcb     3
sph1    fdb     0               phases
sph2    fdb     0
ssv     fdb     0               saved D
spg1    fcb     WAVES/256       wave table wanted for each voice
spg2    fcb     WAVES/256+8
smix    fcb     0
stick   fcb     1
sndrun  fcb     0               timer running?
muson   fcb     1               music on?
sfxlen  fcb     0               ticks of effect left

Firq    std     <ssv
        lda     $FF93           acknowledge the timer
        ldd     <sph1
        addd    <voice1
        std     <sph1
        sta     <sf1+2
        bcc     sf1           once a cycle, as the wave crosses zero,
        lda     <sf1+1        bring the volume a step nearer to what's
        cmpa    <spg1          wanted: a sudden change makes a pop
        beq     sf1
        bhi     sd1
        inca
        inca
sd1     deca
        sta     <sf1+1
sf1     lda     WAVES           (both address bytes are patched)
        sta     <smix
        ldd     <sph2
        addd    <voice2
        std     <sph2
        sta     <sf2+2
        bcc     sf2           once a cycle, as the wave crosses zero,
        lda     <sf2+1        bring the volume a step nearer to what's
        cmpa    <spg2          wanted: a sudden change makes a pop
        beq     sf2
        bhi     sd2
        inca
        inca
sd2     deca
        sta     <sf2+1
sf2     lda     WAVES+$800
        adda    <smix
sgate   bra     sg1             (BRN while an effect is playing)
sfxp    adda    $FFFF           its next sample (address patched)
        inc     <sfxp+2
        bne     sg1
        inc     <sfxp+1
sg1     sta     $FF20
        dec     <stick
        beq     stk
        ldd     <ssv
        rti

stk     lda     #SNDTCK         a tick: move the tune on
        sta     <stick
        pshs    x,y
        lda     <muson
        beq     stnm
        ldx     #voice1
        bsr     vtick
        ldx     #voice2
        bsr     vtick
stnm    lda     <sfxlen         effect playing?
        beq     stx1
        deca
        sta     <sfxlen
        bne     stx1
        lda     #$20            it's over
        sta     <sgate
        lda     <muson          nothing else to play: stop the timer
        bne     stx1
        sta     <sndrun
        sta     $FF93
stx1    puls    x,y
        ldd     <ssv
        rti

vtick   dec     4,x
        beq     vnext
        dec     6,x             same note: fade a little, or swell?
        bne     vx
        lda     7,x
        sta     6,x
        lda     5,x
        cmpa    8,x
        beq     vx
        bhi     vdown
        adda    #2
vdown   deca
        bra     vset
vnext   ldy     2,x             next note
vn1     lda     ,y+
        cmpa    #255
        bne     vn2
        ldy     12,x
        bra     vn1
vn2     ldb     ,y+
        stb     4,x
        sty     2,x
        lsla                    (up to 254 notes: A-128 is
        eora    #$80             the offset from notes+128)
        ldy     #notes+128
        ldd     a,y
        beq     vrest           a rest: fade to nothing (A = 0)
        std     ,x
        lda     7,x
        sta     6,x
        lda     14,x
vset    sta     5,x
        adda    9,x
        ldy     10,x
        sta     ,y
vx      rts
vrest   sta     6,x             (and no swelling back for 255 ticks)
        bra     vset
sndend  rmb     1

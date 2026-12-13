********************************************************************
* Music player. Everything here must fit in the page $0E00-$0EFF,
* which is the direct page, for speed.
*
* A GIME timer FIRQ plays one sample about 4000 times a second: two
* voices, each a wave table stepped through by a 16-bit phase, plus
* a sound effect if there is one. Phases and steps are kept in the
* instructions' own operands (an idea from Simon Jonassen's DIPOLE).
* The tune's moved on 60 times a second by Tick, from the GIME's
* vertical border IRQ. Only A and B are used for a sample, and the
* stack is always valid, so the rest of the program needn't know.
********************************************************************
WAVES   equ     $5000           wave tables: 2 voices x 8 volumes x 256

* a voice: (the offsets are used in vtick)
voice1  fdb     sa1+1           0  where its phase step goes
        fdb     tunebuf         2  place in the tune
        fcb     1               4  ticks left in this note
        fcb     0               5  volume now, 0-7
        fcb     1               6  ticks to next fade step
        fcb     6               7  ticks per fade step
        fcb     3               8  volume it fades to
        fcb     WAVES/256       9  wave tables, high byte
        fdb     spg1            10 where to put the one wanted
        fdb     tunebuf         12 loop point
        fcb     7               14 volume at the start of a note
voice2  fdb     sa2+1
        fdb     tunebuf
        fcb     1,0,1,5,1,WAVES/256+8
        fdb     spg2
        fdb     tunebuf
        fcb     5
ssv     fdb     0               saved D
spg1    fcb     WAVES/256       wave table wanted for each voice
spg2    fcb     WAVES/256+8
sndrun  fcb     0               timer running?
muson   fcb     1               music on?
mplay   fcb     0               and playing? (see MusSet)
sfxlen  fcb     0               ticks of effect left

Firq    std     <ssv
        lda     $FF93           acknowledge the timer
sv1     ldd     #0              voice 1's phase (kept in the operand),
sa1     addd    #0               plus its step (vnext puts it there)
        std     <sv1+1
        sta     <sf1+2
        bcc     sv2           once a cycle, as the wave crosses zero,
        lda     <sf1+1        bring the volume a step nearer to what's
        cmpa    <spg1          wanted: a sudden change makes a pop
        beq     sv2
        bhi     sd1
        inca
        inca
sd1     deca
        sta     <sf1+1
sv2     ldd     #0              voice 2, the same
sa2     addd    #0
        std     <sv2+1
        sta     <sf2+2
        bcc     sf2
        lda     <sf2+1
        cmpa    <spg2
        beq     sf2
        bhi     sd2
        inca
        inca
sd2     deca
        sta     <sf2+1
sf2     lda     WAVES+$800      the two waves, added (all four address
sf1     adda    WAVES            bytes are patched)
sgate   bra     sg1             (BRN while an effect is playing)
sfxp    adda    $FFFF           its next sample (address patched)
        inc     <sfxp+2
        bne     sg1
        inc     <sfxp+1
sg1     sta     $FF20
        ldd     <ssv
        rti

* Tick: 60 times a second (from Irq, in sndinit.asm): move the tune
* and any effect on
Tick    lda     <mplay
        beq     tk_nm
        ldx     #voice1
        bsr     vtick
        ldx     #voice2
        bsr     vtick
tk_nm   lda     <sfxlen         effect playing?
        beq     tk_x
        deca
        sta     <sfxlen
        bne     tk_x
        lda     #$20            it's over
        sta     <sgate
        lda     <mplay          nothing else to play: stop the timer
        bne     tk_x
        sta     <sndrun
        sta     $FF93
tk_x    rts

vtick   dec     4,x
        beq     vnext
        dec     6,x             same note: fade a little?
        bne     vx
        lda     7,x
        sta     6,x
        lda     5,x
        cmpa    8,x
        bls     vx
        deca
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
        lsla
        ldy     #notes
        ldd     a,y
        beq     vset            a rest: fade to nothing (A = 0)
        ldy     ,x              (the step goes in the player's addd)
        std     ,y
        lda     7,x
        sta     6,x
        lda     14,x
vset    sta     5,x
        adda    9,x
        ldy     10,x
        sta     ,y
vx      rts
sndend  rmb     1

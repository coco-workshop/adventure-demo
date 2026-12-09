# SPDX-License-Identifier: GPL-3.0-or-later
"""Generate src/music.asm (for the main program) and src/tunes.asm (for bank F): five tunes (the first is different in each land) for two voices.
Outdoors it's "Greensleeves" (traditional); the ones for towns, dungeons, camps and battles are our own.
Melody: "NOTE:eighths ..."; accompaniment comes from a chord per half bar, or notes."""
import os,math
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VOLUME=16                        # music loudness, 1-48
EIGHTH=18                        # player ticks (about 1/60 s) per eighth note: the tempo (of Greensleeves)
PERIOD=895; RATE=3579545/(PERIOD+1)  # timer count between samples; samples a second
SPT=round(RATE/60)               # samples per tick
A_="C5:2 D5:1 E5:1.5 F5:.5 E5:1  D5:2 B4:1 G4:1.5 A4:.5 B4:1  C5:2 A4:1 A4:1.5 G#4:.5 A4:1  B4:2 G#4:1 E4:2 A4:1 "\
   "C5:2 D5:1 E5:1.5 F5:.5 E5:1  D5:2 B4:1 G4:1.5 A4:.5 B4:1  C5:1.5 B4:.5 A4:1 G#4:1.5 F#4:.5 G#4:1 "
B_="G5:3 G5:1.5 F#5:.5 E5:1  D5:2 B4:1 G4:1.5 A4:.5 B4:1  C5:2 A4:1 A4:1.5 G#4:.5 A4:1  B4:2 G#4:1 E4:3 "\
   "G5:3 G5:1.5 F#5:.5 E5:1  D5:2 B4:1 G4:1.5 A4:.5 B4:1  C5:1.5 B4:.5 A4:1 G#4:1.5 F#4:.5 G#4:1 "
PICK="A4:3 R:2 A4:1 "; HOLD="A4:4 R:2 "
MEL="A4:1 | "+A_+PICK+A_+HOLD+B_+HOLD+B_+PICK
CA="Am Am G G F F E E Am Am G G Am E Am Am".split(); CB="C C G G F F E E C C G G Am E Am Am".split()
CH={'Am':'A2 E3 A3 C4','G':'G2 D3 G3 B3','F':'F2 C3 F3 A3','E':'E2 B2 E3 G#3','C':'C3 G3 C4 E4'}
def bass(chords,style):
    o=[]
    for i,c in enumerate(chords):
        n=CH[c].split()
        if style==0: o+=[(x,1) for x in([n[0],n[1],n[2]] if i%2==0 or chords[i-1]!=c else [n[3],n[2],n[1]])]   # rippling
        else: o+=[(n[0],2),(n[1],1)] if i%2==0 or chords[i-1]!=c else [(n[3],2),(n[1],1)]                      # rocking
    return o
BASS=[('R',1),None]+bass(CA,0)+bass(CA,1)+bass(CB,0)+bass(CB,1)
# a jig, for towns
TOWN="G4:2 B4:1 D5:2 B4:1  C5:1 B4:1 A4:1 B4:2 G4:1  A4:2 C5:1 E5:2 C5:1  D5:1 C5:1 B4:1 A4:2 D4:1 "\
     "G4:2 B4:1 D5:2 B4:1  C5:1 B4:1 A4:1 B4:2 G4:1  A4:1 B4:1 C5:1 B4:1 A4:1 F#4:1  G4:3 G4:2 D5:1 "\
     "E5:2 C5:1 G5:2 E5:1  D5:2 B4:1 D5:2 B4:1  C5:2 A4:1 C5:1 D5:1 E5:1  D5:1 B4:1 G4:1 A4:2 D5:1 "\
     "E5:2 C5:1 G5:2 E5:1  D5:2 B4:1 G4:2 B4:1  A4:1 B4:1 C5:1 B4:1 A4:1 F#4:1  G4:3 G4:2 R:1 "
CT="G G C G Am Am G D G G C G Am D G G C C G G Am Am G D C C G G Am D G G".split()
CH['D']='D3 A3 D4 F#4'
TBASS=bass(CT,1)
# something lurking, for dungeons: a slow tune over a heartbeat
DUNG="A4:4 G#4:2  A4:6  R:6  F4:4 E4:2  D#4:3 E4:3  R:6  C5:4 B4:2  A#4:4 A4:2  G#4:6  R:3 E4:3  F4:4 D#4:2  E4:6  R:6  A4:3 C5:3  B4:3 D#4:3  E4:4 R:2"
DBASS=[x for n in "A2 A2 A2 F2 F2 E2 A2 A#2 E2 E2 F2 E2 A2 A2 B2 E2".split() for x in((n,1),('R',1),(n,1),('R',3))]
# a lullaby, for camping under the stars
CAMP="E5:4 D5:2  C5:6  A4:3 C5:3  G4:6  E5:4 D5:2  C5:4 E5:2  D5:3 C5:3  D5:6  F5:4 E5:2  E5:6  C5:3 D5:3  B4:6  A4:4 C5:2  G4:4 E4:2  A4:3 B4:3  C5:6"
CC="C C Am Am F F C C C C Am Am F F G G F F C C Am Am G G F F C C F G C C".split()
# a battle
BATTLE="E4:1 G4:1 B4:1 E5:1 D5:1 B4:1 G4:1 B4:1  C5:2 B4:1 A4:1 G4:2 F#4:2  E4:1 G4:1 B4:1 E5:1 F#5:1 E5:1 D5:1 B4:1  C5:1 D5:1 C5:1 B4:1 A4:4 "\
       "A4:1 C5:1 E5:1 C5:1 B4:1 G4:1 E4:1 G4:1  F#4:2 A4:2 D#5:2 B4:2  E5:1 D5:1 C5:1 B4:1 A4:1 G4:1 F#4:1 D#4:1  E4:4 E4:1 R:1 B4:2"
BBASS=[(n,1) for a,b in (('E2','E3'),('C3','C4'),('E2','E3'),('A2','A3'),('A2','A3'),('B2','B3'),('E2','E3'),('E2','E3')) for n in (a,a,b,a)*2]
# the desert, outdoors
SANDS="E4:3 F4:1 G#4:2 A4:2  B4:3 A4:1 G#4:2 F4:2  G#4:3 F4:1 E4:4  R:2 E4:1 F4:1 G#4:2 B4:2  C5:3 B4:1 A4:2 G#4:2  A4:3 G#4:1 F4:2 E4:2  F4:1 G#4:1 A4:1 G#4:1 F4:2 D4:2  E4:6 R:2"
SBASS=[x for a,b,c in (('E2','B2','E3'),)*4+(('A2','E3','A3'),)*2+(('F2','C3','F3'),('E2','B2','E3')) for x in ((a,2),(b,1),(c,1),(a,2),(b,2))]
# the Frozen North
NORTH="B4:4 D5:2  F#5:4 E5:2  D5:3 C#5:3  B4:6  G4:4 B4:2  D5:4 C#5:2  B4:3 A4:3  F#4:6  B4:4 D5:2  F#5:4 G5:2  F#5:3 E5:3  D5:6  E5:4 D5:2  C#5:4 A4:2  B4:6  R:6"
NBASS=[x for a,b,c in (('B2','F#3','B3'),)*4+(('G2','D3','G3'),)*2+(('F#2','C#3','F#3'),)*2+(('B2','F#3','B3'),)*4+(('E2','B2','E3'),('F#2','C#3','F#3'),('B2','F#3','B3'),('B2','F#3','B3')) for x in ((a,2),(b,2),(c,2))]
# the Ashlands
ASH="E4:3 R:1 E4:1 F4:1 E4:2  A#4:4 A4:4  E4:3 R:1 E4:1 F4:1 G4:2  F4:4 E4:4  A4:3 R:1 A4:1 A#4:1 A4:2  D#5:4 D5:4  C5:2 A#4:2 A4:2 F4:2  E4:6 R:2"
ABASS=[x for n in "E2 E2 E2 F2 A2 A#2 F2 E2".split() for x in ((n,1),(n,1),('R',2),(n,1),(n,1),('R',2))]
# and the Shadow Realm
REALM="E4:4 F4:2 E4:2  R:4 D#4:4  E4:4 G4:2 F#4:2  F4:4 E4:4  A4:4 A#4:2 A4:2  R:4 G#4:4  A4:4 C5:2 B4:2  A#4:4 A4:4"
RBASS=[x for n in 'E2 E2 E2 E2 A2 A2 A2 A2'.split() for x in ((n,4),('R',4))]
def midi(n): return 'C C# D D# E F F# G G# A A# B'.split().index(n[:-1])+12*(int(n[-1])+1)
def wave(h): 
    w=[sum(a*math.sin(2*math.pi*(k+1)*i/64+p) for k,(a,p) in enumerate(h)) for i in range(64)]; m=max(map(abs,w)); return [round(VOLUME*v/m) for v in w]
def fcb(b): return ''.join('        fcb     '+','.join(str(v) for v in b[i:i+16])+'\n' for i in range(0,len(b),16))
import lands
def parse(t): return [None if x=='|' else (x.split(':')[0],float(x.split(':')[1])) for x in t.split()]
def tunes(): return [(parse(MEL),BASS,EIGHTH),([None]+parse(TOWN),[None]+TBASS,10),([None]+parse(DUNG),[None]+DBASS,24),([None]+parse(CAMP),[None]+bass(CC,0),20),([None]+parse(BATTLE),[None]+BBASS,10),*OUTDOORS()]
def OUTDOORS(): return [([None]+parse(SANDS),[None]+SBASS,13),([None]+parse(NORTH),[None]+NBASS,16),([None]+parse(ASH),[None]+ABASS,13),([None]+parse(REALM),[None]+RBASS,26)]
def main():
    T=tunes()
    for m,b,_ in T: tot=[sum(e[1] for e in v[v.index(None)+1:]) for v in(m,b)]; assert tot[0]==tot[1],tot
    used=sorted({midi(e[0]) for m,b,_ in T for v in(m,b) for e in v if e and e[0]!='R'}); ix={m:i+1 for i,m in enumerate(used)}
    inc=[0]+[round(440*2**((m-69)/12)*65536/RATE) for m in used]
    o='* Generated by tools/genmusic.py\nSNDPER  equ     %d             timer count between samples\nSNDTCK  equ     %d              samples per player tick\n* phase steps: rest, then each note used\nnotes\n'%(PERIOD,SPT)
    o+=''.join('        fdb     %d\n'%v for v in inc)
    f='* Generated by tools/genmusic.py\n* tunes: where, how long, and offsets: first voice\'s loop point, the\n* second voice, and its loop point\ntunes\n'; d=''; big=0; rows=[]; byts=[]; data=[]
    for k,(m,b,e8) in enumerate(T):
        off=[]; by=[]
        for v in(m,b):
            st=len(by)
            for e in v:
                if e is None: lp=len(by); continue
                n=round(e[1]*e8); assert n<256; by+=[0 if e[0]=='R' else ix[midi(e[0])],n]
            by.append(255); off+=[st,lp]
        byts.append(by); rows.append('        fdb     tune%d,%d,%d,%d,%d\n'%(k if k<5 else 0,len(by),off[1],off[2],off[3])); big=max(big,len(by))
    o5=[0,5,6,7,8]; z=max(len(byts[k]) for k in o5); k=o5[lands.LAND]; rows[0]=rows[k]; byts[0]=byts[k]+[0]*(z-len(byts[k]))    # the one for outdoors depends on the land
    f+=''.join(rows[:5]); d=''.join('* note, length in ticks ... 255 = back to the loop point\ntune%d\n'%i+fcb(byts[i]) for i in range(5))
    o+='TUNELEN equ     %d             the longest tune\n'%big
    o+='* one cycle of each voice\'s wave, 64 steps, signed\nwave1\n'+fcb(wave([(1,0),(.3,0)]))+'wave2\n'+fcb(wave([(1,0),(.6,0),(.35,0),(.2,0)]))
    open(os.path.join(R,'src','music.asm'),'w').write(o); open(os.path.join(R,'src','tunes.asm'),'w').write(f+d)
    return [sum(e[1] for e in m if e)*e8*SPT/RATE for m,_,e8 in T]
if __name__=='__main__': print('seconds:',main())

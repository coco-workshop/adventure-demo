# SPDX-License-Identifier: GPL-3.0-or-later
"""Generate src/mondat.asm: monster pictures, and their numbers."""
from gengfx import *
import lands
KEYC=-1           # see-through
B16='................'
ART={
'WOLF':[B16]*5+["..k.k...........",".kdkdk..........",".kdddk.......kk.","kydddkkkkkkkkddk","kddddddddddddddk","kwkdddddddddddk.",".kkldddddddddk..","...klddddddddk..","...kldddddldk...","...kddkkkkddk...",
 "...kdk...kdk....","...kdk...kdk....","..kddk..kddk....","..kkk...kkk.....",B16],
'GOBLIN':[B16,B16,B16,".....kkkkkk.....","....kggggggk....",".kkkggggggggkkk.","kggggyrggryggggk",".kkkggggggggkkk.","....kgkkkkgk....","....kgwkkwgk....",".....kggggk.....","...kkbbbbbbkk...","..kggbbbbbbggk.l","..kgkbbbbbbkgkl.",
 "..kgkbbbbbbkggl.","...k.kbbbbk.kb..",".....kgkkgk.....",".....kgkkgk.....","....kggkkggk....","....kkk..kkk...."],
'SKELETON':[".....kkkkkk.....","....kwwwwwwk....","....kwwwwwwk....","....kwrwwrwk....","....kwwkkwwk....",".....kwwwwk.....",".....kwkkwk.....","......kwwk......","...kkkwwwwkkk...","..kwwkkwwkkwwk.l","..kwkwwwwwwkwk.l",
 "..kwkkkwwkkkwk.l","..kwk.kwwk.kwk.l","...k..kwwk..kbbb",".....kwwwwk...b.",".....kwkkwk.....",".....kwkkwk.....",".....kwkkwk.....","....kwwkkwwk....","....kkk..kkk...."],
'TROLL':[".....kkkkkk.....","....kttttttk....","....kttttttk....","....ktrttrtk....","....kttkkttk....","....kwttttwk....","..kkkttttttkkk..",".kttttttttttttk.","kttttttttttttttk","kttkttttttttkttk","kttkttttttttkttk","kttkttttttttkttk",
 "kttkbbbbbbbbkttk",".kk.kbbbbbbk.kk.","....kbbbbbbk....","....kttkkttk....","....kttkkttk....","....kttkkttk....","...ktttkktttk...","...kkkk..kkkk..."],
'SPIDER':[B16]*6+["..kk........kk..",".k..k.kkkk.k..k.","k..kkkddddkkk..k","...k.kdddddk.k..","kkk.kddddddk.kkk","k..kkdrddrdkk..k","..k.kddddddk.k..",".k.kkkddddkkk.k.","k..k..kwwk..k..k","..k...k..k...k..",".k............k."]+[B16]*3,
'BANDIT':[B16,"......kkkk......",".....kddddk.....","....kddddddk....","....kdssssdk....","....kdksskdk....","....kkkkkkkk....",".....kssssk.....","....kkddddkk....","...kddddddddk...","..kddkddddkddk.l","..kskkddddkkskl.",
 "..ksk.kbbk.kskl.","...k..kddk..k.l.",".....kddddk..bb.",".....kbk.kbk....",".....kbk.kbk....",".....kbk.kbk....","....kbbk.kbbk...","....kkkk.kkkk..."],
'OGRE':["....kkkkkkkk....","...kssssssssk...","...kssrssrssk...","...ksskkkkssk...","...kswsssswsk...","..kkkksssskkkk..",".kssssssssssssk.","kssssssssssssssk","ksskssssssssk"+"ssk","ksskssssssssk"+"ssk","ksskssssssssk"+"ssk","ksskbbbbbbbbkssk",
 ".kk.kbbbbbbkkkk.","....kbbbbbbk.bb.","....kbbbbbbk.bb.","....ksskkssk.bb.","....ksskkssk.bb.","....ksskkssk....","...kssskksssk...","...kkkk..kkkk..."],
'DRAGON':["..k..........k..",".krk..kkkk..krk.",".krrkkrrrrkkrrk.","krrrkrrrrrrkrrrk","krrrkryrryrkrrrk","krrrkrrrrrrkrrrk","krrrrkrrrrkrrrrk","krkrrkwkkwkrrkrk","kk.krrkkkkrrk.kk","k..kkrrrrrrkk..k","....krryyrrk....","...krryyyyrrk...",
 "...krryyyyrrk...","..krrryyyyrrrk..","..krrkryyrkrrk..","..krk.krrk.krkk.","..kkk.krrk.kkrk.",".....krrrrk..krk","....krrkkrrkkrk.","....kkk..kkkkk.."]}
# in the desert, some look different: what they're called, and their pictures (or just other colours)
DESERT={'WOLF':('JACKAL',{'d':TAN,'l':SAND}),'GOBLIN':('GNOLL',{'g':BRN}),'OGRE':('SAND GIANT',{'s':TAN}),
'SKELETON':('MUMMY',[".....kkkkkk.....","....kwwwwwwk....","....kttttttk....","....kwrwwrwk....","....kttttttk....","....kwwwwwwk....",".....kttttk.....","...kkkwwwwkkk...","kkktttttttttkkk.","kwwwkwwwwwwkwwwk","kttkkttttttkkttk",".kk.kwwwwwwk.kk.","....kttttttk....","....kwwwwwwk....","....kttkkttk....","....kwwkkwwk....","....kttkkttk....","....kwwkkwwk....","...kttk..kttk...","...kkkk..kkkk..."]),
'TROLL':('DJINN',["......kkkk......",".....kuuuuk.....","....kuuuuuuk....","....kuyuuyuk....","....kuuuuuuk....",".....kukkuk.....","..kkkkuuuukkkk..",".kuuuuuuuuuuuuk.","kuuuuuuuuuuuuuuk","kuukuuuuuuuukuuk","kuukuuuuuuuukuuk","kuukkyyyyyykkuuk",".kk.knnnnnnk.kk.",".....knnnnk.....",".....knnnnk.....","......knnnk.....",".......knnk.....","......knnk......",".......knnk.....","........kk......"]),
'SPIDER':('SCORPION',[B16]*4+["..........kkk...",".........krrrk..","........krk.krk.","........kk...krk","kk..kk.......krk","krkkrk.......krk","krrrrk......krrk",".kkrk..kkkkkrrk.","..krkkkrrrrrrrk.","..krrrrrrrrrrrk.","..kyrrrrrrrrrk..","...kkrrrrrrrk...","...k.k.k.k.k....","..k.k.k.k.k....."]+[B16]*2)}
# and in the Frozen North, and the Ashlands
NORTH={'WOLF':('WHITE WOLF',{'d':WHT,'l':LGY}),'GOBLIN':('ICE IMP',{'g':LBL}),'SKELETON':('ICE WIGHT',{'w':LBL,'b':BLU}),'TROLL':('YETI',{'t':WHT,'b':LGY,'w':YEL}),'SPIDER':('FROST SPIDER',{'d':BLU}),'BANDIT':('RAIDER',{'d':BRN}),'OGRE':('FROST GIANT',{'s':LBL})}
ASH={'WOLF':('HELLHOUND',{'d':RED,'l':SKIN}),'GOBLIN':('FIRE IMP',{'g':RED,'r':BLK}),'TROLL':('LAVA TROLL',{'t':DGY,'b':RED,'w':YEL,'r':YEL}),'BANDIT':('CULTIST',{'d':RED}),'OGRE':('FIRE GIANT',{'s':SKIN,'b':RED,'r':YEL}),
'SKELETON':('FLAME SPIRIT',[".......r........","......rr...r....",".r...ryr..rr....",".rr..ryyr.rr..r.","..rr.ryyyrr..rr.","..ryrryyyyrrryr.","..ryyryyyyryyyr.","...ryykyykyyyr..","...ryykyykyyyr..","....ryyyyyyyr...","...rryykkkyyrr..","..ryyryyyyyryyr.",".ryyyrywwyryyyr.",".ryrryywwyyrryr.","..r.ryywwyyr.r..","....ryywwyyr....",".....ryyyyr.....",".....rryyrr.....","......rrrr......",".......rr......."]),
'SPIDER':('SALAMANDER',[B16]*7+["..kkkk..........",".krrrrk.........","krkrrrrk........","krrrrrrrk.....kk",".kkkrryyrkkkkkrk","..krrrrrryyrryrk","...krryrrrrrrrk.","...krrrryrrrkk..","..krkkrrrrkrk...","..krk.kkkkkrrk..","...k......kkk..."]+[B16]*2)}
MERCH=['.....kkkkkk.....','....krrrrrrk....','...krrrrrrrrk...','..kkkkkkkkkkkk..','....kssssssk....','....kskssksk....','....kssssssk....','....kwwwwwwk....','.....kwwwwk.....','...kkkwwwwkkk...','..kttttwwttttk..','.kttkttttttkttk.','.kskkttyyttkksk.','..k.kttttttkbbbb','....kttttttkbbbb','....kttttttkbyyb','....kttttttkbbbb','...kttttttttkbbb','...kttttttttk...','...kkkkkkkkkk...']
KEYS={'.':KEYC,'k':BLK,'d':DGY,'l':LGY,'w':WHT,'y':YEL,'g':LGR,'r':RED,'b':BRN,'t':TAN,'s':SKIN,'u':LBL,'n':BLU}
#      health, most damage, least gold, extra gold (0 to this; a power of 2 less 1), experience
STATS={'WOLF':(6,3,2,3,2),'GOBLIN':(8,4,4,7,3),'SKELETON':(12,5,8,7,5),'TROLL':(20,7,20,15,10),'SPIDER':(7,4,1,3,3),'BANDIT':(14,5,12,15,6),'OGRE':(28,9,30,15,16),'DRAGON':(170,31,200,63,100)}
#      which live on each terrain (same order as the tiles in gengfx.py): two at first, and two that
#      take over as you go up in level
HOMES=[0,0,('GOBLIN','SPIDER','SKELETON','BANDIT'),('WOLF','GOBLIN','BANDIT','GOBLIN'),('WOLF','SPIDER','GOBLIN','BANDIT'),('GOBLIN','SKELETON','TROLL','OGRE'),('SKELETON','TROLL','TROLL','OGRE'),0,0,0,('SPIDER','SKELETON','TROLL','OGRE'),0,('SPIDER','SKELETON','TROLL','OGRE'),0]
NAMES=list(ART)
DARK={'k':LBL,'d':BLK,'l':BLU,'w':BLU,'y':YEL,'g':BLK,'r':RED,'b':DBL,'t':BLK,'s':BLK,'u':BLK,'n':DBL}
REALM={n:('SHADOW '+n,DARK) for n in NAMES[:-1]}
LOOKS=[{},DESERT,NORTH,ASH,REALM]
DHOMES=[0,0,('SPIDER','WOLF','SKELETON','BANDIT'),('GOBLIN','WOLF','BANDIT','SKELETON'),('SPIDER','GOBLIN','BANDIT','BANDIT'),('WOLF','SKELETON','TROLL','OGRE'),('SKELETON','TROLL','TROLL','OGRE')]+HOMES[7:]
NHOMES=[0,0,('WOLF','GOBLIN','SKELETON','TROLL'),('WOLF','GOBLIN','BANDIT','TROLL'),('WOLF','SPIDER','BANDIT','SKELETON'),('GOBLIN','SKELETON','TROLL','OGRE'),('SKELETON','TROLL','TROLL','OGRE')]+HOMES[7:]
AHOMES=[0,0,('GOBLIN','SPIDER','SKELETON','WOLF'),('SPIDER','WOLF','BANDIT','SKELETON'),('WOLF','GOBLIN','BANDIT','BANDIT'),('GOBLIN','SPIDER','TROLL','OGRE'),('SKELETON','TROLL','TROLL','OGRE')]+HOMES[7:]
#      colour of the ground in a battle on each terrain
GROUND=[2,2,7,5,4,6,8,5,8,10,10,10,10,5]; DGROUND=[2,2,7,5,5,15,7,7,7,10,10,10,10,7]; NGROUND=[2,2,12,12,12,11,11,12,11,10,10,10,10,12]; AGROUND=[2,13,10,9,9,9,9,9,9,10,10,10,10,10]
#      those that guard dungeons: which they look like, and numbers as above
BOSSES=[('OGRE CHIEF','OGRE',(50,12,60,31,40)),('BONE KING','SKELETON',(48,12,50,31,35)),('SPIDER QUEEN','SPIDER',(44,11,40,31,30)),('GOBLIN KING','GOBLIN',(38,12,50,31,25)),
 ('PHARAOH','SKELETON',(105,21,100,63,70)),('SCORPION KING','SPIDER',(85,20,70,31,50)),('DJINN LORD','TROLL',(95,20,80,31,55)),('YETI LORD','TROLL',(95,19,90,63,75)),('FROST KING','OGRE',(90,14,120,63,80)),
 ('SALAMANDER KING','SPIDER',(84,19,120,63,80)),('FIRE LORD','SKELETON',(90,20,180,63,90)),('SHADOW DRAGON','SDRAGON',(230,56,0,0,200)),('SHADOW KING','KING',(250,62,200,63,250)),('DARK PHARAOH','SKELETON',(200,48,100,63,150)),('DARK FROST KING','OGRE',(200,36,100,63,150)),('DARK FIRE LORD','SKELETON',(215,52,100,63,150)),('SEA SERPENT','SDRAGON',(36,9,20,31,18)),('SEA SPIDER','SPIDER',(22,6,8,15,9)),('DROWNED SAILOR','SKELETON',(26,7,12,15,11))]
#      how far monsters grow with you in each land: at least, and at most
GROWTH=[(0,8),(8,11),(11,14),(14,17),(15,18)]
def pixels(a): 
    assert len(a)==20 and all(len(l)==16 for l in a),[l for l in a if len(l)!=16]
    return [[KEYS[c] for c in l] for l in a]
def strips(p):     # as for the player: see gengfx.py
    b=[]
    for s in range(4):
        for l in p:
            c=l[s*4:s*4+4]; b+=rowbytes([15 if v==KEYC else 0 for v in c])+rowbytes([0 if v==KEYC else v for v in c])
    return b
ROAM=NAMES[:-1]    # all but the dragon
def look(n):
    d=LOOKS[lands.LAND].get(n)
    if not d: return pixels(ART[n])
    return pixels(d[1]) if isinstance(d[1],list) else [[d[1].get(c,KEYS[c]) for c in l] for l in ART[n]]
def called(n): return LOOKS[lands.LAND].get(n,[n])[0]
#      and one only seen in battle
KING=["...yy.yyyy.yy...","...yyyyyyyyyy...","...yryyyyyyry...","....kkkkkkkk....","...kkkkkkkkkk...","...kkrrkkrrkk...","...kkkkkkkkkk...","....kkkkkkkk....","..kddddddddddk..",".kddddddddddddk.","kddkddddddddkddk","kdkkddddddddkkdk","kdkkddddddddkkdk","kwwkddddddddkwwk",".kkkddddddddkkk.","...kddddddddk...","..kddddddddddk..","..kddddddddddk..",".kddddddddddddk.","kkkkkkkkkkkkkkkk"]
BIG=NAMES+['KING','SDRAGON']
def bigart(): return [b for n in NAMES for b in strips(look(n))]+strips([[{'k':DBL,'d':BLU}.get(c,KEYS[c]) for c in l] for l in KING])+strips([[{'r':BLU,'y':RED,'w':LBL,'k':DBL}.get(c,KEYS[c]) for c in l] for l in ART['DRAGON']])
def main():
    o='* Generated by tools/genmon.py\n* the kinds that live on each terrain\nmhome\n'
    for h in ([HOMES,DHOMES,NHOMES,AHOMES,AHOMES][lands.LAND]): o+='        fcb     '+(','.join(str(NAMES.index(n)) for n in h) if h else '0,0,0,0')+'\n'
    o+='K_SEA   equ     %d              things in the sea, and there are 3\n'%(len(NAMES)+[b[0] for b in BOSSES].index('SEA SERPENT'))+'LMON    equ     %d              how many monsters there are above ground\n'%(32 if lands.LAND==4 else 66)+'* pictures, laid out like the player (sprdat)\nmonart\n'
    for n in ROAM: o+='* '+n.lower()+'\n'+fcb(strips(look(n)))
    open(SRC+'mondat.asm','w').write(o)
    o='* Generated by tools/genmon.py\n* name, health, most damage, least gold, extra gold, experience\nmtab\n'
    A=[(n,STATS[n]) for n in NAMES]+[(n,s) for n,_,s in BOSSES]
    for i,(n,s) in enumerate(A): o+='        fdb     mname%d\n        fcb     %d,%d,%d,%d,%d\n'%((i,)+s)
    o+='GROWMN  equ     %d\nGROWMX  equ     %d\nSKY     equ     $%s\nSKYN    equ     $%s\nK_SDRAG equ     %d\nK_SKING equ     %d\n'%(*GROWTH[lands.LAND],*(('9999','0000') if lands.LAND==3 else ('DDDD','DDDD') if lands.LAND==4 else ('3333','1111')),*([x[0] for x in A].index('SHADOW '+k) for k in('DRAGON','KING')))+'* what each looks like\nmart    fcb     '+','.join(str(BIG.index(x)) for x in NAMES+[b[1] for b in BOSSES])+'\n'
    for i,(n,_) in enumerate(A): z=max(len(k.get(n,[n])[0]) for k in LOOKS); o+='mname%-3dfcc     "%s"\n        fcb     0%s\n'%(i,called(n),',0'*(z-len(called(n))))
    o+='merart\n'+fcb(strips(pixels(MERCH)))
    o+='mground fcb     '+','.join('$%X%X'%(g,g) for g in ([GROUND,DGROUND,NGROUND,AGROUND,[0,0]+[10]*12][lands.LAND]))+'\n'
    open(SRC+'monb.asm','w').write(o)
if __name__=='__main__': main()

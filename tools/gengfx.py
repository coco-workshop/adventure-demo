# SPDX-License-Identifier: GPL-3.0-or-later
"""Generate src/blit.asm, src/gfx.asm and src/map.asm (map from src/map.txt)."""
import os,random
import lands
from pack import pack
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));SRC=os.path.join(R,'src')+os.sep
W,H=32,24
# bytes of the left and right points each row owns; together with the
# neighbouring columns' hexes (12 rows off) they tile exactly
K0=[1+min(y,23-y)//3 for y in range(H)]; K3=[k-1 for k in K0]
PAL=[(0,0,0),(0,0,85),(0,0,170),(0,85,255),(0,85,0),(0,170,0),(85,170,0),(255,255,170),
     (170,170,85),(85,85,0),(85,85,85),(170,170,170),(255,255,255),(170,0,0),(255,255,0),(255,170,85)]
def gime(c):
    r,g,b=[v//85 for v in c]; return (r>>1)<<5|(g>>1)<<4|(b>>1)<<3|(r&1)<<2|(g&1)<<1|(b&1)
BLK,DBL,BLU,LBL,DGR,GRN,LGR,SAND,TAN,BRN,DGY,LGY,WHT,RED,YEL,SKIN=range(16)
def lies(x,y): return abs(x-15.5)<=16-abs(y-11.5)*2/3-1.5 and 1<y<23
def base(c,o): return [[c]*W for _ in range(H)],o
def put(t,x,y,pic,key):
    for j,l in enumerate(pic):
        for i,ch in enumerate(l):
            if ch!=' ' and 0<=y+j<H and 0<=x+i<W: t[y+j][x+i]=key[ch]
def speck(t,seed,n,cols):
    r=random.Random(seed)
    for _ in range(n):
        x,y=r.randrange(2,30),r.randrange(2,22)
        if lies(x,y): t[y][x]=r.choice(cols)
wave=[" ww  ww ","w  ww  w"]
tree=["   d   ","  dgd  "," dglgd ","  dgd  "," dggld ","dglgggd"," ddddd ","   b   "]
hill=["    tttt    ","  tthhhttt  "," thhhttttbb ","thhttttttbbb"]
mtn =["        w         ","       wwg        ","      wwwgg       ","     wwlwggg      ","     wlllgggg     ","    lllllggggg    ",
      "   lllllgggggg  w ","   llllglggggg ww ","  llllllgggggglwg "," llllllggggggllgg ","lllllllgggggglllggg","llllllggggggllllggg"]
town=["      r       ","     rrr      ","    rrrrr  r  ","   rrrrrrrrrr ","    wwwww rrrrr","    wwbww www  ","  r wwbww wbw  ",
      " rrr       r   ","rrrrr     rrr  "," www  ww  rrrrr"," wbw  yy   wbw "]
def tiles():
    T=[]
    t,o=base(BLU,DBL); put(t,6,7,wave,{'w':DBL}); put(t,17,15,wave,{'w':DBL}); T.append(('~','sea',0,t,o))
    t,o=base(LBL,BLU); put(t,9,5,wave,{'w':WHT}); put(t,15,11,wave,{'w':BLU}); put(t,6,17,wave,{'w':WHT}); T.append(('-','shallows',0,t,o))
    t,o=base(SAND,TAN); speck(t,4,22,[TAN,SKIN]); T.append(('s','sand',2,t,o))
    t,o=base(GRN,DGR); speck(t,5,16,[LGR]); speck(t,6,9,[DGR]); T.append(('.','grass',1,t,o))
    t,o=base(GRN,DGR)
    for x,y in((12,2),(5,7),(19,6),(12,11),(21,13),(6,14)): put(t,x,y,tree,{'d':BLK if 0 else DGR,'g':DGR,'l':LGR,'b':BRN})
    T.append(('f','forest',2,t,o))
    t,o=base(LGR,DGR); speck(t,8,10,[GRN])
    for x,y in((10,4),(4,10),(17,9),(11,16)): put(t,x,y,hill,{'t':TAN,'h':SAND,'b':BRN})
    T.append(('h','hills',3,t,o))
    t,o=base(TAN,BRN); speck(t,9,14,[BRN]); put(t,7,7,mtn,{'w':WHT,'l':LGY,'g':DGY}); T.append(('m','mountain',5,t,o))
    t,o=base(GRN,DGR); speck(t,5,16,[LGR]); put(t,9,6,town,{'r':RED,'w':WHT,'b':BRN,'y':YEL}); T.append(('T','town',1,t,o))
    t,o=base(TAN,BRN); speck(t,9,14,[BRN]); put(t,7,5,mtn,{'w':WHT,'l':LGY,'g':DGY}); put(t,12,12,["  bbbb  "," bkkkkb ","bkkkkkkb","bkkrkrkb","bkkkkkkb","bkkkkkkb"],{'b':BRN,'k':BLK,'r':RED}); T.append(('C','cave',5,t,o))
    # and underground
    t,o=base(BLK,DGY); speck(t,11,14,[DGY]); speck(t,12,8,[BRN]); T.append(('#','rock',0,t,o))
    def floor(): t,o=base(DGY,BLK); speck(t,13,12,[LGY]); speck(t,14,12,[BLK]); return t,o
    t,o=floor(); T.append((',','dungeon',1,t,o))
    t,o=floor(); put(t,9,7,["  kkkkkkkkkk  "," kbbbbbbbbbbk ","kbbbbbbbbbbbbk","kyyyyyyyyyyyyk","kbbbbbkkbbbbbk","kbbbbbyybbbbbk","kbbbbbbbbbbbbk","kyyyyyyyyyyyyk","kkkkkkkkkkkkkk"],{'k':BLK,'b':BRN,'y':YEL}); T.append(('$','chest',1,t,o))
    t,o=floor(); put(t,8,5,["   r      r     ","  rwr    rwr    ","                ","       r      r ","      rwr    rwr","                ","   r      r     ","  rwr    rwr    ","                ","       r      r ","      rwr    rwr"],{'r':RED,'w':WHT}); T.append(('^','trap',1,t,o))
    t,o=base(GRN,DGR); speck(t,5,16,[LGR]); put(t,9,3,["     kkkk     ","    kyyyyk    ","    kywwyk    ","     kkkk     ","  kkkkkkkkkk  "," kwwwwwwwwwwk ","  kkkkkkkkkk  ","  klkwwwwklk  ","  klkwkkwklk  ","  klkwkkwklk  ","  klkwkkwklk  "," kkkkkkkkkkkk ","kwwwwwwwwwwwwk","kllllllllllllk","kkkkkkkkkkkkkk"],{'k':BLK,'y':YEL,'w':WHT,'l':LGY}); T.append(('+','shrine',1,t,o))
    if lands.LAND==1:       # the desert: palms, dunes, mesas, mud-brick towns and pyramids
        def sand(): t,o=base(SAND,TAN); speck(t,4,22,[TAN,SKIN]); return t,o
        new={}
        t,o=base(GRN,DGR); speck(t,5,12,[LGR])
        for x,y in((10,2),(3,8),(18,8),(10,13)): put(t,x,y,[" dg gd ","dgdgdgd","d  b  d","   b   ","   b   ","  bb   "],{'d':DGR,'g':LGR,'b':BRN})
        new['f']=('palms',t,o)
        t,o=base(SKIN,TAN)
        for x,y in((5,3),(14,9),(3,15),(16,18)): put(t,x,y,["     ss     ","   sssstt   "," ssssstttttt","ssssstttttbb"],{'s':SAND,'t':TAN,'b':BRN})
        new['h']=('dunes',t,o)
        t,o=sand(); put(t,6,5,["   ssssssssssssss   ","  srrrrrrrrrrrrrrb  ","  srrrrrrrrrrrrrbb  ","  rrrrrrrrrrrrrrbb  ","  ssssssssssssssbb  "," srrrrrrrrrrrrrrrbb "," rrrrrrrrrrrrrrrrbb "," ssssssssssssssssbb ","srrrrrrrrrrrrrrrrbbb","rrrrrrrrrrrrrrrrrbbb","rrrrrrrrrrrrrrrrrbbb","bbbbbbbbbbbbbbbbbbbb"],{'s':SKIN,'r':RED,'b':BRN}); new['m']=('mesa',t,o)
        t,o=sand(); put(t,8,5,["      ww        ","     wwww       ","    wwwwww      ","    tttttt  ww  ","    twwwwt wwww ","    twbwwt tttt ","  ttttttttttwwt ","  twwwwwwwwwtbt ","  twbwwbwwbwtbt ","  twbwwbwwbwttt ","  ttttttttttt   "],{'w':WHT,'t':BRN,'b':BLK}); new['T']=('town',t,o)
        t,o=sand(); put(t,7,3,["        y         ","       yyb        ","       yybb       ","      yyybb       ","     yyyybbb      ","     yyyybbbb     ","    yyyyybbbb     ","   yyyyyybbbbb    ","   yyyyyybbbbbb   ","  yyyykkyybbbbb   "," yyyykkkkybbbbbb  "," yyyykkkkybbbbbbb ","yyyyykkkkyybbbbbb ","yyyyykkkkyybbbbbbb"],{'y':SKIN,'b':BRN,'k':BLK}); new['C']=('cave',t,o)
        t,o=sand(); put(t,9,3,["     kkkk     ","    kyyyyk    ","    kywwyk    ","     kkkk     ","  kkkkkkkkkk  "," kwwwwwwwwwwk ","  kkkkkkkkkk  ","  klkwwwwklk  ","  klkwkkwklk  ","  klkwkkwklk  ","  klkwkkwklk  "," kkkkkkkkkkkk ","kwwwwwwwwwwwwk","kllllllllllllk","kkkkkkkkkkkkkk"],{'k':BLK,'y':YEL,'w':WHT,'l':LGY}); new['+']=('shrine',t,o)
        T=[(ch,new[ch][0],p,new[ch][1],new[ch][2]) if ch in new else (ch,nm,p,t,o) for ch,nm,p,t,o in T]
    vol=["     ryyr         ","     ryyrr        ","    ddyrrdd       ","    dddrrddd      ","   ddddrdrddd     ","   ddrddddrddd    ","  dddrdddddbbbb   ","  ddrrddddbbbbb   "," ddddddddddbbbbb  "," dddddddddbbbbbbb ","dddddddddddbbbbbb ","dddddddddddbbbbbbb"]
    shr=["     kkkk     ","    kyyyyk    ","    kywwyk    ","     kkkk     ","  kkkkkkkkkk  "," kwwwwwwwwwwk ","  kkkkkkkkkk  ","  klkwwwwklk  ","  klkwkkwklk  ","  klkwkkwklk  ","  klkwkkwklk  "," kkkkkkkkkkkk ","kwwwwwwwwwwwwk","kllllllllllllk","kkkkkkkkkkkkkk"]; mouth=["  bbbb  "," bkkkkb ","bkkkkkkb","bkkrkrkb","bkkkkkkb","bkkkkkkb"]
    if lands.LAND==2:       # the Frozen North
        def snow(): t,o=base(WHT,LGY); speck(t,4,12,[LGY,LBL]); return t,o
        new={'.':('snow',)+snow()}
        t,o=base(LBL,BLU); put(t,8,4,["  www   ","wwwwwww "," wwwww  "],{'w':WHT}); put(t,17,12,[" wwww ","wwwwww","  www "],{'w':WHT}); put(t,6,17,wave,{'w':BLU}); new['-']=('shallows',t,o)
        t,o=base(WHT,LBL); put(t,7,3,["l        ","  l     l","   ll ll ","    l    ","   l ll  ","  l    ll"," l       "],{'l':LBL}); put(t,15,12,["    l   ","   l l  ","lll   l ","  l    l","   l    ","    l   "],{'l':LBL}); new['s']=('ice',t,o)
        t,o=snow()
        for x,y in((12,2),(5,7),(19,6),(12,11),(21,13),(6,14)): put(t,x,y,["   w   ","  gwg  "," gdwdg ","  gwg  "," gddwg ","gdddddg"," ggggg ","   b   "],{'d':DGR,'g':DGR,'w':LBL,'b':BRN})
        new['f']=('pines',t,o)
        t,o=snow()
        for x,y in((10,4),(4,10),(17,9),(11,16)): put(t,x,y,hill,{'t':LGY,'h':WHT,'b':DGY})
        new['h']=('drifts',t,o)
        t,o=snow(); put(t,7,7,mtn,{'w':WHT,'l':LBL,'g':BLU}); new['m']=('ice peak',t,o)
        t,o=snow(); put(t,9,6,town,{'r':BLU,'w':TAN,'b':BLK,'y':YEL}); new['T']=('town',t,o)
        t,o=snow(); put(t,7,5,mtn,{'w':WHT,'l':LBL,'g':BLU}); put(t,12,12,mouth,{'b':DGY,'k':BLK,'r':LBL}); new['C']=('cave',t,o)
        t,o=snow(); put(t,9,3,shr,{'k':BLK,'y':YEL,'w':WHT,'l':LGY}); new['+']=('shrine',t,o)
    if lands.LAND==3:       # the Ashlands
        def ash(): t,o=base(DGY,BLK); speck(t,4,20,[LGY,BRN]); return t,o
        new={'s':('ash',)+ash()}
        t,o=base(RED,BRN); put(t,9,5,wave,{'w':YEL}); put(t,15,11,wave,{'w':SKIN}); put(t,6,17,wave,{'w':YEL}); speck(t,3,14,[SKIN]); new['-']=('lava',t,o)
        t,o=base(BRN,BLK); speck(t,5,16,[DGY]); speck(t,6,7,[RED]); new['.']=('cinders',t,o)
        t,o=ash()
        for x,y in((10,2),(4,9),(18,8),(11,13)): put(t,x,y,["b  b  b"," b b b "," bbbb b","   bbb ","   bb  ","   bb  ","  bbbb "],{'b':BLK})
        new['f']=('deadwood',t,o)
        t,o=ash()
        for x,y in((10,4),(4,10),(17,9),(11,16)): put(t,x,y,hill,{'t':BRN,'h':LGY,'b':BLK})
        new['h']=('crags',t,o)
        t,o=ash(); put(t,7,7,vol,{'r':RED,'y':YEL,'d':LGY,'b':BRN}); new['m']=('volcano',t,o)
        t,o=base(BRN,BLK); speck(t,5,12,[DGY]); put(t,9,6,town,{'r':BLK,'w':LGY,'b':RED,'y':YEL}); new['T']=('town',t,o)
        t,o=ash(); put(t,7,5,mtn,{'w':LGY,'l':LGY,'g':BRN}); put(t,12,12,mouth,{'b':BLK,'k':RED,'r':YEL}); new['C']=('cave',t,o)
        t,o=ash(); put(t,9,3,shr,{'k':BLK,'y':YEL,'w':WHT,'l':LGY}); new['+']=('shrine',t,o)
    if lands.LAND==4:       # the Shadow Realm
        def gloom(): t,o=base(DBL,BLU); speck(t,4,14,[BLU]); return t,o
        new={'.':('gloom',)+gloom()}
        t,o=base(BLK,DBL); speck(t,7,5,[BLU,LGY]); new['-']=('void',t,o)
        t,o=gloom()
        for x,y in((10,2),(4,9),(18,8),(11,13)): put(t,x,y,["b  b  b"," b b b "," bbbb b","   bbb ","   bb  ","   bb  ","  bbbb "],{'b':LGY})
        new['f']=('deadwood',t,o)
        t,o=gloom()
        for x,y in((10,4),(4,10),(17,9),(11,16)): put(t,x,y,hill,{'t':DGY,'h':LGY,'b':BLK})
        new['h']=('barrows',t,o)
        t,o=gloom(); put(t,7,5,["   b         b    ","   bd        bd   ","   bd   b    bd   ","  bbdd  bd  bbdd  ","  bbdd  bd  bbdd  ","  bbdd bbdd bbdd  "," bbbdddbbdd bbddd "," bbbdddbbddbbbddd "," bbbdddbbddbbbddd ","bbbbddbbbdddbbdddd","bbbbddbbbdddbbdddd"],{'b':LGY,'d':DGY}); new['m']=('spires',t,o)
        t,o=gloom(); put(t,9,3,["    kkkkkk    ","   kddddddk   ","  kddkkkkddk  "," kddkrrrrkddk "," kdkrrrrrrkdk "," kdkrkrrkrkdk "," kdkrkrrkrkdk "," kdkkkkkkkkdk "," kdkrkrrkrkdk "," kdkrkrrkrkdk "," kdkrkrrkrkdk "," kdkrkrrkrkdk "," kdkrkrrkrkdk ","kddkrkrrkrkddk","kkkkkkkkkkkkkk"],{'k':BLK,'d':LGY,'r':RED}); new['+']=('gate',t,o)
    if lands.LAND>1: T=[(ch,new[ch][0],p,new[ch][1],new[ch][2]) if ch in new else (ch,nm,p,t,o) for ch,nm,p,t,o in T]
    for ch,nm,p,t,o in T:
        for x in range(8,24): t[0][x]=o                     # top edge
        for y in range(H):                                  # left edges
            q=min(y,23-y); bx=2*(4-K0[y])
            t[y][bx]=o
            if q%3==0: t[y][bx+1]=o
    return T
#            16x20 player
HERO=["................","......kkkk......",".....kyyyyk.....","....kyyyyyyk....","....kyssssyk....","....kskssksk....","....kssssssk....",".....kssssk.....",
      "....kkrrrrkk....","...krrrrrrrrk.k.","..krrkrrrrkrrkwk","..kskkrrrrkkskwk","..ksk.kbbk.kskwk","...k..krrrk.kyyy",".....krrkrrk.kbk",
      ".....kbk.kbk..k.",".....kbk.kbk....","....kbbk.kbbk...","....kkkk.kkkk...","................"]
HKEY={'k':BLK,'y':YEL,'s':SKIN,'r':RED,'w':WHT,'b':BRN}
def rowbytes(r): return [r[i]<<4|r[i+1] for i in range(0,len(r),2)]
def fcb(b): return ''.join('        fcb     '+','.join('$%02X'%v for v in b[i:i+16])+'\n' for i in range(0,len(b),16))
def blit():
    o='* Generated by tools/gengfx.py: copy one strip of a hex, U = tile data,\n* Y = screen address. The points are cut to shape, 3 rows to a step.\n'
    PUL={1:'a',2:'d',3:'a,x',4:'d,x'}
    for name,K,right in(('Strip0',K0,1),('Strip1',[4]*H,0),('Strip3',K3,0)):
        o+=name; skip=0; first=1
        for y,k in enumerate(K):
            def ins(op,arg):
                nonlocal o,first
                o+=('  ' if first else '        ')+'%-8s%s\n'%(op,arg); first=0
            if skip and k: ins('leay','%d,y'%(256*skip)); skip=0
            if not k: skip+=1; continue
            s=4-k if right else 0; ins('pulu',PUL[k]); n=lambda i:('%d,y'%i if i else ',y')
            if k==1: ins('sta',n(s))
            elif k==2: ins('std',n(s))
            elif k==3: ins('sta',n(s)); ins('stx',n(s+1))
            else: ins('std',n(s)); ins('stx',n(s+2))
            skip=1
        o+='        rts\n'
    return o
# zoomed-out colours: two pixels, one hex digit each
MINI={'~':'22','-':'33','s':'77','.':'55','f':'44','h':'68','m':'ba','T':'cc','C':'dd','#':'00',',':'aa','$':'ee','^':'dd','+':'ee'}
def main():
    T=tiles(); g='* Generated by tools/gengfx.py\npalette\n'+fcb([gime(c) for c in PAL])
    g+='tiletab fdb     '+','.join('tile%d'%i for i in range(len(T)))+'\n'
    g+='* hours to cross, 0 if it can\'t be:  '+', '.join(t[1] for t in T)+'\npasstab fcb     '+','.join(str(t[2]) for t in T)+'\n'
    g+='T_TOWN  equ     %d\n'%[t[0] for t in T].index('T')
    g+='T_CAVE  equ     %d\n'%[t[0] for t in T].index('C')
    g+='T_ROCK  equ     %d\nT_FLOOR equ     %d\nT_CHEST equ     %d\nT_TRAP  equ     %d\nT_SHRINE equ    %d\n'%tuple([t[0] for t in T].index(c) for c in '#,$^+')
    g+='T_GRASS equ     %d\n'%[t[0] for t in T].index('.')
    g+='T_MTN   equ     %d\n'%[t[0] for t in T].index('m')
    g+='* names, for the status bar\nnametab fdb     '+','.join('name%d'%i for i in range(len(T)))+'\n'+''.join('name%-4dfcc     "%s"\n        fcb     0%s\n'%(i,t[1].upper(),',0'*(8-len(t[1]))) for i,t in enumerate(T) if t[2] or i<2)+''.join('name%-4dequ     name2\n'%i for i,t in enumerate(T) if not t[2] and i>1)
    g+='* zoomed-out colours, two pixels each\nminis\n'+fcb([int({**MINI,**({},{'h':'7f','m':'d9'},{'.':'cc','s':'3c','f':'4c','h':'cb','m':'2c','T':'dd'},{'-':'ed','s':'aa','.':'99','f':'a0','h':'ab','m':'d0','C':'ee'},{'-':'00','.':'11','f':'10','h':'1a','m':'12','+':'dd','#':'aa'})[lands.LAND]}[t[0]],16) for t in T])
    for i,(ch,nm,p,t,o) in enumerate(T):
        B=[rowbytes(r) for r in t]; b=[]
        for y in range(H): b+=B[y][4-K0[y]:4]
        for s in(4,8):
            for y in range(H): b+=B[y][s:s+4]
        for y in range(H): b+=B[y][12:12+K3[y]]
        assert len(b)==288
        g+='* %s\ntile%d\n'%(nm,i)+fcb(b)
    b=[]
    for s in range(4):
        for l in HERO:
            assert len(l)==16,l
            c=l[s*4:s*4+4]
            m=[0xF if ch=='.' else 0 for ch in c]; d=[HKEY.get(ch,0) for ch in c]
            b+=rowbytes(m)+rowbytes(d)
    g+='* player: for each 2-byte strip, each row: 2 mask bytes, 2 data\nsprdat\n'+fcb(b)
    open(SRC+'gfx.asm','w').write(g); open(SRC+'blit.asm','w').write(blit())
    M=open(SRC+lands.MAPS[lands.LAND]).read().split(); N=128
    ch={t[0]:i for i,t in enumerate(T)}; ch['@']=ch['W']=ch['T']
    for c in '123456789AB': ch[c]=ch['C']
    ch['X']=ch['$']
    if lands.LAND==4: ch['@']=ch['.']
    st=[(l.index('@'),y) for y,l in enumerate(M) if '@' in l]
    assert len(M)==N and all(len(l)==N for l in M) and len(st)==1,'map.txt must be 128x128 with one @'
    edge=M[0]+M[-1]+''.join(l[0]+l[-1] for l in M)
    assert all(c in '~-' for c in edge),'the edge of map.txt must be water'
    o='* Generated from map.txt by tools/gengfx.py\nSTARTC  equ     %d\nSTARTR  equ     %d\nT_BARE  equ     %d               where a treasure was\n'%(*st[0],ch['.s.s.'[lands.LAND]])+'BOATT   equ     %d               a boat can go on terrain below this: not lava\n'%(2,2,2,1,0)[lands.LAND]
    import zlib; o+='* so that a game saved on another map isn\'t loaded\nMAPID   equ     %d\n'%(zlib.crc32('\n'.join(open(SRC+f).read() for f in lands.MAPS[:lands.NSEA]).encode())&0xFFFF)
    open(SRC+'map.asm','w').write(o)
    z=pack([ch[c] for l in M for c in l],N); assert len(z)<=4096,'map.txt is too complicated: it packs to %d bytes, and 4096 is the most'%len(z)
    open(SRC+'mapz.asm','w').write('* Generated from map.txt by tools/gengfx.py: the map, packed (see\n* tools/pack.py). It\'s loaded where the wave tables will go, and unpacked\n* before they are built.\n        org     WAVES\nmapz\n'+fcb(z))
    return z
if __name__=='__main__': main()

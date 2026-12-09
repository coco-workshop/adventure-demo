# SPDX-License-Identifier: GPL-3.0-or-later
"""Generate src/towna.asm and townb.asm: each town's name, sort and rumour, and what's said about the quest. The pictures of towns are here too."""
import os,math,random
import gengfx as G, genfont, lands
from pack import pack
from gengfx import *
W_,H_=320,108
NAMES='MILLBROOK ASHFORD THORNWICK SALTMERE OAKHAVEN REDFERN STONEGATE WESTMARCH DUNMOOR FOXHOLLOW LARKSTEAD GREYWATER HOLLYBUSH KINGSFORD MARSHEND PINECREST RAVENHILL SWANMERE TALLOWAY WINDRUSH ELMSTEAD BARROWBY'.split()
DNAMES='SANDHAVEN REDROCK PALMSPRING DRYWELL SALTFLATS OSSARA TAMARIND SUNFALL BONEYARD KEPHRA DUSTMOOR MIRAGE COPPERHILL ALKALI'.split()
NNAMES='ICEHAVEN SNOWFELL PINEWATCH WHITEROCK COLDMERE HOARFROST WOLFDEN GLIMMER NORTHGATE BLEAKMOOR STORMHOLD AURORA WINTERTON'.split()
ANAMES='CINDERPORT EMBERTON BLACKROCK SOOTHILL ASHFORD FLINTLOCK BRIMSTONE SMOKEVALE IRONFORGE OBSIDIA CHARWOOD HEARTHOLM SLAGTON'.split()
def picture(kind=0):
    p=[[LBL]*W_ for _ in range(H_)]
    def dot(x,y,c):
        if 0<=x<W_ and 0<=y<H_: p[y][x]=c
    def rect(x,y,w,h,c):
        for j in range(y,y+h):
            for i in range(x,x+w): dot(i,j,c)
    def poly(pts,c):
        ys=[q[1] for q in pts]
        for y in range(min(ys),max(ys)+1):
            xs=[]
            for (x0,y0),(x1,y1) in zip(pts,pts[1:]+pts[:1]):
                if (y0<=y<y1) or (y1<=y<y0): xs.append(x0+(y-y0)*(x1-x0)/(y1-y0))
            xs.sort()
            for a,b in zip(xs[::2],xs[1::2]): rect(round(a),y,round(b)-round(a),1,c)
    def ell(cx,cy,rx,ry,c):
        for y in range(cy-ry,cy+ry+1):
            for x in range(cx-rx,cx+rx+1):
                if ((x-cx)/rx)**2+((y-cy)/ry)**2<=1: dot(x,y,c)
    def text(x,y,s,c):
        for ch in s:
            for j,v in enumerate(genfont.F[ch].split()):
                for i in range(5):
                    if int(v,16)>>(4-i)&1: dot(x+i,y+j,c)
            x+=6
    r=random.Random(2)
    def clouds():
        for cx,cy in((60,14),(150,9),(228,20)):
            ell(cx,cy+2,20,4,LGY); ell(cx-8,cy,11,4,WHT); ell(cx+7,cy-1,12,5,WHT); ell(cx,cy-3,8,4,WHT)
    def window(x,y,w=16,h=12): rect(x,y,w,h,BLK); rect(x+1,y+1,w-2,h-2,YEL); rect(x+w//2-1,y+1,2,h-2,BLK)
    def door(x,y,w=18,h=22): rect(x,y,w,h,BLK); rect(x+1,y+1,w-2,h-1,BRN); dot(x+w-4,y+h//2,YEL); dot(x+w-4,y+h//2+1,YEL)
    def sign(x,y,t,c=SAND): rect(x,y,6*len(t)+14,13,BLK); rect(x+1,y+1,6*len(t)+12,11,c); text(x+8,y+3,t,BLK)
    def stone(x,y,w,h,c=LGY,d=DGY):
        rect(x,y,w,h,c)
        for j,yy in enumerate(range(y,y+h,6)):
            rect(x,yy,w,1,d)
            for xx in range(x+(j%2)*7,x+w,14): rect(xx,yy,1,min(6,y+h-yy),d)
    if kind==0:
        # sky
        ell(282,16,9,9,YEL)
        for cx,cy in((60,14),(150,9),(228,20)):
            ell(cx,cy+2,20,4,LGY); ell(cx-8,cy,11,4,WHT); ell(cx+7,cy-1,12,5,WHT); ell(cx,cy-3,8,4,WHT)
        # far mountains, hills, ground
        for cx,w,h in((20,44,26),(118,40,30),(170,50,38),(212,40,26),(318,46,32)):
            poly([(cx-w,62),(cx,62-h),(cx+w,62)],DGY); poly([(cx-w,62),(cx,62-h),(cx-6,62)],LGY)
            poly([(cx-w*8//h,70-h),(cx,62-h),(cx+w*8//h,70-h),(cx+2,68-h),(cx-3,71-h)],WHT)
        for cx,rx,ry in((40,90,10),(170,80,8),(290,90,11)): ell(cx,64,rx,ry,DGR)
        rect(0,62,W_,H_-62,GRN)
        for _ in range(260): dot(r.randrange(W_),r.randrange(66,H_),DGR)
        # road
        poly([(156,62),(168,62),(214,108),(112,108)],TAN)
        for _ in range(90):
            y=r.randrange(66,H_); t=(y-62)/46; dot(round(r.uniform(158-44*t,166+46*t)),y,r.choice([BRN,SAND]))
        # cottage in the distance
        rect(184,52,26,14,SAND); poly([(181,53),(197,42),(213,53)],RED); rect(194,57,5,9,BRN); rect(187,56,4,4,BLK); rect(203,56,4,4,BLK)
        # the inn
        for k,(x,y,n) in enumerate(((93,9,3),(97,5,3),(102,2,4))): ell(x,y,n,n-1,(DBL,BLU,LGR)[k])      # smoke
        rect(88,14,8,16,DGY); rect(87,13,10,2,LGY)
        rect(14,46,100,48,SAND)
        for x in(14,46,79,111): rect(x,46,3,48,BRN)
        for y in(46,68,92): rect(14,y,100,2,BRN)
        poly([(6,47),(26,18),(102,18),(122,47)],RED)
        for y in range(22,46,5):
            k=(y-18)/29*20; rect(round(26-k)+2,y,round(76+2*k)-4,1,BRN)
        for x in(22,55,88): rect(x,52,16,12,BLK); rect(x+1,53,14,10,YEL); rect(x+7,53,2,10,BLK); rect(x+1,57,14,1,BLK)
        for x in(22,90): rect(x,74,16,12,BLK); rect(x+1,75,14,10,YEL); rect(x+7,75,2,10,BLK)
        rect(54,72,18,22,BLK); rect(55,73,16,21,BRN); dot(68,84,YEL); dot(68,85,YEL)
        rect(47,27,32,13,BLK); rect(48,28,30,11,SAND); text(55,30,'INN',BLK)
        # the shop
        rect(214,48,94,46,LGY)
        for j,y in enumerate(range(48,94,6)):
            rect(214,y,94,1,DGY)
            for x in range(214+(j%2)*7,308,14): rect(x,y,1,6,DGY)
        poly([(206,49),(224,24),(298,24),(316,49)],BRN)
        for y in range(29,48,5):
            k=(y-24)/25*18; rect(round(224-k)+2,y,round(74+2*k)-4,1,BLK)
        rect(222,58,44,22,BLK); rect(223,59,42,20,BLK); rect(223,72,42,7,BRN)
        for x,c in((227,RED),(235,YEL),(243,GRN),(251,RED),(258,SAND)): ell(x,71,3,3,c)
        for i in range(6): poly([(220+i*8,54),(228+i*8,54),(228+i*8,64),(220+i*8,64)],RED if i%2==0 else WHT)
        rect(276,66,20,28,BLK); rect(277,67,18,27,BRN); dot(292,81,YEL); dot(292,82,YEL)
        rect(240,32,42,13,BLK); rect(241,33,40,11,SAND); text(249,35,'SHOP',BLK)
        # well, barrels
        for x in(204,216): ell(x,92,5,7,BRN); rect(x-5,88,11,1,DGY); rect(x-5,95,11,1,DGY); ell(x,86,5,2,TAN)
        ell(128,100,13,6,DGY); rect(115,92,27,8,LGY); ell(128,92,13,4,DGY); ell(128,92,10,3,BLK); rect(115,74,2,20,BRN); rect(139,74,2,20,BRN); poly([(111,76),(128,66),(145,76)],RED)
    elif kind==1:
        # a harbour
        clouds(); ell(40,20,9,9,YEL); rect(0,46,W_,30,BLU)
        for _ in range(130): x,y=r.randrange(W_),r.randrange(50,76); rect(x,y,r.choice([3,4,6]),1,(GRN,LGR,DBL)[(x//5+y//3)%3])
        poly([(236,48),(290,34),(330,48)],DGR); stone(272,12,14,30,WHT,LGY); rect(272,20,14,5,RED); rect(272,32,14,5,RED); rect(270,9,18,4,DGY); rect(274,3,10,6,YEL); poly([(271,3),(279,-3),(287,3)],RED)
        # a ship
        poly([(128,56),(206,56),(196,70),(138,70)],BRN); rect(128,56,78,2,TAN); rect(165,12,3,45,BRN); poly([(168,14),(168,50),(202,50)],WHT); poly([(164,18),(164,50),(134,50)],SAND); rect(166,6,10,5,RED)
        for x in(146,160,174,188): rect(x,61,4,4,BLK)
        # quay
        rect(0,74,W_,H_-74,TAN); rect(0,74,W_,2,BRN)
        for y in range(82,H_,8): rect(0,y,W_,1,BRN)
        for _ in range(40): x,y=r.randrange(W_),r.randrange(76,H_); rect(x,y,1,4,BRN)
        for x in(128,206): rect(x,68,6,14,BRN); rect(x,68,6,2,BLK)
        # inn
        rect(8,44,104,52,WHT); poly([(0,45),(18,20),(102,20),(120,45)],BLU); rect(8,66,104,2,LGY); rect(8,94,104,2,DGY)
        for y in range(25,44,5): k=(y-20)/25*18; rect(round(18-k)+2,y,round(84+2*k)-4,1,BLK)
        for x in(16,50,84): window(x,50)
        for x in(16,84): window(x,74)
        door(50,74); sign(43,28,'INN')
        # shop: a fish stall
        rect(232,52,80,44,BRN)
        for x in range(232,312,8): rect(x,52,1,44,BLK)
        for i in range(11): poly([(228+i*8,44),(236+i*8,44),(236+i*8,58),(228+i*8,58)],BLU if i%2==0 else WHT)
        rect(228,42,88,2,BRN); rect(238,62,44,18,BLK); rect(236,78,48,6,TAN)
        for x in(242,252,262,272): ell(x,74,4,2,LGY); rect(x+4,73,2,3,LGY); dot(x-2,74,BLK)
        door(290,70,16,26); sign(250,28,'SHOP'); rect(252,41,2,3,BRN); rect(286,41,2,3,BRN)
        for x in(214,222): ell(x,92,5,7,BRN); rect(x-5,88,11,1,DGY); rect(x-5,95,11,1,DGY); ell(x,86,5,2,TAN)
    elif kind==3:
        # camping, at night
        rect(0,0,W_,H_,DBL); ell(270,20,11,11,SAND); ell(265,17,10,10,DBL)
        for _ in range(80): dot(r.randrange(W_),r.randrange(52),r.choice([LGY,DGY,GRN]))
        for cx,w,h in((40,80,26),(150,90,34),(270,90,28)): poly([(cx-w,64),(cx,64-h),(cx+w,64)],BLK)
        rect(0,62,W_,H_-62,DGR)
        for _ in range(200): dot(r.randrange(W_),r.randrange(64,H_),r.choice([BLK,BRN]))
        for x,y in((6,70),(30,64),(62,66),(252,64),(282,68),(310,72),(228,61)):
            rect(x-1,y,4,8,BRN)
            for k in range(3): poly([(x-13+k*3,y+2-k*10),(x+1,y-18-k*10),(x+15-k*3,y+2-k*10)],DGR if k%2 else BLK)
        # tent
        poly([(60,98),(98,52),(136,98)],TAN); poly([(98,52),(136,98),(112,98)],BRN); poly([(86,98),(98,66),(108,98)],BLK); rect(97,46,2,8,BRN)
        # fire, and its light
        for _ in range(170):
            x,y=r.gauss(200,26),r.gauss(98,5)
            if 70<y<H_: dot(round(x),round(y),r.choice([TAN,BRN]))
        poly([(184,98),(190,95),(216,101),(212,105)],BRN); poly([(216,97),(211,94),(185,101),(188,105)],BRN)
        poly([(189,98),(193,80),(198,88),(202,70),(206,87),(210,82),(212,98)],RED); poly([(192,98),(195,84),(199,90),(202,74),(205,90),(208,86),(209,98)],LBL)
        for y in range(70,99):
            for x in range(185,215):
                if p[y][x]==LBL: p[y][x]=(LBL,BLU,LGR)[(y//3+abs(x-201)//2)%3]
    else:
        # a hill fort
        clouds()
        for cx,w,h in((30,70,44),(110,60,52),(190,80,58),(290,70,50)):
            poly([(cx-w,66),(cx,66-h),(cx+w,66)],DGY); poly([(cx-w,66),(cx,66-h),(cx-8,66)],LGY); poly([(cx-w*14//h,80-h),(cx,66-h),(cx+w*14//h,80-h),(cx+4,76-h),(cx-4,82-h)],WHT)
        rect(0,64,W_,H_-64,TAN); ell(60,66,120,6,DGR); ell(270,66,110,6,DGR); rect(0,66,W_,H_-66,TAN)
        for _ in range(240): dot(r.randrange(W_),r.randrange(68,H_),r.choice([BRN,DGY]))
        # keep
        stone(126,34,68,50); stone(114,18,24,66); stone(182,18,24,66)
        for x in range(112,140,8): rect(x,12,5,7,LGY); rect(x+5,16,1,3,DGY)
        for x in range(180,208,8): rect(x,12,5,7,LGY); rect(x+5,16,1,3,DGY)
        for x in range(140,182,8): rect(x,28,5,7,LGY)
        for x in(124,192): rect(x,32,4,12,BLK)
        ell(160,62,14,14,BLK); rect(146,62,29,22,BLK)
        for x in range(148,175,5): rect(x,50,1,32,DGY)
        for y in range(54,82,6): rect(147,y,27,1,DGY)
        for x in(125,193): rect(x,-2,1,15,BRN); poly([(x+1,-1),(x+14,3),(x+1,8)],RED)
        poly([(148,84),(174,84),(214,108),(112,108)],SAND)
        for _ in range(60): y=r.randrange(86,H_); t=(y-84)/24; dot(round(r.uniform(148-34*t,174+38*t)),y,BRN)
        # inn
        stone(6,50,94,46,LGY); poly([(0,51),(16,28),(90,28),(106,51)],DGY)
        for y in range(33,50,5): k=(y-28)/23*16; rect(round(16-k)+2,y,round(74+2*k)-4,1,BLK)
        for x in(14,76): window(x,64)
        door(44,72,18,24); sign(37,36,'INN'); rect(84,18,8,14,DGY); ell(88,13,4,3,LGR); ell(93,8,3,2,LGR)
        # the smith's shop
        rect(222,50,90,46,BRN)
        for y in range(54,96,6): rect(222,y,90,1,BLK)
        poly([(214,51),(230,28),(304,28),(320,51)],RED)
        for y in range(33,50,5): k=(y-28)/23*16; rect(round(230-k)+2,y,round(74+2*k)-4,1,BRN)
        rect(230,60,40,36,BLK); ell(250,82,10,8,RED); ell(250,83,9,7,BLU); ell(250,84,6,5,DBL); ell(250,85,3,3,GRN); rect(238,90,26,6,DGY)
        door(282,70,18,26); sign(246,36,'SHOP')
        for x in(274,278): rect(x,62,1,16,LGY); rect(x-1,74,3,1,YEL)
    if lands.LAND==1 and kind<3:        # the desert: sand for grass, mud-brick, and pyramids on the skyline
        sub={DGR:TAN,RED:SKIN} if kind else {GRN:SAND,DGR:TAN,RED:SKIN}
        for y in range(H_):
            for x in range(W_):
                p[y][x]=sub.get(p[y][x],p[y][x])
                if kind==0 and 34<=y<64 and 156<=x<=212 and abs(x-184)<=(y-34)*.95 and p[y][x] not in (SAND,TAN,SKIN,BRN,BLK,YEL): p[y][x]=SKIN if x<184 else BRN
    if lands.LAND in(2,3) and kind<3:         # snow on everything; or ash, under a dark sky
        sub=(({GRN:WHT,DGR:LGY,RED:WHT,TAN:LGY},{DGR:WHT,TAN:LGY,RED:BRN},{TAN:WHT,DGR:WHT,RED:SKIN}),({GRN:DGY,DGR:BRN,LBL:BRN,WHT:RED},{DGR:DGY,LBL:BRN,WHT:LGY},{LBL:BRN,DGR:BLK,TAN:DGY,WHT:RED}))[lands.LAND-2][kind]
        for q in p: q[:]=[sub.get(c,c) for c in q]
    # and you
    for j,l in enumerate(HERO):
        for i,ch in enumerate(l):
            if ch!='.': dot(156+i,82+j,HKEY[ch])
    return p
# colours that change. For each picture, two sets of three: the numbers of the colours, and what they take turns at being.
# (Nothing else in the picture can use them, nor text, which uses SAND, WHT and YEL; nor you)
FIRE=(RED,SKIN,YEL); NO=((BLK,)*3,(BLK,)*3)
ANIM=[((DBL,BLU,LGR),(LGY,LBL,LBL)),NO],[((GRN,LGR,DBL),(BLU,LBL,LBL)),NO],[((BLU,DBL,GRN),FIRE),((LGR,)*3,(LGY,LBL,LBL))],[((LBL,BLU,LGR),FIRE),((LGY,DGY,GRN),(WHT,LGY,DBL))]
def towns(M):
    t=[(x,y) for y,l in enumerate(M) for x,c in enumerate(l) if c in 'T@W']; t.sort(key=lambda p:M[p[1]][p[0]]!='@')
    return t
def xy(p): return p[0]*24,p[1]*24+12*(p[0]&1)
def rumours(t):
    """each town tells of the next on a tour of them all"""
    tour=[0]
    while len(tour)<len(t): tour.append(min((i for i in range(len(t)) if i not in tour),key=lambda i:math.dist(xy(t[tour[-1]]),xy(t[i]))))
    o={}
    for a,b in zip(tour,tour[1:]+tour[:1]):
        (x,y),(u,v)=xy(t[a]),xy(t[b]); d=math.hypot(u-x,v-y); w='EAST SOUTHEAST SOUTH SOUTHWEST WEST NORTHWEST NORTH NORTHEAST'.split()[round(math.atan2(v-y,u-x)/(math.pi/4))%8]
        o[a]=(b,w,d)
    return o
def heading(a,b):
    (x,y),(u,v)=xy(a),xy(b); return 'EAST SOUTHEAST SOUTH SOUTHWEST WEST NORTHWEST NORTH NORTHEAST'.split()[round(math.atan2(v-y,u-x)/(math.pi/4))%8],math.hypot(u-x,v-y)
def sort(M,p,sea='~-'):
    """0 village, 1 harbour, 2 hill fort"""
    n=[M[y][x] for y in range(p[1]-4,p[1]+5) for x in range(p[0]-4,p[0]+5)]
    return 2 if sum(c in 'hm' for c in n)>=10 else 1 if sum(c in sea for c in n)>=10 else 0
def land(L):
    """towns, names, sorts and rumours of a land. In others than the first, town 0 isn't on the map: it's just the name of
    the one you're taken to if you lose a battle"""
    M=open(SRC+lands.MAPS[L]).read().split(); t=towns(M); nm=[NAMES,DNAMES,NNAMES,ANAMES,['THE DARK']][L][:len(t)]; assert len(nm)==len(t),'too many towns for the names in gentown.py'
    ru=rumours(t); w=[(l.index('W'),y) for y,l in enumerate(M) if 'W' in l]
    kinds=[2 if p in w else sort(M,p,'~' if L==3 else '~-') for p in t]; tell=['%s LIES %sTO THE %s.'%(nm[ru[i][0]],'FAR ' if ru[i][2]>700 else '',ru[i][1]) for i in range(len(t))]
    if L: t=[(255,255)]+t; nm=nm[:1]+nm; kinds=[0]+kinds; tell=['']+tell
    port=t[1] if L else min((p for p,k in zip(t,kinds) if k==1),key=lambda p:math.dist(p,t[0]))
    if 0<L<lands.NSEA: assert kinds[1]==1,'the port has to be a harbour'
    return t,nm,kinds,tell,port
def wrap(ls):
    """lines of a message, filled out to the width of the screen. One that ends with a question mark ends its line"""
    import textwrap; o=[]; t=''
    for x in ls:
        t=(t+' '+x).strip()
        if x[-1]=='?': o+=textwrap.wrap(t,51); t=''
    o+=textwrap.wrap(t,51) if t else []; assert len(o)<=2,o; return o
def size(o):
    """bytes in some assembly"""
    n=0
    for l in o.split('\n'):
        if not l or l[0]=='*': continue
        f=l[8:].split(None,1)
        if len(f)<2: continue
        n+={'fcc':lambda a:len(a.strip())-2,'fcb':lambda a:a.count(',')+1,'fdb':lambda a:2*(a.count(',')+1)}.get(f[0],lambda a:0)(f[1])
    return n
def padded(make):
    """make(land), with room for what any land has"""
    o=[make(L) for L in range(len(lands.MAPS))]; z=max(map(size,o)); n=z-size(o[lands.LAND])
    return o[lands.LAND]+''.join('        fcb     '+','.join(['0']*min(16,n-k))+'\n' for k in range(0,n,16))
def main():
    M=open(SRC+'map.txt').read().split(); T=[land(L) for L in range(len(lands.MAPS))]; t,nm,kinds,_,_=T[0]; NT=max(len(x[0]) for x in T)
    find=lambda c:[(l.index(c),y) for y,l in enumerate(M) if c in l]
    cave=find('C'); w=find('W'); assert len(cave)==1 and len(w)==1,'map.txt needs one W (the warden\'s town) and one C (the cave)'
    cave=cave[0]; wi=t.index(w[0]); hd,d=heading(t[0],t[wi])
    fc=lambda n,x:n.ljust(8)+'fcc     "%s"\n        fcb     0\n'%x
    def lst(n,*ls):
        o=n.ljust(8)
        for i,x in enumerate(wrap(ls)): assert len(x)<=51,x; o+=('' if i==0 else '        ')+'fcb     %sMSGY+%d,1,$77\n        fcc     "%s"\n'%('0,' if i else '',10*i,x)
        return o+'        fcb     0,255\n'
    # for the main program: where the towns are and what they're called, and the quest so far
    o='* Generated by tools/gentown.py\nCAVEC   equ     %d\nCAVER   equ     %d\nPORTC   equ     %d\nPORTR   equ     %d\n'%(cave+T[lands.LAND][4])
    def names(L):
        t,nm=T[L][:2]; o=''
        for i in range(NT): x,y=t[i] if i<len(t) else (255,255); o+='        fcb     %d,%d\n        fdb     tn%d\n'%(x,y,min(i,len(t)-1))
        return o+''.join(fc('tn%d'%i,n) for i,n in enumerate(nm))
    open(SRC+'townn.asm','w').write('* Generated by tools/gentown.py\ntnames\n'+padded(names))
    o+='qtab    fdb     qt0,qt1,qt2,qt3,qt4,qt5,qt6,qt7,qt8\n'
    for i,x in enumerate(['TALK TO THE FOLK OF %s.'%nm[0],'FIND THE WARDEN OF %s.'%nm[wi],'FIND THE CAVE, AND SLAY THE DRAGON.','TAKE THE SUNSTONE TO %s.'%nm[0],'TALK TO THE ELDER OF %s.'%nm[0],'BRING THE OTHER THREE STONES TO %s.'%nm[0],"FIND THE STAIR IN THE DRAGON'S LAIR.",'GO HOME TO %s.'%nm[0],'YOU SAVED THE FOUR LANDS!']): assert len(x)<=51; o+=fc('qt%d'%i,x)
    o+='* colours that change: see ANIM in gentown.py\nanims\n'
    for k,a in enumerate(ANIM): o+='        fcb     '+','.join(str(v) for i,c in a for v in (*i,*(gime(PAL[BRN if x==LBL and lands.LAND==3 and k in(0,2) else x]) for x in c)))+'\n'
    open(SRC+'towna.asm','w').write(o)
    # for bank B
    o='* Generated by tools/gentown.py\nTOWNH   equ     %d             rows in the pictures\nWARDEN  equ     %d\n* column, row, name, rumour, sort\ntowntab\n'%(H_,wi if lands.LAND==0 else 1)
    def town(L):
        t,nm,kinds,tell,_=T[L]; o=''
        for i in range(NT): k=min(i,len(t)-1); x,y=t[i] if i<len(t) else (255,255); o+='        fcb     %d,%d\n        fdb     tnam%d,trum%d\n        fcb     %d\n'%(x,y,k,k,kinds[k])
        for i in range(len(t)): assert len(tell[i])<=51,tell[i]; o+=fc('tnam%d'%i,nm[i])+(fc('trum%d'%i,tell[i]) if tell[i] else 'trum%d\n        fcb     0\n'%i)
        to=[k for k in range(lands.NSEA) if k!=L][:3]
        return o+lst('t_sail','PAY 50 GOLD, AND SAIL WHERE?',' '.join('%d %s'%(i+1,lands.NAMES[k]) for i,k in enumerate(to))+' %d STAY'%(len(to)+1))+'dests   fcb     '+','.join(map(str,to))+'\n'
    o+=padded(town)
    o+=lst('q_home','THE ELDER SAYS: FIND THE WARDEN OF','%s, %sTO THE %s.'%(nm[wi],'FAR ' if d>700 else '',hd))
    o+=lst('q_hcav',"THE ELDER SAYS: THE DRAGON'S CAVE IS",'IN THE MOUNTAINS TO THE %s.'%heading(t[0],cave)[0])
    o+=lst('q_wcav',"THE WARDEN SAYS: THE DRAGON'S CAVE IS",'TO THE %s.'%heading(t[wi],cave)[0])
    o+=lst('q_key','THE WARDEN GIVES YOU AN IRON KEY, AND',"MARKS THE DRAGON'S CAVE ON YOUR MAP.")
    o+=lst('q_hail','ALL HAIL THE HERO OF THE FOUR LANDS!')
    open(SRC+'townb.asm','w').write(o)
    return dict(zip(nm,zip(t,kinds))),nm[wi],cave,hd,heading(t[wi],cave)
def pictures():
    """packed, with room for any land's"""
    was=lands.LAND; o=[]
    for lands.LAND in range(len(lands.MAPS)): o.append([pack([b for r in picture(k) for b in rowbytes(r)],160) for k in range(4)])
    lands.LAND=was; return [p+[0]*(max(len(q[k]) for q in o)-len(p)) for k,p in enumerate(o[was])]
if __name__=='__main__': print(main())

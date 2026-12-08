# SPDX-License-Identifier: GPL-3.0-or-later
"""Generate src/towndat.asm: the town picture, and each town's name and rumour."""
import os,math,random
import gengfx as G, genfont
from gengfx import *
W_,H_=320,108
NAMES='MILLBROOK ASHFORD THORNWICK SALTMERE OAKHAVEN REDFERN STONEGATE WESTMARCH DUNMOOR FOXHOLLOW LARKSTEAD GREYWATER'.split()
def picture():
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
    for _ in range(260): dot(r.randrange(W_),r.randrange(66,H_),r.choice([LGR,DGR]))
    # road
    poly([(156,62),(168,62),(214,108),(112,108)],TAN)
    for _ in range(90):
        y=r.randrange(66,H_); t=(y-62)/46; dot(round(r.uniform(158-44*t,166+46*t)),y,r.choice([BRN,SAND]))
    # cottage in the distance
    rect(184,52,26,14,SAND); poly([(181,53),(197,42),(213,53)],RED); rect(194,57,5,9,BRN); rect(187,56,4,4,DBL); rect(203,56,4,4,DBL)
    # the inn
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
    rect(222,58,44,22,BLK); rect(223,59,42,20,DBL); rect(223,72,42,7,BRN)
    for x,c in((227,RED),(235,YEL),(243,GRN),(251,RED),(258,SAND)): ell(x,71,3,3,c)
    for i in range(6): poly([(220+i*8,54),(228+i*8,54),(228+i*8,64),(220+i*8,64)],RED if i%2==0 else WHT)
    rect(276,66,20,28,BLK); rect(277,67,18,27,BRN); dot(292,81,YEL); dot(292,82,YEL)
    rect(240,32,42,13,BLK); rect(241,33,40,11,SAND); text(249,35,'SHOP',BLK)
    # well, barrels
    for x in(204,216): ell(x,92,5,7,BRN); rect(x-5,88,11,1,DGY); rect(x-5,95,11,1,DGY); ell(x,86,5,2,TAN)
    ell(128,100,13,6,DGY); rect(115,92,27,8,LGY); ell(128,92,13,4,DGY); ell(128,92,10,3,DBL); rect(115,74,2,20,BRN); rect(139,74,2,20,BRN); poly([(111,76),(128,66),(145,76)],RED)
    # and you
    for j,l in enumerate(HERO):
        for i,ch in enumerate(l):
            if ch!='.': dot(156+i,82+j,HKEY[ch])
    return p
def rle(b):
    o=[];i=0;lit=[]
    def flush():
        nonlocal lit
        while lit: o.append(128+len(lit[:127])); o.extend(lit[:127]); lit=lit[127:]
    def ext(f):
        n=0
        while n<63 and i+n<len(b) and f(i+n): n+=1
        return n
    while i<len(b):
        c=ext(lambda k:k>=160 and b[k]==b[k-160]); n=ext(lambda k:b[k]==b[i])
        if c>=2 and c>=n-1: flush(); o.append(64+c); i+=c
        elif n>=3: flush(); o+=[n,b[i]]; i+=n
        else: lit.append(b[i]); i+=1
    flush(); return o+[0]
def towns(M):
    t=[(x,y) for y,l in enumerate(M) for x,c in enumerate(l) if c in 'T@']; t.sort(key=lambda p:M[p[1]][p[0]]!='@')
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
def main():
    p=picture(); pic=rle([b for r in p for b in rowbytes(r)])
    M=open(SRC+'map.txt').read().split('\n')[:64]; t=towns(M); nm=[NAMES[i%len(NAMES)] for i in range(len(t))]; ru=rumours(t)
    o='* Generated by tools/gentown.py\nTOWNH   equ     %d             rows in the picture\n* column, row, name, rumour\ntowntab\n'%H_
    for i,(x,y) in enumerate(t): o+='        fcb     %d,%d\n        fdb     tnam%d,trum%d\n'%(x,y,i,i)
    for i in range(len(t)):
        b,w,d=ru[i]; s='%s LIES %sTO THE %s.'%(nm[b],'FAR ' if d>500 else '',w); assert len(s)<=38,s
        o+='tnam%d   fcc     "%s"\n        fcb     0\ntrum%d   fcc     "%s"\n        fcb     0\n'%(i,nm[i],i,s)
    o+='* the picture, packed: n,byte = n of it; 64+n = n bytes the same as the\n* row above; 128+n = n bytes as they are; 0 = end\ntownpic\n'+fcb(pic)
    open(SRC+'towndat.asm','w').write(o); return len(pic),list(zip(nm,t)),[ (nm[a],nm[b],w,round(d)) for a,(b,w,d) in ru.items()]
if __name__=='__main__':
    for l in main(): print(l)

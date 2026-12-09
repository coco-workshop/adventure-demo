# SPDX-License-Identifier: GPL-3.0-or-later
"""Roads, dangerous places and things hidden: src/deckf.asm (for bank F: what's put on each land's map when it's loaded), src/hidg.asm (for bank
G) and src/roadart.asm (for the main program)."""
import gengfx as G, collections
import random,math,heapq
from gengfx import *
from genmap import around
import gentown,genitems,lands
#      for each land: how many towns roads go to, and how many roads go nowhere in particular
NET=[(11,4),(7,3),(7,3),(7,3)]
#      what's hidden, where those end and then in each dangerous place; and what's on the isles (Y in the maps). Gold, a thing, or...
HID=[[60,'RING OF WITS',80,'SILVER AMULET', 120,'STEEL HELM','SWIFT BOOTS'],[120,'RING OF GRACE',150,200,'ELVEN CLOAK','RING OF LIFE'],[150,'HELM OF SIGHT',180,220,'RING OF VIGOR','HEART AMULET'],[180,"GIANT'S GLOVES",200,250,'RING OF MIGHT','WARD SHIELD']]
ISLE=[['GAUNTLETS',150,'RING OF GRACE',200],[200,'RING OF LIFE',250],[220,'SCARAB AMULET',250],[250,'RING OF VIGOR',250]]
NHID=8; COST={'.':1,'T':1,'@':1,'W':1,'s':1.3,'f':1.6,'h':2.6,'m':9}
def maps(L): return open(SRC+lands.MAPS[L]).read().split()
CACHE={}
def plan(L):
    """-> strokes [[hex,hex,...],...], dead ends, centres of dangerous places"""
    if L in CACHE: return CACHE[L]
    M=maps(L); r=random.Random(100+L); nz=[[r.choice((.6,1,1,2)) for _ in range(128)] for _ in range(128)]; T=[t for t in gentown.land(L)[0] if t[0]<255]; road=set(); S=[]
    def path(a,goal,merge=True):
        d={a:0}; pr={}; q=[(0,a)]
        while q:
            c,p=heapq.heappop(q)
            if c>d[p]: continue
            if goal(p) and p!=a: break
            for n in around(*p):
                k=M[n[1]][n[0]]
                if k not in COST: continue
                w=COST[k]*nz[n[1]][n[0]]
                if n in road: w=.15 if merge else 99
                elif p not in road and any(x in road for x in around(*n) if x!=p): w+=3
                elif p in road and sum(x in road for x in around(*n))>1: w+=3
                if c+w<d.get(n,1e9): d[n]=c+w; pr[n]=p; heapq.heappush(q,(c+w,n))
        else: return None
        o=[p]
        while o[-1]!=a: o.append(pr[o[-1]])
        return o[::-1]
    start=gentown.land(L)[4] if L else T[0]; on={start}; n,dead=NET[L]
    want=sorted((t for t in T if t!=start),key=lambda t:math.dist(t,start)); want=[t for i,t in enumerate(want) if i%3!=2][:n-1]
    for t in want:
        p=path(t,lambda x:x in road or x==start)
        if not p or len(p)>75: continue
        S.append(p); road|=set(p); on.add(t)
    ends=[]; tries=0
    while len(ends)<dead:
        tries+=1; assert tries<4000
        a=r.choice(sorted(road)); x=(a[0]+r.randint(-13,13),a[1]+r.randint(-13,13))
        if not(6<x[0]<121 and 6<x[1]<121) or M[x[1]][x[0]] not in '.sfh' or min(math.dist(x,q) for q in road)<6 or min(math.dist(x,t) for t in T)<6: continue
        p=path(x,lambda q:q in road)
        if p and 7<=len(p)<=18 and sum(q in road for h in p[:-1] for q in around(*h))<=2: S.append(p); road|=set(p); ends.append(x)
    zones=[]; c=[(x,y) for y in range(10,118) for x in range(10,118) if M[y][x] in 'fhm']; tries=0
    while len(zones)<3:
        tries+=1; assert tries<9000,L; z=r.choice(c)
        if min(math.dist(z,t) for t in T)>10 and min(math.dist(z,q) for q in road)>7 and all(math.dist(z,o)>18 for o in zones) and sum(M[z[1]+j][z[0]+i] in 'fhm' for j in range(-5,6) for i in range(-5,6))>70: zones.append(z)
    CACHE[L]=S,ends,zones,road,on; return CACHE[L]
def isles(L): return [(x,y) for y,l in enumerate(maps(L)) for x,c in enumerate(l) if c=='Y']
# a stretch of road in each direction, from the middle of a hex to its edge, and no farther: {(x,y): colour}
COL=[(BRN,TAN),(BRN,TAN),(DGY,TAN),(BLK,LGY),(BRN,TAN)]
def inside(x,y): return 0<=y<H and 8-2*K0[y]<=x<=23+2*K0[y]         # (two pixels too far on the right, to be the same both ways round)
def spur(d):
    """north (0), northeast (1) or northwest (2). The rest are these, upside down"""
    dx,dy=[(0,-24),(24,-12),(24,-12)][d]; e,f=COL[lands.LAND]; ln=math.hypot(dx,dy); o={}
    for rad,c in((2.9,e),(1.9,f)):
        for k in range(0,61):
            t=k/100; w=2.2*math.sin(2*math.pi*t) if d else 2*math.sin(math.pi*t)**2; x=15.5+dx*t-dy/ln*w; y=11.5+dy*t+dx/ln*w
            for j in range(-4,5):
                for i in range(-4,5):
                    X,Y=round(x+i),round(y+j)
                    if math.hypot(X-x,Y-y)<=rad and inside(X,Y): o[X,Y]=c
    return {(31-x,y):c for (x,y),c in o.items()} if d==2 else o
TURN=[(0,0),(1,0),(1,1),(0,1),(2,1),(2,0)]      # for each way: which, upside down?
def bits(d):
    """-> first row, rows, bytes. For each row: where it starts, how many whole bytes, and $80 if there's half a one first and $40 last"""
    p=spur(d); Y=sorted({y for _,y in p}); o=[]
    for y in range(Y[0],Y[-1]+1):
        xs=sorted(x for x,b in p if b==y); assert xs==list(range(xs[0],xs[-1]+1)),(d,y,xs); a,b=xs[0]//2,xs[-1]//2; by=[p.get((2*k,y),0)<<4|p.get((2*k+1,y),0) for k in range(a,b+1)]; f=xs[0]&1; l=1-(xs[-1]&1)
        o+=[a,f<<7|l<<6|len(by)-f-l]+by
    return Y[0],Y[-1]-Y[0]+1,o
def drawn():
    """the six, as they're drawn: {(x,y): colour}"""
    return [{(x,23-y if ud else y):c for (x,y),c in spur(u).items()} for u,ud in TURN]

# --- road tiles: whole hexes with the road in, for the commonest ways roads
#     go through each terrain. They live in page $36, after the status bar's
#     work space (see roadtile in bankf.asm)
NRT=17; RTOFF=0x0C80
def combos(L):
    M=maps(L); R={h for s in plan(L)[0] for h in s}; c=collections.Counter()
    for (x,y) in R:
        t=M[y][x]
        if t in '~-s.fhm': c[(t,sum(1<<i for i,n in enumerate(around(x,y)) if n in R))]+=1
    return c
def tidy(L,t,m):
    """terrain t's tile, with a road toward the neighbours in mask m; what's on it moved out of the way"""
    log={}; orig=G.put
    def put(tt,x,y,pic,key):
        e=log.setdefault(id(tt),[[r[:] for r in tt],[]]); e[1].append((x,y,pic,key)); orig(tt,x,y,pic,key)
    G.put=put
    try: T={x[0]:x for x in G.tiles()}
    finally: G.put=orig
    tt=T[t][3]; SP=drawn(); road={}
    for i in range(6):
        if m>>i&1: road.update({k:v for k,v in SP[i].items() if 0<=k[0]<32 and 0<=k[1]<24})
    near=set(road)
    if id(tt) in log:
        base,puts=log[id(tt)]; px=[r[:] for r in base]; used=set(); keep=[]; moved=[]
        F=lambda x,y,pic:{(x+i,y+j) for j,l in enumerate(pic) for i,ch in enumerate(l) if ch!=' '}
        for x,y,pic,key in puts:
            f=F(x,y,pic)
            if f&near: moved.append((x,y,pic,key))
            else: keep.append((x,y,pic,key)); used|=f
        for x,y,pic,key in moved:      # somewhere nearby that's clear of the road
            best=None
            for ny in range(0,24):
                for nx in range(0,32):
                    f=F(nx,ny,pic)
                    if f&near or sum(G.lies(a,b) for a,b in f)<len(f)*3//4: continue
                    ov=len(f&used)
                    if ov>len(f)//2: continue
                    sc=(nx-x)**2+(ny-y)**2+ov*4
                    if best is None or sc<best[0]: best=(sc,nx,ny,f)
            if best: keep.append((best[1],best[2],pic,key)); used|=best[3]
        keep.sort(key=lambda p:p[1])
        for x,y,pic,key in keep: orig(px,x,y,pic,key)
    else: px=[r[:] for r in tt]
    for (x,y),v in road.items(): px[y][x]=v
    return px
def tbytes(px):
    B=[G.rowbytes(r) for r in px]; b=[]
    for y in range(24): b+=B[y][4-G.K0[y]:4]
    for s in(4,8):
        for y in range(24): b+=B[y][s:s+4]
    for y in range(24): b+=B[y][12:12+G.K3[y]]
    return b
def page36(L):
    """page $36 from RTOFF: NRT (terrain, ways) keys, 255 if not used; then the tiles"""
    top=[k for k,_ in combos(L).most_common(NRT)] if L<lands.NSEA else []
    keep=lands.LAND
    try:
        lands.LAND=L; order=[x[0] for x in G.tiles()]
        keys=[];tl=[]
        for t,m in top: keys+=[order.index(t),m]; tl+=tbytes(tidy(L,t,m))
    finally: lands.LAND=keep
    keys+=[255,255]*(NRT-len(top)); tl+=[0]*(288*(NRT-len(top)))
    return bytes(RTOFF)+bytes(keys)+bytes(tl)
def main():
    def deck(L):
        if L>=lands.NSEA: return 'roads   fcb     255,255\n        fcb     255,255\n'
        S,ends,zones,_,_=plan(L); o='roads\n'
        for p in S:
            ds=[around(*a).index(b) for a,b in zip(p,p[1:])]; ds+=[0]*(len(ds)%2); o+='        fcb     %d,%d,%d\n'%(*p[0],len(p)-1)+fcb([a<<4|b for a,b in zip(ds[::2],ds[1::2])])
        return o+'        fcb     255,255\n'+''.join('        fcb     %d,%d\n'%z for z in zones)+'        fcb     255,255\n'
    open(SRC+'deckf.asm','w').write('* Generated by tools/genroads.py: where roads begin, how many steps they go\n* and which ways; then the middles of dangerous places\n'+gentown.padded(deck))
    I={x[0]:i+1 for i,x in enumerate(genitems.ITEMS)}
    def hid(L):
        o='hidden\n'; e=[]; y=[]
        if L<lands.NSEA:
            _,ends,zones,_,_=plan(L); e=list(zip(ends+zones,HID[L])); y=list(zip(isles(L),ISLE[L])); assert len(e)==len(HID[L])<=NHID and len(y)==len(ISLE[L])<=4,(L,len(e),len(y))
        for l,n in((e,NHID),(y,4)):
            for i in range(n): p,t=l[i] if i<len(l) else ((255,255),0); o+='        fcb     %d,%d,%d,%d\n'%(*p,isinstance(t,str),I.get(t,t))
        return o
    open(SRC+'hidg.asm','w').write('* Generated by tools/genroads.py: things hidden, and things on isles: where;\n* 0 gold, 1 a thing; how much, or which\nNHID    equ     %d\n'%NHID+hid(lands.LAND))
    o='* Generated by tools/genroads.py\nROADC   equ     $%X%X             on the zoomed-out map\n'%((COL[lands.LAND][1],)*2)
    o+='* for each way: pixels, first row, which way the rows go, and how many\nrdtab\n'
    for u,ud in TURN: y,h,_=bits(u); o+='        fdb     rd%d\n        fcb     %d,%d,%d\n'%(u,23-y if ud else y,255 if ud else 1,h)
    for u in range(3): o+='rd%d\n'%u+fcb(bits(u)[2])
    open(SRC+'roadart.asm','w').write(o)
    return None
if __name__=='__main__':
    for L in range(4):
        S,e,z,road,on=plan(L); print(L,len(S),'roads',len(road),'hexes',len(on),'towns',e,z,'forks',sum(sum(n in road for n in around(*h))>2 for h in road))
    main(); print([(len(bits(u)[2]),bits(u)[:2]) for u in range(3)])

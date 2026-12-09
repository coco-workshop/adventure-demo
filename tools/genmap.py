# SPDX-License-Identifier: GPL-3.0-or-later
"""Make a random island: src/map.txt (128x128, edit it by hand freely).
Usage: python3 tools/genmap.py [seed]"""
import os,random,sys,math
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N=128; TOWNS=20; APART=15       # towns, and the least distance between them
def noise(rnd,cell):
    g=[[rnd.random() for _ in range(N//cell+3)] for _ in range(N//cell+3)]
    def f(x,y):
        x/=cell;y/=cell;i,j=int(x),int(y);u,v=x-i,y-j;u=u*u*(3-2*u);v=v*v*(3-2*v)
        return (g[j][i]*(1-u)+g[j][i+1]*u)*(1-v)+(g[j+1][i]*(1-u)+g[j+1][i+1]*u)*v
    return f
def around(x,y): return [(x+a,y+b) for a,b in([(0,-1),(1,-1),(1,0),(0,1),(-1,0),(-1,-1)] if x%2==0 else [(0,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0)])]
def reach(m,s):
    seen={s};q=[s]
    for p in q:
        for x,y in around(*p):
            if 0<=x<N and 0<=y<N and (x,y) not in seen and m[y][x] in 's.fhmT@': seen.add((x,y)); q.append((x,y))
    return seen
def gen(seed):
    rnd=random.Random(seed)
    h=[noise(rnd,c) for c in(30,14,6)];w=[noise(rnd,c) for c in(16,6)];mt=noise(rnd,18)
    C=(N-1)/2; m=[]
    for y in range(N):
        row=[]
        for x in range(N):
            d=max(abs(x-C),abs(y-C))/C; d=.6*d+.4*min(1.2,math.hypot(x-C,y-C)/C)
            e=.5*h[0](x,y)+.32*h[1](x,y)+.18*h[2](x,y)+.15-.8*d**5
            f=.55*w[0](x,y)+.45*w[1](x,y); k=e+.25*(mt(x,y)-.5)
            if min(x,y,N-1-x,N-1-y)<3: t='~'
            elif e<.37:t='~'
            elif e<.42:t='-'
            elif e<.45:t='s'
            elif k>.80:t='m'
            elif k>.715:t='h'
            elif f>.53:t='f'
            else:t='.'
            row.append(t)
        m.append(row)
    # clear single odd hexes: prettier, and packs smaller
    for _ in range(2):
        n=[r[:] for r in m]
        for y in range(3,N-3):
            for x in range(3,N-3):
                a=[m[j][i] for i,j in around(x,y)]
                if m[y][x] not in a: n[y][x]=max(sorted(set(a)),key=a.count)
        m=n
    # towns on grass that can all be walked between; the one nearest the middle is the start (@)
    g=[(x,y) for y in range(N) for x in range(N) if m[y][x]=='.']; g.sort(key=lambda p:math.dist(p,(C,C)))
    s=g[0]; land=reach(m,s); m[s[1]][s[0]]='@'; towns=[s]; rnd.shuffle(g)
    for p in g:
        if len(towns)<TOWNS and p in land and all(math.dist(p,t)>APART for t in towns): towns.append(p); m[p[1]][p[0]]='T'
    # the warden's town is the furthest from the start of those near hills; the cave is deep in mountains,
    # well away from both
    def near(p,cs,k): return sum(m[j][i] in cs for j in range(p[1]-k,p[1]+k+1) for i in range(p[0]-k,p[0]+k+1) if 0<=i<N and 0<=j<N)
    w=max((t for t in towns[1:] if near(t,'hm',6)>=8),key=lambda t:math.dist(t,s)); m[w[1]][w[0]]='W'
    mts=[(x,y) for y in range(N) for x in range(N) if m[y][x]=='m' and near((x,y),'m',3)>=24]
    c=max(mts,key=lambda p:min(math.dist(p,s),math.dist(p,w))); m[c[1]][c[0]]='C'
    # dungeons: an old mine and a goblin warren in the hills, a crypt on the grass, a den in the forest
    rr=random.Random(seed+99); at=[c]
    for ch,ter,lo,hi in(('3','f',10,20),('2','.',16,32),('4','h',20,60),('1','h',20,60)):
        o=[(x,y) for (x,y) in sorted(land) if m[y][x]==ter and near((x,y),ter,1)>=6 and lo<=math.dist((x,y),s)<=hi and all(math.dist((x,y),t)>4 for t in towns) and all(math.dist((x,y),a)>18 for a in at)]
        p=rr.choice(o); at.append(p); m[p[1]][p[0]]=ch
    # four little islands out at sea, for those with a boat; shrines (+) and treasures (X), there and on the mainland
    def ring(p,k):
        f={p}
        for _ in range(k): f|={q for a in f for q in around(*a) if 0<=q[0]<N and 0<=q[1]<N}
        return f
    sea=[(x,y) for y in range(9,N-9) for x in range(9,N-9) if all(m[j][i] in '~-' for i,j in ring((x,y),4))]; isl=[]
    while len(isl)<4:
        p=max(sea,key=lambda q:min([math.dist(q,i) for i in isl]+[rr.random()*9+20])); sea.remove(p)
        if all(math.dist(p,i)>12 for i in isl): isl.append(p)
    for k,p in enumerate(isl):
        for x,y in ring(p,3): m[y][x]='-'
        for x,y in ring(p,2): m[y][x]='s' if rr.random()<.8 else '-'
        for x,y in ring(p,1): m[y][x]=rr.choice('.f')
        q=around(*p)[rr.randrange(6)]; m[q[1]][q[0]]='X'; m[p[1]][p[0]]='+' if k<3 else 'f'
    spots=[q for q in sorted(land) if m[q[1]][q[0]] in 'fmh' and all(math.dist(q,t)>6 for t in towns) and all(math.dist(q,a)>6 for a in at)]; got=[]
    for ch in '+++XX':
        p=max(rr.sample(spots,60),key=lambda q:min([math.dist(q,g) for g in got]+[math.dist(q,s)])); got.append(p); m[p[1]][p[0]]=ch
    return m,towns,land
def desert(seed):
    """the Burning Sands: sand, dunes and mesas, with oases. @ is the port"""
    rnd=random.Random(seed); h=[noise(rnd,c) for c in(26,12,6)]; w=[noise(rnd,c) for c in(13,6)]; mt=noise(rnd,15); C=(N-1)/2; m=[]
    for y in range(N):
        row=[]
        for x in range(N):
            d=max(abs(x-C),abs(y-C))/C; d=.5*d+.5*min(1.2,math.hypot(x-C,y-C)/C)
            e=.5*h[0](x,y)+.32*h[1](x,y)+.18*h[2](x,y)+.2-.85*d**5; f=.6*w[0](x,y)+.4*w[1](x,y); k=e+.3*(mt(x,y)-.5)
            row.append('~' if min(x,y,N-1-x,N-1-y)<3 or e<.36 else '-' if e<.41 else 'm' if k>.86 else 'h' if k>.74 else 'f' if f>.71 else '.' if f>.63 else 's')
        m.append(row)
    for _ in range(2):
        n=[r[:] for r in m]
        for y in range(3,N-3):
            for x in range(3,N-3):
                a=[m[j][i] for i,j in around(x,y)]
                if m[y][x] not in a: n[y][x]=max(sorted(set(a)),key=a.count)
        m=n
    near=lambda p,cs,k:sum(m[j][i] in cs for j in range(p[1]-k,p[1]+k+1) for i in range(p[0]-k,p[0]+k+1) if 0<=i<N and 0<=j<N)
    mid=min(((x,y) for y in range(N) for x in range(N) if m[y][x]=='s'),key=lambda p:math.dist(p,(C,C))); land=reach(m,mid)
    port=max((p for p in sorted(land) if m[p[1]][p[0]]=='s' and 12<near(p,'~-',4)<40 and near(p,'-',1)),key=lambda p:p[1]-abs(p[0]-C)*.3); towns=[port]
    o=[p for p in sorted(land) if m[p[1]][p[0]]=='.']+[p for p in sorted(land) if m[p[1]][p[0]]=='s']; g=o[:o.index(next(p for p in o if m[p[1]][p[0]]=='s'))]; b=o[len(g):]; rnd.shuffle(g); rnd.shuffle(b)
    for p in g+b:
        if len(towns)<12 and all(math.dist(p,t)>19 for t in towns): towns.append(p)
    for x,y in towns: m[y][x]='T'
    m[port[1]][port[0]]='@'; at=[]
    for ch,ter,lo in(('5','s',35),('6','h',20),('7','m',25)):       # the pyramid, the tomb and the ruins
        c=[p for p in sorted(land) if m[p[1]][p[0]]==ter and near(p,ter,1)>=6 and math.dist(p,port)>lo and all(math.dist(p,t)>4 for t in towns) and all(math.dist(p,a)>18 for a in at)]
        p=rnd.choice(c); at.append(p); m[p[1]][p[0]]=ch
    c=[p for p in sorted(land) if m[p[1]][p[0]] in 'fmhs' and all(math.dist(p,t)>6 for t in towns) and all(math.dist(p,a)>6 for a in at)]; got=[]
    for ch in '+++XXX':
        p=max(rnd.sample(c,60),key=lambda q:min([math.dist(q,z) for z in got]+[math.dist(q,port)])); got.append(p); m[p[1]][p[0]]=ch
    return m,towns,land
def cold(x,y,e,k,f,l):
    """the Frozen North: snow, with ice at the edges and on lakes, and pines"""
    return '~' if e<.36 else '-' if e<.40 else 's' if e<.44 or l>.76 else 'm' if k>.83 else 'h' if k>.71 else 'f' if f>.60 else '.'
def burnt(x,y,e,k,f,l):
    """the Ashlands: ash, cinders and crags. The - is lava, so there's none by the sea"""
    return '~' if e<.38 else 'm' if k>.84 else '-' if e>.45 and abs(l-.5)<.030 else 'h' if k>.70 else 'f' if f>.66 else '.' if f<.40 else 's'
def other(kind,seed):
    f_,home,signs=(cold,'.','89') if kind=='north' else (burnt,'s','AB'); rnd=random.Random(seed); h=[noise(rnd,c) for c in(26,12,6)]; w=[noise(rnd,c) for c in(13,6)]; mt=noise(rnd,14); lk=[noise(rnd,c) for c in(11,5)]; C=(N-1)/2; m=[]
    for y in range(N):
        row=[]
        for x in range(N):
            d=max(abs(x-C),abs(y-C))/C; d=.5*d+.5*min(1.2,math.hypot(x-C,y-C)/C)
            e=.5*h[0](x,y)+.32*h[1](x,y)+.18*h[2](x,y)+.2-.85*d**5; f=.6*w[0](x,y)+.4*w[1](x,y)
            row.append('~' if min(x,y,N-1-x,N-1-y)<3 else f_(x,y,e,e+.34*(mt(x,y)-.5),f,.7*lk[0](x,y)+.3*lk[1](x,y)))
        m.append(row)
    for _ in range(2):
        n=[r[:] for r in m]
        for y in range(3,N-3):
            for x in range(3,N-3):
                a=[m[j][i] for i,j in around(x,y)]
                if m[y][x] not in a: n[y][x]=max(sorted(set(a)),key=a.count)
        m=n
    near=lambda p,cs,k:sum(m[j][i] in cs for j in range(p[1]-k,p[1]+k+1) for i in range(p[0]-k,p[0]+k+1) if 0<=i<N and 0<=j<N)
    mid=min(((x,y) for y in range(N) for x in range(N) if m[y][x]==home),key=lambda p:math.dist(p,(C,C))); land=reach(m,mid); sea='~-' if kind=='north' else '~'
    port=max((p for p in sorted(land) if m[p[1]][p[0]] in '.s' and 12<near(p,sea,4)<40 and near(p,sea,1) and near(p,'hm',4)<6),key=lambda p:abs(p[0]-C)+abs(p[1]-C)); towns=[port]
    o=[p for p in sorted(land) if m[p[1]][p[0]] in '.s']; rnd.shuffle(o)
    for p in o:
        if len(towns)<12 and all(math.dist(p,t)>18 for t in towns): towns.append(p)
    for x,y in towns: m[y][x]='T'
    m[port[1]][port[0]]='@'; at=[]
    for ch in signs:
        c=[p for p in sorted(land) if m[p[1]][p[0]] in 'hm' and near(p,'hm',1)>=7 and math.dist(p,port)>35 and all(math.dist(p,t)>4 for t in towns) and all(math.dist(p,a)>25 for a in at)]
        p=rnd.choice(c); at.append(p); m[p[1]][p[0]]=ch
    c=[p for p in sorted(land) if m[p[1]][p[0]] in 'fmhs.' and all(math.dist(p,t)>6 for t in towns) and all(math.dist(p,a)>6 for a in at)]; got=[]
    for ch in '+++XXX':
        p=max(rnd.sample(c,60),key=lambda q:min([math.dist(q,z) for z in got]+[math.dist(q,port)])); got.append(p); m[p[1]][p[0]]=ch
    return m,towns,land
def realm(seed):
    """the Shadow Realm: four islands in the void and a castle, in a row, each joined to the next by a gate. The +s, from the top: the king,
    four gates, and the stair back"""
    rnd=random.Random(seed); w=[noise(rnd,c) for c in(9,5)]; e=[noise(rnd,c) for c in(8,4)]; m=[['-']*N for _ in range(N)]; cy=[26,46,66,86,106]
    for k,y0 in enumerate(cy[1:]):
        for y in range(y0-8,y0+9):
            for x in range(36,92):
                d=math.hypot((x-64)/24,(y-y0)/8)+.5*(e[0](x,y)-.5)+.3*(e[1](x,y)-.5)
                if d<.9 and abs(y-y0)<=7: f=.6*w[0](x,y)+.4*w[1](x,y); m[y][x]='f' if f>.6 else '.' if f>.42 else 'h' if f>.28 else 'm'
    for y in range(cy[0]-7,cy[0]+8):            # the castle
        for x in range(52,77): d=math.hypot((x-64)/12,(y-cy[0])/7); m[y][x]='#' if .78<d<=1.02 else '.' if d<=.78 else m[y][x]
    for x in(58,70):
        for y in range(cy[0]-3,cy[0]+4,2): m[y][x]='#'
    for y0,y1 in zip(cy,cy[1:]):                # ways between, with a gate in each
        for y in range(y0,y1+1):
            if m[y][64] in '-#' : m[y][64]='.'
        g=[y for y in range(y0+1,y1) if all(m[b][a] in '-#' for a,b in around(64,y) if a!=64)]; y=g[len(g)//2]; m[y][64]='+'
    m[cy[0]-2][64]='+'; m[cy[-1]+4][64]='+'; m[cy[-1]+2][64]='@'
    for y in(3,4): m[cy[-1]+y][64]='.' if y==3 else m[cy[-1]+y][64]
    s=(64,cy[-1]+2); seen={s}; q=[s]; gates=[(64,y) for y in range(N) if m[y][64]=='+'][1:5]
    for p in q:                                 # (nothing to be got to without opening them)
        for a,b in around(*p):
            if (a,b) not in seen and m[b][a] not in '-#~' and (a,b) not in gates: seen.add((a,b)); q.append((a,b))
    assert all(y>cy[-2]+7 for _,y in seen),sorted(seen,key=lambda p:p[1])[0]
    return m,[],seen
if __name__=='__main__':
    # python3 tools/genmap.py [seed], or python3 tools/genmap.py desert (or north, ash or realm) [seed]
    k=sys.argv[1] if sys.argv[1:] and not sys.argv[1].isdigit() else 'map'; a=sys.argv[2:] if k!='map' else sys.argv[1:]; seed=int(a[0]) if a else 1
    m,t,land=gen(seed) if k=='map' else desert(seed) if k=='desert' else realm(seed) if k=='realm' else other(k,seed)
    open(os.path.join(R,'src',k+'.txt'),'w').write('\n'.join(''.join(r) for r in m)+'\n'); print(len(t),'towns;',len(land),'hexes to walk')

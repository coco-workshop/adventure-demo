"""Random walks in the bench; every sampled frame, mid-scroll ones too, must equal an independent picture of the map."""
import sys,os,json,random,subprocess,glob
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));sys.path.insert(0,R+'/tools')
import gengfx as G
S=json.load(open(R+'/test/sym.json'));T=G.tiles();ix={t[0]:t for t in T};ix['@']=ix['W']=ix['T']
for c_ in '1234': ix[c_]=ix['C']
ix['X']=ix['Y']=ix['$']
import genroads; from genmap import around; ROAD={h for p in genroads.plan(0)[0] for h in p}; SPUR=genroads.drawn(); RC=set(genroads.COL[0])
TOP=[k for k,_ in genroads.combos(0).most_common(genroads.NRT)]; TT={}
M=open(R+'/src/map.txt').read().split()
import gendung; UMAP,UIN,UCH,UDOOR,UTRAP=gendung.make(); UM=[''.join(r) for r in UMAP]; OM=M; und=0
def own(x,y):   # which hex owns map pixel x,y  -> tile pixel
    for c in(x//24,x//24-1):
        if not 0<=c<128: continue
        yy=y-12*(c&1); r=yy//24; ly=yy%24; lx=x-c*24; b=lx//2
        if not 0<=r<128: continue
        if b<4: ok=b>=4-G.K0[ly]
        elif b<12: ok=1
        else: ok=b-12<G.K3[ly]
        if ok:
            v=ix[(UM if und else OM)[r][c]][3][ly][lx]
            if not und and (c,r) in ROAD and OM[r][c] in '~-s.fhm':
                m=sum(1<<i for i,n in enumerate(around(c,r)) if n in ROAD)
                if (OM[r][c],m) in TOP:        # a road tile of its own
                    if (OM[r][c],m) not in TT: TT[OM[r][c],m]=genroads.tidy(0,OM[r][c],m)
                    return TT[OM[r][c],m][ly][lx]
                for n,sp in zip(around(c,r),SPUR):
                    if n in ROAD and (lx,ly) in sp: v=sp[lx,ly]
            return v
cache={}
def px_(x,y):
    k=(x<<12|y)+(und<<30)
    if k not in cache: cache[k]=own(x,y)
    return cache[k]
def cam(px,py): return max(4,min(1376,px-72)),max(12,min(2872,py-88))
import genmon
MA=[genmon.pixels(genmon.ART[n]) for n in genmon.NAMES]
def model(px,py,mons=()):
    cx,cy=cam(px,py);o=bytearray()
    g=[[px_(2*cx+x,cy+y) for x in range(320)] for y in range(200)]
    for c,r,k in mons:
        X0=c*24+8-2*cx; Y0=r*24+12*(c&1)+2-cy
        if X0<-16 or X0>=320 or Y0<-20 or Y0>=200: continue
        for j in range(20):
            for i in range(16):
                v=MA[k][j][i]
                if v!=genmon.KEYC and 0<=X0+i<320 and 0<=Y0+j<200: g[Y0+j][X0+i]=v
    for j,l in enumerate(G.HERO):
        for i,ch in enumerate(l):
            X=px*2+8+i-2*cx;Y=py+2+j-cy
            if ch!='.': g[Y][X]=G.HKEY[ch]
    return bytes(a<<4|b for r in g for a,b in zip(r[::2],r[1::2]))
OVH={}
def ov():
    g=[[2]*320 for _ in range(200)]
    for r in range(128):
        for c in range(128):
            for y in range((3*r+(c&1))//2,(3*r+3+(c&1))//2):
                for i in range(2): OVH[32+c*2+i,4+y]=(c,r); g[4+y][32+c*2+i]=int(G.MINI[(M[r][c].replace('@','T').replace('W','T') if M[r][c] not in '1234XY' else {'X':'$','Y':'$'}.get(M[r][c],'C'))][i],16) if (c,r) not in ROAD or M[r][c] not in '~-s.fhm' else 8
    return g
import gentown; TP=[bytes(b for r in gentown.picture(k) for b in G.rowbytes(r)) for k in range(4)]; ntown=0; nfight=0; ninv=0; nmon=0; nhalf=0; nund=0
OV=ov(); nov=0; nbar=0
img=sys.argv[1] if len(sys.argv)>1 else 'DUSK.BIN'; good=mid=0; seen=set(); ext=[999,0,999,0]; cl=set()
for seed in range(int(sys.argv[2]) if len(sys.argv)>2 else 6):
    UM[:]=[''.join(r) for r in UMAP]; cache.clear() if 0 else None
    DP=None
    if os.environ.get('DUNG'): DC=gendung.DUNG[seed%4+1][0]; DP=[(l.index(DC),y) for y,l in enumerate(OM) if DC in l][0]
    rnd=random.Random(seed); f=130; NF=5000; ev=[]
    bias=rnd.choice(['><','Q','E','A','D','<','>'])
    ev=[(130,'_'),(140,'-')] if DP else [(130,'_'),(140,'-'),(190,rnd.choice(['4','_'])),(196,'-')] if seed%2 else []; f=260 if DP else 200
    while f<NF:
        if os.environ.get('KEYS'): ev.append((f,rnd.choice(os.environ['KEYS'].split()))); f+=rnd.randint(10,150); continue
        if rnd.random()<.3:          # fight's keys: attack a lot, then space (and out of any town)
            for x in '1-1-1-1-1-1-_-4-': ev.append((f,x)); f+=9
        if rnd.random()<.12:         # save or load, and say yes or (mostly not) no
            for x in rnd.choice(['K-','L-','C-'])+rnd.choice(['Y-','Y-','Y-','N-']): ev.append((f,x)); f+=12
            f+=60
        k=rnd.choice(['W','A','S','D','Q','E','^','v','<','>','<^','<v','>^','>v','-','M','Z','T','T','N','_','_','I','I','I','H','F','4','1','1','1','3','3',bias,bias,bias]).replace('><','>'); ev.append((f,k)); f+=rnd.randint(10,150)
    ev+=[(x,'!') for x in range(260 if DP else 135,NF-1,int(os.environ.get("EVERY","11")))]; ev.sort()
    import shutil; shutil.copy(R+'/release/DUSK.dsk','/tmp/walk.dsk')
    open('/tmp/w.txt','w').write(''.join('%d %s\n'%e for e in ev))
    for p in glob.glob('/tmp/w0*.raw'): os.remove(p)
    out=subprocess.run([R+'/test/emu',R+'/release/'+img,str(NF),'/tmp/w.txt','/tmp/w','%x'%S['pcol']],capture_output=True,text=True,env={**({'DSK':'/tmp/walk.dsk'} if not os.environ.get('KEYS') else {}),**({'NOFIGHT':'%x'%S['fight']} if os.environ.get('NOFIGHT') else {}),'UND':str(0x38*8192+S['under']),**({'POKE':','.join('120:%d:%d'%(0x38*8192+S['pcol']+i,v) for i,v in enumerate(DP))+',200:%d:196'%(0x38*8192+S['smod']+4)} if DP else {}),'MON':'%x,%d'%(S['mons'],S['monend']-S['mons'])}).stdout
    tr={}; ms={}; ud={}
    for l in out.split('\n'):
        m_=l.partition('|')[2].split(); u_=int(m_[0]) if m_ else 0; m_=m_[1:]; p=l.partition('|')[0].split()
        if len(p)==9: p=list(map(int,p)); ms[p[0]]=frozenset((int(m_[i]),int(m_[i+1]),int(m_[i+2])) for i in range(0,len(m_),4) if m_[i]!='255') if m_ else (); tr[p[0]]=(p[1],p[2],p[5]<<8|p[6],p[7]<<8|p[8]); ud[p[0]]=u_
    assert 'ok' in out,out[-200:]
    for p in sorted(glob.glob('/tmp/w0*.raw')):
        fr=int(p[-9:-4]); d=open(p,'rb').read(); v=(d[32000]<<8|d[32001])//32; h=(d[32002]&127)*2; hit=0
        if d[32000]==0xC8 and d[32002]==0:
            g=[[n for b in d[y*160:y*160+160] for n in(b>>4,b&15)] for y in range(200)]
            # every pixel right, but for the marker's box round the player
            hexes={tr[q][:2] for q in range(fr-9,fr+1)}
            box={(32+c*2-2+i,4+(3*r+(c&1))//2-2+j) for c,r in hexes for i in range(6) for j in range(6)}
            # and nothing but what's been seen: fog is what the game says it is (near the player, it may not be drawn yet)
            fog=d[32019:]; sn=lambda c,r:fog[r*16+c//8]>>(7-c%8)&1; pc,pr=tr[fr][:2]
            R_=[0]+[int.from_bytes(fog[r*16:r*16+16],'big') for r in range(128)]+[0]; Z=[R_[i-1]|R_[i]|R_[i+1] for i in range(1,129)]; Z=[(z|z<<1|z>>1)&(1<<128)-1 for z in Z]
            fz=lambda c,r:Z[r]>>(127-c)&1
            def want(x,y):
                h=OVH.get((x,y)); return 0 if not h else OV[y][x] if sn(*h) or (fz(*h) and (x&1)==((h[0]^h[1])&1)) else 0
            bad=[(x,y) for y in range(200) for x in range(320) if g[y][x]!=want(x,y) and (x,y) not in box and not((x,y) in OVH and g[y][x] in(0,OV[y][x]) and abs(OVH[x,y][0]-pc)<9 and abs(OVH[x,y][1]-pr)<7)]
            # after loading, it's painted in again while it's showing
            if bad and any(k=='Y' and 0<fr-q<150 for q,k in ev): continue
            if bad: print('ZOOM MISMATCH',seed,fr,tr[fr],bad[:5]); sys.exit(1)
            nov+=1; continue
        if d[32000] in(0,0x40) and d[32001]==20: nfight+=1; continue     # shaking
        if d[32000] in(0,0x40) and d[32001]==0 and d[32002]==0:
            if d[:64*160]==b'\x33'*0 or (d[:160] in(b'\x33'*160,b'\x11'*160) and not any(d[:108*160]==t for t in TP)): nfight+=1; continue
            if d[:160]==bytes(160): ninv+=1; continue       # inventory, journal, menu, help, and anything underground
            if not any(d[:108*160]==t for t in TP): print('TOWN PICTURE',seed,fr); sys.exit(1)
            ntown+=1; continue
        und=ud[fr]
        if len({ud[q] for q in range(fr-40,fr+1)})>1 or set(d[:32000])=={0} or not any(d[32003:32019]): continue   # just gone in or out
        if und:
            # chests that are gone
            for x_,y_ in UCH:
                if any(tr[q][:2]==(x_,y_) for q in range(130,fr+1)): UM[y_]=UM[y_][:x_]+','+UM[y_][x_+1:]; cache.clear()
        cands={tr[q][2:] for q in range(fr-9,fr+1)}
        BR=190*160
        def same(m):
            global nbar
            if m==d[:32000]: return 1
            # a road's edge may spill two pixels into a town, depending on which was drawn last
            for n_ in(32000,BR):
              df=[i for i in range(n_) if m[i]!=d[i]]
              if len(df)<=8 and all((m[i]>>k&15 in RC or d[i]>>k&15 in RC) for i in df for k in(0,4) if (m[i]^d[i])>>k&15):
                m=bytearray(m)
                for i in df: m[i]=d[i]
                m=bytes(m)
                if m==d[:32000]: return 1
            # the status bar, only when standing still
            if m[:BR]!=d[:BR]: return 0
            # it takes a frame or two to draw and to take away, left to right: each 2 bytes must be all bar or all map
            kind=''
            for x in range(0,160,2):
                col=[d[BR+160*y+x:BR+160*y+x+2] for y in range(10)]; mc=[m[BR+160*y+x:BR+160*y+x+2] for y in range(10)]
                kind+='m' if col==mc else 'b' if col[0]==b'\xbb\xbb' else 'x'
            # (the two bytes being drawn as the beam passed may be split)
            if kind.count('x')>1 or len([1 for p,q in zip(kind,kind[1:]) if p!=q and 'x' not in p+q])>1: print('BAD BAR',kind); return 0
            if len({tr[q][2:] for q in range(fr-2,fr)})!=1: print('BAR WHILE MOVING',fr); return 0
            nbar+=1; return 1
        for c in cands:
            cx,cy=cam(*c)
            if 24+(cy+24)%984==v and (cx&255)==h:
                w=[ms[fr],ms[fr-1],ms[fr-2],ms[fr]&ms[fr-1]]
                # a monster being moved may be half drawn as the beam passes, for this one frame
                ch=set()
                for q in range(fr-2,min(fr+2,max(ms))): ch|=ms[q]^ms[q+1]
                if ch:
                    m=bytearray(model(*c,ms[fr])); dd=0
                    for i in range(32000):
                        if m[i]!=d[i]:
                            X=2*cx+2*(i%160); Y=cy+i//160
                            if any(c_*24+6<=X<=c_*24+26 and 0<=Y-r_*24-12*(c_&1)<24 for c_,r_,k_ in ch): m[i]=d[i]; dd=1
                    if dd and same(bytes(m)): hit=1; nhalf+=1; break
                for k in dict.fromkeys(w):
                    if same(model(*c,k)): hit=1; nmon+=any(abs(2*cx+160-c_*24)<170 and abs(cy+100-r_*24)<110 for c_,r_,k_ in k); break
                if hit: break
        if not hit:
            for c in cands:
                cx,cy=cam(*c)
                if 24+(cy+24)%984==v and (cx&255)==h:
                    m=model(*c,ms[fr]); bad=[(2*(i%160),i//160) for i in range(32000) if m[i]!=d[i]]
                    if bad: print('DIFF',len(bad),min(bad),max(bad),bad[:8])
        if not hit: print('MISMATCH seed',seed,'frame',fr,tr[fr],v,h); os.rename(p,'/tmp/bad.raw'); sys.exit(1)
        good+=1; mid+=c!=(tr[fr][0]*12,tr[fr][1]*24+12*(tr[fr][0]&1)); a=tr[fr]; seen.add(a[:2]); cl|={('L',c[0]<76),('R',c[0]>1448),('T',c[1]<100),('B',c[1]>2960),('seam 1',800<c[1]<1120),('seam 2',1784<c[1]<2104)}
        assert (UM if und else OM)[a[1]][a[0]] not in '~-#'; nund+=und
print('frames checked',good,'mid-scroll',mid,'zoomed out',nov,'with bar',nbar,'in town',ntown,'fights',nfight,'inventory',ninv,'with monsters in view',nmon,'half drawn',nhalf,'underground',nund,'hexes visited',len(seen),'clamped at',sorted(k for k,b in cl if b))

# SPDX-License-Identifier: GPL-3.0-or-later
"""Make a random island: src/map.txt (64x64, edit it by hand freely).
Usage: python3 tools/genmap.py [seed]"""
import os,random,sys,math
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N=64
def noise(rnd,cell):
    g=[[rnd.random() for _ in range(N//cell+3)] for _ in range(N//cell+3)]
    def f(x,y):
        x/=cell;y/=cell;i,j=int(x),int(y);u,v=x-i,y-j;u=u*u*(3-2*u);v=v*v*(3-2*v)
        return (g[j][i]*(1-u)+g[j][i+1]*u)*(1-v)+(g[j+1][i]*(1-u)+g[j+1][i+1]*u)*v
    return f
def gen(seed):
    rnd=random.Random(seed)
    h=[noise(rnd,c) for c in(16,8,4)];w=[noise(rnd,c) for c in(10,4)]
    m=[]
    for y in range(N):
        row=''
        for x in range(N):
            d=max(abs(x-31.5),abs(y-31.5))/31.5
            e=.55*h[0](x,y)+.3*h[1](x,y)+.15*h[2](x,y)+.12-.75*d**5
            f=.6*w[0](x,y)+.4*w[1](x,y)
            if min(x,y,N-1-x,N-1-y)<3: t='~'
            elif e<.36:t='~'
            elif e<.43:t='-'
            elif e<.47:t='s'
            elif e>.80:t='m'
            elif e>.72:t='h'
            elif f>.53:t='f'
            else:t='.'
            row+=t
        m.append(list(row))
    # towns on grass; the first one nearest the middle is the start (@)
    g=[(x,y) for y in range(N) for x in range(N) if m[y][x]=='.']
    g.sort(key=lambda p:(p[0]-32)**2+(p[1]-32)**2)
    sx,sy=g[0]; m[sy][sx]='@'
    rnd.shuffle(g); towns=[(sx,sy)]
    for x,y in g:
        if len(towns)<9 and all((x-a)**2+(y-b)**2>120 for a,b in towns): towns.append((x,y)); m[y][x]='T'
    return '\n'.join(''.join(r) for r in m)+'\n'
open(os.path.join(R,'src','map.txt'),'w').write(gen(int(sys.argv[1]) if len(sys.argv)>1 else 3))

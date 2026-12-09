# SPDX-License-Identifier: GPL-3.0-or-later
"""Packing for the lands, undone by UnLz in src/disk.asm."""
def lz(b):
    """n (1-127) and n bytes as they are; 128+n, offset (2 bytes): n+3 bytes the same as those that far back; 0 = end"""
    b=bytes(b); N=len(b); seen={}; best=[(0,0)]*N
    for i in range(N-2):
        k=b[i:i+3]; l=0; o=0
        for j in reversed(seen.get(k,[])[-200:]):
            n=3
            while n<130 and i+n<N and b[j+n]==b[i+n]: n+=1
            if n>l: l,o=n,i-j
        best[i]=(l,o); seen.setdefault(k,[]).append(i)
    # cheapest way from each place to the end: (in literals or not)
    cost=[0]*(N+1); how=[0]*N
    for i in range(N-1,-1,-1):
        c=cost[i+1]+(1 if i+1<N and how[i+1]==0 else 2); h=0
        for n in range(4,best[i][0]+1):
            if cost[i+n]+3<c: c=cost[i+n]+3; h=n
        cost[i]=c; how[i]=h
    o=bytearray(); i=0
    while i<N:
        if how[i]: n=how[i]; d=best[i][1]; o+=bytes([128+n-3,d>>8,d&255]); i+=n
        else:
            j=i
            while j<N and not how[j] and j-i<127: j+=1
            o+=bytes([j-i])+b[i:j]; i=j
    o.append(0); return bytes(o)
def unlz(p):
    o=bytearray(); i=0
    while p[i]:
        n=p[i]; i+=1
        if n<128: o+=p[i:i+n]; i+=n
        else:
            d=p[i]<<8|p[i+1]; i+=2
            for _ in range(n-125): o.append(o[-d])
    return bytes(o),i+1

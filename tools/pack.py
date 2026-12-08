# SPDX-License-Identifier: GPL-3.0-or-later
"""Packing for pictures and the map, undone by Unpack in src/hexmap.asm."""
def pack(b,stride):
    """n,byte = n of it (1-63); 64+n = n bytes the same as those stride back; 128+n = n bytes as they are; 0 = end"""
    o=[];i=0;lit=[]
    def flush():
        nonlocal lit
        while lit: o.append(128+len(lit[:127])); o.extend(lit[:127]); lit=lit[127:]
    def ext(f):
        n=0
        while n<63 and i+n<len(b) and f(i+n): n+=1
        return n
    while i<len(b):
        c=ext(lambda k:k>=stride and b[k]==b[k-stride]); n=ext(lambda k:b[k]==b[i])
        if c>=2 and c>=n-1: flush(); o.append(64+c); i+=c
        elif n>=3: flush(); o+=[n,b[i]]; i+=n
        else: lit.append(b[i]); i+=1
    flush(); return o+[0]
def unpack(p,stride):
    b=[];i=0
    while p[i]:
        n=p[i]; i+=1
        if n>=128: b+=p[i:i+n-128]; i+=n-128
        elif n>64:
            for _ in range(n-64): b.append(b[-stride])
        else: b+=[p[i]]*n; i+=1
    return b

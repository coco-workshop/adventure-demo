# SPDX-License-Identifier: GPL-3.0-or-later
"""Build release/HEXMAP.BIN and .dsk. Usage: python3 tools/build.py"""
import os,sys,json
R=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));sys.path.insert(0,os.path.join(R,'tools'))
import gengfx,genmusic,gensfx,genfont,gentown,genmon; from asm6809 import assemble,load
gengfx.main(); genmusic.main(); gensfx.main(); genfont.main(); gentown.main(); genmon.main(); S_=os.path.join(R,'src','');O=os.path.join(R,'release','')
mem,S,exe=assemble(load(S_+'hexmap.asm')); assert S['ramend']<0x5000 and S['sndend']<=0xF00 and S['ovlend']<0x7C00 and S['sbuf']+512<=0x8000 and S['statend']-S['day']==S['STATS']
# three parts: the main program; the packed map; and towns and monsters at $6000
binf=b''; parts=[]
for a,b in((0x0E00,0x5000),(0x5000,0x6000),(0x6000,0x8000)):
    k=[x for x in mem if a<=x<b]; lo,hi=min(k),max(k); d=bytes(mem.get(x,0) for x in range(lo,hi+1)); parts.append((lo,hi))
    binf+=bytes([0,len(d)>>8,len(d)&255,lo>>8,lo&255])+d
binf+=bytes([0xFF,0,0,exe>>8,exe&255])
assert all(any(lo<=x<=hi for lo,hi in parts) for x in mem)
open(O+'HEXMAP.BIN','wb').write(binf)
dsk=bytearray(b'\xff'*161280); sec=lambda t,s:(t*18+s-1)*256
fat=bytearray(256); fat[:68]=b'\xff'*68; n=len(binf); ns=-(-n//256); ng=-(-ns//9); g0=32
for i in range(ng):
    g=g0+i; t=g//2; t+=t>=17; o=sec(t,1+g%2*9); c=binf[i*2304:(i+1)*2304]; dsk[o:o+len(c)]=c
    fat[g]=g+1 if i<ng-1 else 0xC0+ns-9*(ng-1)
last=n-256*(ns-1); e=b'HEXMAP  BIN'+bytes([2,0,g0,last>>8,last&255])+bytes(16)
# the saved game: one granule, empty
fat[31]=0xC9; dsk[sec(15,10):sec(15,10)+2304]=bytes(2304)
e+=b'HEXMAP  SAV'+bytes([1,0,31,1,0])+bytes(16)
dsk[sec(17,3):sec(17,3)+64]=e; dsk[sec(17,2):sec(17,2)+256]=fat
open(O+'HEXMAP.dsk','wb').write(dsk)
json.dump(S,open(os.path.join(R,'test','sym.json'),'w'))
print('main $%04X-$%04X, variables to $%04X (limit $5000); packed map $%04X-$%04X; towns and monsters $%04X-$%04X (limit $7C00); file %d bytes'%(*parts[0],S['ramend'],*parts[1],*parts[2],len(binf)))

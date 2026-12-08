import sys
from PIL import Image
def rgb(v): return tuple(85*((v>>(5-i)&1)*2+(v>>(2-i)&1)) for i in range(3))
def load(p):
    d=open(p,'rb').read(); P=[rgb(v) for v in d[32003:32019]]; im=Image.new('RGB',(320,200)); im.putdata([P[n] for b in d[:32000] for n in(b>>4,b&15)]); return im
if __name__=='__main__':
    ims=[load(p) for p in sys.argv[2:]]; n=len(ims); W=Image.new('RGB',(648,(n+1)//2*390) if n>1 else (960,600))
    if n==1: W=ims[0].resize((960,600),0)
    else:
        W=Image.new('RGB',(1288,(n+1)//2*408))
        for i,m in enumerate(ims): W.paste(m.resize((640,400),0),(i%2*648,i//2*408))
    W.save(sys.argv[1])

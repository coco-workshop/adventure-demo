# SPDX-License-Identifier: GPL-3.0-or-later
"""Generate the dungeons, which share one 128x128 map of their own, and the side quests:
src/dung.asm (for the main program) and src/dungf.asm (for bank F)."""
import random,math
from gengfx import *
from genmap import around
from gentown import wrap
import gentown,genitems,genmon,lands
N=128; SEED=3; HID=[]      # HID: secret rooms, which are rock until their doors are found: (col,row,which door)
#      sign in map.txt, name on the status bar, what it's called, what guards the treasure (a boss in genmon.py)
DUNG=[('C','DRAGON LAIR','DRAGON LAIR','DRAGON'),('1','OLD MINE','OLD MINE','OGRE CHIEF'),('2','CRYPT','CRYPT','BONE KING'),('3','SPIDER DEN','SPIDER DEN','SPIDER QUEEN'),('4','WARREN','GOBLIN WARREN','GOBLIN KING'),('5','PYRAMID','PYRAMID','PHARAOH'),('6','TOMB','BURIED TOMB','SCORPION KING'),('7','RUINS','LOST RUINS','DJINN LORD'),('8','ICE CAVERN','ICE CAVERN','YETI LORD'),('9','FROSTHOLD','FROSTHOLD','FROST KING'),('A','LAVA TUBES','LAVA TUBES','SALAMANDER KING'),('B','FIRE TEMPLE','FIRE TEMPLE','FIRE LORD')]
W_,H__=36,28; AT=[(4,4),(46,4),(88,4),(4,64),(46,64),(88,64),(4,96),(46,96),(4,34),(46,34),(88,34),(88,96)]
#      chests in each: the guarded one first. Gold, a thing, or potions
CHESTS=[['',200,'MITHRIL MAIL','WARD SHIELD'],['FROST AXE',60,'STEEL SHIELD',('p',3)],['HELM OF SIGHT',80,'SILVER AMULET',('p',2)],["GIANT'S GLOVES",70,'SWIFT BOOTS',('p',3)],['RING OF VIGOR',60,'CHAIN MAIL',('p',2)],['SUN SCIMITAR',150,'PLATE ARMOR',('p',4)],[220,'GAUNTLETS',90,('p',3)],['PHARAOH MASK',120,'RING OF MIGHT',('p',3)],['ICE BRAND',180,'RING OF MIGHT',('p',4)],['CROWN OF KINGS',200,'HEART AMULET',('p',4)],['MAGMA AXE',200,'RING OF VIGOR',('p',4)],['TITAN PLATE',250,"GIANT'S GLOVES",('p',5)]]
#      and those in secret rooms
SECRET=['PLATE ARMOR',150,'HEART AMULET',180,200,'RING OF GRACE',220,220,'SCARAB AMULET',250,'RING OF MIGHT']
def make():
    """-> map, [way in of each], [(col,row) of each chest]"""
    m=[['#']*N for _ in range(N)]; ins=[]; ch=[]
    for k,(x0,y0) in enumerate(AT):
        r=random.Random(SEED*100+k); cs=[]
        while len(cs)<9:
            p=(x0+3+r.randrange(W_-6),y0+3+r.randrange(H__-6))
            if all(math.hypot(p[0]-q[0],p[1]-q[1])>7 for q in cs): cs.append(p)
        cells=set()
        def disc(p,n):
            f={p}
            for _ in range(n): f|={b for a in f for b in around(*a)}
            return f
        for i,p in enumerate(cs): cells|=disc(p,1 if i%3 else 2)
        # join them: nearest first, and one loop
        done=[cs[0]]; rest=cs[1:]; links=[]
        while rest:
            a,b=min(((a,b) for a in done for b in rest),key=lambda t:math.dist(*t)); links.append((a,b)); done.append(b); rest.remove(b)
        links.append(tuple(r.sample(cs,2)))
        for a,b in links:
            p=a
            while p!=b:
                p=min(around(*p),key=lambda q:math.hypot((q[0]-b[0]),(q[1]+.5*(q[0]&1)-b[1]-.5*(b[0]&1)))+r.random()*.9); cells.add(p)
        for x,y in cells: m[y][x]=','
        s=max(cs,key=lambda p:p[1]); m[s[1]][s[0]]='C'; ins.append(s)
        d={s:0}; q=[s]
        for p in q:
            for n in around(*p):
                if n in cells and n not in d: d[n]=d[p]+1; q.append(n)
        assert all(c in d for c in cells)
        far=sorted((c for c in cs if c!=s),key=lambda c:-d[c]); pick=[far[0]]+r.sample(far[1:],3)
        for x,y in pick: m[y][x]='$'; ch.append((x,y))
        if k==2:            # water in the crypt
            for x,y in list(cells):
                for a,b in around(x,y):
                    if m[b][a]=='#' and r.random()<.12: m[b][a]='-'
    # a secret room in each but the dragon's, behind a door that looks like rock; and traps where the way's narrow
    doors=[]; traps=[]; HID.clear()
    for k,(x0,y0) in enumerate(AT):
        r=random.Random(SEED*1000+k); main_={(x,y) for y in range(y0,y0+H__) for x in range(x0,x0+W_) if m[y][x] in ',$C'}
        touch=lambda c:any(n in main_ for n in around(*c))
        while k:
            c=(r.randrange(x0+2,x0+W_-2),r.randrange(y0+2,y0+H__-2)); room={c}|set(around(*c))
            if any(x in main_ or touch(x) or m[x[1]][x[0]]!='#' for x in room): continue
            e=min(main_,key=lambda q:math.dist(q,c)); p=c; path=[]
            if math.dist(e,c)>6 or m[e[1]][e[0]]!=',': continue
            while not touch(p): p=min(around(*p),key=lambda q:math.hypot(q[0]-e[0],q[1]+.5*(q[0]&1)-e[1]-.5*(e[0]&1))); path.append(p)
            if p in room or any(touch(x) for x in path[:-1]) or any(m[y][x]!='#' for x,y in path): continue
            HID.extend((x,y,k-1) for x,y in sorted((room|set(path))-{c})); ch.append(c); doors.append(p); break
        s=ins[k]; o=[q for q in sorted(main_) if m[q[1]][q[0]]==',' and sum(n in main_ for n in around(*q))<=2 and math.dist(q,s)>4]; r.shuffle(o); got=[]
        for q in o:
            if len(got)<4 and all(math.dist(q,g)>4 for g in got) and all(math.dist(q,d)>1.5 for d in doors): got.append(q)
        assert len(got)==4; traps+=got
    return m,ins,order(ch),doors,traps
def order(c):
    """chests' numbers are in saved games, so those that came with the third and fourth lands go last"""
    n=4*len(DUNG); return c[:32]+c[n:n+7]+c[32:n]+c[n+7:]
def chest(k): return 4*k if k<8 else 39+4*(k-8)      # the number of a dungeon's guarded chest
def packed():
    m=make()[0]; c={t[0]:i for i,t in enumerate(tiles())}
    return pack([c[v] for l in m for v in l],N)
def quests(L):
    """a land's side quests: (giver, kind 0 kill 1 fetch 2 deliver, of what, how many, gold, thing, title, what to do, offer, thanks)."""
    K=genmon.NAMES.index; I={x[0]:i+1 for i,x in enumerate(genitems.ITEMS)}; Q=[]
    def start(L):
        nonlocal giver,way,find,nm,t,near,used
        M=open(SRC+lands.MAPS[L]).read().split(); t,nm,_,_,_=gentown.land(L); used=set()
        find=lambda c:[(l.index(c),y) for y,l in enumerate(M) if c in l][0]
        wi=t.index(find('W')) if L==0 else 1; near=sorted((i for i in range(1,len(t)) if i!=wi),key=lambda i:math.dist(t[i],t[0 if L==0 else 1]))
        def giver(p=None):
            i=min((i for i in near if i not in used),key=(lambda i:math.dist(t[i],p)) if p else near.index); used.add(i); return i
        def way(i,p): h,d=gentown.heading(t[i],p); return ('FAR ' if d>700 else '')+'TO THE '+h
    def others():
        kill,n,gold,kt,ko,kd, load,lo,lt, fetch={1:('SKELETON',4,150,'MUMMIES','THE DEAD WALK! LAY 4 MUMMIES TO REST, AND 150 GOLD IS YOURS.','THEY SLEEP AGAIN. HERE IS YOUR GOLD.', 'SPICES','TAKE THESE SPICES TO MY BROTHER IN','THE SPICES, AT LAST! HERE: 120 GOLD.', (('5',5,'SUN IDOL',250,'SCARAB AMULET','THE SUN IDOL LIES IN THE PYRAMID,'),('6',6,'GOLDEN ASP',200,'SANDWALKERS','A TOMB HIDES THE GOLDEN ASP. IT IS'))),
            2:('TROLL',3,200,'YETI HUNT','YETIS CARRY OFF OUR REINDEER! SLAY 3 OF THEM FOR 200 GOLD.','THE HERD IS SAFE! YOU HAVE EARNED YOUR GOLD.', 'WARM FURS','THE CHILDREN ARE COLD. TAKE THESE FURS TO','BLESS YOU! NOW THEY WILL SLEEP WARM. HERE: 120 GOLD.', (('8',8,'CRYSTAL HEART',220,'BEARSKIN','THE CRYSTAL HEART IS IN AN ICE CAVERN,'),('9',9,'FROZEN HORN',250,'RING OF VIGOR','GIANTS IN FROSTHOLD TOOK OUR FROZEN HORN. IT IS'))),
            3:('SPIDER',4,200,'SALAMANDERS','SALAMANDERS BURN OUR HOMES! SLAY 4 OF THEM FOR 200 GOLD.','THE FIRES ARE OUT! TAKE YOUR GOLD.', 'BLACK POWDER','MIND THE SPARKS! TAKE THIS BLACK POWDER TO','STILL IN ONE PIECE? WELL DONE! HERE: 120 GOLD.', (('A',10,'FIRE OPAL',250,'EMBER RING','THE FIRE OPAL LIES IN THE LAVA TUBES,'),('B',11,'ETERNAL FLAME',250,'PHOENIX CHARM','THE ETERNAL FLAME IS IN THE FIRE TEMPLE,')))}[L]
        g=giver(); Q.append((g,0,K(kill),n,gold,0,kt,'',[ko],[kd]))
        g=giver(); to=max(near[2:8],key=lambda i:math.dist(t[i],t[g])); used.add(to); Q.append((g,2,to,1,120,0,load,'GO TO '+nm[to],[lo,'%s, %s.'%(nm[to],way(g,t[to]))],[lt]))
        for c,di,rel,gold,item,offer in fetch:
            p=find(c); g=giver(p); Q.append((g,1,chest(di),1,gold,I[item],'THE '+rel,'IN THE '+DUNG[di][2],[offer,way(g,p)+'. BRING IT BACK!'],['THE %s! BLESS YOU!'%rel,'%d GOLD, AND A GIFT: %s.'%(gold,item)]))
        return Q
    giver=way=find=nm=t=near=used=None; start(L)
    if L: return others()
    g=giver(); Q.append((g,0,K('WOLF'),4,40,0,'WOLF HUNT','',["WOLVES TAKE OUR SHEEP! SLAY 4 OF THEM","AND I'LL GIVE YOU 40 GOLD."],["THE FLOCK IS SAFE! HERE'S YOUR GOLD."]))
    g=giver(); to=max(near[2:9],key=lambda i:math.dist(t[i],t[g])); used.add(to); Q.append((g,2,to,1,60,0,'A LETTER','GO TO '+nm[to],["PLEASE TAKE THIS LETTER TO MY SISTER","IN %s, %s."%(nm[to],way(g,t[to]))],["A LETTER FROM HOME? OH, THANK YOU!","HERE ARE 60 GOLD FOR YOUR TROUBLE."]))
    for c,di,rel,gold,item,offer in (('1',1,'SILVER CROWN',100,'RING OF MIGHT','OUR SILVER CROWN IS IN THE OLD MINE,'),('2',2,'HOLY BOOK',120,'CHARM PENDANT','OUR HOLY BOOK LIES IN THE OLD CRYPT,'),('3',3,'JADE IDOL',150,'RING OF LIFE','A JADE IDOL IS LOST IN A SPIDER DEN,'),('4',4,'TEMPLE BELL',120,'ELVEN CLOAK','THE GOBLIN WARREN HAS OUR TEMPLE BELL,')):
        p=find(c); g=giver(p); Q.append((g,1,chest(di),1,gold,I[item],'THE '+rel,'IN THE '+DUNG[di][2],[offer,way(g,p)+'. BRING IT BACK!'],['THE %s! BLESS YOU!'%rel,'TAKE %d GOLD, AND THIS %s.'%(gold,item)]))
    g=giver(); Q.append((g,0,K('SPIDER'),4,20,I['SWIFT BOOTS'],'SPIDERS!','',['SPIDERS EVERYWHERE! PLEASE KILL 4,','AND MY BEST BOOTS ARE YOURS.'],['GOOD RIDDANCE! TAKE 20 GOLD, AND MY','SWIFT BOOTS.']))
    g=giver(); Q.append((g,0,K('BANDIT'),3,120,0,'BANDITS','',['BANDITS ROB OUR TRADERS. DEFEAT 3 OF','THEM FOR 120 GOLD.'],['THE ROADS ARE SAFE! 120 GOLD, AS I','PROMISED.']))
    return Q
def main():
    MM=[open(SRC+f).read().split() for f in lands.MAPS]; m,ins,ch,doors,traps=make()
    find=lambda c:[(l.index(c),y) for M in MM for y,l in enumerate(M) if c in l]
    fc=lambda n,x:n.ljust(8)+'fcc     "%s"\n        fcb     0\n'%x
    for d in DUNG: assert len(find(d[0]))==1,'the maps need one '+d[0]
    assert len({find(d[0])[0] for d in DUNG})==len(DUNG),'no two dungeons can be in the same place, even in different lands'
    o='* Generated by tools/gendung.py\n* dungeons: column and row outside, and inside, and name\nNDUNG   equ     %d\ndungtab\n'%len(DUNG)
    for d,i in zip(DUNG,ins): o+='        fcb     %d,%d,%d,%d\n        fdb     dgn_%s\n'%(*find(d[0])[0],*i,d[0])
    for d in DUNG: o+=fc('dgn_'+d[0],d[1].replace('DRAGON LAIR','LAIR'))
    open(SRC+'dung.asm','w').write(o)
    I={x[0]:i+1 for i,x in enumerate(genitems.ITEMS)}
    o='* Generated by tools/gendung.py\n* chests: column, row, guard (or 0), what\'s in it (0 gold, 1 a thing, 2\n* potions; 255 the dragon\'s) and how much or which\nNCHEST  equ     %d\nchests\n'%len(ch)
    kinds=genmon.NAMES+[b[0] for b in genmon.BOSSES]
    stuff=order([(c,kinds.index(DUNG[k][3]) if j==0 else 0) for k,l in enumerate(CHESTS) for j,c in enumerate(l)]+[(c,0) for c in SECRET]); assert len(stuff)==len(ch)
    for (x,y),(c,g) in zip(ch,stuff):
        ty,v=(255,0) if c=='' else (0,c) if isinstance(c,int) else (2,c[1]) if isinstance(c,tuple) else (1,I[c])
        o+='        fcb     %d,%d,%d,%d,%d\n'%(x,y,g,ty,v)
    o+='NDOOR   equ     %d\nsdoors\n'%len(doors)+''.join('        fcb     %d,%d\n'%d for d in doors)+'* what\'s behind them, and which\nNHID    equ     %d\nhid\n'%len(HID)+''.join('        fcb     %d,%d,%d\n'%d for d in HID)+'NTRAP   equ     %d\ntraps\n'%len(traps)+''.join('        fcb     %d,%d\n'%d for d in traps)
    assert len(ch)<=64 and len(doors)<=16 and len(traps)<=48
    QQ=[quests(min(L,3)) for L in range(len(lands.MAPS))]; at=sum(len(q) for q in QQ[:min(lands.LAND,3)]); assert [len(q) for q in QQ]==[8,4,4,4,4]
    o+='NQ      equ     %d\nSQ0     equ     %d               which is the first of this land\'s\nQXP     equ     %d              experience for one\n'%(len(QQ[lands.LAND]),at,(15,40,60,80,80)[lands.LAND])
    o+='* side quests: town that gives it; 0 kill, 1 fetch or 2 deliver; what (a\n* kind, chest or town); how many; gold; thing (or 0); title, what to do,\n* offer, thanks\nqsts\n'
    def lst(n,ls):
        o=n.ljust(8)
        for i,x in enumerate(wrap(ls)): assert len(x)<=51,x; o+=('' if i==0 else '        ')+'fcb     %s171+%d,1,$77\n        fcc     "%s"\n'%('0,' if i else '',10*i,x)
        return o+'        fcb     0,255\n'
    def text(L):
        o=''
        for i,q in enumerate(QQ[L]): o+='        fcb     %d,%d,%d,%d,%d,%d\n        fdb     sqt%d,sqw%d,sqo%d,sqd%d\n'%(*q[:6],i,i,i,i)
        for i,q in enumerate(QQ[L]): assert len(q[6])<=19 and len(q[7])<=28,q; o+=fc('sqt%d'%i,q[6])+(fc('sqw%d'%i,q[7]) if q[7] else 'sqw%d\n        fcb     0\n'%i)+lst('sqo%d'%i,q[8])+lst('sqd%d'%i,q[9])
        return o
    o+=gentown.padded(text)
    import genstory; o+='* chests with the stones\nbosses\n'+''.join('        fcb     %d\n        fdb     stn%d\n'%(chest(d),i) for i,(_,_,d,_) in enumerate(genstory.STONES))+'        fcb     0\n'+''.join(fc('stn%d'%i,x[1]) for i,x in enumerate(genstory.STONES))
    # the chest, drawn like a monster
    art=["................"]*7+["...kkkkkkkkkk...","..kbbbbbbbbbbk..",".kbbbbbbbbbbbbk.",".kyyyyyyyyyyyyk.",".kkkkkkkkkkkkkk.",".kykykykykykyyk.",".kbbbbbkkbbbbbk.",".kbbbbbyybbbbbk.",".kbbbbbyybbbbbk.",".kbbbbbbbbbbbbk.",".kyyyyyyyyyyyyk.",".kbbbbbbbbbbbbk.",".kkkkkkkkkkkkkk."]
    o+='chstart\n'+fcb(genmon.strips(genmon.pixels(art)))
    open(SRC+'dungf.asm','w').write(o)
    return QQ[0],gentown.NAMES,gentown.land(0)[0]
if __name__=='__main__':
    for q in main()[0]: print(q)
    m,ins,ch,d,tr=make(); print(d,tr); print('\n'.join(''.join(l) for l in m)[:129*60]); print(len(packed()))

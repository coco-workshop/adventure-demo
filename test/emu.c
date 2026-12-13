// SPDX-License-Identifier: GPL-3.0-or-later
// Test bench: 6809 + CoCo 3 MMU, keyboard, vsync; screen drawn line by line as the CPU runs (so tearing shows).
// emu BIN frames script outprefix  ; script lines: "frame KEYS" (keys held from then), "frame !" = dump picture
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned char u8; typedef unsigned short u16;
u8 ph[512*1024], io[256]; u8 A,B,DP,CC=0x50; u16 X,Y,U,S,PC; long cyc; int vs; u8 rows[8]; int fast; int nofight; int fq; long tnext,nfirq,fcyc; FILE*wav; double wnext; int jx=32,jy=32,jb; int irqp; long nirq;
#define D ((A<<8)|B)
static void sD(u16 v){A=v>>8;B=v;}
static int tr(u16 a){ if(a>=0xFE00) return 0x3F*8192+(a&0x1FFF); return (io[0xA0+(a>>13)]&0x3F)*8192+(a&0x1FFF);}
static u8 rd(u16 a){ if(a>=0xFF00){ if(a==0xFF00){u8 v=0xFF;for(int c=0;c<8;c++)if(!(io[2]>>c&1))v&=~rows[c];if(jb)v&=~1;int ax=io[1]&8?jy:jx; if(ax*4+2<(io[0x20]&0xFC))v&=0x7F; return v;}
  if(a==0xFF02){vs=0;return io[2];} if(a==0xFF03)return io[3]|(vs?0x80:0); if(a==0xFF93){fq=0;return 0;} if(a==0xFF92){u8 r=irqp?8:0;irqp=0;return r;} return io[a&255];} return ph[tr(a)];}
static long drawn; static void wr(u16 a,u8 v){ if(a>=0xFF00){ if(a==0xFF02&&!(io[3]&4))return; io[a&255]=v;if(a==0xFFD8)fast=0;if(a==0xFFD9)fast=1;if(a==0xFF94)tnext=cyc+448;return;}
  {int q=tr(a); if((q>=0x3C*8192&&!(a>=0xFEF4&&a<=0xFEF9))||(q>=0x38*8192&&q<0x38*8192+0xD00&&!(a>=0xEA&&a<=0xF0)&&a!=0x986&&!(a>=0x167&&a<=0x169)&&a!=0x71)){printf("BASIC'S MEMORY %06x at %04x pc %04x\n",q,a,PC);exit(1);}}
  if(nofight&&(a==nofight||a==nofight+1))v=0;
  int p=tr(a); if(0){printf("STRAY WRITE %06x pc %04x\n",p,PC);exit(1);} 
  if((p<0x27*8192&&(a<0x8000||a>=0xFE00))||(p>=0x30*8192&&p<0x32*8192&&!(a>=0x6000&&a<0xC000)&&nfirq)){printf("BAD MAP WRITE %04x pc %04x\n",a,PC);exit(1);} ph[p]=v; }
static u16 rw(u16 a){return rd(a)<<8|rd(a+1);} static void ww(u16 a,u16 v){wr(a,v>>8);wr(a+1,v);}
static u8 f(){return rd(PC++);} static u16 ff(){u16 v=rw(PC);PC+=2;return v;}
enum{C=1,V=2,Z=4,N=8};
static void nz(int v,int w){CC&=~(N|Z|V);int m=w?0xFFFF:0xFF;if(!(v&m))CC|=Z;if(v&(w?0x8000:0x80))CC|=N;}
static int addf(int a,int b,int w){int h=w?0x8000:0x80,r=a+b;nz(r,w);CC&=~C;if(r&(h<<1))CC|=C;if(~(a^b)&(a^r)&h)CC|=V;return r&(w?0xFFFF:0xFF);}
static int subf(int a,int b,int w){int h=w?0x8000:0x80,r=a-b;nz(r,w);CC&=~C;if(r<0)CC|=C;if((a^b)&(a^r)&h)CC|=V;return r&(w?0xFFFF:0xFF);}
static u16 ix(){ u8 p=f(); u16*R[]={&X,&Y,&U,&S},*r=R[p>>5&3],e; if(!(p&0x80)){cyc++;int o=p&31;if(o&16)o-=32;return *r+o;}
 switch(p&15){case 0:e=(*r)++;cyc+=2;break;case 1:e=*r;*r+=2;cyc+=3;break;case 2:e=--*r;cyc+=2;break;case 3:e=*r-=2;cyc+=3;break;
 case 4:e=*r;break;case 5:e=*r+(signed char)B;cyc++;break;case 6:e=*r+(signed char)A;cyc++;break;case 8:e=*r+(signed char)f();cyc++;break;
 case 9:e=ff();e+=*r;cyc+=4;break;case 11:e=*r+D;cyc+=4;break;case 12:{signed char o=f();e=PC+o;cyc++;break;}case 13:{u16 o=ff();e=PC+o;cyc+=5;break;}
 default:printf("bad idx %02x pc %04x\n",p,PC);exit(1);} if(p&16){e=rw(e);cyc+=3;} return e;}
static u16 gr(int i){switch(i){case 0:return D;case 1:return X;case 2:return Y;case 3:return U;case 4:return S;case 5:return PC;case 8:return 0xFF00|A;case 9:return 0xFF00|B;case 10:return CC;case 11:return DP;}exit(1);}
static void sr(int i,u16 v){switch(i){case 0:sD(v);break;case 1:X=v;break;case 2:Y=v;break;case 3:U=v;break;case 4:S=v;break;case 5:PC=v;break;case 8:A=v;break;case 9:B=v;break;case 10:CC=v;break;case 11:DP=v;break;default:exit(1);}}
static void psh(u16*sp,u16 ot,u8 m){
 #define P8(v) {wr(--*sp,v);cyc++;}
 #define P16(v) {u16 t=v;P8(t&255)P8(t>>8)}
 if(m&128)P16(PC) if(m&64)P16(ot) if(m&32)P16(Y) if(m&16)P16(X) if(m&8)P8(DP) if(m&4)P8(B) if(m&2)P8(A) if(m&1)P8(CC)}
static void pul(u16*sp,u16*ot,u8 m){
 #define G8 (cyc++,rd((*sp)++))
 #define G16(v) {v=G8<<8;v|=G8;}
 if(m&1)CC=G8; if(m&2)A=G8; if(m&4)B=G8; if(m&8)DP=G8; if(m&16)G16(X) if(m&32)G16(Y) if(m&64)G16(*ot) if(m&128)G16(PC)}
static int cond(int c){int n=!!(CC&N),v=!!(CC&V),z=!!(CC&Z),k=CC&C,r;switch(c>>1){case 0:r=1;break;case 1:r=!(k||z);break;case 2:r=!k;break;case 3:r=!z;break;case 4:r=!v;break;case 5:r=!n;break;case 6:r=n==v;break;default:r=!z&&n==v;}return (c&1)?!r:r;}
static u8 rmw(int o,u8 v){u8 r;int c=CC&C;switch(o){case 0:r=subf(0,v,0);return r;case 3:r=~v;nz(r,0);CC|=C;return r;case 4:r=v>>1;nz(r,0);break;case 6:r=v>>1|c<<7;nz(r,0);break;case 7:r=v>>1|(v&128);nz(r,0);break;
 case 8:r=v<<1;nz(r,0);CC=(CC&~C)|v>>7;if((v^r)&128)CC|=V;return r;case 9:r=v<<1|c;nz(r,0);CC=(CC&~C)|v>>7;if((v^r)&128)CC|=V;return r;case 10:r=v-1;nz(r,0);if(v==128)CC|=V;return r;case 12:r=v+1;nz(r,0);if(v==127)CC|=V;return r;case 13:nz(v,0);return v;case 15:nz(0,0);CC&=~C;return 0;default:printf("rmw %x pc %04x\n",o,PC);exit(1);}
 CC=(CC&~C)|(v&1);return r;}
static void step(){ int pg=0;
 if(cyc>=tnext){ long per=(((io[0x94]&15)<<8|io[0x95])+1)/2; if(per<2)per=1e6; tnext=cyc+per-(tnext&&cyc-tnext<per?cyc-tnext:0); if((io[0x93]&0x20)&&(io[0x90]&0x10)){fq=1;} }
 if(wav&&cyc>=wnext){ wnext+=1789772.5/22050; u8 d=(io[0x23]&8)&&!(io[1]&8)?(io[0x20]&0xFC):0; fputc(d,wav);}
 if(fq&&!(CC&0x40)){ wr(--S,PC);wr(--S,PC>>8);CC&=0x7F;wr(--S,CC);CC|=0x50;PC=0xFEF4;cyc+=10;nfirq++; } if(irqp&&!(CC&0x10)){ CC|=0x80; wr(--S,PC);wr(--S,PC>>8);wr(--S,U);wr(--S,U>>8);wr(--S,Y);wr(--S,Y>>8);wr(--S,X);wr(--S,X>>8);wr(--S,DP);wr(--S,B);wr(--S,A);wr(--S,CC);CC|=0x10;PC=0xFEF7;cyc+=19;nirq++; }
 u8 op=f(); if(op==0x10||op==0x11){pg=op;op=f();cyc++;}
 if(op>=0x20&&op<0x30){ if(pg){u16 o=ff();cyc+=4;if(cond(op&15)){PC+=o;cyc++;}}else{signed char o=f();cyc+=3;if(cond(op&15))PC+=o;}return;}
 switch(op){case 0x12:cyc+=2;return;case 0x16:{u16 o=ff();PC+=o;cyc+=5;return;}case 0x17:{u16 o=ff();ww(S-=2,PC);PC+=o;cyc+=9;return;}case 0x8D:{signed char o=f();ww(S-=2,PC);PC+=o;cyc+=7;return;}
 case 0x1A:CC|=f();cyc+=3;return;case 0x1C:CC&=f();cyc+=3;return;case 0x1D:A=B&128?255:0;nz(D,1);cyc+=2;return;
 case 0x1E:{u8 p=f();u16 a=gr(p>>4),b=gr(p&15);sr(p>>4,b);sr(p&15,a);cyc+=8;return;}case 0x1F:{u8 p=f();sr(p&15,gr(p>>4));cyc+=6;return;}
 case 0x30:case 0x31:{u16 e=ix();cyc+=4;if(op&1)Y=e;else X=e;CC&=~Z;if(!e)CC|=Z;return;}case 0x32:S=ix();cyc+=4;return;case 0x33:U=ix();cyc+=4;return;
 case 0x34:{u8 m=f();cyc+=5;psh(&S,U,m);return;}case 0x35:{u8 m=f();cyc+=5;pul(&S,&U,m);return;}case 0x36:{u8 m=f();cyc+=5;psh(&U,S,m);return;}case 0x37:{u8 m=f();cyc+=5;pul(&U,&S,m);return;}
 case 0x3B:CC=rd(S++);if(CC&0x80){A=rd(S++);B=rd(S++);DP=rd(S++);X=rw(S);S+=2;Y=rw(S);S+=2;U=rw(S);S+=2;cyc+=9;}PC=rw(S);S+=2;cyc+=6;return;case 0x39:PC=rw(S);S+=2;cyc+=5;return;case 0x3A:X+=B;cyc+=3;return;case 0x3D:{u16 r=A*B;sD(r);CC&=~(Z|C);if(!r)CC|=Z;if(r&128)CC|=C;cyc+=11;return;}}
 int hi=op>>4,lo=op&15;
 if(hi==4){A=rmw(lo,A);cyc+=2;return;} if(hi==5){B=rmw(lo,B);cyc+=2;return;}
 if(hi==0||hi==6||hi==7){u16 e;if(hi==0)e=DP<<8|f();else if(hi==6)e=ix();else e=ff(); if(lo==14){PC=e;cyc+=hi==7?4:3;return;} u8 v=rmw(lo,rd(e));if(lo!=13)wr(e,v);cyc+=hi==7?7:6;return;}
 if(hi<8){printf("bad op %02x pc %04x\n",op,PC);exit(1);}
 int m=hi&3,isB=hi>=12; int is16=lo==3||lo==12||lo==14||(lo==15)||(lo==13&&isB); u16 e;
 if(m==0){e=PC;PC+=is16?2:1;}else if(m==1)e=DP<<8|f();else if(m==2)e=ix();else e=ff();
 cyc+=m==0?2:m==3?5:4; if(is16)cyc++; if(m==2&&0)cyc++;
 if(lo==13&&!isB){ww(S-=2,PC);PC=e;cyc+=3;return;}
 u8*r=isB?&B:&A;
 switch(lo){case 0:*r=subf(*r,rd(e),0);break;case 1:subf(*r,rd(e),0);break;case 2:*r=subf(*r,rd(e)+(CC&C),0);break;case 4:*r&=rd(e);nz(*r,0);break;case 5:nz(*r&rd(e),0);break;case 6:*r=rd(e);nz(*r,0);break;case 7:wr(e,*r);nz(*r,0);break;case 8:*r^=rd(e);nz(*r,0);break;case 9:*r=addf(*r,rd(e)+(CC&C),0);break;case 10:*r|=rd(e);nz(*r,0);break;case 11:*r=addf(*r,rd(e),0);break;
 case 3:cyc+=1;if(isB)sD(addf(D,rw(e),1));else if(pg==0x10)subf(D,rw(e),1);else if(pg==0x11)subf(U,rw(e),1);else sD(subf(D,rw(e),1));break;
 case 12:if(isB){sD(rw(e));nz(D,1);}else{cyc++;subf(pg==0x10?Y:pg==0x11?S:X,rw(e),1);}break;
 case 13:ww(e,D);nz(D,1);break;
 case 14:{u16 v=rw(e);nz(v,1);if(isB)*(pg?&S:&U)=v;else *(pg?&Y:&X)=v;break;}
 case 15:{u16 v=isB?(pg?S:U):(pg?Y:X);ww(e,v);nz(v,1);break;}}
}
u8 dsk[161280]; int dskn, dskro;
// DSKCON, as the game sees it. It insists that the machine is as Disk BASIC would have it
static void dskcon(){ int op=ph[tr(0xEA)],t=ph[tr(0xEC)],s=ph[tr(0xED)],b=ph[tr(0xEE)]<<8|ph[tr(0xEF)]; char*e=0;
 if(DP)e="DP"; else if(io[0x93]&0x20)e="timer on"; else if(fast)e="fast"; else if(ph[tr(0xEB)]!=0)e="drive"; else if(op!=2&&op!=3)e="op"; else if(t>34||s<1||s>18)e="sector"; else if(b<0xE00||b>0x7F00)e="buffer";
 for(int i=0;i<8;i++)if(i!=3&&io[0xA0+i]!=0x38+i)e="MMU"; if(e){printf("DSKCON: %s\n",e);exit(1);}
 int o=(t*18+s-1)*256; dskn++; printf("DISK %s %d/%d\n",op==2?"read":"write",t,s); ph[tr(0xF0)]=0;
 if(op==3&&dskro)ph[tr(0xF0)]=0x40; else for(int i=0;i<256;i++)if(op==2)ph[tr(b+i)]=dsk[o+i];else dsk[o+i]=ph[tr(b+i)];
 cyc+=cyc<2000000?500:200000; PC=rw(S);S+=2; CC&=~0x50; }
u8 img[200][160],pal[16];
int main(int c,char**v){ u8*b=malloc(99999);FILE*q=fopen(v[1],"rb");int n=fread(b,1,99999,q);fclose(q);
 memset(ph,0x5A,sizeof ph); for(int i=0;i<8;i++)io[0xA0+i]=0x38+i;
 if(strstr(v[1],".ccc")){for(int i=0;i<0x3E00;i++)ph[tr(0xC000+i)]=b[i];PC=0xC000;S=0x7F00;}
 else{int i=0;while(b[i]==0){int l=b[i+1]<<8|b[i+2],a=b[i+3]<<8|b[i+4];for(int k=0;k<l;k++)ph[tr(a+k)]=b[i+5+k];i+=5+l;}PC=getenv("HOOK")?0x167:b[i+3]<<8|b[i+4];S=0x7F00;}
 if(getenv("NOFIGHT"))sscanf(getenv("NOFIGHT"),"%x",&nofight); {char dn[300];strcpy(dn,v[1]);strcpy(strrchr(dn,'.'),".dsk");FILE*k=fopen(getenv("DSK")?getenv("DSK"):dn,"rb");fread(dsk,1,sizeof dsk,k);fclose(k);ph[0x3D*8192+2]=0xA3;ph[0x3D*8192+3]=0x0A;ph[0x3E*8192]='D';ph[0x3E*8192+1]='K';ph[0x3E*8192+4]=0xD7;ph[0x3E*8192+5]=0x5F;} dskro=getenv("DSKRO")!=0; ph[0x38*8192+0x95A]=0; int frames=atoi(v[2]); if(getenv("WAV"))wav=fopen(getenv("WAV"),"wb"); FILE*s=fopen(v[3],"r"); int ef=-1;char ek[32]=""; if(fscanf(s,"%d %31s",&ef,ek)!=2)ef=-1;
 int pc_=c>5?strtol(v[5],0,16):0; 
 char*pk=getenv("POKE");static int pf[9999],pa[9999],pv[9999];int pn=0;if(pk)for(char*t=strtok(strdup(pk),",");t;t=strtok(0,",")){sscanf(t,"%d:%d:%d",pf+pn,pa+pn,pv+pn);pn++;} // POKE: frame:address in 512K:value,...
 // the first 300 frames aren't counted; and space is pressed three times, to get past the story and the dice, unless INTRO's set
 for(int fr=-300;fr<frames;fr++){ int dump=0; if(!getenv("INTRO")){if(fr==-30||fr==5||fr==55)rows[7]|=8;if(fr==-24||fr==11||fr==61)rows[7]=0;} while(ef==fr){ if(*ek=='!')dump=1; else if(*ek=='j')sscanf(ek,"j%d,%d,%d",&jx,&jy,&jb); else{memset(rows,0,8);for(char*k=ek;*k;k++){ if(*k=='-')continue; if(strchr("^v<>",*k)){int col=3+(strchr("^v<>",*k)-"^v<>");rows[col]|=8;}else if(*k=='_')rows[7]|=8; else if(*k>='0'&&*k<='7')rows[*k-'0']|=16; else if(*k=='/')rows[7]|=32; else if(*k=='=')rows[0]|=64; else if(*k=='8'||*k=='9')rows[*k-'8']|=32; else{int o=*k-'@';rows[o&7]|=1<<(o>>3);} }} if(fscanf(s,"%d %31s",&ef,ek)!=2)ef=-1;}
  for(int i=0;i<pn;i++)if(pf[i]==fr)ph[pa[i]]=pv[i]; long t0=(long)((fr+300)*262*113.75); vs=1; unsigned st=0;
  for(int l=0;l<262;l++){ long te=t0+(long)(l*113.75); while(cyc<te){if(PC==0xD75F&&io[0xA6]==0x3E)dskcon();if(PC==0xB99C||PC==0xA30A){PC=rw(S);S+=2;}step();}
   int y=l-40; if(y==200&&(io[0x92]&8)&&(io[0x90]&0x20))irqp=1; if(y==0)st=((io[0x9D]<<8)|io[0x9E])*8; // 40 lines of blanking and border, then 200 active
   if(y>=0&&y<200){ if(st&255){} int hv=io[0x9F]&0x80; unsigned base=st+y*(hv?256:160); for(int x=0;x<160;x++) img[y][x]=ph[!hv?(base+x)&0x7FFFF:((base&~255u)+(((base&255)+(hv?(io[0x9F]&127)*2:0)+x)&255))&0x7FFFF]; }
  }
  if(pc_&&c>5&&fr>=0){ printf("%d",fr); for(int k=0;k<8;k++)printf(" %d",ph[tr(pc_+k)]); if(getenv("MON")){int a,n;sscanf(getenv("MON"),"%x,%d",&a,&n);printf(" | %d",getenv("UND")?ph[atoi(getenv("UND"))]:0);for(int k=0;k<n;k++)printf(" %d",ph[a+k>=0x6000&&a+k<0x8000?0x3B*8192+a+k-0x6000:tr(a+k)]);} printf("\n"); }
  if(dump){char nm[99];sprintf(nm,"%s%05d.raw",v[4],fr);FILE*o=fopen(nm,"wb");fwrite(img,1,sizeof img,o);fwrite(io+0x9D,1,3,o);fwrite(io+0xB0,1,16,o);fwrite(ph+0x37*8192,1,2048,o);fclose(o);}
 } if(getenv("DSK")){FILE*k=fopen(getenv("DSK"),"wb");fwrite(dsk,1,sizeof dsk,k);fclose(k);} printf("ok pc %04x\n",PC); }

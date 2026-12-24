"""The end of the long afternoon: three layers that loop together with the drum circle (108 beats a minute,
64 beats), one slow tune for the moon, the big drum and the crickets. Same free samples as the Discman songs."""
import sys;sys.path.insert(0,'/root/disc');sys.path.insert(0,'/root/disc')
from lib import *
A='/home/user/park/assets/audio/'
B=108;N=64;L=int(round(N*60/B*SR))
CH=['D','A','Bm','G','D','A','G','G','Bm','G','D','A','Em7','G','A','A']
BS=['d2','c#2','b1','g1','d2','c#2','g1','g1','b1','g1','d2','c#2','e2','g1','a1','a1']
def wrap(x,n=L):
    y=x[:n].copy();t=x[n:n*2];y[:len(t)]+=t;return y
def out(name,x,lufs,loop=True,fade=0):
    x=hp(np.r_[x,x] if loop else x,32);x=x[L:2*L] if loop else x;x=x/np.abs(x).max()*.8
    if fade:x[-fade:]*=np.cos(np.linspace(0,np.pi/2,fade))[:,None]
    t=W+name+'.f32';x.astype('<f4').tofile(t);src=['-f','f32le','-ar','44100','-ac','2','-i',t]
    r=subprocess.run(['ffmpeg','-hide_banner',*src,'-af','ebur128','-f','null','-'],capture_output=True,text=True).stderr;I=float(re.findall(r'I:\s+(-?[\d.]+) LUFS',r)[-1])
    pk=20*np.log10(np.abs(x).max());g=min(lufs-I,-.8-pk);subprocess.run(['ffmpeg','-y','-loglevel','error',*src,'-af',f'volume={g}dB','-c:a','libvorbis','-q:a','5',A+name+'.ogg'],check=True);print(name,'%.2fs I=%.1f gain %.1f'%(len(x)/SR,I,g),flush=True)
def loopecho(x,k,fb,n):
    y=0;e=x
    for i in range(n):e=np.roll(e,k,0)*fb;y=y+(e[:,::-1] if i%2 else e)
    return y
def lverb(x,d,b=4500):return verb(np.r_[x,x],d,b)[L:2*L]
def layers():
    s=Song(B,N,41);s.inst('pad',48,hum=.02,push=-.05);s.inst('cho',52,hum=.02,push=-.04);s.inst('kal',108);s.inst('low',49,FL,push=-.05)
    for q,c in enumerate(CH):
        b=q*4;v=V(c,57);s.ch('pad',b,4.1,v,66);s.ch('cho',b,4.1,V(c,62)[:3],50);s.n_('low',b,4.1,P(BS[q])+12,64)
        n=V(c,69)+[p+12 for p in V(c,69)];pt=[0,2,1,3,2,4,3,1] if q%2==0 else [4,2,3,1,2,0,1,2]
        for i,k in enumerate(pt):s.n_('kal',b+i*.5,.6,n[k%len(n)],78-(i%2)*14)
    x={k:wrap(y) for k,y in s.render('dA').items()}
    k=pan(x['kal'],.25);k=k+.7*loopecho(k,int(.75*60/B*SR),.45,4);y=lvl(x['pad'],.8)+lvl(x['cho'],.35)+lvl(k,.75)+lvl(x['low'],.45);y=y+.35*lverb(y,2.8);out('dusk_a',y,-20)
    s=Song(B,N,42);s.inst('g',25);s.inst('g2',25);s.inst('cel',42,push=-.03);s.inst('bs',35);s.inst('pi',0);s.inst('sh',0,drum=True)
    cel="f#3:3 e3:1|e3:3 c#3:1|d3:2 f#3:2|g3:3 b3:1|a3:3 f#3:1|e3:2 a3:2|b3:3 a3:1|g3:4|f#3:3 d3:1|g3:2 b3:2|a3:3 f#3:1|e3:3 c#3:1|e3:2 g3:2|b3:3 a3:1|a3:4|c#4:2 e4:2".split('|')
    for q,c in enumerate(CH):
        b=q*4;v=V(c,50);w=v+[p+12 for p in v]
        for i,k in enumerate([0,2,3,1,4,3,2,3]):s.n_('g',b+i*.5,1.,w[k%len(w)],84 if i in(0,4) else 68)
        for i in(0,1.5,3):s.ch('g2',b+i,1.2,V(c,62),58,.012)
        for o,d in((0,1.4),(1.5,.9),(2.5,1.4)):s.n_('bs',b+o,d,P(BS[q])+(12 if o==1.5 else 0),88)
        s.mel('cel',b,cel[q],78);s.ch('pi',b,3.8,[P(BS[q])+12]+V(c,66),58)
        s.grid16('sh',b,'xoxoxoxoxoxoxoxo',70,54,32);s.n_('sh',b+1,.2,54,48);s.n_('sh',b+3,.2,54,52)
    x={k:wrap(y) for k,y in s.render('dB').items()}
    y=lvl(pan(hp(x['g'],110),-.4),.8)+lvl(pan(hp(x['g2'],220),.45),.42)+lvl(x['cel'],.62)+lvl(x['bs'],.8)+lvl(pan(x['pi'],.1),.45)+lvl(pan(x['sh'],.35),.16);y=y+.2*lverb(lvl(x['cel'],.6)+lvl(x['g'],.4)+lvl(x['pi'],.4),2.0);out('dusk_b',y,-18)
    s=Song(B,N,43);s.inst('vn',48,push=-.05,hum=.015);s.inst('vs',40,push=-.03);s.inst('hn',60,push=-.03);s.inst('ch',52,push=-.05);s.inst('tk',116);s.inst('cy',0,drum=True);s.inst('fl',73);s.inst('gl',9)
    ml="a4:1.5 b4:.5 d5:2|c#5:1.5 b4:.5 a4:2|d5:1.5 e5:.5 f#5:2|e5:1 d5:1 b4:2|f#5:2 a5:2|g5:.5 f#5:.5 e5:3|d5:1.5 b4:.5 g4:1 b4:1|d5:4|~f#5:1.5 g5:.5 a5:2|b5:2 a5:1 g5:1|f#5:1.5 e5:.5 d5:2|e5:1 f#5:1 c#5:2|~g5:2 b5:2|a5:1.5 g5:.5 d5:2|e5:4|c#5:2 e5:1 g5:1".split('|')
    for q,c in enumerate(CH):
        b=q*4;s.mel('vn',b,ml[q],92,leg=1.);s.mel('vn',b,ml[q],74,-12,1.);s.mel('vs',b,ml[q],80,leg=.98)
        s.ch('hn',b,3.9,V(c,50),72);s.ch('ch',b,4.05,V(c,62),76);s.ch('ch',b,4.05,[p+12 for p in V(c,62)][:2],60)
        s.n_('tk',b,1.5,38,104);s.n_('tk',b+2.5,1,41,80);s.n_('tk',b+3,1,38,88)
        if q%4==0:s.n_('cy',b,3,49,62)
        if q in(7,15):
            for i in range(16):s.n_('tk',b+i*.25,.4,38+(i%3),52+i*4)
        if q>=8:
            for i,p in enumerate((V(c,81)*3)[:8]):s.n_('gl',b+i*.5,.5,p,50)
        if q in(3,7,11):s.mel('fl',b+2,"b5:.5 d6:.5 f#6:.5 a6:.5" if q!=11 else "a5:.5 c#6:.5 e6:.5 a6:.5",66)
    x={k:wrap(y) for k,y in s.render('dC').items()}
    y=lvl(x['vn'],1.)+lvl(pan(x['vs'],-.2),.5)+lvl(pan(x['hn'],.25),.62)+lvl(x['ch'],.6)+lvl(lp(x['tk'],1800),.75)+lvl(hp(x['cy'],400),.12)+lvl(x['fl'],.2)+lvl(pan(x['gl'],.4),.2);y=y+.35*lverb(y,2.6,5000);out('dusk_c',y,-17)
def moon():
    s=Song(66,68,44);s.inst('g',24);s.inst('pi',0);s.inst('st',48,push=-.06);s.inst('fl',73,push=-.02);s.inst('cel',42,push=-.03);s.inst('gl',10)
    ch=['D','M','G','G','D','A','G','G','Bm','A','G','D','Em7','A','D','G','D'];ch[1]='D'
    ml={4:"~f#5:2 e5:1 d5:1",5:"e5:3 a4:1",6:"b4:2 d5:2",7:"d5:4",8:"~f#5:2 a5:2",9:"g5:1 f#5:1 e5:2",10:"d5:2 b4:2",11:"a4:4",12:"g4:1 b4:1 e5:2",13:"~e5:1.5 d5:.5 c#5:2",14:"d5:4"}
    for q,c in enumerate(ch):
        b=q*4;w=V(c,50)+V(c,62)
        for i,k in enumerate([0,3,4,5,4,3,5,4]):s.n_('g',b+i*.5,1.6,(w+[w[-1]+12])[k],70-6*(i%2)) if q<16 else 0
        s.n_('pi',b,4,R(c,38),56)
        if q>=2:s.ch('st',b,4.1,V(c,57),44+min(q,10)*2)
        if q in ml:s.mel('fl' if q<8 else 'cel',b,ml[q],74,0 if q<8 else -12,.98);s.mel('pi',b,ml[q],46,12)
        if q in(3,7,11,15):s.mel('gl',b+1,"d6:.5 a6:.5 f#6:.5 d7:1.5",50)
    s.ch('g',64,4,[38,45,50,57,62,66],66,.06);s.ch('pi',64,4,[38,50,57,66,74],50)
    x=s.render('moon',6);y=lvl(pan(hp(x['g'],90),-.2),.9)+lvl(pan(x['pi'],.2),.5)+lvl(x['st'],.5)+lvl(x['fl'],.55)+lvl(x['cel'],.6)+lvl(pan(x['gl'],.4),.18);y=y+.3*verb(y,3.2,4500);out('moonrise',y,-19,False,int(3*SR))
def big():
    "one enormous drum: a slow skin, a deep shell, and the air of the whole park answering"
    t=np.arange(int(5.5*SR))/SR;r=np.random.default_rng(6);f=46*(1+.55*np.exp(-t/.035));x=np.sin(2*np.pi*np.cumsum(f)/SR)*np.exp(-t/.85)
    for m,a,d in((1.59,.42,.45),(2.14,.28,.33),(2.65,.2,.24),(3.16,.12,.18)):x+=a*np.sin(2*np.pi*46*m*t*(1+.05*0)+m)*np.exp(-t/d)
    x+=.5*lp(r.normal(size=len(t)),900)*np.exp(-t/.02)+.12*bp(r.normal(size=len(t)),700,3000)*np.exp(-t/.006);x=np.tanh(x*1.3);y=np.stack([x,x],1);y=y+.55*verb(y,3.6,1400)
    y[-20000:]*=np.linspace(1,0,20000)[:,None];out('grandmother',y,-14,False)
def crickets():
    n=int(14*SR);y=np.zeros((n,2));r=np.random.default_rng(8)
    for k in range(9):
        f=r.uniform(3900,5100);rate=r.choice([14,16,18])/14*r.integers(1,3);pul=r.uniform(26,34);g=r.uniform(.15,1)**1.5;p=r.uniform(-.8,.8);t=np.arange(n)/SR;fp=round(pul*14)/14;ff=round(f*14)/14
        rt=round(rate*14)/14;gate=(((t*rt+r.random())%1)<.55);gate=lp(gate.astype(float),40);c=np.sin(2*np.pi*ff*t)*np.clip(np.sin(2*np.pi*fp*t),0,1)**1.5*gate*g;y+=np.stack([c*(1-p),c*(1+p)],1)
    k=2000;y[:k]=y[:k]*np.linspace(0,1,k)[:,None];y[-k:]*=np.linspace(1,0,k)[:,None];out('crickets',y,-26,False)
if __name__=='__main__':
    for a in sys.argv[1:]:globals()[a]()

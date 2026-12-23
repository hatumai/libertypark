import sys;from lib import *
KI,SN,RIM,HC,HO,RD,CR,T1,T2,T3,TAMB,SH=36,38,37,42,46,51,49,48,45,41,54,70
def fill(s,t,b):
    for i,(p,v) in enumerate([(SN,80),(SN,95),(T1,95),(T1,85),(T2,100),(T2,90),(T3,110),(T3,105)]):s.n_(t,b+i*.25,.2,p,v)
def ska():
    """Third-wave Utah ska: up-strokes, walking bass, a horn line you can hum."""
    form=['i']*4+['A']*16+['B']*8+['A']*8+['s']*16+['t']*8+['d']*8+['A']*8+['B']*8+['A']*8+['e']*2;s=Song(158,len(form)*4,3)
    for a in(('gtr',27),('org',16),('bass',33),('tpt',56),('ten',66),('bone',57)):s.inst(*a)
    s.inst('dr',8,drum=True)
    A=['G','Em','C','D']*2;A=['G','Em','C','D','G','Em','Am','D7'];B=['C','D','G','Em','C','D','G','D7']
    mA="d5:.5 r:.5 d5:.5 b4:.5 r:.5 d5:.5 e5:1 | d5:.5 b4:.5 r:.5 g4:1.5 r:1 | e5:.5 r:.5 e5:.5 c5:.5 r:.5 e5:.5 g5:1 | f#5:.5 e5:.5 d5:1.5 r:1.5 | d5:.5 r:.5 d5:.5 b4:.5 r:.5 d5:.5 g5:1 | e5:.5 d5:.5 r:.5 b4:1.5 r:1 | c5:.5 r:.5 c5:.5 e5:.5 r:.5 d5:.5 c5:1 | a4:.5 b4:.5 c5:.5 a4:.5 !d5:1 r:1"
    mB="g5:1.5 e5:.5 c5:1 e5:1 | f#5:1.5 d5:.5 a4:1 d5:1 | b4:.5 d5:.5 g5:1 r:.5 g5:.5 a5:.5 b5:.5 | b5:1 g5:1 e5:2 | g5:1.5 e5:.5 c5:1 e5:1 | f#5:1.5 d5:.5 a4:1 d5:1 | g5:.5 r:.5 g5:.5 r:.5 g5:.5 f#5:.5 e5:.5 d5:.5 | !d5:2 r:2"
    hx=lambda p,c:max(x for o in range(3,7) for x in [o*12+(C(c)[0]+i)%12 for i in C(c)[1]] if x<p-2)
    q=0
    while q<len(form):
        k=form[q];b=q*4;j=0
        while j+1<16 and q+j+1<len(form) and form[q+j+1]==k:j+=1
        for z in range(j+1):
            w=z%8;cs={'B':B}.get(k,A);c=cs[w] if k not in'e' else 'G';n=cs[(w+1)%8] if k!='e' else 'G';b=(q+z)*4
            if k=='e':
                if z==0:
                    for t,p in(('tpt',79),('ten',74),('bone',59),('gtr',67),('gtr',71),('org',62),('bass',43)):s.n_(t,b,.4,p,115);s.n_(t,b+1.5,2.5,p,118)
                    s.n_('dr',b,.3,CR,110);s.n_('dr',b,.3,KI,115);s.n_('dr',b+1.5,1,CR,120);s.n_('dr',b+1.5,.5,KI,120)
                continue
            for o in(.5,1.5,2.5,3.5):
                if k!='i' or z>=2:s.ch('gtr',b+o,.16,V(c,59),92 if k!='d' else 70,.012)
                if k!='d':s.ch('org',b+o,.3,V(c,62),72)
            if k=='s' or k=='t':s.ch('org',b,3.9,V(c,55),38)
            r=R(c,40);nr=R(n,40);third=4 if c[1:2]!='m' else 3
            line=[r,r+third,r+7,(nr-1 if s.rng.random()<.6 else nr+2)] if w%2==0 else [r+12 if r<46 else r,r+7,r+third,nr-2 if nr>r else nr+1]
            for i,p in enumerate(line):s.n_('bass',b+i,.82,p,98)
            if k!='d' or z>=4:
                for i in range(8):s.n_('dr',b+i*.5,.2,HO if i%2 and k in'B' else HC,88 if i%2 else 62)
                s.n_('dr',b+2,.2,KI,108);s.n_('dr',b+2,.2,SN if k!='i' else RIM,104);s.n_('dr',b,.2,KI,70 if k!='B' else 100)
                if k=='B':s.n_('dr',b+1,.2,SN,96);s.n_('dr',b+3,.2,SN,100)
            else:
                for i in range(4):s.n_('dr',b+i,.2,RIM,75)
            if w==0 and k!='i' and k!='d':s.n_('dr',b,1,CR,98)
            if w==7 or (k=='i' and z==3):fill(s,'dr',b+2)
        L=j+1;b=q*4
        if k in'AB':
            for r0 in range(0,L,8):
                m=mA if k=='A' else mB;s.mel('tpt',b+r0*4,m,100);at=0
                for tok in m.replace('|',' ').split():
                    a,d=tok.split(':');d=float(d)
                    if a!='r':
                        c=(B if k=='B' else A)[int(at//4)%8];p=P(a.strip('!~'));x=hx(p,c);s.n_('ten',b+r0*4+at,d*.88,x,92);s.n_('bone',b+r0*4+at,d*.85,hx(x-2,c)-(0 if k=='B' else 0),94)
                    at+=d
        if k=='s':s.solo('ten',b,(A*2)[:L],{7,9,11,2,4,0},58,79,96,(.5,.95))
        if k=='t':s.solo('bone',b,A[:L],{7,9,11,2,4},48,67,104,(.5,.7))
        if k in'st':
            for z in range(L):
                if z%4==3:
                    for t in(['tpt','bone'] if k=='s' else ['tpt','ten']):
                        for o in(1.5,2.5):s.n_(t,b+z*4+o,.3,{'tpt':74,'bone':57,'ten':66}[t],90)
        if k=='d':
            for z,c in enumerate(A):
                if z>=4:
                    for t,lo in(('tpt',67),('ten',59),('bone',50)):s.n_(t,b+z*4,3.6,V(c,lo)[1],62+z*7)
        q+=L
    x=s.render('ska');sec=60/s.bpm
    g=hp(lp(drive(x['gtr'],1.5),5200),220);h=pan(x['tpt'],.18)*1+pan(x['ten'],-.3)*1.0+pan(x['bone'],.4)*1.05
    dry=lvl(x['dr'],1.15)+lvl(lp(x['bass'],1800),1.0)+lvl(pan(g,-.55),.62)+lvl(pan(x['org'],.5),.42)+lvl(h,1.05)
    master(dry+.16*verb(lvl(h,1.05)+lvl(pan(g,-.5),.5)+lvl(x['dr'],.5),1.1)+.10*echo(lvl(pan(g,-.4),.6),sec*1.5),'state_street_skank',s.n*sec+.6,1.6,title='State Street Skank')
def hop():
    """Dusty boom-bap: Rhodes, upright bass, flute sample, scratching."""
    s=Song(89,64*4,7,swing=.28);s.inst('ep',4,hum=.012);s.inst('bass',32,push=.012);s.inst('fl',73);s.inst('vib',11);s.inst('dr',0,drum=True,push=0);s.inst('sn',8,drum=True,push=.014);s.inst('hat',0,drum=True)
    ch=['Dm9','Bbmad','Gm9','A7#9'];ch=['Dm9','BbM9','Gm9','A7#9']
    hook="r:.5 a5:.5 c6:.5 a5:.5 g5:.5 f5:1 r:.5 | d5:1.5 f5:.5 r:.5 g5:.5 a5:1 | r:.5 bb5:.5 a5:.5 g5:.5 f5:.5 d5:1 r:.5 | e5:.75 f5:.25 e5:.5 c#5:1 r:1.5"
    vb="d5:.5 f5:.5 a5:1 r:2 | r:1 bb4:.5 d5:.5 f5:1 r:1 | g4:.5 bb4:.5 d5:1 r:2 | r:2 c#5:.5 e5:.5 g5:1"
    bl=[[(0,0,1),(1.75,0,.25),(2,7,.75),(2.75,10,.5),(3.5,12,.4)],[(0,0,1.2),(1.75,7,.25),(2.5,0,.5),(3.25,4,.5)],[(0,0,1),(1.5,0,.4),(2,3,.5),(2.75,7,.5),(3.5,10,.4)],[(0,0,1),(1.75,0,.25),(2.5,4,.5),(3,7,.4),(3.5,4,.4)]]
    for q in range(64):
        c=ch[q%4];b=q*4;sec=q//8;brk=sec==4 or q>=60
        s.ch('ep',b,1.6,[R(c,41)]+V(c,55,True),70,.02);s.ch('ep',b+2.5,1.2,V(c,55,True),58,.02)
        if q%4==3:s.ch('ep',b+3.5,.4,[x+1 for x in V('Dm9',55,True)],50)
        if q>=4:
            for o,i,d in bl[q%4]:s.n_('bass',b+o,d*.95,R(c,33 if c[0]!='D' else 38)+i,100)
        if q>=4 and not brk:
            k=['x.....x.x.x.....','x......xx..x....','x.....x.x.x....x','x..x...xx.......'][q%4];s.grid16('dr',b,k,KI,112)
            s.grid16('sn',b,'....X..o.o..X...' if q%2 else '....X.....o.X..o',SN,112,38)
            s.grid16('hat',b,'x.xxx.x.x.xxx.x.' if q%2 else 'x.x.x.xxx.x.x.x.',HC,74)
            if q%8==7:s.n_('hat',b+3.5,.5,HO,84)
        if brk and q<60:s.grid16('hat',b,'x...x...x...x...',HC,50)
        if sec in(1,3,5,7) and q%4==0 and q<60:s.mel('fl',b,hook,84)
        if sec in(2,4,6) and q%4==0:s.mel('vib',b,vb,80)
        if sec==6 and q%8==0:s.solo('fl',b,ch*2,{2,4,5,7,9,10,0},69,89,78,(.3,.7))
    x=s.render('hop');b=60/s.bpm;N=len(x['ep']);t=np.arange(N)/SR
    # turntable: a sung-ish "ahh" played by hand at changing speed
    n=int(.7*SR);tt=np.arange(n)/SR;src=sum(np.sin(2*np.pi*220*k*tt+k)/k for k in range(1,28));src=bp(src,650,1250)*1.4+bp(src,2300,2900)*.8+.25*bp(rg.normal(size=n),900,4000);sc=np.zeros((N,2))
    def scr(at,mv):
        for d,a,z in mv:
            k=int(d*b*SR);u=np.linspace(0,1,k);pos=(a+(z-a)*(u*u*(3-2*u)))*n*.95;y=np.interp(pos,np.arange(n),src)*np.sin(np.pi*u)**.25;i=int(at*b*SR);sc[i:i+k]+=y[:max(0,N-i),None];at+=d
    for q in(7,15,19,23,31,39,47,51,55,59):scr(q*4+2,[(.25,0,.5),(.25,.5,0),(.125,0,.35),(.125,.35,0),(.125,0,.35),(.125,.35,0),(.5,0,.9),(.5,.9,.1)] if q%16>8 else [(.5,0,.8),(.25,.8,.1),(.25,.1,.7),(.166,.7,.2),(.167,.2,.7),(.167,.7,.2),(.5,0,1)])
    cr=np.zeros(N);i=rg.integers(0,N,int(N/SR*11));cr[i]=rg.normal(size=len(i))*rg.random(len(i))**2;cr=lp(cr,5000)*2.4+lp(rg.normal(size=N),2500)*.012;wob=.0009*np.sin(2*np.pi*.55*t)+.0003*np.sin(2*np.pi*6.1*t)
    warp=lambda y:np.stack([np.interp(t+wob,t,y[:,c]) for c in(0,1)],1)
    tr=1+.22*np.sin(2*np.pi*4.6*t);ep=warp(lp(x['ep'],3400))*np.stack([tr,2-tr],1);fl=warp(bp(x['fl'],350,4200));kk=drive(x['dr'],1.6);sn=drive(x['sn'],1.6)
    dry=lvl(kk,1.0)+lvl(sn,.95)+lvl(pan(x['hat'],.2),.27)+lvl(lp(x['bass'],900),1.25)+lvl(ep,.85)+lvl(pan(fl,-.2),.5)+lvl(pan(warp(x['vib']),.35),.36)+lvl(pan(sc,.1),.34)
    master(dry+.12*verb(lvl(sn,.6)+lvl(fl,.6)+lvl(ep,.4),.9,3500)+.35*echo(lvl(fl,.4)+lvl(sc,.25),b*.75)+cr[:,None]*.09,'crate_on_ninth',s.n*b+1.5,4,title='Crate on Ninth',warm=7500)
def jam():
    """Late set at a downtown club: clav, wah guitar, organ, long build."""
    s=Song(101,72*4,11,swing=.14);s.inst('clav',7);s.inst('gt',27);s.inst('org',18);s.inst('bass',33);s.inst('sax',66);s.inst('ld',29);s.inst('dr',8,drum=True);s.inst('cg',0,drum=True)
    head="r:.5 e5:.25 g5:.25 a5:.5 b5:.5 r:.25 a5:.25 g5:.5 e5:1 | r:.5 d5:.25 e5:.25 g5:.5 e5:.75 d5:.25 b4:1.5 | r:.5 e5:.25 g5:.25 a5:.5 b5:.5 r:.25 d6:.25 b5:.5 a5:1 | g5:.5 a5:.25 g5:.25 e5:.5 d5:.5 ~e5:1.5 r:.5"
    br="c5:.5 e5:.5 g5:1 ~b5:1.5 a5:.5 | b4:.5 d5:.5 f#5:1 ~a5:1.5 g5:.5 | c5:.5 e5:.5 g5:1 b5:1 d6:1 | !c#6:2 b5:1 a5:1"
    # head 8..24, bridge 24..28, head 28..32, organ 32..44, guitar 44..60, out
    def cd(q):
        if 24<=q<28 or 60<=q<64:return ['CM7','Bm7','CM7','A7'][q%4]
        return 'Em7' if q%4<2 else 'A7'
    for q in range(72):
        b=q*4;c=cd(q);r=R(c,28 if c[0]=='E' else 33);bz=c in('CM7','Bm7') ;up=max(0,(q-44)/16) if 44<=q<60 else 0
        if q>=71:
            for t,p in(('bass',28),('org',64),('org',67),('gt',62),('clav',64),('sax',64)):s.n_(t,b,2.5,p,112)
            s.n_('dr',b,1,CR,115);s.n_('dr',b,.4,KI,115);break
        if q>=2:
            for o,i,d,v in([(0,0,.4,112),(.75,0,.2,80),(1,10,.2,85),(1.25,12,.4,100),(2.5,7,.2,92),(2.75,10,.2,88),(3,12,.3,96),(3.5,5 if c[0]=='E' else 10,.2,84),(3.75,7,.2,84)] if q%2==0 else [(0,0,.7,112),(1.5,0,.2,88),(1.75,3 if c[0]=='E' else 4,.2,84),(2,5,.4,94),(2.75,7,.2,88),(3.25,10,.2,90),(3.5,7,.3,86)]):s.n_('bass',b+o,d,r+i,v)
        lo=59
        if not bz:
            for i,k in enumerate('x..x..xo.x..x.o.' if q%2==0 else 'x..x..x..xo.x..x'):
                if k!='.':s.ch('clav',b+i*.25,.13 if k=='o' else .2,V(c,lo)[-3:] if k=='x' else [52],88 if k=='x' else 60)
        if q>=4:
            for i in range(16):
                if (i%4 in(2,3) or s.rng.random()<.3):s.ch('gt',b+i*.25,.08 if i%4!=2 else .2,V('Em7' if c=='Em7' else c,64)[-3:],88 if i%4==2 else 55,.006)
        if q>=8 and(q<32 or q>=44):s.ch('org',b,3.8,V(c,55),46+int(34*up))
        s.grid16('dr',b,('x.x.......x..x..' if q%2==0 else 'x..x..x...x.....') if q>=2 else '................',KI,110)
        if q>=2:s.grid16('dr',b,'....X..o.o..X..o',SN,108+int(8*up),36);s.grid16('dr',b,'x.x.x.x.x.x.x.x.' if up>.5 or bz else 'xoxoxoxoxoxoxoxo',RD if up>.5 or bz else HC,80,46)
        else:s.grid16('dr',b,'x...x...x...x...',HC,76)
        if q%8==0 and q>=8:s.n_('dr',b,1,CR,104)
        if q%8==7 or(up>.85):fill(s,'dr',b+2)
        if q>=4:
            for i,p in zip((0,.5,.75,1.5,2,2.5,2.75,3.5),(63,62,64,63,62,64,64,62)):s.n_('cg',b+i,.2,p,72)
        if q in(8,12,16,20,28,64):
            s.mel('sax',b,head,98,-12)
            if q>=16:s.mel('ld',b,head,80,-12)
        if q in(24,60):s.mel('sax',b,br,100,-12);s.mel('ld',b,br,84,-12)
    em={4,6,7,9,11,1,2};s.solo('org',32*4,[cd(q) for q in range(32,44)],em,64,86,92,(.5,1));s.solo('ld',44*4,[cd(q) for q in range(44,60)],{4,7,9,11,2,1},59,84,98,(.35,1))
    s.mel('sax',68*4,"r:.5 e5:.25 g5:.25 a5:.5 b5:.5 r:2 | r:.5 e5:.25 g5:.25 a5:.5 b5:.5 r:2 | d6:.5 b5:.5 a5:.5 g5:.5 a5:.5 g5:.5 e5:.5 d5:.5",104,-12)
    x=s.render('jam');b=60/s.bpm;t=np.arange(len(x['gt']))/SR;w=.45+.4*np.sin(2*np.pi*t/(b*2));e=np.abs(x['clav']).max(1);e=lp(e,9);e=e/np.percentile(e,99)
    gt=wah(x['gt'],w);cl=wah(x['clav'],.25+.6*e);ld=lp(drive(x['ld'],.7),4200);rot=1+.3*np.sin(2*np.pi*(1.1+5.2*(t>44*4*b)*(t<60*4*b))*t);og=drive(x['org'],1.3)*np.stack([rot,2-rot],1)
    dry=lvl(x['dr'],1.15)+lvl(pan(x['cg'],.45),.35)+lvl(lp(x['bass'],2200),1.1)+lvl(pan(cl,-.5),.5)+lvl(pan(gt,.55),.42)+lvl(og,.55)+lvl(x['sax'],.95)+lvl(pan(ld,.12),.85)
    master(dry+.17*verb(lvl(x['sax'],.9)+lvl(ld,.9)+lvl(og,.4)+lvl(x['dr'],.5),1.5)+.28*echo(lvl(ld,.8),b*.75),'two_sets_past_midnight',s.n*b+1.0,2.6,title='Two Sets Past Midnight')
def disco():
    """Seventies-revival dance band: strings, octave bass, chicken-scratch guitar."""
    s=Song(117,80*4,17);s.inst('gt',28);s.inst('gt2',27);s.inst('st',48);s.inst('bass',33);s.inst('br',61);s.inst('ep',4);s.inst('dr',8,drum=True);s.inst('pc',0,drum=True)
    ch=['Am9','D9','GM9','CM9','F#m7','B7','Em9','E7'];ch2=['Am7','Bm7','CM7','D7','Am7','Bm7','CM7','D7']
    sa="e5:1.5 g5:.5 b5:2 | a5:1.5 f#5:.5 d5:2 | d5:1.5 f#5:.5 a5:1.5 b5:.5 | g5:3 r:1 | a5:1.5 e5:.5 c#5:2 | b4:1 d#5:1 f#5:1 a5:1 | g5:3 f#5:1 | e5:2 g#5:2"
    sb="c6:.5 r:.5 c6:.5 b5:.5 a5:1 e5:1 | d6:.5 r:.5 d6:.5 b5:.5 a5:1 f#5:1 | e6:.5 r:.5 e6:.5 d6:.5 b5:1 g5:1 | a5:.5 b5:.5 c6:.5 d6:.5 !e6:2"
    sm="r:.5 !e5:.25 r:.25 !e5:.25 r:.75 g5:.5 e5:.5 r:1 | r:4 | r:.5 !d5:.25 r:.25 !d5:.25 r:.75 f#5:.5 d5:.5 r:1 | r:2 b4:.25 c5:.25 d5:.25 e5:.25 !g5:.5 r:.5"
    sm2="r:.5 !e5:.25 r:.25 !e5:.25 r:.75 a5:.5 f#5:.5 r:1 | r:4 | r:.5 !d5:.25 r:.25 !d5:.25 r:.75 f#5:.5 d5:.5 r:1 | r:2 b4:.25 c#5:.25 d5:.25 e5:.25 !g#5:.5 r:.5"
    sA=["r:4 | r:3 !d5:.5 !e5:.5 | r:4 | r:2.5 e5:.5 g5:.5 !b5:.5","r:4 | r:3 !d#5:.5 !f#5:.5 | r:4 | r:2.5 e5:.5 g#5:.5 !b5:.5"]
    for q in range(80):
        b=q*4;S='iiAABBAAdd'[q//8];C_=ch2 if S=='B' else ch;c=C_[q%8];r=R(c,33);tone=lambda i:r+i
        if q==79:
            for t,p in(('bass',33),('st',69),('st',76),('br',64),('br',72),('ep',60),('gt',64)):s.n_(t,b,.35,p,120)
            s.n_('dr',b,.3,KI,120);s.n_('dr',b,1,CR,120);break
        br=S=='d' and q<68
        for k in range(4):
            if not br:s.n_('dr',b+k,.2,KI,114)
            if q>=4:s.n_('dr',b+k+.5,.3,HO if q>=8 else HC,86)
            if k%2 and q>=4 and not br:s.n_('dr',b+k,.2,SN,108);s.n_('pc',b+k,.2,39,84)
            for z in(.0,.25,.75):s.n_('dr',b+k+z,.1,HC,54)
        s.grid16('pc',b,'xoxxxoxxxoxxxoxx',TAMB,56,34)
        if q%8 in(3,7) and q>=8 and not br:s.n_('dr',b+3.75,.2,SN,90);s.n_('dr',b+3.5,.2,T2,92)
        if q%8==0:s.n_('dr',b,1,CR,106)
        if q>=8 or q>=4:
            f=10 if C(c)[1][-1] in(10,14) and '9' in c and 'M' not in c or c in('B7','E7','D7','Am7','Bm7','F#m7') else 9
            for o,i,v in((0,0,112),(.5,12,96),(1,0,100),(1.5,12,98),(1.75,12,70),(2,0,104),(2.5,12,96),(3,7,96),(3.25,f,80),(3.5,12,98)):s.n_('bass',b+o,.32,r+i,v)
        vv=V(c,62,True)[-3:]
        for i,k in enumerate('..xo.xo.x.xo.x.o'):
            if k!='.':s.ch('gt',b+i*.25,.12 if k=='x' else .04,vv,94 if k=='x' else 60,.006)
        if q>=16:
            tn=V(c,52)
            for i,k in enumerate('x.xx.x.xx.xx.x.x'):
                if k=='x':s.n_('gt2',b+i*.25,.1,tn[(i//2)%len(tn)],78)
        s.ch('ep',b,1.4,V(c,57,True),62,.01);s.ch('ep',b+2.5,.6,V(c,57,True),56)
        if S in'Ad':
            s.ch('st',b,3.9,V(c,55),46)
        if S=='A' and q%8==0:s.mel('st',b,sa,96);s.mel('st',b,sa,78,12 if q>=48 else -12)
        if S=='B' and q%4==0:s.mel('st',b,sb,98);s.mel('st',b,sb,86,-12)
        if S in'iAd' and q>=8 and q%4==0 and not br:s.mel('br',b,(sm,sm2)[q%8//4] if S!='A' else sA[q%8//4],92)
        if S=='B' and q%4==3:s.ch('br',b,.4,[62,66,69],104);s.ch('br',b+2,1.8,[64,67,71],110)
    x=s.render('disco');b=60/s.bpm;t=np.arange(len(x['gt']))/SR;g=wah(hp(x['gt'],250),.5+.4*np.sin(2*np.pi*t/(b*4)))
    dry=lvl(x['dr'],1.2)+lvl(x['pc'],.24)+lvl(lp(drive(x['bass'],1.2),2600),1.1)+lvl(pan(g,.6),.46)+lvl(pan(hp(x['gt2'],200),-.6),.34)+lvl(x['st'],.85)+lvl(pan(x['br'],-.15),.62)+lvl(pan(x['ep'],-.3),.36)
    master(dry+.2*verb(lvl(x['st'],.9)+lvl(x['br'],.6)+lvl(x['dr'],.4),1.6)+.1*echo(lvl(g,.4),b*.75),'mirrorball_basement',s.n*b-2.2,1.2,title='Mirrorball Basement')
def folk():
    """Coffeehouse strummer: open-tuned steel strings, mandolin, fiddle."""
    s=Song(98,68*4,23,swing=.05);s.inst('g1',25);s.inst('g2',25,FL);s.inst('man',24+0,FL);s.tr['man']['p']=25;s.inst('fid',40);s.inst('hrm',22);s.inst('bass',32);s.inst('dr',40,drum=True);s.inst('sh',0,drum=True)
    v=['D','D','G','D','Bm','G','D','A'];cc=['G','A','D','Bm','G','D','A','A'];v[-1]='A'
    ma="f#5:1 a5:.5 f#5:.5 e5:.5 d5:1.5 | r:1 d5:.5 e5:.5 f#5:.5 a5:1.5 | b5:1 a5:.5 g5:.5 d5:1 g5:1 | f#5:2.5 r:1.5 | f#5:1 d5:.5 f#5:.5 b5:.5 a5:1.5 | g5:.5 a5:.5 b5:1 d6:.5 b5:1.5 | a5:1 f#5:.5 d5:.5 f#5:1 a5:1 | e5:3 r:1"
    mc="b5:1.5 a5:.5 g5:1 b5:1 | c#6:1.5 b5:.5 a5:2 | d6:1.5 a5:.5 f#5:1 a5:1 | b5:3 a5:.5 b5:.5 | d6:1 b5:.5 a5:.5 g5:1 b5:1 | a5:1.5 f#5:.5 d5:2 | e5:1 f#5:.5 g5:.5 a5:1 c#6:1 | ~a5:3 r:1"
    F='iVVCVCbVCo';pat=[(0,0),(.5,3),(1,2),(1.5,4),(2,1),(2.5,3),(3,2),(3.5,4)]
    for q in range(68):
        b=q*4
        S='i' if q<4 else 'VVCVCVCo'[min(7,(q-4)//8)];z=(q-4)%8;c=(cc if S=='C' else v)[z if q>=4 else q%2*2]
        quiet=S=='o' or(36<=q<0)
        r=R(c,38);tones=[r]+[x for x in V(c,r+7)+V(c,r+19)][:5]
        if q==67:s.ch('g1',b,4,[38,45,50,57,62,66],84,.05);s.n_('bass',b,3.5,38,80);s.n_('hrm',b,3.5,81,60);break
        for o,i in pat:s.n_('g1',b+o,1.4,tones[min(i,len(tones)-1)],86 if o==0 else 70+(8 if o==2 else 0))
        if S=='C' or(S=='V' and q>=20):
            for o,k in((0,92),(1,70),(1.5,62),(2.5,78),(3,72),(3.5,60)):s.ch('g2',b+o,.45,V(c,50)+V(c,62),k-14,.014 if o%1==0 else .009)
        if q>=12 and S!='o':s.n_('bass',b,1.8,R(c,33),92);s.n_('bass',b+2,.9,R(c,33)+(7 if R(c,33)<41 else -5),82);s.n_('bass',b+3,.8,R(c,33)+(0),74)
        if q>=12 and S!='o':
            s.n_('dr',b,.2,KI,84);s.n_('dr',b+2.5,.2,KI,66)
            for o in(1,3):s.n_('dr',b+o,.3,SN if S=='C' else 39 if False else SN,74 if S=='C' else 52)
            s.grid16('sh',b,'xoxoxoxoxoxoxoxo',SH,58,34)
        if q>=4 and z==0 and q<67:
            if S=='V' and q in(4,12):s.mel('hrm' if q==12 else 'man',b,ma,84)
            if S=='V' and q==28:s.mel('fid',b,ma,84);s.mel('fid',b,ma,64,-12)
            if S=='V' and q==44:s.solo('man',b,v,{2,4,6,9,11},62,86,92,(.6,1))
            if S=='C':s.mel('fid',b,mc,86);s.mel('hrm' if q>40 else 'man',b,mc,72,-12)
            if S=='o':s.mel('hrm',b,' '.join(ma.split('|')[:4]),70)
    x=s.render('folk');b=60/s.bpm
    man=hp(x['man'],320);man=pan(man,.4)+.6*np.roll(pan(man,-.1),int(.018*SR),0)
    dry=lvl(pan(hp(x['g1'],90),-.35),.95)+lvl(pan(hp(x['g2'],200),.5),.42)+lvl(man,.62)+lvl(pan(x['fid'],.1),.6)+lvl(pan(x['hrm'],-.1),.52)+lvl(x['bass'],.8)+lvl(x['dr'],.55)+lvl(pan(x['sh'],.35),.13)
    master(dry+.2*verb(dry-lvl(x['bass'],.8),1.7,4500),'cottonwood_letters',s.n*b+1.6,3,title='Cottonwood Letters',warm=9500,lufs=-14.5)
def circle():
    """Made for the lawn: hand drums, didgeridoo drone, thumb piano, wooden flute."""
    s=Song(104,64*4,29);s.inst('dj',0,drum=True,hum=.012);s.inst('dj2',0,drum=True,hum=.014);s.inst('sh',0,drum=True);s.inst('kal',108);s.inst('kal2',108);s.inst('fl',77);s.inst('ud',116);s.inst('bass',32);s.inst('voc',52)
    k1="d5:.5 a4:.5 c5:.25 d5:.25 f5:.5 d5:.5 a4:.5 g4:.5 a4:.5 | d5:.5 a4:.5 c5:.25 d5:.25 g5:.5 f5:.5 d5:.5 c5:.5 a4:.5";k2="r:.75 f5:.25 r:.5 a5:.5 r:.75 g5:.25 r:.5 f5:.5 | r:.75 f5:.25 r:.5 c6:.5 r:.75 a5:.25 r:.5 g5:.5"
    f1="~d6:3 c6:.5 a5:.5 | g5:1 a5:2.5 r:.5 | ~f6:2 d6:.5 c6:.5 a5:1 | ~d6:3 r:1";f2="a5:.5 c6:.5 d6:2 c6:1 | ~f6:1.5 g6:.5 f6:1 d6:1 | c6:.5 d6:.5 c6:.5 a5:.5 g5:1 a5:1 | d5:3.5 r:.5"
    vx="d4:2 f4:2 | g4:2 a4:2 | c5:2 a4:1 g4:1 | a4:4"
    for q in range(64):
        b=q*4;e=min(1,q/40)+(0 if q<56 else -.5);dn=40<=q<44
        if q>=4 and not dn:
            s.grid16('dj',b,'X..x..x.X..x..x.' if q%2 else 'X..x..x.X.x...x.',64,92+int(18*e));s.grid16('dj',b,'..x..x...x..x..x' if q%2 else '..xx.x...x.xx..x',62,70+int(20*e),40)
            if q<60:s.grid16('ud',b,'x.......x..x....',38,86)
        if q>=12 and not dn and q<60:s.grid16('dj2',b,'x.xo.xx.x.xo.x.x',61,70+int(15*e),40);s.grid16('dj2',b,'.x..x..x.x..x.x.',60,66+int(18*e))
        if q>=28 and not dn and q<60 and q%4>=2:
            for i in range(16):
                if s.rng.random()<.6:s.n_('dj2',b+i*.25,.1,int(s.rng.choice([60,61,62,63])),int(s.rng.integers(70,118)))
        if q>=8:s.grid16('sh',b,'xoxoxoxoxoxoxoxo',SH if q%16<8 else 69,58,32)
        if q>=16 and not dn and q<60:s.grid16('sh',b,'x..x..x...x.x...',56 if False else 77,60)
        if q%2==0 and q<62:s.mel('kal',b,k1,86)
        if q%2==0 and 8<=q<60:s.mel('kal2',b,k2,72)
        if q in(16,32,48):s.mel('fl',b,f1,88);s.mel('fl',b+16,f2,90)
        if q==24:s.solo('fl',b,['Dm7']*8,{2,5,7,9,0},69,89,84,(.2,.7))
        if q>=12 and q<62 and not dn:
            for o,p in((0,38),(1.5,38),(2.5,45),(3,41 if q%4==3 else 36)):s.n_('bass',b+o,.7,p,92)
        if q in(40,44,52):s.mel('voc',b,vx,74);s.mel('voc',b,vx,66,12 if q>44 else 7*0-12)
    x=s.render('circ');b=60/s.bpm;N=len(x['kal']);t=np.arange(N)/SR
    # didgeridoo: buzzing drone at D with breathing rhythm and moving mouth formants
    f=73.4*(1+.003*np.sin(2*np.pi*.3*t));ph=np.cumsum(f)/SR;raw=sum(np.sin(2*np.pi*ph*k+k*.7)/k**.8 for k in range(1,22));pu=(t/b)%2;br=.55+.45*np.maximum(np.exp(-pu*2.2),np.exp(-((pu-1.25)%2)*4));mo=.5+.5*np.sin(2*np.pi*t/(b*4)-1)*np.sin(2*np.pi*t/(b*.5)*1.)
    d=np.stack([raw,raw],1);dg=(lp(d,260)*1.0+.6*wah(d*.5,mo*.75))*br[:,None];ev=np.interp(t/b,[0,3,16,60,150,166,176,180,240,256],[.5,1,1,.5,.5,1,1,.55,.6,.2]);dg*=ev[:,None]
    dj=lp(x['dj'],6000)+.0;dj=dj+np.stack([np.interp(t*.62,t,x['dj'][:,c])*0 for c in(0,1)],1)
    dry=lvl(dj,1.1)+lvl(pan(x['dj2'],.4),.62)+lvl(pan(x['sh'],-.4),.18)+lvl(lp(x['ud'],400),.7)+lvl(pan(x['kal'],-.35),.62)+lvl(pan(x['kal2'],.5),.36)+lvl(x['fl'],.7)+lvl(x['bass'],.7)+lvl(x['voc'],.42)+lvl(dg,.55)
    master(dry+.3*verb(lvl(x['fl'],.8)+lvl(x['voc'],.5)+lvl(x['kal'],.4)+lvl(dj,.35),2.2,4200)+.25*echo(lvl(x['fl'],.7)+lvl(x['kal2'],.3),b*.75),'hill_north_of_the_pond',s.n*b+1.5,4.5,title='Hill North of the Pond')
if __name__=='__main__':
    for a in sys.argv[1:]:globals()[a]()

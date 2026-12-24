"""Sounds that belong to one place: paddleboat, playground, pool, tennis, aviary ponds and parrots, sprinkler, and the carnival waltz."""
import sys;sys.path.insert(0,'/home/user/tools')
from audio import *
r=np.random.default_rng(77)
def bubble(f,d,g=1,rise=.35):
    # a bubble closing under water rings like a small bell whose pitch slides up
    t=T(d*6);return np.sin(2*np.pi*np.cumsum(f*(1+rise*t/(d*6)))/SR)*np.exp(-t/d)*np.minimum(1,t/.0015)*g
def slosh(d,lo,hi,peak=.35,seed=0):
    # water thrown by a blade: noise that opens up and closes again, never a hard edge
    n=int(d*SR);t=np.arange(n)/n;x=np.random.default_rng(seed).normal(size=n);e=(np.clip(t/peak,0,1)**1.6)*np.clip((1-t)/(1-peak),0,1)**1.8
    a=bp(x,lo,hi*.45);b=bp(x,hi*.4,hi);return (a*e+b*e**2.2*.55)
def drops(buf,at,span,n,lo=700,hi=3800,g=.12):
    for _ in range(n):put(buf,bubble(np.exp(r.uniform(np.log(lo),np.log(hi))),r.uniform(.004,.014)),at+r.random()**1.7*span,g*r.uniform(.3,1),r.uniform(-.6,.6))
def water_bed(L,lo,hi,mod):
    X=np.fft.rfft(r.normal(size=L));f=np.fft.rfftfreq(L,1/SR);X*=((f>lo)&(f<hi))/np.maximum(f,60)**.6;x=np.fft.irfft(X,L);t=np.arange(L)/L
    return x/x.std()*np.clip(1+sum(mod*np.sin(2*np.pi*(k*t+r.random()))/k**.5 for k in(2,3,5,8)),.2,3)
def paddle():
    sec=6.4;L=int(sec*SR);y=np.zeros((L,2));bed=water_bed(L,220,2200,.35);y+=np.stack([bed,np.roll(bed,900)],1)*.055
    for i in range(16): # blades dipping, never twice the same
        at=i*.4+r.normal(0,.022);d=r.uniform(.42,.6);lo=r.uniform(260,420)
        put(y,slosh(d,lo,r.uniform(3200,5200),r.uniform(.3,.45),i),at,.42*r.uniform(.6,1),r.uniform(-.35,.35))
        drops(y,at+.16,.5,14);
        for _ in range(3):put(y,bubble(r.uniform(240,620),r.uniform(.012,.03),1,.5),at+r.uniform(.05,.3),.10,r.uniform(-.4,.4))
    save('paddle',loopverb(y,.35,.10,5000),.55)
def splashes():
    y=np.zeros((int(1.7*SR),2));put(y,slosh(.75,320,5200,.12,91),.0,.9,-.2);put(y,slosh(.9,260,3600,.25,92),.10,.6,.3);drops(y,.12,1.2,90,g=.16)
    for _ in range(10):put(y,bubble(r.uniform(180,520),r.uniform(.015,.04),1,.6),r.uniform(.05,.6),.13)
    y[-2000:]*=np.linspace(1,0,2000)[:,None];save('splash',y,.6)
    y=np.zeros((int(1.0*SR),2));put(y,slosh(.6,300,2600,.4,93),.0,.6);drops(y,.2,.6,24,g=.12)
    for _ in range(6):put(y,bubble(r.uniform(200,480),r.uniform(.015,.035),1,.5),r.uniform(.1,.5),.16)
    y[-2000:]*=np.linspace(1,0,2000)[:,None];save('lap',y,.45)
VOW={'a':(1000,1600,3300),'e':(700,2500,3500),'i':(420,3000,3800),'o':(620,1150,3200),'u':(450,1100,3100)}
def kid(notes,vowels,d,f0,breath=.06):
    """a child's voice: pulse train through three resonances gliding between vowels"""
    t=T(d);u=np.linspace(0,1,len(t));f=np.interp(u,np.linspace(0,1,len(notes)),notes)*f0*(1+.012*np.sin(2*np.pi*5.6*t)+.006*lp(r.normal(size=len(t)),30)*8)
    ph=np.cumsum(f)/SR;src=sum(np.sin(2*np.pi*ph*k)/k**1.25 for k in range(1,12))+breath*r.normal(size=len(t))
    y=0;m=len(vowels)
    for i,v in enumerate(vowels):
        w=np.clip(1-np.abs(u*(max(m-1,1))-i),0,1) if m>1 else 1
        y=y+w*sum(bp(src,F*.87,F*1.14)*g for F,g in zip(VOW[v],(1,.55,.22)))
    return y*np.clip(t/.03,0,1)*np.clip((d-t)/.06,0,1)
def shout():
    k=r.integers(8);f=r.uniform(300,430)
    if k==0:return kid([1,1.5,1.35],'ae',r.uniform(.35,.6),f)              # hey!
    if k==1:return kid([1.2,1.9,1.7,1.1],'uii',r.uniform(.8,1.4),f)         # wheee
    if k==2:return np.concatenate([kid([1.2,1.0],'a',.12,f*1.2,.2) if i%1==0 else 0 for i in range(r.integers(4,8))])  # laughing
    if k==3:return np.concatenate([kid([1,1.1],'a',.17,f),np.zeros(1500),kid([1.4,1.3,1.0],'oi',.3,f)])
    if k==4:return np.concatenate([kid([1.35,1.3],'o',.26,f),kid([1.05,1.0],'a',.34,f)])   # mo-om
    if k==5:return kid([1.6,2.1,1.8],'i',r.uniform(.3,.5),f)                 # squeal
    if k==6:return np.concatenate([kid([a,a],v,.19,f) for a,v in((1.19,'e'),(1,'a'),(1.33,'e'),(1.19,'a'),(1,'o'))]) # na na na
    return np.concatenate([kid([1,1.2],'o',.14,f),kid([1.3,1.1],'e',.2,f),kid([1.1,.95],'a',.24,f)])
def outdoors(y,w,f):return lp(loopverb(y,.9,w,3500),f)
def playground():
    L=int(34*SR);y=np.zeros((L,2));bed=r.normal(size=L)
    for _ in range(46):put(y,shout(),r.uniform(0,34),r.uniform(.12,1)**1.6,r.uniform(-.85,.85))
    for i in range(20): # a swing that wants oil
        at=i*1.7;t=T(.34);f=1180+(160 if i%2 else 0);put(y,bp(np.sin(2*np.pi*np.cumsum(f+220*np.sin(np.pi*t/.34)+lp(r.normal(size=len(t)),200)*500)/SR),800,4200)*np.sin(np.pi*t/.34)**2,at,.10,-.5)
    for _ in range(70):t=T(.09);put(y,bp(r.normal(size=len(t)),250,1500)*np.exp(-t/.02)*np.minimum(1,t/.008),r.uniform(0,34),.12*r.uniform(.3,1),r.uniform(-.8,.8))
    save('playground',outdoors(y,.35,5200),.45)
def pool():
    L=int(30*SR);y=np.zeros((L,2));b=water_bed(L,250,2600,.3);y+=np.stack([b,np.roll(b,1200)],1)*.03
    for _ in range(30):put(y,shout(),r.uniform(0,30),r.uniform(.1,.8)**1.5,r.uniform(-.8,.8))
    for _ in range(13):
        at=r.uniform(0,30);g=r.uniform(.25,.9);p=r.uniform(-.7,.7);put(y,slosh(r.uniform(.5,.9),260,4800,.14,r.integers(9999)),at,g,p);drops(y,at+.15,.8,18,g=.10*g)
    for at in(7.2,21.5):
        t=T(.5);put(y,bp(np.sin(2*np.pi*2750*t*(1+.004*np.sin(2*np.pi*38*t)))+.5*r.normal(size=len(t)),2300,3400)*np.clip(t/.01,0,1)*np.clip((.5-t)/.04,0,1),at,.16,.4)
    save('pool',outdoors(y,.45,5600),.45)
def tennis():
    L=int(26*SR);y=np.zeros((L,2));at=.5
    while at<24:
        for k in range(r.integers(3,8)):
            t=T(.12);side=-.7 if k%2 else .7;put(y,(np.sin(2*np.pi*(520+r.uniform(-60,60))*t)*np.exp(-t/.018)+.5*bp(r.normal(size=len(t)),900,4000)*np.exp(-t/.008))*np.minimum(1,t/.0015),at,r.uniform(.5,.9),side)
            put(y,(np.sin(2*np.pi*210*t)*np.exp(-t/.016)+.3*bp(r.normal(size=len(t)),400,1800)*np.exp(-t/.01))*np.minimum(1,t/.002),at+r.uniform(.65,.8),.28,-side*.8)
            at+=r.uniform(1.15,1.45)
            if at>25:break
        at+=r.uniform(1.8,3.5)
    save('tennis',outdoors(y,.3,5000),.4)
def sprinkler():
    n=26;p=.31;L=int(n*p*2*SR);y=np.zeros(L)
    for i in range(n):put(y,bp(r.normal(size=int(.16*SR)),1800,8500)*np.exp(-T(.16)/.045)*np.minimum(1,T(.16)/.006),i*p*1.5,.8);
    a=n*p*1.5;put(y,bp(r.normal(size=int((L/SR-a)*SR)),2200,9000)*(.5+.5*np.sign(np.sin(2*np.pi*21*T(L/SR-a)[:int((L/SR-a)*SR)])))*.35,a,.6)
    y+=water_bed(L,1500,8000,.2)*.05;save('sprinkler',y,.25)
def parrots():
    L=int(26*SR);y=np.zeros((L,2))
    for _ in range(42):
        k=r.integers(4);f=r.uniform(900,1900)
        d=r.uniform(.08,.32);t=T(d);c=f*(1+.5*np.sin(np.pi*t/d))*(1+.25*lp(r.normal(size=len(t)),70)*3);ph=2*np.pi*np.cumsum(c)/SR;x=bp(sum(np.sin(ph*i)/i for i in range(1,8)),700,6500)*np.sin(np.pi*t/d)**.7
        at=r.uniform(0,26);g=r.uniform(.12,.9)**1.5;p=r.uniform(-.8,.8)
        for j in range(r.integers(1,5)):put(y,x,at+j*(d+.05),g*(1-.12*j),p)
    save('parrots',outdoors(y,.25,7000),.4)
def marsh():
    L=int(32*SR);y=np.zeros((L,2));b=water_bed(L,250,2200,.4);y+=np.stack([b,np.roll(b,1500)],1)*.035
    for _ in range(26):
        at=r.uniform(0,32);g=r.uniform(.12,.8)**1.4;p=r.uniform(-.85,.85);k=r.integers(4)
        if k==0:      # duck, three or four falling quacks
            for i in range(r.integers(2,6)):
                t=T(.16);ph=np.cumsum(500*(1-.25*t/.16))/SR;put(y,bp((ph%1)-.5,700,2600)*np.sin(np.pi*t/.16)**.6,at+i*.23,g*(1-.13*i),p)
        elif k==1:    # stilt, sharp and quick
            for i in range(r.integers(4,9)):t=T(.07);put(y,np.sin(2*np.pi*np.cumsum(2600-500*t/.07)/SR)*np.sin(np.pi*t/.07),at+i*.14,g*.35,p)
        elif k==2:    # blackbird: a click, then a rusty gate
            t=T(.7);c=3300+500*np.sin(2*np.pi*31*t);put(y,np.sin(2*np.pi*np.cumsum(c)/SR)*np.sin(np.pi*t/.7),at,g*.3,p)
        else:         # goose
            for i in range(2):
                t=T(.2);ph=np.cumsum(np.where(t<.07,420,640))/SR;put(y,bp(sum(np.sin(2*np.pi*ph*q)/q for q in range(1,9)),350,2800)*np.sin(np.pi*t/.2)**.5,at+i*.42,g*.5,p)
        if r.random()<.4:drops(y,at+.3,.8,10,g=.08)
    save('marsh',outdoors(y,.35,6500),.4)
def carnival():
    """an original waltz in three strains for calliope, bells and a very polite drum"""
    b=60/138;bars=64;L=int(bars*3*b*SR);y=np.zeros((L,2))
    C={'C':(48,60,64,67),'F':(53,60,65,69),'G':(43,59,62,65),'Am':(45,60,64,69),'Dm':(50,57,62,65),'E':(40,59,62,68),'D':(50,57,60,66),'A':(45,57,61,67),'Fm':(53,60,65,68)}
    A1='C C G G G G C C'.split();A2='C C F F Dm G C C'.split();B1='Am Am E E E E Am Am'.split();B2='F F C A D D G G'.split();C1='F Fm C A Dm G C G'.split();C2='F Fm C A D G C C'.split()
    ch=A1+A2+B1+B2+A1+A2+C1+C2
    a1=[(67,1),(72,1),(76,1),(79,2),(76,1),(77,1),(74,1),(71,1),(74,3),(67,1),(71,1),(74,1),(77,2),(74,1),(76,1),(74,1),(73,1),(72,2),(0,1)]
    a2=[(67,1),(72,1),(76,1),(84,2),(79,1),(81,1),(84,1),(81,1),(77,3),(74,1),(77,1),(81,1),(79,1),(77,1),(71,1),(72,3),(72,1),(0,2)]
    b1=[(76,1.5),(77,.5),(76,1),(72,2),(69,1),(71,1.5),(72,.5),(74,1),(76,3),(80,1.5),(81,.5),(80,1),(76,2),(74,1),(72,1),(71,1),(74,1),(69,3)]
    b2=[(81,1),(84,1),(81,1),(77,3),(79,1),(84,1),(79,1),(76,2),(73,1),(78,1),(81,1),(78,1),(74,3),(79,1),(78,1),(79,1),(83,2),(79,1)]
    c1=[(84,2),(81,1),(80,2),(84,1),(88,1),(84,1),(79,1),(81,3),(77,1),(81,1),(86,1),(83,1),(79,1),(83,1),(84,1),(88,1),(84,1),(86,3)]
    c2=[(84,2),(81,1),(80,2),(84,1),(88,1),(84,1),(79,1),(81,3),(78,1),(81,1),(86,1),(83,1),(86,1),(83,1),(84,3),(84,1),(0,2)]
    def pipe(f,d,a=(1,.42,.3,.12,.08)):
        t=T(d);chiff=bp(r.normal(size=len(t)),f*.9,f*3)*np.exp(-t/.015)*.12
        return (sum(g*np.sin(2*np.pi*f*(k+1)*t+.35*np.sin(2*np.pi*5.2*t)*(k+1)*.4) for k,g in enumerate(a))+chiff)*np.clip(t/.018,0,1)*np.clip((d-t)/.05,0,1)
    def bell(f,d=.9):t=T(d);return (np.sin(2*np.pi*f*t)*np.exp(-t/.28)+.35*np.sin(2*np.pi*f*2.76*t)*np.exp(-t/.10))*np.minimum(1,t/.001)
    at=0
    for s,mel in enumerate((a1,a2,b1,b2,a1,a2,c1,c2)):
        at=s*24*b
        assert abs(sum(d for _,d in mel)-24)<1e-6,(s,sum(d for _,d in mel))
        for m,d in mel:
            if m:
                put(y,pipe(N(m),d*b*.93)+.5*pipe(N(m)*1.005,d*b*.93),at+r.normal(0,.006),.26,-.15)
                if s in(3,6,7) or s%4==1:put(y,bell(N(m+12)),at,.10,.45)
                if s>=4:put(y,pipe(N(m-(4 if (m%12) in(4,11,9,2) else 5)),d*b*.9,(1,.3,.15)),at,.09,.2)
            at+=d*b
    for i,c in enumerate(ch):
        q=C[c];put(y,pipe(N(q[0]),b*.85,(1,.6,.4,.2)),i*3*b,.30);put(y,drum(66,.16,'bass'),i*3*b,.16)
        for k in(1,2):
            for m in q[1:]:put(y,pipe(N(m),b*.38,(1,.3,.1)),(i*3+k)*b,.075,.25)
            put(y,hp(r.normal(size=int(.07*SR)),5000)*np.exp(-T(.07)/.016),(i*3+k)*b,.035,.3)
    save('carousel',loopverb(np.stack([bp(y[:,0],140,6500),bp(y[:,1],140,6500)],1),.7,.2),.55,4)
if __name__=='__main__':
    for f in(sys.argv[1:] or'paddle splashes playground pool tennis sprinkler parrots marsh carnival'.split()):globals()[f]()

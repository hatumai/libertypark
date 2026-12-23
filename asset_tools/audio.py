import numpy as np,subprocess,sys
from scipy.signal import butter,sosfilt,lfilter,fftconvolve
SR=44100;O='/home/user/park/assets/audio/';rng=np.random.default_rng(4)
def bp(x,lo,hi,o=2):return sosfilt(butter(o,[lo,min(hi,SR*.49)],'band',fs=SR,output='sos'),x)
def lp(x,f,o=2):return sosfilt(butter(o,f,'low',fs=SR,output='sos'),x)
def hp(x,f,o=2):return sosfilt(butter(o,f,'high',fs=SR,output='sos'),x)
def T(d):return np.arange(int(d*SR))/SR
def save(n,x,g=.9,q=5):
    x=np.asarray(x);x=x/np.abs(x).max()*g;ch=1 if x.ndim==1 else 2
    p=subprocess.run(['ffmpeg','-y','-loglevel','error','-f','f32le','-ar',str(SR),'-ac',str(ch),'-i','-','-c:a','libvorbis','-q:a',str(q),O+n+'.ogg'],input=x.astype('<f4').tobytes());print(n,'%.1fs'%(len(x)/SR),p.returncode,flush=True)
def drum(f,d,kind,v=1.):
    """membrane: modal partials + noise attack"""
    t=T(d*2.2+.05);modes=[1,1.594,2.136,2.296,2.653,2.918,3.5];y=0
    if kind=='bass':amps=[1,.12,.05,0,0,0,0];bend=.35;dc=d;nz=.05
    elif kind=='tone':amps=[.8,1,.5,.35,.2,.15,.1];bend=.05;dc=d*.55;nz=.12
    else:amps=[.25,.5,.6,.7,.7,.6,.6];bend=.02;dc=d*.28;nz=.55
    for m,a in zip(modes,amps):y=y+a*np.sin(2*np.pi*f*m*(t+bend*.02*(1-np.exp(-t/.02)))+rng.random()*.4)*np.exp(-t/(dc/m**.7))
    n=bp(rng.normal(size=len(t)),900,6500)*np.exp(-t/(.012 if kind!='slap' else .03))
    y=y+n*nz*3;y*=np.minimum(1,t/.0012);return y/np.abs(y).max()*v
def put(buf,x,at,g=1.,pan=0):
    i=int(at*SR)%len(buf);n=len(x);k=0
    while k<n:
        m=min(n-k,len(buf)-i)
        if buf.ndim==2:buf[i:i+m,0]+=x[k:k+m]*g*np.sqrt((1-pan)/2);buf[i:i+m,1]+=x[k:k+m]*g*np.sqrt((1+pan)/2)
        else:buf[i:i+m]+=x[k:k+m]*g
        k+=m;i=0
def loopverb(x,d=.7,w=.15,b=4000):
    ir=lp(rng.normal(size=int(d*SR)),b)*np.exp(-T(d)/(d/5))[:int(d*SR)];X=np.fft.rfft(x,axis=0);I=np.fft.rfft(ir,len(x));I=I/np.sqrt((ir**2).sum())
    return x+w*np.fft.irfft(X*(I if x.ndim==1 else I[:,None]),len(x),axis=0)
BPM=108;B=60/BPM
# ---- drum circle, 8 bars
def circle():
    L=int(round(32*B*SR));full=np.zeros(L);low=np.zeros(L)
    djb=[(0,'bass',1),(.75,'tone',.6),(1,'slap',.8),(1.5,'tone',.7),(1.75,'tone',.6),(2,'bass',.9),(2.5,'bass',.7),(3,'slap',.9),(3.25,'tone',.5),(3.5,'tone',.7)]
    dun=[(0,1),(1.5,.8),(2,.9),(3.5,.7)];con=[(.5,'tone',.7),(1,'slap',.6),(1.5,'tone',.6),(2.5,'tone',.7),(2.75,'tone',.7),(3.5,'slap',.6)]
    for bar in range(8):
        for f,sh,g in((72,.0,1),(78,.012,.8),(69,-.009,.7)):
            for b,k,v in djb:
                if rng.random()<.93:put(low,drum(f*{'bass':1,'tone':3.1,'slap':4.2}[k]*rng.uniform(.99,1.01),{'bass':.28,'tone':.2,'slap':.14}[k],k),(bar*4+b)*B+sh+rng.normal(0,.006),g*v*.5)
        for b,v in dun:put(low,drum(54,.42,'bass'),(bar*4+b)*B+rng.normal(0,.004),v*.8)
        for f,g in((210,.5),(245,.42),(300,.3)):
            for b,k,v in con:put(full,drum(f*rng.uniform(.99,1.01),.26,k),(bar*4+b)*B+rng.normal(0,.009),g*v)
        for s in range(16):
            n=hp(rng.normal(size=int(.05*SR)),5000)*np.exp(-T(.05)/.016);put(full,n,(bar*4+s/4)*B+rng.normal(0,.004),.05*(1.6 if s%4==2 else 1))
        for b in(0,.75,1.5,2.5,3):
            t=T(.35);put(full,(np.sin(2*np.pi*812*t)+.6*np.sin(2*np.pi*1220*t))*np.exp(-t/.07),(bar*4+b)*B+rng.normal(0,.004),.07)
        if bar%4>=2: # soloist
            for s in range(16):
                if rng.random()<.62:put(full,drum(rng.choice([255,262,330,430]),.13,rng.choice(['tone','slap'])),(bar*4+s/4)*B+rng.normal(0,.008),.42*rng.uniform(.5,1))
    # whoops and claps from the ring
    for bar in(1,3,5,7):
        for b in(1,3):
            for _ in range(7):put(full,bp(rng.normal(size=int(.09*SR)),800,3500)*np.exp(-T(.09)/.013),(bar*4+b)*B+rng.normal(0,.02),.09*rng.uniform(.5,1))
    return loopverb(low,.5,.10),loopverb(full,.6,.12)
def oneshots():
    for n,f,k,d in(('bongo_low',215,'tone',.30),('bongo_high',330,'tone',.22),('bongo_slap',470,'slap',.18),('bongo_bass',105,'bass',.30)):save(n,drum(f,d,k))
    for i in range(4):
        t=T(.16);save(f'step_grass{i}',bp(rng.normal(size=len(t)),500,3800)*np.exp(-((t-.05)/.035)**2)+.4*bp(rng.normal(size=len(t)),1500,7000)*np.exp(-((t-.09)/.02)**2),.35)
        save(f'step_hard{i}',lp(rng.normal(size=len(t)),900)*np.exp(-t/.014)+.35*bp(rng.normal(size=len(t)),1200,4500)*np.exp(-((t-.03)/.014)**2),.45)
    t=T(.5);save('coin',sum(np.sin(2*np.pi*f*t)*np.exp(-t/.12) for f in(3100,4720,6230))*np.minimum(1,t/.001),.4)
    t=T(.06);save('click',bp(rng.normal(size=len(t)),1500,6000)*np.exp(-t/.004),.5)
    t=T(.9);sp=np.cumsum(200+5200*np.clip(t/.5,0,1)**.7)/SR;save('cd_spin',(.3*np.sin(2*np.pi*sp*.4)+.4*bp(rng.normal(size=len(t)),2000,7000))*np.clip(t/.2,0,1)*np.exp(-t/.5),.18)
    y=np.zeros(int(1.3*SR));
    for i in range(4):
        t=T(.17);f=520*(1-.25*t/.17);ph=np.cumsum(f)/SR;s=np.sign(np.sin(2*np.pi*ph))*.5+((ph*1.0)%1-.5);put(y,bp(s,700,2600)*np.sin(np.pi*t/.17)**.6,.02+i*.24,1-.18*i)
    save('duck',y,.6)
    y=np.zeros(int(1.6*SR))
    for i in range(16):t=T(.05);put(y,np.sin(2*np.pi*np.cumsum(3800+1800*np.exp(-t/.012)-i*40)/SR)*np.exp(-t/.014)+.2*hp(rng.normal(size=len(t)),3000)*np.exp(-t/.01),.02+i*.085+rng.normal(0,.006),rng.uniform(.6,1))
    save('squirrel',y,.4)
    t=T(1.4);save('splash',bp(rng.normal(size=len(t)),300,3000)*np.exp(-t/.25)*np.minimum(1,t/.02)+.4*bp(rng.normal(size=len(t)),200,900)*np.exp(-t/.5),.6)
    t=T(1.5);f=560+260*np.sin(np.pi*np.clip(t/1.1,0,1));ph=np.cumsum(f)/SR;save('peacock',bp(((ph%1)-.5)+.5*np.sin(2*np.pi*ph*2),500,3500)*np.clip(t/.05,0,1)*np.clip((1.2-t)/.3,0,1),.5)
def ambience():
    L=int(40*SR);b=np.zeros((L,2))
    def chirp(kind):
        if kind==0: # house sparrow
            t=T(.09);return np.sin(2*np.pi*np.cumsum(3200+1700*np.sin(np.pi*t/.09))/SR)*np.sin(np.pi*t/.09)
        if kind==1: # robin phrase
            y=np.zeros(int(.9*SR))
            for i in range(4):
                t=T(.17);f0=rng.uniform(2000,2900);put(y,np.sin(2*np.pi*np.cumsum(f0+500*np.sin(2*np.pi*t*rng.uniform(5,9)))/SR)*np.sin(np.pi*t/.17)**.8,i*.21)
            return y
        if kind==2: # finch trill
            y=np.zeros(int(.7*SR))
            for i in range(9):t=T(.045);put(y,np.sin(2*np.pi*np.cumsum(5200-1800*t/.045)/SR)*np.sin(np.pi*t/.045),i*.07)
            return y
        y=np.zeros(int(.6*SR)) # magpie
        for i in range(5):t=T(.05);put(y,bp(rng.normal(size=len(t)),1500,4200)*np.sin(np.pi*t/.05),i*.085)
        return y*2
    for _ in range(115):put(b,chirp(rng.choice(4,p=[.55,.22,.17,.06])),rng.uniform(0,40),rng.uniform(.05,.5)**1.5,rng.uniform(-.9,.9))
    b=loopverb(b,1.2,.25,6000);save('birds',b,.5)
    def nloop(sec,lo,hi,mod):
        n=int(sec*SR);X=np.fft.rfft(rng.normal(size=n));f=np.fft.rfftfreq(n,1/SR);X*=((f>lo)&(f<hi))/np.sqrt(np.maximum(f,30));x=np.fft.irfft(X,n)
        t=np.arange(n)/n;e=1+sum(mod*np.sin(2*np.pi*(k*t+rng.random()))/k**.5 for k in(1,2,3,5,7));return x*np.clip(e,.15,3)
    save('wind',np.stack([nloop(24,250,5000,.35),nloop(24,250,5000,.35)],1),.35)
    save('water',nloop(14,180,2600,.4)+.5*nloop(14,400,1200,.6),.5)
    # crowd murmur: formant-ish babble
    n=int(20*SR);y=np.zeros(n)
    for v in range(26):
        f0=rng.uniform(95,230);at=rng.uniform(0,20)
        for ph in range(5):
            at+=rng.uniform(.3,2.5)
            for s in range(rng.integers(3,11)):
                d=rng.uniform(.09,.2);t=T(d);p=np.cumsum(f0*(1+.12*np.sin(2*np.pi*t*3+v))+0)/SR;src=((p%1)-.5);F1,F2=rng.uniform(350,800),rng.uniform(900,2200)
                put(y,(bp(src,F1*.8,F1*1.2)+.6*bp(src,F2*.88,F2*1.12))*np.sin(np.pi*t/d)**.7,at,rng.uniform(.2,1));at+=d*1.05
    save('crowd',lp(loopverb(y,1.0,.5,2500),2600),.45)
    # kids shouting far away
    n=int(18*SR);y=np.zeros(n)
    for _ in range(16):
        d=rng.uniform(.25,.7);t=T(d);f=rng.uniform(420,760)*(1+.25*np.sin(np.pi*t/d));p=np.cumsum(f)/SR;put(y,bp((p%1)-.5,900,3200)*np.sin(np.pi*t/d)**.6,rng.uniform(0,18),rng.uniform(.2,1))
    save('kids',lp(loopverb(y,1.4,.8,3000),3000),.4)
N=lambda s:440*2**((s-69)/12)
def organ():
    # original waltz for the carousel band organ
    b=60/152;ch=[(60,64,67),(65,69,72),(67,71,74),(60,64,67),(57,60,64),(62,65,69),(67,71,74),(60,64,67)]*2
    mel=[76,79,84,83,81,77,79,74,71,72,76,79,81,84,88,86,83,79,77,74,71,72,67,72, 84,83,84,81,77,81,83,79,83,84,79,76,72,76,81,81,77,74,71,74,79,72,79,72]
    L=int(48*b*SR);y=np.zeros(L)
    def pipe(f,d,a=(1,.5,.35,.2,.12)):
        t=T(d);return sum(g*np.sin(2*np.pi*f*(k+1)*t*(1+.0006*np.sin(2*np.pi*5.5*t))) for k,g in enumerate(a))*np.clip(t/.012,0,1)*np.clip((d-t)/.03,0,1)
    for i,m in enumerate(mel):put(y,pipe(N(m),b*.92)+.5*pipe(N(m)*1.004,b*.92),i*b,.3)
    for i,c in enumerate(ch):
        put(y,pipe(N(c[0]-12),b*.8),i*3*b,.35)
        for k in(1,2):
            for m in c:put(y,pipe(N(m),b*.45),(i*3+k)*b,.12)
            put(y,hp(rng.normal(size=int(.08*SR)),4000)*np.exp(-T(.08)/.02),(i*3+k)*b,.08)
        put(y,drum(70,.2,'bass'),i*3*b,.35)
    save('carousel',loopverb(bp(y,120,7000),.6,.15),.6)
    n=int(6*SR);t=np.arange(n)/SR;save('motor',sum(np.sin(2*np.pi*f*t+f)*g for f,g in((50,1),(100,.7),(150,.4),(300,.15)))+.25*np.fft.irfft(np.fft.rfft(rng.normal(size=n))*(np.fft.rfftfreq(n,1/SR)<700),n)*8*(.6+.4*np.sin(2*np.pi*2*t)),.4)
# ---- Discman songs, all original
def saw(f,d,det=.0,h=30):
    t=T(d);y=np.zeros(len(t));K=min(h,int(9000/f))
    for k in range(1,K+1):y+=np.sin(2*np.pi*f*(1+det)*k*t+k*1.7*det*100)/k
    return y
def pluck(f,d,br=.5):
    n=int(SR/f);t=int(d*SR);e=np.zeros(t);e[:n]=lp(rng.uniform(-1,1,n),2500+5500*br,1);c=.996*np.exp(-0.0);return lfilter([1],np.r_[1,np.zeros(n-1),-c*.5,-c*.5],e)*np.clip((d-np.arange(t)/SR)/.02,0,1)
def env(y,a,r):t=np.arange(len(y))/SR;return y*np.clip(t/a,0,1)*np.exp(-t/r)
def kick(v=1):t=T(.32);return np.sin(2*np.pi*(48*t+ 5.5*(1-np.exp(-t/.022))))*np.exp(-t/.11)*v+.2*hp(rng.normal(size=len(t)),2000)*np.exp(-t/.003)
def snare():t=T(.25);return .6*np.sin(2*np.pi*(185*t))*np.exp(-t/.05)+1.0*bp(rng.normal(size=len(t)),900,8000)*np.exp(-t/.07)
def hat(d=.03):t=T(d*5);return hp(rng.normal(size=len(t)),7000)*np.exp(-t/d)
def song(bpm,bars,fn):
    b=60/bpm;y=np.zeros((int(bars*4*b*SR),2));fn(y,b,bars);y=loopverb(y,1.1,.12,5000);y=np.tanh(y*1.1/np.percentile(np.abs(y),99.6)*.9);return y
def s_reggae(y,b,bars):
    pr=[(57,60,64),(62,65,69),(55,59,62),(60,64,67)];bas=[[45,45,52,45,48],[50,50,57,50,53],[43,43,50,43,47],[48,48,55,52,48]];r=np.random.default_rng(2);sc=[69,72,74,76,79,81]
    for q in range(bars):
        c=pr[q%4];sec=q//8
        for k in(1,3):
            for m in c:
                s=pluck(N(m+12),.13,.9);put(y,s,(q*4+k)*b,.35,.35);put(y,env(saw(N(m),.12),.004,.06),(q*4+k)*b,.05,-.4)
        for (t,m) in zip((0,.75,1.5,2.5,3.25),bas[q%4]):
            t0=T(.42*b/.65);put(y,(np.sin(2*np.pi*N(m)*t0)+.3*np.sin(4*np.pi*N(m)*t0))*np.clip(t0/.01,0,1)*np.exp(-t0/.35),(q*4+t)*b,.55)
        put(y,kick(),(q*4+2)*b,.7);put(y,snare(),(q*4+2)*b,.28)
        if sec:put(y,kick(),(q*4)*b,.4)
        for s in range(8):put(y,hat(.02),(q*4+s/2+(.04 if s%2 else 0))*b,.10,.2)
        if sec>=1:
            p=r.integers(0,6)
            for s in range(8):
                if r.random()<.55:p=int(np.clip(p+r.integers(-2,3),0,5));put(y,pluck(N(sc[p]),.7,.7),(q*4+s/2)*b,.42,-.25)
def s_trip(y,b,bars):
    ch=[(50,57,60,65),(46,53,58,62),(53,57,60,64),(48,55,58,64)];r=np.random.default_rng(5)
    for q in range(bars):
        c=ch[(q//2)%4]
        if q%2==0:
            for m in c:
                d=8*b;s=saw(N(m),d,.002,8)+saw(N(m),d,-.002,8);t=T(d);s=lp(s,700)*np.clip(t/.8,0,1)*np.clip((d-t)/.8,0,1);put(y,s,q*4*b,.09,-.3);put(y,saw(N(m+12),d,0,3)*np.clip(t/1.,0,1)*np.clip((d-t)/1.,0,1),q*4*b,.03,.4)
        for t,m in((0,0),(1.5,0),(2.75,7),(3.5,12)):
            t0=T(.5);put(y,np.sin(2*np.pi*N(c[0]-12+m*(q%2))*t0)*np.exp(-t0/.3)*np.clip(t0/.008,0,1),(q*4+t)*b,.6)
        if q>=4:
            for t in(0,.75,2.5):put(y,kick(),(q*4+t)*b,.75)
            for t in(1,3):put(y,snare(),(q*4+t)*b,.5)
            for s in range(8):put(y,hat(.018),(q*4+s/2+(.09 if s%2 else 0))*b,.12,.3)
        if q>=8 and q%4<3:
            for s in range(5):
                m=r.choice([62,65,67,69,72,74]);t0=T(1.6);put(y,(np.sin(2*np.pi*N(m+12)*t0+1.6*np.sin(2*np.pi*N(m+12)*2*t0)*np.exp(-t0/.15)))*np.exp(-t0/.5),(q*4+r.choice([0,.5,1,1.5,2,2.5,3,3.5]))*b,.10,r.uniform(-.6,.6))
def s_trance(y,b,bars):
    ch=[(57,60,64),(53,57,60),(48,52,55),(55,59,62)];ar=[0,1,2,1,0,2,1,2]
    for q in range(bars):
        c=ch[(q//2)%4];bld=min(1,(q%16)/12+.25);brk=(16<=q<20)
        for k in range(4):
            if not brk:put(y,kick(1),(q*4+k)*b,.8)
            if not brk and q>=2:put(y,hat(.035),(q*4+k+.5)*b,.22)
            if q>=4 and not brk:
                for s in(.25,.5,.75):put(y,env(lp(saw(N(c[0]-24),.12,0,20),400),.004,.09),(q*4+k+s)*b,.5)
        if q>=8 and not brk:
            for k in(1,3):put(y,snare(),(q*4+k)*b,.28)
        for s in range(16):
            m=c[ar[s%8]]+12+(12 if s%5==0 else 0);v=lp(saw(N(m),.22,.004)+saw(N(m),.22,-.004),500+5500*bld**2);put(y,env(v,.003,.10),(q*4+s/4)*b,.16,.5*np.sin(s));put(y,env(v,.003,.10),(q*4+s/4+.75)*b,.06,-.5*np.sin(s))
        if q%2==0:
            d=8*b;t=T(d)
            for m in c:put(y,lp(saw(N(m),d,.003,10)+saw(N(m),d,-.003,10),1400)*np.clip(t/.3,0,1)*np.clip((d-t)/.2,0,1),q*4*b,.05,.0)
def s_rock(y,b,bars):
    pr=[40,43,45,48,40,43,50,47];r=np.random.default_rng(8);sc=[64,67,69,71,74,76]
    for q in range(bars):
        m=pr[q%8];loud=(q//8)%2==1
        if not loud:
            for s in range(8):put(y,pluck(N(m+[12,19,24,19,28 if m not in(40,45,50) else 27,24,19,24][s]),1.2,.6),(q*4+s/2)*b,.5,-.35+.7*(s%2))
        else:
            for s,(t,d) in enumerate(((0,1.4),(1.5,.4),(2,.9),(3,.45),(3.5,.45))):
                for pn,dt in((-.7,.0),(.7,.004)):
                    x=sum(saw(N(m+i),d*b,dt,40) for i in(0,7,12));x=np.tanh(x*3.5);x=bp(x,90,4200);put(y,x*np.clip((d*b-np.arange(len(x))/SR)/.01,0,1),(q*4+t)*b,.20,pn)
            for s in range(8):put(y,hat(.06),(q*4+s/2)*b,.2,.3)
        for s in range(8):
            t0=T(.5*b);put(y,np.tanh(1.5*saw(N(m-12),.5*b,0,8))*np.exp(-t0/.3),(q*4+s/2)*b,.22)
        for t in((0,2,2.5) if loud else (0,2.5)):put(y,kick(),(q*4+t)*b,.8)
        for t in(1,3):put(y,snare(),(q*4+t)*b,.65 if loud else .4)
        if q>=8:
            p=0
            for s in range(4):
                if r.random()<.6:
                    x=np.tanh(3*pluck(N(sc[r.integers(0,6)]),.9,.9));put(y,bp(x,200,4000),(q*4+s)*b,.17,.15)
if __name__=='__main__':
    w=sys.argv[1]
    if w=='a':
        l,f=circle();p=max(np.abs(l+f).max(),1);save('drums_low',l,.85);save('drums_full',l*.8+f,.9);oneshots()
    if w=='b':ambience();organ()
    if w=='c':save('track1',song(82,24,s_reggae),.8);save('track2',song(84,24,s_trip),.8)
    if w=='d':save('track3',song(138,40,s_trance),.8);save('track4',song(112,32,s_rock),.8)

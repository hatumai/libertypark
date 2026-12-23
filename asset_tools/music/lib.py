"""Tiny band-in-a-script: write notes in beats, render each instrument with a free (MIT) SoundFont, mix with effects."""
import numpy as np,mido,subprocess,os,re
from concurrent.futures import ThreadPoolExecutor
from scipy.signal import butter,sosfilt,fftconvolve
SR=44100;W=os.path.expanduser('~/disc/w/')
MS='/usr/share/sounds/sf3/MuseScore_General_Full.sf3';FL='/usr/share/sounds/sf2/FluidR3_GM.sf2'
def flt(x,f,t,o=2):return sosfilt(butter(o,f,t,fs=SR,output='sos'),x,axis=0)
lp=lambda x,f,o=2:flt(x,f,'low',o);hp=lambda x,f,o=2:flt(x,f,'high',o);bp=lambda x,a,b,o=2:flt(x,[a,b],'band',o)
PC=dict(c=0,d=2,e=4,f=5,g=7,a=9,b=11)
def P(s):
    m=re.match(r'([a-g])([#b]?)(\d)',s);return PC[m[1]]+{'#':1,'b':-1,'':0}[m[2]]+12*(int(m[3])+1)
Q={'':(0,4,7),'m':(0,3,7),'7':(0,4,7,10),'m7':(0,3,7,10),'M7':(0,4,7,11),'m9':(0,3,7,10,14),'M9':(0,4,7,11,14),'9':(0,4,7,10,14),'6':(0,4,7,9),'7#9':(0,4,10,15),'sus':(0,5,7),'5':(0,7)}
def C(s):
    m=re.match(r'([A-G])([#b]?)(.*)',s);r=(PC[m[1].lower()]+{'#':1,'b':-1,'':0}[m[2]])%12;return r,Q[m[3]]
def V(s,lo,rootless=False):
    "voice chord s inside the octave above lo"
    r,q=C(s);q=q[1:] if rootless and len(q)>3 else q;return sorted({lo+((r+i-lo)%12) for i in q})
def R(s,lo):r,_=C(s);return lo+((r-lo)%12)
class Song:
    def __init__(s,bpm,beats,seed=1,swing=0.):s.bpm=bpm;s.n=beats;s.tr={};s.rng=np.random.default_rng(seed);s.sw=swing
    def inst(s,name,prog,font=MS,drum=False,hum=.008,push=0.):s.tr[name]=dict(p=prog,f=font,d=drum,h=hum,push=push,ev=[],pb=[]);return name
    def T(s,b):  # swing the sixteenths (or eighths if sw8)
        g=getattr(s,'grid',.25);k=np.floor(b/g+1e-6);fr=b-k*g
        return b+(s.sw*g if int(k)%2 else 0)
    def n_(s,t,b,d,p,v=90):
        if b>=s.n-1e-6:return
        r=s.rng;tk=s.tr[t];sec=s.T(b)*60/s.bpm+tk['push']+r.normal(0,tk['h']*.6)
        s.tr[t]['ev'].append((max(0,sec),max(.03,d*60/s.bpm),int(p),int(np.clip(v+r.normal(0,5),12,127))))
    def ch(s,t,b,d,ps,v=80,strum=0.):
        for i,p in enumerate(ps):s.n_(t,b+i*strum,d,p,v)
    def mel(s,t,b,txt,v=95,tr=0,leg=.92):
        "'g4:1 r:.5 b4:.5' ; '!' accent, '~' scoop up into the note"
        for w in txt.replace('|',' ').split():
            a,d=w.split(':');d=float(d)
            if a!='r':
                ac=a.count('!')*14;sc='~' in a;a=a.strip('!~')
                s.n_(t,b,d*leg,P(a)+tr,v+ac)
                if sc:s.tr[t]['pb'].append((s.T(b)*60/s.bpm,.09))
            b+=d
        return b
    def grid16(s,t,b,pat,note,v=100,ghost=45):
        for i,c in enumerate(pat.replace(' ','')):
            if c in'xXo':s.n_(t,b+i*.25,.2,note,{'x':v,'X':min(127,v+18),'o':ghost}[c])
    def solo(s,t,b,chords,scale,lo,hi,v=90,dens=(.5,.9),bpb=4):
        "motif-based improvising: state a figure, answer it moved, vary it, then land and breathe"
        r=s.rng;ns=[p for p in range(lo,hi+1) if p%12 in scale];cells=[[1,.5,.5],[.5,.5,1],[.5,.5,.5,.5],[1.5,.5],[.75,.25,.5,.5],[.5,1,.5],[.25,.25,.5,1],[.25,.25,.25,.25,1]]
        pos=len(ns)//3;bars=len(chords);mot=None
        for q in range(bars):
            cr,cq=C(chords[q]);ct={(cr+i)%12 for i in cq};ph=q%4;D=dens[0]+(dens[1]-dens[0])*q/max(1,bars-1)
            if ph==0 or mot is None:
                k=lambda:cells[r.choice(len(cells),p=np.array([1,1,1+D,1,1,1,2*D,2*D])/(6+5*D))]
                rh=k()+k();st=[int(x) for x in r.choice([-2,-1,-1,1,1,2,0],len(rh))];rs=[r.random()<.18*(1.4-D) for _ in rh];mot=(rh,st,rs)
            rh,st,rs=mot
            if ph==2:st=[-x if i%3==2 else x for i,x in enumerate(st)]
            if ph==3:rh=[.5,.5,2.0,1.];st=[1,-1,-1,0];rs=[0,0,0,1]
            tgt=len(ns)*(.3+.45*q/bars);pos=int(np.clip(pos+np.sign(tgt-pos)*r.integers(0,2),0,len(ns)-1));at=0.
            for i,(d,m,z) in enumerate(zip(rh,st,rs)):
                pos=int(np.clip(pos+m,0,len(ns)-1))
                if pos in(0,len(ns)-1):pos+=2 if pos==0 else -2
                if at%2==0 or d>=1.5:
                    pos=min(range(len(ns)),key=lambda j:(abs(j-pos)+(0 if ns[j]%12 in ct else 50)))
                if not z:
                    s.n_(t,b+q*bpb+at,d*.9,ns[pos],v+(8 if at%1==0 else 0)+8*D)
                    if d>=1 and r.random()<.4:s.tr[t]['pb'].append((s.T(b+q*bpb+at)*60/s.bpm,.1))
                at+=d
    def render(s,name,tail=4.):
        N=int((s.n*60/s.bpm+tail)*SR)
        def one(k):
            t=s.tr[k];m=mido.MidiFile(ticks_per_beat=960);tk=mido.MidiTrack();m.tracks.append(tk);ch=9 if t['d'] else 0
            tk.append(mido.MetaMessage('set_tempo',tempo=500000));tk.append(mido.Message('program_change',channel=ch,program=t['p']))
            ev=[]
            for a,d,p,v in t['ev']:ev+=[(a,1,mido.Message('note_on',channel=ch,note=p,velocity=v)),(a+d,0,mido.Message('note_off',channel=ch,note=p))]
            for a,l in t['pb']:
                for i in range(9):ev.append((max(0,a-.012+l*i/8),2 if i else 0.5,mido.Message('pitchwheel',channel=ch,pitch=int(-4096*(1-i/8)))))
            last=0
            for a,_,msg in sorted(ev,key=lambda e:(e[0],e[1])):
                x=int(a*1920);tk.append(msg.copy(time=x-last));last=x
            f=W+name+'_'+k;m.save(f+'.mid');subprocess.run(['fluidsynth','-ni','-q','-R','0','-C','0','-g','.5','-r',str(SR),'-T','raw','-O','float','-F',f+'.raw',t['f'],f+'.mid'],check=True,capture_output=True)
            x=np.fromfile(f+'.raw','<f4').reshape(-1,2).astype(np.float64);os.remove(f+'.raw');y=np.zeros((N,2));n=min(N,len(x));y[:n]=x[:n];return k,y
        with ThreadPoolExecutor(3) as e:return dict(e.map(one,s.tr))
rg=np.random.default_rng(5)
def verb(x,d=1.2,b=5000,pre=.012):
    n=int(d*SR);ir=lp(rg.normal(size=(n,2)),b)*np.exp(-np.arange(n)/SR/(d/5.5))[:,None];ir/=np.sqrt((ir**2).sum(0));p=int(pre*SR)
    y=np.stack([fftconvolve(x[:,c],ir[:,c])[:len(x)] for c in(0,1)],1);return np.r_[np.zeros((p,2)),y[:-p]]
def echo(x,sec,fb=.45,n=6,f=2500):
    y=np.zeros_like(x);e=x
    for i in range(n):
        k=int(sec*SR);e=np.r_[np.zeros((k,2)),e[:-k]]*fb;e=hp(lp(e,f,1),180,1);y+=e[:,::-1] if i%2 else e
    return y
def rms(x):
    m=np.abs(x).max(1);m=m[m>1e-4];return np.sqrt((m**2).mean()) if len(m) else 1
def lvl(x,g):return x*g*.1/rms(x)          # g = loudness relative to the other stems
def pan(x,p):m=x.mean(1);return np.stack([m*np.sqrt((1-p)/2),m*np.sqrt((1+p)/2)],1)*1.414
def drive(x,g):return np.tanh(x*g/max(1e-9,np.abs(x).max())*3)/3*np.abs(x).max()/g*1.6
def wah(x,cut,q=.5):
    "time-varying band-pass from a small filter bank; cut = 0..1 per sample"
    fs=np.geomspace(350,2600,9);bank=[bp(x,f*(1-q*.5),f*(1+q*.6)) for f in fs];y=x*.25;c=np.clip(cut,0,1)*8
    for i,b in enumerate(bank):y=y+b*np.clip(1-np.abs(c-i),0,1)[:,None]*1.6
    return y
def comp(x,th=.25,r=3.,rel=.18):
    h=int(.005*SR);e=np.abs(x).max(1);k=len(e)//h;b=e[:k*h].reshape(k,h).max(1);a=np.exp(-.005/rel);g=np.empty(k);c=0
    for i,v in enumerate(b):c=v if v>c else a*c+(1-a)*v;g[i]=min(1,(c/th)**(1/r-1)) if c>th else 1
    return x*np.interp(np.arange(len(x)),np.arange(k)*h+h//2,g)[:,None]
def master(x,name,end,fade=2.5,lufs=-13.5,title='',warm=11000):
    x=hp(x,32);x=lp(x,warm,1)*.7+x*.3;x=x/np.percentile(np.abs(x).max(1),99.7);x=comp(x,.4,2.2);n=int(end*SR);x=x[:n];f=int(fade*SR);x[-f:]*=np.cos(np.linspace(0,np.pi/2,f))[:,None]
    x=np.tanh(x*.95)/np.tanh(.95);t=W+name+'.f32';x.astype('<f4').tofile(t);src=['-f','f32le','-ar','44100','-ac','2','-i',t]
    r=subprocess.run(['ffmpeg','-hide_banner',*src,'-af','ebur128','-f','null','-'],capture_output=True,text=True).stderr;I=float(re.findall(r'I:\s+(-?[\d.]+) LUFS',r)[-1])
    os.makedirs('out',exist_ok=True);subprocess.run(['ffmpeg','-y','-loglevel','error',*src,'-af',f'volume={lufs-I}dB,alimiter=limit=0.84:level=0','-ar','44100','-c:a','libvorbis','-q:a','5.5','-metadata','title='+title,f'out/{name}.ogg'],check=True);print(name,'%.0fs'%(n/SR),'in %.1f LUFS'%I,flush=True)

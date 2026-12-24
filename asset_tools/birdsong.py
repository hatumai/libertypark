"""Four bird voices, made from nothing: a laughing kookaburra, a parrot, a hornbill's boom and a crane."""
import sys;sys.path.insert(0,'/home/user/tools')
from audio import *
r=np.random.default_rng(5)
def voice(f,d,rough,form,seed=0):
    t=T(d);k=np.interp(t,np.linspace(0,d,len(f)),f);n=np.random.default_rng(seed).normal(size=len(t));k=k*(1+rough*lp(n,60)*3)
    ph=2*np.pi*np.cumsum(k)/SR;x=sum(np.sin(ph*i)/i**.8 for i in range(1,14));return bp(x,*form)*np.clip(t/.012,0,1)*np.clip((d-t)/.03,0,1)
y=np.zeros(int(SR*3.4))
def add(x,at,g):i=int(at*SR);e=min(len(y),i+len(x));y[i:e]+=x[:e-i]*g
for i in range(15):
    p=.08+i*.19;u=np.sin(np.pi*min(i/9,1.6)/1.6);add(voice([380+260*u,640+420*u,430+200*u],.15,.25,(500,2600),i),p,.35+.65*u);add(voice([520+300*u,420+200*u],.06,.35,(600,3000),i+40),p+.14,.3+.3*u)
save('kookaburra',np.stack([y,y],1) if False else y)
save('squawk',np.concatenate([voice([900,1500,1250,800],.32,.55,(900,4500),3),np.zeros(int(.09*SR)),voice([1000,1650,900],.24,.6,(900,4800),4)]))
b=[voice([88,96,90],.30,.03,(60,420),1),np.zeros(int(.22*SR)),voice([88,97,90],.26,.03,(60,420),2),np.zeros(int(.12*SR)),voice([112,120,96,84],.75,.03,(60,460),3)]
save('boom',np.concatenate(b))
c=[]
for i in range(3):
    x=voice([520,760,820,700],.42,.10,(400,3200),i+9);t=np.arange(len(x))/SR;c+=[x*(.55+.45*np.sign(np.sin(2*np.pi*27*t))*.8),np.zeros(int(.12*SR))]
save('crane',np.concatenate(c))

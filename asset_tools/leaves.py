"""Draws the four leaf sprays the trees use. Everything here is drawn by this script: no photographs.
python3 leaves.py <folder to write leaf_*.png into>"""
import sys,math,numpy as np
from PIL import Image,ImageDraw,ImageFilter
OUT=sys.argv[1];N=2048;S=512

def rot(p,a,o,s=1.0):
    c,n=math.cos(a),math.sin(a);p=np.asarray(p,float)*s
    return np.stack([o[0]+p[:,0]*n+p[:,1]*c,o[1]-p[:,0]*c+p[:,1]*n],1)   # x along the leaf, a measured up from east = 0

def shade(c,k):return tuple(int(min(255,max(0,v*k))) for v in c)+(255,)

def outline(kind):
    """Half widths along a leaf of length 1."""
    t=np.linspace(0,1,61)
    if kind=='cottonwood':w=.56*np.sin(np.pi*t**.52)**.85*(1-t)**.22*(1+.035*np.sin(t*70))
    elif kind=='ash':w=.235*np.sin(np.pi*t**.82)**.85
    elif kind=='oak':w=(.10+.30*t**.8)*np.sqrt(np.clip(1-((t-.55)/.46)**6,0,1))*(.78+.24*np.cos(t*2*np.pi*3.2+2.9))*np.clip(t*7,0,1)
    w[0]=w[-1]=0
    return t,w

class Spray:
    def __init__(s,seed):s.im=Image.new('RGBA',(N,N));s.d=ImageDraw.Draw(s.im);s.r=np.random.default_rng(seed)
    def twig(s,pts,w0,w1,col):
        n=len(pts)
        for i in range(n-1):
            w=w0+(w1-w0)*i/n;s.d.line([tuple(pts[i]),tuple(pts[i+1])],fill=shade(col,1),width=max(2,int(w)))
            s.d.ellipse([pts[i][0]-w/2,pts[i][1]-w/2,pts[i][0]+w/2,pts[i][1]+w/2],fill=shade(col,1))
    def leaf(s,kind,o,a,L,col):
        r=s.r;t,w=outline(kind);sq=r.uniform(.55,1.0);bend=r.uniform(-.10,.10);k=r.uniform(.72,1.22);side=r.choice([-1,1])
        mid=bend*np.sin(np.pi*t);up=np.stack([t,mid+w*sq],1);dn=np.stack([t,mid-w*r.uniform(.8,1.0)],1);m=np.stack([t,mid],1)
        for h,kk in((up,1+.13*side),(dn,1-.13*side)):
            s.d.polygon([tuple(q) for q in rot(np.r_[h,m[::-1]],a,o,L)],fill=shade(col,k*kk))
            # a paler patch inside each half, where it curves up to the light
            g=m+(h-m)*.62;g2=m+(h-m)*.18
            s.d.polygon([tuple(q) for q in rot(np.r_[g[8:50],g2[8:50][::-1]],a,o,L)],fill=shade(col,k*kk*1.09))
            for i in range(7,52,7 if kind!='ash' else 6):
                j=min(60,i+8);s.d.line([tuple(q) for q in rot([m[i],m[j]+(h[j]-m[j])*.86],a,o,L)],fill=shade(col,k*kk*1.25),width=3)
        s.d.line([tuple(q) for q in rot(m[:58],a,o,L)],fill=shade(col,k*1.45),width=max(4,int(L*.022)))
    def save(s,name,want):
        im=s.im.resize((S,S),Image.LANCZOS);a=np.asarray(im).astype('f4');al=a[...,3];rgb=a[...,:3]
        hard=al>150;rgb=rgb*(np.array(want)/rgb[hard].mean(0))
        # spread leaf color past the edges so far-off trees get no dark outline
        bl=lambda x:np.asarray(Image.fromarray(np.clip(x,0,255).astype('u1')).filter(ImageFilter.GaussianBlur(10))).astype('f4')
        w=bl(hard*255.)[...,None]/255;f=bl(rgb*hard[...,None])/np.maximum(w,.02);rgb=np.where(hard[...,None],rgb,np.where(w>.03,f,np.array(want)))
        Image.fromarray(np.dstack([np.clip(rgb,0,255),al]).astype('u1')).save(f'{OUT}/leaf_{name}.png')
        print(name,'covers %.3f'%hard.mean(),'mean',rgb[hard].mean(0).round())

def curve(o,a,L,bend,n=24):
    p=[np.array(o,float)]
    for i in range(n):a+=bend/n;p.append(p[-1]+L/n*np.array([math.cos(a),-math.sin(a)]))
    return np.array(p),a

def cottonwood():
    s=Spray(11);g=(92,132,48);b=(98,84,58);stem,_=curve((1010,2047),math.pi/2+.05,1780,-.12);twigs=[(stem,13,5)]
    for i,(at,sd) in enumerate([(5,1),(8,-1),(11,1),(14,-1),(17,1)]):
        tw,_=curve(stem[at],math.pi/2-sd*(.85-.03*i),620-55*i,sd*.35);twigs.append((tw,8,4))
    for t in twigs:s.twig(*t,b)
    items=[]
    for n,(p,_,_) in enumerate(twigs):
        for i in range(6 if n==0 else 7,len(p),2 if n else 2):
            d=p[min(i+1,len(p)-1)]-p[i-1];a=math.atan2(-d[1],d[0]);sd=1 if (i//2)%2 else -1
            items.append((p[i],a+sd*s.r.uniform(.55,1.35),s.r.uniform(170,250)*(1-.25*i/len(p))))
        items.append((p[-1],a+s.r.uniform(-.2,.2),190))
    s.r.shuffle(items)
    for o,a,L in items:
        q,e=curve(o,a,s.r.uniform(50,95),s.r.uniform(-.5,.5),6);s.twig(q,5,4,(128,140,70));s.leaf('cottonwood',q[-1],e+s.r.uniform(-.5,.5),L,g)
    s.save('cottonwood',(69,99,34))

def ash():
    s=Spray(23);g=(84,122,52);b=(88,76,60);stem,_=curve((1024,2047),math.pi/2-.06,1330,.16);s.twig(stem,15,8,b);fronds=[]
    for i,(at,sd) in enumerate([(7,1),(8,-1),(12,1),(13,-1),(17,1),(18,-1),(22,1),(23,-1)]):fronds.append((stem[at],math.pi/2-sd*(1.12-.075*i),700-18*i,sd*.42))
    fronds.append((stem[-1],math.pi/2+.08,600,-.1))
    for o,a,L,bd in fronds:
        q,e=curve(o,a,L,bd,30);s.twig(q,7,4,(112,122,70))
        for k in range(5):
            i=8+k*5;d=q[min(i+1,30)]-q[i-1];aa=math.atan2(-d[1],d[0])
            for sd in(1,-1):s.leaf('ash',q[i],aa+sd*s.r.uniform(.72,1.0),s.r.uniform(150,205)*(1-.05*abs(k-2)),g)
        s.leaf('ash',q[-1],e+s.r.uniform(-.15,.15),200,g)
    s.save('ash',ASH)

def oak():
    s=Spray(37);g=(96,130,62);b=(92,78,62);stem,_=curve((940,2047),math.pi/2-.10,1500,.22);tw=[(stem,17,6)]
    for i,(at,sd) in enumerate([(6,1),(9,-1),(13,1),(16,-1),(19,1)]):
        q,_=curve(stem[at],math.pi/2-sd*(.95-.05*i),640-50*i,sd*.4);tw.append((q,9,5))
    for t in tw:s.twig(*t,b)
    items=[]
    for n,(p,_,_) in enumerate(tw):
        for i in range(9 if n==0 else 8,len(p),4):
            d=p[min(i+1,len(p)-1)]-p[i-1];a=math.atan2(-d[1],d[0]);sd=1 if (i//4)%2 else -1;items.append((p[i],a+sd*s.r.uniform(.6,1.2),s.r.uniform(300,380)))
        for da in(-.75,0,.7):items.append((p[-1],a+da+s.r.uniform(-.1,.1),s.r.uniform(300,370)))
    s.r.shuffle(items)
    for o,a,L in items:s.leaf('oak',o,a,L,g)
    s.save('oak',OAK)

def pine():
    s=Spray(41);b=(104,82,58);stem,_=curve((1000,2047),math.pi/2,1560,.10);tw=[(stem,30,10,1.0)]
    for i,(at,sd) in enumerate([(4,1),(5,-1),(9,1),(10,-1),(14,1),(15,-1),(18,1)]):
        q,_=curve(stem[at],math.pi/2-sd*(.92-.05*i),900-85*i,-sd*.35);tw.append((q,15,6,.92))
    for p,w0,w1,_ in tw:s.twig(p,w0,w1,b)
    for layer in range(3):
        for p,_,_,sc in tw:
            for i in range(1,len(p)):
                d=p[i]-p[i-1];a=math.atan2(-d[1],d[0])
                for k in range(10):
                    o=p[i-1]+d*s.r.random();sd=s.r.choice([-1,1]);e=a+sd*s.r.uniform(.12,.95);L=s.r.uniform(105,175)*sc
                    c=shade((86,118,58),s.r.uniform(.45,.75)+.27*layer);q,_=curve(o,e,L,-sd*.25,4)
                    s.d.line([tuple(x) for x in q],fill=c,width=6)
        for p,_,_,_ in tw:
            a=math.atan2(-(p[-1]-p[-2])[1],(p[-1]-p[-2])[0])
            for k in range(12):q,_=curve(p[-1],a+s.r.uniform(-.6,.6),s.r.uniform(100,165),0,3);s.d.line([tuple(x) for x in q],fill=shade((92,126,60),s.r.uniform(.7,1.3)),width=6)
    s.save('pine',PINE)

# average leaf colors, set by eye against the summer light in the game
ASH=(80,114,44);OAK=(80,110,43);PINE=(70,98,35)
if __name__=='__main__':cottonwood();ash();oak();pine()

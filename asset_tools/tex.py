import numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy import ndimage as ndi
O='/home/user/park/assets/tex/';S=1024;r=np.random.default_rng(1)
def fbm(o=6,b=4,p=.5):
    y=np.zeros((S,S));a=1
    for i in range(o):
        n=b*2**i
        if n>S:break
        g=r.normal(size=(n,n));k=S//n;z=ndi.zoom(np.pad(g,2,mode='wrap'),k,order=3 if k<=128 else 1,mode='grid-wrap')[2*k:2*k+S,2*k:2*k+S];y+=a*z;a*=p
    return (y-y.mean())/y.std()
def nrm(h,k,n):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*k;dy=(np.roll(h,-1,0)-np.roll(h,1,0))*k;v=np.dstack([-dx,dy,np.ones_like(h)]);v/=np.linalg.norm(v,axis=2,keepdims=True);Image.fromarray((v*127+128).astype('u1')).save(O+n+'_n.jpg',quality=88)
def sv(c,n):Image.fromarray(np.clip(c,0,255).astype('u1')).save(O+n+'.jpg',quality=88)
# grass seen from above: thousands of overlapping blades
im=Image.new('RGB',(S,S),(52,66,26));hm=Image.new('L',(S,S),20);d=ImageDraw.Draw(im);dh=ImageDraw.Draw(hm)
N=46000
for i in range(N):
    x,y=r.random(2)*S;a=r.random()*6.283;l=r.uniform(8,26);f=i/N;g=r.random();c=(int((62+60*g)*(.55+.55*f)),int((88+58*g)*(.55+.55*f)),int((30+20*g)*(.55+.55*f)))
    if r.random()<.05:c=(int(165*(.6+.4*f)),int(150*(.6+.4*f)),int(88*(.6+.4*f)))
    x2,y2=x+l*np.cos(a),y+l*np.sin(a);w=2 if g<.7 else 3
    for ox in(-S,0,S):
        for oy in(-S,0,S):
            if -30<x+ox<S+30 and -30<y+oy<S+30:d.line([x+ox,y+oy,x2+ox,y2+oy],fill=c,width=w);dh.line([x+ox,y+oy,x2+ox,y2+oy],fill=int(40+200*f),width=w)
g=np.asarray(im).astype(float);sv(g,'grass');nrm(ndi.gaussian_filter(np.asarray(hm)/255.,1,mode='wrap'),5,'grass')
def speck(n,lo,hi):
    y=np.zeros((S,S));Y,X=np.mgrid[0:S,0:S]
    im=Image.new('L',(S,S));d=ImageDraw.Draw(im)
    for _ in range(n):
        x,y_=r.random(2)*S;q=r.uniform(lo,hi);v=int(r.uniform(60,255))
        pts=[(x+q*r.uniform(.7,1.2)*np.cos(t),y_+q*r.uniform(.7,1.2)*np.sin(t)) for t in np.arange(0,6.28,1.05)];
        for ox in(-S,0,S):
            for oy in(-S,0,S):
                if -20<x+ox<S+20 and -20<y_+oy<S+20:d.polygon([(a+ox,b+oy) for a,b in pts],fill=v)
    return np.asarray(im)/255.
sp=speck(26000,2,5);b=fbm(6,4);h=sp*.7+b*.04;sv((np.array([98,97,95.])*(.72+.42*sp[...,None])+b[...,None]*7),'asphalt');nrm(h,2.2,'asphalt')
b=fbm(7,4,.55);f=fbm(3,256,.7);sv(np.array([182,176,164.])+b[...,None]*7+f[...,None]*6-(fbm(5,8)>1.6)[...,None]*14,'concrete');nrm(b*.05+f*.10,1.2,'concrete')
b=fbm(7,4,.6);sp=speck(3500,1.5,6);sv(np.array([146,118,86.])+b[...,None]*13+(sp>0)[...,None]*sp[...,None]*34-8+fbm(3,256)[...,None]*6,'dirt');nrm(b*.18+sp*.6,1.8,'dirt')
# grass blade tuft card
im=Image.new('RGBA',(512,512),(70,100,34,0));d=ImageDraw.Draw(im)
for i in range(64):
    x=r.uniform(30,482);h=r.uniform(170,480);b=r.uniform(-90,90);w=r.uniform(5,10);g=r.random();pL=[];pR=[]
    for t in np.linspace(0,1,9):cx=x+b*t*t;y=511-h*t;q=w*(1-t)**.7;pL.append((cx-q,y));pR.append((cx+q,y))
    d.polygon(pL+pR[::-1],fill=(int(70+60*g),int(104+52*g),int(32+24*g),255))
im.save(O+'blades.png')
n=fbm(6,4,.55);Image.fromarray(np.clip(n*42+128,0,255).astype('u1')).save(O+'noise.png')

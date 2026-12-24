# Roughness, ambient occlusion and detail maps, all worked out from our own textures and noise.
# *_m.png: R = ambient occlusion, G = roughness, B = height.   d_*.png: R,G = normal x,y  B = roughness  A = ambient occlusion
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
T='/home/user/park/assets/tex/';B='/home/user/park/assets/trees/'
def height(nf):
    # put the height back together from the normal map (tiles, so a Fourier solve is exact)
    n=np.asarray(Image.open(nf).convert('RGB')).astype(float)/127.5-1;gx=-n[...,0]/np.maximum(n[...,2],.2);gy=n[...,1]/np.maximum(n[...,2],.2)
    h,w=gx.shape;fx=np.fft.fftfreq(w)[None]*2j*np.pi;fy=np.fft.fftfreq(h)[:,None]*2j*np.pi;d=np.abs(fx)**2+np.abs(fy)**2;d[0,0]=1
    H=np.fft.ifft2((np.conj(fx)*np.fft.fft2(gx)+np.conj(fy)*np.fft.fft2(gy))/d).real
    H-=ndi.gaussian_filter(H,min(w,h)/10,mode='wrap');lo,hi=np.percentile(H,[1,99]);return np.clip((H-lo)/(hi-lo),0,1)
def occl(H,k):
    o=0
    for s in(2,5,12):o=o+np.clip(ndi.gaussian_filter(H,s,mode='wrap')-H,0,1)
    return np.clip(1-o*k,0,1)
def save(p,*c):Image.fromarray(np.dstack([np.clip(x*255,0,255) for x in c]).astype('u1')).save(p)
def lum(f):return np.asarray(Image.open(f).convert('L')).astype(float)/255
def z(x):return (x-x.mean())/(x.std()+1e-6)
# base roughness, how much hollows add, how much dark (oily or damp) spots take away
for n,base,cav,dark,ao in[('grass',.80,.16,.05,.9),('asphalt',.74,.20,.05,.8),('concrete',.70,.14,.06,.8),('dirt',.86,.12,.04,.8)]:
    H=height(T+n+'_n.jpg');L=lum(T+n+'.jpg');save(T+n+'_m.png',occl(H,ao),base+cav*(1-H)+dark*np.clip(z(ndi.gaussian_filter(L,2,mode='wrap')),-2,2),H)
for n in('oak','pine','willow'):
    H=height(B+f'bark_{n}_normal.jpg');save(B+f'bark_{n}_m.png',occl(H,1.0),.74+.24*(1-H),H)
# small tiling detail for everything built from code
S=512;r=np.random.default_rng(5)
def spec(p,ax=1,ay=1,lo=0):
    f=np.hypot(np.fft.fftfreq(S)[None]*S*ax,np.fft.fftfreq(S)[:,None]*S*ay);a=np.where(f>lo,1/np.maximum(f,1)**p,0);return z(np.fft.ifft2(np.fft.fft2(r.normal(size=(S,S)))*a).real)
def detail(n,H,k,rough,ao):
    dx=(np.roll(H,-1,1)-np.roll(H,1,1))*k;dy=(np.roll(H,-1,0)-np.roll(H,1,0))*k;l=np.sqrt(dx*dx+dy*dy+1);h=(H-H.min())/(H.max()-H.min())
    save(T+'d_'+n+'.png',-dx/l*.5+.5,-dy/l*.5+.5,np.clip(rough,0,1),occl(h,ao));print(n,'normal spread %.2f rough %.2f..%.2f'%((dx/l).std(),rough.min(),rough.max()))
Y,X=np.mgrid[0:S,0:S]/S
g=spec(1.1,.06,1.0,2);warp=spec(2,1,1)*.012;rings=np.sin(2*np.pi*(9*(Y+warp*1.5)));H=g*.5+np.clip(rings,-.2,1)*.5;detail('wood',H,1.1,.5+.10*z(-H),.9)
c=spec(1.0,1,1,3);pit=np.clip(spec(.7,1,1,14)-1.5,0,2);H=c*.5-pit*1.1;detail('stone',H,.8,.5-.09*z(H),1.0)
u=np.sin(2*np.pi*64*X);v=np.sin(2*np.pi*64*Y);H=np.where((np.floor(X*64)+np.floor(Y*64))%2>0,np.abs(u),np.abs(v))+.15*spec(1);detail('cloth',H,1.0,.5+.06*z(-H),.5)
o=spec(1.5,1,1,6)*.5+spec(.8,1,1,40)*.12;s=spec(.6,.03,1,8);H=o+np.clip(s-2.2,0,1)*-.8;detail('paint',H,.45,.5+.10*z(spec(1.6)),.4)

import sys;sys.path.insert(0,'/home/user/tools')
import birds,numpy as np
from PIL import Image,ImageDraw
from multiprocessing import Pool
def tile(n):
    V,N,F,C,i=birds.build(n,birds.K[n]);a=np.radians(62);R=np.array([[np.cos(a),0,-np.sin(a)],[0,1,0],[np.sin(a),0,np.cos(a)]]);v=V@R.T;nn=N@R.T
    lo,hi=v[:,:2].min(0),v[:,:2].max(0);s=205/max(hi-lo);p=(v[:,:2]-(lo+hi)/2)*s;p[:,1]*=-1;p=p*2+220
    L=np.clip(nn@np.array([-.45,.7,.55]),0,1)*.75+.38;im=Image.new('RGB',(440,440),(150,165,150));d=ImageDraw.Draw(im)
    fc=(np.clip(C[F].mean(1)*L[F].mean(1)[:,None],0,1)*255).astype(int);z=v[F,2].mean(1);q=p[F]
    for k in np.argsort(z):d.polygon([tuple(x) for x in q[k]],fill=tuple(fc[k]))
    im=im.resize((220,220),1);ImageDraw.Draw(im).text((4,2),n,fill=(0,0,0));return im
if __name__=='__main__':
    ns=sys.argv[1:] or list(birds.K)
    with Pool(4) as p:T=p.map(tile,ns)
    c=9 if len(ns)>12 else 4;o=Image.new('RGB',(220*c,220*((len(T)+c-1)//c)))
    for i,t in enumerate(T):o.paste(t,(i%c*220,i//c*220))
    o.save('/tmp/b.png')

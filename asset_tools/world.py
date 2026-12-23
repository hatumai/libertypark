import json,numpy as np,math
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
R='/mnt/project-files/research/';O='/home/user/park/assets/data/'
d=json.load(open(R+'layout.json'));F=d['features']
H0=np.asarray(Image.open(R+'terrain_mm.png')).astype(float)/1000
WL=3.48;PIT=(83,112)
X0,Z0,W,D=-260,-490,500,940;S=4
def ras(items,w=None):
    im=Image.new('L',(W*S,D*S));dr=ImageDraw.Draw(im);T=lambda p:[((x-X0)*S,(z-Z0)*S) for x,z in p]
    for it in items:
        if it['type']=='polygon':
            dr.polygon(T(it['xz']),fill=255)
            for h in it.get('holes') or []:dr.polygon(T(h),fill=0)
        elif it['type']=='line':
            k=it.get('w',w)*S;p=T(it['xz']);dr.line(p,fill=255,width=int(round(k)),joint='curve')
            for x,y in p:dr.ellipse([x-k/2,y-k/2,x+k/2,y+k/2],fill=255)
        elif it['type']=='disc':
            x,z,r=it['xz'];dr.ellipse([(x-r-X0)*S,(z-r-Z0)*S,(x+r-X0)*S,(z+r-Z0)*S],fill=255)
    return np.asarray(im)>127
def sdf(m,rng=2.0):
    q=ndi.gaussian_filter(ndi.distance_transform_edt(m)-ndi.distance_transform_edt(~m),1.6);return np.clip(q/S/rng*127+128,0,255).astype('u1')
def sel(f):return [q for q in F if f(q) and q['in_2000'] not in('absent','probably_absent')]
seg=[q for q in F if q['layer']=='segment']
asph=[];conc=[];dirt=[]
for q in seg:
    k=q['kind'];p=np.array(q['xz'])
    if k in('unclassified',):asph.append(dict(q,w=8.5))
    elif k=='service':asph.append(dict(q,w=5.5))
    elif k in('primary',):asph.append(dict(q,w=16))
    elif k in('tertiary','secondary','residential'):asph.append(dict(q,w=13))
    elif k=='footway':
        c=p.mean(0)
        if q['in_2000']!='present' and np.hypot(*(c-[125,225]))<35:continue # 2010 island bridge and gazebo walk
        L=np.abs(p[:,0]).max()<16 and np.ptp(p[:,1])>40
        conc.append(dict(q,w=3.6 if L else 2.6))
    elif k=='path':dirt.append(dict(q,w=2.2))
conc+=sel(lambda q:q['kind'] in('pedestrian','artwork') and q['type']=='polygon')+sel(lambda q:q['kind']=='swimming_pool' and False)
pool=[q for q in F if q['kind']=='swimming_pool'];
asph+=sel(lambda q:q['kind']=='parking')
sand=sel(lambda q:q['kind']=='playground')+[q for q in F if q['kind']=='pitch' and q['xz'][0][0]>90 and q['xz'][0][1]<-320]
dirt+=[dict(type='disc',xz=(*PIT,7.2)),dict(type='disc',xz=(PIT[0]-5,PIT[1]-3,4.5)),dict(type='disc',xz=(PIT[0]+5,PIT[1]+4,4.2))]+sand
rng=np.random.default_rng(11)
court=[q for q in F if q['kind']=='pitch' and q['xz'][0][0]<0 or (q['kind']=='pitch' and q['xz'][0][1]>-250)]
garden=[q for q in F if q['kind']=='garden']
lake=[q for q in F if q['kind']=='lake'][0];ponds=[q for q in F if q['layer']=='water' and q['kind'] in('pond','water','pond')]
blds=[q for q in F if q['layer']=='building' and q['in_2000']!='probably_absent']
M=dict(a=ras(asph),c=ras(conc),d=ras(dirt),k=ras(court),g=ras(garden),l=ras([lake]),p=ras(ponds),b=ras(blds))
poolm=ras(pool)
np_=ndi.binary_dilation(poolm,iterations=5*S);M['c']|=np_&~poolm
M['p']&=~(M['b'])
# worn dirt specks where paths cross lawns
base=np.dstack([sdf(M['a']),sdf(M['c']),sdf(M['d']),sdf(M['l']|M['p'])]);Image.fromarray(base).save(O+'mask_a.png')
# ---- height on a 2 m grid
hh=H0.copy()
m1=lambda m:ndi.zoom(m.astype(float),1/S,order=1)
lk=np.zeros((D+1,W+1));lm=m1(M['l']);lk[:D,:W]=lm;dist=ndi.distance_transform_edt(lk>.5)
hh=ndi.gaussian_filter(hh,.8)
hh=np.where(lk>.5,np.minimum(hh,WL-.35-np.clip(dist*.18,0,1.4)),hh)
near=ndi.distance_transform_edt(lk<=.5);hh=np.where((lk<=.5)&(near<3),np.maximum(hh,WL+.28),hh)
pk=np.zeros_like(lk);pk[:D,:W]=m1(M['p']);hh=np.where(pk>.5,hh-.5,hh)
G=hh[::2,::2].astype('<f4');print('grid',G.shape,G.min(),G.max());G.tofile(O+'height.bin')
def hf(x,z):return float(ndi.map_coordinates(G,[[ (z-Z0)/2],[(x-X0)/2]],order=1,mode='nearest')[0])
# ---- trees
t0=np.array([q['xz'] for q in F if q['kind']=='tree'],float)
block=lambda m,r:ndi.distance_transform_edt(~m)/S>r
free=block(M['a'],1.6)&block(M['c'],1.0)&block(M['d'],1.2)&block(M['k'],3)&block(M['l'],3.0)&block(M['p'],1.5)&block(M['b'],3.5)&block(poolm,9)
inp=ras([dict(d['park_boundary'],type='polygon')])
rows=[];pts=list(map(tuple,t0));
def okp(x,z,sp):
    i,j=int((z-Z0)*S),int((x-X0)*S)
    if not(0<=i<D*S and 0<=j<W*S) or not free[i,j] or not inp[i,j]:return False
    a=np.array(pts);return ((a-[x,z])**2).sum(1).min()>sp*sp
zoo=[q for q in F if q['kind']=='zoo'][0];zm=ras([zoo])
typ={}
def add(x,z,t):pts.append((x,z));typ[len(pts)-1]=t
# promenade allees of cottonwoods either side of the walk, 2000 was denser than today
for z in np.arange(-385,395,13.5):
    for x in(-13.5,16.5):
        if not(20<z<175) and okp(x+rng.normal(0,.5),z,6):add(x,z,'cw')
# loop road rows
for q in F:
    if q['kind']=='unclassified' and q['name']=='Constitution Drive':
        p=np.array(q['xz']);s=np.r_[0,np.cumsum(np.hypot(*np.diff(p,axis=0).T))]
        for u in np.arange(0,s[-1],15):
            x=np.interp(u,s,p[:,0]);z=np.interp(u,s,p[:,1]);x2=np.interp(u+1,s,p[:,0]);z2=np.interp(u+1,s,p[:,1]);n=np.array([z2-z,x-x2]);n/=np.linalg.norm(n)+1e-9
            for sd in(-7.5,7.5):
                if rng.random()<.8 and okp(x+n[0]*sd,z+n[1]*sd,8):add(x+n[0]*sd,z+n[1]*sd,'row')
nz=ndi.gaussian_filter(rng.normal(size=(D//4,W//4)),6);nz/=nz.std()
def open_area(x,z):
    if np.hypot(x-PIT[0],z-PIT[1])<17:return True
    if np.hypot((x-103)/52,(z-149)/17)<1:return True # hill stays grassy
    if ((x+100)/62)**2+((z+330)/40)**2<1 or ((x-95)/50)**2+((z+260)/30)**2<1 or ((x-100)/60)**2+((z-20)/38)**2<1:return True
    return False
for _ in range(9000):
    x=rng.uniform(-232,212);z=rng.uniform(-455,420);v=nz[min(int((z-Z0)/4),nz.shape[0]-1),min(int((x-X0)/4),nz.shape[1]-1)]
    if open_area(x,z):continue
    if v<-.35 and rng.random()<.93:continue
    if okp(x,z,10.5 if v<.5 else 8):add(x,z,'grove')
out=[];cn=0
gz=ndi.gaussian_filter(rng.normal(size=(D//4,W//4)),5);gz/=gz.std()
for i,(x,z) in enumerate(pts):
    ii,jj=int((z-Z0)*S),int((x-X0)*S)
    if not(0<=ii<D*S and 0<=jj<W*S):continue
    t=typ.get(i,'map')
    if (M['l']|M['a'])[ii,jj] :continue
    if np.hypot(x-PIT[0],z-PIT[1])<8.5:continue
    if t=='map' and (M['b'][ii,jj]):continue
    r=rng.random();con=gz[min(int((z-Z0)/4),nz.shape[0]-1),min(int((x-X0)/4),nz.shape[1]-1)]>.45
    if t=='cw' or (t=='map' and abs(x-1.5)<24 and not 20<z<175 and r<.75):k='cottonwoodA' if r<.4 else 'cottonwoodB'
    elif con and r<.8:k='pineA' if r<.5 else 'pineB'
    elif r<.07:k='cottonwoodA'
    elif r<.38:k='planeA'
    elif r<.66:k='planeB'
    elif r<.88:k='planeC'
    elif r<.95:k='small'
    else:k='pineA'
    out.append([round(x,2),round(hf(x,z)-.06,2),round(z,2),k,round(rng.uniform(0,6.28),2),round(rng.uniform(.82,1.16),2)]);cn+=k.startswith('pine')
# street trees and distant belt outside
for _ in range(2600):
    a=rng.uniform(0,2*np.pi);x=rng.uniform(-420,400);z=rng.uniform(-640,600)
    if -236<x<216 and -464<z<424:continue
    if any(abs(x-c)<w for c,w in((-242,9),(228,14))) or any(abs(z-c)<9 for c in(-472,432)):continue
    out.append([round(x,1),round(4+(x)*.012,2),round(z,1),['planeA','planeB','planeC','cottonwoodA'][rng.integers(4)],round(a,2),round(rng.uniform(.7,1.05),2),1])
from collections import Counter;print(len(out),Counter(o[3] for o in out if len(o)==6),'conifers',cn)
# canopy shade / detail mask
can=Image.new('L',(W*2,D*2));dc=ImageDraw.Draw(can);RD=dict(cottonwoodA=12,cottonwoodB=12,planeA=7,planeB=8.5,planeC=4.6,small=3.4,pineA=5.5,pineB=4.5)
for o in out:
    if len(o)==6:
        r=RD[o[3]]*o[5]*2;x,z=(o[0]-X0)*2,(o[2]-Z0)*2;dc.ellipse([x-r,z-r,x+r,z+r],fill=255)
can=np.asarray(can.resize((W*S,D*S))).astype(float);can=ndi.gaussian_filter(can,4)
Image.fromarray(np.dstack([sdf(M['k']),sdf(M['g']),can.astype('u1'),sdf(ras(sand))])).save(O+'mask_b.png')
# ---- objects for Godot
geo=[]
B=json.load(open('/home/user/dl/ov/building.geojson'))['features'];la,lo=d['origin_latlon'];kx=111320*math.cos(math.radians(la));ky=111035
houses=[]
for f in B:
    c=np.array(f['geometry']['coordinates'][0] if f['geometry']['type']=='Polygon' else f['geometry']['coordinates'][0][0]);p=np.stack([(c[:,0]-lo)*kx,-(c[:,1]-la)*ky],1);m=p.mean(0)
    if -238<m[0]<220 and -468<m[1]<428:continue
    if m[0]<-420 or m[0]>420 or abs(m[1])>640:continue
    # oriented box
    best=None
    for a in np.radians(range(0,90,5)):
        r=np.array([[np.cos(a),np.sin(a)],[-np.sin(a),np.cos(a)]]);q=p@r.T;e=np.ptp(q,axis=0)
        if best is None or e.prod()<best[0]:best=(e.prod(),a,e,(q.min(0)+q.max(0))/2@r)
    _,a,e,c0=best;houses.append([round(float(v),2) for v in(c0[0],c0[1],e[0],e[1],a)]+[float(f['properties'].get('height') or 0)])
keep=[]
for q in F:
    if q['in_2000'] in('absent','probably_absent'):continue
    if (q['layer'],q['kind']) in(('land','tree'),) or q['layer']=='segment' or q['kind']=='grass':continue
    keep.append({k:q[k] for k in('layer','kind','name','type','xz','holes','in_2000') if k in q})
loop=[]
for q in F:
    if q['kind']=='unclassified' and q['name']=='Constitution Drive':loop.append(q['xz'])
walks=[q['xz'] for q in seg if q['kind'] in('footway','path') and len(q['xz'])>=2 and min(p[0] for p in q['xz'])>-230 and max(p[0] for p in q['xz'])<212 and np.hypot(*(np.array(q['xz']).mean(0)-[125,225]))>35 and not zm[int(np.clip((np.mean([p[1] for p in q['xz']])-Z0)*S,0,D*S-1)),int(np.clip((np.mean([p[0] for p in q['xz']])-X0)*S,0,W*S-1))]]
json.dump(dict(water=WL,pit=PIT,trees=out,houses=houses,features=keep,loop=loop,walks=walks,grid=dict(x0=X0,z0=Z0,nx=G.shape[1],nz=G.shape[0],step=2)),open(O+'park.json','w'));print(len(houses),len(keep),len(walks))
# ---- real Wasatch / Oquirrh skyline
T={}
for x in range(192,196):
    for y in range(382,387):
        a=np.asarray(Image.open(f'/home/user/dl/dem/10_{x}_{y}.png').convert('RGB')).astype(float);T[(x,y)]=a[...,0]*256+a[...,1]+a[...,2]/256-32768
E_=np.block([[T[(x,y)] for x in range(192,196)] for y in range(382,387)]);n=2**10
def elev(la1,lo1):
    X=(lo1+180)/360*n;Y=(1-np.arcsinh(np.tan(np.radians(la1)))/np.pi)/2*n;return ndi.map_coordinates(E_,[(Y-382)*256-.5,(X-192)*256-.5],order=1,mode='nearest')
A=np.linspace(0,2*np.pi,901)[:-1];rad=np.geomspace(900,52000,90)
AA,RR=np.meshgrid(A,rad);xx=RR*np.sin(AA);zz=-RR*np.cos(AA);e=elev(la-zz/ky,lo+xx/kx);y=e-1296-RR**2/(2*6371000)*.87;y=np.where(RR<3000,y-6,y)
np.stack([xx,y,zz],-1).astype('<f4').tofile(O+'mountains.bin');print('mount',y.shape,y.max(),'max elev angle E',np.degrees(np.arctan2(y,RR))[:,225].max())

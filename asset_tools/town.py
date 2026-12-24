"""The blocks around the park: 400 to 800 East, 800 South to Harrison Avenue.
Shapes: OpenStreetMap / Overture (ODbL). Ground heights: Terrarium tiles (public domain sources).
Writes town.json, town_h.bin, town_a.png, town_b.png and crops the park grid to the park itself."""
import json,math,sys,numpy as np
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
import shapely.geometry as G, shapely
O='/home/user/park/assets/data/';I='/home/user/dl/ov3/'
la,lo=40.74555,-111.8739;kx=111320*math.cos(math.radians(la));ky=111035
X0,Z0,NX,NZ=-530,-750,531,721;W,D=(NX-1)*2,(NZ-1)*2;S=2
rng=np.random.default_rng(1300)
xz=lambda c:np.stack([(np.asarray(c)[:,0]-lo)*kx,-(np.asarray(c)[:,1]-la)*ky],1)
F=lambda n:json.load(open(I+n+'.geojson'))['features']
nm=lambda f:(f['properties'].get('names')or{}).get('primary')
# ---- park grid, cropped once
CX0,CZ0,CX1,CZ1=-234,-462,212,422
P=json.load(open(O+'park.json'))
if P['grid']['x0']==-260:
    g=P['grid'];h=np.fromfile(O+'height.bin','<f4').reshape(g['nz'],g['nx']);np.save('/home/user/dl/park_h_full.npy',h)
    i0,j0=(CX0-g['x0'])//2,(CZ0-g['z0'])//2;nx,nz=(CX1-CX0)//2+1,(CZ1-CZ0)//2+1
    h[j0:j0+nz,i0:i0+nx].astype('<f4').tofile(O+'height.bin')
    for m in('mask_a','mask_b'):
        a=np.asarray(Image.open(O+m+'.png'));a=a[(CZ0-g['z0'])*4:(CZ1-g['z0'])*4,(CX0-g['x0'])*4:(CX1-g['x0'])*4];Image.fromarray(a).save(O+m+'.png')
    P['grid']=dict(x0=CX0,z0=CZ0,nx=nx,nz=nz,step=2);P['houses']=[];P['trees']=[t for t in P['trees'] if len(t)==6]
    json.dump(P,open(O+'park.json','w'))
ph=np.fromfile(O+'height.bin','<f4').reshape(P['grid']['nz'],P['grid']['nx'])
# ---- heights
n=2**15;T={}
for x in(6199,6200,6201):
    for y in(12315,12316,12317):
        a=np.asarray(Image.open(f'/home/user/dl/dem15/{x}_{y}.png').convert('RGB')).astype(float);T[x,y]=a[...,0]*256+a[...,1]+a[...,2]/256-32768
A=np.block([[T[x,y] for x in(6199,6200,6201)] for y in(12315,12316,12317)])
gx=X0+2*np.arange(NX);gz=Z0+2*np.arange(NZ);xx,zz=np.meshgrid(gx,gz)
LA=la-zz/ky;LO=lo+xx/kx;px=((LO+180)/360*n-6199)*256-.5;py=((1-np.arcsinh(np.tan(np.radians(LA)))/np.pi)/2*n-12315)*256-.5
H=ndi.gaussian_filter(ndi.map_coordinates(A,[py,px],order=1),5)
inside=(xx>=CX0)&(xx<=CX1)&(zz>=CZ0)&(zz<=CZ1);j0,i0=(CZ0-Z0)//2,(CX0-X0)//2
FULL=H.copy();FULL[j0:j0+ph.shape[0],i0:i0+ph.shape[1]]=ph
d,(ii,jj)=ndi.distance_transform_edt(~inside,return_indices=True);res=(FULL-H)[ii,jj];off=np.median(res[(d>0)&(d<2)])
res=ndi.gaussian_filter(np.where(inside,0,res),4,mode='nearest')*1.0;raw=(FULL-H)[ii,jj]
w=np.exp(-d*2/30);H2=H+off+(raw-off)*w
H2=np.where(inside,FULL,H2);k=np.clip((d-1)/6,0,1);H2=np.where(inside,H2,H2*(1-k)+ndi.gaussian_filter(H2,3)*k)
# level ground under the store
dx=np.maximum(np.maximum(-219-xx,xx+197),0);dz=np.maximum(np.maximum(466-zz,zz-486),0);k=np.clip(np.hypot(dx,dz)/4,0,1);H2=H2*k+2.45*(1-k)
H2=H2.astype('<f4');H2.tofile(O+'town_h.bin');print('heights',H2.min(),H2.max(),'offset',off,'corner',H2[0,0],H2[0,-1],H2[-1,0],H2[-1,-1])
hf=lambda x,z:float(ndi.map_coordinates(H2,[[(z-Z0)/2],[(x-X0)/2]],order=1,mode='nearest')[0])
# ---- roads. Widths curb to curb as they were in 2000 (900 South, 1300 South, 500 and 400 East still had four lanes)
WD={'700 East':12.6,'900 South':17,'1300 South':15,'800 South':17,'500 East':14,'400 East':14,'800 East':11,'600 East':11}
box=G.box(X0-60,Z0-60,X0+W+60,Z0+D+60);parkbox=G.box(CX0,CZ0,CX1,CZ1)
roads=[];alley=[]
for f in F('segment'):
    p=f['properties'];c=p['class']
    if f['geometry']['type']!='LineString':continue
    q=xz(f['geometry']['coordinates']);L=G.LineString(q)
    if not L.intersects(box) or parkbox.buffer(1).contains(L):continue
    if c in('residential','tertiary','secondary','primary','unclassified') and nm(f)!='Constitution Drive':
        if nm(f)=='600 East' and q[:,1].min()>-473 and q[:,1].max()<400:continue
        roads.append((L,WD.get(nm(f),9.0),nm(f)))
    elif c in('service','unknown'):alley.append((L,3.6))
# 700 East: fill the gap between the two halves
roads.append((G.LineString([(239.5,-800),(239.5,-500),(236,-472),(230.5,-420),(230,-300),(230,440),(229,760)]),16,'700 East mid'))
road=shapely.union_all([L.buffer(w/2,cap_style='round') for L,w,_ in roads]);main=road
drive=shapely.union_all([L.buffer(w/2) for L,w in alley]).difference(parkbox)
curb=road.buffer(3,join_style='round').buffer(-3) # rounded corners
walk=curb.buffer(4.1).difference(curb.buffer(2.4))
# ---- buildings
bl=[]
for f in F('building'):
    g=G.shape(f['geometry']);g=max(g.geoms,key=lambda q:q.area) if g.geom_type=='MultiPolygon' else g
    q=xz(g.exterior.coords);p=G.Polygon(q).buffer(0)
    if p.is_empty:continue
    c=p.centroid
    if parkbox.buffer(3).contains(c):continue
    if not(-690<c.x<690 and -880<c.y<830):continue
    pr=f['properties'];r=p.minimum_rotated_rectangle;a=np.array(r.exterior.coords)[:4];e1=a[1]-a[0];e2=a[2]-a[1];bl.append(dict(p=p,c=(c.x,c.y),e1=e1,e2=e2,h=float(pr.get('height') or 0),cl=pr.get('class') or '',n=nm(f) or '',ar=p.area,m=a.mean(0)))
main_lines=[(L,w,n) for L,w,n in roads]
tree=shapely.STRtree([L for L,_,_ in main_lines])
STORE=None;out=[];far=[];polys=[]
for b in bl:
    if '7-Eleven' in b['n']:
        if b['ar']>150:STORE=b
        polys.append(b['p'].buffer(1));continue
    if b['ar']<22:continue
    pt=G.Point(b['m']);k=tree.nearest(pt);L=main_lines[k][0];np_=L.interpolate(L.project(pt));v=np.array([np_.x,np_.y])-b['m'];dist=np.hypot(*v);v/=dist+1e-9
    # which side of the box faces the street
    best=max([(abs(np.dot(e/np.linalg.norm(e),v)),i) for i,e in enumerate((b['e1'],b['e2']))]);dep=(b['e1'],b['e2'])[best[1]];wid=(b['e2'],b['e1'])[best[1]]
    n_=dep/np.linalg.norm(dep);n_=n_ if np.dot(n_,v)>0 else -n_
    wl,dl=np.linalg.norm(wid),np.linalg.norm(dep);hh=b['h'];r=rng.random();ar=b['ar'];fill=ar/(wl*dl+1e-6)
    if b['cl']=='church' or 'Church' in b['n']:k='church'
    elif b['cl'] in('retail','commercial') or (abs(b['c'][1]+472)<45 and b['c'][0]<-330 and ar>150):k='shop'
    elif b['cl']=='apartments' or ar>330:k='flats'
    elif dist>27 and ar<75 or ar<48:k='garage'
    elif hh>6.6:k='victorian'
    elif r<.50:k='bungalow'
    elif r<.66:k='prairie'
    elif r<.80:k='cottage'
    elif r<.88:k='victorian' if ar>95 else 'cottage'
    else:k='minimal'
    # keep the footprint honest for L-shapes
    s=math.sqrt(max(fill,.6)) if k!='garage' else 1
    row=[round(float(b['m'][0]),2),round(float(b['m'][1]),2),round(float(wl*s),2),round(float(dl*s),2),round(math.atan2(n_[0],n_[1]),3),round(hh,1),k,int(rng.integers(1000))]
    inr=X0+6<row[0]<X0+W-6 and Z0+6<row[1]<Z0+D-6
    if b['p'].intersects(curb):continue
    (out if inr else far).append(row+([round(hf(row[0],row[1]),2)] if inr else [round(hf(row[0],row[1]),2)]))
    polys.append(b['p']);b['row']=row;b['dist']=dist;b['v']=v
allb=shapely.union_all(polys)
print('buildings',len(out),'far',len(far));from collections import Counter;print(Counter(r[6] for r in out))
sm=np.array(STORE['p'].minimum_rotated_rectangle.exterior.coords)[:4];print('store',sm.round(1).tolist())
# ---- front walks and driveways
fw=[];dw=[]
for b in bl:
    if 'row' not in b:continue
    r=b['row']
    if r[6] in('garage',):continue
    n_=np.array([math.sin(r[4]),math.cos(r[4])]);sd=np.array([n_[1],-n_[0]]);f0=np.array(r[:2])+n_*r[3]/2
    line=G.LineString([f0,f0+n_*max(b['dist']-r[3]/2-1,1)]);fw.append(line.buffer(.65,cap_style='flat'))
    if r[6] not in('flats','shop','church') and rng.random()<.62:
        s=sd*(r[2]/2+1.9)*(1 if rng.random()<.5 else -1);q=G.LineString([np.array(r[:2])+s-n_*r[3]*.5,f0+s+n_*(b['dist']-r[3]/2-.5)]).buffer(1.35,cap_style='flat')
        if q.intersection(allb).area<1.5:dw.append(q)
fw=shapely.union_all(fw);dw=shapely.union_all(dw)
# lots beside shops, flats and the store
lots=[]
for b in bl:
    if 'row' in b and b['row'][6] in('shop','flats','church'):lots.append(b['p'].buffer(7).intersection(b['p'].convex_hull.buffer(9)))
sx,sz=sm.mean(0);lot=G.box(-234.5,441.5,sx+15.5,sz+11);STORELOT=lot
asph=shapely.union_all([curb,drive]+lots+[lot]).difference(parkbox)
conc=shapely.union_all([walk,fw,dw]).difference(curb.buffer(.05)).difference(parkbox)
conc=conc.difference(lot.buffer(-.1).difference(walk))
# ball diamonds southeast of the corner (Franks park, there since the 1930s)
court=[];sand=[];garden=[];parks=[]
for f in F('land_use'):
    p=f['properties'];g=G.shape(f['geometry'])
    if g.geom_type!='Polygon' or not -112<g.centroid.x<-111:continue
    q=G.Polygon(xz(g.exterior.coords))
    if not box.intersects(q) or parkbox.contains(q.centroid):continue
    if p['class']=='pitch':
        tg=dict(p.get('source_tags') or []);sp=tg.get('sport','')
        print('pitch',sp,round(q.centroid.x),round(q.centroid.y),round(q.area))
        if sp in('baseball','softball'):parks.append(q)
        elif sp in('tennis','basketball','pickleball'):court.append(q)
    elif p['class']=='playground':sand.append(q)
    elif p['class'] in('allotments',):garden.append(q)
# ---- masks
def ras(g):
    im=Image.new('L',(W*S,D*S));dr=ImageDraw.Draw(im)
    if g is None or g.is_empty:return np.asarray(im)>127
    for p in getattr(g,'geoms',[g]):
        if p.geom_type!='Polygon':continue
        t=lambda c:[((x-X0)*S,(z-Z0)*S) for x,z in c];dr.polygon(t(p.exterior.coords),fill=255)
        for h in p.interiors:dr.polygon(t(h.coords),fill=0)
    return np.asarray(im)>127
def sdf(m,r=2.0):return np.clip(ndi.gaussian_filter(ndi.distance_transform_edt(m)-ndi.distance_transform_edt(~m),.8)/S/r*127+128,0,255).astype('u1')
M={k:ras(shapely.union_all(v) if isinstance(v,list) else v) for k,v in dict(a=asph,c=conc,k=court,s=sand,g=garden,b=allb,dr=drive).items()}
bed=shapely.union_all([b['p'].buffer(1.3) for b in bl if 'row' in b and b['row'][6] not in('garage','shop','flats') and rng.random()<.55]) # flower beds
M['g']|=ras(bed)&~M['a']&~M['c']
Image.fromarray(np.dstack([sdf(M['a']),sdf(M['c']),sdf(M['s']),np.zeros_like(M['a'],'u1')])).save(O+'town_a.png')
# ---- trees: mapped ones, then park strips and yards filled up to how leafy these streets are
hard=shapely.union_all([curb,conc.buffer(.4),allb.buffer(2.2),lot.buffer(1),drive]);shapely.prepare(hard);fieldp=shapely.union_all(parks).buffer(6) if parks else G.Polygon()
trees=[];pts=[];grid={}
def near(x,z,sp):
    a,b=int(x//12),int(z//12)
    return any((x-u)**2+(z-v)**2<sp*sp for i in(-1,0,1) for j in(-1,0,1) for u,v in grid.get((a+i,b+j),()))
def add(x,z,k,s):
    grid.setdefault((int(x//12),int(z//12)),[]).append((x,z));trees.append([round(x,1),round(hf(x,z)-.06,2),round(z,1),k,round(rng.uniform(0,6.28),2),round(s,2)])
KS=['planeA','planeB','planeC','cottonwoodA','small','pineA']
rect=G.box(X0+4,Z0+4,X0+W-4,Z0+D-4)
def ok(x,z):p=G.Point(x,z);return rect.contains(p) and not parkbox.buffer(.5).contains(p) and not hard.contains(p) and not fieldp.contains(p)
for f in F('land'):
    if f['properties']['class']!='tree' or f['geometry']['type']!='Point':continue
    x,z=xz([f['geometry']['coordinates']])[0]
    if ok(x,z) and not near(x,z,5):add(x,z,KS[rng.choice(6,p=[.3,.3,.2,.05,.1,.05])],rng.uniform(.8,1.1))
nmap=len(trees)
strip=curb.buffer(1.2).difference(parkbox.buffer(6))
for g in getattr(strip,'geoms',[strip]):
    for ring in [g.exterior,*g.interiors]:
        for s in np.arange(4,ring.length,10.5):
            p=ring.interpolate(s+rng.uniform(-1.5,1.5))
            if rng.random()<.72 and ok(p.x,p.y) and not near(p.x,p.y,8.5):add(p.x,p.y,KS[rng.choice(4,p=[.38,.34,.2,.08])],rng.uniform(.78,1.12))
for _ in range(9000):
    x,z=rng.uniform(X0+5,X0+W-5),rng.uniform(Z0+5,Z0+D-5)
    if ok(x,z) and not near(x,z,11):add(x,z,KS[rng.choice(6,p=[.2,.2,.25,.05,.2,.1])],rng.uniform(.6,1.0))
    if len(trees)>1750:break
belt=[]
for _ in range(1500):
    x,z=rng.uniform(-800,800),rng.uniform(-1000,940)
    if X0-3<x<X0+W+3 and Z0-3<z<Z0+D+3:continue
    belt.append([round(x,1),round(hf(x,z)-.2,2),round(z,1),['planeA','planeB','planeC'][rng.integers(3)],round(rng.uniform(0,6.28),2),round(rng.uniform(.7,1.05),2)])
print('trees',len(trees),'mapped',nmap,'belt',len(belt))
can=Image.new('L',(W*S,D*S));dc=ImageDraw.Draw(can);RD=dict(cottonwoodA=12,planeA=7,planeB=8.5,planeC=4.6,small=3.4,pineA=5.5)
for t in trees:
    r=RD[t[3]]*t[5]*S;x,z=(t[0]-X0)*S,(t[2]-Z0)*S;dc.ellipse([x-r,z-r,x+r,z+r],fill=255)
can=ndi.gaussian_filter(np.asarray(can).astype(float),2)
Image.fromarray(np.dstack([sdf(M['k']),sdf(M['g']),can.astype('u1'),sdf(M['s'])])).save(O+'town_b.png')
# ---- curbs as polylines, broken where driveways cross
gap=shapely.union_all([dw.buffer(.3),drive.buffer(.4),lot.buffer(.5),parkbox.buffer(-3)])
cl=curb.boundary.intersection(rect).difference(gap).simplify(.08);curbs=[]
for g in getattr(cl,'geoms',[cl]):
    if g.length>1.5:curbs.append([[round(x,2),round(z,2)] for x,z in g.coords])
# ---- sidewalk routes for people: the middle of each sidewalk, ring by ring
wl=curb.buffer(3.25).boundary;ring=[]
for g in getattr(wl,'geoms',[wl]):
    for r in ([g] if g.geom_type=='LineString' else [g.exterior]):
        c=r.simplify(.3)
        if c.length<150 or not c.is_ring:continue
        q=[[round(x,1),round(z,1)] for x,z in shapely.segmentize(c,9).coords]
        if all(X0+8<x<X0+W-8 and Z0+8<z<Z0+D-8 for x,z in q) and not G.Polygon(q).contains(parkbox.centroid):ring.append(q)
prk=[[round(x,1),round(z,1)] for x,z in curb.buffer(3.25).boundary.geoms[0].coords] if False else None
alleys=[[[round(x,1),round(z,1)] for x,z in L.coords] for L,_ in alley if rect.intersects(L)]
# ---- parked cars, right side of the street, nose with the traffic
parked=[];nogo=shapely.union_all([dw.buffer(1.0),drive.buffer(1.2),parkbox.buffer(1)]);PT=[]
bigs=shapely.union_all([L.buffer(w/2+7) for L,w,n in roads if n in('400 East','500 East','700 East','700 East mid','800 South','900 South','1300 South')])
for L,w,n in roads:
    if n in('400 East','500 East','700 East','700 East mid','800 South','900 South','1300 South') or L.length<14:continue
    others=shapely.union_all([M.buffer(x/2+3) for M,x,m in roads if m!=n and M.distance(L)<1])
    for sd in(1,-1):
        s0=rng.uniform(3,9)
        while s0<L.length-3:
            a,b_=L.interpolate(s0),L.interpolate(s0+.5);t=np.array([b_.x-a.x,b_.y-a.y])*2;t/=np.hypot(*t)+1e-9;t=t*sd;r=np.array([-t[1],t[0]]);q=np.array([a.x,a.y])+r*(w/2-1.15)
            p=G.Point(*q);s0+=rng.uniform(6.2,8)
            if rng.random()<.72 or nogo.contains(p) or bigs.contains(p) or others.contains(p) or not rect.contains(p) or any(abs(q[0]-u)+abs(q[1]-v)<6.5 for u,v in PT[-60:]):continue
            PT.append(tuple(q));parked.append([round(q[0],2),round(q[1],2),round(math.atan2(t[0],t[1]),3)])
print('parked',len(parked))
signs=[]
names=sorted({n for _,_,n in roads if n and 'mid' not in n});cross=[]
def line(n):return shapely.union_all([L for L,_,m in roads if m==n])
ew=[n for n in names if line(n).bounds[2]-line(n).bounds[0]>line(n).bounds[3]-line(n).bounds[1]];ns=[n for n in names if n not in ew]
for a in ns:
    for b in ew:
        q=line(a).intersection(line(b).buffer(1))
        if not q.is_empty:c=q.centroid;cross.append([a,b,round(c.x,1),round(c.y,1)])
print('rings',len(ring),'curbs',len(curbs),'crossings',len(cross));print([c for c in cross if abs(c[2])<500 and -730<c[3]<690])
json.dump(dict(grid=dict(x0=X0,z0=Z0,nx=NX,nz=NZ,step=2,px=S),buildings=out,far=far,trees=trees,belt=belt,curbs=curbs,rings=ring,cross=cross,store=[[round(float(x),2),round(float(z),2)] for x,z in sm],diamonds=[[[round(x,1),round(z,1)] for x,z in q.exterior.coords] for q in parks],alleys=alleys,parked=parked),open(O+'town.json','w'),separators=(',',':'))
import os
for f in('town.json','town_h.bin','town_a.png','town_b.png','height.bin','mask_a.png'):print(f,os.path.getsize(O+f))
im=Image.fromarray(np.dstack([M['a']*110+M['b']*150+(~M['a']&~M['b'])*90,(~M['a'])*(~M['b'])*130+M['a']*110+M['b']*60,M['c']*200+M['a']*110]).clip(0,255).astype('u1'))
d_=ImageDraw.Draw(im)
for t in trees:x,z=(t[0]-X0)*S,(t[2]-Z0)*S;d_.ellipse([x-5,z-5,x+5,z+5],outline=(0,60,0))
im.save('/tmp/town.png')

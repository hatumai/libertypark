"""Level ground, paths, ponds and clear space for every building you can walk into and every bird exhibit.
Reads the plain park made by world.py (kept in base/) and the research plans; writes the game's data."""
import json,math,numpy as np,shapely.geometry as G,shapely.affinity as A,shapely
from PIL import Image,ImageDraw
from scipy import ndimage as ndi
B='/home/user/tools/base/';O='/home/user/park/assets/data/';R='/mnt/project-files/research/'
S=4
P=json.load(open(B+'park.json'));X0,Z0=P['grid']['x0'],P['grid']['z0'];W,D=(P['grid']['nx']-1)*2,(P['grid']['nz']-1)*2;H=np.fromfile(B+'height.bin','<f4').reshape(P['grid']['nz'],P['grid']['nx']).astype(float)
gz,gx=np.mgrid[0:H.shape[0],0:H.shape[1]];gx=gx*2+X0;gz=gz*2+Z0;GP=shapely.points(gx,gz)
def rect(c,s,yaw):return A.translate(A.rotate(G.box(-s[0]/2,-s[1]/2,s[0]/2,s[1]/2),yaw,origin=(0,0)),*c)
def oval(c,s,yaw):return A.translate(A.rotate(A.scale(G.Point(0,0).buffer(1,24),s[0]/2,s[1]/2),yaw,origin=(0,0)),*c)
I=json.load(open(R+'interiors.json'));V=json.load(open(R+'aviary.json'))
zoo=G.Polygon([f for f in P['features'] if f['kind']=='zoo'][0]['xz'])
places=[];foot={}
SKIP={'merry_go_round','concession'}   # these two stay as they are, with a back room added
for b in I['buildings']:
    if b['id'] in SKIP:continue
    c,s,y=list(b['center_xz']),b['size_xz'],b['yaw_deg']
    foot[b['id']]=rect(c,s,y)
    places.append(dict(id=b['id'],name=b['name'],c=c,s=s,yaw=y,h=b['ceiling_m'],rooms=[dict(id=r['id'],name=r['name'],r=r['rect'],fl=r['floor'],staff=r['staff_only']) for r in b['rooms']],doors=[dict(a=q['a'],b=q['b'],at=q['at'],locked=q['locked'],kind=q['kind']) for q in b['doors']]))
for b in places:   # doors that would open onto the stairs, and the one the keepers prop open
    for q in b['doors']:
        if b['id']=='chase_house' and q['a']=='hall' and q['b']=='e_front':q['at']=[1.4,4.45]
        if b['id']=='chase_house' and q['b']=='up_e':q['at']=[1.4,-1.7]
        if b['id']=='av_ticket' and q['b']=='booth':q['at']=[1.5,-1.2]
        if b['id']=='av_feed' and q['b']=='out':q['locked']=False
extra=[dict(id='carousel_shop',name='Merry-go-round workshop',c=[-84.6,121.0],s=[8.4,4.2],yaw=90,h=2.6,rooms=[dict(id='booth',name='Booth',r=[-4.2,-2.1,-1.2,2.1],fl=0,staff=True),dict(id='shop',name='Workshop',r=[-1.2,-2.1,4.2,2.1],fl=0,staff=True)],doors=[dict(a='booth',b='out',at=[-2.7,-2.1],locked=False,kind='door'),dict(a='booth',b='shop',at=[-1.2,0],locked=False,kind='door'),dict(a='shop',b='out',at=[4.2,0],locked=True,kind='door')]),
 dict(id='stand_back',name='Stand back room',c=[-27.0,146.45],s=[4.2,3.0],yaw=0,h=2.5,rooms=[dict(id='back',name='Back room',r=[-2.1,-1.5,2.1,1.5],fl=0,staff=True)],doors=[dict(a='back',b='out',at=[1.0,1.5],locked=False,kind='door'),dict(a='back',b='stand',at=[1.2,-1.5],locked=False,kind='open')])]
for e in extra:places.append(e);foot[e['id']]=rect(e['c'],e['s'],e['yaw'])
# ---- exhibits
ex=[];wet={};area={}
for e in V['exhibits']:
    if e['id']=='loose' or e['id'].startswith('wilson'):ex.append(dict(id=e['id'],c=e['center_xz'],s=e['size_m'],yaw=e['yaw_deg']));continue
    c,s,y=e['center_xz'],e['size_m'],e['yaw_deg'];g=(oval if e['shape']=='oval' else rect)(c,s,y)
    if e['id'] in('pelican','swan','ducks','flamingo'):wet[e['id']]=g
    area[e['id']]=g;ex.append(dict(id=e['id'],c=c,s=s,yaw=y))
WC=(-54,353.5);area['wilson']=G.Point(WC).buffer(20.2,40)
old={i:G.Polygon(f['xz']).buffer(0) for i,f in enumerate(P['features']) if f['layer']=='water' and f['type']=='polygon' and f['kind'] in('pond','water')}
big=[g for g in old.values() if g.contains(G.Point(-140,196))][0]
keep_clear=shapely.union_all([g.buffer(1.6) for k,g in area.items() if k not in wet]+[g.buffer(2) for g in foot.values()])
wet['pelican']=(big.intersection(G.box(-300,0,-119.5,400)).union(wet['pelican'])).difference(area['emu'].buffer(4)).buffer(-.8).buffer(.8)
fl=area['flight'];L=lambda x,z:tuple(A.translate(A.rotate(G.Point(x,z),-82.6,origin=(0,0)),-73.5,259.3).coords[0])
wet['stream']=G.LineString([L(-2.0,-4.6),L(-1,-3.5),L(1.5,0),L(0,4),L(1.2,4.7)]).buffer(2.3,8).difference(A.translate(A.scale(G.Point(0,0).buffer(1),1.7,1.2),*L(1.0,.2)))
wet['crane_pool']=oval((-94.5,278),(5,3.6),10);wet['ibis_pool']=oval((-31.5,285.6),(3.6,2.2),0)
wet['ducks']=wet['ducks'].difference(fl.buffer(1.5))
wet['flamingo']=oval((-113,356),(12.5,14),0)
# ---- the walks: one loop past every exhibit, and spurs to the doors
gate=(-14.6,321.8)
WK=[[(1.5,321.8),(-14,321.8),(-26.5,321.8),(-36,320),(-45,317),(-62,312.5),(-71,303),(-72,288),(-65,281.5),(-55,271),(-41,268.5),(-38.5,257),(-41.5,245),(-59,239),(-76,238.5),(-88,241.5),(-104,241.5),(-105,257),(-106,268),(-110.5,284),(-131,283.6),(-150,283.8),(-163,287),(-167.5,297),(-166.5,313),(-157,318.5),(-139.5,315.5),(-138.5,329.5),(-126,331),(-112,330),(-101,338.5),(-90,340.5),(-80,341.5),(-75.5,346.5)],
 [(-41,268.5),(-41,281),(-41,300),(-45,317)],[(-45,317),(-46,325),(-45,331)],
 [(-150,283.8),(-165.5,282.6),(-168,284)],[(-163,287),(-166.6,276),(-166.5,262),(-175.5,255.5),(-177.3,243),(-175,237.3),(-160,236.8),(-150,223),(-131,219.5),(-115,224),(-113.5,236),(-104,241.5)],
 [(-160,236.8),(-146,240),(-131.5,247),(-131.5,259),(-118,259.5),(-105,257)],
 [(-126,331),(-124,342),(-128,354.5),(-124.2,361),(-121.8,366),(-117.5,370.8),(-110,365.9),(-101.5,366),(-101,352),(-104,351.2)],[(-101,352),(-86,350.8),(-76.8,351)],[(-101.5,366),(-101.5,370.8),(-103.4,370.8)],
 [(-121.8,366),(-122.3,374),(-126.5,380),(-133,379.6)],[(-128,354.5),(-139,353.6),(-144.5,358.5),(-151,364),(-157.5,369.2)],
 [(-139.5,329.5),(-149,337.5),(-154,339),(-160.2,345.5),(-160.3,352),(-157.6,361)],[(-110.5,284),(-94.8,283.8),(-73,284)],[(-94.8,283.8),(-94.6,288.1),(-92.4,288.1)],[(-101,338.5),(-96.5,331),(-93.6,331)],
 [(-41.5,245),(-33,249.5),(-23.6,248.2),(-23.6,245)],[(-76,238.5),(-86.5,247),(-88.5,262),(-88.5,274),(-86,281),(-73,284)]]
walk=[shapely.LineString(w) for w in WK];ring=G.Point(WC).buffer(23,48).exterior
wa=shapely.union_all([w.buffer(1.35) for w in walk]+[ring.buffer(1.35)])
sp=[]
for a in(45,225):
    t=math.radians(a);sp.append(G.LineString([(WC[0]+math.cos(t)*10,WC[1]+math.sin(t)*10),(WC[0]+math.cos(t)*23,WC[1]+math.sin(t)*23)]).buffer(1.2))
wa=wa.union(shapely.union_all(sp))
for k,g in list(area.items())+list(foot.items()):
    if k=='wilson':continue
    o=wa.intersection(g.buffer(-.05)).area
    if o>.3:print('walk crosses',k,round(o,1))
for k,g in wet.items():
    o=wa.intersection(g).area
    if o>.3:print('walk in water',k,round(o,1))
# doors of park buildings get a slab out to the nearest walk
slab=[]
allwalk=shapely.union_all([G.LineString(w) for w in P['walks'] if len(w)>1])
for p in places:
    a=math.radians(p['yaw']);
    for d in p['doors']:
        if d['b']!='out':continue
        x,z=d['at'];hx,hz=p['s'][0]/2,p['s'][1]/2
        n=min(((hx-x,(1,0)),(hx+x,(-1,0)),(hz-z,(0,1)),(hz+z,(0,-1))),key=lambda q:q[0])[1]
        T=lambda x,z:(p['c'][0]+x*math.cos(a)-z*math.sin(a),p['c'][1]+x*math.sin(a)+z*math.cos(a))
        q0=T(x,z);q1=T(x+n[0]*2.2,z+n[1]*2.2);d['n']=n
        slab.append(G.LineString([q0,q1]).buffer(1.0,cap_style='flat'))
        if not zoo.contains(G.Point(q0)) and not d['locked']:
            m=allwalk.interpolate(allwalk.project(G.Point(q1)))
            if m.distance(G.Point(q1))<28:
                ln=G.LineString([q1,m]);
                if ln.intersection(shapely.union_all(list(foot.values()))).length<.2:slab.append(ln.buffer(.9))
slab=shapely.union_all(slab)
# ---- height
def level(H,g,base,flat,blend):
    d=shapely.distance(GP,g);w=np.clip(1-(d-flat)/blend,0,1);w=w*w*(3-2*w);return H*(1-w)+base*w
med=lambda g:float(np.median(H0[shapely.distance(GP,g)<1.5]))
H0=H.copy();ey={}
for k,g in area.items():ey[k]=round(med(g if k!='pelican' else wet['pelican']),2)
ey['pelican']=round(med(wet['pelican']),2)
jobs=[(k,(wet[k] if k in wet and k!='flamingo' else g),ey[k],1.5,7) for k,g in area.items()]+[(k,g,round(med(g),2),2.9,5) for k,g in foot.items()]
fy={k:b for k,_,b,_,_ in jobs}
H=[H][0]
for k,g,b,f,bl in jobs:H=level(H,g,b,f,bl)
for k,g in foot.items():H=level(H,g,fy[k],2.0,1.2)   # buildings win
src={'stream':'flight','crane_pool':'redcrown','ibis_pool':'ibis'}
wy={}
for k,g in wet.items():
    b=ey[src.get(k,k)];wy[k]=round(b-(.12 if k in('pelican','swan','ducks','flamingo') else .06),2);small=k in src
    ins=shapely.distance(GP,g.exterior if g.geom_type=='Polygon' else g.boundary)*np.where(shapely.contains(g,GP),1,-1)
    H=np.where(ins>-.3,np.minimum(H,wy[k]-np.clip(.16+ins*.12,.16,.7 if not small else .3)),H)
for k,g in foot.items():
    i=shapely.distance(GP,g)<1.4
    if i.any():
        e=np.abs(H[i]-fy[k]).max()
        if e>.03:print('uneven',k,round(e,2))
H.astype('<f4').tofile(O+'height.bin')
hf=lambda x,z:float(ndi.map_coordinates(H,[[(z-Z0)/2],[(x-X0)/2]],order=1,mode='nearest')[0])
# ---- masks
def ras(g):
    im=Image.new('L',(W*S,D*S));dr=ImageDraw.Draw(im);T=lambda q:[((x-X0)*S,(z-Z0)*S) for x,z in q]
    for q in(g.geoms if hasattr(g,'geoms') else [g]):
        if q.is_empty:continue
        dr.polygon(T(q.exterior.coords),fill=255)
        for h in q.interiors:dr.polygon(T(h.coords),fill=0)
    return np.asarray(im)>127
def sdf(m,rng=2.0):
    q=ndi.gaussian_filter(ndi.distance_transform_edt(m)-ndi.distance_transform_edt(~m),1.6);return np.clip(q/S/rng*127+128,0,255)
a=np.asarray(Image.open(B+'mask_a.png')).astype(float).copy();b=np.asarray(Image.open(B+'mask_b.png')).astype(float).copy()
F=shapely.union_all(list(foot.values()));zi=sdf(ras(zoo.buffer(-.4)))
wild=shapely.union_all([area[k] for k in area if k!='wilson'])
for i in range(3):a[...,i]=np.minimum(a[...,i],255-zi)
a[...,3]=np.minimum(a[...,3],255-zi)
for i in(0,2):a[...,i]=np.minimum(a[...,i],255-sdf(ras(F)))
conc=wa.union(slab).union(F.buffer(.15)).union(G.Point(WC).buffer(10.7,40)).union(G.box(-26.2,319.4,-14.6,324.2))
a[...,1]=np.maximum(a[...,1],sdf(ras(conc)))
dirt=shapely.union_all([area[k].buffer(-.8) for k in('ground_hornbill','condor','eagles','owls','lory')]+[A.scale(area['emu'],.6,.55),A.scale(area['show'],.8,.7),oval((-113,356),(15.5,17),0)])
a[...,2]=np.maximum(a[...,2],sdf(ras(dirt)))
a[...,3]=np.maximum(a[...,3],sdf(ras(shapely.union_all(list(wet.values())))))
b[...,1]=np.minimum(b[...,1],255-sdf(ras(shapely.union_all([F,wa,wild,area['wilson'],shapely.union_all(list(wet.values()))]).intersection(zoo.buffer(5)))))
# ---- trees, benches and lamps out of the way
hard=shapely.union_all([F.buffer(2.0),wa.buffer(.9).intersection(zoo.buffer(3)),slab.buffer(.5)]+[area[k].buffer(1.2) for k in area if k not in('show',)]+[w.buffer(1.2) for w in wet.values()]+[area['show'].buffer(-1)])
tr=[];gone=0
for t in P['trees']:
    if len(t)==6 and hard.contains(G.Point(t[0],t[2])):gone+=1;continue
    if len(t)==6 and abs(hf(t[0],t[2])-.06-t[1])>.02:t[1]=round(hf(t[0],t[2])-.06,2)
    tr.append(t)
print('trees out',gone,'left in the aviary',sum(len(t)==6 and zoo.contains(G.Point(t[0],t[2])) for t in tr))
P['trees']=tr
can=Image.new('L',(W*2,D*2));dc=ImageDraw.Draw(can);RD=dict(cottonwoodA=12,cottonwoodB=12,planeA=7,planeB=8.5,planeC=4.6,small=3.4,pineA=5.5,pineB=4.5)
for o in tr:
    if len(o)==6:r=RD[o[3]]*o[5]*2;x,z=(o[0]-X0)*2,(o[2]-Z0)*2;dc.ellipse([x-r,z-r,x+r,z+r],fill=255)
b[...,2]=ndi.gaussian_filter(np.asarray(can.resize((W*S,D*S))).astype(float),4)
Image.fromarray(a.astype('u1')).save(O+'mask_a.png');Image.fromarray(b.astype('u1')).save(O+'mask_b.png')
ft=[];cut=0
for f in P['features']:
    q=np.array(f['xz'],float).reshape(-1,2);c=G.Point(q.mean(0)) if len(q)<3 else G.Polygon(q).centroid
    if f['layer']=='building' and (zoo.contains(c) or any(g.distance(c)<3 for k,g in foot.items())):cut+=1;continue
    if f['layer']=='water' and f['kind'] in('pond','water') and zoo.contains(c):continue
    if f['type']=='point' and (hard.contains(c) or (zoo.contains(c) and wa.buffer(.3).contains(c))):continue
    if f['kind']=='playground' and zoo.contains(c):continue
    ft.append(f)
print('old buildings replaced',cut)
for k,g in wet.items():
    for q in(g.geoms if hasattr(g,'geoms') else [g]):ft.append(dict(layer='water',kind='pond',name=k,type='polygon',y=wy[k],xz=[[round(x,2),round(z,2)] for x,z in shapely.simplify(q,.08).exterior.coords],holes=[[[round(x,2),round(z,2)] for x,z in h.coords] for h in q.interiors],in_2000='present'))
P['features']=ft
json.dump(P,open(O+'park.json','w'))
for p in places:p['y']=round(fy[p['id']]+.09,3)
for e in ex:e['y']=ey.get(e['id'],ey['wilson'])
json.dump(dict(buildings=places,exhibits=ex,gate=gate,wilson=dict(c=WC,y=ey['wilson']),walks=[[list(q) for q in w] for w in WK]+[[[round(x,2),round(z,2)] for x,z in list(ring.coords)[::12]]],water=wy),open(O+'places.json','w'),separators=(',',':'))
print({k:v for k,v in fy.items()})

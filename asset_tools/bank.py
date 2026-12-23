# Run after world.py: keeps the lawn below the pond's concrete rim so no grass pokes over the water.
import json,numpy as np,shapely
R='/home/user/park/assets/data/'
d=json.load(open(R+'park.json'));g=d['grid'];h=np.fromfile(R+'height.bin','float32').reshape(g['nz'],g['nx'])
f=[f for f in d['features'] if f['kind']=='lake'][0]
lake=shapely.Polygon(f['xz'],f['holes'])
X,Z=np.meshgrid(g['x0']+np.arange(g['nx'])*g['step'],g['z0']+np.arange(g['nz'])*g['step'])
pts=shapely.points(X,Z);out=shapely.distance(pts,lake)
dock=shapely.LineString([(31,187),(41.5,197)]).buffer(3.5)
cap=d['water']+.16+np.clip(out-1.6,0,None)*.45
m=(out>0)&(out<6)&~shapely.contains(dock,pts)
n=np.where(m,np.minimum(h,cap),h).astype('float32');print((n!=h).sum(),(h-n).max());n.tofile(R+'height.bin')
# trees near the shore follow the ground down
i=lambda x,z:n[int(round((z-g['z0'])/g['step'])),int(round((x-g['x0'])/g['step']))]
o=lambda x,z:h[int(round((z-g['z0'])/g['step'])),int(round((x-g['x0'])/g['step']))]
for t in d['trees']:
    if len(t)==6:
        k=float(o(t[0],t[2])-i(t[0],t[2]))
        if k>0:t[1]=round(t[1]-k,3)
json.dump(d,open(R+'park.json','w'),separators=(',',':'))

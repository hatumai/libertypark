import json,shapely,shapely.geometry as G,math,collections
from PIL import Image,ImageDraw
la0,lo0=40.7457,-111.8743;kx=111320*math.cos(math.radians(la0));ky=111035
S=2.0;W,H=520,920;ox,oy=250,460
im=Image.new('RGB',(int(W*S),int(H*S)),(150,190,120));d=ImageDraw.Draw(im)
T=lambda c:[(((x-lo0)*kx+ox)*S,(-(y-la0)*ky+oy)*S) for x,y,*_ in c]
F=lambda t:json.load(open(f'/home/user/dl/ov/{t}.geojson'))['features']
def poly(g,c):
    for p in getattr(g,'geoms',[g]):
        if p.geom_type=='Polygon':
            d.polygon(T(p.exterior.coords),fill=c)
            for h in p.interiors:d.polygon(T(h.coords),fill=(150,190,120))
for f in F('land_use'):
    p=f['properties'];g=G.shape(f['geometry'])
    c={'pitch':(200,150,90),'playground':(230,200,120),'garden':(90,150,70),'pedestrian':(210,210,200),'zoo':(130,170,150)}.get(p['class'])
    if c: poly(g,c)
for f in F('water'): poly(G.shape(f['geometry']),(80,130,200))
for f in F('building'): poly(G.shape(f['geometry']),(170,70,60))
for f in F('segment'):
    g=G.shape(f['geometry']);p=f['properties'];
    c,w={'footway':((235,235,235),4),'path':((190,150,100),4),'unclassified':((90,90,90),14),'cycleway':((60,60,160),5),'service':((120,120,120),8)}.get(p['class'],((60,60,60),14))
    d.line(T(g.coords),fill=c,width=w)
sp=collections.Counter()
for f in F('land'):
    p=f['properties']
    if p['class']=='tree':
        x,y=T([f['geometry']['coordinates']])[0];d.ellipse((x-5,y-5,x+5,y+5),fill=(20,90,30))
        for k,v in p.get('source_tags') or []: sp[(k,v)]+=1
for f in F('infrastructure'):
    p=f['properties'];g=G.shape(f['geometry'])
    if p['class'] in('bench','street_lamp') and g.geom_type=='Point':
        x,y=T(g.coords)[0];d.rectangle((x-2,y-2,x+2,y+2),fill=(255,0,0) if p['class']=='bench' else (255,255,0))
print(sp.most_common(25))
for i in range(-200,300,100):d.text(((i+ox)*S,2),str(i),fill=(0,0,0))
for i in range(-400,500,100):d.text((2,(i+oy)*S),str(i),fill=(0,0,0))
im.save('/home/user/dl/map.png')

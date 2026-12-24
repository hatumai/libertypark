import sys;sys.path.insert(0,'/home/user/tools')
import json,os,numpy as np
from mhp import pack,A
from gltfw import G
from PIL import Image,ImageFilter,ImageDraw
OUT='/home/user/park/assets/humans/';T=A+'textures/'
RIG=json.load(open('/home/user/src/mpfb2/src/mpfb/data/rigs/standard/rig.cmu_mb.json'));RIG=RIG.get('bones',RIG)
WT=json.load(open('/home/user/src/mpfb2/src/mpfb/data/rigs/standard/weights.cmu_mb.json'))['weights']
bm,ba=pack('base.pack');tm,ta=pack('targets.pack')
BP=ba['positions'].reshape(-1,3).astype('f8')
cat=json.load(open(A+'catalog.json'));CAT={k:{o['id']:o for o in cat[k]} for k in('outfits','hair','shoes','skins','eyebrows','eyes','hats')}
# joint cubes from base.obj groups
grp={};cur=None
for l in open('/home/user/src/mpfb2/src/mpfb/data/3dobjs/base.obj') if os.path.exists('/home/user/src/mpfb2/src/mpfb/data/3dobjs/base.obj') else []:
    if l.startswith('g '):cur=l.split()[1]
    elif l.startswith('f ') and cur and cur.startswith('joint'):
        grp.setdefault(cur,set()).update(int(x.split('/')[0])-1 for x in l.split()[1:])
order=[];
def add(b):
    if b in order:return
    p=RIG[b]['parent']
    if p:add(p)
    order.append(b)
for b in RIG:add(b)
BI={b:i for i,b in enumerate(order)}
W=np.zeros((len(BP),len(order)))
for b,l in WT.items():
    for v,w in l:W[int(v),BI[b]]=w
W/=np.maximum(W.sum(1,keepdims=True),1e-9)
def lin(c):return tuple((x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4) if i<3 else x for i,x in enumerate(c))
def tgt(name,w,P):
    o,n,s=tm['targets'][name];sl=slice(o,o+n)
    f=lambda a:np.cumsum(ta[a+'lo'][sl].astype(np.int64)+256*ta[a+'hi'][sl].astype(np.int64)).astype(np.uint16).astype(np.int16)*s
    i=ta['idx'][sl].astype(int)
    if tm.get('format')==2:i=np.cumsum(i)
    P[i]+=w*np.stack([f('x'),f('y'),f('z')],1)
def tri(x):return dict(min=max(0,1-2*x),average=1-abs(2*x-1),max=max(0,2*x-1))
def body(sex,age,race,muscle=.5,weight=.5,height=.5,extra={}):
    P=BP.copy()
    ages={'child':dict(child=1),'teen':dict(child=.35,young=.65),'young':dict(young=1),'mid':dict(young=.5,old=.5),'old':dict(old=1)}[age]
    for a,aw in ages.items():
        for r,rw in race.items():tgt(f'macrodetails/{r}-{sex}-{a}',aw*rw,P)
        for mk,mw in tri(muscle).items():
            for wk,ww in tri(weight).items():
                q=aw*mw*ww
                if q<=0:continue
                tgt(f'macrodetails/universal-{sex}-{a}-{mk}muscle-{wk}weight',q,P)
                h='maxheight' if height>.5 else 'minheight'
                tgt(f'macrodetails/height/{sex}-{a}-{mk}muscle-{wk}weight-{h}',q*abs(2*height-1),P)
    for k,v in extra.items():tgt(k,v,P)
    return P
def fit(meta,a,P):
    r=a['refs'].reshape(-1,3).astype(int);w=a['weights'].reshape(-1,3);o=a['offsets'].reshape(-1,3)
    s=[abs(P[v1][i]-P[v2][i])/d for i,(v1,v2,d) in enumerate(meta['scale'])]
    V=(P[r]*w[...,None]).sum(1)+o*np.array(s)
    ww=np.maximum(w,0);SW=(W[r]*ww[...,None]).sum(1);SW/=np.maximum(SW.sum(1,keepdims=True),1e-9)
    return V,SW
def quads(a):
    return a['faceVerts'].reshape(-1,4).astype(int),a['faceUVs'].reshape(-1,4).astype(int),a['uvs'].reshape(-1,2)
def normals(V,F):
    n=np.zeros_like(V);t=np.concatenate([F[:,[0,1,2]],F[:,[0,2,3]]])
    fn=np.cross(V[t[:,1]]-V[t[:,0]],V[t[:,2]]-V[t[:,0]])
    for k in range(3):np.add.at(n,t[:,k],fn)
    return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-12)
def prim(g,V,SW,F,FU,UV,mat,N=None):
    if N is None:N=normals(V,F)
    key=F.astype(np.int64)*100000+FU;u,inv=np.unique(key,return_inverse=True);inv=inv.reshape(F.shape)
    vi=(u//100000).astype(int);ui=(u%100000).astype(int)
    idx=np.concatenate([inv[:,[0,1,2]],inv[:,[0,2,3]]]);
    idx=idx[(idx[:,0]!=idx[:,1])&(idx[:,1]!=idx[:,2])&(idx[:,0]!=idx[:,2])]
    w=SW[vi];o=np.argsort(-w,1)[:,:4];ww=np.take_along_axis(w,o,1);ww/=np.maximum(ww.sum(1,keepdims=True),1e-9)
    uv=UV[ui].copy();uv[:,1]=1-uv[:,1]
    at=dict(POSITION=g.acc(V[vi].astype('f4'),'VEC3',mm=True,target=34962),NORMAL=g.acc(N[vi].astype('f4'),'VEC3',target=34962),TEXCOORD_0=g.acc(uv.astype('f4'),'VEC2',target=34962),JOINTS_0=g.acc(o.astype('u2'),'VEC4',target=34962),WEIGHTS_0=g.acc(ww.astype('f4'),'VEC4',target=34962))
    return dict(attributes=at,indices=g.acc(idx.astype('u4').ravel(),'SCALAR',target=34963),material=mat)
def tube(path,r0,r1,n=5):
    path=np.array(path);k=len(path);V=[];F=[]
    for i,p in enumerate(path):
        d=path[min(i+1,k-1)]-path[max(i-1,0)];d/=np.linalg.norm(d)+1e-9
        a=np.cross(d,[.3,.2,1]);a/=np.linalg.norm(a)+1e-9;b=np.cross(d,a);r=r0+(r1-r0)*i/(k-1)
        for j in range(n):t=2*np.pi*j/n;V.append(p+r*(a*np.cos(t)+b*np.sin(t)))
    for i in range(k-1):
        for j in range(n):F.append([i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j])
    return np.array(V),np.array(F)
def rev(prof,n=20,sx=1,sz=1,arc=(0,2*np.pi)):
    V=[];F=[];m=n+1
    for r,y in prof:
        for j in range(m):t=arc[0]+(arc[1]-arc[0])*j/n;V.append([np.sin(t)*r*sx,y,np.cos(t)*r*sz])
    for i in range(len(prof)-1):
        for j in range(n):F.append([i*m+j,i*m+j+1,(i+1)*m+j+1,(i+1)*m+j])
    return np.array(V,float),np.array(F)
# ---------- fabric textures
rng=np.random.default_rng(7)
def lum(p,size=1024):
    im=Image.open(p).convert('L').resize((size,size),Image.LANCZOS);return np.asarray(im).astype('f4')/255
PAL=dict(sun=[(250,210,60),(240,110,40),(200,40,90),(110,40,140),(40,90,190)],rasta=[(200,35,40),(245,200,50),(40,140,60),(25,30,25)],ocean=[(240,250,250),(90,200,220),(30,110,190),(60,50,140)],berry=[(250,240,245),(240,130,180),(170,60,160),(70,50,140)],earth=[(235,215,170),(200,130,60),(130,70,40),(70,90,60)],lime=[(250,245,170),(150,210,70),(40,150,110),(30,80,130)])
def spiral(size,centers,pal,seed=0):
    y,x=np.mgrid[0:size,0:size].astype('f4')/size
    d=np.stack([(x-a)**2+(y-b)**2 for a,b in centers]);k=d.argmin(0);cx=np.array([c[0] for c in centers])[k];cy=np.array([c[1] for c in centers])[k]
    r=np.sqrt(d.min(0));th=np.arctan2(y-cy,x-cx)
    nz=np.asarray(Image.fromarray((np.random.default_rng(seed).random((48,48))*255).astype('u1')).resize((size,size),Image.BICUBIC)).astype('f4')/255
    P=np.array(PAL[pal],'f4');n=len(P)
    t=(th/(2*np.pi)*n*1+r*26+nz*.9)%n;i=t.astype(int)%n;f=t-np.floor(t);f=np.clip((f-.35)/.3,0,1)[...,None]
    c=P[i]*(1-f)+P[(i+1)%n]*f
    w=np.clip((np.abs(np.sin(th*9+r*40+nz*5))-.93)/.07,0,1)[...,None]*.6
    return c*(1-w)+250*w
def plain(size,c):return np.ones((size,size,3),'f4')*np.array(c,'f4')
def graphic(size,c,center,ink,kind,s=.2):
    im=Image.fromarray(plain(size,c).astype('u1'));d=ImageDraw.Draw(im);cx,cy=center[0]*size,center[1]*size;R=s*size/2
    if kind=='sun':
        for i in range(16):
            a=i*np.pi/8;d.line([(cx+R*.55*np.cos(a),cy+R*.55*np.sin(a)),(cx+R*np.cos(a),cy+R*np.sin(a))],fill=ink,width=6)
        d.ellipse([cx-R*.45,cy-R*.45,cx+R*.45,cy+R*.45],fill=ink)
    if kind=='peace':
        d.ellipse([cx-R,cy-R,cx+R,cy+R],outline=ink,width=13);d.line([(cx,cy-R),(cx,cy+R)],fill=ink,width=13)
        for q in(-1,1):d.line([(cx,cy),(cx+q*R*.7,cy+R*.7)],fill=ink,width=13)
    if kind=='bars':
        for i in range(-3,4):h=R*(1-abs(i)/5)*(.6 if i%2 else 1);d.rectangle([cx+i*24-8,cy-h,cx+i*24+8,cy+h],fill=ink)
    if kind=='star':d.polygon([(cx+R*(1 if i%2==0 else .42)*np.sin(i*np.pi/5),cy-R*(1 if i%2==0 else .42)*np.cos(i*np.pi/5)) for i in range(10)],fill=ink)
    if kind=='number':
        for x in(-1,1):d.rectangle([cx+x*R*.5-16,cy-R,cx+x*R*.5+16,cy+R],fill=ink)
    return np.asarray(im).astype('f4')
def stripes(size,c1,c2,k=26):
    y=np.mgrid[0:size,0:size][0]/size;m=((y*k)%1<.5)[...,None];return np.where(m,np.array(c1,'f4'),np.array(c2,'f4'))
PANEL={'male_casualsuit04':([(.165,.2),(.555,.2),(.85,.12),(.85,.27)],(.555,.17)),'male_casualsuit06':([(.24,.2),(.62,.2)],(.555,.17)),'male_casualsuit02':([(.165,.2),(.555,.2)],(.555,.17)),'female_casualsuit01':([(.25,.2),(.74,.2),(.86,.62),(.86,.78)],(.74,.2)),'female_casualsuit02':([(.25,.2),(.74,.2),(.86,.62),(.86,.78)],(.74,.2)),'female_sportsuit01':([(.25,.2),(.74,.2),(.86,.62),(.86,.78)],(.74,.2))}
def jeansmask(out):
    if out=='male_casualsuit06':return lambda u,v:v>.415
    if out.startswith('male'):return lambda u,v:(v>.4)&(u<.76)
    return lambda u,v:(v>.43)&(u<.745)
def cloth(out,spec,tag):
    """write texture for part; returns file name"""
    fn=f'tex/{out}_{tag}.jpg'
    if os.path.exists(OUT+fn):return fn
    d=CAT['outfits'][out]['material'];L=lum(T+(d.get('solid') or d.get('dye') or d['diffuse']));L=L/max(np.percentile(L[L>.05],70),.2);S=1024
    cs,fc=PANEL.get(out,([(.25,.25),(.75,.25),(.25,.75),(.75,.75)],(.5,.25)));k=spec[0]
    if k=='orig':c=np.asarray(Image.open(T+d['diffuse']).convert('RGB').resize((S,S),Image.LANCZOS)).astype('f4');L=np.ones_like(L)*(spec[1] if len(spec)>1 else 1)
    elif k=='jeans':
        c=np.asarray(Image.open(T+d['diffuse']).convert('RGB').resize((S,S),Image.LANCZOS)).astype('f4');g=c.mean(2,keepdims=True);m=np.array(spec[1],'f4');c=g*m if len(spec)<3 else c*m;L=np.ones_like(L)
    elif k=='dye':c=spiral(S,cs,spec[1],hash(tag)%99)
    elif k=='plain':c=plain(S,spec[1])
    elif k=='stripe':c=stripes(S,spec[1],spec[2])
    elif k=='floral':
        c=plain(S,spec[1]);im=Image.fromarray(c.astype('u1'));dr=ImageDraw.Draw(im);r=np.random.default_rng(5)
        for i in range(900):
            x,y=r.random(2)*S;q=r.uniform(5,11);col=spec[2][i%len(spec[2])]
            for a in range(5):dr.ellipse([x+q*np.cos(a*1.257)-q*.6,y+q*np.sin(a*1.257)-q*.6,x+q*np.cos(a*1.257)+q*.6,y+q*np.sin(a*1.257)+q*.6],fill=col)
            dr.ellipse([x-q*.4,y-q*.4,x+q*.4,y+q*.4],fill=(250,230,120))
        c=np.asarray(im).astype('f4')
    else:c=graphic(S,spec[1],fc,spec[2],k)
    Image.fromarray(np.clip(c*np.clip(L,.25,1.25)[...,None],0,255).astype('u1')).save(OUT+fn,quality=88);return fn
def cp(src,size=1024,q=88):
    n=os.path.splitext(src)[0]+('.png' if src.endswith('png') else '.jpg');p=OUT+'tex/'+n
    if not os.path.exists(p):
        im=Image.open(T+src);im=im.convert('RGBA' if src.endswith('png') else 'RGB')
        if max(im.size)>size:im=im.resize((size,size),Image.LANCZOS)
        im.save(p,quality=q) if not p.endswith('png') else im.save(p)
    return 'tex/'+n
def hairtex(h,col):
    m=CAT['hair'][h]['material'];fn=f'tex/hair_{h}_{"%02x%02x%02x"%tuple(col)}.png'
    if not os.path.exists(OUT+fn):
        d=np.asarray(Image.open(T+m['diffuse']).convert('RGBA').resize((1024,1024),Image.LANCZOS)).astype('f4');L=d[...,:3].mean(2);op=d[...,3]>128
        L=L/max(np.percentile(L[op],80),25);c=np.array(col,'f4')*np.clip(.35+.75*L,0,1.5)[...,None]
        Image.fromarray(np.dstack([np.clip(c,0,255),d[...,3]]).astype('u1')).save(OUT+fn)
    return fn
STR=dict(stick=1)
def build(name,sex,age='young',race=None,muscle=.5,weight=.5,height=.5,skin=None,eyes='brown',hair=None,haircol=(70,45,28),brow='eyebrow001',outfit=None,top=None,bottom=None,cut=None,shoes=None,shoecol=(1,1,1),extra={},hat=None,hatcol=(.2,.3,.6),glasses=None,dreads=None,beard=None,scale=1,tex_whole=None,coat=None,girth=None):
    race=race or dict(caucasian=1);P=body(sex,age,race,muscle,weight,height,extra)
    if girth:
        nk=P[list(grp[RIG['Neck']['head']['cube_name']])].mean(0)[1];lo=P[:,1].min();k=np.clip((nk+.6-P[:,1])/1.2,0,1)*np.clip((P[:,1]-lo)/((nk-lo)*.55),.35,1);P[:,0]*=1+(girth[0]-1)*k;P[:,2]*=1+(girth[1]-1)*k
    r0=max(race,key=race.get);skin=skin or f"{ {'child':'young','teen':'young','young':'young','mid':'middleage','old':'old'}[age]}_{r0}_{sex}"
    V0=P*.1;fl=[];g=G();prims=[]
    F=ba['faceVerts'].reshape(-1,4).astype(int);FU=ba['faceUVs'].reshape(-1,4).astype(int);UV=ba['uvs'].reshape(-1,2)
    dele=np.zeros(len(P),bool);fitted=[]
    J={b:P[list(grp[RIG[b]['head']['cube_name']])].mean(0)*.1 if RIG[b]['head'].get('cube_name') else None for b in order}
    J['Neck1']=(J['Neck']+J['Head'])/2
    knee=J['LeftLeg'][1];hip=J['LeftUpLeg'][1];waist=J['LowerBack'][1]
    cy=None
    if cut:cy=knee+(hip-knee)*cut   # shorts hem height
    if outfit:
        m,a=pack(f'proxies/outfit_{outfit}.pack');V,SW=fit(m,a,P);V*=.1;fv,fu,uv=quads(a)
        d=np.zeros(len(P),bool);d[a['deleteVerts']]=1
        jm=jeansmask(outfit)
        cu=uv[fu].mean(1);isb=jm(cu[:,0],1-cu[:,1]) if outfit in PANEL or outfit.startswith(('male_c','female_c')) else np.zeros(len(fv),bool)
        N=normals(V,fv)
        if cy:
            low=V[fv][...,1].min(1)<cy-.02;keepf=~(isb&low);d&=~((V0[:,1]<cy+.03))
            # flare the hem a little so shorts hang loose
            k=np.clip((hip-V[:,1])/(hip-cy+1e-6),0,1);bv=np.zeros(len(V),bool);bv[fv[isb].ravel()]=1
            V=V+np.where(bv[:,None],N*[1,0,1]*.012*k[:,None],0)
        else:keepf=np.ones(len(fv),bool)
        if top=='none':
            keepf&=isb;tv=V[fv[isb]][...,1].max();d&=V0[:,1]<tv-.035
        dele|=d
        nm=CAT['outfits'][outfit]['material'].get('normal');nm=cp(nm) if nm else None
        for part,sel,spec in(('top',~isb,top),('bottom',isb,bottom)):
            s=sel&keepf
            if not s.any():continue
            spec=spec or ('orig',);tag=part+'_'+''.join(str(x) for x in spec).replace(' ','').replace('(','').replace(')','').replace(',','_').replace("'",'').replace('[','').replace(']','')[:60]
            fitted.append((V,SW,fv[s],fu[s],uv,dict(name=part,tex=cloth(outfit,spec,tag),normal=nm,rough=.92,ds=True),N))
    if coat:fitted+=coatmesh(V0,V if outfit else V0,SW if outfit else W,J,coat)
    if shoes:
        m,a=pack(f'proxies/shoes_{shoes}.pack');V,SW=fit(m,a,P);V*=.1;fv,fu,uv=quads(a);dele[a['deleteVerts']]=1
        fitted.append((V,SW,fv,fu,uv,dict(name='shoes',tex=cp(CAT['shoes'][shoes]['material']['diffuse'],512),color=(*shoecol,1),rough=.7),None))
    if hair:
        m,a=pack(f'proxies/hair_{hair}.pack');V,SW=fit(m,a,P);V*=.1;fv,fu,uv=quads(a)
        fitted.append((V,SW,fv,fu,uv,dict(name='hair',tex=hairtex(hair,haircol),rough=.6,mask=.35,ds=True),None))
    m,a=pack(f'proxies/eyebrows_{brow}.pack');V,SW=fit(m,a,P);fv,fu,uv=quads(a);fitted.append((V*.1,SW,fv,fu,uv,dict(name='brows',tex=cp(CAT['eyebrows'][brow]['material']['diffuse'],256),mask=.4,ds=True),None))
    m,a=pack('proxies/eyes_low-poly.pack');V,SW=fit(m,a,P);fv,fu,uv=quads(a);fitted.append((V*.1,SW,fv,fu,uv,dict(name='eyes',tex=cp(f'eyes_{eyes}.png',256),rough=.15),None))
    keep=~dele[F].any(1);
    skint=cp(CAT['skins'][skin]['material']['diffuse'],1024,90)
    if beard:
        fn=f'tex/{skin}_beard{beard[0]}.jpg'
        fitted.append(beardmesh(P,V0,F,beard));
    fitted.insert(0,(V0,W,F[keep],FU[keep],UV,dict(name='skin',tex=skint,rough=.62),normals(V0,F[:13378])))
    # rigid head items
    H=np.zeros((1,len(order)));H[0,BI['Head']]=1
    hd=V0[:13380][W[:13380,BI['Head']]>.8];topy=hd[:,1].max();cz=(hd[:,2].max()+hd[:,2].min())/2;hw=(hd[:,0].max()-hd[:,0].min())/2;hl=(hd[:,2].max()-hd[:,2].min())/2;eyey=J_eye(V0)
    def rigid(V,F,**k):fitted.append((V,np.repeat(H,len(V),0),F,np.zeros_like(F),np.zeros((1,2)),dict(ds=True,**k),None))
    if hat:
        brow_y=eyey+.045;h=topy-brow_y+.025
        dome=[(1.0,0),(1.02,h*.3),(.96,h*.6),(.75,h*.86),(.4,h*.98),(.001,h)]
        o=np.array([0,brow_y,cz])
        if hat in('cap','capback'):
            V,Fq=rev(dome,18,hw*1.1,hl*1.06);rigid(V+o,Fq,name='hat',color=(*hatcol,1))
            bv=[];bf=[];sg=1 if hat=='cap' else -1
            for i in range(9):
                t=(i/8-.5)*2.0
                for e in(0,1):bv.append([np.sin(t)*hw*1.1,-.012*e*(1+abs(t)),sg*(np.cos(t)*hl*1.06+e*.075*np.cos(t*.9))])
            for i in range(8):bf.append([2*i,2*i+1,2*i+3,2*i+2])
            rigid(np.array(bv)+o,np.array(bf),name='brim',color=(*[c*.8 for c in hatcol],1))
        elif hat=='beanie':
            V,Fq=rev([(1.02,-.02),(1.05,.02)]+[(r*1.04,y+.015) for r,y in dome[1:]],18,hw*1.1,hl*1.07);rigid(V+o,Fq,name='hat',color=(*hatcol,1))
        elif hat=='straw':
            V,Fq=rev([(1.95,-.012),(1.6,.0),(1.06,.004),(1.02,h*.55),(.9,h*.95),(.6,h*1.02),(.001,h*.98)],24,hw*1.1,hl*1.06);rigid(V+o,Fq,name='hat',color=(.82,.68,.42,1))
        elif hat=='bandana':
            V,Fq=rev([(1.0,-.02),(1.0,.035)],20,hw*1.09,hl*1.05);rigid(V+o,Fq,name='hat',color=(*hatcol,1))
        elif hat=='helmet':
            V,Fq=rev([(1.05,-.0),(1.16,.02),(1.14,h*.45),(.98,h*.85),(.6,h*1.12),(.001,h*1.18)],20,hw*1.12,hl*1.12);rigid(V+o,Fq,name='hat',color=(*hatcol,1),rough=.3)
    if glasses:
        for s in(-1,1):
            V,Fq=rev([(.001,.0),(.027,.0)],14,1.0,.75);V=V[:,[0,2,1]];V+=[s*.033,eyey,hd[:,2].max()-.028 if False else cz+hl*.93]
            rigid(V,Fq,name='lens',color=(*glasses,1),rough=.1)
            V,Fq=tube([[s*.058,eyey+.006,cz+hl*.9],[s*hw*1.02,eyey+.006,cz+hl*.4],[s*hw*1.0,eyey,cz-.01]],.0025,.0025,4);rigid(V,Fq,name='frame',color=(.05,.05,.05,1))
        V,Fq=tube([[-.012,eyey+.006,cz+hl*.97],[.012,eyey+.006,cz+hl*.97]],.0025,.0025,4);rigid(V,Fq,name='frame',color=(.05,.05,.05,1))
    if dreads:
        r=np.random.default_rng(len(name));ln=dreads[0];Vs=[];Fs=[];SWs=[];o=0;
        scalp=np.where((W[:13380,BI['Head']]>.9)&(V0[:13380,1]>eyey+.02)&((V0[:13380,2]<cz+hl*.30)|(V0[:13380,1]>eyey+.095)))[0]
        nn=normals(V0,F[:13378])
        for i in r.choice(scalp,130):
            p=V0[i].copy();n=nn[i];L=ln*r.uniform(.75,1.1);out=p-np.array([0,eyey,cz-.01]);out[1]=0;out/=np.linalg.norm(out)+1e-6
            out[2]=min(out[2],-.1)*1.0 if abs(out[0])<.5 else min(out[2],.1);out/=np.linalg.norm(out)
            pts=[p-n*.004,p+n*.018]
            q=p+n*.018
            rad=np.array([hw*1.16,0,hl*1.1])
            for k in range(1,7):
                q=q+np.array([0,-L/6,0])*min(1,.12+k*.22)+out*.034*(k<4)+r.normal(0,.004,3)
                e=np.hypot(q[0]/rad[0],(q[2]-cz)/rad[2])
                if e<1.02 and q[1]>J['Neck'][1]:q[0]*=1.03/e;q[2]=cz+(q[2]-cz)*1.03/e
                pts.append(q.copy())
            V,Fq=tube(pts,.0085,.0055,5);Vs.append(V);Fs.append(Fq+o);o+=len(V)
        V=np.concatenate(Vs);S=np.zeros((len(V),len(order)));t=np.clip((V[:,1]-J['Neck'][1])/.1,0,1);S[:,BI['Head']]=t;S[:,BI['Spine1']]=1-t
        F2=np.concatenate(Fs);fitted.append((V,S,F2,np.zeros_like(F2),np.zeros((1,2)),dict(name='dreads',color=(*dreads[1],1),rough=.95),None))
    # place on ground
    miny=min(f[0][np.unique(f[2])][:,1].min() for f in fitted)
    off=np.array([0,-miny,0])
    for V,SW,fv,fu,uv,mt,N in fitted:
        prims.append(prim(g,(V+off)*scale,SW,fv,fu,uv,g.mat(**(dict(mt,color=lin(mt['color'])) if 'color' in mt else mt)),N))
    g.j['meshes'].append(dict(name=name,primitives=prims))
    ibm=[];jn=[]
    for b in order:
        p=RIG[b]['parent'];h=(J[b]+off)*scale;t=h-((J[p]+off)*scale if p else 0)
        g.j['nodes'].append(dict(name=b,translation=[float(x) for x in t]));jn.append(len(g.j['nodes'])-1)
        if p:g.j['nodes'][BI[p]].setdefault('children',[]).append(jn[-1])
        M=np.eye(4,dtype='f4');M[3,:3]=-h;ibm.append(M)
    g.j['skins']=[dict(joints=jn,skeleton=0,inverseBindMatrices=g.acc(np.array(ibm,'f4'),'MAT4'))]
    g.j['nodes'].append(dict(name='Mesh',mesh=0,skin=0));mi=len(g.j['nodes'])-1
    g.j['nodes'].append(dict(name='Rig',children=[0]));g.j['scenes'][0]['nodes']=[mi,mi+1]
    g.save(OUT+name+'.glb');Hh=(topy-miny)*scale
    print(name,'h=%.2f'%Hh,'tris',sum(g.j['accessors'][p['indices']]['count']//3 for p in prims),flush=True)
    return {b:((J[b]+off)*scale).tolist() for b in order},Hh
def J_eye(V0):
    m,a=pack('proxies/eyes_low-poly.pack');r=np.unique(a['refs']).astype(int);return V0[r][:,1].mean()
def beardmesh(P,V0,F,beard):
    # shell over jaw and upper lip region, pushed out along normals
    col,L=beard;N=normals(V0,F[:13378]);hd=W[:13380,BI['Head']]>.55;vv=V0[:13380]
    ey=J_eye(V0);zf=vv[hd][:,2].max();chin=vv[hd&(vv[:,2]>zf-.05)][:,1].min()
    mouth=chin+(ey-chin)*.42;w=.062
    y=V0[:,1];x=np.abs(V0[:,0]);z=V0[:,2]
    ok=(y<mouth+.02+np.clip(x-.028,0,1)*1.1)&(y>chin-.03)&(z>zf-.135)&(np.arange(len(V0))<13380)&(np.r_[W[:,BI['Head']]]>.4)
    lip=(np.abs(y-mouth)<.0095)&(x<.024);ok&=~lip
    Fk=F[ok[F].all(1)&(F.max(1)<13380)]
    e=np.clip((mouth+.02-y)/.05,0,1)*np.clip((.075-x)/.03,.3,1)
    V=V0+N*(.0035+e[:,None]*L)+np.array([0,-1,.2])*(e*L*.7)[:,None]
    return (V,W,Fk,np.zeros_like(Fk),np.zeros((1,2)),dict(name='beard',color=(*col,1),rough=1.0,ds=True),None)

def coatmesh(V0,OV,OS,J,col):
    """long coat from the waist to the shins, open in front, with a belt and a turned-up collar"""
    arm=[BI[b] for b in order if 'Arm' in b or 'Hand' in b or 'Thumb' in b or 'Finger' in b or b in('LeftShoulder','RightShoulder')]
    leg=[BI[b] for b in order if 'Leg' in b or 'Foot' in b or 'Toe' in b]
    ok=OS[:,arm].sum(1)<.12;T=OV[ok];waist=J['LowerBack'][1]+.06;hem=J['LeftLeg'][1]-.20;crotch=J['LeftUpLeg'][1]-.06
    n=48;ys=np.concatenate([[waist],np.linspace(waist-.03,hem,13)]);gap=.16;base=None;V=[];S=[]
    def ring(y,band=.035):
        q=T[abs(T[:,1]-y)<band];cz=(q[:,2].max()+q[:,2].min())/2;a=np.arctan2(q[:,0],q[:,2]-cz);r=np.hypot(q[:,0],q[:,2]-cz)
        t=np.linspace(-np.pi,np.pi,73)[:-1];R=np.array([r[abs((a-x+np.pi)%(2*np.pi)-np.pi)<.2].max(initial=0) for x in t]);R=np.where(R==0,np.median(R[R>0]),R)
        return t,ndi_g(R),cz
    from scipy.ndimage import gaussian_filter1d
    ndi_g=lambda r:gaussian_filter1d(r,1.5,mode='wrap')
    prev=None
    for k,y in enumerate(ys):
        d=(waist-y)/(waist-hem);t,R,cz=ring(max(y,crotch))
        if prev is None:cz0=cz
        R=R+.014+.085*d**.9
        if prev is not None:R=np.maximum(R,prev)
        prev=R;g=gap+.22*d
        for j in range(n+1):
            a=g+(2*np.pi-2*g)*j/n;r=np.interp((a+np.pi)%(2*np.pi)-np.pi,t,R,period=2*np.pi)*(1+.035*d*np.sin(a*9+1))
            x=np.sin(a)*r;z=cz0+np.cos(a)*r*(1-.10*d);V.append([x,y,z])
            w=np.zeros(len(order));l=np.clip((d-.08)*1.1,0,.62)*(1 if np.cos(a)>-.2 else .85);sd=np.clip(.5+x/.16,0,1);sd=sd*sd*(3-2*sd)
            w[BI['LeftUpLeg']]=l*sd;w[BI['RightUpLeg']]=l*(1-sd);w[BI['Hips']]=1-l
            if d<.08:w*=.6;w[BI['LowerBack']]+=.4
            S.append(w)
    m=n+1;F=[[i*m+j,(i+1)*m+j,(i+1)*m+j+1,i*m+j+1] for i in range(len(ys)-1) for j in range(n)]
    out=[(np.array(V),np.array(S),np.array(F))]
    # belt
    t,R,cz=ring(waist-.01);bV=[];bF=[]
    for y,e in((waist+.028,.016),(waist+.026,.026),(waist-.026,.028),(waist-.028,.016)):
        for j in range(n+1):a=2*np.pi*j/n;r=np.interp((a+np.pi)%(2*np.pi)-np.pi,t,R,period=2*np.pi)+e+.004;bV.append([np.sin(a)*r,y,cz+np.cos(a)*r])
    bF=[[i*m+j,(i+1)*m+j,(i+1)*m+j+1,i*m+j+1] for i in range(3) for j in range(n)];w=np.zeros((len(bV),len(order)));w[:,BI['Hips']]=.5;w[:,BI['LowerBack']]=.5
    out.append((np.array(bV),w,np.array(bF)))
    # collar, up at the back and falling to points in front
    nk=J['Neck'];cV=[];q=24
    for i,(rr,dy) in enumerate(((.082,-.03),(.080,.055),(.094,.058),(.112,-.012))):
        for j in range(q+1):
            a=.55+(2*np.pi-1.1)*j/q;f=max(np.cos(a),0);cV.append([np.sin(a)*rr*1.05,nk[1]+.02+dy*(1-.35*f)-.05*f*(i==3)-.035*f,nk[2]+.012+np.cos(a)*rr*(1.0+.12*f)])
    cF=[[i*(q+1)+j,(i+1)*(q+1)+j,(i+1)*(q+1)+j+1,i*(q+1)+j+1] for i in range(3) for j in range(q)];w=np.zeros((len(cV),len(order)));w[:,BI['Spine1']]=.7;w[:,BI['Neck']]=.3
    out.append((np.array(cV),w,np.array(cF)))
    sh=[1,.55,1.15]
    return [(v,s_,f,np.zeros_like(f),np.zeros((1,2)),dict(name='coat',color=(*[c*k for c in col],1),rough=.72,ds=True),None) for (v,s_,f),k in zip(out,sh)]

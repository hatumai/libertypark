import json,numpy as np,sys;sys.path.insert(0,'/home/user/tools')
from gltfw import G
from PIL import Image
from scipy.sparse.csgraph import connected_components
from scipy.sparse import coo_matrix
D=json.load(open('/home/user/dl/trees.json'));O='/home/user/park/assets/trees/'
HT=dict(cottonwoodA=24,cottonwoodB=27,planeA=17,planeB=19,planeC=13,small=8.5,pineA=17,pineB=13,bush=1.6);rep={}
for n,h in HT.items():
    d=D[n+'_0'];bp=np.array(d['b']['p']).reshape(-1,3);bn=np.array(d['b']['n']).reshape(-1,3);bu=np.array(d['b']['u']).reshape(-1,2);bi=np.array(d['b']['i']).reshape(-1,3)
    lp=np.array(d['l']['p']).reshape(-1,3);lu=np.array(d['l']['u']).reshape(-1,2);li=np.array(d['l']['i']).reshape(-1,3)
    s=h/max(np.percentile(lp[:,1],99.5),1);bp=bp*s;lp=lp*s
    N=len(bp);c,lab=connected_components(coo_matrix((np.ones(len(bi)*2),(np.r_[bi[:,0],bi[:,1]],np.r_[bi[:,1],bi[:,2]])),(N,N)),directed=False)
    cnt=np.bincount(lab[bi[:,0]],minlength=c);
    ext=np.array([np.ptp(bp[lab==k],axis=0).max() if cnt[k] else 0 for k in range(c)]);o=np.argsort(-ext)
    ctr=lp.mean(0);rad=np.percentile(np.linalg.norm((lp-ctr)*[1,1,1],axis=1),92)
    q=lp.reshape(-1,4,3);uq=lu.reshape(-1,4,2);rng=np.random.default_rng(3)
    def leafmesh(q,uq):
        V=q.reshape(-1,3);cc=np.repeat(q.mean(1),4,0);nn=(cc-ctr)/rad;dep=np.clip(np.linalg.norm(nn,axis=1),0,1.1)
        nr=nn/np.maximum(np.linalg.norm(nn,axis=1,keepdims=True),1e-6)*.75+[0,.45,0]+(V-cc)*.12;nr/=np.linalg.norm(nr,axis=1,keepdims=True)
        up=np.clip((V[:,1]-ctr[1])/rad,-1,1)
        ao=np.clip(.30+.62*dep**1.6+.14*up,.22,1);r=np.repeat(rng.random(len(q)),4);wt=1-uq.reshape(-1,2)[:,1] if False else np.tile([1,0,0,1],len(q))
        col=np.stack([ao,wt.astype(float),r,np.ones(len(V))],1);k=np.arange(len(q))[:,None]*4;I=np.concatenate([k+[0,1,2],k+[0,2,3]])
        return V,nr,uq.reshape(-1,2),col,I
    g=G();mb=g.mat('bark_'+d['bark']);ml=g.mat('leaf_'+n,mask=.4,ds=True)
    pine='pine' in n
    for lod in(0,1):
        if lod==0:keep=np.isin(lab[bi[:,0]],o[:int(c*1.0)]);LQ,LU=q,uq
        else:
            keep=np.isin(lab[bi[:,0]],o[:(1+min(c-1,16 if not pine else 0))])
            m=len(q)//2;sel=np.sort(rng.choice(m,int(m*(.30 if not pine else .34)),replace=False))*2+rng.integers(0,2,int(m*(.30 if not pine else .34)))
            cc=q[sel].mean(1,keepdims=True);LQ=cc+(q[sel]-cc)*1.75;LU=uq[sel]
        prs=[]
        B=bi[keep];us,inv=np.unique(B,return_inverse=True);B=inv.reshape(-1,3)
        wb=np.clip(np.hypot(bp[us,0],bp[us,2])/rad,0,1)*.0
        for (V,NN,U,C,I),m in(((bp[us],bn[us],bu[us],np.stack([np.clip(.45+.5*np.hypot(bp[us,0]-0,bp[us,2])/rad+(bp[us,1]<ctr[1]-rad*.8)*.4,.35,1),wb,wb,wb+1],1)[:,[0,0,0,3]],B),mb),(leafmesh(LQ,LU),ml)):
            prs.append(dict(attributes=dict(POSITION=g.acc(V.astype('f4'),'VEC3',mm=True,target=34962),NORMAL=g.acc(NN.astype('f4'),'VEC3',target=34962),TEXCOORD_0=g.acc(np.stack([U[:,0],1-U[:,1]],1).astype('f4'),'VEC2',target=34962),COLOR_0=g.acc(C.astype('f4'),'VEC4',target=34962)),indices=g.acc(I.astype('u4').ravel(),'SCALAR',target=34963),material=m))
        g.j['meshes'].append(dict(name=f'LOD{lod}',primitives=prs));g.j['nodes'].append(dict(name=f'LOD{lod}',mesh=lod));g.j['scenes'][0]['nodes'].append(lod)
        rep[(n,lod)]=(len(B),len(LQ)*2)
    g.save(O+n+'.glb');print(n,'crown r %.1f'%rad,'trunk r %.2f'%np.hypot(bp[bp[:,1]<.5][:,0],bp[bp[:,1]<.5][:,2]).max(),rep[(n,0)],rep[(n,1)])
S='/home/user/dl/npm/ez-tree/package/src/lib/assets/'
# the leaf pictures are drawn by leaves.py
for b in('oak','pine','willow'):
    for k in('color','normal'):Image.open(S+f'bark/{b}_{k}_1k.jpg').convert('RGB').save(O+f'bark_{b}_{k}.jpg',quality=88)

import sys;sys.path.insert(0,'/home/user/tools')
import numpy as np
from skimage.measure import marching_cubes
from gltfw import G
from humans import lin
O='/home/user/park/assets/props/'
def sm(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def cap(P,a,b,r0,r1):
    a=np.array(a,float);b=np.array(b,float);d=b-a;t=np.clip(((P-a)@d)/(d@d+1e-9),0,1);return np.linalg.norm(P-a-t[...,None]*d,axis=-1)-(r0+(r1-r0)*t)
def ell(P,c,r):r=np.array(r,float);q=(P-np.array(c))/r;k=np.linalg.norm(q,axis=-1);return (k-1)*r.min()
def rbox(P,c,h,r):q=np.abs(P-np.array(c))-np.array(h)+r;return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-r
def mesh(f,lo,hi,res,colf):
    ax=[np.arange(l,h+res,res) for l,h in zip(lo,hi)];P=np.stack(np.meshgrid(*ax,indexing='ij'),-1);D=f(P)
    V,F,N,_=marching_cubes(D,0,spacing=(res,)*3);V=V+np.array(lo);F=F[:,::-1]
    e=res*.5;g=np.stack([f(V+np.eye(3)[i]*e)-f(V-np.eye(3)[i]*e) for i in range(3)],-1);g/=np.linalg.norm(g,axis=1,keepdims=True)+1e-9
    fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);
    if (fn*g[F[:,0]]).sum()<0:F=F[:,::-1]
    return V,g,F,np.clip(np.array(colf(V,g)),0,1)
def save(n,parts,rough=.85):
    g=G();m=g.mat('vc',rough=rough)
    for k,(V,N,F,C) in parts.items():
        c=np.where(C<=.04045,C/12.92,((C+.055)/1.055)**2.4);c=np.c_[c,np.ones(len(c))]
        g.j['meshes'].append(dict(name=k,primitives=[dict(attributes=dict(POSITION=g.acc(V.astype('f4'),'VEC3',mm=True,target=34962),NORMAL=g.acc(N.astype('f4'),'VEC3',target=34962),COLOR_0=g.acc(c.astype('f4'),'VEC4',target=34962)),indices=g.acc(F.astype('u4').ravel(),'SCALAR',target=34963),material=m)]));g.j['nodes'].append(dict(name=k,mesh=len(g.j['meshes'])-1));g.j['scenes'][0]['nodes'].append(len(g.j['nodes'])-1)
    g.save(O+n+'.glb');print(n,{k:len(v[2]) for k,v in parts.items()})
def U(P,parts,k):
    d=parts[0]
    for q in parts[1:]:d=sm(d,q,k)
    return d
sx=lambda P:np.concatenate([np.abs(P[...,:1]),P[...,1:]],-1)
def shade(V,base,belly,bl):# belly by normal/height
    return base
RUST=np.array([.56,.29,.13]);CRM=np.array([.90,.84,.74]);DK=np.array([.10,.07,.06])
def sqcol(V,g,eye,belly):
    c=np.tile(RUST,(len(V),1))*(0.9+.25*np.random.default_rng(0).random((len(V),1)));b=belly(V,g);c=c*(1-b[:,None])+CRM*b[:,None]
    e=np.linalg.norm(np.c_[np.abs(V[:,0]),V[:,1:]]-np.array(eye),axis=1);c[(e<.0105)&(e>.0068)]=CRM;c[e<=.0068]=DK;return c
def sq_sit(P):
    Q=sx(P);return U(P,[ell(P,(0,.055,-.005),(.034,.052,.040)),cap(P,(0,.09,.01),(0,.125,.028),.024,.021),cap(P,(0,.136,.035),(0,.132,.062),.021,.010),cap(Q,(.015,.15,.024),(.018,.170,.018),.006,.003),cap(Q,(.026,.03,.01),(.028,.010,.045),.020,.009),cap(Q,(.018,.09,.03),(.010,.095,.060),.008,.006),
      cap(P,(0,.02,-.045),(0,.07,-.085),.014,.026),cap(P,(0,.07,-.085),(0,.14,-.070),.027,.030),cap(P,(0,.14,-.070),(0,.180,-.098),.028,.012)],.012)
def sq_run(P):
    Q=sx(P);return U(P,[cap(P,(0,.055,-.05),(0,.062,.05),.030,.024),cap(P,(0,.075,.08),(0,.085,.10),.020,.021),cap(P,(0,.084,.105),(0,.076,.132),.018,.009),cap(Q,(.014,.10,.095),(.018,.120,.088),.006,.003),cap(Q,(.022,.04,-.05),(.026,.008,-.075),.017,.007),cap(Q,(.017,.045,.05),(.020,.008,.080),.010,.006),
      cap(P,(0,.06,-.08),(0,.075,-.14),.014,.026),cap(P,(0,.075,-.14),(0,.085,-.225),.026,.012)],.012)
save('squirrel',dict(sit=mesh(sq_sit,(-.07,-.01,-.13),(.07,.21,.09),.005,lambda V,g:sqcol(V,g,(.016,.143,.043),lambda V,g:((V[:,2]>.018)&(V[:,1]<.105)&(np.abs(V[:,0])<.02)).astype(float))),run=mesh(sq_run,(-.06,-.01,-.26),(.06,.14,.16),.005,lambda V,g:sqcol(V,g,(.0145,.090,.112),lambda V,g:((g[:,1]<-.45)&(V[:,1]<.05)).astype(float)))),.95)
def duck(P):
    return U(P,[ell(P,(0,.05,-.02),(.085,.062,.155)),cap(P,(0,.08,-.12),(0,.105,-.20),.040,.008),cap(P,(0,.08,.10),(0,.175,.135),.036,.028)],.03)
def duckh(P):return np.minimum(sm(duck(P),ell(P,(0,.195,.150),(.034,.036,.045)),.012),rbox(P,(0,.186,.208),(.016,.0055,.030),.005))
def dcol(m):
    def f(V,g):
        if m:body=np.array([.62,.60,.57]);head=np.array([.05,.30,.16]);br=np.array([.33,.18,.10])
        else:body=np.array([.50,.38,.25]);head=np.array([.52,.42,.30]);br=np.array([.46,.33,.21])
        c=np.tile(body,(len(V),1))*(.85+.3*np.random.default_rng(1).random((len(V),1)));c[(V[:,2]>.045)&(V[:,1]>.03)]=br;k=(V[:,1]>.125)&(V[:,2]>.08);c[k]=[.95,.95,.93] if m else br;c[(V[:,1]>.138)&(V[:,2]>.08)]=head;c[(V[:,2]>.186)]=[.85,.68,.15] if m else [.72,.45,.18];c[V[:,2]<-.13]=[.12,.12,.12] if m else body*.8
        e=np.linalg.norm(np.c_[np.abs(V[:,0]),V[:,1:]]-np.array((.03,.205,.165)),axis=1);c[e<.007]=.02;return c
    return f
bb=((-.11,-.03,-.23),(.11,.25,.25),.009)
save('duck',dict(drake=mesh(duckh,*bb,dcol(1)),hen=mesh(duckh,*bb,dcol(0))),.8)
def goose(P):return np.minimum(U(P,[ell(P,(0,.32,-.05),(.13,.12,.26)),cap(P,(0,.36,-.25),(0,.40,-.40),.06,.012),cap(P,(0,.36,.14),(0,.50,.22),.065,.035),cap(P,(0,.50,.22),(0,.70,.20),.034,.028),ell(P,(0,.725,.23),(.035,.036,.055)),cap(sx(P),(.05,.22,-.02),(.055,.02,-.01),.018,.010),cap(sx(P),(.055,.012,-.02),(.055,.012,.07),.012,.012)],.03),cap(P,(0,.72,.27),(0,.71,.33),.016,.010))
def gcol(V,g):
    c=np.tile([.42,.36,.29],(len(V),1))*(.85+.3*np.random.default_rng(1).random((len(V),1)));c[(V[:,2]>.05)&(V[:,1]>.25)]=[.72,.66,.58];c[(V[:,1]>.47)&(V[:,2]>.1)]=[.05,.05,.05];c[(V[:,1]>.68)&(V[:,1]<.735)&(V[:,2]>.19)&(V[:,2]<.262)&(np.abs(V[:,0])>.012)]=[.93,.92,.88];c[V[:,1]<.20]=[.10,.10,.10];c[(V[:,2]<-.20)&(V[:,1]<.34)]=[.92,.92,.9];return c
save('goose',dict(goose=mesh(goose,(-.18,-.01,-.44),(.18,.80,.37),.016,gcol)),.85)
def dogb(P):
    Q=sx(P);return U(P,[cap(P,(0,.50,-.24),(0,.50,.16),.105,.135),cap(P,(0,.56,.20),(0,.72,.33),.085,.068),ell(P,(0,.755,.37),(.075,.075,.09)),cap(P,(0,.735,.42),(0,.715,.52),.046,.032),cap(P,(0,.54,-.32),(0,.70,-.50),.030,.015),cap(Q,(.068,.80,.36),(.092,.70,.345),.026,.018)],.035)
def leg(P):return U(P,[cap(P,(0,0,0),(0,-.22,-.02),.052,.030),cap(P,(0,-.22,-.02),(0,-.43,0),.028,.024),cap(P,(0,-.435,0),(0,-.44,.05),.026,.022)],.02)
def dogc(a,b,band):
    def f(V,g):
        c=np.tile(a,(len(V),1)).astype(float);c[g[:,1]<-.5]=b
        n=np.abs((V-np.array([0,.63,.255]))@(np.array([0,.78,.62])));c[(n<.030)&(V[:,2]>.1)]=band
        c[(V[:,2]>.535)]=.04;e=np.linalg.norm(np.c_[np.abs(V[:,0]),V[:,1:]]-np.array((.045,.775,.435)),axis=1);c[e<.013]=.03;return c
    return f
LAB=np.array([.80,.63,.40]);BLK=np.array([.10,.09,.09]);BRN=np.array([.42,.26,.15])
for n,a,b,s in(('dog_lab',LAB,LAB*1.08,[.75,.12,.12]),('dog_black',BLK,np.array([.75,.70,.65]),[.15,.35,.70]),('dog_brown',BRN,BRN*1.2,[.20,.50,.25])):save(n,dict(body=mesh(dogb,(-.17,.33,-.55),(.17,.90,.58),.017,dogc(a,b,s)),leg=mesh(leg,(-.08,-.50,-.10),(.08,.08,.10),.014,lambda V,g:np.tile(a,(len(V),1)))),.95)
def horse(P):
    Q=sx(P);L=[cap(P,(0,.95,-.42),(0,.95,.30),.205,.20),cap(P,(0,1.02,.36),(0,1.42,.62),.150,.095),cap(P,(0,1.46,.66),(0,1.24,.92),.098,.055),cap(Q,(.045,1.55,.62),(.06,1.65,.63),.026,.010),cap(P,(0,1.02,-.60),(0,.62,-.80),.055,.075)]
    for s,(k,f) in((1,((.45,.62),(.62,.42))),(-1,((.60,.55),(.42,.30)))):L+=[cap(P,(s*.10,.88,.32),(s*.11,k[1],k[0]+.02),.085,.050),cap(P,(s*.11,k[1],k[0]+.02),(s*.11,f[1]-.08,f[0]-.02),.045,.038)]
    for s,k,f in((1,(-.42,.52),(-.72,.28)),(-1,(-.60,.50),(-.86,.32))):L+=[cap(P,(s*.11,.88,-.44),(s*.12,k[1],k[0]),.115,.055),cap(P,(s*.12,k[1],k[0]),(s*.12,f[1],f[0]),.046,.038)]
    return U(P,L,.05)
def hcol(base,mane,sad):
    def f(V,g):
        c=np.tile(base,(len(V),1)).astype(float);x,y,z=V.T
        c[(z>.28)&(y>1.05)&(np.abs(x)<.045)&(((z-.36)*.8-(y-1.02)*.52)<-.06)]=mane;c[(z<-.63)&(y>.55)]=mane;c[(np.abs(z+.05)<.24)&(y>1.0)]=sad;c[(np.abs(z+.05)<.05)]=sad;c[(np.abs(z-.80)<.022)&(y>1.2)]=sad
        lo=((y<.40)&(np.abs(z)>.25));c[lo&(y<.36)]=.12;e=np.linalg.norm(np.c_[np.abs(x),y,z]-np.array((.078,1.44,.74)),axis=1);c[e<.024]=.03;return c
    return f
bb=((-.30,.12,-1.0),(.30,1.72,1.05),.032)
save('horses',{k:mesh(horse,*bb,hcol(np.array(a),np.array(b),np.array(c))) for k,a,b,c in(('white',(.93,.91,.86),(.75,.62,.30),(.72,.10,.14)),('brown',(.46,.25,.13),(.12,.08,.06),(.14,.34,.62)),('black',(.11,.10,.12),(.85,.82,.75),(.80,.62,.15)))},.35)
# fibreglass paddleboat 1.6 x 2.5 m
def boat(P):
    Q=sx(P);hull=rbox(Q,(.58,.02,0),(.24,.20,1.28),.14);deck=rbox(P,(0,.10,0),(.66,.09,1.10),.07);d=sm(hull,deck,.08)
    d=sm(d,rbox(P,(0,.26,.98),(.62,.12,.20),.10),.10);well=rbox(P,(0,.32,.42),(.56,.22,.38),.10);d=np.maximum(d,-well)
    seat=rbox(Q,(.32,.27,-.32),(.25,.13,.27),.07);back=rbox(Q-np.stack([0*Q[...,1],0*Q[...,1],-(Q[...,1]-.4)*.28],-1),(.32,.52,-.60),(.25,.28,.07),.06);d=sm(sm(d,seat,.04),back,.05);house=ell(P,(0,.16,-1.02),(.40,.34,.36));return sm(d,house,.05)
def bcol(m):
    def f(V,g):
        c=np.tile([.93,.92,.87],(len(V),1)).astype(float);c[(np.abs(V[:,0])>.40)&(V[:,1]<.13)]=m;c[(V[:,1]>.30)&(V[:,2]>-.75)&(V[:,2]<-.2)&(np.abs(V[:,0])<.60)]=m;c[(V[:,2]<-.72)&(V[:,1]>.14)&(np.abs(V[:,0])<.42)]=m;return c
    return f
bb=((-.90,-.26,-1.45),(.90,.90,1.36),.036)
save('boats',{k:mesh(boat,*bb,bcol(np.array(c))) for k,c in(('red',(.78,.13,.12)),('blue',(.10,.33,.66)),('yellow',(.93,.72,.12)),('green',(.10,.50,.33)))},.25)
def rock(s):
    r=np.random.default_rng(s);n=r.normal(size=(9,3));n/=np.linalg.norm(n,axis=1,keepdims=True);d=r.uniform(.34,.52,9)
    return lambda P:np.maximum(ell(P,(0,0,0),(.55,.45,.5)),(P@n.T-d).max(-1))
def rc(V,g):q=np.random.default_rng(2).random((len(V),1));return np.array([.58,.52,.45])*(.82+.25*q)*(.8+.2*g[:,1:2])
save('rocks',{f'r{i}':mesh(rock(i),(-.6,-.5,-.6),(.6,.5,.6),.06,rc) for i in range(4)},.95)

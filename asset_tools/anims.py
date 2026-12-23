import sys;sys.path.insert(0,'/home/user/tools')
import humans as H,numpy as np,json
from gltfw import G
from scipy.spatial.transform import Rotation as R
order=H.order;PAR={b:H.RIG[b]['parent'] for b in order};BI=H.BI
P=H.body('male','young',dict(caucasian=1));J={b:P[list(H.grp[H.RIG[b]['head']['cube_name']])].mean(0)*.1 for b in order if H.RIG[b]['head'].get('cube_name')}
J['Neck1']=(J['Neck']+J['Head'])/2;foot=P[:13380][:,1].min()*.1
for b in J:J[b]=J[b]-[0,foot,0]
OFF={b:J[b]-(J[PAR[b]] if PAR[b] else 0) for b in order}
CH={'Hips':'LowerBack','LowerBack':'Spine','Spine':'Spine1','Spine1':'Neck','Neck':'Neck1','Neck1':'Head'}
for s in('Left','Right'):
    CH.update({s+'Shoulder':s+'Arm',s+'Arm':s+'ForeArm',s+'ForeArm':s+'Hand',s+'Hand':s+'HandFinger1',s+'UpLeg':s+'Leg',s+'Leg':s+'Foot',s+'Foot':s+'ToeBase'})
DR={b:(J[c]-J[b])/np.linalg.norm(J[c]-J[b]) for b,c in CH.items()}
def minrot(a,b):
    a=a/np.linalg.norm(a);b=b/np.linalg.norm(b);c=np.cross(a,b);s=np.linalg.norm(c);d=a@b
    if s<1e-8:return R.identity() if d>0 else R.from_rotvec(np.pi*np.array([0,1,0]))
    return R.from_rotvec(c/s*np.arctan2(s,d))
clips={}
def emit(name,times,Gl,hip,loop=True,meta={}):
    """Gl: dict bone->Rotation array (T) of global deltas"""
    L={}
    for b in order:
        p=PAR[b];L[b]=(Gl[p].inv()*Gl[b]) if p else Gl[b]
    clips[name]=(np.array(times,'f4'),{b:L[b].as_quat() for b in order},np.array(hip,'f4'),meta)
def loadbvh(f):
    nm=[];par=[];off=[];ch=[];st=[];it=iter(open(f,errors='ignore').read().split('MOTION')[0].splitlines());end=False
    for l in it:
        t=l.split()
        if not t:continue
        if t[0] in('ROOT','JOINT'):nm.append(t[1]);par.append(st[-1] if st else -1);st.append(len(nm)-1)
        elif t[0]=='End':st.append('e')
        elif t[0]=='OFFSET' and st[-1]!='e':off.append([float(x) for x in t[1:4]])
        elif t[0]=='}':st.pop()
        elif t[0]=='CHANNELS':ch.append(t[2:])
    M=open(f,errors='ignore').read().split('MOTION')[1].split('Frame Time:')[1].splitlines();ft=float(M[0]);D=np.array([[float(x) for x in l.split()] for l in M[1:] if l.strip()])
    Gb={};k=0;pos=None
    for i,n in enumerate(nm):
        c=ch[i]
        if len(c)==6:pos=D[:,k:k+3];k+=3;c=c[3:]
        ax=''.join(x[0] for x in c);r=R.from_euler(ax.upper(),D[:,k:k+3],degrees=True);k+=3
        Gb[n]=r if par[i]<0 else Gb[nm[par[i]]]*r
    leg=np.linalg.norm(off[nm.index('LeftLeg')])+np.linalg.norm(off[nm.index('LeftFoot')])
    # T pose directions
    TP={};o=dict(zip(nm,off));
    for b,c in CH.items():
        q=c
        if q in o and np.linalg.norm(o[q])>1e-6:TP[b]=Gb[b][0].apply(o[q])
    return nm,Gb,pos,ft,leg,TP
LEG=np.linalg.norm(J['LeftLeg']-J['LeftUpLeg'])+np.linalg.norm(J['LeftFoot']-J['LeftLeg'])
def mocap(name,f,a=1,b=None,cycle=None,loco=False,fps=30,fade=12,yaw=True,keepxz=False,minlen=None):
    nm,Gb,pos,ft,leg,TP=loadbvh(f'/home/user/dl/mocap/{f}.bvh')
    st=int(round(1/fps/ft));idx=np.arange(a,b or len(pos),st)
    Gl={}
    for bn in order:
        src=bn if bn in Gb else PAR[bn]
        A=minrot(DR[bn],TP[bn]) if bn in TP and ('Arm' in bn or 'Leg' in bn or 'Hand' in bn or 'Foot' in bn) and not bn.endswith('Foot') else R.identity()
        if bn in('Neck','Neck1','Head','LowerBack','Spine','Spine1','Hips'):A=R.identity()
        Gl[bn]=Gb[src][idx]*Gb[src][0].inv()*A
    for s in('Left','Right'):
        for q in(s+'FingerBase',s+'HandFinger1',s[0]+'Thumb'):Gl[q]=Gl[s+'Hand']
    hip=pos[idx]*LEG/leg;speed=0
    def rotall(r):
        nonlocal hip
        for q in Gl:Gl[q]=r*Gl[q]
        hip=r.apply(hip)
    if loco:
        v=hip[-1]-hip[0];rotall(R.from_euler('y',-np.arctan2(v[0],v[2])))
    elif yaw:
        f0=Gl['Hips'].apply([0,0,1]).mean(0);rotall(R.from_euler('y',-np.arctan2(f0[0],f0[2])))
    n=len(idx)
    if cycle or loco:
        feat=np.concatenate([Gl[q].apply(DR[q]) for q in('LeftUpLeg','RightUpLeg','LeftLeg','RightLeg','LeftArm','RightArm','LeftForeArm','RightForeArm')],1);fv=np.gradient(feat,axis=0)*4
        F=np.concatenate([feat,fv],1);best=(1e9,0,0);lo,hi=cycle or (18,48)
        for i in range(0,n-lo-2):
            for c in range(lo,min(hi,n-i-1)):
                e=((F[i]-F[i+c])**2).sum()
                if e<best[0]:best=(e,i,c)
        _,i0,c=best
    else:i0,c=0,n-fade-1
    fade=min(fade,c//3,n-1-i0-c) ;ix=np.arange(i0,i0+c+1)
    if loco:
        speed=(hip[i0+c]-hip[i0])[2]/(c/fps);t=np.arange(len(hip))/fps
        hip=hip-np.outer(t-t[i0],[0,0,speed]);hip[:,0]-=hip[ix,0].mean();hip[:,2]-=hip[ix,2].mean()
    elif not keepxz:hip[:,0]-=hip[ix,0].mean();hip[:,2]-=hip[ix,2].mean()
    # crossfade: tail frames after the loop point blend into the head
    out={q:Gl[q][ix].as_quat() for q in Gl};hp=hip[ix].copy()
    fd=max(fade,0)
    for k in range(fd+1):
        w=1-k/(fd+1) # weight of continuation frame at start
        if i0+c+k>=n:break
        for q in Gl:
            a0=Gl[q][i0+k];b0=Gl[q][i0+c+k];out[q][k]=(a0*R.from_rotvec(w*(a0.inv()*b0).as_rotvec())).as_quat()
        hp[k]=hip[i0+k]*(1-w)+hip[i0+c+k]*w
    for q in Gl:out[q][-1]=out[q][0]
    hp[-1]=hp[0]
    emit(name,np.arange(c+1)/fps,{q:R.from_quat(out[q]) for q in Gl},hp,meta=dict(speed=round(float(speed),3)))
    # ground check
    print(name,'len %.2f'%(c/fps),'speed %.2f'%speed,'hipY %.2f..%.2f'%(hp[:,1].min(),hp[:,1].max()),'lowfoot %.3f'%lowest(name))
def fk(name):
    t,L,hp,_=clips[name];G_={};pp={}
    for b in order:
        p=PAR[b];r=R.from_quat(L[b]);G_[b]=G_[p]*r if p else r;pp[b]=pp[p]+G_[p].apply(OFF[b]) if p else hp
    return G_,pp
def lowest(n):
    G_,pp=fk(n);return min(pp[q][:,1].min() for q in('LeftToeBase','RightToeBase','LeftFoot','RightFoot'))
def ground(n,h=.035,joints=('LeftToeBase','RightToeBase','LeftFoot','RightFoot')):
    G_,pp=fk(n);t,L,hp,m=clips[n];lo=np.percentile(np.min([pp[q][:,1]-(0 if 'Toe' in q else .045) for q in joints],0),20);hp[:,1]-=lo-h
mocap('walk','02_01',loco=True);mocap('stroll','07_04',loco=True,);mocap('jaunty','17_06',a=600,b=2600,loco=True,cycle=(26,44)) if False else None
mocap('walk2','08_01',loco=True);mocap('jog','16_35',loco=True,cycle=(14,32))
mocap('stand','77_02');mocap('stand2','40_10',a=600,b=2400)
mocap('talk','18_08',a=300,b=1600);mocap('talk2','19_08',a=300,b=1600)
mocap('danceA','55_01',a=100,b=1700);mocap('danceB','60_01',a=300,b=1800);mocap('danceC','55_02',a=200,b=1800);mocap('danceD','05_12',a=100,b=1200);mocap('danceE','94_01',a=400,b=2000)
mocap('frisbee','79_92');mocap('sitstool','13_04',a=1300,b=2600);mocap('sitstool2','14_30',a=1000,b=1700);mocap('sitground','82_05',a=700,b=1900)
for n in clips:
    if n not in('sitstool','sitstool2','sitground'):ground(n)
for n in('sitstool','sitstool2','sitground'):
    G_,pp=fk(n);print(n,{q:pp[q][0].round(2).tolist() for q in('Hips','LeftFoot','RightFoot','LeftHand','RightHand')})
# ---------------- procedural, beat locked
BPM=108;BEAT=60/BPM
def ik(a,t,l1,l2,hint):
    d=t-a;D=np.linalg.norm(d,axis=1,keepdims=True);D2=np.clip(D,.05,(l1+l2)*.998);d=d/D;x=(l1*l1-l2*l2+D2*D2)/(2*D2);h=np.sqrt(np.maximum(l1*l1-x*x,1e-6))
    hint=hint-(hint*d).sum(1,keepdims=True)*d;hint/=np.linalg.norm(hint,axis=1,keepdims=True)+1e-9
    e=a+d*x+hint*h;return e,a+d*D2
def many(a,B):return R.from_quat(np.array([minrot(a,b).as_quat() for b in B]))
def proc(name,beats,fn,fps=30,meta={}):
    n=int(round(beats*BEAT*fps));t=np.linspace(0,beats*BEAT,n+1);ph=t/BEAT;q=fn(ph)
    T=len(t);Z=np.zeros(T);v=lambda x,y,z:np.stack([x+Z,y+Z,z+Z],1)
    hp=v(*q['hip']);E=lambda e:R.from_euler('YXZ',v(*e),degrees=True)
    Gl={};Gl['Hips']=E(q.get('hiprot',(0,0,0)));sp=q.get('spine',(0,0,0));sr=E(sp)
    base=R.identity()
    Gl['LowerBack']=Gl['Hips']*R.from_rotvec(sr.as_rotvec()*.3);Gl['Spine']=Gl['Hips']*R.from_rotvec(sr.as_rotvec()*.65);Gl['Spine1']=Gl['Hips']*sr
    Gl['Neck']=Gl['Spine1'];hd=E(q.get('head',(0,0,0)));Gl['Neck1']=Gl['Spine1']*R.from_rotvec(hd.as_rotvec()*.5);Gl['Head']=Gl['Spine1']*hd
    pp={'Hips':hp}
    for b in('LowerBack','Spine','Spine1','Neck'):pp[b]=pp[PAR[b]]+Gl[PAR[b]].apply(OFF[b])
    for s,sg in(('Left',1),('Right',-1)):
        S=s+'Shoulder';Gl[S]=Gl['Spine1'];pp[S]=pp['Spine1']+Gl['Spine1'].apply(OFF[S]);A=s+'Arm';pp[A]=pp[S]+Gl[S].apply(OFF[A])
        k='L' if sg>0 else 'R'
        tg=v(*q['hand'+k]);l1=np.linalg.norm(OFF[s+'ForeArm']);l2=np.linalg.norm(OFF[s+'Hand'])
        e,w=ik(pp[A],tg,l1,l2,v(*q.get('elbow'+k,(sg*1.,-.6,-.3))))
        Gl[A]=many(DR[A],e-pp[A]);Gl[s+'ForeArm']=many(DR[s+'ForeArm'],w-e)
        if 'handdir'+k in q:Gl[s+'Hand']=many(DR[s+'Hand'],v(*q['handdir'+k]))
        else:Gl[s+'Hand']=Gl[s+'ForeArm']
        # palm down roll
        if q.get('palm'):
            hdn=Gl[s+'Hand'];d=hdn.apply(DR[s+'Hand']);side=hdn.apply(np.array([0,0,1.]));Gl[s+'Hand']=R.from_rotvec(d*np.radians(q['palm'])*sg)*hdn
        for x in(s+'FingerBase',s+'HandFinger1',s[0]+'Thumb'):Gl[x]=Gl[s+'Hand']
        Gl[s[0]+'HipJoint']=Gl['Hips'];U=s+'UpLeg';pp[U]=hp+Gl['Hips'].apply(OFF[s[0]+'HipJoint']+OFF[U])
        l1=np.linalg.norm(OFF[s+'Leg']);l2=np.linalg.norm(OFF[s+'Foot'])
        e,w=ik(pp[U],v(*q['foot'+k]),l1,l2,v(*q.get('knee'+k,(sg*.15,.1,1))))
        Gl[U]=many(DR[U],e-pp[U]);Gl[s+'Leg']=many(DR[s+'Leg'],w-e)
        Gl[s+'Foot']=many(DR[s+'Foot'],v(*q['footdir'+k])) if 'footdir'+k in q else R.from_quat(np.repeat(R.from_euler('y',sg*12,degrees=True).as_quat()[None],T,0));Gl[s+'ToeBase']=Gl[s+'Foot']
    emit(name,t,Gl,hp,meta=meta)
S=np.sin;C=np.cos;PI=np.pi
def hit(ph,times,per,w=.16):
    """0..1 lift envelope: 0 at each hit time, up between"""
    d=np.min([np.abs(((ph-t+per/2)%per)-per/2) for t in times],0);return np.clip(d/w,0,1)**.7*(1-.35*np.clip((d-w)/.6,0,1))
def drum(seat,dy,dz,wd,Lh,Rh,per,lift=.16,lean=14,cross=False,sway=1.):
    def f(ph):
        a=hit(ph,Lh,per);b=hit(ph,Rh,per);sw=S(ph*PI)*sway
        q=dict(hip=(sw*.012,seat+.008*S(ph*2*PI),0),hiprot=(0,0,0),spine=(sw*4,lean+2.5*C(ph*2*PI),sw*3),head=(S(ph*PI/2)*12*sway,4+5*C(ph*2*PI),sw*5),
          handL=(wd+a*.03,dy+.05+a*lift,dz-.04*a),handR=(-wd-b*.03,dy+.05+b*lift,dz-.04*b),handdirL=(-.35,-.25+a*.55,1),handdirR=(.35,-.25+b*.55,1),elbowL=(1,-.35,-.4),elbowR=(-1,-.35,-.4))
        if cross:q.update(footL=(-.13,.09,.30),footR=(.13,.07,.36),kneeL=(1,.12,.25),kneeR=(-1,.12,.25),footdirL=(-.8,-.1,.4),footdirR=(.8,-.1,.4))
        else:q.update(footL=(.24,.085,.42),footR=(-.24,.085,.42),kneeL=(.45,.5,1),kneeR=(-.45,.5,1))
        return q
    return f
st=.25
proc('drumA',8,drum(.52,.60,.36,.075,[0,.75,1.5,2,2.75,3.25],[.5,1,1.75,2.5,3,3.5,3.75],4))
proc('drumB',8,drum(.52,.60,.36,.08,[0,1,2,2.5,3.5],[.5,1.25,1.5,2.75,3,3.75],4,lift=.24,lean=8,sway=1.6))
proc('drumC',8,drum(.52,.60,.36,.075,list(np.arange(0,4,.5)),list(np.arange(.25,4,.5)),4,lift=.10,lean=22,sway=.6))
proc('bongo',8,drum(.14,.27,.34,.09,[0,.5,1.5,2,3,3.5],[.75,1,1.75,2.5,2.75,3.75],4,lift=.13,lean=16,cross=True))
def sitX(ph):
    s=S(ph*PI/2);return dict(hip=(0,.13,0),spine=(s*3,6,s*3),head=(S(ph*PI/4)*18,3,s*4),handL=(.27,.24,.2),handR=(-.27,.24,.2),footL=(-.13,.09,.30),footR=(.13,.07,.36),kneeL=(1,.12,.25),kneeR=(-1,.12,.25),footdirL=(-.8,-.1,.4),footdirR=(.8,-.1,.4),handdirL=(.2,-.2,1),handdirR=(-.2,-.2,1))
proc('sitcross',16,sitX)
def sitB(ph):
    s=S(ph*PI/8*2);return dict(hip=(0,.12,0),hiprot=(0,-18,0),spine=(0,-12,0),head=(s*20,22+3*S(ph*PI/2),0),handL=(.3,.06,-.42),handR=(-.3,.06,-.42),elbowL=(.3,.1,-1),elbowR=(-.3,.1,-1),handdirL=(.4,-.1,-1),handdirR=(-.4,-.1,-1),footL=(.12,.09,.85),footR=(-.10,.07,.72+.0*s),kneeL=(.1,1,.2),kneeR=(-.1,1,.3),footdirL=(.15,.75,.6),footdirR=(-.1,-.1,1))
proc('sitback',16,sitB)
def lie(ph):
    s=S(ph*PI/4);return dict(hip=(0,.13,0),hiprot=(0,-86,0),spine=(0,3+1.2*s,0),head=(8*S(ph*PI/8),10,0),handL=(.13,.17,-.72),handR=(-.13,.17,-.72),elbowL=(1,.25,-.2),elbowR=(-1,.25,-.2),footL=(.12,.09,.88),footR=(-.05,.09,.50),kneeL=(.1,1,0),kneeR=(-.15,1,0),footdirL=(.3,1,.3),footdirR=(-.1,-.1,1))
proc('lie',16,lie)
def bench(ph):
    s=S(ph*PI/8*2);return dict(hip=(0,.50,0),spine=(0,-4,0),head=(s*24,4,0),handL=(.17,.60,.34),handR=(-.17,.60,.34),footL=(.13,.085,.50),footR=(-.13,.085,.46),kneeL=(.1,1,.3),kneeR=(-.1,1,.3),handdirL=(-.2,-.2,1),handdirR=(.2,-.2,1))
proc('bench',16,bench)
def pedal(ph):
    a=ph*PI;return dict(hip=(0,.46,0),hiprot=(0,-10,0),spine=(0,-4,0),head=(S(ph*PI/8)*20,8,0),handL=(.2,.62,.30),handR=(-.2,.62,.30),footL=(.10,.36+.10*S(a),.72+.10*C(a)),footR=(-.10,.36-.10*S(a),.72-.10*C(a)),kneeL=(.05,1,.3),kneeR=(-.05,1,.3),footdirL=(0,.6,1),footdirR=(0,.6,1))
proc('pedal',16,pedal)
def bike(ph):
    a=ph*PI*1.5;return dict(hip=(.0,.97,-.14),hiprot=(0,14,0),spine=(0,16,2*S(a)),head=(S(ph*PI/8)*25,-22,0),handL=(.25,1.02,.44),handR=(-.25,1.02,.44),elbowL=(.7,-.6,-.5),elbowR=(-.7,-.6,-.5),footL=(.11,.33+.165*S(a),.07-.165*C(a)),footR=(-.11,.33-.165*S(a),.07+.165*C(a)),kneeL=(.05,.3,1),kneeR=(-.05,.3,1),footdirL=(0,-.15,1),footdirR=(0,-.15,1))
proc('bike',16,bike)
def flow(k):
    def f(ph):
        s=S(ph*PI);c=C(ph*PI);b=np.abs(S(ph*PI));h=S(ph*PI/2)
        q=dict(hip=(.05*s,.90-.035*(1-b)-.02,.02*S(ph*2*PI)),hiprot=(8*s+(0),0,6*s),spine=(-10*s,4+4*C(ph*2*PI),-9*s),head=(14*h,-6+7*C(ph*PI),6*s),
          footL=(.16,.085+.05*np.clip(s,0,1),.03),footR=(-.16,.085+.05*np.clip(-s,0,1),.0),kneeL=(.2,0,1),kneeR=(-.2,0,1))
        if k==0:q.update(handL=(.42+.12*h,1.55+.18*s,.22+.1*c),handR=(-.42+.12*h,1.55-.18*s,.22-.1*c))
        if k==1:q.update(handL=(.30+.08*c,1.92+.06*S(ph*2*PI),.12+.1*s),handR=(-.30+.08*c,1.92-.06*S(ph*2*PI),.12-.1*s),elbowL=(1,.1,.1),elbowR=(-1,.1,.1))
        if k==2:q.update(handL=(.34,1.12+.10*s,.34+.08*c),handR=(-.34,1.12-.10*s,.34-.08*c))
        if k==3:q.update(hip=(.075*S(ph*2*PI),.89,.075*C(ph*2*PI)),hiprot=(0,8*C(ph*2*PI),8*S(ph*2*PI)),spine=(0,-7*C(ph*2*PI),-8*S(ph*2*PI)),head=(0,0,0),footL=(.17,.085,0),footR=(-.17,.085,0),handL=(.62,1.36,.12+.03*s),handR=(-.62,1.36,.12-.03*s))
        return q
    return f
for i,n in enumerate(('flowA','flowB','flowC','hula')):proc(n,8,flow(i))
def clap(ph):
    a=np.abs(((ph+.5)%1)-.5)*2;s=S(ph*PI);return dict(hip=(.03*s,.91-.01*a,0),hiprot=(0,0,3*s),spine=(0,5,-4*s),head=(10*S(ph*PI/4),4*C(ph*2*PI),4*s),handL=(.035+.15*a,1.20+.02*a,.40),handR=(-.035-.15*a,1.20+.02*a,.40),handdirL=(-.25,.35,1),handdirR=(.25,.35,1),footL=(.13,.085,.02),footR=(-.13,.085,0))
proc('clap',8,clap)
def nod(ph):
    s=S(ph*PI/2);return dict(hip=(.035*s,.91,0),hiprot=(0,0,3*s),spine=(0,2,-3*s),head=(14*S(ph*PI/8),3+5*C(ph*2*PI),0),handL=(.24,.93,.16),handR=(-.24,.93,.16),elbowL=(1,.0,-.8),elbowR=(-1,0,-.8),footL=(.14,.085,.02),footR=(-.12,.085,.04))
proc('nod',16,nod)
def hacky(ph):
    p=ph%4;kR=np.exp(-((p-1)/.28)**2);kL=np.exp(-((p-3)/.28)**2)
    return dict(hip=(.03*(kR-kL),.90-.02*C(ph*2*PI),0),spine=(6*(kR-kL),10,0),head=(0,14,0),handL=(.42,1.12+.12*kR,.12),handR=(-.42,1.12+.12*kL,.12),footL=(.14-.10*kL,.085+.42*kL,.02+.22*kL),footR=(-.14+.10*kR,.085+.42*kR,.02+.22*kR),kneeL=(.2+.9*kL,0,1),kneeR=(-.2-.9*kR,0,1))
proc('hacky',8,hacky)
def guitar(ph):
    a=S(ph*2*PI);s=S(ph*PI/2);return dict(hip=(0,.13,0),spine=(-6+s*2,10,s*2),head=(14+6*s,14,s*4),handL=(.52,.62+.012*S(ph*PI),.24),handR=(-.05,.40+.05*a,.30),elbowR=(-1,.2,.1),elbowL=(.6,-1,-.1),handdirR=(.9,-.5,.2),handdirL=(-.4,.5,.4),footL=(-.13,.09,.30),footR=(.13,.07,.36),kneeL=(1,.12,.25),kneeR=(-1,.12,.25),footdirL=(-.8,-.1,.4),footdirR=(.8,-.1,.4))
proc('guitar',8,guitar)
def didge(ph):
    s=S(ph*PI/2);return dict(hip=(0,.13,0),spine=(0,14+1.5*s,0),head=(0,10+2*s,0),handL=(.05,.52,.38),handR=(-.05,.62,.30),footL=(-.13,.09,.30),footR=(.13,.07,.36),kneeL=(1,.12,.25),kneeR=(-1,.12,.25),footdirL=(-.8,-.1,.4),footdirR=(.8,-.1,.4))
proc('didge',8,didge)
g=G()
for b in order:g.j['nodes'].append(dict(name=b,translation=[float(x) for x in OFF[b]]))
for b in order:
    if PAR[b]:g.j['nodes'][BI[PAR[b]]].setdefault('children',[]).append(BI[b])
# dummy skin mesh so importer creates a skeleton with same names
V=np.array([[0,0,0],[0,.001,0],[.001,0,0]],'f4');mm=g.mat('d')
pr=dict(attributes=dict(POSITION=g.acc(V,'VEC3',mm=True),NORMAL=g.acc(np.array([[0,0,1]]*3,'f4'),'VEC3'),JOINTS_0=g.acc(np.zeros((3,4),'u2'),'VEC4'),WEIGHTS_0=g.acc(np.array([[1,0,0,0]]*3,'f4'),'VEC4')),indices=g.acc(np.array([0,1,2],'u4'),'SCALAR'),material=mm)
g.j['meshes'].append(dict(primitives=[pr]));ibm=[]
for b in order:M=np.eye(4,dtype='f4');M[3,:3]=-J[b];ibm.append(M)
g.j['skins']=[dict(joints=list(range(len(order))),skeleton=0,inverseBindMatrices=g.acc(np.array(ibm),'MAT4'))]
n=len(order);g.j['nodes']+=[dict(name='Mesh',mesh=0,skin=0),dict(name='Rig',children=[0])];g.j['scenes'][0]['nodes']=[n,n+1]
info={}
for nme,(t,L,hp,m) in clips.items():
    ti=g.acc(t,'SCALAR',mm=True);sm=[];chn=[]
    for b in order:
        q=L[b].copy()
        for k in range(1,len(q)):
            if q[k]@q[k-1]<0:q[k]*=-1
        sm.append(dict(input=ti,output=g.acc(q.astype('f4'),'VEC4'),interpolation='LINEAR'));chn.append(dict(sampler=len(sm)-1,target=dict(node=BI[b],path='rotation')))
    sm.append(dict(input=ti,output=g.acc(hp,'VEC3'),interpolation='LINEAR'));chn.append(dict(sampler=len(sm)-1,target=dict(node=0,path='translation')))
    g.j['animations'].append(dict(name=nme,samplers=sm,channels=chn));info[nme]=dict(len=float(t[-1]),**m)
g.save(H.OUT+'anims.glb');json.dump(dict(bpm=BPM,hip=float(J['Hips'][1]),clips=info),open('/home/user/park/assets/humans/anims.json','w'));print(J['Hips'],len(clips))

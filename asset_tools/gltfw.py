import json,struct,numpy as np
class G:
    def __init__(s): s.b=bytearray();s.j=dict(asset=dict(version="2.0",generator="park"),scene=0,scenes=[dict(nodes=[])],nodes=[],meshes=[],accessors=[],bufferViews=[],materials=[],textures=[],images=[],samplers=[dict(magFilter=9729,minFilter=9987)],skins=[],animations=[]);s.tx={}
    def acc(s,a,t,ct=None,mm=False,target=None):
        a=np.ascontiguousarray(a);ct=ct or {np.dtype('f4'):5126,np.dtype('u4'):5125,np.dtype('u2'):5123,np.dtype('u1'):5121}[a.dtype]
        while len(s.b)%4:s.b.append(0)
        v=dict(buffer=0,byteOffset=len(s.b),byteLength=a.nbytes)
        if target:v['target']=target
        s.b+=a.tobytes();s.j['bufferViews'].append(v)
        n={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[t]
        d=dict(bufferView=len(s.j['bufferViews'])-1,componentType=ct,count=a.size//n,type=t)
        if mm:q=a.reshape(-1,n);d['min']=[float(x) for x in q.min(0)];d['max']=[float(x) for x in q.max(0)]
        s.j['accessors'].append(d);return len(s.j['accessors'])-1
    def tex(s,uri):
        if uri not in s.tx:
            s.j['images'].append(dict(uri=uri,mimeType='image/png' if uri.endswith('png') else 'image/jpeg'));s.j['textures'].append(dict(sampler=0,source=len(s.j['images'])-1));s.tx[uri]=len(s.j['textures'])-1
        return s.tx[uri]
    def mat(s,name,color=(1,1,1,1),tex=None,normal=None,rough=.9,metal=0,mask=None,ds=False):
        m=dict(name=name,pbrMetallicRoughness=dict(baseColorFactor=list(map(float,color)),roughnessFactor=rough,metallicFactor=metal))
        if tex:m['pbrMetallicRoughness']['baseColorTexture']=dict(index=s.tex(tex))
        if normal:m['normalTexture']=dict(index=s.tex(normal))
        if mask is not None:m['alphaMode']='MASK';m['alphaCutoff']=mask
        if ds:m['doubleSided']=True
        s.j['materials'].append(m);return len(s.j['materials'])-1
    def save(s,p):
        s.j['buffers']=[dict(byteLength=len(s.b))]
        j={k:v for k,v in s.j.items() if v!=[] }
        J=json.dumps(j,separators=(',',':')).encode();J+=b' '*(-len(J)%4)
        while len(s.b)%4:s.b.append(0)
        with open(p,'wb') as f:f.write(struct.pack('<III',0x46546C67,2,28+len(J)+len(s.b))+struct.pack('<II',len(J),0x4E4F534A)+J+struct.pack('<II',len(s.b),0x004E4942)+bytes(s.b))

import gzip,json,struct,numpy as np
A='/home/user/dl/npm/ara3d-data/package/assets/'
def pack(f):
    b=gzip.decompress(open(A+f,'rb').read());assert b[:4]==b'MHP1'
    n=struct.unpack('<I',b[4:8])[0];h=json.loads(b[8:8+n]);o=8+n
    T={'Uint32Array':np.uint32,'Float32Array':np.float32,'Uint8Array':np.uint8,'Uint16Array':np.uint16,'Int16Array':np.int16,'Int32Array':np.int32,'Int8Array':np.int8}
    for base in (o,(o+3)//4*4):
        try: a={x['name']:np.frombuffer(b,T[x['type']],x['length'],base+x['offset']) for x in h['arrays']};break
        except Exception as e: err=e
    return h['meta'],a
if __name__=='__main__':
    for f in ['base.pack','targets.pack','proxies/body_male_generic.pack','proxies/body_female_generic.pack','proxies/outfit_male_casualsuit04.pack','proxies/hair_long01.pack','proxies/shoes_shoes05.pack','proxies/eyes_low-poly.pack']:
        m,a=pack(f);print(f,{k:(v if not hasattr(v,'__len__') or len(str(v))<200 else (type(v).__name__,len(v))) for k,v in m.items()});print({k:(v.dtype.name,len(v),v[:4].tolist(),(float(v.min()),float(v.max())) if len(v) else 0) for k,v in a.items()})
    m,a=pack('targets.pack');ks=[k for k in m['targets'] if k.startswith('macro')];print(len(ks),ks)
    m,a=pack('base.pack');print([ (k,str(v)[:200]) for k,v in m.items()])

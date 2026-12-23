import sys,songs,lib,collections,numpy as np
nm='C C# D Eb E F F# G Ab A Bb B'.split()
class Stop(Exception):pass
def r(s,name,tail=4.):
    ev=[(a,a+d,p,v,k) for k,t in s.tr.items() if not t['d'] for a,d,p,v in t['ev']]
    pcs=collections.Counter(nm[e[2]%12] for e in ev);bad=collections.defaultdict(list);ev.sort()
    for i,e in enumerate(ev):
        for f in ev[i+1:]:
            if f[0]>=e[1]:break
            ov=min(e[1],f[1])-f[0]
            if ov>.22 and abs(e[2]-f[2])%12 in(1,11) and e[4]!=f[4]:
                bad[tuple(sorted((e[4],f[4])))].append((round(f[0]*s.bpm/240,2),nm[e[2]%12]+'/'+nm[f[2]%12]))
    print('==',name,len(ev),dict(pcs.most_common()));
    for k,v in sorted(bad.items(),key=lambda x:-len(x[1]))[:9]:print('  ',k,len(v),v[:7])
    print('  ranges',{k:(min(e[2] for e in t['ev']),max(e[2] for e in t['ev']),len(t['ev'])) for k,t in s.tr.items() if t['ev']});raise Stop
lib.Song.render=r;songs.Song.render=r
for a in 'ska hop jam disco folk circle'.split():
    try:getattr(songs,a)()
    except Stop:pass

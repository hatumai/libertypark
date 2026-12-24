"""Every bird in the aviary, as small smooth models built from the same handful of measurements.
Writes assets/props/birds.glb: one mesh per kind, standing with its feet at y=0 and facing +z."""
import sys;sys.path.insert(0,'/home/user/tools')
import numpy as np
from skimage.measure import marching_cubes
from gltfw import G
O='/home/user/park/assets/props/'
def sm(a,b,k):h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def cap(P,a,b,r0,r1):
    a=np.array(a,float);b=np.array(b,float);d=b-a;t=np.clip(((P-a)@d)/(d@d+1e-12),0,1);return np.linalg.norm(P-a-t[...,None]*d,axis=-1)-(r0+(r1-r0)*t)
def flat(P,a,b,w0,w1,th):
    "a tapered plate from a to b lying level across x: tails"
    a=np.array(a,float);b=np.array(b,float);d=b-a;L=np.linalg.norm(d);u=d/L;s=(P-a)@u;t=np.clip(s/L,0,1);q=P-a-(np.clip(s,0,L))[...,None]*u
    w=w0+(w1-w0)*t;x=np.abs(q[...,0]);r=np.linalg.norm(q[...,1:],axis=-1);return np.maximum(np.maximum(x-w,r-th),np.where((s<0)|(s>L),np.linalg.norm(q,axis=-1)*.7,-9))
def H(h):return np.array([int(h[i:i+2],16) for i in(0,2,4)])/255
# one row per kind. L body length without tail, g girth, tilt degrees off level, leg, neck length, nl neck lean (1 upright),
# hd head radius, bill (length, thickness, droop), tail (length, half width, droop) ; colours are hex
D=dict(L=.16,g=.36,tilt=25,leg=.05,neck=.02,nl=.7,hd=.024,bill=(.02,.008,0),tail=(.08,.018,.3),body='8a7a60',belly=None,breast=None,head=None,cap=None,wing=None,tailc=None,billc='2a2a2a',legc='4a4038',eye='101010',crest=None,patch=None,casque=None,s=0,ruff=None,bar=None,neckc=None,legs=2,face=None,rump=None)
K={}
def k(n,**a):K[n]={**D,**a}
# the great flight cage: shorebirds, ducks and western songbirds
k('avocet',L=.22,tilt=8,leg=.17,neck=.12,hd=.026,bill=(.10,.005,-.35),tail=(.05,.02,.1),body='f2f0ea',head='d99a66',neckc='d99a66',wing='26221f',legc='8c9cb0')
k('stilt',L=.19,tilt=8,leg=.24,neck=.10,hd=.023,bill=(.075,.004,0),tail=(.05,.018,.1),body='1d1c1f',belly='f4f3ef',breast='f4f3ef',legc='d86a78')
k('willet',L=.20,tilt=10,leg=.11,neck=.06,hd=.026,bill=(.065,.006,0),tail=(.05,.02,.1),body='9a8e7e',belly='ddd6c8',legc='7c8894')
k('teal',L=.26,g=.42,tilt=0,leg=.03,neck=.05,hd=.033,bill=(.05,.012,.1),tail=(.05,.03,-.1),body='8e3b1e',wing='7aa3bd',legc='c98a30')
k('ruddy',L=.25,g=.50,tilt=0,leg=.03,neck=.04,hd=.036,bill=(.045,.013,.1),tail=(.08,.03,-.9),body='a24a24',cap='17130f',face='f2efe8',billc='5aa0d0')
k('dove',L=.17,g=.38,tilt=12,leg=.03,neck=.02,hd=.020,bill=(.014,.004,.1),tail=(.13,.018,.1),body='a89a86',belly='c9b39c',wing='938674',legc='b0524a')
k('grosbeak_b',L=.12,g=.44,tilt=35,leg=.03,hd=.024,bill=(.018,.012,.2),tail=(.07,.016,.3),body='d07a28',head='17130f',wing='1c1a18',tailc='1c1a18',billc='8a8a88',bar='f0eee6')
k('grosbeak_e',L=.12,g=.46,tilt=35,leg=.03,hd=.026,bill=(.020,.014,.2),tail=(.05,.016,.3),body='d9a81e',head='5a4216',wing='191715',bar='f3f1ea',tailc='191715',billc='d8d4a0')
k('blackbird_y',L=.14,g=.38,tilt=40,leg=.05,hd=.022,bill=(.022,.007,.1),tail=(.09,.018,.3),body='141314',head='f0b61c',breast='f0b61c',bar='f2f2ec')
k('blackbird_r',L=.13,g=.38,tilt=40,leg=.045,hd=.020,bill=(.022,.006,.1),tail=(.09,.018,.3),body='131214',patch='c8261a')
k('blackbird_b',L=.13,g=.38,tilt=38,leg=.05,hd=.020,bill=(.020,.006,.1),tail=(.09,.018,.3),body='171b20',eye='f0e6a0')
k('flicker',L=.17,g=.38,tilt=60,leg=.03,hd=.025,bill=(.035,.006,0),tail=(.10,.018,.1),body='a08a70',belly='d9cdb8',head='9c948c',face='b0392a',patch='2a2420')
# pheasants and the small birds that lived with them
P=dict(L=.32,g=.42,tilt=14,leg=.10,neck=.08,hd=.032,bill=(.028,.009,.3),legc='8a6a60')
k('swinhoe',**{**P,'tail':(.45,.03,.15),'body':'16203f','wing':'2d5a48','patch':'7a2418','cap':'f0efea','face':'c02020','tailc':'f0efea','legc':'b8303a'})
k('bluemagpie',L=.19,g=.36,tilt=25,leg=.05,neck=.02,hd=.030,bill=(.035,.009,.2),tail=(.44,.020,.25),body='4a7ac0',belly='dfe3ea',head='141418',billc='d8421e',legc='d8501e')
k('bulbul',L=.12,g=.38,tilt=40,leg=.03,hd=.020,bill=(.013,.008,.2),tail=(.10,.016,.2),body='8a9a3a',head='3c4038',billc='e8ddb0',crest=('3c4038',.02))
k('robin_p',L=.09,g=.46,tilt=35,leg=.03,hd=.018,bill=(.013,.004,.1),tail=(.055,.013,.3),body='7a8a48',breast='e08a28',face='f0d860',billc='d83a20',bar='d87a20')
k('lacedove',L=.16,g=.38,tilt=12,leg=.03,hd=.019,bill=(.014,.004,.1),tail=(.13,.018,.1),body='a8887c',belly='c8a8a0',wing='6a5448',patch='1c1a1c',legc='b0424a')
k('bamboo',L=.21,g=.50,tilt=18,leg=.06,neck=.03,hd=.024,bill=(.016,.007,.3),tail=(.09,.025,.4),body='7c6a50',head='b0522c',belly='d0a860',patch='8a949c')
k('greypeacock',**{**P,'L':.30,'tail':(.34,.07,.12),'body':'7e7466','head':'b4a898','patch':'3a6a90','face':'e0c8b0'})
k('monal',**{**P,'L':.42,'g':.50,'tail':(.20,.05,.2),'body':'1c3a78','belly':'14151a','head':'1f7a50','neckc':'b06a24','patch':'8a2a80','tailc':'b8642c','crest':('1f7a50',.07)})
k('tragopan',**{**P,'L':.42,'g':.52,'tail':(.18,.05,.5),'body':'b8321c','head':'16141a','face':'2a60b0','belly':'c85a30','wing':'8a5a34','bar':'efe9dc'})
k('golden',**{**P,'L':.28,'tail':(.62,.028,.16),'body':'c02a16','head':'f0b41e','cap':'f0b41e','neckc':'e08a1e','patch':'2a5a3a','wing':'2a3a7a','tailc':'8a6a3a','rump':'f0b41e','legc':'c8a040','crest':('f0b41e',.03)})
k('amherst',**{**P,'L':.28,'tail':(.78,.03,.16),'body':'1f5a40','belly':'f3f2ee','neckc':'e9e9ea','head':'1a2a30','patch':'1f5a40','wing':'20407a','tailc':'d8d8d6','rump':'e0b020','crest':('b8201a',.03)})
k('silver',**{**P,'L':.40,'tail':(.52,.045,.05),'body':'f1f1ee','belly':'15161c','breast':'15161c','face':'c81e1e','cap':'15161c','tailc':'f1f1ee','legc':'c83a34','crest':('15161c',.05)})
k('reeves',**{**P,'L':.40,'tail':(1.15,.028,.10),'body':'c8902e','head':'f2f0ea','face':'17151a','neckc':'f2f0ea','belly':'3a1c14','tailc':'d8ccb0'})
k('cheer',**{**P,'L':.38,'tail':(.48,.035,.12),'body':'b8a88a','head':'8a7a66','face':'b83a30','belly':'cfc0a0','tailc':'c0a880','crest':('6a5a4a',.05)})
k('laughing',L=.18,g=.42,tilt=30,leg=.06,neck=.02,hd=.030,bill=(.024,.007,.1),tail=(.13,.02,.2),body='8a4a28',head='f4f3ee',breast='f4f3ee',face='17151a',crest=('f4f3ee',.035))
k('argus',**{**P,'L':.55,'g':.40,'leg':.16,'neck':.16,'tail':(1.05,.06,.08),'body':'8a6a48','head':'3f6a94','neckc':'9a5a34','patch':'a04a24','wing':'9a7c58','tailc':'7a5f44','legc':'b84a3a','crest':('1a1820',.03)})
# the round pavilion
k('cardinal_rc',L=.12,g=.40,tilt=45,leg=.035,hd=.022,bill=(.014,.009,.2),tail=(.085,.015,.2),body='8a8f94',belly='f0efea',breast='f0efea',head='c8231a',billc='d8d4c8',crest=('c8231a',.03))
k('bleedheart',L=.18,g=.44,tilt=18,leg=.06,hd=.022,bill=(.016,.005,.1),tail=(.08,.022,.3),body='6a7684',belly='ece8e0',breast='ece8e0',patch='b8141c',legc='b83a40')
k('turquoisine',L=.11,g=.36,tilt=45,leg=.02,hd=.020,bill=(.010,.009,.8),tail=(.11,.012,.1),body='3f8a34',belly='e8cc28',breast='d8c830',face='2a7ac0',wing='2a5ab0',billc='5a5a58')
k('saffron',L=.085,g=.42,tilt=38,leg=.025,hd=.016,bill=(.010,.006,.1),tail=(.055,.011,.2),body='e8c01e',cap='e07a14',wing='a8942a',billc='7a6a50')
k('vasa',L=.27,g=.36,tilt=55,leg=.04,neck=.04,hd=.036,bill=(.026,.018,.9),tail=(.18,.03,.05),body='2a2624',billc='cfb8a4',legc='5a5450',face='8a7a74')
k('korhaan',L=.33,g=.44,tilt=10,leg=.18,neck=.15,hd=.030,bill=(.034,.008,.2),tail=(.10,.035,.2),body='17151a',wing='8f7c60',patch='f1efe8',billc='d85a4a',legc='e8c040')
k('witchdove',L=.19,g=.44,tilt=22,leg=.05,hd=.024,bill=(.016,.005,.1),tail=(.07,.022,.4),body='7a4a5e',head='5a6a6e',wing='4a5a78',belly='a08a7a',legc='b0424a',crest=('6a7a7a',.012))
k('oriole',L=.11,g=.38,tilt=42,leg=.028,hd=.018,bill=(.020,.005,0),tail=(.075,.014,.2),body='ee8a1a',head='17151a',wing='1b191a',bar='f0eee8',tailc='c87a1c')
k('pinkpigeon',L=.23,g=.44,tilt=22,leg=.04,neck=.03,hd=.026,bill=(.018,.006,.3),tail=(.15,.028,.3),body='e6b8b0',wing='8a6250',tailc='a04a30',billc='d85a5a',legc='d04a50')
k('guira',L=.17,g=.34,tilt=30,leg=.05,neck=.02,hd=.025,bill=(.026,.008,.3),tail=(.20,.03,.25),body='e2cfa8',wing='4a3a2c',tailc='2c2420',billc='e08a28',crest=('c8743a',.045))
k('kookaburra',L=.23,g=.42,tilt=50,leg=.03,neck=.0,hd=.048,bill=(.062,.016,.05),tail=(.13,.026,.1),body='e6dcc8',wing='5a4636',head='ded0b8',patch='6aa4c8',tailc='8a5a34',billc='3a322c',face='5a4230')
k('turaco',L=.22,g=.36,tilt=35,leg=.05,neck=.04,hd=.026,bill=(.018,.010,.3),tail=(.20,.03,.15),body='3a8a4a',face='f1efe9',wing='28506a',tailc='24485e',billc='e0c030',crest=('b8241c',.045))
k('crownpigeon',L=.42,g=.48,tilt=18,leg=.11,neck=.07,hd=.036,bill=(.030,.007,.2),tail=(.24,.06,.3),body='5a7a9c',breast='6a2434',belly='5a7a9c',patch='c8d0d8',legc='9a4a54',crest=('8ab0cc',.09),eye='b81c1c')
# water and wading
k('scarletibis',L=.28,tilt=14,leg=.20,neck=.16,hd=.028,bill=(.14,.007,-.7),tail=(.06,.025,.2),body='d8241a',wing='d8241a',legc='d8605a',billc='5a4038')
k('faceibis',L=.27,tilt=14,leg=.18,neck=.15,hd=.027,bill=(.12,.006,-.7),tail=(.06,.025,.2),body='5a2a24',wing='2c4a40',legc='8a4a44',billc='8a8078',face='f2efea')
k('silverteal',L=.27,g=.42,tilt=0,leg=.03,neck=.05,hd=.033,bill=(.05,.012,.1),tail=(.05,.03,-.1),body='b0a48e',cap='2a201c',breast='c8b496',belly='a8a8a4',billc='e0c048')
k('lory',L=.16,g=.38,tilt=45,leg=.02,hd=.024,bill=(.014,.012,.9),tail=(.11,.014,.1),body='3a9a30',head='2a48b0',breast='e0501c',belly='2a3a90',billc='e0441c')
k('lory_red',L=.16,g=.40,tilt=45,leg=.02,hd=.024,bill=(.014,.012,.9),tail=(.08,.014,.1),body='c81c18',wing='7a1418',patch='2a3a9a',billc='e08a28')
k('hornbill_g',L=.52,g=.38,tilt=35,leg=.07,neck=.12,hd=.062,bill=(.24,.036,-.35),tail=(.36,.05,.12),body='18171a',neckc='ece2b0',belly='f0ede2',tailc='f0ede2',billc='e8b828',casque='e8a818',face='18171a',bar='f0ede2',legc='4a4a3c')
k('hornbill_r',L=.50,g=.38,tilt=35,leg=.07,neck=.12,hd=.060,bill=(.24,.034,-.3),tail=(.36,.05,.12),body='141316',belly='efece2',tailc='efece2',billc='ecdca0',casque='d8461a',legc='6a6a5a')
k('hornbill_t',L=.34,g=.38,tilt=35,leg=.06,neck=.08,hd=.044,bill=(.13,.026,-.3),tail=(.22,.04,.12),body='16161a',belly='efece4',tailc='1c1c20',billc='c8b89a',casque='6a5a4a',face='b8c0d8')
k('hornbill_w',L=.36,g=.38,tilt=35,leg=.06,neck=.10,hd=.044,bill=(.14,.024,-.25),tail=(.26,.04,.12),body='1a1a20',head='8a3a1c',neckc='e8d9b4',tailc='efece4',billc='d8c07a',casque='b8562a',patch='2a4a8a')
k('groundhornbill',L=.62,g=.40,tilt=14,leg=.30,neck=.22,hd=.062,bill=(.20,.026,-.2),tail=(.26,.07,.4),body='131214',face='c8241c',neckc='c8241c',billc='1c1a1c',legc='1c1a1c')
k('condor',L=.78,g=.42,tilt=35,leg=.16,neck=.10,hd=.055,bill=(.06,.016,.8),tail=(.34,.13,.2),body='17161a',head='a86a60',neckc='a86a60',wing='17161a',bar='d8d6d0',ruff='f2f0ea',billc='d8d0c0',crest=('8a5048',.03))
k('goldeneagle',L=.52,g=.38,tilt=55,leg=.10,neck=.06,hd=.050,bill=(.045,.018,.9),tail=(.26,.08,.1),body='4a3422',head='a87a3c',wing='3e2c1e',billc='2a2a2c',legc='e0b030')
k('baldeagle',L=.52,g=.38,tilt=55,leg=.09,neck=.06,hd=.052,bill=(.055,.021,.9),tail=(.24,.08,.1),body='33251b',head='f4f3ee',neckc='f4f3ee',tailc='f4f3ee',billc='ecb820',legc='e8b828',eye='e8d060')
k('hornedowl',L=.36,g=.46,tilt=72,leg=.03,neck=.0,hd=.088,bill=(.018,.010,1.2),tail=(.14,.05,.1),body='7a6248',belly='b09a7c',face='a87848',wing='5c4836',eye='f0c020',crest=('4a3828','ears'),legc='c8b490')
k('barnowl',L=.27,g=.38,tilt=72,leg=.06,neck=.0,hd=.066,bill=(.012,.007,1.2),tail=(.08,.03,.1),body='c89a58',belly='f3efe6',breast='f3efe6',face='f6f3ec',wing='b88a4e',legc='e0d8c8')
k('burrowing',L=.16,g=.44,tilt=68,leg=.10,neck=.0,hd=.044,bill=(.010,.006,1.1),tail=(.04,.02,.2),body='8a6e4e',belly='d8c8a8',face='cbb692',eye='f0d030',legc='b8a68a')
k('spottedowl',L=.32,g=.44,tilt=72,leg=.03,neck=.0,hd=.080,bill=(.015,.009,1.2),tail=(.12,.045,.1),body='5a4230',belly='a8937a',face='b8a48a',wing='4e3a2a',billc='d8c060')
k('redtail',L=.36,g=.40,tilt=58,leg=.07,neck=.02,hd=.042,bill=(.026,.012,1),tail=(.17,.06,.1),body='5a4030',belly='ddd0b8',breast='ccb494',tailc='b0522a',legc='e0c040')
k('falcon',L=.27,g=.38,tilt=60,leg=.05,neck=.01,hd=.034,bill=(.018,.010,1),tail=(.14,.035,.05),body='4a5564',belly='e2dccf',breast='f0ece2',head='23272e',legc='e0c040')
k('sandhill',L=.52,g=.36,tilt=12,leg=.46,neck=.42,nl=.9,hd=.038,bill=(.11,.010,0),tail=(.16,.07,.9),body='9c9a96',cap='b02a22',billc='4a4a48',legc='26262a')
k('redcrown',L=.60,g=.36,tilt=12,leg=.55,neck=.50,nl=.9,hd=.042,bill=(.13,.011,0),tail=(.18,.08,.9),body='f3f3f0',neckc='17171a',cap='c8201c',tailc='17171a',billc='6a705e',legc='26262a')
k('emu',L=.85,g=.52,tilt=10,leg=.70,neck=.55,nl=.85,hd=.062,bill=(.07,.022,.2),tail=(.18,.12,1.0),body='4e4030',neckc='6a7a88',head='2c2620',legc='4a443c')
k('flamingo',L=.36,g=.40,tilt=10,leg=.58,neck=.55,nl=.8,s=1,hd=.040,bill=(.09,.020,.9),tail=(.10,.045,.6),body='f0a898',neckc='f2b0a0',head='f2b0a0',billc='2a2422',legc='c8a8a0')
k('pelican',L=.75,g=.46,tilt=4,leg=.10,neck=.42,nl=.75,s=1,hd=.060,bill=(.34,.026,.35),tail=(.10,.08,.1),body='f3f2ed',wing='eeede8',bar='1c1b1e',billc='eea030',legc='ea8a24')
k('redhead',L=.34,g=.44,tilt=0,leg=.04,neck=.07,hd=.043,bill=(.055,.015,.15),tail=(.05,.035,0),body='9a9a9c',head='9a3c1e',neckc='9a3c1e',breast='16151a',tailc='16151a',billc='7a9ab4')
k('canvasback',L=.37,g=.44,tilt=0,leg=.04,neck=.09,hd=.044,bill=(.070,.016,.3),tail=(.05,.035,0),body='e6e5e0',head='7a2c18',neckc='7a2c18',breast='141318',tailc='141318',billc='17161a')
k('scaup',L=.30,g=.44,tilt=0,leg=.04,neck=.05,hd=.040,bill=(.050,.015,.15),tail=(.05,.03,0),body='a8a9aa',head='1e1a34',neckc='1e1a34',breast='141318',belly='ecebe6',tailc='141318',billc='8aaac0')
k('snowgoose',L=.55,g=.42,tilt=2,leg=.14,neck=.22,hd=.045,bill=(.055,.018,.1),tail=(.10,.05,.1),body='f3f3f0',bar='1b1a1d',billc='d87a7a',legc='d8787a')
k('trumpeter',L=.95,g=.42,tilt=0,leg=.10,neck=.62,nl=.85,s=1,hd=.066,bill=(.12,.024,.35),tail=(.16,.08,-.1),body='f7f7f4',billc='17171a',legc='1c1c1e')
k('blackswan',L=.80,g=.42,tilt=0,leg=.10,neck=.62,nl=.85,s=1,hd=.056,bill=(.10,.022,.3),tail=(.14,.07,-.2),body='1b1a1d',billc='c8241e',legc='26262a')
k('blackneckswan',L=.74,g=.42,tilt=0,leg=.10,neck=.50,nl=.85,s=1,hd=.054,bill=(.09,.020,.3),tail=(.14,.07,-.1),body='f6f6f3',neckc='141316',head='141316',billc='8a9aa8',casque='c81e1e',legc='d89a94')
k('mandarin',L=.27,g=.46,tilt=0,leg=.03,neck=.05,hd=.042,bill=(.035,.012,.1),tail=(.07,.03,-.2),body='8a6a3e',head='f0e6d0',cap='7a2a1c',neckc='d8762a',breast='4a2058',belly='ecd9ac',patch='e8892a',billc='d8302a',crest=('b85a1e',.03))
k('woodduck',L=.28,g=.44,tilt=0,leg=.03,neck=.05,hd=.040,bill=(.035,.012,.1),tail=(.09,.03,-.2),body='2a3038',head='1c4a34',cap='1c4a34',breast='6a2620',belly='d8b878',billc='d8402a',face='f0efea',crest=('24305a',.03))
k('baikal',L=.24,g=.44,tilt=0,leg=.03,neck=.04,hd=.034,bill=(.038,.012,.1),tail=(.06,.03,-.1),body='8a8e94',head='e6cf80',cap='1c1a1c',face='2a6a44',breast='c08a78',belly='9a9ea4')
k('macaw_b',L=.34,g=.36,tilt=60,leg=.04,neck=.02,hd=.054,bill=(.042,.030,1),tail=(.50,.022,.03),body='1a6ab8',belly='f0b41c',breast='f0b41c',face='f2f1ec',billc='1c1a1c')
k('macaw_g',L=.36,g=.36,tilt=60,leg=.04,neck=.02,hd=.056,bill=(.044,.031,1),tail=(.52,.022,.03),body='b0181c',wing='1f4aa0',patch='2f8a40',face='f2ece6',billc='d8ccb4')
k('cockatoo',L=.28,g=.42,tilt=58,leg=.04,neck=.02,hd=.048,bill=(.030,.022,1),tail=(.15,.045,.05),body='f6f5f0',billc='26262a',crest=('f0d040',.075),legc='4a4a4c')
k('peacock',L=.48,g=.42,tilt=16,leg=.18,neck=.26,nl=.85,hd=.036,bill=(.034,.010,.3),tail=(1.35,.13,.07),body='1c3a9a',wing='8a8468',belly='16221f',tailc='2f7a46',patch='2a8a6a',face='f0efe9',crest=('2a62c0',.05))
k('peahen',L=.44,g=.42,tilt=16,leg=.17,neck=.22,nl=.85,hd=.034,bill=(.032,.010,.3),tail=(.36,.06,.1),body='7a6a54',neckc='3a7a5a',belly='ddd3bf',face='efeae0',crest=('5a4a3a',.045))
k('guineafowl',L=.38,g=.58,tilt=16,leg=.10,neck=.10,hd=.028,bill=(.022,.010,.3),tail=(.10,.05,.9),body='4a4c54',head='b8d0e0',neckc='5a6a80',billc='b8302a',crest=('8a6a4a',.02))
def build(n,q):
    L,g=q['L'],q['g'];t=np.radians(q['tilt']);u=np.array([0,np.sin(t),np.cos(t)]);r=L*g*.5
    cy=q['leg']+r*(.80+.25*np.sin(t));C=np.array([0,cy,0])
    front=C+u*L*.32;back=C-u*L*.34
    nb=front+np.array([0,r*.18,0]);nk=q['neck'];nd=np.array([0,q['nl'],1-q['nl']+.15]);nd/=np.linalg.norm(nd)
    pts=[nb]
    if q['s']:   # an S: forward, back, then up
        pts+=[nb+np.array([0,nk*.22,nk*.20]),nb+np.array([0,nk*.55,nk*.05]),nb+np.array([0,nk*.90,nk*.06])]
    else:pts+=[nb+nd*nk+u*r*.45]
    hc=pts[-1]+np.array([0,q['hd']*.75,q['hd']*.55]);hd=q['hd']
    bl,bt,bd=q['bill'];tl,tw,td=q['tail'];hook=bd>=.8;owl=q['tilt']>=66
    b0=hc+np.array([0,-hd*(.10 if not owl else .15),hd*(.72 if not owl else .80)])
    lh=[]
    if hook:lh=[(b0,b0+np.array([0,-bl*.18,bl*.62]),bt,bt*.75),(b0+np.array([0,-bl*.18,bl*.62]),b0+np.array([0,-bl*(1.0 if not owl else .9),bl*.72]),bt*.72,bt*.15)]
    elif bd<0:   # long curved bills bend down along the way
        a=b0;
        for i in range(4):
            w=-bd*(i+1)/4*1.1;e=a+np.array([0,-np.sin(w),np.cos(w)])*bl/4;lh.append((a,e,bt*(1-i*.2),bt*(.8-i*.2)));a=e
    elif n=='flamingo':m=b0+np.array([0,-.012,bl*.5]);lh=[(b0,m,bt,bt),(m,m+np.array([0,-bl*.62,bl*.12]),bt,bt*.4)]
    else:lh=[(b0,b0+np.array([0,-np.sin(bd)*bl,np.cos(bd)*bl]),bt,bt*(.25 if bl/bt<4.2 or n!='pelican' else .5))]
    tb=back+u*L*.06+np.array([0,r*.10,0]);tdv=-np.array([0,np.sin(t)*.75-0+np.sin(td)*.55*(1 if td<1.2 else 1),np.cos(t)*.9+.1]);tdv=tdv/np.linalg.norm(tdv)
    if tdv[1]*tl+tb[1]<.03 and td>=0 and q['tilt']<24:   # keep long trains off the floor
        dy=(.03-tb[1])/tl;tdv=np.array([0,dy,-np.sqrt(max(.05,1-dy*dy))])
    te=tb+tdv*tl
    cr=q['crest'];lr=max(.0045,.013*(q['L']/.35)**.8);lx=r*.42
    if n in('emu',):lr=.026
    fy=lr*.8;hip=C[1]-r*.55
    res=max((L+nk+bl+min(tl,.5))/64,min(bt*.9,lr*.95,hd*.30),.0028);res=min(res,max(.0030,hd*.36))
    bt_=max(bt,res*.75);sc=bt_/bt;lh=[(a,b,ra*sc,max(rb,res*.55)) for a,b,ra,rb in lh];lr=max(lr,res*.72);th=max(res*.8,.004)
    def f(P):
        S=np.concatenate([np.abs(P[...,:1]),P[...,1:]],-1)
        ex=np.linalg.norm((P-C-u*(((P-C)@u))[...,None])/r,axis=-1);al=((P-C)@u)/(L*.5);bd_=(np.sqrt(ex**2+al**2)-1)*r*.9
        d=sm(bd_,cap(P,front-u*L*.12,nb,r*.62,max(r*.42,hd*.8)),r*.35)
        rn=[max(r*.42,hd*.85)]+[max(hd*(.62 if not owl else .95),r*.12)]*(len(pts)-1)
        if n in('emu','sandhill','redcrown','flamingo'):rn=[r*.34]+[hd*.62]*(len(pts)-1)
        for i in range(len(pts)-1):d=sm(d,cap(P,pts[i],pts[i+1],rn[i],rn[i+1]),max(hd*.5,.008))
        d=sm(d,cap(P,pts[-1],hc,rn[-1],hd*.8),hd*.5)
        d=sm(d,np.linalg.norm((P-hc)/np.array([.86 if not owl else 1.05,.92,1.0 if not owl else .82]),axis=-1)-hd,hd*.35)
        d=sm(d,flat(P,tb,te,min(tw,r*.7),tw,th),r*.22)
        # folded wings sit just proud of the flanks
        wc=S-(C-u*L*.10+np.array([r*.62,r*.12,0]));wu=wc@u;wv=wc-wu[...,None]*u;d=sm(d,(np.sqrt((wu/(L*.44))**2+(wv[...,0]/(r*.42))**2+(np.linalg.norm(wv[...,1:],axis=-1)/(r*.62))**2)-1)*r*.38,r*.10)
        for a,b,ra,rb in lh:d=np.minimum(d,cap(P,a,b,ra,rb))
        if q['casque']:
            if n=='blackneckswan':d=np.minimum(d,np.linalg.norm(P-b0-np.array([0,.012,.012]),axis=-1)-.022)
            else:d=sm(d,cap(P,hc+np.array([0,hd*.75,hd*.1]),b0+np.array([0,hd*.42+bt*.7,bl*.42]),bt*.8,bt*.62),.01)
        if q['ruff']:d=sm(d,np.sqrt((np.linalg.norm(P-pts[0]-(( (P-pts[0])@nd)[...,None])*nd,axis=-1)-r*.44)**2+((P-pts[0])@nd-.01)**2)-r*.17,.02)
        if cr:
            if cr[1]=='ears':d=sm(d,cap(S,hc+np.array([hd*.5,hd*.7,0]),hc+np.array([hd*.78,hd*1.5,-hd*.1]),hd*.2,hd*.05),.01)
            elif n in('crownpigeon','cockatoo','turaco'):d=np.minimum(d,np.maximum(np.maximum(np.abs(P[...,0])-res*.8,np.linalg.norm(P-hc-np.array([0,hd*.6,-hd*.5]),axis=-1)-cr[1]),-(P[...,1]-hc[1]-hd*.2)))
            else:d=sm(d,cap(P,hc+np.array([0,hd*.6,-hd*.2]),hc+np.array([0,hd*.6+cr[1]*(.95 if n in('peacock','peahen','monal','guira') else .5),-hd*.4-cr[1]*.75]),max(hd*.38,res*.7),res*.6),.008)
        # legs with three toes
        kx=lx*.9;kn=np.array([kx,(hip+fy)*.5,-L*.05]);d=sm(d,cap(S,np.array([lx,hip,0]),kn,max(lr*1.7,min(r*.26,q['leg']*.35+lr)),lr),lr*1.5)
        ft=np.array([kx,fy,.0]);d=np.minimum(d,cap(S,kn,ft,lr,lr))
        for a in(-.55,0,.55):d=np.minimum(d,cap(S,ft,ft+np.array([np.sin(a),0,np.cos(a)])*lr*(4.5 if q['leg']>.02 else 3),lr*.85,lr*.6))
        return d
    pad=res*3;lo=np.array([-max(r*1.15,tw)-pad,min(0,te[1]-tw*.2)-pad,min(te[2],back[2])-r*.3-pad]);hi=np.array([max(r*1.15,tw)+pad,max(hc[1]+hd+(0 if not cr or cr[1]=='ears' else cr[1])*1.05+hd*.7,tb[1]+r,te[1]+.03,C[1]+L*.5*abs(u[1])+r)+pad,max([b[2] for _,b,_,_ in lh]+[front[2]+r])+bt*2+pad])
    ax=[np.arange(l,h+res,res) for l,h in zip(lo,hi)]
    P=np.stack(np.meshgrid(*ax,indexing='ij'),-1).astype('f4');DD=f(P)
    V,F,_,_=marching_cubes(DD,0,spacing=(res,)*3);V=V+lo;e=res*.6
    N=np.stack([f(V+np.eye(3)[i]*e)-f(V-np.eye(3)[i]*e) for i in range(3)],-1);N/=np.linalg.norm(N,axis=1,keepdims=True)+1e-9
    if (np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])*N[F[:,0]]).sum()<0:F=F[:,::-1]
    # ---- feathers: colour by where you are on the bird
    base=H(q['body']);S=np.c_[np.abs(V[:,0]),V[:,1:]];rg=np.random.default_rng(len(n)*7+3)
    c=np.tile(base,(len(V),1));rel=V-C;al=rel@u/(L*.5);up=(rel-(rel@u)[:,None]*u);v=np.einsum('ij,j->i',up,np.array([0,np.cos(t),-np.sin(t)]))/r
    bodyz=np.linalg.norm(np.c_[up/r,al],axis=1)<1.5
    if q['belly']:c[bodyz&(v<-.12)]=H(q['belly'])
    if q['breast']:c[bodyz&(al>.30)&(v<.45)]=H(q['breast'])
    wing=H(q['wing']) if q['wing'] else base*.86
    w=(S[:,0]>r*.52)&(v>-.45)&(al<.55)&(al>-1.2);c[w]=wing
    fe=np.sin(al*26+v*4)*.5+.5;c[w]*=(.86+.2*fe[w])[:,None]
    if q['bar']:c[w&(np.abs(al+.32+v*.25)<.10)]=H(q['bar'])
    if q['patch']:
        if n=='bleedheart':z=(al>.62)&(v<.15)&(S[:,0]<r*.45)&bodyz
        elif n=='blackbird_r':z=w&(al>.12)&(v>-.05)
        elif n in('lacedove','bamboo'):z=(np.linalg.norm(V-pts[0],axis=1)<hd*2.2)&(S[:,0]>hd*.45)
        elif n=='flicker':z=bodyz&(al>.60)&(al<.80)&(v<.3)
        elif n in('kookaburra','greypeacock','macaw_g','korhaan','crownpigeon'):z=w&(np.abs(al-.05)<.16)
        elif n in('mandarin',):z=w&(al<-.1)&(v>.1)
        else:z=bodyz&(v>.35)&(np.abs(al-.2)<.55)
        c[z]=H(q['patch'])
    if q['rump']:c[bodyz&(al<-.45)&(v>.1)]=H(q['rump'])
    ts=(V-tb)@tdv;tz=(ts>L*.10)&(np.linalg.norm(rel/np.array([1,1,1]),axis=1)>L*.42)&(al<-.55);tc=H(q['tailc']) if q['tailc'] else (base*.8 if not q['wing'] else wing*.9);c[tz]=tc
    if tl>.3 and n not in('peacock','macaw_b','macaw_g','bluemagpie'):c[tz]*=(.72+.35*(np.sin(ts[tz]*70)>0))[:,None]
    if n=='peacock':
        # eyes down the train
        gx=np.round(V[:,0]/.052);gz=np.round((ts-(gx%2)*.045)/.09);dd=np.hypot(V[:,0]-gx*.052,ts-(gx%2)*.045-gz*.09);far=tz&(ts>.25)
        c[far&(dd<.026)]=H('8a7a2c');c[far&(dd<.018)]=H('2a9a9a');c[far&(dd<.010)]=H('141c5a')
    hz=np.linalg.norm(V-hc,axis=1);nz=np.min([np.linalg.norm(V-(a+(b-a)*np.clip(((V-a)@(b-a))/((b-a)@(b-a)+1e-9),0,1)[:,None]),axis=1) for a,b in zip(pts[:-1],pts[1:])],axis=0) if nk>.03 else np.full(len(V),9.)
    if q['neckc']:c[(nz<max(hd*1.0,r*.42))&((V[:,1]>nb[1]+(hd*.5 if nk<.2 else nk*.08)))]=H(q['neckc'])
    head=hz<hd*1.28
    if q['head']:c[head|((V-pts[-1])@np.array([0,1,.3])>0)&(hz<hd*2)]=H(q['head'])
    elif q['neckc']:c[head]=H(q['neckc'])
    fz=head&(V[:,2]>hc[2]+hd*.12)&(np.abs(V[:,1]-hc[1])<hd*(.62 if not owl else .9))
    if q['face']:c[fz]=H(q['face'])
    if owl:ring=np.linalg.norm(np.c_[S[:,0]-hd*.46,V[:,1]-hc[1]-hd*.05],axis=1);c[fz&(ring>hd*.44)&(ring<hd*.60)]=H(q['face'])*.55
    if q['cap']:c[head&(V[:,1]>hc[1]+hd*.42)]=H(q['cap'])
    if q['ruff']:c[np.abs((V-pts[0])@nd-.01)<r*.20]=np.where((np.linalg.norm(V-pts[0],axis=1)<r*.85)[:,None],H(q['ruff']),c)[np.abs((V-pts[0])@nd-.01)<r*.20]
    if cr:
        z=(V[:,1]>hc[1]+hd*(.5 if cr[1]!='ears' else .95))&((V[:,2]<hc[2]+hd*.2)|(V[:,1]>hc[1]+hd*1.02))&(hz>hd*.93);c[z]=H(cr[0])
    db=np.min([np.linalg.norm(V-(a+(b-a)*np.clip(((V-a)@(b-a))/((b-a)@(b-a)+1e-9),0,1)[:,None]),axis=1)-max(ra,rb) for a,b,ra,rb in lh],axis=0);bz=(db<res*.6)&(hz>hd*.94)&(V[:,2]>hc[2]);c[bz]=H(q['billc'])
    if q['casque']:
        z=(V[:,1]>b0[1]+bt*.75)&(V[:,2]>hc[2]-hd*.2)&(hz>hd*.9);c[z]=H(q['casque'])
    if n=='flamingo':c[bz&(V[:,1]>b0[1]-.02)]=H('f0d8cc')
    if n=='spoon':pass
    # rough feathers
    pr=np.sin(V[:,2]*900/ (1+L*8))*np.sin(V[:,0]*700/(1+L*8)+V[:,1]*500/(1+L*8));c=c*(.93+.09*rg.random((len(V),1)))*(1+.05*pr[:,None])
    if n in('guineafowl','cheer','argus','bamboo','tragopan','hornedowl','burrowing','spottedowl','willet'):c[bodyz&(rg.random(len(V))<.16)]=np.clip(base*1.7+.1,0,1)
    sg=lambda a,b:np.linalg.norm(S-(a+(b-a)*np.clip(((S-a)@(b-a))/((b-a)@(b-a)+1e-9),0,1)[:,None]),axis=1)
    ft=np.array([lx*.9,fy,0.]);kn=np.array([lx*.9,(hip+fy)*.5,-L*.05]);top=np.array([lx,hip,0.])
    lz=(V[:,1]<max(hip-r*.10,fy*3))&(np.minimum(sg(top*.45+kn*.55,kn),sg(kn,ft))<lr*1.7)|(V[:,1]<lr*3)&(V[:,2]>-lr*3)&(np.linalg.norm(S-ft,axis=1)<lr*9);c[lz&~tz]=H(q['legc'])
    ex=np.array([hd*(.80 if not owl else .46),hc[1]+hd*(.16 if not owl else .08),hc[2]+hd*(.42 if not owl else .72)]);er=max(hd*(.21 if not owl else .33),res*.95);dE=np.linalg.norm(S-ex,axis=1)
    if q['eye']!='101010':c[dE<er*1.25]=H(q['eye']);c[dE<er*.62]=.03
    else:c[dE<er]=.025
    c=c*(.80+.20*np.clip(N[:,1:2]*.7+.6,0,1))
    return V,N,F,np.clip(c,0,1),dict(back=float(C[1]+r),half=float(r),len=float(L),neck=float(hc[1]))
def wing():
    "one open wing, a metre from shoulder to tip, laid along +x: scaled and tinted by the game"
    V=[];F=[];n=9
    for i in range(n):
        t=i/(n-1);ch=.34*(1-t**2.4*.72);z0=.12-.10*t-.05*t*t
        V+=[[t,.0+.05*np.sin(t*3.1),z0],[t,.02+.05*np.sin(t*3.1),z0-ch*.4],[t,.05*np.sin(t*3.1)-.01,z0-ch]]
    for i in range(n-1):
        for j in(0,1):
            a=i*3+j;F+=[[a,a+3,a+1],[a+1,a+3,a+4]]
    V=np.array(V);F=np.array(F);N=np.tile([0,1.,0],(len(V),1));f2=F[:,::-1]+len(V)
    return np.r_[V,V],np.r_[N,-N],np.r_[F,f2],np.r_[[[.95]*3 if i%3<2 else [.55]*3 for i in range(len(V))],[[.75]*3 for _ in V]]
if __name__=='__main__':
    import json
    from multiprocessing import Pool
    names=sys.argv[1:] or list(K);g=G();m=g.mat('vc',rough=.8);info={};tot=0
    with Pool(4) as p:R=p.starmap(build,[(n,K[n]) for n in names])
    R=[(n,)+r for n,r in zip(names,R)]+[('wing',)+wing()+(None,)]
    for n,V,N,F,C,i in R:
        c=np.where(C<=.04045,C/12.92,((C+.055)/1.055)**2.4);c=np.c_[c,np.ones(len(c))];tot+=len(F)
        if i:info[n]={a:round(b,3) for a,b in i.items()};info[n]['wing']=K[n]['wing'] or K[n]['body'];info[n]['tris']=len(F)
        g.j['meshes'].append(dict(name=n,primitives=[dict(attributes=dict(POSITION=g.acc(V.astype('f4'),'VEC3',mm=True,target=34962),NORMAL=g.acc(N.astype('f4'),'VEC3',target=34962),COLOR_0=g.acc(c.astype('f4'),'VEC4',target=34962)),indices=g.acc(F.astype('u4').ravel(),'SCALAR',target=34963),material=m)]));g.j['nodes'].append(dict(name=n,mesh=len(g.j['meshes'])-1));g.j['scenes'][0]['nodes'].append(len(g.j['nodes'])-1)
    g.save(O+'birds.glb');json.dump(info,open('/home/user/park/assets/data/birds.json','w'));print(len(names),'kinds',tot,'triangles');print({n:i['tris'] for n,i in info.items()})

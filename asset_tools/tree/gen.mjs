globalThis.document={createElementNS:()=>({addEventListener(){},removeEventListener(){},style:{},set src(v){}}),createElement:()=>({getContext:()=>null,style:{}})};globalThis.self=globalThis;globalThis.Image=class{addEventListener(){}};globalThis.window=globalThis;
const {Tree,TreePreset}=await import('@dgreenheck/ez-tree');
import fs from 'fs';
const P=n=>JSON.parse(fs.readFileSync('/home/user/dl/npm/ez-tree/package/src/lib/presets/'+n+'.json'));
const mrg=(a,b)=>{for(const k in b){if(b[k]&&typeof b[k]==='object'&&!Array.isArray(b[k])){a[k]=a[k]||{};mrg(a[k],b[k])}else a[k]=b[k]}return a};
const specs={
 cottonwoodA:['ash_large',{seed:101,branch:{length:{0:36,1:34,2:17,3:6},children:{0:9,1:5,2:3},angle:{1:48,2:44},start:{1:.26,2:.25},radius:{0:3.4,1:.62}},leaves:{count:11,size:5.4,angle:40}}],
 cottonwoodB:['ash_large',{seed:733,branch:{length:{0:40,1:31,2:18,3:6},children:{0:10,1:5,2:3},angle:{1:42,2:46},start:{1:.3,2:.22},radius:{0:3.2,1:.6}},leaves:{count:11,size:5.4,angle:40}}],
 planeA:['ash_medium',{seed:55,leaves:{size:4.4}}],
 planeB:['oak_large',{seed:912}],
 planeC:['oak_medium',{seed:314}],
 small:['ash_small',{seed:77}],
 pineA:['pine_large',{seed:9,branch:{children:{0:90},length:{0:62,1:26}},leaves:{size:4.6,count:14}}],
 pineB:['pine_medium',{seed:21}],
 bush:['bush_1',{seed:5}],
};
const out={};
for(const [n,[pre,ov]] of Object.entries(specs))for(const lod of [0,1]){
  const o=mrg(P(pre),ov);
  if(lod){const c=o.leaves.count;const f=o.type==='evergreen'?.3:.24;o.leaves.count=Math.max(1,Math.round(c*f));o.leaves.size*=Math.sqrt(1/ (o.leaves.count/c))*1.0;o.leaves.billboard='single';for(const k of[0,1,2,3]){o.branch.sections[k]=Math.max(2,Math.round(o.branch.sections[k]/3));o.branch.segments[k]=k==0?5:3}}
  const t=new Tree();if(t.loadFromJson)t.loadFromJson(o);else mrg(t.options,o),t.generate();
  const g=m=>{const a=m.geometry;return{p:Array.from(a.attributes.position.array),n:Array.from(a.attributes.normal.array),u:Array.from(a.attributes.uv.array),i:Array.from(a.index.array)}};
  out[n+'_'+lod]={b:g(t.branchesMesh),l:g(t.leavesMesh),leaf:o.leaves.type,bark:o.bark.type,lsize:o.leaves.size};
  const b=out[n+'_'+lod];let my=0;for(let i=1;i<b.b.p.length;i+=3)my=Math.max(my,b.b.p[i]);console.log(n,lod,'bt',b.b.i.length/3,'lt',b.l.i.length/3,'h',my.toFixed(1),b.leaf,b.bark)}
fs.writeFileSync('/home/user/dl/trees.json',JSON.stringify(out));process.exit(0)

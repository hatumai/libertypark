shader_type sky;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
// 0 is ten past five, 1 is the sun going under, 2 is night with the moon up. evening.gd drives these.
global uniform float dusk; global uniform vec3 sun_at; global uniform vec3 moon_at;
#include "res://shaders/space.gdshaderinc"
float fb(vec2 p){ return texture(noise_t,p).r*.5+texture(noise_t,p*2.3+.17).r*.27+texture(noise_t,p*5.1+.41).r*.15+texture(noise_t,p*11.7).r*.08; }
float h31(vec3 p){ p=fract(p*vec3(.1031,.1030,.0973)); p+=dot(p,p.yxz+33.33); return fract((p.x+p.y)*p.z); }
vec3 stars(vec3 d){
	vec3 c=vec3(0.);
	for(int k=0;k<2;k++){ float n=k==0?95.0:170.0; vec3 q=d*n, i=floor(q); float r=h31(i+float(k)*17.0); if(r>.972){ vec3 o=vec3(h31(i+3.1),h31(i+7.7),h31(i+11.3))*.6+.2; float a=smoothstep(k==0?.20:.16,.02,length(q-i-o)); c+=a*mix(vec3(.75,.85,1.),vec3(1.,.86,.66),h31(i+23.))*(k==0?1.5:.7)*(.75+.25*sin(TIME*(2.+r*30.)+r*900.)); } }
	return c;
}
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.0); float S=smoothstep(.30,1.0,dusk), N=smoothstep(1.0,1.8,dusk);
	float s=max(dot(d,sun_at),0.0); float side=clamp(dot(normalize(d.xz+1e-5),normalize(sun_at.xz))*.5+.5,0.,1.);
	vec3 z=mix(vec3(.105,.255,.56),vec3(.075,.105,.30),S), h=mix(vec3(.56,.66,.74),mix(vec3(.46,.30,.46),vec3(1.05,.50,.20),side*side),S);
	vec3 c=mix(h,z,pow(smoothstep(0.,.75,y),mix(.52,.62,S)));
	c+=mix(vec3(1.,.80,.52),vec3(1.,.42,.14),S)*pow(s,6.)*mix(.16,.42,S)*(1.0-y*.4)+vec3(1.,.88,.68)*mix(vec3(1.),vec3(1.,.62,.36),S)*pow(s,90.)*.45;
	c=mix(c,mix(vec3(.80,.74,.64),mix(vec3(.62,.38,.46),vec3(1.10,.42,.12),side*side),S),exp(-y*13.)*(.28+.35*pow(s,3.)));
	vec3 nt=mix(vec3(.018,.026,.058),vec3(.0035,.0065,.021),smoothstep(0.,.55,y)); nt+=vec3(.16,.062,.05)*side*side*side*exp(-y*9.)*(1.6-.6*N)*.55;
	float mo=max(dot(d,moon_at),0.0); nt+=vec3(.10,.115,.15)*(pow(mo,40.)*.35+pow(mo,600.)*.8)*smoothstep(1.35,1.9,dusk);
	c=mix(c,nt,N); float cover=0.0;
	if(d.y>.015){ vec2 p=d.xz/(d.y+.10)*.085; float n=fb(p+vec2(.13,.52)), n2=fb(p+vec2(.13,.52)+sun_at.xz*.018);
		float cl=smoothstep(.555,.70,n)*smoothstep(.02,.16,d.y); float lit=clamp(.62+(n-n2)*5.5,.25,1.15);
		vec3 day=mix(mix(vec3(.56,.61,.70),vec3(.34,.24,.40),S),mix(vec3(1.12,1.05,.96),mix(vec3(.95,.40,.42),vec3(1.35,.62,.26),side),S),lit)+vec3(1.,.8,.5)*pow(s,8.)*.35;
		vec3 dark=vec3(.022,.027,.045)*(.6+lit)+vec3(.20,.22,.27)*pow(mo,14.)*lit*.5*smoothstep(1.35,1.9,dusk);
		cover=cl*.88; c=mix(c,mix(day,dark,N),cover*(1.0-.45*N));
		float ci=smoothstep(.50,.75,texture(noise_t,d.xz/(d.y+.25)*vec2(.05,.22)+.3).r)*.20*smoothstep(.05,.3,d.y); c=mix(c,mix(mix(vec3(.95,.95,.97),vec3(1.25,.55,.42),S),vec3(.03,.036,.06),N),ci*(1.-cl)*(1.0+S-1.6*N)); }
	if(N>.01&&!AT_CUBEMAP_PASS&&d.y>0.0){
		// the sun threw a storm that weekend; this is what was left of it, low in the north
		float a=atan(d.x,-d.z), w=smoothstep(1.25,.2,abs(a+.15)); float cu=texture(noise_t,vec2(a*.16+TIME*.0016,.31+TIME*.0008)).r, fi=texture(noise_t,vec2(a*2.1+cu*.6,TIME*.004)).r;
		float lo=.09+.12*cu; float up=smoothstep(lo,lo+.05,d.y)*exp(-max(d.y-lo,0.)*4.2)*(.35+.9*fi*fi*2.0)*smoothstep(.36,.62,cu+.12); vec3 au=mix(vec3(.10,.62,.26),vec3(.75,.10,.22),smoothstep(lo+.05,lo+.34,d.y));
		c+=au*up*w*N*.20;
		c+=stars(d)*N*(1.0-cover)*smoothstep(.02,.22,d.y)*(1.0-.75*pow(mo,30.));
		vec3 e=cross(moon_at,vec3(0.,1.,0.)); e=normalize(e); vec3 f=cross(e,moon_at); vec2 q=vec2(dot(d,e),dot(d,f))/.0215; float r=length(q);
		if(mo>.9&&r<1.15){ float face=1.0-.42*smoothstep(.42,.62,texture(noise_t,q*.11+.37).r)-.10*texture(noise_t,q*.5).r; c=mix(c,mix(vec3(1.25,.95,.62),vec3(1.25,1.18,1.02),smoothstep(1.5,2.,dusk))*face*1.3,smoothstep(1.0,.955,r)*smoothstep(1.3,1.5,dusk)); }
	}
	if(!AT_CUBEMAP_PASS){ c+=mix(vec3(1.,.90,.70),vec3(1.,.40,.12),S)*smoothstep(.99990-.00012*S,.99996-.00004*S,s)*mix(30.0,14.0,S)*(1.0-smoothstep(1.0,1.12,dusk)); }
	COLOR=cout(c);
}

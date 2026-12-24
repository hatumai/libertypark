shader_type sky;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
#include "res://shaders/space.gdshaderinc"
float fb(vec2 p){ return texture(noise_t,p).r*.5+texture(noise_t,p*2.3+.17).r*.27+texture(noise_t,p*5.1+.41).r*.15+texture(noise_t,p*11.7).r*.08; }
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.0); vec3 z=vec3(.105,.255,.56), h=vec3(.56,.66,.74);
	vec3 c=mix(h,z,pow(smoothstep(0.,.75,y),.52)); float s=max(dot(d,LIGHT0_DIRECTION),0.0);
	c+=vec3(1.,.80,.52)*pow(s,6.)*.16*(1.0-y*.4)+vec3(1.,.88,.68)*pow(s,90.)*.45; c=mix(c,vec3(.80,.74,.64),exp(-y*13.)*(.28+.35*pow(s,3.)));
	if(d.y>.015){ vec2 p=d.xz/(d.y+.10)*.085; float n=fb(p+vec2(.13,.52)), n2=fb(p+vec2(.13,.52)+LIGHT0_DIRECTION.xz*.018);
		float cl=smoothstep(.555,.70,n)*smoothstep(.02,.16,d.y); float lit=clamp(.62+(n-n2)*5.5,.25,1.15);
		c=mix(c,mix(vec3(.56,.61,.70),vec3(1.12,1.05,.96),lit)+vec3(1.,.8,.5)*pow(s,8.)*.35,cl*.88);
		float ci=smoothstep(.50,.75,texture(noise_t,d.xz/(d.y+.25)*vec2(.05,.22)+.3).r)*.20*smoothstep(.05,.3,d.y); c=mix(c,vec3(.95,.95,.97),ci*(1.-cl)); }
	if(!AT_CUBEMAP_PASS){ c+=vec3(1.,.90,.70)*smoothstep(.99990,.99996,s)*30.0; }
	COLOR=cout(c);
}

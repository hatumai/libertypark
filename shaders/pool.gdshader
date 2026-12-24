shader_type spatial;
// The swimming pool: a flat surface that looks down through clear water at tiles, lane lines and caustics.
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; uniform float depth = 1.5;
varying vec3 wp;
#include "res://shaders/caustics.gdshaderinc"
#include "res://shaders/space.gdshaderinc"
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
float hh(vec2 p){ return texture(noise_t,p*.10+vec2(TIME*.020,TIME*.013)).r*.6+texture(noise_t,p.yx*.31-vec2(TIME*.03,-TIME*.021)).r*.3; }
void fragment(){
	float d=length(VERTEX), e=.10+d*.004, k=mix(.20,.05,smoothstep(5.,60.,d)); float a=hh(wp.xz); vec3 n=normalize(vec3((a-hh(wp.xz+vec2(e,0.)))*k/e,1.0,(a-hh(wp.xz+vec2(0.,e)))*k/e));
	vec3 v=normalize(wp-CAMERA_POSITION_WORLD); vec3 r=refract(v,n,.752); vec2 q=wp.xz+r.xz/max(-r.y,.2)*depth; float path=depth/max(-r.y,.2);
	vec2 g=abs(fract(q/.30)-.5); vec2 aa=fwidth(q/.30); float tile=smoothstep(.5-.035-max(aa.x,aa.y),.5-.02,max(g.x,g.y))*(1.0-smoothstep(.25,.8,max(aa.x,aa.y)));
	float lx=abs(fract(q.x/2.5)-.5)*2.5; float lane=1.0-smoothstep(.12,.12+max(aa.x*.3,.02),lx);
	vec3 f=mix(vec3(.62,.78,.80),vec3(.40,.60,.64),tile*.6); f=mix(f,vec3(.03,.08,.22),lane*.85);
	f*=.80+1.0*caustic(noise_t,q*1.5,TIME*1.4);
	ALBEDO=cout(f*exp(-vec3(.62,.12,.075)*path)); ROUGHNESS=.05; SPECULAR=.5; NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
}

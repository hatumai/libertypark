shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; uniform vec3 sun;
varying vec3 wp; varying vec3 wn;
#include "res://shaders/space.gdshaderinc"
void vertex(){ wp=VERTEX; wn=NORMAL; }
void fragment(){
	vec3 n=normalize(wn); float d=length(wp.xz); float r=texture(noise_t,wp.xz*.00013).r, f=texture(noise_t,wp.xz*.0009).r;
	vec3 sage=vec3(.27,.235,.135), oak=vec3(.10,.135,.065), fir=vec3(.05,.085,.055), rock=vec3(.33,.30,.27);
	float e=wp.y+ (r-.5)*500.0; vec3 c=mix(sage,oak,smoothstep(250.,700.,e)*smoothstep(.35,.6,f+.15)); c=mix(c,fir,smoothstep(800.,1300.,e)*smoothstep(.4,.55,r+f*.3)); c=mix(c,rock,smoothstep(1250.,1800.,e)*.85); c=mix(c,rock,smoothstep(.80,.62,n.y)*.6);
	c=mix(mix(vec3(.10,.135,.075),vec3(.22,.21,.18),smoothstep(.5,.62,f)),c,smoothstep(20.,190.,wp.y)); float l=max(dot(n,sun),0.0); c*=vec3(1.28,1.12,.88)*l*1.75+vec3(.30,.37,.48)*.55; c*=.8+.4*f;
	float hz=1.0-exp(-d/34000.0); c=mix(c,vec3(.50,.60,.71),hz); ALBEDO=cout(c);
}

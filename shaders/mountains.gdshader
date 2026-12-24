shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable; global uniform vec3 sun_at; global uniform vec3 moon_at; global uniform float dusk;
varying vec3 wp; varying vec3 wn;
#include "res://shaders/space.gdshaderinc"
void vertex(){ wp=VERTEX; wn=NORMAL; }
void fragment(){
	vec3 n=normalize(wn); float d=length(wp.xz); float r=texture(noise_t,wp.xz*.00013).r, f=texture(noise_t,wp.xz*.0009).r;
	vec3 sage=vec3(.27,.235,.135), oak=vec3(.10,.135,.065), fir=vec3(.05,.085,.055), rock=vec3(.33,.30,.27);
	float e=wp.y+ (r-.5)*500.0; vec3 c=mix(sage,oak,smoothstep(250.,700.,e)*smoothstep(.35,.6,f+.15)); c=mix(c,fir,smoothstep(800.,1300.,e)*smoothstep(.4,.55,r+f*.3)); c=mix(c,rock,smoothstep(1250.,1800.,e)*.85); c=mix(c,rock,smoothstep(.80,.62,n.y)*.6);
	c=mix(mix(vec3(.10,.135,.075),vec3(.22,.21,.18),smoothstep(.5,.62,f)),c,smoothstep(20.,190.,wp.y)); float S=smoothstep(.30,1.0,dusk), N=smoothstep(1.0,1.8,dusk); float up=smoothstep(200.,1900.,wp.y);
	float l=max(dot(n,normalize(sun_at+vec3(0.,.10*S,0.))),0.0)*mix(1.0,1.0-smoothstep(.93,1.25,dusk+(1.0-up)*.22),S); float ml=max(dot(n,moon_at),0.0)*smoothstep(1.4,2.0,dusk);
	c=c*(mix(vec3(1.28,1.12,.88),vec3(2.1,.72,.42),S)*l*1.75+mix(mix(vec3(.30,.37,.48),vec3(.30,.24,.36),S),vec3(.020,.027,.050),N)*.55+vec3(.05,.065,.10)*ml); c*=.8+.4*f;
	float hz=1.0-exp(-d/34000.0); c=mix(c,mix(mix(vec3(.50,.60,.71),vec3(.52,.34,.42),S),vec3(.012,.017,.036),N),hz); ALBEDO=cout(c);
}

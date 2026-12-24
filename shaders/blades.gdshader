shader_type spatial;
render_mode cull_disabled, skip_vertex_transform;
uniform sampler2D height_t : filter_nearest, repeat_disable;
uniform sampler2D mask_a : filter_linear, repeat_disable;
uniform sampler2D mask_b : filter_linear, repeat_disable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform vec4 map_rect; uniform vec2 grid_n; uniform vec3 center; uniform float span=26.0;
varying float tip; varying vec3 tint; varying vec3 wpos;
#include "res://shaders/trip.gdshaderinc"
#include "res://shaders/lawn.gdshaderinc"
float hgt(vec2 p){ vec2 f=clamp((p-map_rect.xy)/2.0,vec2(0.),grid_n-1.001); ivec2 i=ivec2(floor(f)); f-=vec2(i);
	float a=texelFetch(height_t,i,0).r,b=texelFetch(height_t,i+ivec2(1,0),0).r,c=texelFetch(height_t,i+ivec2(0,1),0).r,d=texelFetch(height_t,i+ivec2(1,1),0).r;
	return f.x+f.y<1.0? a+(b-a)*f.x+(c-a)*f.y : d+(c-d)*(1.0-f.x)+(b-d)*(1.0-f.y); }
#include "res://shaders/space.gdshaderinc"
void vertex(){
	vec2 o=MODEL_MATRIX[3].xz; vec2 c=center.xz; vec2 p=mod(o-c+span*.5,span)-span*.5+c; float r=INSTANCE_CUSTOM.x;
	vec2 uv=(p-map_rect.xy)/map_rect.zw; vec4 a=textureLod(mask_a,uv,0.0),b=textureLod(mask_b,uv,0.0);
	float n1=textureLod(noise_t,p*.013,0.).r,n2=textureLod(noise_t,p*.11,0.).r;
	float ok=step(max(max(a.r,a.g),max(a.b,a.a)),.46)*step(max(b.r,max(b.g,b.a)),.46);
	float bare=smoothstep(.62,.86,b.b*.55+n2*.55); ok*=step(bare*.8,r);
	float d=length(p-c); float fade=1.0-smoothstep(span*.34,span*.5,d); float s=ok*fade*(.65+.7*INSTANCE_CUSTOM.y);
	float ca=cos(INSTANCE_CUSTOM.z*6.283),sa=sin(INSTANCE_CUSTOM.z*6.283); vec3 v=VERTEX; v.xz=mat2(vec2(ca,sa),vec2(-sa,ca))*v.xz; v*=vec3(1.0,s,1.0)*step(.001,s);
	tip=UV.y; float wv=sin(TIME*1.9+p.x*.6+p.y*.4)*.5+sin(TIME*3.7+p.y*1.7)*.25; v.x+=wv*.012*tip*tip;
	wpos=vec3(p.x,hgt(p)-.004,p.y)+v; if(trip>.005) wpos+=trip_bend(wpos,TIME)+vec3(sin(TIME*.8+p.x*.5),0.,cos(TIME*.7+p.y*.5))*.05*trip*tip*(1.0+trip_b*2.0); VERTEX=(VIEW_MATRIX*vec4(wpos,1.0)).xyz; NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(0.,1.,0.)+.25*vec3(ca,0.,sa)),0.0)).xyz);
	tint=lawn_tint(n1,n2,b.b)*(.85+.3*INSTANCE_CUSTOM.w);
}
void fragment(){ vec3 g=mix(vec3(.050,.085,.020),vec3(.150,.215,.058),tip); g*=tint; if(trip>.005) g=trip_col(g,wpos,TIME,.75); ALBEDO=cout(g); ROUGHNESS=mix(.95,.62,tip); SPECULAR=.15; BACKLIGHT=vec3(.14,.20,.035)*tip; RIM=.25*tip; RIM_TINT=.8; AO=mix(.55,1.0,tip); AO_LIGHT_AFFECT=.3; NORMAL=normalize(NORMAL); }

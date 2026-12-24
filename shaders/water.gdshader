shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D mask_a : filter_linear, repeat_disable; uniform vec4 map_rect;
// the park as seen from under the surface, drawn by mirror.gd
uniform sampler2D refl_t : filter_linear, repeat_disable; uniform mat4 refl_vp; uniform float refl_on = 0.0; uniform float refl_srgb = 0.0;
#include "res://shaders/trip.gdshaderinc"
varying vec3 wp;
float hh(vec2 p){ return texture(noise_t,p*.045+vec2(TIME*.011,TIME*.007)).r*.55+texture(noise_t,p.yx*.13-vec2(TIME*.019,-TIME*.013)).r*.32+texture(noise_t,p*.41+vec2(-TIME*.03,TIME*.035)).r*.16; }
#include "res://shaders/space.gdshaderinc"
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float d=length(VERTEX); float e=.12+d*.004; float calm=smoothstep(.30,.62,texture(noise_t,wp.xz*.007+TIME*.0012).r);
	float k=mix(.30,.075,smoothstep(4.,70.,d))*mix(.35,1.0,calm); float a=hh(wp.xz),b=hh(wp.xz+vec2(e,0.)),c=hh(wp.xz+vec2(0.,e));
	vec3 n=normalize(vec3((a-b)*k/e,1.0,(a-c)*k/e)); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
	float shore=1.0-smoothstep(.5,1.0,texture(mask_a,(wp.xz-map_rect.xy)/map_rect.zw).a);
	float fr=pow(1.0-clamp(dot(NORMAL,VIEW),0.,1.),5.0);
	vec3 deep=vec3(.017,.034,.022), sh=vec3(.075,.080,.040); vec3 wc=mix(deep,sh,shore*.8); if(trip>.005) wc=trip_col(wc+.03*trip,wp*.5,TIME,.8); ALBEDO=cout(wc); ROUGHNESS=mix(.05,.13,smoothstep(20.,120.,d)); METALLIC=0.0; SPECULAR=.55;
	ALPHA=clamp(mix(.93,.42,shore)+fr*.6,0.,1.);
	if(refl_on>.01){
		vec4 q=refl_vp*vec4(wp+vec3(n.x,0.,n.z)*(1.2+min(d*.10,5.0)),1.0); vec2 uv=q.xy/q.w*.5+.5; uv.y=1.0-uv.y;
		vec2 ed=smoothstep(vec2(-.02),vec2(.03),uv)*smoothstep(vec2(-.02),vec2(.03),1.0-uv);
		vec3 rc=texture(refl_t,clamp(uv,vec2(.002),vec2(.998))).rgb; if(refl_srgb>.5) rc=pow(rc,vec3(2.2));
		RADIANCE=vec4(rc,refl_on*ed.x*ed.y*step(0.0,q.w));
	}
}

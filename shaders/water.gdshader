shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform sampler2D mask_a : filter_linear, repeat_disable; uniform vec4 map_rect;
varying vec3 wp;
float hh(vec2 p){ return texture(noise_t,p*.045+vec2(TIME*.011,TIME*.007)).r*.55+texture(noise_t,p.yx*.13-vec2(TIME*.019,-TIME*.013)).r*.32+texture(noise_t,p*.41+vec2(-TIME*.03,TIME*.035)).r*.16; }
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
void fragment(){
	float d=length(VERTEX); float e=.12+d*.004; float k=mix(.42,.10,smoothstep(5.,90.,d)); float a=hh(wp.xz),b=hh(wp.xz+vec2(e,0.)),c=hh(wp.xz+vec2(0.,e));
	vec3 n=normalize(vec3((a-b)*k/e,1.0,(a-c)*k/e)); NORMAL=normalize((VIEW_MATRIX*vec4(n,0.0)).xyz);
	float shore=1.0-smoothstep(.5,1.0,texture(mask_a,(wp.xz-map_rect.xy)/map_rect.zw).a);
	float fr=pow(1.0-clamp(dot(NORMAL,VIEW),0.,1.),4.0);
	vec3 deep=vec3(.020,.045,.030), sh=vec3(.095,.10,.050); ALBEDO=mix(deep,sh,shore*.8); ROUGHNESS=.06; METALLIC=0.0; SPECULAR=.55;
	ALPHA=clamp(mix(.94,.62,shore)+fr*.4,0.,1.);
}

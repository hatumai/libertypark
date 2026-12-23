shader_type spatial;
uniform sampler2D mask_a : filter_linear, repeat_disable;
uniform sampler2D mask_b : filter_linear, repeat_disable;
uniform sampler2D grass_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asph_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asph_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D conc_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform vec4 map_rect; // x0 z0 w h
uniform float shade_from = 70.0;
global uniform float trip;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; }
#include "res://shaders/lawn.gdshaderinc"
void fragment(){
	vec2 uv=(wp.xz-map_rect.xy)/map_rect.zw; vec2 p=wp.xz;
	float inside=step(0.0,uv.x)*step(uv.x,1.0)*step(0.0,uv.y)*step(uv.y,1.0);
	vec4 a=texture(mask_a,uv), b=texture(mask_b,uv); a*=inside; b*=inside;
	float dist=length(VERTEX); float n1=texture(noise_t,p*.013).r, n2=texture(noise_t,p*.11).r, n3=texture(noise_t,p*.71).r;
	float can=b.b;
	vec3 g=mix(texture(grass_t,p*.62).rgb,texture(grass_t,p.yx*.171).rgb,.38);
	vec3 lawn=lawn_tint(n1,n2,can); g*=lawn; float rough=.95; vec3 nm=mix(texture(grass_n,p*.62).xyz,vec3(.5,.5,1.),smoothstep(6.,40.,dist));
	// bare, trodden soil under the big trees
	vec3 dt=mix(texture(dirt_t,p*.45).rgb,texture(dirt_t,p.yx*.13).rgb,.4);
	float bare=smoothstep(.62,.86,can*.55+n2*.55+n3*.18-.08); g=mix(g,dt*vec3(.82,.80,.72),bare*.55);
	float w=.085; float e=(n3-.5)*.10;
	float d=smoothstep(.5-w,.5+w,a.b+e*2.2); vec3 dirtc=dt*1.12; g=mix(g,dirtc,d); nm=mix(nm,texture(dirt_n,p*.45).xyz,d);
	float sand=smoothstep(.45,.55,b.a+e); g=mix(g,dt*vec3(1.35,1.28,1.12),sand);
	float gd=smoothstep(.45,.55,b.g+e); g=mix(g,dt*vec3(.45,.38,.33),gd);
	float asph=smoothstep(.485,.515,a.r); vec3 ac=mix(texture(asph_t,p*.5).rgb,texture(asph_t,p*.09).rgb,.35)*(.88+.3*n1); ac*=1.0-.35*smoothstep(.80,.83,texture(noise_t,p*.033+n2*.05).r);
	g=mix(g,ac,asph); nm=mix(nm,texture(asph_n,p*.5).xyz,asph); rough=mix(rough,.88,asph);
	float court=smoothstep(.49,.51,b.r); g=mix(g,vec3(.045,.13,.085)*(.8+.5*n2),court);
	float con=smoothstep(.485,.515,a.g); vec3 cc=mix(texture(conc_t,p*.33).rgb,texture(conc_t,p*.07).rgb,.4); cc*=.80+.32*n2;
	vec2 j=abs(fract(p/1.8)-.5); float jl=smoothstep(.489,.497,max(j.x,j.y))*(1.0-smoothstep(18.,45.,dist)); cc*=1.0-.38*jl;
	g=mix(g,cc,con); nm=mix(nm,vec3(.5,.5,1.),con); rough=mix(rough,.86,con);
	float wet=smoothstep(.47,.56,a.a); g=mix(g,vec3(.045,.05,.032),wet);
	// leaf litter
	float lit=step(.80,n3)*can*(1.0-wet)*(1.0-smoothstep(10.,40.,dist)); g=mix(g,vec3(.20,.15,.07),lit*.35);
	// canopy shade stands in for shadow maps past their range
	g*=1.0-.50*can*smoothstep(shade_from*.7,shade_from,dist)*(1.0-wet);
	ALBEDO=g; ROUGHNESS=rough; SPECULAR=.25; NORMAL_MAP=nm; NORMAL_MAP_DEPTH=.9;
}

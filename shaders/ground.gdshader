shader_type spatial;
uniform sampler2D mask_a : filter_linear, repeat_disable;
uniform sampler2D mask_b : filter_linear, repeat_disable;
uniform sampler2D grass_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
// layers: grass, asphalt, concrete, dirt. maps: occlusion, roughness, height
uniform sampler2DArray norms : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray maps : filter_linear_mipmap_anisotropic, repeat_enable;
global uniform float detail; global uniform float water_y;
uniform sampler2D asph_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D conc_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dirt_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform vec4 map_rect; // x0 z0 w h
uniform float shade_from = 70.0;
#include "res://shaders/trip.gdshaderinc"
varying vec3 wp;
#include "res://shaders/space.gdshaderinc"
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; if(trip>.005) VERTEX+=(inverse(MODEL_MATRIX)*vec4(trip_bend((MODEL_MATRIX*vec4(VERTEX,1.0)).xyz,TIME),0.0)).xyz; }
#include "res://shaders/lawn.gdshaderinc"
#include "res://shaders/caustics.gdshaderinc"
void fragment(){
	vec2 uv=(wp.xz-map_rect.xy)/map_rect.zw; vec2 p=wp.xz;
	float inside=step(0.0,uv.x)*step(uv.x,1.0)*step(0.0,uv.y)*step(uv.y,1.0);
	vec4 a=texture(mask_a,uv), b=texture(mask_b,uv); a*=inside; b*=inside;
	float dist=length(VERTEX); float n1=texture(noise_t,p*.013).r, n2=texture(noise_t,p*.11).r, n3=texture(noise_t,p*.71).r;
	float can=b.b;
	vec3 g=mix(tin(texture(grass_t,p*.62).rgb),tin(texture(grass_t,p.yx*.171).rgb),.38);
	vec3 lawn=lawn_tint(n1,n2,can); g*=lawn; float near=1.0-smoothstep(10.,55.,dist); vec3 m=texture(maps,vec3(p*.62,0.)).rgb; vec3 nm=mix(vec3(.5,.5,1.),texture(norms,vec3(p*.62,0.)).xyz,near); vec3 md=texture(maps,vec3(p*.45,3.)).rgb;
	// bare, trodden soil under the big trees
	vec3 dt=mix(tin(texture(dirt_t,p*.45).rgb),tin(texture(dirt_t,p.yx*.13).rgb),.4);
	float bare=smoothstep(.62,.86,can*.55+n2*.55+n3*.18-.08); bare*=smoothstep(.15,.6,bare+(1.0-m.b)*.5); g=mix(g,dt*vec3(.82,.80,.72),bare*.62); m=mix(m,md,bare*.6);
	float w=.085; float e=(n3-.5)*.10;
	float d=smoothstep(.5-w,.5+w,a.b+e*2.2); vec3 dirtc=dt*vec3(1.22,1.12,1.0); g=mix(g,dirtc,d); nm=mix(nm,texture(norms,vec3(p*.45,3.)).xyz,d); m=mix(m,md,d);
	float sand=smoothstep(.45,.55,b.a+e); g=mix(g,dt*vec3(1.35,1.28,1.12),sand);
	float gd=smoothstep(.45,.55,b.g+e); g=mix(g,dt*vec3(.45,.38,.33),gd);
	float asph=smoothstep(.485,.515,a.r); vec3 ac=mix(tin(texture(asph_t,p*.5).rgb),tin(texture(asph_t,p*.09).rgb),.35)*(.88+.3*n1); ac*=1.0-.35*smoothstep(.80,.83,texture(noise_t,p*.033+n2*.05).r);
	g=mix(g,ac,asph); nm=mix(nm,texture(norms,vec3(p*.5,1.)).xyz,asph); m=mix(m,texture(maps,vec3(p*.5,1.)).rgb,asph);
	float court=smoothstep(.49,.51,b.r); g=mix(g,vec3(.045,.13,.085)*(.8+.5*n2),court);
	float con=smoothstep(.485,.515,a.g); vec3 cc=mix(tin(texture(conc_t,p*.33).rgb),tin(texture(conc_t,p*.07).rgb),.4); cc*=.80+.32*n2;
	vec2 j=abs(fract(p/1.8)-.5); float jl=smoothstep(.489,.497,max(j.x,j.y))*(1.0-smoothstep(18.,45.,dist)); cc*=1.0-.38*jl;
	g=mix(g,cc,con); nm=mix(nm,mix(vec3(.5,.5,1.),texture(norms,vec3(p*.33,2.)).xyz,.35*near),con); vec3 mc=texture(maps,vec3(p*.33,2.)).rgb; mc.g-=.13*smoothstep(.50,.68,n2); mc.r*=1.0-.5*jl; m=mix(m,mc,con);
	float wet=smoothstep(.47,.56,a.a); 
	if(wet>.01){ // pond bed: pale and rippled with light at the edge, gone in the murk further out
		float dep=max(water_y-wp.y,0.0); vec3 bed=mix(dt*vec3(.80,.76,.55),vec3(.030,.036,.022),smoothstep(.05,1.1,dep));
		bed*=1.0+3.2*caustic(noise_t,p*1.15,TIME)*exp(-dep*1.6)*(1.0-smoothstep(25.,60.,dist)); g=mix(g,bed,wet); m=mix(m,vec3(1.,.9,.5),wet); }
	// leaf litter
	float lit=step(.80,n3)*can*(1.0-wet)*(1.0-smoothstep(10.,40.,dist)); g=mix(g,vec3(.20,.15,.07),lit*.35);
	// canopy shade stands in for shadow maps past their range
	g*=1.0-.50*can*smoothstep(shade_from*.7,shade_from,dist)*(1.0-wet);
	if(trip>.005) g=trip_col(g,wp,TIME,.62);
	ALBEDO=cout(g); ROUGHNESS=mix(.88,m.g,mix(.35,1.0,near)); SPECULAR=.3; NORMAL_MAP=nm; NORMAL_MAP_DEPTH=mix(.35,1.1,near); AO=mix(1.0,m.r,near*.85); AO_LIGHT_AFFECT=.30;
}

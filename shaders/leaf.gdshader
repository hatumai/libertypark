shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint = vec3(1.0); uniform float cut = 0.42; uniform float sway = 1.0;
#include "res://shaders/trip.gdshaderinc"
varying float ao; varying float rnd; varying vec3 wq;
#include "res://shaders/space.gdshaderinc"
void vertex(){
	vec3 w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; ao=COLOR.r; rnd=COLOR.b; float t=TIME;
	float g=sin(t*.6+w.x*.05+w.z*.04)*.5+.5; vec3 o=vec3(sin(t*1.3+w.x*.35+w.y*.2),sin(t*2.1+w.z*.6)*.4,cos(t*1.1+w.z*.3+w.y*.25))*.055*(.4+g);
	o+=vec3(sin(t*5.3+rnd*40.0),cos(t*6.1+rnd*30.0),sin(t*4.7+rnd*50.0))*.018*COLOR.g; VERTEX+=o*sway*clamp(VERTEX.y*.15,0.,1.);
	wq=w; if(trip>.005) VERTEX+=(inverse(MODEL_MATRIX)*vec4(trip_bend((MODEL_MATRIX*vec4(VERTEX,1.0)).xyz,TIME),0.0)).xyz;
}
void fragment(){
	vec4 c=texture(tex,UV); c.rgb=tin(c.rgb); vec2 sz=vec2(textureSize(tex,0)); float lod=max(0.0,.5*log2(max(dot(dFdx(UV*sz),dFdx(UV*sz)),dot(dFdy(UV*sz),dFdy(UV*sz)))));
	ALPHA=c.a*(1.0+lod*.28); ALPHA_SCISSOR_THRESHOLD=cut;
	vec3 a=c.rgb*tint*(.82+.36*rnd); a=mix(a,a*vec3(1.18,1.05,.7),smoothstep(.75,1.,rnd)*.6);
	if(trip>.005) a=trip_col(a,wq*.6,TIME,.55); ALBEDO=cout(a*mix(.55,1.0,ao)); AO=ao; AO_LIGHT_AFFECT=.35; float lum=dot(c.rgb,vec3(.3,.6,.1)); ROUGHNESS=clamp(.70-.55*lum,.38,.8); SPECULAR=.32; RIM=.30*ao; RIM_TINT=.75; NORMAL=normalize(NORMAL*(FRONT_FACING?1.0:1.0));
	// sun coming through the leaf: yellower than the leaf itself, strongest where it is thin and at the outside of the crown
	BACKLIGHT=pow(c.rgb,vec3(.85))*vec3(1.10,1.18,.36)*tint*(.55+.55*rnd)*ao;
}

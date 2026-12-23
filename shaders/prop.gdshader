shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float rough = 0.8; uniform float metal = 0.0; uniform float grain = 0.1;
varying vec3 wp; varying vec3 wn;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); }
void fragment(){
	vec3 c=pow(COLOR.rgb,vec3(2.2)); vec3 w=abs(wn); w/=w.x+w.y+w.z;
	float n=texture(noise_tex,wp.zy*.37).r*w.x+texture(noise_tex,wp.xz*.37).r*w.y+texture(noise_tex,wp.xy*.37).r*w.z;
	float f=texture(noise_tex,wp.zy*vec2(3.1,.7)).r*w.x+texture(noise_tex,wp.xz*3.0).r*w.y+texture(noise_tex,wp.xy*vec2(3.1,.7)).r*w.z;
	ALBEDO=c*(1.0+grain*((n-.5)*1.4+(f-.5)*1.6)); ROUGHNESS=clamp(rough+(f-.5)*.2,.04,1.0); METALLIC=metal;
	NORMAL=FRONT_FACING?NORMAL:-NORMAL;
}

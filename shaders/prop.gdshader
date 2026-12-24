shader_type spatial;
render_mode cull_disabled;
// Everything built from code. Texture comes from the object's own shape, so nothing swims when a ride turns.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D det : filter_linear_mipmap_anisotropic, repeat_enable; // normal xy, roughness, occlusion
uniform sampler2D mask_a : filter_linear, repeat_disable; uniform vec4 map_rect;
uniform float rough = 0.8; uniform float metal = 0.0; uniform float grain = 0.1;
uniform float scale = 1.0; uniform float bump = 0.5; uniform float rough_var = 0.4; uniform float rim = 0.12;
uniform float brick = 0.0; uniform float linear_col = 0.0;
global uniform float detail; global uniform float water_y;
#include "res://shaders/trip.gdshaderinc"
varying vec3 lp; varying vec3 ln; varying vec3 wp; varying vec3 wn;
#include "res://shaders/caustics.gdshaderinc"
#include "res://shaders/space.gdshaderinc"
void vertex(){ lp=VERTEX; ln=NORMAL; wp=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz; wn=normalize(MODEL_NORMAL_MATRIX*NORMAL); if(trip>.005) VERTEX+=(inverse(MODEL_MATRIX)*vec4(trip_bend((MODEL_MATRIX*vec4(VERTEX,1.0)).xyz,TIME),0.0)).xyz; }
void fragment(){
	// seen from under the pond by the reflection camera: only what stands above the water
	if(CAMERA_VISIBLE_LAYERS==2u && wp.y<water_y-.02) discard;
	vec3 c=linear_col>.5?COLOR.rgb:pow(COLOR.rgb,vec3(2.2)); vec3 w=pow(abs(ln),vec3(3.0)); w/=w.x+w.y+w.z;
	float n=texture(noise_tex,lp.zy*.37).r*w.x+texture(noise_tex,lp.xz*.37).r*w.y+texture(noise_tex,lp.xy*.37).r*w.z;
	float dist=length(VERTEX); float near=detail*(1.0-smoothstep(14.,38.,dist));
	float r=rough+(n-.5)*.22; float ao=1.0; vec3 nn=normalize(ln);
	if(near>.01){
		vec4 x=texture(det,lp.yz*scale), y=texture(det,lp.xz*scale), z=texture(det,lp.yx*scale);
		vec2 dx=x.rg*2.-1., dy=y.rg*2.-1., dz=z.rg*2.-1.; vec4 m=x*w.x+y*w.y+z*w.z;
		vec3 off=vec3(0.,dx.x,dx.y)*w.x+vec3(dy.x,0.,dy.y)*w.y+vec3(dz.y,dz.x,0.)*w.z;
		nn=normalize(nn+off*bump*near); r+=(m.b-.5)*rough_var*near; ao=mix(1.0,m.a,near*.8);
		c*=1.0+grain*near*((m.a-.8)*1.2+(m.b-.5)*-.5);
	}
	c*=1.0+grain*(n-.5)*1.6;
	if(brick>.5 && c.r>c.g*1.9 && abs(ln.y)<.4){ // red walls get courses of brick
		vec2 q=vec2(abs(ln.x)>abs(ln.z)?lp.z:lp.x,lp.y)/vec2(.215,.075); q.x+=.5*mod(floor(q.y),2.0); vec2 f=fract(q), id=floor(q);
		vec2 aa=fwidth(q)*1.2; vec2 e=min(f,1.0-f); float mort=max(1.0-smoothstep(.025,.025+max(aa.x,.02),e.x),1.0-smoothstep(.07,.07+max(aa.y,.05),e.y));
		float keep=1.0-smoothstep(.16,.42,max(aa.x,aa.y)); float h=fract(sin(dot(id,vec2(12.99,78.23)))*43758.5);
		c=mix(c,mix(c*(.72+.55*h),vec3(.36,.33,.29),mort),keep); r=mix(r,mix(.84,.97,mort),keep); ao*=1.0-.3*mort*keep;
	}
	if(trip>.005) c=trip_col(c,wp,TIME,.34);
	ALBEDO=cout(c); ROUGHNESS=clamp(r,.04,1.0); METALLIC=metal; AO=ao; AO_LIGHT_AFFECT=.25; RIM=rim; RIM_TINT=.5;
	vec3 v=normalize((VIEW_MATRIX*vec4(MODEL_NORMAL_MATRIX*nn,0.0)).xyz); NORMAL=FRONT_FACING?v:-v;
	// light bounced up off the ripples onto docks, posts and hulls
	float up=wp.y-water_y;
	if(up>-.8 && up<1.3 && dist<60.){ vec3 o=FRONT_FACING?wn:-wn; vec2 u=(wp.xz+o.xz*.7-map_rect.xy)/map_rect.zw; float wet=smoothstep(.25,.6,texture(mask_a,u).a);
		if(wet>.01) EMISSION=cout(c*vec3(1.0,.93,.76)*caustic(noise_tex,wp.xz*1.6+o.xz*wp.y*1.5,TIME)*wet*(1.0-smoothstep(.1,1.3,up))*clamp(.70-o.y*.8,0.,1.)*.55); }
}

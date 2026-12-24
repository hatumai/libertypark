shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A slow flower that opens over the whole sky.
#include "res://shaders/trip.gdshaderinc"
#include "res://shaders/space.gdshaderinc"
varying vec3 d;
void vertex(){ d=normalize(VERTEX); }
void fragment(){
	vec3 n=normalize(d); float y=max(n.y,0.0); vec2 p=n.xz/(y+.28); float r=length(p), a=atan(p.y,p.x); float v=0.0;
	for(int i=0;i<4;i++){ float f=float(i); v+=cos(a*(6.0+f*3.0)+sin(r*(3.+f)-TIME*.22)*1.4+TIME*.05*(f-1.5))*sin(r*(5.+f*2.6)-TIME*(.35+f*.07))/(1.6+f); }
	vec3 c=.5+.5*cos(6.283*(v*.35+r*.18-TIME*.025+vec3(0.,.33,.67))); float line=smoothstep(.10,.0,abs(v))*.8+smoothstep(.2,.9,v)*.45;
	ALBEDO=cout(c*line*trip*(.38+.12*trip_b)*smoothstep(.02,.30,y)); ALPHA=1.0;
}

// The afternoon, when it stops holding still. Shared by everything in the world so it all bends together.
// Trip.lift() in trip.gd repeats the height so people stay on the ground.
global uniform float trip; global uniform vec3 trip_at; global uniform float trip_b;
vec3 trip_bend(vec3 w, float t){
	vec2 r=w.xz-trip_at.xz; float d=length(r); float a=trip*smoothstep(6.,75.,d);
	float y=a*(sin(d*.10-t*.55)*.9+sin(w.x*.045+t*.30)*.7+cos(w.z*.05-t*.24)*.7);
	// tall things turn slowly round where they stand
	float h=max(w.y-trip_at.y-2.5,0.0); vec2 o=vec2(sin(t*.41+w.z*.06+h*.10),cos(t*.37+w.x*.06+h*.12))*h*.055*trip;
	return vec3(o.x,y,o.y);
}
vec3 trip_col(vec3 c, vec3 w, float t, float k){
	float n=sin(w.x*.9+sin(w.z*.7+t*.4)*2.+t*.3)+sin(w.z*1.1+sin(w.x*.8-t*.35)*2.+w.y*1.3)+.6*sin(length(w.xz-trip_at.xz)*1.7-t*1.2);
	vec3 p=.5+.5*cos(6.283*(n*.15+t*.03+vec3(0.,.33,.67))); float l=dot(c,vec3(.3,.6,.1));
	return mix(c,c*.5+p*(l*1.7+.012)*(1.0+.5*trip_b),clamp(trip*k,0.,1.));
}

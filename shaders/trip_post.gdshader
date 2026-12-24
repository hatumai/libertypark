shader_type canvas_item;
// What the eyes make of it: breathing, trails, colour running along edges, a slow kaleidoscope at the rim.
// Nothing here flashes. Every change takes seconds.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D trail : repeat_disable, filter_linear;
uniform float k = 0.0; uniform float t = 0.0; uniform float asp = 1.78;
vec3 hue(vec3 c, float a){ vec3 q=vec3(.57735); float ca=cos(a); return c*ca+cross(q,c)*sin(a)+q*dot(q,c)*(1.0-ca); }
float lum(vec3 c){ return dot(c,vec3(.3,.59,.11)); }
void fragment(){
	vec2 uv=SCREEN_UV; vec2 p=uv-.5; p.x*=asp; float r=length(p); vec2 dir=p/(r+.0001);
	vec2 w=vec2(sin(uv.y*9.+t*.7)+sin(uv.y*21.-t*.9+uv.x*6.)*.4,cos(uv.x*8.-t*.6)+cos(uv.x*17.+t*.8+uv.y*7.)*.4)*.0060;
	w+=dir*sin(r*14.-t*1.3)*.0055*smoothstep(.05,.5,r); w*=k; vec2 u=uv+w;
	float e=.0045*k*r*2.0; vec3 c=vec3(texture(screen,u+dir*e).r,texture(screen,u).g,texture(screen,u-dir*e).b);
	// eightfold rim, coming and going over a minute and a half
	float ks=k*smoothstep(.45,.9,sin(t*.07-1.0)*.5+.5)*smoothstep(.34,.72,r);
	if(ks>.01){ float seg=.7854; float f=abs(mod(atan(p.y,p.x)+t*.045,seg)-seg*.5); vec2 q=vec2(cos(f),sin(f))*r; q.x/=asp; c=mix(c,texture(screen,abs(1.0-abs(q+.5-1.0))).rgb,ks*.8); }
	float l0=lum(textureLod(screen,u,1.5).rgb), lx=lum(textureLod(screen,u+vec2(.0032,0.),1.5).rgb), ly=lum(textureLod(screen,u+vec2(0.,.0032*asp),1.5).rgb);
	float ed=clamp(length(vec2(lx-l0,ly-l0))*4.5,0.,1.);
	vec3 rb=.5+.5*cos(6.283*(l0*1.3+r*.8-t*.07+vec3(0.,.33,.67)));
	c=hue(c,k*(sin(t*.11)*.45+(l0-.45)*1.2*sin(t*.17)+r*.8*sin(t*.13)));
	c=mix(vec3(lum(c)),c,1.0+.5*k); c+=rb*ed*.42*k;
	// thin lines of colour drifting through the light parts, like water on the bottom of a pool
	float b=abs(fract(l0*4.+sin(p.x*4.+t*.21)*.35+sin(p.y*5.-t*.17)*.3+r*1.2-t*.10)-.5); c+=rb*smoothstep(.055,0.,b)*.11*k;
	vec2 s=SCREEN_UV-.5; float an=.006*k*sin(t*.09); s=mat2(vec2(cos(an),sin(an)),vec2(-sin(an),cos(an)))*s*(1.0-.010*k)+.5;
	vec3 old=hue(texture(trail,s).rgb,.10)*.955; c=mix(c,max(c,old),.62*k);
	COLOR=vec4(max(c,vec3(0.)),1.0);
}

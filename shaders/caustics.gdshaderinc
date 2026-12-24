// Net of light that ripples throw: bright where two drifting noise fields agree.
float caustic(sampler2D nt, vec2 p, float t){
	vec2 w=vec2(texture(nt,p*.11+vec2(t*.010,-t*.007)).r,texture(nt,p.yx*.11-vec2(t*.008,t*.011)).r)*.16;
	float a=texture(nt,p*.155+w+vec2(t*.013,t*.009)).r, b=texture(nt,vec2(p.x*.8-p.y*.6,p.x*.6+p.y*.8)*.170-w-vec2(t*.011,-t*.014)).r;
	float l=1.0-smoothstep(0.0,.105,abs(a-b)); return l*l*(.55+.9*a);
}

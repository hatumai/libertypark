vec3 lawn_tint(float n1,float n2,float can){
	vec3 t=mix(vec3(.88,.96,.84),vec3(1.16,1.06,.88),smoothstep(.42,.72,n1)); // July: dry patches
	t*=.86+.32*n2; return mix(t,t*vec3(.74,.86,.80),can*.8);
}

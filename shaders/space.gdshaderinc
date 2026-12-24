// The OpenGL renderer hands colour textures over undecoded and expects colours back the same way.
// All our shaders work in linear light, so wrap picture reads in tin() and results in cout().
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 tin(vec3 c){ return mix(c/12.92,pow((max(c,vec3(0.))+.055)/1.055,vec3(2.4)),step(vec3(.04045),c)); }
vec3 cout(vec3 c){ c=max(c,vec3(0.)); return mix(c*12.92,1.055*pow(c,vec3(1.0/2.4))-.055,step(vec3(.0031308),c)); }
#else
vec3 tin(vec3 c){ return c; }
vec3 cout(vec3 c){ return c; }
#endif

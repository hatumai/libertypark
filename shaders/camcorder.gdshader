shader_type canvas_item;
// Year 2000 miniDV camcorder: soft picture, colour bleed, field lines, a little noise.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float strength = 1.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = vec2(1.0 / 720.0, 1.0 / 480.0);
	float row = floor(uv.y * 480.0);
	uv.x += (hash(vec2(row, floor(TIME * 30.0))) - 0.5) * 0.0006;
	vec3 y = texture(screen, uv).rgb * 0.5 + texture(screen, uv + vec2(px.x, 0)).rgb * 0.25 + texture(screen, uv - vec2(px.x, 0)).rgb * 0.25;
	vec3 sharp = y * 1.35 - textureLod(screen, uv, 2.0).rgb * 0.35;
	vec3 c = textureLod(screen, uv + vec2(px.x * 2.0, 0), 2.6).rgb;
	float l = dot(sharp, vec3(0.299, 0.587, 0.114));
	float lc = dot(c, vec3(0.299, 0.587, 0.114));
	vec3 o = vec3(l) + (c - vec3(lc)) * 1.18;
	o = mix(o, o * vec3(1.04, 1.0, 0.93) + vec3(0.02, 0.012, 0.0), 0.8);
	o = pow(max(o, 0.0), vec3(0.93));
	o += (hash(floor(SCREEN_UV * vec2(720.0, 480.0)) + fract(TIME) * 91.0) - 0.5) * 0.045;
	o *= 0.965 + 0.035 * sin(SCREEN_UV.y * 480.0 * 3.14159);
	vec2 q = SCREEN_UV - 0.5;
	o *= 1.0 - dot(q, q) * 0.45;
	COLOR = vec4(mix(texture(screen, SCREEN_UV).rgb, o, strength), 1.0);
}

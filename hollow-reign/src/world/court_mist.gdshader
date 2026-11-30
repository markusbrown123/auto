shader_type spatial;
// Ground mist in the Courtyard's yards and passage mouths (src/world/court_dress.gd `_air_cards`; pools listed in
// data/dressing_courtyard.json): a few flat cards one over another just off the floor, drifting noise for their body,
// fading to nothing at their rim and near the lens. Lit, so it is bright where the sun reaches and dull in a wall's
// shade. COLOR.a (the instance's) is the pool's strength. Two texture reads; no depth read.
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert, specular_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color = vec3(0.8, 0.84, 0.88);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float n = texture(noise_tex, wpos.xz * 0.045 + vec2(TIME * 0.006, TIME * 0.004) + wpos.y * 0.3).r;
	float n2 = texture(noise_tex, wpos.xz * 0.13 - vec2(TIME * 0.009, 0.0) + wpos.y).r;
	float body = smoothstep(0.4, 0.78, n * 0.65 + n2 * 0.35);
	float rim = 1.0 - smoothstep(0.4, 1.0, length(q));
	float near = smoothstep(1.5, 5.0, length(VERTEX));
	ALBEDO = tint;
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALPHA = clamp(body * rim * near * COLOR.a * 0.17, 0.0, 1.0);
}

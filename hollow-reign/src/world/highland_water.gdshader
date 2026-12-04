shader_type spatial;
// Water laid on the ground in a ribbon (HighlandSights): the stream that crosses the road and the fall that takes it over
// the cliff. COLOR.r is how steep the ground is there: flat water is dark and slow with a few lines on it, steep water is
// fast and white. UV.x is across the ribbon, UV.y metres along it. `freeze` turns it to ice (the third generation's winter).
render_mode diffuse_lambert, specular_disabled, shadows_disabled, cull_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 deep : source_color = vec3(0.1, 0.27, 0.33);
uniform vec3 foam : source_color = vec3(0.93, 0.97, 1.0);
uniform vec3 sun_dir = vec3(0.6, 0.25, -0.6);
uniform vec3 haze : source_color = vec3(0.8, 0.75, 0.7);
uniform float freeze = 0.0;
// (World Builder v13, the rebuilt fortress's ravine only; 0 everywhere else) steep water falls in strands with thin water
// between them, its edges ragged: down the gorge's head the falls were one even pale sheet, a ribbon laid on the rock
uniform float strands = 0.0;

void fragment() {
	float steep = COLOR.r;
	float speed = 0.5 + steep * 4.5;
	float n = texture(noise_tex, vec2(UV.x * 0.55, UV.y * 0.06 - TIME * speed * 0.05)).r;
	float n2 = texture(noise_tex, vec2(UV.x * 1.4 + 0.3, UV.y * 0.17 - TIME * speed * 0.13)).r;
	float across = smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x);
	float f = clamp(steep * 1.25 + n * n2 * 1.5 - 0.25 + (1.0 - across) * 0.5, 0.0, 1.0);
	float a_k = 1.0;
	if (strands > 0.0) {
		float s1 = texture(noise_tex, vec2(UV.x * 1.7 + 0.17, UV.y * 0.015 - TIME * speed * 0.02)).r;
		float s2 = texture(noise_tex, vec2(UV.x * 4.3 + 0.61, UV.y * 0.04 - TIME * speed * 0.06)).r;
		float strand = smoothstep(0.38, 0.62, s1 * 0.55 + s2 * 0.45);
		float k = strands * steep;
		f = mix(f, f * (0.35 + 0.65 * strand), k);
		float edge = smoothstep(0.05, 0.4, UV.x + (s2 - 0.5) * 0.35) * (1.0 - smoothstep(0.6, 0.95, UV.x + (s1 - 0.5) * 0.35));
		a_k = mix(1.0, edge * (0.4 + 0.6 * strand), k);
	}
	vec3 c = mix(deep * (0.8 + 0.4 * n2), foam, f);
	c = mix(c, vec3(0.78, 0.88, 0.95), freeze);
	ALBEDO = c;
	EMISSION = c * (0.18 + steep * 0.22);
	ALPHA = clamp(across * mix(0.78, 0.96, steep) * a_k + freeze * 0.2, 0.0, 1.0);
}

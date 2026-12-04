shader_type spatial;
// (World Builder v11) The far citadel's pale and alloy stone under the rebuilt fortress only (KitSection.far). court_stone's
// `haze` mixed their colour toward the air's, but the scene's fog then laid the pale sky over them all the same: 300 to
// 700 m off they read near white whatever their albedo. The fog over them is this material's own: a blue-grey veil that
// thickens with distance and stops short of the sky's colour, so they stand back as distant stone. (At 0.62 of a
// darker veil they stood forward as flat blue slabs on the RTX worker.)
render_mode cull_back;

uniform vec3 stone : source_color = vec3(0.56, 0.57, 0.58);
uniform vec3 veil_col : source_color = vec3(0.6, 0.66, 0.74);
uniform float veil_k = 0.003;
uniform float veil_max = 0.8;
uniform vec3 near_tone = vec3(0.55, 0.52, 0.48);   // (v13) within 110 m, the stone's colour times this (linear)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;   // (Highland._noise_tex: weathering, not a flat colour)

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 w = abs(wn);
	w /= (w.x + w.y + w.z);
	float n = texture(noise_tex, wp.zy * 0.05).r * w.x + texture(noise_tex, wp.xz * 0.05).r * w.y + texture(noise_tex, wp.xy * 0.05).r * w.z;
	float n2 = texture(noise_tex, vec2(wp.x + wp.z, wp.y * 4.0) * 0.04 + 0.37).r;
	// tone in patches, and darker streaks run down from the heads
	vec3 col = stone * (0.78 + 0.32 * n) * (1.0 - smoothstep(0.55, 0.8, n2) * 0.3);
	// (v12) within 220 m: courses of stone a little apart in tone with a mortar line between, and dark slits in the
	// walls. The tower on the hill (75 m from the winch yard's west wall) read as one plain stone; the citadel 300 m off
	// and more is drawn as before.
	float near = 1.0 - smoothstep(110.0, 220.0, length(VERTEX));
	if (near > 0.0) {
		float cy = wp.y / 0.56;
		float course = floor(cy);
		float tone = texture(noise_tex, vec2(course * 0.137, 0.71)).r;
		float joint = 1.0 - smoothstep(0.0, 0.12, min(fract(cy), 1.0 - fract(cy)));
		float h = abs(wn.x) > abs(wn.z) ? wp.z : wp.x;
		vec2 cell = floor(vec2(h / 3.3, (wp.y + 1.3) / 5.6));
		float pick = texture(noise_tex, cell * vec2(0.173, 0.291) + 0.53).r;
		vec2 f = vec2(fract(h / 3.3), fract((wp.y + 1.3) / 5.6));
		float slit = step(0.55, pick) * step(abs(f.x - 0.5), 0.045) * step(abs(f.y - 0.5), 0.11) * step(abs(wn.y), 0.5);
		col *= mix(1.0, (0.88 + 0.22 * tone) * (1.0 - 0.32 * joint) * (1.0 - 0.85 * slit), near);
		// (v13) and in the fortress's own weathered grey: at the far citadel's pale stone, lit by the low sun, the tower
		// was still the palest thing over the hill from the outer yard, paler than the haze round it
		col *= mix(vec3(1.0), near_tone, near);
	}
	ALBEDO = col;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	FOG = vec4(veil_col, min(1.0 - exp(-length(VERTEX) * veil_k), veil_max));
}

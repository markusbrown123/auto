shader_type spatial;
// Light falling through a gap in a wall-head into the shade behind it (src/world/court_dress.gd `_air_cards`; the gaps
// are listed in data/dressing_courtyard.json): two crossed cards along the sun's own direction, added to the picture.
// UV.y runs down the beam (0 at the gap); it widens as it falls, is streaked along its length and dies before the
// ground and near the lens. COLOR.rgb is the light, COLOR.a its strength. One texture read.
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;

void fragment() {
	float x = abs(UV.x - 0.5) * 2.0 / mix(0.5, 1.0, UV.y);
	float across = 1.0 - smoothstep(0.0, 1.0, x);
	across *= across * (3.0 - 2.0 * across);
	float along = smoothstep(0.0, 0.1, UV.y) * (1.0 - smoothstep(0.5, 1.0, UV.y));
	float streak = 0.55 + 0.9 * texture(noise_tex, vec2(UV.x * 0.4 + COLOR.a * 3.0, TIME * 0.004 + UV.y * 0.04)).r;
	float near = smoothstep(1.0, 4.5, length(VERTEX));
	ALBEDO = COLOR.rgb;
	ALPHA = clamp(across * along * streak * near * COLOR.a * 0.075, 0.0, 1.0);
}

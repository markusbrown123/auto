shader_type spatial;
// (World Builder v11) The far citadel's pale and alloy stone under the rebuilt fortress only (KitSection.far). court_stone's
// `haze` mixed their colour toward the air's, but the scene's fog then laid the pale sky over them all the same: 300 to
// 700 m off they read near white whatever their albedo. The fog over them is this material's own: a blue-grey veil that
// thickens with distance and stops short of the sky's colour, so they stand back as distant stone.
render_mode cull_back;

uniform vec3 stone : source_color = vec3(0.46, 0.47, 0.48);
uniform vec3 veil_col : source_color = vec3(0.52, 0.58, 0.66);
uniform float veil_k = 0.0016;
uniform float veil_max = 0.62;

void fragment() {
	ALBEDO = stone;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	FOG = vec4(veil_col, min(1.0 - exp(-length(VERTEX) * veil_k), veil_max));
}

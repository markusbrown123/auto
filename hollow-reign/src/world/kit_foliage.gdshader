shader_type spatial;
// The World Builder's vegetation (docs/WORLD_BUILDER.md section 9): alpha cards from the two atlases of
// tools/worldkit/build_veg_atlas.py. Cut out by an alpha test (no blending: it sorts and shadows like stone), lit from
// both sides with the normal leaned to the sky so a card does not go black edge-on, a little light through the leaf.
// Wind: a vertex moves by its weight, which is the vertex colour's red (authored in Blender: 0 at a wall or a trunk,
// 1 at a twig's tip), or for batched grass (`batched`) the height up the card. A batched card takes one of the atlas's
// four cells from its instance's custom data (x) and its phase from y; its instance colour tints it.
// Nothing here is particular to this engine: the Unreal material is a masked two-sided foliage material with
// SimpleGrassWind on the same vertex colour.
render_mode cull_disabled, diffuse_burley, specular_disabled, world_vertex_coords;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float batched = 0.0;
uniform float wind = 1.0;
uniform float scissor = 0.38;
uniform float through = 0.35;
uniform float lean = 0.55;
uniform float soften = 0.0;          // leaves drawn toward one grey-green tone (0: as scanned)
// Shade: a leaf in shadow is lit by the sky through and round it, which the engine's one ambient term (made for stone
// five times as pale) leaves near black. `sky_fill` gives the leaf that light itself; 0 underground.
uniform float sky_fill = 0.3;
// (v10) A hung card's foot cut ragged (the vertex colour's green runs 0 at its head to 1 at its foot): the atlas's cells
// end in a straight line through the leaves. The colour's blue darkens a card (a skirt of it lying out in the sun).
uniform float ragged = 0.0;
// (v11) A batched tuft's foot (the lowest part of its card) darkened toward the soil it grows out of, so it goes into
// the ground and against a stone's or a wall's foot instead of standing on it as a clean card.
uniform float foot_shade = 0.0;

varying vec3 inst_tint;
varying float foot;

void vertex() {
	float w = COLOR.r;
	inst_tint = vec3(1.0);
	float phase = 0.0;
	foot = 0.0;
	if (batched > 0.5) {
		foot = UV.y;
		w = pow(1.0 - UV.y, 1.5);
		float cell = floor(clamp(INSTANCE_CUSTOM.x, 0.0, 0.999) * 4.0);
		UV = (UV + vec2(mod(cell, 2.0), floor(cell * 0.5))) * 0.5;
		phase = INSTANCE_CUSTOM.y * 6.283;
		inst_tint = COLOR.rgb;
	}
	// (world_vertex_coords: VERTEX and NORMAL are the world's here)
	float t = TIME * 1.6 + VERTEX.x * 0.6 + VERTEX.z * 0.8 + phase;
	// a slow lean and a quick flutter
	VERTEX += vec3(sin(t) * 0.06 + sin(t * 3.1) * 0.015, 0.0, cos(t * 0.8) * 0.04 + sin(t * 2.7) * 0.012) * w * wind;
	NORMAL = normalize(mix(normalize(NORMAL), vec3(0.0, 1.0, 0.0), lean));
}

void fragment() {
	vec4 c = texture(albedo_tex, UV);
	c.rgb = mix(c.rgb, vec3(dot(c.rgb, vec3(0.3, 0.55, 0.15))) * vec3(0.86, 1.0, 0.7) + 0.02, soften * smoothstep(0.0, 0.03, c.g - c.r));
	if (ragged > 0.5 && batched < 0.5) {
		c.rgb *= mix(1.0, 0.45, COLOR.b);
	}
	c.rgb *= mix(1.0, 0.3, smoothstep(0.5, 1.0, foot) * foot_shade);
	ALBEDO = c.rgb * tint * inst_tint;
	ALPHA = c.a;
	if (ragged > 0.5 && batched < 0.5) {
		float edge = 0.8 + 0.08 * sin(UV.x * 71.0) + 0.06 * sin(UV.x * 173.0 + 1.7);
		ALPHA *= 1.0 - smoothstep(edge - 0.06, edge, COLOR.g);
	}
	ALPHA_SCISSOR_THRESHOLD = scissor;
	ROUGHNESS = 0.85;
	BACKLIGHT = c.rgb * tint * through;
	EMISSION = c.rgb * tint * inst_tint * sky_fill;
}

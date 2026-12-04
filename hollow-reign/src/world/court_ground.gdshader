shader_type spatial;
// The natural ground of the continuous Courtyard (src/world/court_route.gd): turf on the gentle slopes, earth and scree
// where it steepens, bare rock on the cliffs and the ravine walls. Mapped from three sides in world space so a cliff
// face is not a smear of stretched grass. Dark and wet near the sea.
// Stage 3C (src/world/court_dress.gd): the turf has dry and lush patches, clover and stones in it, and is trodden to
// earth along the edges of the causeway (`route_lut` b: the middle of the way); earth carries pebbles; rock is bedded
// in strata, streaked dark where water runs, with lichen on its faces and moss and turf on its ledges.
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://src/world/court_common.gdshaderinc"

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D turf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D route_lut : filter_linear, repeat_disable;
uniform float has_lut = 0.0;
uniform vec3 turf_a : source_color = vec3(0.24, 0.34, 0.12);
uniform vec3 turf_b : source_color = vec3(0.42, 0.43, 0.2);
uniform vec3 turf_dry : source_color = vec3(0.5, 0.46, 0.27);
uniform vec3 earth : source_color = vec3(0.33, 0.27, 0.2);
uniform vec3 rock_tint : source_color = vec3(0.62, 0.6, 0.56);
uniform vec3 lichen : source_color = vec3(0.66, 0.64, 0.46);
uniform float sea_level = -42.0;
uniform float turf_bias = 0.0;            // > 0: rock keeps more of itself (the crags: moss only on their flattest tops)
// (World Builder v11) The rebuilt fortress only (src/world/court_route.gd `_mat`): the ravine's walls and the hill's
// steeps were the floor texture under yellow lichen and earth in blotches. Here they are grey stone in beds a hand to
// an arm deep, each bed its own tone with a dark joint over it and a lit lip under it, split by upright joints, the
// kit's tiling rock layer (`kit_detail`, tools/worldkit/build_rock_detail.py) for the grain close up, and scree and
// dark earth where a face meets gentler ground. Turf and earth keep to the gentler slopes. 3 more texture reads.
uniform float kit_rock = 0.0;
uniform sampler2D kit_detail : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

vec3 tri(sampler2D t, vec3 p, vec3 w, float s) {
	return texture(t, p.zy * s).rgb * w.x + texture(t, p.xz * s).rgb * w.y + texture(t, p.xy * s).rgb * w.z;
}

void fragment() {
	vec3 w = pow(abs(wnrm), vec3(4.0));
	w /= (w.x + w.y + w.z);
	float up = wnrm.y;
	float n1 = texture(noise_tex, wpos.xz * 0.018).r;
	float n2 = texture(noise_tex, wpos.xz * 0.11 + vec2(0.31, 0.7)).r;
	float n3 = texture(noise_tex, wpos.xz * 0.43 + vec2(0.71, 0.2)).r;
	// turf: the texture's grain under two tones that drift over tens of metres, dry patches, dark clover, stones
	vec3 g = texture(turf_tex, wpos.xz * 0.21).rgb;
	vec3 g2 = texture(turf_tex, wpos.zx * 0.067 + vec2(0.3, 0.1)).rgb;
	float gl = dot(mix(g, g2, 0.4), vec3(0.35, 0.5, 0.15));
	vec3 turf = mix(turf_a, turf_b, smoothstep(0.35, 0.65, n1 * 0.7 + n2 * 0.3)) * (0.55 + 1.2 * gl);
	turf = mix(turf, turf_dry * (0.6 + 0.9 * gl), smoothstep(0.55, 0.75, n2 * 0.6 + n3 * 0.5) * 0.7);
	turf *= mix(1.0, 0.72, smoothstep(0.6, 0.72, n3) * (1.0 - smoothstep(0.55, 0.75, n2)));
	// earth, with pebbles in it
	vec3 dirt = earth * (0.7 + 0.6 * gl) * (0.85 + 0.3 * n3);
	// rock: the texture from three sides, bedded in strata, streaked, lichen on its faces
	vec3 rock = tri(rock_tex, wpos, w, 0.09) * rock_tint;
	float bed = texture(noise_tex, vec2(wpos.x * 0.004 + wpos.z * 0.004, wpos.y * 0.09 + n1 * 0.4)).r;
	rock *= 0.78 + 0.35 * n2 + (bed - 0.5) * 0.35;
	float streak = smoothstep(0.55, 0.8, texture(noise_tex, vec2((wpos.x + wpos.z) * 0.15, wpos.y * 0.01)).r);
	rock *= 1.0 - streak * (1.0 - up) * 0.4;
	float lc = texture(noise_tex, (wpos.xy * w.z + wpos.zy * w.x + wpos.xz * w.y) * 0.07 + vec2(0.4, 0.1)).r;
	float lc2 = texture(noise_tex, (wpos.xy * w.z + wpos.zy * w.x + wpos.xz * w.y) * 0.23 + vec2(0.13, 0.77)).r;
	rock = mix(rock, lichen * (0.55 + 0.3 * n3), smoothstep(0.6, 0.7, lc * 0.6 + lc2 * 0.5) * 0.3 * (1.0 - kit_rock));
	// what the slope allows: turf where it is gentle, earth and scree as it steepens, rock on the faces
	float t_turf = smoothstep(0.62 + turf_bias, 0.8 + turf_bias, up + (n2 - 0.5) * 0.12);
	float t_earth = smoothstep(0.45 + turf_bias, 0.62 + turf_bias, up + (n1 - 0.5) * 0.1) * (1.0 - t_turf);
	// trodden earth along the causeway's edges
	if (has_lut > 0.5) {
		vec3 rt = route_at(route_lut, wpos.z);
		float off = abs(wpos.x - rt.b);
		float trod = (1.0 - smoothstep(1.4, 2.6 + n2 * 1.2, off)) * smoothstep(0.85, 0.95, up);
		trod *= step(wpos.z, 58.0) * step(-60.0, wpos.z);
		t_earth = max(t_earth, trod * 0.85 * (1.0 - t_turf * 0.15));
		t_turf *= 1.0 - trod * 0.85;
	}
	vec3 kd_n = vec3(0.5);
	if (kit_rock > 0.5) {
		// (v11) the steeps as bedded, jointed grey stone (see `kit_rock`)
		vec4 kd = texture(kit_detail, wpos.zy / 1.1) * w.x + texture(kit_detail, wpos.xz / 1.1) * w.y + texture(kit_detail, wpos.xy / 1.1) * w.z;
		vec4 kd2 = texture(kit_detail, wpos.zy / 3.7 + 0.31) * w.x + texture(kit_detail, wpos.xz / 3.7 + 0.31) * w.y + texture(kit_detail, wpos.xy / 3.7 + 0.31) * w.z;
		float along = w.x > w.z ? wpos.z : wpos.x;
		float steep = 1.0 - smoothstep(0.4, 0.75, up);
		// (the floor texture's own light and dark, ten metres across, read as pale blotches on a black face: not used.
		// Colours here are linear, as ALBEDO is: 0.075 is a mid-dark grey stone)
		// Patches of tone a few metres across instead, and the rock layer's grain at full strength)
		float pt = texture(noise_tex, vec2(along * 0.09, wpos.y * 0.14) + vec2(0.23, 0.61)).r;
		float rl = 0.075 * (0.8 + 0.4 * pt + (bed - 0.5) * 0.3) * (1.0 - streak * (1.0 - up) * 0.35);
		rock = vec3(rl, rl * 0.99, rl * 0.95) * (1.0 + (kd.a - 0.5) * 3.2 + (kd2.a - 0.5) * 2.4);
		// (beds warped in height as well as along the face curled like a map's contours: they dip and swell along it only)
		float warp = texture(noise_tex, vec2(along * 0.011, 0.53) + vec2(0.11, 0.0)).r;
		float by = wpos.y * 0.6 + along * 0.03 + warp * 2.5;
		float bi = floor(by);
		float bf = fract(by);
		float tone = fract(sin(bi * 12.9898 + 4.1) * 43758.5453);
		rock *= 1.0 + (tone - 0.5) * 0.7 * steep;
		// (a joint the same thin dark line under every bed read as a map's contours: soft, and broken along its length)
		float jv = smoothstep(0.3, 0.55, texture(noise_tex, vec2(along * 0.07, bi * 0.37)).r);
		float joint = smoothstep(0.78, 0.94, bf) * (1.0 - smoothstep(0.96, 1.0, bf)) * jv;
		float lip = (1.0 - smoothstep(0.0, 0.16, bf));
		rock *= (1.0 - joint * 0.45 * steep) * (1.0 + lip * 0.12 * steep);
		float fq = texture(noise_tex, vec2(along * 0.043, wpos.y * 0.011) + vec2(0.37, 0.11)).r;
		float crack = (1.0 - smoothstep(0.003, 0.016, abs(fq - 0.5))) * smoothstep(0.42, 0.6, texture(noise_tex, vec2(along * 0.031, wpos.y * 0.05) + vec2(0.71, 0.29)).r);
		rock *= 1.0 - crack * 0.5 * steep;
		// lichen sparse and grey, a dark wash where water runs down a face
		rock = mix(rock, vec3(0.16, 0.17, 0.13) * (0.6 + 0.3 * n3), smoothstep(0.66, 0.74, lc * 0.6 + lc2 * 0.5) * 0.25 * steep);
		// scree and dark earth at a face's foot: grey stones in it, thinning out onto the turf
		vec3 scree = mix(vec3(0.035, 0.03, 0.022), vec3(0.12, 0.115, 0.105), smoothstep(0.52, 0.6, kd.a + (kd2.a - 0.5) * 0.6)) * (0.8 + 0.4 * n3);
		dirt = mix(dirt * 0.62, scree, 0.75);
		// (at 0.72 the hill's upper slope went grey scree from the road: turf holds a little steeper than before instead)
		t_turf = smoothstep(0.64, 0.8, up + (n2 - 0.5) * 0.12);
		t_earth = smoothstep(0.5, 0.64, up + (n1 - 0.5) * 0.1) * (1.0 - t_turf);
		kd_n = kd.rgb;
		if (has_lut > 0.5) {
			vec3 rt2 = route_at(route_lut, wpos.z);
			float trod2 = (1.0 - smoothstep(1.4, 2.6 + n2 * 1.2, abs(wpos.x - rt2.b))) * smoothstep(0.85, 0.95, up) * step(wpos.z, 58.0) * step(-60.0, wpos.z);
			t_earth = max(t_earth, trod2 * 0.85 * (1.0 - t_turf * 0.15));
			t_turf *= 1.0 - trod2 * 0.85;
		}
	}
	vec3 c = mix(rock, dirt, t_earth);
	c = mix(c, turf, t_turf);
	// moss and turf on the ledges of the rock
	float ledge = smoothstep(0.35 + 0.2 * kit_rock, 0.6 + 0.1 * kit_rock, up) * (1.0 - t_turf) * (1.0 - t_earth) * smoothstep(0.4, 0.65, n2);
	c = mix(c, turf_a * (0.7 + 0.8 * gl), ledge * mix(0.7, 0.45, kit_rock));
	// wet and dark near the sea
	float wet = 1.0 - smoothstep(sea_level + 1.0, sea_level + 9.0, wpos.y);
	c *= mix(1.0, 0.55, wet);
	vec3 nm = mix(tri(rock_n, wpos, w, 0.09), texture(turf_n, wpos.xz * 0.21).rgb, t_turf);
	if (kit_rock > 0.5) {
		nm.xy = clamp(nm.xy + (kd_n.xy - 0.5) * 1.3 * (1.0 - t_turf), 0.0, 1.0);
	}
	ALBEDO = c;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = 0.8;
	ROUGHNESS = mix(0.92, 0.55, wet);
	SPECULAR = 0.3;
	METALLIC = 0.0;
}

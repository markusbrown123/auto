shader_type spatial;
// The World Builder's one surface (docs/WORLD_BUILDER.md, src/world/world_kit.gd): a tiling PBR set on UV (albedo,
// OpenGL normal, ORM = occlusion, roughness, metal), a unique mask on UV2 (R leaks, G stains or dirt, B moss or
// verdigris, A the piece's baked occlusion), and the materials pass's small detail layer (tools/make_detail.py) close up.
// It is Poly Haven's own material for Modular Fort 01 (their leaks_stains_moss group) plus our detail and occlusion,
// and nothing here is particular to this engine: the Unreal master material is the same dozen nodes
// (docs/WORLD_BUILDER.md, "Unreal").  Texture reads: 3, +1 with a mask, +1 with detail.
// `world_uv` maps floors and anything built in code from the world's x and z instead of UV (metres over `tile_m`).
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D mask_tex : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform sampler2D detail_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float uv_scale = 1.0;
uniform float world_uv = 0.0;
uniform float tile_m = 4.0;
uniform float normal_scale = 1.0;
uniform float rough_add = 0.0;
uniform float metal_mul = 1.0;
uniform float mask_on = 0.0;
uniform vec3 leaks_color : source_color = vec3(0.075, 0.1, 0.06);
uniform float leaks = 0.8;
uniform vec3 stains_color : source_color = vec3(1.0, 0.89, 0.8);
uniform float stains = 1.0;
uniform vec3 moss_color : source_color = vec3(0.23, 0.29, 0.09);
uniform float moss = 0.6;
uniform float up_moss = 0.0;
uniform vec3 up_color : source_color = vec3(0.21, 0.25, 0.1);
uniform float ao_amount = 1.0;
uniform float ao_light = 0.35;
uniform float detail = 0.0;
uniform float detail_scale = 0.8;
uniform float detail_tri = 0.0;      // scanned rock: the detail from the world's three axes, `detail_m` metres a repeat
uniform float detail_m = 1.4;
uniform vec3 ground_at = vec3(0.0);  // scanned rock set into ground: where the ground meets it, in the piece's own space,
uniform vec2 ground_slope = vec2(0.0);   // how the ground rises along the world's x and z from there,
uniform float ground_blend = 0.0;        // and how far up the rock the turf and earth creep (m; 0: none)
uniform float yard = 0.0;            // (v4) a yard's paving: grime, a walked way, moss in the joints, damp and standing water,
uniform sampler2D yard_tex : filter_linear_mipmap, repeat_enable;   // from the world's x and z (broad noise: this texture's alpha)
uniform float spec_level = 0.5;       // (a roof's slates lower it: tilted to the sun, their sheen was all that showed)
uniform float vcol = 0.0;             // (v6) a roof's slates: each its own tone, in the vertex colour
uniform float desat = 0.0;            // (v6) the maps' own colour taken out before the tint (slates and coping of the cream ashlar)
uniform vec2 roofed_a = vec2(0.0);     // (v7) a yard's paving under a vault, from z to z along the way: rain does not fall there,
uniform vec2 roofed_b = vec2(0.0);     // so little water stands (two stretches)
uniform vec4 rooms[2];                 // (v13) roofed rooms in a yard, x0, z0, x1, z1: no standing water on their floors (the
                                       // guardhouse's floor was pools under its roof)
uniform float wear = 0.0;             // (v8) dressed stone weathered from the world's axes: tone in blotches a block or two across,
                                      // rain streaks down upright faces, dirt where the piece's own occlusion is deep
uniform float damp_y = 0.0;           // (v10) a wall's foot in a wet yard: darker and wetter up to `damp_h` over `damp_y` (world y)
uniform float damp_h = 0.0;
uniform float tgrime = 0.0;             // (v10) a tower's height: darker toward its foot (`tgrime_lo`, world y), weathered at its head
uniform float tgrime_lo = 0.0;
uniform float tgrime_hi = 1.0;
uniform float way_x = 0.0;
// (v10) standing water mirrors the sky as one tint, weighted by Fresnel's law alone, at every distance (v6 to v9
// dimmed it with distance instead: a far pool read darker than a near one in the same light)
uniform float water_sky = 0.42;        // how strongly standing water mirrors the sky (v10 RTX: at 1.0 low-sun pools read as snow)
uniform vec3 water_tint : source_color = vec3(0.5, 0.58, 0.66);   // the sky low over the yards
uniform vec4 dry[24];                  // (v10) where something stands in a yard (x, z, its radius): water draws back from it
uniform int dry_n = 0;
// (v12) the yards' walls as boxes (KitSection._solid: middle, and half size), and the way to the sun: water in a wall's
// shade mirrors a third of the sky (v11: in the shade the sky's tint, at its full strength, was the brightest thing)
uniform vec4 shade_c[40];
uniform vec4 shade_s[40];
uniform int shade_n = 0;
uniform vec3 sun_to = vec3(0.0, 1.0, 0.0);
uniform vec3 emissive : source_color = vec3(0.0);
// (v11) Scanned rock close up: beds in the world's level, a hand to an arm deep, each its own tone with a dark joint over
// it and a lit lip under it, and upright joints, on what stands steep (the same beds as the ravine's walls,
// court_ground.gdshader `kit_rock`); and where it meets the ground, dark earth and scree under the turf (`soil`).
// The noise is the ground's (Highland._noise_tex, 256 grey): 3 more reads.
uniform float strata = 0.0;
uniform float soil = 0.0;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;

varying vec3 wpos;
varying vec3 wnrm;
varying float ground_h;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 g = (MODEL_MATRIX * vec4(ground_at, 1.0)).xyz;
	ground_h = wpos.y - (g.y + dot(ground_slope, wpos.xz - g.xz));
}

void fragment() {
	vec2 uv = UV * uv_scale;
	if (world_uv > 0.5) {
		// flat on what faces up or down; on an upright face along it and up it
		vec3 n = normalize(wnrm);
		vec3 su = abs(n.y) > 0.6 ? vec3(1.0, 0.0, 0.0) : normalize(vec3(-n.z, 0.0, n.x));
		vec3 sv = abs(n.y) > 0.6 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, -1.0, 0.0);
		uv = vec2(dot(wpos, su), dot(wpos, sv)) / tile_m;
		TANGENT = normalize((VIEW_MATRIX * vec4(su, 0.0)).xyz);
		BINORMAL = normalize((VIEW_MATRIX * vec4(sv, 0.0)).xyz);
	}
	vec3 alb = texture(albedo_tex, uv).rgb;
	alb = mix(alb, vec3(dot(alb, vec3(0.3, 0.5, 0.2))), desat) * tint * mix(vec3(1.0), COLOR.rgb, vcol);
	vec3 orm = texture(orm_tex, uv).rgb;
	vec3 nm = texture(normal_tex, uv).rgb;
	float r = orm.g + rough_add;
	float ao = orm.r;
	if (wear > 0.0) {
		vec3 wn = normalize(wnrm);
		float along = abs(wn.x) > abs(wn.z) ? wpos.z : wpos.x;
		// (v9: on what faces up the blotches run over x and z; along one axis alone a stair's treads were plain)
		vec2 wq = abs(wn.y) > 0.6 ? wpos.xz : vec2(along, wpos.y);
		float n1 = texture(detail_tex, wq * 0.11).a;
		float n2 = texture(detail_tex, wq * 0.37 + 0.3).a;
		float streak = texture(detail_tex, vec2(along * 0.6, wpos.y * 0.035)).a;
		alb *= 1.0 + ((n1 - 0.5) * 2.4 + (n2 - 0.5) * 1.2) * wear;
		float run = smoothstep(0.52, 0.66, streak) * (1.0 - abs(wn.y)) * wear;
		alb = mix(alb, alb * vec3(0.5, 0.47, 0.42), run * 0.55);
		r += run * 0.1;
	}
	if (tgrime > 0.0) {
		float gn = texture(detail_tex, vec2((wpos.x + wpos.z) * 0.15, wpos.y * 0.06)).a;
		float gh = clamp((wpos.y - tgrime_lo) / (tgrime_hi - tgrime_lo), 0.0, 1.0);
		float g = pow(1.0 - gh, 1.6) * (0.7 + 0.6 * gn) + smoothstep(0.82, 1.0, gh) * 0.4 * gn;
		alb *= 1.0 - tgrime * clamp(g, 0.0, 1.0);
	}
	if (damp_h > 0.0) {
		float dn = texture(detail_tex, vec2(wpos.x + wpos.z, wpos.y) * 0.4).a;
		float dmp = 1.0 - smoothstep(0.0, damp_h, wpos.y - damp_y + (dn - 0.5) * damp_h * 0.8);
		alb *= mix(1.0, 0.52, dmp);
		r -= 0.18 * dmp;
	}
	if (mask_on > 0.5) {
		vec4 m = texture(mask_tex, UV2);
		alb = mix(alb, leaks_color, m.r * leaks);
		alb = mix(alb, alb * stains_color, m.g * stains);
		alb = mix(alb, moss_color, m.b * moss);
		r = mix(r, 0.95, m.b * moss);
		ao *= m.a;
		alb = mix(alb, alb * vec3(0.42, 0.39, 0.34), clamp((1.0 - m.a) * 1.6, 0.0, 1.0) * wear);
	}
	if (up_moss > 0.0) {
		// scanned rock set into a hill: turf and moss on what faces up
		float g = smoothstep(0.45, 0.8, normalize(wnrm).y) * up_moss;
		alb = mix(alb, up_color, g);
		r = mix(r, 0.95, g);
	}
	if (detail_tri > 0.5) {
		// (v3) the scans are soft close up (one 512 cell each): a tiling rock layer from the world's axes, so it is as
		// sharp on a stretched face as on a boulder and unbroken from one rock to the next
		vec3 n = normalize(wnrm);
		vec3 bw = pow(abs(n), vec3(4.0));
		bw /= (bw.x + bw.y + bw.z);
		vec3 q = wpos / detail_m;
		// (v4: stronger within a few metres, where the scan's own cell runs out; no more samples)
		float close = 1.0 - smoothstep(3.0, 12.0, length(VERTEX));
		vec4 d = (texture(detail_tex, q.zy) * bw.x + texture(detail_tex, q.xz) * bw.y + texture(detail_tex, q.xy) * bw.z - 0.5) * detail * (1.0 + 0.9 * close);
		nm.xy = clamp(nm.xy + d.xy, 0.0, 1.0);
		r += d.z;
		alb *= 1.0 + d.w * 1.6;
		if (strata > 0.0) {
			float steep = 1.0 - smoothstep(0.5, 0.85, abs(n.y));
			float along = abs(n.x) > abs(n.z) ? wpos.z : wpos.x;
			float warp = texture(noise_tex, vec2(along * 0.013, wpos.y * 0.021) + vec2(0.11, 0.53)).r;
			float by = wpos.y * 1.25 + along * 0.045 + warp * 5.0;
			float bf = fract(by);
			float tone = fract(sin(floor(by) * 12.9898 + 4.1) * 43758.5453);
			float joint = smoothstep(0.84, 0.95, bf) * (1.0 - smoothstep(0.95, 1.0, bf));
			float lip = 1.0 - smoothstep(0.0, 0.16, bf);
			float fq = texture(noise_tex, vec2(along * 0.043, wpos.y * 0.011) + vec2(0.37, 0.11)).r;
			float crack = (1.0 - smoothstep(0.003, 0.016, abs(fq - 0.5))) * smoothstep(0.42, 0.6, texture(noise_tex, vec2(along * 0.031, wpos.y * 0.05) + vec2(0.71, 0.29)).r);
			float k = strata * steep;
			alb *= (1.0 + (tone - 0.5) * 0.3 * k) * (1.0 - joint * 0.45 * k) * (1.0 + lip * 0.12 * k) * (1.0 - crack * 0.6 * k);
			r += (joint + crack) * 0.1 * k;
			ao *= 1.0 - (joint * 0.35 + crack * 0.5) * k;
		}
		if (ground_blend > 0.0) {
			// the foot of the rock taken into the ground: turf and earth creep up it, further in the hollows of the detail
			float gb = (1.0 - smoothstep(0.0, ground_blend, ground_h + d.w * ground_blend * 1.5)) * 0.92;
			alb = mix(alb, up_color * (1.0 + d.w), gb);
			r = mix(r, 0.95, gb);
			nm.xy = mix(nm.xy, vec2(0.5), gb * 0.6);
			// (v11) under the turf, dark earth with grey scree in it where the rock goes into the ground
			float foot = (1.0 - smoothstep(0.0, ground_blend * 0.5, ground_h + d.w * ground_blend)) * soil;
			vec3 earth = mix(vec3(0.075, 0.065, 0.05), vec3(0.25, 0.24, 0.22), smoothstep(0.03, 0.09, d.w));
			alb = mix(alb, earth, foot * 0.85);
			ao *= 1.0 - foot * 0.4;
		}
	} else if (detail > 0.0) {
		vec4 d = (texture(detail_tex, uv * (world_uv > 0.5 ? tile_m : 3.3) * detail_scale) - 0.5) * detail;
		nm.xy = clamp(nm.xy + d.xy, 0.0, 1.0);
		r += d.z;
		alb *= 1.0 + d.w * 1.2;
	}
	float spec = spec_level;
	float water = 0.0;
	float far_water = 0.0;
	float sky_seen = 1.0;
	if (yard > 0.5 && wnrm.y > 0.6) {
		float a1 = texture(yard_tex, wpos.xz * 0.027).a;
		float a2 = texture(yard_tex, wpos.zx * 0.0101 + vec2(0.2, 0.9)).a;
		float worn = 1.0 - smoothstep(1.2, 3.8, abs(wpos.x - way_x));
		// (v5) the scan is cobbles set in sandy earth: in a yard the stones are cool grey, each its own tone (its number
		// is the map's blue, tools/worldkit/build_pave_ids.py; 0 between the stones), and the bed is dark, damp earth,
		// so the joints read
		float sid = orm.b;
		float stone = smoothstep(0.1, 0.24, sid);
		float lum = dot(alb, vec3(0.3, 0.5, 0.2));
		vec3 grey = mix(alb, vec3(lum), 0.85) * vec3(0.94, 0.98, 1.05);
		grey *= (0.74 + 0.5 * sid) * mix(vec3(1.05, 1.0, 0.93), vec3(0.94, 1.0, 1.07), fract(sid * 7.31));
		float weed = smoothstep(0.0, 0.03, alb.g - max(alb.r, alb.b));
		vec3 bed = mix(vec3(lum) * vec3(0.4, 0.38, 0.36), alb * 0.75, weed);
		alb = mix(bed, grey, stone);
		r = mix(0.92, r, stone);
		float joint = 1.0 - stone;
		// trodden-in dirt in broad patches, less on the walked way, which is paler and smoother
		float grime = smoothstep(0.485, 0.525, a2 * 0.6 + a1 * 0.4);
		alb = mix(alb, alb * vec3(0.6, 0.58, 0.55), grime * 0.7 * (1.0 - worn * 0.6));
		alb = mix(alb, alb * 1.1 + 0.008, worn * 0.4 * stone);
		r -= worn * 0.08;
		// moss: in the joints off the way, over whole stones in patches
		float patchy = smoothstep(0.505, 0.535, a1 * 0.5 + (1.0 - a2) * 0.5) * (1.0 - worn);
		float mossy = clamp(patchy * (0.25 + 0.75 * joint) + joint * 0.22 * (1.0 - worn), 0.0, 1.0);
		alb = mix(alb, moss_color * (0.7 + 1.2 * a1), mossy * 0.7);
		r = mix(r, 0.95, mossy * 0.7);
		// damp, and standing water in the hollows: it fills the joints first and stands round the stones before it
		// covers them (the higher a stone's number the prouder it stands), so a pool's edge is the paving's own
		// (v7: the walked way drains: under a gate it was water with stones in it)
		float level = ((a1 + a2) * 0.5 - worn * 0.011 - 0.5305) / 0.016;      // (v7: less of it in an open yard)
		float roofed = max(smoothstep(roofed_a.x - 1.5, roofed_a.x + 1.5, wpos.z) * (1.0 - smoothstep(roofed_a.y - 1.5, roofed_a.y + 1.5, wpos.z)),
			smoothstep(roofed_b.x - 1.5, roofed_b.x + 1.5, wpos.z) * (1.0 - smoothstep(roofed_b.y - 1.5, roofed_b.y + 1.5, wpos.z)));
		level -= roofed * (1.0 - smoothstep(4.0, 6.0, abs(wpos.x - way_x))) * 1.1;
		for (int i = 0; i < 2; i++) {
			vec4 rr = rooms[i];
			if (rr.z > rr.x) {
				float inr = smoothstep(rr.x - 0.2, rr.x + 0.6, wpos.x) * (1.0 - smoothstep(rr.z - 0.6, rr.z + 0.2, wpos.x))
					* smoothstep(rr.y - 0.2, rr.y + 0.6, wpos.z) * (1.0 - smoothstep(rr.w - 0.6, rr.w + 0.2, wpos.z));
				level -= inr * 1.6;
				roofed = max(roofed, inr);
			}
		}
		sky_seen = 1.0 - roofed * 0.8;      // (under a vault the water mirrors the vault, not the sky)
		// (v10) a fallen block standing in a pool read as dissolved at its foot: water draws back round what stands in it
		if (dry_n > 0 && level > -0.6) {
			for (int i = 0; i < dry_n; i++) {
				vec2 dd = wpos.xz - dry[i].xy;
				float rr = dry[i].z + 0.7;
				if (dot(dd, dd) < rr * rr) {
					level -= (1.0 - smoothstep(dry[i].z, rr, length(dd))) * 1.6;
				}
			}
		}
		float damp = smoothstep(0.0, 0.3, level);
		// (v6) far off a pool's edge is drawn softer and its mirror dimmer and less sharp: at a low angle the water showed
		// the whole sky, and a far pool, most of all one lying in shadow, was a pale blue cut-out with a hard edge
		// (v10: only the edge now; the mirror is one tint at every distance, below)
		far_water = smoothstep(5.0, 28.0, length(VERTEX));
		// (v7: a feathered edge near too, and the stones' tops show through shallow water)
		float pud = smoothstep(-0.2 * far_water, 0.24 + 0.45 * far_water, level - 0.34 - stone * (0.1 + 0.42 * sid));
		alb *= mix(1.0, 0.5, damp);
		r = mix(r, 0.42, damp);
		// (the water: dark, smooth and flat; what it shows is the sky)
		alb = mix(alb, vec3(0.03, 0.04, 0.05), pud * mix(0.88, 0.62, stone * (1.0 - smoothstep(0.5, 1.0, pud))));
		r = mix(r, 0.07, pud);
		nm = mix(nm, vec3(0.5, 0.5, 1.0), pud);
		water = pud;
	}
	SPECULAR = spec;
	ALBEDO = alb;
	ROUGHNESS = clamp(r, 0.05, 1.0);
	METALLIC = orm.b * metal_mul;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = normal_scale;
	AO = mix(mix(1.0, ao, ao_amount), 0.1, water);
	AO_LIGHT_AFFECT = ao_light;
	// (v10) the sky in standing water: one tint, by Fresnel's law (the engine's own reflection held down under it)
	// (v11: held under 0.2: at a grazing angle across the yard a pool in a wall's shade mirrored the pale sky near the
	// horizon at nearly its full strength, far brighter than the stone round it, and read as snow)
	float fres = min(0.02 + 0.98 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0), 0.2);
	float lit = 1.0;
	if (shade_n > 0 && water > 0.01) {
		// (the way from the pool to the sun through each box: how far inside it, softened over the first 0.8 m)
		vec3 inv = 1.0 / sun_to;
		for (int i = 0; i < shade_n; i++) {
			vec3 t1 = (shade_c[i].xyz - shade_s[i].xyz - wpos) * inv;
			vec3 t2 = (shade_c[i].xyz + shade_s[i].xyz - wpos) * inv;
			vec3 tn = min(t1, t2);
			vec3 tx = max(t1, t2);
			float a = max(max(tn.x, tn.y), max(tn.z, 0.0));
			float b = min(min(tx.x, tx.y), tx.z);
			lit = min(lit, 1.0 - smoothstep(0.0, 0.8, b - a));
		}
	}
	EMISSION = emissive + water_tint * fres * water_sky * sky_seen * water * mix(0.33, 1.0, lit);
}

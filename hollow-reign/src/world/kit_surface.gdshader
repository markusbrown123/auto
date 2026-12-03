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
uniform float way_x = 0.0;           // where the walked way runs (world x)
uniform vec3 emissive : source_color = vec3(0.0);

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
	vec3 alb = texture(albedo_tex, uv).rgb * tint;
	vec3 orm = texture(orm_tex, uv).rgb;
	vec3 nm = texture(normal_tex, uv).rgb;
	float r = orm.g + rough_add;
	float ao = orm.r;
	if (mask_on > 0.5) {
		vec4 m = texture(mask_tex, UV2);
		alb = mix(alb, leaks_color, m.r * leaks);
		alb = mix(alb, alb * stains_color, m.g * stains);
		alb = mix(alb, moss_color, m.b * moss);
		r = mix(r, 0.95, m.b * moss);
		ao *= m.a;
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
		if (ground_blend > 0.0) {
			// the foot of the rock taken into the ground: turf and earth creep up it, further in the hollows of the detail
			float gb = (1.0 - smoothstep(0.0, ground_blend, ground_h + d.w * ground_blend * 1.5)) * 0.92;
			alb = mix(alb, up_color * (1.0 + d.w), gb);
			r = mix(r, 0.95, gb);
			nm.xy = mix(nm.xy, vec2(0.5), gb * 0.6);
		}
	} else if (detail > 0.0) {
		vec4 d = (texture(detail_tex, uv * (world_uv > 0.5 ? tile_m : 3.3) * detail_scale) - 0.5) * detail;
		nm.xy = clamp(nm.xy + d.xy, 0.0, 1.0);
		r += d.z;
		alb *= 1.0 + d.w * 1.2;
	}
	float spec = 0.5;
	float water = 0.0;
	if (yard > 0.5 && wnrm.y > 0.6) {
		float a1 = texture(yard_tex, wpos.xz * 0.027).a;
		float a2 = texture(yard_tex, wpos.zx * 0.0101 + vec2(0.2, 0.9)).a;
		float worn = 1.0 - smoothstep(1.2, 3.8, abs(wpos.x - way_x));
		float joint = 1.0 - smoothstep(0.5, 0.9, ao);
		// trodden-in dirt in broad patches, less on the walked way, which is paler and smoother
		float grime = smoothstep(0.485, 0.525, a2 * 0.6 + a1 * 0.4);
		alb = mix(alb, alb * vec3(0.5, 0.47, 0.43), grime * 0.8 * (1.0 - worn * 0.6));
		alb = mix(alb, alb * 1.12 + 0.01, worn * 0.4);
		r -= worn * 0.08;
		// moss: in the joints everywhere off the way, over whole stones in patches
		float patchy = smoothstep(0.505, 0.535, a1 * 0.5 + (1.0 - a2) * 0.5) * (1.0 - worn);
		float mossy = clamp(patchy * (0.3 + 0.7 * joint) + joint * 0.35 * (1.0 - worn), 0.0, 1.0);
		alb = mix(alb, moss_color * (0.7 + 1.2 * a1), mossy * 0.8);
		r = mix(r, 0.95, mossy * 0.7);
		// damp, and standing water in the hollows (the joints fill first): smooth, dark, flat
		float pv = (a1 + a2) * 0.5 - worn * 0.004 + joint * 0.004;
		float damp = smoothstep(0.532, 0.545, pv);
		float pud = smoothstep(0.5455, 0.548, pv);
		alb *= mix(1.0, 0.62, damp);
		alb = mix(alb, alb * 0.6, pud);
		r = mix(r, 0.55, damp);
		r = mix(r, 0.1, pud);
		nm = mix(nm, vec3(0.5, 0.5, 1.0), pud);
		// (only the sky is there to be mirrored: its reflection is held down, or a puddle reads as a sheet of snow)
		water = pud;
	}
	SPECULAR = spec;
	ALBEDO = alb;
	ROUGHNESS = clamp(r, 0.05, 1.0);
	METALLIC = orm.b * metal_mul;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = normal_scale;
	AO = mix(1.0, ao, ao_amount) * (1.0 - 0.55 * water);
	AO_LIGHT_AFFECT = ao_light;
	EMISSION = emissive;
}

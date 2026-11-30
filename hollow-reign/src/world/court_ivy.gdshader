shader_type spatial;
// Ivy and creeper on the Courtyard's walls (src/world/court_dress.gd): a card laid flat on a wall, cut into leaves by
// a fixed alpha scissor. Leaves are cells of a grid, each a pointed oval at its own angle and size; how many grow
// thins toward the card's edges and its foot (COLOR.a; UV.y 0 at the top, where it hangs from), with tendrils below.
// COLOR.r seeds the card; COLOR.g turns some of it brown.
// Alpha-to-coverage: with MSAA the cut edge is smoothed over the samples instead of flickering between leaf and
// nothing. The scissor is lowered and the feather centred on the old threshold, so the cut-out keeps its size.
// `--oldgfx` (src/dev/old_gfx.gd) removes the define below.
#define FOLIAGE_A2C
#ifdef FOLIAGE_A2C
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, alpha_to_coverage;
#else
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#endif

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 leaf_a : source_color = vec3(0.13, 0.2, 0.07);
uniform vec3 leaf_b : source_color = vec3(0.24, 0.3, 0.1);
uniform vec3 dead : source_color = vec3(0.3, 0.2, 0.1);

float h(vec2 p) {
	p = fract(p * vec2(233.34, 851.73));
	p += dot(p, p + 23.45);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 size = max(UV2, vec2(0.5));          // metres the card covers (Batch.card), so leaves stay leaf-sized
	// coverage: dense in the body, thinning out at the sides and the foot, hanging strands
	float n = texture(noise_tex, UV * size * 0.35 + COLOR.r * 3.0).r;
	float n2 = texture(noise_tex, UV * size * 0.9 + COLOR.r * 5.0 + 0.3).r;
	float side = smoothstep(0.0, 0.22, min(UV.x, 1.0 - UV.x) + (n2 - 0.5) * 0.25);
	float strand = step(0.6, texture(noise_tex, vec2(UV.x * size.x * 1.3 + COLOR.r * 5.0, 0.2)).r);
	float body = smoothstep(0.95, 0.5, UV.y + (n - 0.5) * 0.7);
	float grow = max(body * side, strand * smoothstep(1.0, 0.55, UV.y + n * 0.2)) * COLOR.a;
	// three offset grids of leaves, each a pointed oval of its own angle, size and place in its cell; the lower layers
	// are in each other's shade, so where it grows thick it reads as a mass with depth, not a pattern of dots. Under the
	// thickest growth the gaps between leaves are the dark of the stems and the leaves behind (no wall shows through).
	float a = 0.0;
	vec2 qb = vec2(0.0);
	float rb = 0.0;
	float lit = 1.0;
	for (int layer = 0; layer < 3; layer++) {
		float fl = float(layer);
		vec2 m = UV * size * (4.2 + fl * 0.9) + fl * vec2(0.5, 0.37);
		vec2 cell = floor(m);
		vec2 f = fract(m) - 0.5;
		float r = h(cell + COLOR.r * 17.0 + fl * 13.0);
		float ang = r * 6.283;
		vec2 jit = (vec2(h(cell + 3.1 + fl), h(cell + 7.7 + fl)) - 0.5) * 0.55;
		vec2 q = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * (f + jit);
		float rad = 0.36 + 0.16 * h(cell + 11.3 + fl);
		float leaf = 1.0 - smoothstep(rad - 0.05, rad, length(q * vec2(1.0, 1.5)) + abs(q.y) * 0.25);
		float here = leaf * step(r * 0.7 + 0.12 + fl * 0.06, grow * 1.1);
		// (the upper layer is drawn over the lower: a later layer's leaf wins where there is one)
		if (here > 0.5) {
			a = 1.0;
			qb = q;
			rb = r;
			lit = 0.5 + 0.25 * fl;
		}
	}
	float core = step(0.62 + (n2 - 0.5) * 0.3, grow);
	vec3 c = mix(leaf_a, leaf_b, h(vec2(rb, 1.3)));
	c = mix(c, dead * 0.8, step(1.0 - COLOR.g * 0.12, h(vec2(rb, 5.5))));
	c *= (0.65 + 0.5 * (0.5 - qb.y) * (0.8 + 0.4 * n2)) * lit;
	if (a < 0.5 && core > 0.5) {
		a = 1.0;
		c = leaf_a * (0.22 + 0.12 * n);
		qb = vec2(0.0);
	}
	ALBEDO = c;
	ALPHA = a;
#ifdef FOLIAGE_A2C
	ALPHA_SCISSOR_THRESHOLD = 0.25;
	ALPHA_ANTIALIASING_EDGE = 0.25;
#else
	ALPHA_SCISSOR_THRESHOLD = 0.5;
#endif
	ROUGHNESS = 0.7;
	SPECULAR = 0.35;
	NORMAL_MAP = vec3(clamp(qb * 0.9 + 0.5, 0.0, 1.0), 1.0);
	BACKLIGHT = c * 0.4;
}

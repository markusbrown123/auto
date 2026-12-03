shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
// Character Builder hair, beard, brow and lash cards: alpha-tested (no sorting, depth written, so overdraw is cut by
// early Z), two-sided, with a soft strand highlight shifted along the card. `alpha_cut` thins the card with distance
// through ALPHA_SCISSOR_THRESHOLD only: there is no blending.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color = vec3(1.0);
uniform float alpha_cut = 0.35;
uniform float use_tex_color = 0.0;      // 0: the texture is a strand mask (R = shade, A = coverage); 1: the texture's own colour times tint; -1: tint only
uniform float grey = 0.0;                // share of strands that are grey (the mask's G channel numbers each strand)
uniform vec3 grey_color : source_color = vec3(0.34, 0.33, 0.31);
uniform float rough = 0.55;
uniform float shine = 0.25;
uniform vec3 flash : source_color = vec3(0.0);
uniform vec3 rim_color : source_color = vec3(0.0);
varying vec3 strand;

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	vec3 base = (use_tex_color < 0.5 && t.g < pow(grey, 2.2)) ? grey_color : tint;
	ALBEDO = use_tex_color < -0.5 ? tint : mix(base * (0.45 + 0.9 * t.r), t.rgb * tint, use_tex_color);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	ROUGHNESS = rough;
	SPECULAR = shine;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	strand = BINORMAL;
	EMISSION = flash;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float dif = clamp((ndl + 0.5) / 1.5, 0.0, 1.0);          // hair is lit well round the form
	DIFFUSE_LIGHT += dif * ATTENUATION * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float th = dot(normalize(strand), h);
	float s = pow(sqrt(max(1.0 - th * th, 0.0)), mix(120.0, 12.0, rough));
	SPECULAR_LIGHT += s * shine * clamp(ndl + 0.3, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR * 0.25;
}

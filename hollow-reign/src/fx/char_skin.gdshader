shader_type spatial;
// Character Builder skin (docs/CHARACTER_BUILDER.md). Cheap on the Mobile renderer: three texture reads, no screen
// reads, no extra passes. Subsurface is faked in light(): the diffuse term wraps round the terminator further in red
// than in blue, thin skin (ears, nostrils; the G channel of the RSA map) lets light through from behind, and the
// specular is two lobes (a broad oily one and a tight one) so the face is neither chalk nor plastic.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D rsa_tex : hint_default_white, filter_linear_mipmap, repeat_disable;   // R roughness, G thickness, B cavity
uniform float normal_scale = 1.0;
uniform float rough_scale = 1.0;
uniform float wrap = 0.38;
uniform vec3 scatter : source_color = vec3(0.86, 0.26, 0.14);
uniform float back_light = 0.55;
uniform float spec = 0.26;
uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 flash : source_color = vec3(0.0);
uniform vec3 rim_color : source_color = vec3(0.0);
varying float thick;

void fragment() {
	vec3 rsa = texture(rsa_tex, UV).rgb;
	ALBEDO = texture(albedo_tex, UV).rgb * tint;
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
	ROUGHNESS = clamp(rsa.r * rough_scale, 0.18, 1.0);
	SPECULAR = spec;
	AO = rsa.b;
	AO_LIGHT_AFFECT = 0.35;
	thick = rsa.g;
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	EMISSION = flash + rim_color * fres * 0.6;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	vec3 w = wrap * (0.6 + thick) * vec3(1.0, 0.42, 0.26);
	vec3 dif = clamp((vec3(ndl) + w) / (1.0 + w), 0.0, 1.0);
	// the band just past the terminator takes the colour of light that has been through skin
	float band = smoothstep(-0.35, 0.1, ndl) * (1.0 - smoothstep(0.1, 0.6, ndl));
	dif += scatter * band * 0.10 * wrap;
	float through = pow(clamp(dot(VIEW, -LIGHT), 0.0, 1.0), 4.0) * thick * back_light;
	DIFFUSE_LIGHT += (dif * ATTENUATION + scatter * through * min(ATTENUATION + 0.4, 1.0)) * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT);
	float ndh = clamp(dot(NORMAL, h), 0.0, 1.0);
	float nl = clamp(ndl, 0.0, 1.0);
	float r1 = max(ROUGHNESS, 0.2);
	float r2 = max(ROUGHNESS * 0.55, 0.12);
	float a1 = r1 * r1; float a2 = r2 * r2;
	float d1 = a1 * a1 / (PI * pow(ndh * ndh * (a1 * a1 - 1.0) + 1.0, 2.0));
	float d2 = a2 * a2 / (PI * pow(ndh * ndh * (a2 * a2 - 1.0) + 1.0, 2.0));
	float f = 0.028 + 0.972 * pow(1.0 - clamp(dot(VIEW, h), 0.0, 1.0), 5.0);
	SPECULAR_LIGHT += (d1 * 0.75 + d2 * 0.25) * f * nl * ATTENUATION * LIGHT_COLOR * SPECULAR_AMOUNT * (spec / 0.34) * 0.25;
}

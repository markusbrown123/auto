shader_type spatial;
// Character Builder eye: MakeHuman's eye texture on a low-poly ball. The cornea is a tight highlight over the iris and
// a softer wet one over the white; the top of the ball is darkened as the lid and lashes shade it.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec3 tint : source_color = vec3(1.0);
uniform float lid_shade = 0.55;
uniform vec3 flash : source_color = vec3(0.0);
uniform vec3 rim_color : source_color = vec3(0.0);
varying float up;

void vertex() {
	up = NORMAL.y;
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	float white = smoothstep(0.55, 0.8, min(t.r, min(t.g, t.b)));
	float lum = dot(t.rgb, vec3(0.33));
	ALBEDO = mix(mix(t.rgb, vec3(lum), 0.5) * tint * 0.6, vec3(0.98, 0.90, 0.85) * lum, white) * mix(1.0, 1.0 - lid_shade, smoothstep(0.0, 0.75, up));
	ROUGHNESS = mix(0.06, 0.35, white);
	SPECULAR = mix(0.6, 0.3, white);
	EMISSION = flash;
}

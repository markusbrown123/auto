shader_type spatial;
// Hollow Reign surface shader for generated (Tripo PBR) models.
// Same texture reads as StandardMaterial3D (albedo, normal, packed ORM), but roughness and metallic
// are clamped per pixel into a range chosen by asset class, so nothing renders as liquid chrome
// or wet plastic. Optional fresnel rim keeps a figure readable against a dark arena.
// Cost: 3 texture samples, no extra passes. Works on the Mobile renderer.
// Materials pass (docs/GRAPHICS_AUDIT.md section 16), all off at their defaults so `--oldmat` is the shader as it was:
//  ao_amount    the occlusion baked into the ORM's red channel by tools/bake_ao.py; ao_light is how much of it also
//               dims direct light (there is no other contact shadow on the Mobile renderer)
//  metal_snap   a surface is a metal or it is not: the generated metal map's in-between values (grey paint over a
//               weak mirror) are pushed to one side or the other
//  detail       a small tiling layer (tools/make_detail.py: normal, roughness, brightness about their means) added to
//               the model's own maps, detail_a on metal and detail_b on the rest; its mip levels fade it with distance
//               (2 more texture samples)
render_mode diffuse_burley, specular_schlick_ggx; //CULL

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float normal_scale = 1.0;
uniform float rough_min = 0.32;
uniform float rough_max = 1.0;
uniform float metal_max = 0.85;
uniform float spec = 0.4;
uniform vec3 rim_color : source_color = vec3(0.0);
uniform float rim_power = 3.0;
uniform vec3 flash : source_color = vec3(0.0);
uniform vec3 emissive : source_color = vec3(0.0);
uniform sampler2D emissive_tex : source_color, hint_default_black, filter_linear_mipmap;
uniform float ao_amount = 0.0;
uniform float ao_light = 0.0;
uniform float metal_snap = 0.0;
uniform float detail = 0.0;
uniform sampler2D detail_a : filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_b : filter_linear_mipmap, repeat_enable;
uniform vec2 detail_scale = vec2(14.0, 22.0);

void fragment() {
	vec4 a = texture(albedo_tex, UV);
	vec3 orm = texture(orm_tex, UV).rgb;
	vec3 alb = a.rgb * tint.rgb;
	float r = clamp(orm.g, rough_min, rough_max);
	float metal = min(mix(orm.b, smoothstep(0.3, 0.55, orm.b), metal_snap), metal_max);
	vec3 nm = texture(normal_tex, UV).rgb;
	if (detail > 0.0) {
		vec4 d = (mix(texture(detail_b, UV * detail_scale.y), texture(detail_a, UV * detail_scale.x), smoothstep(0.3, 0.6, metal)) - 0.5) * detail;
		nm.xy = clamp(nm.xy + d.xy, 0.0, 1.0);
		r = clamp(r + d.z * 1.2, rough_min, rough_max);
		alb *= 1.0 + d.w * 1.4;
	}
	ALBEDO = alb;
	ROUGHNESS = r;
	METALLIC = metal;
	SPECULAR = spec;
	NORMAL_MAP = nm;
	AO = mix(1.0, orm.r, ao_amount);
	AO_LIGHT_AFFECT = ao_light;
	NORMAL_MAP_DEPTH = normal_scale;
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	EMISSION = flash + rim_color * rim + emissive * texture(emissive_tex, UV).rgb;
}

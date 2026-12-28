shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 gem_color : source_color = vec4(0.05, 0.80, 0.24, 1.0);
uniform vec4 deep_color : source_color = vec4(0.01, 0.18, 0.04, 1.0);
uniform vec4 core_color : source_color = vec4(0.52, 1.0, 0.62, 1.0);
uniform vec4 rim_color : source_color = vec4(0.86, 1.0, 0.90, 1.0);

uniform float roughness : hint_range(0.0, 0.5, 0.005) = 0.04;
uniform float metallic : hint_range(0.0, 1.0, 0.01) = 0.08;
uniform float specular_strength : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform float clearcoat_amount : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform float clearcoat_rough : hint_range(0.0, 0.5, 0.005) = 0.02;

uniform float fresnel_power : hint_range(0.5, 8.0, 0.1) = 3.2;
uniform float fresnel_intensity : hint_range(0.0, 4.0, 0.05) = 1.35;
uniform float refraction_depth : hint_range(0.0, 2.0, 0.05) = 0.75;
uniform float facet_sparkle : hint_range(0.0, 3.0, 0.05) = 0.9;
uniform float dispersion_strength : hint_range(0.0, 2.0, 0.05) = 0.28;
uniform float inner_glow : hint_range(0.0, 3.0, 0.05) = 0.35;

varying vec3 local_pos;
varying vec3 local_nrm;

void vertex() {
	local_pos = VERTEX;
	local_nrm = NORMAL;
}

float crystal_caustic(vec3 dir) {
	vec3 a1 = normalize(vec3(0.577, 0.577, 0.577));
	vec3 a2 = normalize(vec3(-0.707, 0.500, 0.500));
	vec3 a3 = normalize(vec3(0.408, -0.816, 0.408));
	vec3 a4 = normalize(vec3(0.0, 0.707, -0.707));

	float p1 = pow(abs(dot(dir, a1)), 10.0);
	float p2 = pow(abs(dot(dir, a2)), 14.0);
	float p3 = pow(abs(dot(dir, a3)), 18.0);
	float p4 = pow(abs(dot(dir, a4)), 12.0);
	return clamp((p1 + p2 * 0.9 + p3 * 1.1 + p4 * 0.85) * 0.85, 0.0, 2.0);
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 v = normalize(VIEW);
	float ndotv = clamp(dot(n, v), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, fresnel_power);

	// World-space refracted ray through a crown-cut crystal (IOR ~ 1.58-1.77)
	vec3 refr_v = refract(-v, n, 1.0 / 1.58);
	vec3 refl_v = reflect(-v, n);
	vec3 refr_w = normalize((INV_VIEW_MATRIX * vec4(refr_v, 0.0)).xyz);
	vec3 refl_w = normalize((INV_VIEW_MATRIX * vec4(refl_v, 0.0)).xyz);

	// Internal facet reflections & dispersion ("fire")
	float inner_r = crystal_caustic(refr_w);
	float inner_g = crystal_caustic(normalize(refr_w + n * 0.035));
	float inner_b = crystal_caustic(normalize(refr_w + n * 0.070));
	float surf_glint = crystal_caustic(refl_w);

	// Optical crystal body depth: dark saturated table edges, radiant internal facets
	float depth_mix = clamp(pow(ndotv, 0.65) * 0.78 + inner_g * 0.35 * refraction_depth, 0.0, 1.0);
	vec3 crystal_body = mix(deep_color.rgb, gem_color.rgb, depth_mix);

	// Bright internal facet core bounce + subtle prismatic dispersion
	vec3 dispersion = vec3(inner_r, inner_g, inner_b) * dispersion_strength;
	vec3 facet_light = core_color.rgb * (inner_g * facet_sparkle + surf_glint * 0.45 * facet_sparkle);

	// Crisp Fresnel edge brilliance
	vec3 rim_light = rim_color.rgb * fresnel * fresnel_intensity;

	// Subtle crown-sky reflection bounce on upper facets
	float sky_factor = smoothstep(-0.2, 0.85, refl_w.y);
	vec3 coat_tint = mix(deep_color.rgb * 0.3, rim_color.rgb * 0.35, sky_factor);

	ALBEDO = crystal_body + coat_tint * 0.25;
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = specular_strength;
	CLEARCOAT = clearcoat_amount;
	CLEARCOAT_ROUGHNESS = clearcoat_rough;
	EMISSION = crystal_body * inner_glow + facet_light + dispersion + rim_light * 0.55;
}

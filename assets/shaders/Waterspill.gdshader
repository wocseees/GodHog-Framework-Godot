shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;

instance uniform vec4 spill_params = vec4(1.0, 1.0, 0.0, 0.0);
instance uniform vec4 spill_shape = vec4(1.0, 1.0, 0.1, 0.0);

uniform vec3 shallow_color : source_color = vec3(0.14, 0.78, 0.88);
uniform vec3 sky_reflect_color : source_color = vec3(0.62, 0.89, 1.0);
uniform vec3 sun_color : source_color = vec3(0.98, 0.995, 1.0);
uniform vec3 sun_dir = vec3(0.2, 0.8, 0.55);

uniform sampler2D screen_texture : hint_screen_texture, filter_linear, repeat_disable;

void fragment() {
	float spread = clamp(spill_params.x, 0.0, 1.0);
	float alpha_fade = clamp(spill_params.y, 0.0, 1.0);
	float seed = spill_params.z;
	float age = spill_params.w;

	if (alpha_fade <= 0.005 || spread <= 0.005) {
		discard;
	}

	vec2 p = (UV - 0.5) * 2.0;
	p.x /= max(spill_shape.x, 0.25);
	p.y /= max(spill_shape.y, 0.25);

	float angle = atan(p.y, p.x);
	float lobe = 0.0;
	lobe += sin(angle * 3.0 + seed * 6.283) * 0.11;
	lobe += sin(angle * 5.0 - seed * 11.4) * 0.065;
	lobe += cos(angle * 7.0 + seed * 19.7) * 0.035;
	float r = length(p);
	float eased = 1.0 - pow(1.0 - spread, 3.0);
	float max_r = mix(0.2, 0.78, eased) * (1.0 + lobe);
	float dist_edge = max_r - r;

	if (dist_edge <= 0.0) {
		discard;
	}

	float body_mask = smoothstep(0.0, 0.08, dist_edge);
	float ripple_ring = sin((r - age * 1.45) * 26.0) * exp(-abs(r - age * 0.9) * 3.5) * exp(-age * 1.8) * spill_shape.z;
	vec2 dir_r = r > 0.001 ? p / r : vec2(0.0);
	float meniscus = smoothstep(0.14, 0.0, dist_edge);

	vec2 n_xz = dir_r * (meniscus * 0.45 + ripple_ring * 0.9);
	vec3 world_n = normalize(vec3(-n_xz.x, 1.0, -n_xz.y));
	vec3 view_n = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);
	NORMAL = normalize(mix(NORMAL, view_n, 0.9));

	vec2 ruv = clamp(SCREEN_UV + n_xz * 0.015, vec2(0.001), vec2(0.999));
	vec3 ground_col = textureLod(screen_texture, ruv, 0.0).rgb * vec3(0.62, 0.72, 0.8);

	vec3 v_view = normalize(-VERTEX);
	vec3 n_view = normalize(NORMAL);
	vec3 l_view = normalize((VIEW_MATRIX * vec4(normalize(sun_dir), 0.0)).xyz);
	vec3 h_view = normalize(l_view + v_view);

	float fresnel = 0.06 + 0.94 * pow(1.0 - clamp(dot(n_view, v_view), 0.0, 1.0), 3.6);
	float spec = pow(max(dot(n_view, h_view), 0.0), 180.0) * 1.4;

	vec3 puddle_col = mix(ground_col, shallow_color * 0.72 + sky_reflect_color * 0.35, 0.25 + fresnel * 0.55);
	puddle_col = mix(puddle_col, vec3(0.92, 0.98, 1.0), meniscus * 0.32 * (1.0 - spread * 0.4));
	puddle_col += sun_color * spec;

	ALBEDO = puddle_col;
	ROUGHNESS = 0.04;
	METALLIC = 0.06;
	SPECULAR = 0.95;
	ALPHA = body_mask * alpha_fade * (0.58 + 0.36 * fresnel);
}

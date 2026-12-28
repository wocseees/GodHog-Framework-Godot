shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float blur_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 blur_direction = vec2(0.0, 0.0);
uniform float radial_factor : hint_range(0.0, 1.0) = 0.6;
uniform int samples : hint_range(2, 12) = 8;

void fragment() {
	vec2 uv = clamp(SCREEN_UV, vec2(0.001), vec2(0.999));
	if (blur_strength <= 0.002) {
		COLOR = texture(screen_texture, uv);
		COLOR.a = 1.0;
	} else {
		vec2 radial_dir = uv - vec2(0.5);
		float edge_dist = length(radial_dir);
		vec2 radial_blur = radial_dir * smoothstep(0.04, 0.68, edge_dist) * radial_factor;
		vec2 blur_vec = (blur_direction * (1.0 - radial_factor) + radial_blur) * blur_strength * 0.036;

		vec4 color = vec4(0.0);
		float total_weight = 0.0;
		float denom = max(float(samples - 1), 1.0);

		for (int i = 0; i < samples; i++) {
			float t = float(i) / denom - 0.5;
			float weight = max(1.0 - abs(t) * 1.28, 0.15);
			vec2 sample_uv = clamp(uv + blur_vec * t, vec2(0.001), vec2(0.999));
			color += texture(screen_texture, sample_uv) * weight;
			total_weight += weight;
		}

		vec3 result = (color / max(total_weight, 0.001)).rgb;

		// Subtle Sonic Unleashed peripheral radial speed-lines during Boost/Dash
		float angle = atan(radial_dir.y, radial_dir.x);
		float ray_a = pow(0.5 + 0.5 * sin(angle * 48.0 + floor(TIME * 24.0) * 1.7), 6.0);
		float ray_b = pow(0.5 + 0.5 * sin(angle * 84.0 - floor(TIME * 32.0) * 2.3), 8.0);
		float edge_mask = smoothstep(0.32, 0.72, edge_dist);
		float boost_mask = smoothstep(0.14, 0.52, blur_strength) * radial_factor;
		float line_alpha = clamp((ray_a * 0.55 + ray_b * 0.75) * edge_mask * boost_mask * 0.42, 0.0, 0.35);
		result += vec3(0.58, 0.88, 1.0) * line_alpha;

		COLOR = vec4(result, 1.0);
	}
}

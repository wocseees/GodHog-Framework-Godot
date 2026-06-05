shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 color : source_color = vec4(1.0, 0.5, 0.0, 1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float glow_intensity : hint_range(0.0, 10.0) = 6.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float dist = length(uv);

	float ring = smoothstep(progress - 0.15, progress, dist) * (1.0 - smoothstep(progress, progress + 0.05, dist));
	float core = smoothstep(0.0, progress * 0.5, 1.0 - dist) * (1.0 - progress);

	float noise = hash(floor(uv * 12.0 + progress * 8.0));
	float sparks = step(0.6, noise) * step(dist, progress + 0.1) * (1.0 - progress);

	float alpha = clamp(ring * 2.0 + core + sparks * 0.8, 0.0, 1.0);
	alpha *= (1.0 - progress);
	if (alpha < 0.01) discard;

	vec3 hot = mix(vec3(1.0, 1.0, 0.5), color.rgb, dist);
	vec3 final_color = mix(hot, color.rgb, progress) * (1.0 + sparks);

	ALBEDO = final_color;
	EMISSION = final_color * glow_intensity;
	ALPHA = alpha;
}
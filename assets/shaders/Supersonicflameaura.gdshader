shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec4 core_color : source_color = vec4(1.0, 0.72, 0.12, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.68, 1.0);
uniform float aura_intensity : hint_range(0.0, 3.0) = 1.0;
uniform float rise_speed : hint_range(0.1, 8.0) = 3.2;
uniform float noise_scale : hint_range(1.0, 12.0) = 4.2;
uniform float flame_wobble : hint_range(0.0, 0.25) = 0.055;

float hash3(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453123);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);

	float n000 = hash3(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash3(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash3(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash3(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash3(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash3(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash3(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash3(i + vec3(1.0, 1.0, 1.0));

	float nx00 = mix(n000, n100, u.x);
	float nx10 = mix(n010, n110, u.x);
	float nx01 = mix(n001, n101, u.x);
	float nx11 = mix(n011, n111, u.x);

	float nxy0 = mix(nx00, nx10, u.y);
	float nxy1 = mix(nx01, nx11, u.y);
	return mix(nxy0, nxy1, u.z);
}

float fbm3(vec3 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * noise3(p);
		p *= 2.07;
		amp *= 0.5;
	}
	return v;
}

void vertex() {
	float angle = UV.x * TAU;
	float height_factor = 1.0 - UV.y;
	float wave = sin(UV.y * 7.0 + TIME * rise_speed * 2.1 + angle * 2.0) * 0.6
		+ cos(UV.y * 11.0 + TIME * rise_speed * 1.4 - angle * 3.0) * 0.4;
	VERTEX += NORMAL * (wave * flame_wobble * (0.2 + 0.8 * height_factor)) * clamp(aura_intensity, 0.0, 1.5);
}

void fragment() {
	if (aura_intensity <= 0.001) {
		ALPHA = 0.0;
		ALBEDO = vec3(0.0);
	} else {
		float angle = UV.x * TAU;
		float rad = noise_scale * 0.42;
		vec3 p1 = vec3(cos(angle) * rad, sin(angle) * rad, UV.y * noise_scale + TIME * rise_speed);
		vec3 p2 = vec3(cos(angle * 2.0 + 1.1) * rad * 0.7, sin(angle * 2.0 + 1.1) * rad * 0.7, UV.y * noise_scale * 1.6 + TIME * rise_speed * 1.35);

		float n = fbm3(p1) * 0.65 + fbm3(p2) * 0.35;
		float bottom_fade = smoothstep(0.98, 0.68, UV.y);
		float top_erode = smoothstep(0.06, 0.52, UV.y + (n - 0.52) * 0.42);
		float vertical_mask = bottom_fade * top_erode;

		float facing = abs(dot(normalize(NORMAL), normalize(VIEW)));
		float edge_fade = pow(clamp(facing, 0.0, 1.0), 0.75);

		float tongues = smoothstep(0.32, 0.82, n + (1.0 - UV.y) * 0.14);
		float flame_mask = tongues * vertical_mask * edge_fade;

		vec3 col = mix(core_color.rgb, rim_color.rgb, clamp(tongues * 0.75 + (1.0 - UV.y) * 0.35, 0.0, 1.0));
		ALBEDO = col * (0.85 + 0.65 * tongues) * aura_intensity;
		ALPHA = clamp(flame_mask * 0.58 * aura_intensity, 0.0, 1.0);
	}
}

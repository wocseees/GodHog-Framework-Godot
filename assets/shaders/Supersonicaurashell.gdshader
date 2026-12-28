shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back, unshaded;

uniform vec4 core_color : source_color = vec4(1.0, 0.78, 0.16, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.97, 0.72, 1.0);
uniform vec4 lightning_color : source_color = vec4(1.0, 0.98, 0.85, 1.0);
uniform float aura_intensity : hint_range(0.0, 3.0) = 1.0;
uniform float fresnel_power : hint_range(0.5, 6.0) = 2.4;
uniform float flame_speed : hint_range(0.0, 8.0) = 2.6;
uniform float electric_strength : hint_range(0.0, 3.0) = 1.15;
uniform float shell_offset : hint_range(0.0, 0.05) = 0.004;

varying vec3 v_local_pos;

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash2(i);
	float b = hash2(i + vec2(1.0, 0.0));
	float c = hash2(i + vec2(0.0, 1.0));
	float d = hash2(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * noise(p);
		p *= 2.05;
		amp *= 0.5;
	}
	return v;
}

void vertex() {
	v_local_pos = VERTEX;
	float pulse = 0.002 * sin(TIME * 6.0 + VERTEX.y * 8.0);
	VERTEX += NORMAL * (shell_offset + pulse) * clamp(aura_intensity, 0.0, 1.5);
}

void fragment() {
	if (aura_intensity <= 0.001) {
		ALPHA = 0.0;
		ALBEDO = vec3(0.0);
	} else {
		vec3 n = normalize(NORMAL);
		vec3 v = normalize(VIEW);
		float ndotv = clamp(dot(n, v), 0.0, 1.0);
		float rim = pow(1.0 - ndotv, fresnel_power);

		vec2 plasma_uv = vec2(v_local_pos.x * 5.0 + v_local_pos.z * 5.0, v_local_pos.y * 4.5 - TIME * flame_speed);
		float plasma = fbm(plasma_uv);

		vec2 arc_uv1 = vec2(v_local_pos.x * 7.5 - v_local_pos.z * 6.0, v_local_pos.y * 6.5 - TIME * 4.8);
		vec2 arc_uv2 = vec2(v_local_pos.z * 9.0 + v_local_pos.y * 4.0, v_local_pos.x * 8.0 + TIME * 5.4);
		float ridge1 = pow(1.0 - abs(noise(arc_uv1) * 2.0 - 1.0), 8.0);
		float ridge2 = pow(1.0 - abs(noise(arc_uv2) * 2.0 - 1.0), 8.0);
		float flicker = 0.45 + 0.55 * sin(TIME * 19.0 + v_local_pos.y * 9.0) * sin(TIME * 11.0 + v_local_pos.x * 7.0);
		float arcs = (ridge1 + ridge2 * 0.8) * max(flicker, 0.0) * electric_strength * (0.25 + 0.75 * rim);

		vec3 base_glow = mix(core_color.rgb, rim_color.rgb, clamp(rim * 0.75 + plasma * 0.35, 0.0, 1.0));
		vec3 final_col = (base_glow * rim * (0.65 + 0.85 * plasma) + lightning_color.rgb * arcs) * aura_intensity;

		ALBEDO = final_col;
		ALPHA = clamp((rim * (0.45 + 0.55 * plasma) + arcs * 0.65) * aura_intensity, 0.0, 1.0);
	}
}

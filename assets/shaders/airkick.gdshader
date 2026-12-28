shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled;

uniform vec4 color : source_color = vec4(0.0, 0.8, 1.0, 1.0);
uniform float arc_angle : hint_range(10.0, 360.0) = 90.0;
uniform float glow_intensity : hint_range(0.0, 10.0) = 8.0;
uniform float rim_width : hint_range(0.0, 1.0) = 0.3;
uniform float inner_radius : hint_range(0.0, 1.0) = 0.1;
uniform float thickness : hint_range(0.1, 2.0) = 1.0;
uniform float rotation_offset : hint_range(0.0, 360.0) = 0.0;
uniform float rotation_speed : hint_range(-100.0, 100.0) = 18.0;
uniform float cutoff_top : hint_range(0.0, 1.0) = 0.45;
uniform float cutoff_bottom : hint_range(0.0, 1.0) = 0.45;
uniform float electric_intensity : hint_range(0.0, 5.0) = 2.0;
uniform float electric_speed : hint_range(0.0, 20.0) = 8.0;

varying vec3 local_pos;

float hash(float n) {
	return fract(sin(n) * 43758.5453123);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash2(i);
	float b = hash2(i + vec2(1.0, 0.0));
	float c = hash2(i + vec2(0.0, 1.0));
	float d = hash2(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 5; i++) {
		value += amplitude * noise(p);
		p *= 2.1;
		amplitude *= 0.5;
	}
	return value;
}

float electric_bolt(vec2 uv, float time) {
	float bolt = 0.0;
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		float t = time * electric_speed + fi * 1.7;
		float wave = fbm(vec2(uv.x * 4.0 + fi * 2.3, t));
		wave = wave * 2.0 - 1.0;
		float dist = abs(uv.y - wave * 0.3);
		bolt += 0.015 / (dist + 0.01) * (0.5 + 0.5 * sin(t + fi));
	}
	return bolt;
}

float sparks(vec2 uv, float time) {
	float s = 0.0;
	for (int i = 0; i < 6; i++) {
		float fi = float(i);
		float t = floor(time * 3.0 + fi * 1.3);
		vec2 spark_pos = vec2(hash(t + fi * 0.7), hash(t + fi * 1.3 + 5.0));
		spark_pos = spark_pos * 2.0 - 1.0;
		float d = length(uv - spark_pos * 0.5);
		float life = fract(time * 3.0 + fi * 1.3);
		s += 0.008 / (d + 0.01) * (1.0 - life) * step(life, 0.6);
	}
	return s;
}

void vertex() {
	local_pos = VERTEX;
	VERTEX += NORMAL * 0.02;
}

void fragment() {
	vec3 normal = normalize(NORMAL);
	vec3 view_dir = normalize(VIEW);

	float side_mask = 1.0 - smoothstep(0.3, 0.7, abs(normal.y));
	if (side_mask < 0.01) discard;

	float height = local_pos.y;
	float heightFade = 1.0;
	if (height > 0.0) {
		heightFade = 1.0 - smoothstep(cutoff_top * 0.5, cutoff_top, height);
	} else {
		heightFade = 1.0 - smoothstep(cutoff_bottom * 0.5, cutoff_bottom, -height);
	}

	float fresnel = pow(1.0 - clamp(dot(normal, view_dir), 0.0, 1.0), 1.5);
	fresnel = max(fresnel, 0.4);

	float rot_angle = rotation_offset + rotation_speed * TIME;

	vec3 world_pos = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float angle = atan(world_pos.z, world_pos.x);
	angle = degrees(angle);
	if (angle < 0.0) angle += 360.0;
	angle = angle + rot_angle;
	angle = angle - floor(angle / 360.0) * 360.0;

	float arc_start = 180.0 - arc_angle * 0.5;
	float arc_end = 180.0 + arc_angle * 0.5;

	float in_arc = 0.0;
	if (angle >= arc_start && angle <= arc_end) {
		in_arc = 1.0;
	}

	float edge = 0.0;
	float edge_dist = min(abs(angle - arc_start), abs(angle - arc_end));
	if (edge_dist < 20.0) {
		edge = 1.0 - edge_dist / 20.0;
		edge = pow(edge, 0.3);
	}

	float radial_fade = 1.0;
	float dist_from_center = length(local_pos.xz);
	float inner = inner_radius;
	float outer = inner_radius + thickness;
	if (dist_from_center < inner) {
		radial_fade = smoothstep(0.0, inner, dist_from_center);
	} else if (dist_from_center > outer) {
		radial_fade = 1.0 - smoothstep(outer, outer + 1.0, dist_from_center);
	}

	vec2 electric_uv = vec2(angle / 360.0, local_pos.y);
	float bolt = electric_bolt(electric_uv, TIME) * electric_intensity;
	float spark = sparks(electric_uv, TIME) * electric_intensity;

	float noise_flicker = 0.8 + 0.2 * sin(TIME * 23.0 + angle * 0.1) * sin(TIME * 17.0);

	float base_alpha = in_arc * (fresnel * 0.8 + edge * rim_width) * heightFade * radial_fade * side_mask;
	float electric_alpha = (bolt + spark) * heightFade * radial_fade * side_mask * noise_flicker;

	float alpha = clamp(base_alpha * 1.5 + electric_alpha, 0.0, 1.0);

vec3 electric_color = vec3(0.0, 0.4, 1.0) * (bolt + spark) * 3.0;
	vec3 final_color = color.rgb * (fresnel + edge * 0.8 + 0.5) + electric_color;

	ALBEDO = final_color;
	EMISSION = final_color * glow_intensity + electric_color * glow_intensity * 1.5;
	ALPHA = alpha * color.a;
	ROUGHNESS = 0.05;
	METALLIC = 0.0;
}

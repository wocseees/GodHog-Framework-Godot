shader_type canvas_item;

uniform vec4 sky_top_color : source_color = vec4(0.12, 0.44, 0.92, 1.0);
uniform vec4 sky_horizon_color : source_color = vec4(0.68, 0.88, 1.0, 1.0);
uniform vec4 sun_color : source_color = vec4(1.0, 0.98, 0.86, 1.0);
uniform vec4 cloud_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 cloud_shadow_color : source_color = vec4(0.62, 0.78, 0.94, 0.85);
uniform vec2 sun_pos = vec2(0.82, 0.18);
uniform float cloud_speed : hint_range(0.005, 0.5) = 0.025;
uniform float cloud_density : hint_range(0.1, 1.0) = 0.42;
uniform vec2 mouse_offset = vec2(0.0, 0.0);

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8));
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p = rot * p * 2.02;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	vec2 p = uv + mouse_offset * 0.04;

	float horizon_t = smoothstep(0.0, 1.15, p.y);
	vec3 sky = mix(sky_top_color.rgb, sky_horizon_color.rgb, horizon_t);

	float sun_dist = distance(p, sun_pos);
	float sun_core = smoothstep(0.05, 0.0, sun_dist);
	float sun_halo = 0.045 / (sun_dist * 5.0 + 0.12);

	vec2 ray_delta = p - sun_pos;
	float ray_angle = atan(ray_delta.y, ray_delta.x);
	float sun_rays = sin(ray_angle * 14.0 + TIME * 0.08) * 0.5 + 0.5;
	sun_rays = pow(sun_rays, 4.0) * smoothstep(1.3, 0.05, sun_dist) * 0.28;

	sky += sun_color.rgb * (sun_core + sun_halo * 0.8 + sun_rays);

	float depth = 1.0 / max(0.12, 1.25 - p.y * 0.8);
	vec2 cuv1 = (p - vec2(0.5, 0.2)) * depth * 1.6 + vec2(TIME * cloud_speed, 0.0) + mouse_offset * 0.08;
	float n1 = fbm(cuv1);
	float c_thresh1 = 1.0 - cloud_density;
	float c_mask1 = smoothstep(c_thresh1, c_thresh1 + 0.32, n1);

	float sun_cloud_dot = clamp(1.0 - distance(cuv1 * 0.15, sun_pos * 0.15), 0.0, 1.0);
	vec3 c_light1 = mix(cloud_shadow_color.rgb, cloud_color.rgb, smoothstep(c_thresh1, 1.0, n1) + sun_cloud_dot * 0.3);

	vec2 cuv2 = (p - vec2(0.5, 0.1)) * depth * 3.2 + vec2(TIME * cloud_speed * 1.8 + 24.0, 0.0) + mouse_offset * 0.14;
	float n2 = fbm(cuv2);
	float c_mask2 = smoothstep(0.58, 0.86, n2) * 0.55;
	vec3 c_light2 = mix(cloud_shadow_color.rgb, cloud_color.rgb, n2);

	sky = mix(sky, c_light2, c_mask2 * 0.65);
	sky = mix(sky, c_light1, c_mask1 * cloud_shadow_color.a);

	float haze = smoothstep(0.65, 1.0, p.y) * 0.22;
	sky = mix(sky, sky_horizon_color.rgb, haze);

	COLOR = vec4(sky, 1.0);
}

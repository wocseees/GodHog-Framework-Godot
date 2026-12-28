shader_type spatial;
render_mode blend_add, depth_draw_opaque, cull_back, unshaded;

uniform vec4 core_color : source_color = vec4(1.0, 0.95, 0.65, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.38, 0.05, 1.0);
uniform float noise_scale = 3.5;
uniform float speed = 3.2;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise3(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash3(i + vec3(0,0,0)), hash3(i + vec3(1,0,0)), f.x),
			mix(hash3(i + vec3(0,1,0)), hash3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0,0,1)), hash3(i + vec3(1,0,1)), f.x),
			mix(hash3(i + vec3(0,1,1)), hash3(i + vec3(1,1,1)), f.x), f.y),
		f.z);
}

void fragment() {
	float n = noise3(NORMAL * noise_scale + vec3(0.0, -TIME * speed, TIME * speed * 0.6));
	float n2 = noise3(NORMAL * (noise_scale * 2.1) - vec3(TIME * speed * 0.7, 0.0, 0.0));
	float pattern = n * 0.65 + n2 * 0.35;
	float fresnel = pow(1.0 - abs(dot(NORMAL, VIEW)), 1.6);
	vec3 col = mix(core_color.rgb, edge_color.rgb, clamp(fresnel * 1.1 + (1.0 - pattern) * 0.5, 0.0, 1.0));
	ALBEDO = col * (1.4 + pattern * 1.2) * COLOR.rgb;
	ALPHA = clamp((0.35 + pattern * 0.65) * COLOR.a, 0.0, 1.0);
}

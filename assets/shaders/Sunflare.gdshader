shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec2 sun_uv = vec2(0.5, 0.3);
uniform float sun_strength : hint_range(0.0, 2.0) = 0.0;
uniform vec2 aspect = vec2(1.777, 1.0);

float halo_ring(vec2 p, float r, float w) {
	return exp(-pow((length(p) - r) / w, 2.0));
}

float ghost_disk(vec2 uv, vec2 center, float radius) {
	vec2 d = (uv - center) * aspect;
	return smoothstep(radius, radius * 0.25, length(d));
}

void fragment() {
	if (sun_strength <= 0.001) {
		COLOR = vec4(0.0);
	} else {
		vec2 d = (UV - sun_uv) * aspect;
		float dist = length(d);

		// Primary crisp white-blue / warm core bloom
		float core = exp(-dist * dist * 55.0) * 0.95;
		float glow = exp(-dist * 3.8) * 0.42;

		// Subtle anamorphic horizontal streak (classic Hedgehog Engine sun glare)
		float streak = exp(-abs(d.y) * 42.0) * exp(-abs(d.x) * 2.8) * 0.48;

		// Subtle star spikes
		float ang = atan(d.y, d.x);
		float rays = pow(abs(cos(ang * 4.0)), 18.0) * exp(-dist * 6.5) * 0.25;

		// Soft chromatic ring halo
		float ring = halo_ring(d, 0.22, 0.045) * 0.14;

		// Subtle lens ghosts opposite the sun along the screen axis
		vec2 axis = vec2(0.5, 0.5) - sun_uv;
		float g1 = ghost_disk(UV, vec2(0.5, 0.5) + axis * 0.35, 0.055) * 0.16;
		float g2 = ghost_disk(UV, vec2(0.5, 0.5) + axis * 0.72, 0.095) * 0.12;
		float g3 = ghost_disk(UV, vec2(0.5, 0.5) + axis * 1.15, 0.042) * 0.18;

		vec3 col = vec3(0.95, 0.98, 1.0) * (core + streak + rays);
		col += vec3(1.0, 0.95, 0.84) * glow;
		col += vec3(0.55, 0.82, 1.0) * ring;
		col += vec3(0.45, 0.78, 1.0) * g1;
		col += vec3(0.85, 0.92, 1.0) * g2;
		col += vec3(1.0, 0.86, 0.65) * g3;

		COLOR = vec4(col * sun_strength, 1.0);
	}
}

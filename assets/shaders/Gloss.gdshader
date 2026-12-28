shader_type canvas_item;

uniform float gloss_intensity : hint_range(0.0, 2.0) = 0.5;
uniform float shine_speed : hint_range(0.1, 5.0) = 1.0;
uniform float shine_width : hint_range(0.01, 0.5) = 0.12;
uniform float shine_frequency : hint_range(1.0, 10.0) = 3.5;
uniform vec4 shine_color : source_color = vec4(1.0, 1.0, 1.0, 0.8);
uniform vec2 mouse_norm_pos = vec2(0.5, 0.5);
uniform float mouse_reaction : hint_range(0.0, 1.0) = 0.4;
uniform bool enable_top_gloss = true;

void fragment() {
	vec4 base_color = texture(TEXTURE, UV) * COLOR;
	if (base_color.a <= 0.01) {
		discard;
	}

	float time_mod = mod(TIME * shine_speed, shine_frequency);
	float sweep_pos = (time_mod / shine_frequency) * 3.0 - 1.0;
	float diag = UV.x * 0.8 + UV.y * 0.6;
	float sweep_dist = abs(diag - sweep_pos);
	float sweep_glow = smoothstep(shine_width, 0.0, sweep_dist);
	vec4 sweep_contrib = shine_color * sweep_glow * gloss_intensity * base_color.a;

	float top_specular = 0.0;
	if (enable_top_gloss) {
		top_specular = smoothstep(0.55, 0.0, UV.y) * 0.28 * gloss_intensity;
	}

	float mouse_dist = distance(UV, mouse_norm_pos);
	float mouse_highlight = smoothstep(0.45, 0.0, mouse_dist) * mouse_reaction * gloss_intensity;

	vec3 final_rgb = base_color.rgb + sweep_contrib.rgb + vec3(top_specular + mouse_highlight);
	COLOR = vec4(final_rgb, base_color.a);
}


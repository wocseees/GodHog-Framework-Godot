shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_amount : hint_range(0.0, 5.0) = 0.0;
uniform vec4 tint_color : source_color = vec4(0.06, 0.42, 0.72, 0.28);
uniform float wave_strength : hint_range(0.0, 0.02) = 0.0025;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;

	vec2 wave = vec2(
		sin(uv.y * 18.0 + TIME * 2.6) * wave_strength,
		cos(uv.x * 14.0 + TIME * 2.1) * wave_strength * 0.75
	) * clamp(blur_amount, 0.0, 1.0);

	vec2 base_uv = clamp(uv + wave, vec2(0.001), vec2(0.999));

	vec4 col = texture(screen_texture, base_uv);
	if (blur_amount > 0.01) {
		float r = blur_amount * 2.2;
		vec4 acc = col * 0.24;
		acc += texture(screen_texture, clamp(base_uv + vec2(r, 0.0) * px, vec2(0.001), vec2(0.999))) * 0.12;
		acc += texture(screen_texture, clamp(base_uv - vec2(r, 0.0) * px, vec2(0.001), vec2(0.999))) * 0.12;
		acc += texture(screen_texture, clamp(base_uv + vec2(0.0, r) * px, vec2(0.001), vec2(0.999))) * 0.12;
		acc += texture(screen_texture, clamp(base_uv - vec2(0.0, r) * px, vec2(0.001), vec2(0.999))) * 0.12;
		acc += texture(screen_texture, clamp(base_uv + vec2(r * 0.75, r * 0.75) * px, vec2(0.001), vec2(0.999))) * 0.07;
		acc += texture(screen_texture, clamp(base_uv + vec2(-r * 0.75, r * 0.75) * px, vec2(0.001), vec2(0.999))) * 0.07;
		acc += texture(screen_texture, clamp(base_uv + vec2(r * 0.75, -r * 0.75) * px, vec2(0.001), vec2(0.999))) * 0.07;
		acc += texture(screen_texture, clamp(base_uv + vec2(-r * 0.75, -r * 0.75) * px, vec2(0.001), vec2(0.999))) * 0.07;
		col = acc;
	}

	col.rgb = mix(col.rgb, tint_color.rgb, tint_color.a);
	COLOR = vec4(col.rgb, 1.0);
}

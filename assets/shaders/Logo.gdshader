shader_type canvas_item;

uniform float shimmer_speed : hint_range(0.1, 3.0) = 0.55;
uniform float shimmer_width : hint_range(0.05, 0.6) = 0.22;
uniform float shimmer_intensity : hint_range(0.0, 2.0) = 0.65;
uniform vec4 shimmer_color : source_color = vec4(0.75, 0.94, 1.0, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float sweep = fract(TIME * shimmer_speed) * 2.4 - 0.7;
	float diag = (UV.x * 0.75 + UV.y * 0.45) - sweep;
	float band = exp(-(diag * diag) / (shimmer_width * shimmer_width));
	float irid = 0.5 + 0.5 * sin(TIME * 2.2 + UV.x * 6.0 + UV.y * 3.0);
	vec3 tint = mix(shimmer_color.rgb, vec3(1.0, 0.96, 0.82), irid * 0.35);
	vec3 col = tex.rgb + tint * (band * shimmer_intensity * tex.a);
	COLOR = vec4(col, tex.a) * COLOR;
}

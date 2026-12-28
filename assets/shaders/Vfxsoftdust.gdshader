shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform vec4 top_tint : source_color = vec4(1.0, 0.99, 0.96, 1.0);
uniform vec4 bottom_tint : source_color = vec4(0.84, 0.86, 0.91, 1.0);
uniform float proximity_fade : hint_range(0.01, 3.0) = 0.45;
uniform float erosion_softness : hint_range(0.05, 0.85) = 0.38;
uniform float alpha_boost : hint_range(0.2, 2.5) = 1.05;

varying float v_angle;

void vertex() {
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float sz = length(MODEL_MATRIX[2].xyz);
	float ang = INSTANCE_CUSTOM.x;
	v_angle = ang;
	float c = cos(ang);
	float s = sin(ang);
	mat4 billboard = mat4(
		INV_VIEW_MATRIX[0] * (c * sx) + INV_VIEW_MATRIX[1] * (s * sx),
		-INV_VIEW_MATRIX[0] * (s * sy) + INV_VIEW_MATRIX[1] * (c * sy),
		INV_VIEW_MATRIX[2] * sz,
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = VIEW_MATRIX * billboard;
}

void fragment() {
	vec4 tex = texture(albedo_tex, UV);
	float mask = tex.a;

	float depth_raw = texture(depth_tex, SCREEN_UV).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth_raw * 2.0 - 1.0);
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth_raw);
#endif
	vec4 view_pos = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	float scene_z = view_pos.z / view_pos.w;
	float prox = clamp((VERTEX.z - scene_z) / max(proximity_fade, 0.001), 0.0, 1.0);

	vec2 centered = UV - vec2(0.5);
	float screen_up = clamp(0.5 + (sin(v_angle) * centered.x - cos(v_angle) * centered.y) * 1.6, 0.0, 1.0);
	vec3 lit_tint = mix(bottom_tint.rgb, top_tint.rgb, screen_up);

	float thresh = (1.0 - COLOR.a) * (1.0 - erosion_softness);
	float eroded = smoothstep(thresh, thresh + erosion_softness, mask);
	float final_alpha = clamp(eroded * COLOR.a * prox * alpha_boost, 0.0, 1.0);

	ALBEDO = COLOR.rgb * tex.rgb * lit_tint;
	ALPHA = final_alpha;
}

shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform vec4 core_tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 edge_tint : source_color = vec4(0.80, 0.94, 1.0, 1.0);
uniform float proximity_fade : hint_range(0.005, 2.0) = 0.14;
uniform float alpha_boost : hint_range(0.2, 2.5) = 1.0;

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

	float core_fac = smoothstep(0.18, 0.85, mask);
	vec3 water_col = mix(edge_tint.rgb, core_tint.rgb, core_fac);

	ALBEDO = COLOR.rgb * tex.rgb * water_col;
	ALPHA = clamp(mask * COLOR.a * prox * alpha_boost, 0.0, 1.0);
}

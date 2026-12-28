shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back;

uniform vec4 base_color : source_color = vec4(0.0, 0.5, 1.0, 1.0);
uniform vec4 rim_color : source_color = vec4(0.5, 0.8, 1.0, 1.0);
uniform float rim_power : hint_range(0.5, 8.0) = 3.0;
uniform float shield_opacity : hint_range(0.0, 1.0) = 0.4;
uniform float rim_intensity : hint_range(0.0, 3.0) = 1.5;

void fragment() {
    vec3 normal = normalize(NORMAL);
    vec3 view_dir = normalize(VIEW);

    float fresnel = pow(1.0 - clamp(dot(normal, view_dir), 0.0, 1.0), rim_power);

    vec3 color = mix(base_color.rgb, rim_color.rgb, fresnel);

    ALBEDO = color;
    EMISSION = color * fresnel * rim_intensity;
    ALPHA = fresnel * shield_opacity;
    ROUGHNESS = 0.05;
    METALLIC = 0.0;
}
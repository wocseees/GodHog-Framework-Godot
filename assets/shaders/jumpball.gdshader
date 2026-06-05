shader_type spatial;
render_mode blend_add, depth_draw_never, cull_back;

uniform vec4 fresnel_color : source_color = vec4(0.0, 0.5, 1.0, 1.0);
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float fresnel_intensity : hint_range(0.0, 3.0) = 1.5;

void fragment() {
    vec3 normal = normalize(NORMAL);
    vec3 view_dir = normalize(VIEW);
    float fresnel = pow(1.0 - clamp(dot(normal, view_dir), 0.0, 1.0), fresnel_power);

    ALBEDO = fresnel_color.rgb;
    EMISSION = fresnel_color.rgb * fresnel * fresnel_intensity;
    ALPHA = fresnel;
}
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, specular_schlick_ggx;

uniform vec3 shallow_color : source_color = vec3(0.10, 0.58, 0.62);
uniform vec3 deep_color : source_color = vec3(0.02, 0.16, 0.34);
uniform vec3 sky_reflect_color : source_color = vec3(0.48, 0.68, 0.92);
uniform vec3 horizon_color : source_color = vec3(0.80, 0.86, 0.92);
uniform vec3 sun_color : source_color = vec3(1.0, 0.95, 0.84);
uniform vec3 foam_color : source_color = vec3(0.96, 0.95, 0.92);
uniform vec3 sun_dir = vec3(0.08, 0.76, 0.64);

uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear, repeat_disable;

uniform float depth_distance : hint_range(0.0, 20.0, 0.1) = 5.5;
uniform float beers_law : hint_range(0.0, 10.0, 0.1) = 0.72;
uniform float wave_speed : hint_range(0.0, 5.0, 0.05) = 1.0;
uniform float wave_scale : hint_range(0.1, 10.0, 0.1) = 1.35;
uniform float wave_height_scale : hint_range(0.0, 1.0, 0.01) = 0.16;
uniform float normal_strength : hint_range(0.0, 1.0, 0.05) = 0.36;
uniform float micro_normal_strength : hint_range(0.0, 3.0, 0.05) = 1.0;
uniform float foam_amount : hint_range(0.0, 2.0, 0.05) = 1.0;
uniform float sss_strength : hint_range(0.0, 2.0, 0.05) = 1.0;
uniform float glitter_strength : hint_range(0.0, 4.0, 0.05) = 1.5;
uniform float ssr_strength : hint_range(0.0, 1.0, 0.05) = 1.0;
uniform float shimmer_strength : hint_range(0.0, 2.0, 0.05) = 1.0;

uniform vec2 water_bounds_min = vec2(-26.715, 15.032);
uniform vec2 water_bounds_max = vec2(-6.896, 35.029);

uniform vec3 player_ripple_pos = vec3(0.0, -999.0, 0.0);
uniform float player_ripple_strength : hint_range(0.0, 2.0, 0.05) = 0.0;
uniform vec3 player_move_dir = vec3(0.0, 0.0, -1.0);
uniform float player_water_run : hint_range(0.0, 2.0, 0.05) = 0.0;

varying vec3 world_pos;
varying float top_face_mask;
varying vec3 v_sun_view;

const vec3 ABSORPTION = vec3(1.0, 0.22, 0.10);
const float WAVE_GAIN = 1.1;

float compute_edge_mask(vec2 xz) {
	vec2 d_min = xz - water_bounds_min;
	vec2 d_max = water_bounds_max - xz;
	float edge_d = min(min(d_min.x, d_max.x), min(d_min.y, d_max.y));
	return clamp(edge_d / 0.4, 0.0, 1.0);
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.03 + vec2(17.1, 9.2);
		a *= 0.5;
	}
	return v;
}

vec2 noise_grad(vec2 p) {
	float e = 0.05;
	float c = vnoise(p);
	return vec2(vnoise(p + vec2(e, 0.0)) - c, vnoise(p + vec2(0.0, e)) - c) / e;
}

void waves(vec2 xz, float t, int octaves, float dist, out float h, out vec2 g) {
	h = 0.0;
	g = vec2(0.0);
	float amp = 1.0;
	float k = 1.2 * wave_scale;
	float ang = 0.35;
	float asum = 0.0;
	vec2 p = xz;
	for (int i = 0; i < 8; i++) {
		if (i >= octaves) {
			break;
		}
		ang += 2.3999632;
		vec2 d = vec2(cos(ang), sin(ang));
		float ph = dot(p, d) * k + t * sqrt(k) * 1.3;
		float w = exp(sin(ph) - 1.0);
		float dw = w * cos(ph);
		float lod = clamp(1.0 - k * dist * 0.006, 0.0, 1.0);
		float a = amp * lod;
		h += w * a;
		g += d * (k * dw * a);
		asum += a;
		p -= d * (dw * a * 0.22);
		amp *= 0.55;
		k *= 1.45;
	}
	h = (h - 0.4658 * asum) * 2.0;
	g *= 2.0;
}

float view_z_from_depth(vec2 uv, float raw, mat4 inv_proj) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 c = inv_proj * vec4(uv * 2.0 - 1.0, raw * 2.0 - 1.0, 1.0);
#else
	vec4 c = inv_proj * vec4(uv * 2.0 - 1.0, raw, 1.0);
#endif
	float w = abs(c.w) < 1e-5 ? 1e-5 : c.w;
	return c.z / w;
}

float caustic_pattern(vec2 p) {
	return pow(clamp(1.0 - abs(sin(p.x + sin(p.y)) * cos(p.y + cos(p.x))), 0.0, 1.0), 3.5);
}

vec3 sky_color(vec3 dir, vec3 sun) {
	float up = clamp(dir.y, 0.0, 1.0);
	vec3 c = mix(horizon_color, sky_reflect_color, pow(up, 0.55));
	float sd = max(dot(dir, sun), 0.0);
	c += sun_color * (pow(sd, 6.0) * 0.10 + pow(sd, 80.0) * 0.35);
	return c;
}

void vertex() {
	vec3 wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	top_face_mask = NORMAL.y > 0.5 ? 1.0 : 0.0;
	v_sun_view = normalize((VIEW_MATRIX * vec4(normalize(sun_dir), 0.0)).xyz);
	if (VERTEX.y > 0.0) {
		float t = TIME * wave_speed;
		float h;
		vec2 g;
		waves(wpos.xz, t, 4, 0.0, h, g);
		float edge_m = compute_edge_mask(wpos.xz);
		float disp = h * wave_height_scale * 0.6 * edge_m;
		if (player_water_run > 0.01) {
			vec2 fwd = normalize(length(player_move_dir.xz) > 0.001 ? player_move_dir.xz : vec2(0.0, -1.0));
			vec2 right = vec2(-fwd.y, fwd.x);
			vec2 rel = wpos.xz - player_ripple_pos.xz;
			float along = dot(rel, fwd);
			float side = abs(dot(rel, right));
			float w_str = clamp(player_water_run, 0.0, 1.0);
			float foot_dip = -0.18 * exp(-(rel.x * rel.x + rel.y * rel.y) * 0.08);
			float bow_wave = 0.20 * exp(-pow(along - 1.2, 2.0) * 0.07) * exp(-side * side * 0.04);
			float back_len = max(-along, 0.0);
			float v_spread = 1.6 + back_len * 0.36;
			float v_ridge = 0.22 * exp(-pow(side - v_spread, 2.0) * 0.14) * exp(-back_len * 0.06) * smoothstep(-1.0, 1.0, -along);
			float wr_disp = clamp((foot_dip + bow_wave + v_ridge) * w_str, -0.22, 0.26);
			disp += wr_disp * edge_m;
		}
		float scale_y = max(length(MODEL_MATRIX[1].xyz), 0.001);
		VERTEX.y += disp / scale_y;
		wpos.y += disp;
	}
	world_pos = wpos;
}

void fragment() {
	float t = TIME * wave_speed;
	vec2 xz = world_pos.xz;
	float edge_m = compute_edge_mask(xz);
	float dist = length(VERTEX);
	vec3 sun_w = normalize(sun_dir);

	float h_raw;
	vec2 g;
	waves(xz, t, 8, dist, h_raw, g);
	float h = h_raw * wave_height_scale;
	float flat_mask = top_face_mask * (0.3 + 0.7 * edge_m);
	vec2 grad = g * wave_height_scale * WAVE_GAIN * flat_mask;

	float micro_lod = 1.0 - smoothstep(15.0, 70.0, dist);
	vec2 mp1 = xz * 6.0 + vec2(t * 0.35, t * 0.20);
	vec2 mp2 = xz * 13.0 + vec2(-t * 0.30, t * 0.45);
	vec2 micro = (noise_grad(mp1) * 6.0 * 0.6 + noise_grad(mp2) * 13.0 * 0.3) * 0.012;
	micro *= micro_normal_strength * micro_lod * flat_mask;

	vec2 to_p = xz - player_ripple_pos.xz;
	float p_dist = length(to_p);
	float p_str = clamp(player_ripple_strength, 0.0, 2.0) * top_face_mask;
	float ring_env = exp(-p_dist * 0.45) * p_str * smoothstep(0.04, 0.35, p_dist);
	float ring_phase = p_dist * 5.2 - TIME * 9.5;
	vec2 p_grad = (p_dist > 0.02 ? (to_p / p_dist) : vec2(0.0)) * cos(ring_phase) * 0.28 * ring_env;
	float ring_foam = pow(max(sin(ring_phase), 0.0), 3.0) * exp(-p_dist * 0.55) * p_str * 0.40;
	if (player_water_run > 0.01 && top_face_mask > 0.5) {
		vec2 fwd = normalize(length(player_move_dir.xz) > 0.001 ? player_move_dir.xz : vec2(0.0, -1.0));
		vec2 right = vec2(-fwd.y, fwd.x);
		float along = dot(to_p, fwd);
		float side = dot(to_p, right);
		float aside = abs(side);
		float back_len = max(-along, 0.0);
		float w_str = clamp(player_water_run, 0.0, 1.2);
		float v_spread = 0.85 + back_len * 0.38;
		float wake_crest = exp(-pow(aside - v_spread, 2.0) * 1.25) * exp(-back_len * 0.10) * smoothstep(-0.5, 0.4, -along);
		float bow_arc = exp(-pow(length(vec2(along * 0.85 - 0.55, aside)), 2.0) * 1.6);
		float foot_churn = exp(-(to_p.x * to_p.x + to_p.y * to_p.y) * 0.85);
		ring_foam = max(ring_foam, (wake_crest * 0.90 + bow_arc * 0.55 + foot_churn * 0.78) * w_str);
		p_grad += right * sign(side) * wake_crest * 0.55 * w_str;
		p_grad += fwd * bow_arc * 0.45 * w_str;
	}

	vec2 total_grad = (grad + p_grad) * normal_strength + micro;
	vec3 world_n = normalize(vec3(-total_grad.x, 1.0, -total_grad.y));
	vec3 view_n = normalize((VIEW_MATRIX * vec4(world_n, 0.0)).xyz);
	NORMAL = normalize(mix(NORMAL, view_n, 0.92 * top_face_mask));

	float depth_raw = textureLod(depth_texture, SCREEN_UV, 0.0).r;
	float scene_z = view_z_from_depth(SCREEN_UV, depth_raw, INV_PROJECTION_MATRIX);
	float water_depth = max(VERTEX.z - scene_z, 0.0);
	float depth_fade = 1.0 - clamp(exp(-water_depth * beers_law / max(depth_distance, 0.1)), 0.0, 1.0);

	float refract_scale = 0.08 * clamp(water_depth * 0.8, 0.0, 1.0);
	vec2 refract_uv = clamp(SCREEN_UV + total_grad * refract_scale, vec2(0.001), vec2(0.999));
	float raw2 = textureLod(depth_texture, refract_uv, 0.0).r;
	float z2 = view_z_from_depth(refract_uv, raw2, INV_PROJECTION_MATRIX);
	if (z2 > VERTEX.z) {
		refract_uv = SCREEN_UV;
	}
	vec3 under_col = textureLod(screen_texture, refract_uv, 0.0).rgb;

	vec3 transmittance = exp(-vec3(water_depth) * ABSORPTION * beers_law * 0.5);
	vec3 water_tint = mix(shallow_color, deep_color, depth_fade);

	vec2 ca = xz * wave_scale * 0.95 + vec2(t * 0.35, -t * 0.28);
	vec2 cb = xz * wave_scale * 1.37 + vec2(-t * 0.27, t * 0.33) + vec2(3.7, 1.9);
	float caustic_v = 0.6 * caustic_pattern(ca) + 0.6 * caustic_pattern(cb);
	float caustics = caustic_v * (1.0 - depth_fade * 0.78) * 0.42 * top_face_mask;

	vec3 lit_bottom = under_col + sun_color * shallow_color * caustics;
	float scatter_amt = 1.0 - exp(-water_depth * beers_law / max(depth_distance, 0.1) * 2.0);
	vec3 body = mix(lit_bottom * transmittance, water_tint, clamp(scatter_amt * 0.9 + 0.12, 0.0, 1.0));

	float tint_n = fbm(xz * 0.35 + vec2(t * 0.03, -t * 0.02));
	vec3 tint_a = vec3(0.90, 1.00, 1.06);
	vec3 tint_b = vec3(1.06, 1.04, 0.92);
	body *= mix(vec3(1.0), mix(tint_a, tint_b, tint_n), 0.6 * shimmer_strength);
	float sun_facing = dot(world_n, sun_w) - sun_w.y;
	body *= clamp(1.0 + sun_facing * 2.5 * shimmer_strength, 0.75, 1.35);

	vec3 v_view = normalize(-VERTEX);
	vec3 n_view = normalize(NORMAL);
	vec3 refl_view = reflect(-v_view, n_view);
	vec3 refl_world = normalize((INV_VIEW_MATRIX * vec4(refl_view, 0.0)).xyz);
	vec3 sky_refl = sky_color(refl_world, sun_w);

	vec3 reflection = sky_refl;
	if (ssr_strength > 0.0 && top_face_mask > 0.5 && refl_view.z < -0.02) {
		vec3 p = VERTEX;
		float step_len = 0.2;
		vec2 hit_uv = vec2(0.0);
		float hit = 0.0;
		for (int i = 0; i < 28; i++) {
			p += refl_view * step_len;
			step_len *= 1.14;
			vec4 clip = PROJECTION_MATRIX * vec4(p, 1.0);
			vec2 uv = (clip.xy / clip.w) * 0.5 + 0.5;
			if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
				break;
			}
			float raw = textureLod(depth_texture, uv, 0.0).r;
			float sz = view_z_from_depth(uv, raw, INV_PROJECTION_MATRIX);
			float diff = sz - p.z;
			if (diff > 0.0 && diff < step_len * 1.5 + 0.4) {
				hit = 1.0;
				hit_uv = uv;
				break;
			}
		}
		if (hit > 0.5) {
			vec2 e = min(hit_uv, 1.0 - hit_uv);
			float edge_fade = smoothstep(0.0, 0.12, min(e.x, e.y));
			vec3 hit_col = textureLod(screen_texture, hit_uv, 0.0).rgb;
			reflection = mix(sky_refl, hit_col, edge_fade * ssr_strength);
		}
	}

	float n_dot_v = clamp(dot(n_view, v_view), 0.0, 1.0);
	float fresnel = 0.04 + 0.96 * pow(1.0 - n_dot_v, 5.0);
	fresnel = clamp(fresnel, 0.06, 0.95);

	vec3 h_view = normalize(v_sun_view + v_view);
	float ndh = max(dot(n_view, h_view), 0.0);
	float sun_vis = smoothstep(0.0, 0.15, dot(n_view, v_sun_view));
	float spec_tight = pow(ndh, 400.0) * 3.0 * sun_vis;
	float spec_broad = pow(ndh, 50.0) * 0.20 * sun_vis;

	vec2 cell = floor(xz * 30.0);
	float r0 = hash21(cell);
	vec3 rnd = vec3(r0, hash21(cell + 7.1), hash21(cell + 13.3)) - 0.5;
	vec3 facet_n = normalize(n_view + rnd * 0.55);
	float f_ndh = max(dot(facet_n, h_view), 0.0);
	float twinkle = 0.5 + 0.5 * sin(TIME * (3.0 + r0 * 6.0) + r0 * 40.0);
	float glitter = pow(f_ndh, 900.0) * 14.0 * twinkle * sun_vis;
	glitter *= glitter_strength * (1.0 - smoothstep(25.0, 90.0, dist)) * top_face_mask;
	float path = pow(ndh, 18.0);
	glitter *= 0.35 + 1.4 * path;

	float crest = smoothstep(0.3, 1.2, h_raw);
	float back_light = pow(clamp(dot(v_view, -v_sun_view) * 0.5 + 0.5, 0.0, 1.0), 4.0);
	vec3 sss = shallow_color * sun_color * crest * back_light * 0.40 * sss_strength * top_face_mask;

	float n1 = fbm(xz * 3.2 + vec2(t * 0.10, -t * 0.07));
	float n2 = fbm(xz * 7.5 - vec2(t * 0.06, t * 0.09));
	float band = 1.0 - smoothstep(0.0, 0.45 + max(h, 0.0) * 0.8, water_depth + (n1 - 0.5) * 0.30);
	float lines = 0.5 + 0.5 * sin(water_depth * 15.0 - t * 2.4 + n1 * 6.0);
	float shore_foam = band * mix(0.55, 1.0, lines) * smoothstep(0.22, 0.55, n2 * 0.75 + band * 0.55);
	float crest_foam = smoothstep(0.9, 1.5, h_raw + (n2 - 0.5) * 0.7) * 0.55 * top_face_mask;
	float total_foam = clamp(max(shore_foam, max(crest_foam, ring_foam)) * foam_amount, 0.0, 1.0);

	vec3 col = body + sss;
	col = mix(col, reflection, fresnel);
	float spec_mask = 1.0 - total_foam * 0.85;
	col += sun_color * (spec_tight + spec_broad + glitter) * spec_mask;

	float foam_light = 0.62 + 0.38 * clamp(dot(n_view, v_sun_view) * 0.5 + 0.5, 0.0, 1.0);
	col = mix(col, foam_color * foam_light, total_foam * 0.92);

	col = mix(col, horizon_color, clamp((dist - 40.0) / 120.0, 0.0, 0.5));

	ALBEDO = col;
	ROUGHNESS = mix(0.04, 0.75, total_foam);
	METALLIC = 0.0;
	SPECULAR = mix(0.6, 0.2, total_foam);
	EMISSION = sun_color * ((spec_tight + glitter) * 0.12) + shallow_color * caustics * 0.06;
	ALPHA = clamp(smoothstep(0.0, 0.04, water_depth) + total_foam, 0.0, 1.0);
}

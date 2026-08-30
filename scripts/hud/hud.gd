@tool
extends Node

const hud_shader_code = "shader_type canvas_item;
uniform vec4 top_color : source_color = vec4(1.0);
uniform vec4 bottom_color : source_color = vec4(0.8, 0.8, 0.8, 1.0);
uniform float rotation = 0.0;
uniform float offset = 0.0;
void fragment() {
	vec2 uv = UV;
	if (rotation != 0.0) {
		float r = radians(rotation);
		vec2 center = vec2(0.5, 0.5);
		uv -= center;
		float s = sin(r);
		float c = cos(r);
		uv = vec2(uv.x * c - uv.y * s, uv.x * s + uv.y * c);
		uv += center;
	}
	vec4 tex = texture(TEXTURE, UV);
	vec4 final_color = COLOR;
	if (max(COLOR.r, max(COLOR.g, COLOR.b)) > 0.1) {
		float t = clamp(uv.y + offset, 0.0, 1.0);
		vec4 grad = mix(top_color, bottom_color, t);
		final_color *= grad;
	}
	COLOR = tex * final_color;
}"

static var _cached_hud_shader: Shader = null
enum GradientPreset { VERTICAL, HORIZONTAL, DIAGONAL, CUSTOM }

# ring style state
var _ring_color: Color = Color(1, 1, 1, 1)
var _ring_outline_color: Color = Color(0, 0, 0, 1)
var _ring_outline_size: int = 0
var _ring_use_gradient: bool = false
var _ring_gradient_preset: GradientPreset = GradientPreset.VERTICAL
var _ring_gradient_top: Color = Color(1, 1, 1, 1)
var _ring_gradient_bottom: Color = Color(0.8, 0.8, 0.8, 1)
var _ring_gradient_rotation: float = 0.0
var _ring_gradient_offset: float = 0.0

# time style state
var _time_color: Color = Color(1, 1, 1, 1)
var _time_outline_color: Color = Color(0, 0, 0, 1)
var _time_outline_size: int = 0
var _time_use_gradient: bool = false
var _time_gradient_preset: GradientPreset = GradientPreset.VERTICAL
var _time_gradient_top: Color = Color(1, 1, 1, 1)
var _time_gradient_bottom: Color = Color(0.8, 0.8, 0.8, 1)
var _time_gradient_rotation: float = 0.0
var _time_gradient_offset: float = 0.0

# score style state
var _score_color: Color = Color(1, 1, 1, 1)
var _score_outline_color: Color = Color(0, 0, 0, 1)
var _score_outline_size: int = 0
var _score_use_gradient: bool = false
var _score_gradient_preset: GradientPreset = GradientPreset.VERTICAL
var _score_gradient_top: Color = Color(1, 1, 1, 1)
var _score_gradient_bottom: Color = Color(0.8, 0.8, 0.8, 1)
var _score_gradient_rotation: float = 0.0
var _score_gradient_offset: float = 0.0

# display config
var _ring_digits: int = 3
var _score_digits: int = 9
var _time_separator: String = "''"
var _ring_preview_value: int = 0
var _time_preview_value: float = 0.0
var _score_preview_value: int = 0

@export_group("Layout")

@export var ring_digits: int = 3:
	set(value): _ring_digits = maxi(value, 1); _request_refresh()
	get: return _ring_digits
@export var score_digits: int = 9:
	set(value): _score_digits = maxi(value, 1); _request_refresh()
	get: return _score_digits
@export var time_separator: String = "''":
	set(value): _time_separator = value; _request_refresh()
	get: return _time_separator

@export_group("Ring Style")

@export var ring_color: Color = Color(1, 1, 1, 1):
	set(value): _ring_color = value; _request_refresh()
	get: return _ring_color
@export var ring_outline_color: Color = Color(0, 0, 0, 1):
	set(value): _ring_outline_color = value; _request_refresh()
	get: return _ring_outline_color
@export_range(0, 512, 1) var ring_outline_size: int = 0:
	set(value): _ring_outline_size = maxi(value, 0); _request_refresh()
	get: return _ring_outline_size
@export var ring_use_gradient: bool = false:
	set(value): _ring_use_gradient = value; _request_refresh()
	get: return _ring_use_gradient
@export var ring_gradient_preset: GradientPreset = GradientPreset.VERTICAL:
	set(value):
		_ring_gradient_preset = value
		match value:
			GradientPreset.VERTICAL: _ring_gradient_rotation = 0.0
			GradientPreset.HORIZONTAL: _ring_gradient_rotation = 90.0
			GradientPreset.DIAGONAL: _ring_gradient_rotation = 45.0
		_request_refresh()
	get: return _ring_gradient_preset
@export var ring_gradient_top: Color = Color(1, 1, 1, 1):
	set(value): _ring_gradient_top = value; _request_refresh()
	get: return _ring_gradient_top
@export var ring_gradient_bottom: Color = Color(0.8, 0.8, 0.8, 1):
	set(value): _ring_gradient_bottom = value; _request_refresh()
	get: return _ring_gradient_bottom
@export_range(-360, 360, 0.1) var ring_gradient_rotation: float = 0.0:
	set(value):
		_ring_gradient_rotation = value
		_ring_gradient_preset = GradientPreset.CUSTOM
		_request_refresh()
	get: return _ring_gradient_rotation
@export_range(-1, 1, 0.01) var ring_gradient_offset: float = 0.0:
	set(value): _ring_gradient_offset = value; _request_refresh()
	get: return _ring_gradient_offset

@export_group("Time Style")

@export var time_color: Color = Color(1, 1, 1, 1):
	set(value): _time_color = value; _request_refresh()
	get: return _time_color
@export var time_outline_color: Color = Color(0, 0, 0, 1):
	set(value): _time_outline_color = value; _request_refresh()
	get: return _time_outline_color
@export_range(0, 512, 1) var time_outline_size: int = 0:
	set(value): _time_outline_size = maxi(value, 0); _request_refresh()
	get: return _time_outline_size
@export var time_use_gradient: bool = false:
	set(value): _time_use_gradient = value; _request_refresh()
	get: return _time_use_gradient
@export var time_gradient_preset: GradientPreset = GradientPreset.VERTICAL:
	set(value):
		_time_gradient_preset = value
		match value:
			GradientPreset.VERTICAL: _time_gradient_rotation = 0.0
			GradientPreset.HORIZONTAL: _time_gradient_rotation = 90.0
			GradientPreset.DIAGONAL: _time_gradient_rotation = 45.0
		_request_refresh()
	get: return _time_gradient_preset
@export var time_gradient_top: Color = Color(1, 1, 1, 1):
	set(value): _time_gradient_top = value; _request_refresh()
	get: return _time_gradient_top
@export var time_gradient_bottom: Color = Color(0.8, 0.8, 0.8, 1):
	set(value): _time_gradient_bottom = value; _request_refresh()
	get: return _time_gradient_bottom
@export_range(-360, 360, 0.1) var time_gradient_rotation: float = 0.0:
	set(value):
		_time_gradient_rotation = value
		_time_gradient_preset = GradientPreset.CUSTOM
		_request_refresh()
	get: return _time_gradient_rotation
@export_range(-1, 1, 0.01) var time_gradient_offset: float = 0.0:
	set(value): _time_gradient_offset = value; _request_refresh()
	get: return _time_gradient_offset

@export_group("Score Style")

@export var score_color: Color = Color(1, 1, 1, 1):
	set(value): _score_color = value; _request_refresh()
	get: return _score_color
@export var score_outline_color: Color = Color(0, 0, 0, 1):
	set(value): _score_outline_color = value; _request_refresh()
	get: return _score_outline_color
@export_range(0, 512, 1) var score_outline_size: int = 0:
	set(value): _score_outline_size = maxi(value, 0); _request_refresh()
	get: return _score_outline_size
@export var score_use_gradient: bool = false:
	set(value): _score_use_gradient = value; _request_refresh()
	get: return _score_use_gradient
@export var score_gradient_preset: GradientPreset = GradientPreset.VERTICAL:
	set(value):
		_score_gradient_preset = value
		match value:
			GradientPreset.VERTICAL: _score_gradient_rotation = 0.0
			GradientPreset.HORIZONTAL: _score_gradient_rotation = 90.0
			GradientPreset.DIAGONAL: _score_gradient_rotation = 45.0
		_request_refresh()
	get: return _score_gradient_preset
@export var score_gradient_top: Color = Color(1, 1, 1, 1):
	set(value): _score_gradient_top = value; _request_refresh()
	get: return _score_gradient_top
@export var score_gradient_bottom: Color = Color(0.8, 0.8, 0.8, 1):
	set(value): _score_gradient_bottom = value; _request_refresh()
	get: return _score_gradient_bottom
@export_range(-360, 360, 0.1) var score_gradient_rotation: float = 0.0:
	set(value):
		_score_gradient_rotation = value
		_score_gradient_preset = GradientPreset.CUSTOM
		_request_refresh()
	get: return _score_gradient_rotation
@export_range(-1, 1, 0.01) var score_gradient_offset: float = 0.0:
	set(value): _score_gradient_offset = value; _request_refresh()
	get: return _score_gradient_offset

@export_group("Preview")

@export var ring_preview_value: int = 0:
	set(value): _ring_preview_value = maxi(value, 0); ring_count = _ring_preview_value; _request_refresh()
	get: return _ring_preview_value
@export var time_preview_value: float = 0.0:
	set(value): _time_preview_value = maxf(value, 0.0); time_count = _time_preview_value; _request_refresh()
	get: return _time_preview_value
@export var score_preview_value: int = 0:
	set(value): _score_preview_value = maxi(value, 0); score_count = _score_preview_value; _request_refresh()
	get: return _score_preview_value


# cached nodes
var hud_frame: Node = null
var lives_frame: Node = null
var ring_icon: Node = null
var ring_text: Label = null
var time_text: Label = null
var score_text: Label = null
var ring_flashes = {}
var ring_blink: float = 0.0
var ring_blinkt: float = 0.0
var portrait = null
var hurt_shake = {}
var ring_count: int = 0
var score_count: int = 0
var time_count: float = 0

func _ready() -> void:
	add_to_group("HUD")
	_cache_nodes()
	set_process(!Engine.is_editor_hint())
	if Engine.is_editor_hint():
		ring_count = ring_preview_value
		time_count = time_preview_value
		score_count = score_preview_value
	resetDisplay()
	_apply_styles()
	_refresh_values()
	get_viewport().size_changed.connect(_on_viewport_resized)

# handle viewport resize
func _on_viewport_resized() -> void:
	_apply_styles()
	_refresh_values()

# enter tree
func _enter_tree() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		_cache_nodes()
		_apply_all()

# pre-save notification
func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE and Engine.is_editor_hint():
		_apply_all()

# update ring display
func ring_change(value: int) -> void:
	ring_count = value
	if ring_text == null:
		return
	ring_text.text = _pad_value(value, ring_digits)

# flash ring text
func flash_ring_text(value: int) -> void:
	ring_change(value)
	if ring_icon != null:
		var r_flash = RingFlash.new(ring_icon)
		ring_flashes[r_flash] = true

# process ring flashes
func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_update_ring_blink(delta)
	var to_remove = []
	for flash in ring_flashes:
		if flash.update(delta):
			flash.destroy()
			to_remove.append(flash)
	for flash in to_remove:
		ring_flashes.erase(flash)

# update time display
func time_change(value: float) -> void:
	time_count = value
	if time_text == null:
		return
	var millis = _pad_value(floori(fposmod(value, 1.0) * 100), 2)
	var seconds = _pad_value(floori(fposmod(value, 60.0)), 2)
	var minutes = _pad_value(floori(value / 60.0), 2)
	time_text.text = minutes + ":" + seconds + time_separator + millis

# update score display
func score_change(value: int) -> void:
	score_count = value
	if score_text == null:
		return
	score_text.text = _pad_value(value, score_digits)

# reset all displays
func resetDisplay() -> void:
	ring_change(ring_count)
	time_change(time_count)
	score_change(score_count)

# cache node references
func _cache_nodes() -> void:
	hud_frame = get_node_or_null("HudFrame")
	if hud_frame == null:
		return
	lives_frame = hud_frame.get_node_or_null("LivesFrame")
	ring_icon = hud_frame.get_node_or_null("RingIcon")
	ring_text = hud_frame.get_node_or_null("RingText")
	time_text = hud_frame.get_node_or_null("TimeText")
	score_text = hud_frame.get_node_or_null("ScoreText")

# apply styles to labels
func _apply_styles() -> void:
	if ring_text == null or time_text == null or score_text == null:
		_cache_nodes()
	if ring_text != null:
		_apply_style_to_item(ring_text, "ring")
	if time_text != null:
		_apply_style_to_item(time_text, "time")
	if score_text != null:
		_apply_style_to_item(score_text, "score")
	_update_ring_blink(0.0)

func _apply_style_to_item(label: Label, prefix: String) -> void:
	var settings := _get_label_settings(label)
	settings.font_color = _safe_color(get("_" + prefix + "_color"), Color(1, 1, 1, 1))
	settings.outline_color = _safe_color(get("_" + prefix + "_outline_color"), Color(0, 0, 0, 1))
	settings.outline_size = _safe_int(get("_" + prefix + "_outline_size"), 0)
	_apply_complex_shader(label, prefix)

# apply gradient shader
func _apply_complex_shader(label: Label, prefix: String) -> void:
	var use_grad = get("_" + prefix + "_use_gradient")
	if !use_grad:
		label.material = null
		return
	var mat = label.material as ShaderMaterial
	if mat == null or mat.shader == null:
		mat = ShaderMaterial.new()
		if _cached_hud_shader == null:
			_cached_hud_shader = Shader.new()
			_cached_hud_shader.code = hud_shader_code
		mat.shader = _cached_hud_shader
		label.material = mat
	mat.set_shader_parameter("top_color", get("_" + prefix + "_gradient_top"))
	mat.set_shader_parameter("bottom_color", get("_" + prefix + "_gradient_bottom"))
	mat.set_shader_parameter("rotation", get("_" + prefix + "_gradient_rotation"))
	mat.set_shader_parameter("offset", get("_" + prefix + "_gradient_offset"))

# get or create label settings
func _get_label_settings(label: Label) -> LabelSettings:
	var settings := label.label_settings
	if settings == null:
		settings = LabelSettings.new()
	elif !label.has_meta("dse_unique_label_settings"):
		settings = settings.duplicate(true)
	label.set_meta("dse_unique_label_settings", true)
	label.label_settings = settings
	return settings

# safe color getter
func _safe_color(value: Variant, fallback: Color) -> Color:
	if value is Color:
		return value
	return fallback

# safe int getter
func _safe_int(value: Variant, fallback: int) -> int:
	if value is int or value is float:
		return maxi(int(value), 0)
	return fallback

# safe vector2 getter
func _safe_vec2(value: Variant, fallback: Vector2) -> Vector2:
	if value is Vector2:
		return value
	return fallback

# safe float getter
func _safe_float(value: Variant, fallback: float) -> float:
	if value is float or value is int:
		return float(value)
	return fallback

# refresh all values
func _refresh_values() -> void:
	if !is_inside_tree():
		return
	ring_change(ring_count)
	time_change(time_count)
	score_change(score_count)
	if Engine.is_editor_hint():
		if ring_text != null:
			ring_text.self_modulate = Color(1, 1, 1, 1)
	else:
		_update_ring_blink(0.0)

# request refresh
func _request_refresh() -> void:
	if !is_inside_tree():
		return
	if Engine.is_editor_hint():
		call_deferred("_apply_all")
	else:
		_apply_all()

# set gradient globally
func set_gradient(enabled: bool, top_color: Color, bottom_color: Color) -> void:
	_ring_use_gradient = enabled
	_ring_gradient_top = top_color
	_ring_gradient_bottom = bottom_color
	_time_use_gradient = enabled
	_time_gradient_top = top_color
	_time_gradient_bottom = bottom_color
	_score_use_gradient = enabled
	_score_gradient_top = top_color
	_score_gradient_bottom = bottom_color
	_request_refresh()

# apply all styles and values
func _apply_all() -> void:
	_cache_nodes()
	_apply_styles()
	_refresh_values()

# update ring blink effect
func _update_ring_blink(delta: float) -> void:
	if ring_text == null:
		return
	if ring_count == 0:
		ring_blinkt += delta
		ring_blink = 1.0 - (cos(ring_blinkt * 3.0) / 2.0 + 0.5)
	else:
		ring_blink *= pow(0.9, delta * 60.0)
		ring_blinkt = 0.0
	ring_text.self_modulate = Color(1, 1, 1, 1).lerp(Color(1, 0, 0, 1), ring_blink)

# pad number with zeros
func _pad_value(value: int, digits: int) -> String:
	var negative := value < 0
	var abs_value := absi(value)
	var text_value := str(abs_value)
	if text_value.length() < digits:
		text_value = "0".repeat(digits - text_value.length()) + text_value
	if negative:
		return "-" + text_value
	return text_value

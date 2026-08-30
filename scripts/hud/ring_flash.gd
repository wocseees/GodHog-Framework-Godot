class_name RingFlash

var flash_t: float = 0.0
var flash_len: float = 0.4
var flash_from: float = 1.05
var flash_to: float = 1.8

var flash: TextureRect

static var flash_texture = preload("res://assets/textures/HUD/RingFlash.png")

func _init(gui: Control) -> void:
	flash = TextureRect.new()
	flash.texture = flash_texture
	flash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flash.set_anchors_preset(Control.PRESET_CENTER)

	gui.add_child(flash)
	_update_transform(flash_from, 0.0)

# destroy flash
func destroy() -> void:
	if is_instance_valid(flash):
		flash.queue_free()

# update flash
func update(dt: float) -> bool:
	flash_t += dt
	if flash_t >= flash_len:
		return true

	var per: float = sqrt(flash_t / flash_len)
	var dia: float = lerp(flash_from, flash_to, per)
	_update_transform(dia, per)
	return false

# update transform
func _update_transform(scale_factor: float, transparency: float) -> void:
	if not is_instance_valid(flash) or not is_instance_valid(flash.get_parent()):
		return
	var parent_size = flash.get_parent().size
	var target_size = parent_size * scale_factor
	flash.size = target_size
	flash.position = (parent_size - target_size) / 2.0
	flash.modulate.a = 1.0 - transparency

class_name Ringflash

var FlashT: float = 0.0
var FlashLen: float = 0.4
var FlashFrom: float = 1.05
var FlashTo: float = 1.8

var Flash: TextureRect

static var FlashTexture = preload("res://assets/textures/HUD/Ringflash.png")

func _init(Gui: Control) -> void:
	Flash = TextureRect.new()
	Flash.texture = FlashTexture
	Flash.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	Flash.set_anchors_preset(Control.PRESET_CENTER)

	Gui.add_child(Flash)
	Updatetransform(FlashFrom, 0.0)

func Destroy() -> void:
	if is_instance_valid(Flash):
		Flash.queue_free()

func Update(Dt: float) -> bool:
	FlashT += Dt
	if FlashT >= FlashLen:
		return true

	var Per: float = sqrt(FlashT / FlashLen)
	var Dia: float = lerp(FlashFrom, FlashTo, Per)
	Updatetransform(Dia, Per)
	return false

func Updatetransform(ScaleFactor: float, Transparency: float) -> void:
	if not is_instance_valid(Flash) or not is_instance_valid(Flash.get_parent()):
		return
	var ParentSize = Flash.get_parent().size
	var TargetSize = ParentSize * ScaleFactor
	Flash.size = TargetSize
	Flash.position = (ParentSize - TargetSize) / 2.0
	Flash.modulate.a = 1.0 - Transparency

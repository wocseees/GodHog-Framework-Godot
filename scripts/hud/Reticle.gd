extends Node2D
class_name Homingreticle

const TexGlow: Texture2D = preload("res://assets/textures/HUD/Reticleglow.png")
const TexOuter: Texture2D = preload("res://assets/textures/HUD/Reticleouter.png")
const TexBrackets: Texture2D = preload("res://assets/textures/HUD/Reticlebrackets.png")
const TexInner: Texture2D = preload("res://assets/textures/HUD/Reticleinner.png")

@export var OuterSpinSpeed: float = 2.1
@export var InnerSpinSpeed: float = -3.0
@export var PulseSpeed: float = 11.0
@export var PulseAmount: float = 0.065

var Glow: Sprite2D = null
var Outer: Sprite2D = null
var Brackets: Sprite2D = null
var Inner: Sprite2D = null
var Flash: Sprite2D = null
var LockTween: Tween = null
var PrivTime: float = 0.0
var Locking: bool = false

func _ready() -> void:
	Buildlayers()

func Buildlayers() -> void:
	if Outer != null:
		return
	var AddMat := CanvasItemMaterial.new()
	AddMat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	Glow = Sprite2D.new()
	Glow.name = "Glow"
	Glow.texture = TexGlow
	Glow.material = AddMat
	Glow.modulate = Color(0.55, 1.0, 0.62, 0.72)
	add_child(Glow)

	Outer = Sprite2D.new()
	Outer.name = "OuterRing"
	Outer.texture = TexOuter
	add_child(Outer)

	Brackets = Sprite2D.new()
	Brackets.name = "Brackets"
	Brackets.texture = TexBrackets
	add_child(Brackets)

	Inner = Sprite2D.new()
	Inner.name = "InnerRing"
	Inner.texture = TexInner
	add_child(Inner)

	Flash = Sprite2D.new()
	Flash.name = "FlashRing"
	Flash.texture = TexOuter
	Flash.material = AddMat
	Flash.modulate = Color(0.85, 1.0, 0.88, 0.0)
	add_child(Flash)

func _process(Delta: float) -> void:
	if not visible:
		return
	PrivTime += Delta
	if Outer:
		Outer.rotation += OuterSpinSpeed * Delta
	if Inner:
		Inner.rotation += InnerSpinSpeed * Delta
	if not Locking:
		var Pulse := 1.0 + sin(PrivTime * PulseSpeed) * PulseAmount
		if Brackets:
			Brackets.scale = Vector2.ONE * Pulse
		if Glow:
			Glow.scale = Vector2.ONE * (1.02 + sin(PrivTime * 8.0) * 0.08)
			Glow.modulate.a = 0.62 + sin(PrivTime * 8.0) * 0.16

func Playlockon() -> void:
	if Outer == null:
		Buildlayers()
	if LockTween != null and LockTween.is_valid():
		LockTween.kill()

	PrivTime = 0.0
	Locking = true

	Brackets.scale = Vector2.ONE * 2.35
	Outer.scale = Vector2.ONE * 1.65
	Outer.rotation -= 0.65
	Inner.scale = Vector2.ONE * 0.35
	Glow.scale = Vector2.ONE * 1.65
	Glow.modulate.a = 0.95
	Flash.scale = Vector2.ONE * 0.72
	Flash.modulate = Color(0.88, 1.0, 0.90, 0.95)
	Flash.rotation = Outer.rotation

	LockTween = create_tween().set_parallel(true)
	LockTween.tween_property(Brackets, "scale", Vector2.ONE * 0.88, 0.11).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Brackets, "scale", Vector2.ONE, 0.09).set_delay(0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Outer, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Inner, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Glow, "scale", Vector2.ONE * 1.05, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Glow, "modulate:a", 0.68, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Flash, "scale", Vector2.ONE * 1.9, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	LockTween.tween_property(Flash, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	LockTween.chain().tween_callback(func(): Locking = false)

func Resetreticle() -> void:
	if LockTween != null and LockTween.is_valid():
		LockTween.kill()
	Locking = false
	if Flash:
		Flash.modulate.a = 0.0

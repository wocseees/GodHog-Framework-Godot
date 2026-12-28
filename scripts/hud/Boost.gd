@tool
class_name Boostgauge
extends Control

@export_range(0.0, 100.0, 0.5) var Energy: float = 100.0:
	set(Val):
		Energy = clampf(Val, 0.0, MaxEnergy)
		Applyvisuals()
@export var MaxEnergy: float = 100.0:
	set(Val):
		MaxEnergy = maxf(Val, 1.0)
		Energy = clampf(Energy, 0.0, MaxEnergy)
		Applyvisuals()
@export var FillColor: Color = Color(0.32, 0.72, 0.96, 1.0):
	set(Val):
		FillColor = Val
		Applyvisuals()
@export var SuperFillColor: Color = Color(1.0, 0.85, 0.18, 1.0):
	set(Val):
		SuperFillColor = Val
		Applyvisuals()
@export var UseCharacterColor: bool = false:
	set(Val):
		UseCharacterColor = Val
		Applyvisuals()
@export var ShakeEnabled: bool = true
@export var ShakeStrength: float = 1.8
@export var FlashOnRingGain: bool = true

var IsBoosting: bool = false
var IsSuperMode: bool = false
var AccentColor: Color = Color(0.32, 0.72, 0.96, 1.0)

var DisplayValue: float = 100.0
var GainFlash: float = 0.0
var AnimTime: float = 0.0
var VisualRoot: Control = null
var FillBar: TextureProgressBar = null
var FrameRect: TextureRect = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	Cachenodes()
	if VisualRoot != null:
		VisualRoot.pivot_offset = Vector2(56.0, size.y * 0.58)
	set_process(!Engine.is_editor_hint())
	DisplayValue = clampf(Energy, 0.0, maxf(MaxEnergy, 1.0))
	Applyvisuals()

func Cachenodes() -> void:
	VisualRoot = get_node_or_null("VisualRoot") as Control
	var RootSearch: Node = VisualRoot if VisualRoot != null else self
	FillBar = RootSearch.get_node_or_null("Fill") as TextureProgressBar
	FrameRect = RootSearch.get_node_or_null("Frame") as TextureRect

func Setbooststate(Val: float, MaxVal: float, Boosting: bool, Col: Color, SuperMode: bool = false) -> void:
	MaxEnergy = maxf(MaxVal, 1.0)
	Energy = clampf(Val, 0.0, MaxEnergy)
	IsBoosting = Boosting
	IsSuperMode = SuperMode
	AccentColor = Col
	if Engine.is_editor_hint():
		DisplayValue = Energy
	Applyvisuals()

func Flashgain() -> void:
	if FlashOnRingGain:
		GainFlash = 1.0
		Applyvisuals()

func _process(Delta: float) -> void:
	var Dt := clampf(Delta, 0.0, 0.05)
	AnimTime += Dt

	var Rate := 22.0 if Energy > DisplayValue else 16.0
	DisplayValue = lerpf(DisplayValue, Energy, 1.0 - exp(-Rate * Dt))
	if absf(DisplayValue - Energy) < 0.05:
		DisplayValue = Energy

	if GainFlash > 0.0:
		GainFlash = maxf(GainFlash - Dt * 3.2, 0.0)

	if VisualRoot != null:
		VisualRoot.pivot_offset = Vector2(56.0, size.y * 0.58)
		var TargetScale := Vector2.ONE
		if IsBoosting:
			TargetScale = Vector2(1.028 + 0.012 * sin(AnimTime * 28.0), 0.985)
		if GainFlash > 0.01:
			TargetScale *= (1.0 + GainFlash * 0.03)
		VisualRoot.scale = VisualRoot.scale.lerp(TargetScale, 1.0 - exp(-18.0 * Dt))

		if ShakeEnabled and IsBoosting:
			VisualRoot.position = Vector2(
				sin(AnimTime * 58.0) * ShakeStrength,
				cos(AnimTime * 73.0) * (ShakeStrength * 0.85)
			)
		elif VisualRoot.position != Vector2.ZERO:
			VisualRoot.position = VisualRoot.position.lerp(Vector2.ZERO, 1.0 - exp(-22.0 * Dt))
			if VisualRoot.position.length_squared() < 0.01:
				VisualRoot.position = Vector2.ZERO

	Applyvisuals()

func Applyvisuals() -> void:
	if FillBar == null or FrameRect == null:
		Cachenodes()
	if FillBar == null:
		return

	FillBar.min_value = 0.0
	FillBar.max_value = maxf(MaxEnergy, 1.0)
	var ShownVal := clampf(Energy if Engine.is_editor_hint() else DisplayValue, 0.0, FillBar.max_value)
	FillBar.value = ShownVal

	var ActiveCol := SuperFillColor if IsSuperMode else (AccentColor if UseCharacterColor else FillColor)
	if IsBoosting and not IsSuperMode:
		var Pulse := 0.5 + 0.5 * sin(AnimTime * 16.0)
		ActiveCol = ActiveCol.lerp(Color.WHITE, 0.16 * Pulse)
	if GainFlash > 0.01:
		ActiveCol = ActiveCol.lerp(Color.WHITE, GainFlash * 0.65)
	FillBar.tint_progress = ActiveCol

	var Mat := FillBar.material as ShaderMaterial
	if Mat != null:
		Mat.set_shader_parameter("progress_ratio", clampf(ShownVal / maxf(MaxEnergy, 1.0), 0.0, 1.0))
		Mat.set_shader_parameter("boost_active", 1.0 if IsBoosting else 0.0)
		Mat.set_shader_parameter("gain_flash", GainFlash)

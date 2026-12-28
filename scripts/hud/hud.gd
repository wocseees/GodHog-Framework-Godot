@tool
extends Node

const HudShaderCode = "shader_type canvas_item;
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

static var CachedHudShader: Shader = null
enum GradientPreset { Vertical, Horizontal, Diagonal, custom }

var PrivRingColor: Color = Color(1, 1, 1, 1)
var PrivRingOutlineColor: Color = Color(0, 0, 0, 1)
var PrivRingOutlineSize: int = 15
var PrivRingUseGradient: bool = false
var PrivRingGradientPreset: GradientPreset = GradientPreset.Vertical
var PrivRingGradientTop: Color = Color(1, 1, 1, 1)
var PrivRingGradientBottom: Color = Color(0.8, 0.8, 0.8, 1)
var PrivRingGradientRotation: float = 0.0
var PrivRingGradientOffset: float = 0.0

var PrivTimeColor: Color = Color(1, 1, 1, 1)
var PrivTimeOutlineColor: Color = Color(0, 0, 0, 1)
var PrivTimeOutlineSize: int = 15
var PrivTimeUseGradient: bool = false
var PrivTimeGradientPreset: GradientPreset = GradientPreset.Vertical
var PrivTimeGradientTop: Color = Color(1, 1, 1, 1)
var PrivTimeGradientBottom: Color = Color(0.8, 0.8, 0.8, 1)
var PrivTimeGradientRotation: float = 0.0
var PrivTimeGradientOffset: float = 0.0

var PrivScoreColor: Color = Color(1, 1, 1, 1)
var PrivScoreOutlineColor: Color = Color(0, 0, 0, 1)
var PrivScoreOutlineSize: int = 15
var PrivScoreUseGradient: bool = false
var PrivScoreGradientPreset: GradientPreset = GradientPreset.Vertical
var PrivScoreGradientTop: Color = Color(1, 1, 1, 1)
var PrivScoreGradientBottom: Color = Color(0.8, 0.8, 0.8, 1)
var PrivScoreGradientRotation: float = 0.0
var PrivScoreGradientOffset: float = 0.0

var PrivRingDigits: int = 3
var PrivScoreDigits: int = 9
var PrivTimeSeparator: String = "."
var PrivRingPreviewValue: int = 0
var PrivTimePreviewValue: float = 0.0
var PrivScorePreviewValue: int = 0

@export_group("Layout")

@export var RingDigits: int = 3:
	set(Val): PrivRingDigits = maxi(Val, 1); Requestrefresh()
	get: return PrivRingDigits
@export var ScoreDigits: int = 9:
	set(Val): PrivScoreDigits = maxi(Val, 1); Requestrefresh()
	get: return PrivScoreDigits
@export var TimeSeparator: String = ".":
	set(Val): PrivTimeSeparator = Val; Requestrefresh()
	get: return PrivTimeSeparator

@export_group("Ring Style")

@export var RingColor: Color = Color(1, 1, 1, 1):
	set(Val): PrivRingColor = Val; Requestrefresh()
	get: return PrivRingColor
@export var RingOutlineColor: Color = Color(0, 0, 0, 1):
	set(Val): PrivRingOutlineColor = Val; Requestrefresh()
	get: return PrivRingOutlineColor
@export_range(0, 512, 1) var RingOutlineSize: int = 15:
	set(Val): PrivRingOutlineSize = maxi(Val, 0); Requestrefresh()
	get: return PrivRingOutlineSize
@export var RingUseGradient: bool = false:
	set(Val): PrivRingUseGradient = Val; Requestrefresh()
	get: return PrivRingUseGradient
@export var RingGradientPreset: GradientPreset = GradientPreset.Vertical:
	set(Val):
		PrivRingGradientPreset = Val
		match Val:
			GradientPreset.Vertical: PrivRingGradientRotation = 0.0
			GradientPreset.Horizontal: PrivRingGradientRotation = 90.0
			GradientPreset.Diagonal: PrivRingGradientRotation = 45.0
		Requestrefresh()
	get: return PrivRingGradientPreset
@export var RingGradientTop: Color = Color(1, 1, 1, 1):
	set(Val): PrivRingGradientTop = Val; Requestrefresh()
	get: return PrivRingGradientTop
@export var RingGradientBottom: Color = Color(0.8, 0.8, 0.8, 1):
	set(Val): PrivRingGradientBottom = Val; Requestrefresh()
	get: return PrivRingGradientBottom
@export_range(-360, 360, 0.1) var RingGradientRotation: float = 0.0:
	set(Val):
		PrivRingGradientRotation = Val
		PrivRingGradientPreset = GradientPreset.custom
		Requestrefresh()
	get: return PrivRingGradientRotation
@export_range(-1, 1, 0.01) var RingGradientOffset: float = 0.0:
	set(Val): PrivRingGradientOffset = Val; Requestrefresh()
	get: return PrivRingGradientOffset

@export_group("Time Style")

@export var TimeColor: Color = Color(1, 1, 1, 1):
	set(Val): PrivTimeColor = Val; Requestrefresh()
	get: return PrivTimeColor
@export var TimeOutlineColor: Color = Color(0, 0, 0, 1):
	set(Val): PrivTimeOutlineColor = Val; Requestrefresh()
	get: return PrivTimeOutlineColor
@export_range(0, 512, 1) var TimeOutlineSize: int = 15:
	set(Val): PrivTimeOutlineSize = maxi(Val, 0); Requestrefresh()
	get: return PrivTimeOutlineSize
@export var TimeUseGradient: bool = false:
	set(Val): PrivTimeUseGradient = Val; Requestrefresh()
	get: return PrivTimeUseGradient
@export var TimeGradientPreset: GradientPreset = GradientPreset.Vertical:
	set(Val):
		PrivTimeGradientPreset = Val
		match Val:
			GradientPreset.Vertical: PrivTimeGradientRotation = 0.0
			GradientPreset.Horizontal: PrivTimeGradientRotation = 90.0
			GradientPreset.Diagonal: PrivTimeGradientRotation = 45.0
		Requestrefresh()
	get: return PrivTimeGradientPreset
@export var TimeGradientTop: Color = Color(1, 1, 1, 1):
	set(Val): PrivTimeGradientTop = Val; Requestrefresh()
	get: return PrivTimeGradientTop
@export var TimeGradientBottom: Color = Color(0.8, 0.8, 0.8, 1):
	set(Val): PrivTimeGradientBottom = Val; Requestrefresh()
	get: return PrivTimeGradientBottom
@export_range(-360, 360, 0.1) var TimeGradientRotation: float = 0.0:
	set(Val):
		PrivTimeGradientRotation = Val
		PrivTimeGradientPreset = GradientPreset.custom
		Requestrefresh()
	get: return PrivTimeGradientRotation
@export_range(-1, 1, 0.01) var TimeGradientOffset: float = 0.0:
	set(Val): PrivTimeGradientOffset = Val; Requestrefresh()
	get: return PrivTimeGradientOffset

@export_group("Score Style")

@export var ScoreColor: Color = Color(1, 1, 1, 1):
	set(Val): PrivScoreColor = Val; Requestrefresh()
	get: return PrivScoreColor
@export var ScoreOutlineColor: Color = Color(0, 0, 0, 1):
	set(Val): PrivScoreOutlineColor = Val; Requestrefresh()
	get: return PrivScoreOutlineColor
@export_range(0, 512, 1) var ScoreOutlineSize: int = 15:
	set(Val): PrivScoreOutlineSize = maxi(Val, 0); Requestrefresh()
	get: return PrivScoreOutlineSize
@export var ScoreUseGradient: bool = false:
	set(Val): PrivScoreUseGradient = Val; Requestrefresh()
	get: return PrivScoreUseGradient
@export var ScoreGradientPreset: GradientPreset = GradientPreset.Vertical:
	set(Val):
		PrivScoreGradientPreset = Val
		match Val:
			GradientPreset.Vertical: PrivScoreGradientRotation = 0.0
			GradientPreset.Horizontal: PrivScoreGradientRotation = 90.0
			GradientPreset.Diagonal: PrivScoreGradientRotation = 45.0
		Requestrefresh()
	get: return PrivScoreGradientPreset
@export var ScoreGradientTop: Color = Color(1, 1, 1, 1):
	set(Val): PrivScoreGradientTop = Val; Requestrefresh()
	get: return PrivScoreGradientTop
@export var ScoreGradientBottom: Color = Color(0.8, 0.8, 0.8, 1):
	set(Val): PrivScoreGradientBottom = Val; Requestrefresh()
	get: return PrivScoreGradientBottom
@export_range(-360, 360, 0.1) var ScoreGradientRotation: float = 0.0:
	set(Val):
		PrivScoreGradientRotation = Val
		PrivScoreGradientPreset = GradientPreset.custom
		Requestrefresh()
	get: return PrivScoreGradientRotation
@export_range(-1, 1, 0.01) var ScoreGradientOffset: float = 0.0:
	set(Val): PrivScoreGradientOffset = Val; Requestrefresh()
	get: return PrivScoreGradientOffset

@export_group("Preview")

@export var RingPreviewValue: int = 0:
	set(Val): PrivRingPreviewValue = maxi(Val, 0); RingCount = PrivRingPreviewValue; Requestrefresh()
	get: return PrivRingPreviewValue
@export var TimePreviewValue: float = 0.0:
	set(Val): PrivTimePreviewValue = maxf(Val, 0.0); TimeCount = PrivTimePreviewValue; Requestrefresh()
	get: return PrivTimePreviewValue
@export var ScorePreviewValue: int = 0:
	set(Val): PrivScorePreviewValue = maxi(Val, 0); ScoreCount = PrivScorePreviewValue; Requestrefresh()
	get: return PrivScorePreviewValue

const CHARICONPATHS := {
	"sonic": "res://assets/textures/HUD/hd/icons/Iconsonic.png",
	"tails": "res://assets/textures/HUD/hd/icons/Icontails.png",
	"knuckles": "res://assets/textures/HUD/hd/icons/Iconknuckles.png",
	"super_sonic": "res://assets/textures/HUD/hd/icons/Iconsupersonic.png",
}

var HudFrame: Node = null
var LivesFrame: Node = null
var CharIcon: TextureRect = null
var CharIconCache: Dictionary = {}
var RingIcon: Node = null
var RingText: Label = null
var TimeText: Label = null
var TimeSlots: Array[Label] = []
var ScoreText: Label = null
var LivesText: Label = null
var CustomBoostGauge: Control = null
var GameOverRect: Control = null
var RingFlashes = {}
var RingBlink: float = 0.0
var RingBlinkt: float = 0.0
var RingBlinkWhiteMode: bool = false
var Portrait = null
var HurtShake = {}
var RingCount: int = 0
var ScoreCount: int = 0
var TimeCount: float = 0.0
var LastTimeCentiseconds: int = -1

func _ready() -> void:
	add_to_group("HUD")
	Cachenodes()
	set_process(!Engine.is_editor_hint())
	if Engine.is_editor_hint():
		RingCount = RingPreviewValue
		TimeCount = TimePreviewValue
		ScoreCount = ScorePreviewValue
	Applystyles()
	if not Engine.is_editor_hint():
		Prewarmglyphs()
	Resetdisplay()
	var Vp := get_viewport()
	if Vp and not Vp.size_changed.is_connected(Onviewportresized):
		Vp.size_changed.connect(Onviewportresized)
	if has_node("/root/GameManager"):
		var Gm = get_node("/root/GameManager")
		if not Gm.Liveschanged.is_connected(Liveschange):
			Gm.Liveschanged.connect(Liveschange)
		if not Gm.Gameovertriggered.is_connected(Showgameover):
			Gm.Gameovertriggered.connect(Showgameover)
		if not Gm.Characterselected.is_connected(Oncharacterselected):
			Gm.Characterselected.connect(Oncharacterselected)
		Liveschange(Gm.Lives)
		Characterchange(str(Gm.SelectedCharacterId), Gm.SelectedCharacterId == "super_sonic")

func Prewarmglyphs() -> void:
	if RingText and RingText.label_settings and RingText.label_settings.font:
		var LocalFont: Font = RingText.label_settings.font
		LocalFont.get_string_size("0123456789:-", HORIZONTAL_ALIGNMENT_LEFT, -1, RingText.label_settings.font_size)
	if RingText:
		RingText.text = "0123456789:-"

func Onviewportresized() -> void:
	Applystyles()
	Refreshvalues()

func _enter_tree() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		Cachenodes()
		Applyall()

func _notification(What: int) -> void:
	if What == NOTIFICATION_EDITOR_PRE_SAVE and Engine.is_editor_hint():
		Applyall()

func Ringchange(Value: int) -> void:
	RingCount = Value
	if RingText == null:
		return
	var Formatted := Padvalue(Value, RingDigits)
	if RingText.text != Formatted:
		RingText.text = Formatted

func Flashringtext(Value: int) -> void:
	Ringchange(Value)
	if RingIcon != null:
		var RFlash = Ringflash.new(RingIcon)
		RingFlashes[RFlash] = true

func _process(Delta: float) -> void:
	if Engine.is_editor_hint():
		return
	Updateringblink(Delta)
	if RingFlashes.is_empty():
		return
	var ToRemove = []
	for Flash in RingFlashes:
		if Flash.Update(Delta):
			Flash.Destroy()
			ToRemove.append(Flash)
	for Flash in ToRemove:
		RingFlashes.erase(Flash)

func Timechange(Value: float) -> void:
	TimeCount = Value
	if TimeText == null:
		return
	var TotalCenti := floori(maxf(Value, 0.0) * 100.0)
	if TotalCenti == LastTimeCentiseconds and TimeText.text != "":
		return
	LastTimeCentiseconds = TotalCenti
	var Millis: String = Padvalue(TotalCenti % 100, 2)
	var TotalSec: int = floori(float(TotalCenti) / 100.0)
	var Seconds: String = Padvalue(TotalSec % 60, 2)
	var Minutes: String = Padvalue(floori(float(TotalSec) / 60.0), 2)
	var Formatted: String = Minutes + ":" + Seconds + TimeSeparator + Millis
	if TimeText.text != Formatted:
		TimeText.text = Formatted
	if not Engine.is_editor_hint():
		Ensuretimeslots()
		if TimeSlots.size() == 8 and Formatted.length() == 8:
			for I in range(8):
				var Ch: String = Formatted[I]
				if TimeSlots[I].text != Ch:
					TimeSlots[I].text = Ch

func Ensuretimeslots() -> void:
	if TimeText == null or TimeSlots.size() == 8:
		return
	for Child in TimeText.get_children():
		if str(Child.name).begins_with("Slot"):
			Child.queue_free()
	TimeSlots.clear()
	var Row := HBoxContainer.new()
	Row.name = "TimeSlotsRow"
	Row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Row.alignment = BoxContainer.ALIGNMENT_CENTER
	Row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Row.add_theme_constant_override("separation", 0)
	TimeText.add_child(Row)
	var FontObj: Font = TimeText.label_settings.font if TimeText.label_settings != null else null
	var FontSz: int = TimeText.label_settings.font_size if TimeText.label_settings != null else 36
	var DigitW: float = (FontObj.get_string_size("0", HORIZONTAL_ALIGNMENT_LEFT, -1, FontSz).x + 2.0) if FontObj != null else 26.0
	var SepW: float = (FontObj.get_string_size(":", HORIZONTAL_ALIGNMENT_LEFT, -1, FontSz).x + 2.0) if FontObj != null else 12.0
	for I in range(8):
		var Lbl := Label.new()
		Lbl.name = "Slot%d" % I
		Lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		Lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Lbl.custom_minimum_size = Vector2(SepW if (I == 2 or I == 5) else DigitW, 0.0)
		Lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if TimeText.label_settings != null:
			Lbl.label_settings = TimeText.label_settings
		if TimeText.material != null:
			Lbl.material = TimeText.material
		Row.add_child(Lbl)
		TimeSlots.append(Lbl)
	TimeText.self_modulate.a = 0.0

func Scorechange(Value: int) -> void:
	ScoreCount = Value
	if ScoreText == null:
		return
	var Formatted := Padvalue(Value, ScoreDigits)
	if ScoreText.text != Formatted:
		ScoreText.text = Formatted

func Setboostvisible(VisibleFlag: bool) -> void:
	if CustomBoostGauge == null:
		Cachenodes()
	if CustomBoostGauge != null:
		CustomBoostGauge.visible = VisibleFlag

func Boostchange(Value: float, MaxValue: float, Boosting: bool, LocalColor: Color, IsSuper: bool = false) -> void:
	if CustomBoostGauge == null:
		Cachenodes()
	if CustomBoostGauge != null and CustomBoostGauge.has_method("Setbooststate"):
		CustomBoostGauge.Setbooststate(Value, MaxValue, Boosting, LocalColor, IsSuper)

func Oncharacterselected(CharId: String) -> void:
	Characterchange(CharId, CharId == "super_sonic")

func Characterchange(CharId: String, IsSuper: bool = false) -> void:
	if CharIcon == null:
		Cachenodes()
	if CharIcon == null:
		return
	var Key := "super_sonic" if ((IsSuper and CharId == "sonic") or CharId == "super_sonic") else CharId
	if not CHARICONPATHS.has(Key):
		Key = "sonic"
	if not CharIconCache.has(Key):
		var Path: String = CHARICONPATHS[Key]
		if ResourceLoader.exists(Path):
			CharIconCache[Key] = load(Path) as Texture2D
	var Tex: Texture2D = CharIconCache.get(Key, null) as Texture2D
	if Tex != null and CharIcon.texture != Tex:
		CharIcon.texture = Tex

func Flashboostgain() -> void:
	if CustomBoostGauge == null:
		Cachenodes()
	if CustomBoostGauge != null and CustomBoostGauge.has_method("Flashgain"):
		CustomBoostGauge.Flashgain()

func Resetdisplay() -> void:
	LastTimeCentiseconds = -1
	Ringchange(RingCount)
	Timechange(TimeCount)
	Scorechange(ScoreCount)

func Liveschange(Value: int) -> void:
	if LivesText == null:
		Cachenodes()
	if LivesText != null:
		var Formatted := Padvalue(maxi(Value, 0), 2)
		if LivesText.text != Formatted:
			LivesText.text = Formatted

func Showgameover() -> void:
	if GameOverRect == null:
		Cachenodes()
	if GameOverRect != null:
		GameOverRect.visible = true

func Hidegameover() -> void:
	if GameOverRect == null:
		Cachenodes()
	if GameOverRect != null:
		GameOverRect.visible = false

func Cachenodes() -> void:
	HudFrame = get_node_or_null("HudFrame")
	if HudFrame != null:
		LivesFrame = HudFrame.get_node_or_null("LivesFrame")
		if LivesFrame != null:
			LivesText = LivesFrame.get_node_or_null("LivesText")
		RingIcon = HudFrame.get_node_or_null("RingIcon")
		RingText = HudFrame.get_node_or_null("RingText")
		TimeText = HudFrame.get_node_or_null("TimeText")
		ScoreText = HudFrame.get_node_or_null("ScoreText")
	else:
		var TimeFrame := get_node_or_null("TimeFrame")
		var RingsFrame := get_node_or_null("RingsFrame")
		LivesFrame = get_node_or_null("LivesFrame")
		TimeText = TimeFrame.get_node_or_null("TimeText") as Label if TimeFrame != null else null
		RingIcon = RingsFrame.get_node_or_null("RingIcon") if RingsFrame != null else null
		RingText = RingsFrame.get_node_or_null("RingText") as Label if RingsFrame != null else null
		CharIcon = LivesFrame.get_node_or_null("CharIcon") as TextureRect if LivesFrame != null else null
		LivesText = LivesFrame.get_node_or_null("LivesText") as Label if LivesFrame != null else null
		ScoreText = get_node_or_null("ScoreText") as Label
	var ParentControl := get_parent()
	if ParentControl:
		CustomBoostGauge = ParentControl.get_node_or_null("BoostGauge") as Control
		if CustomBoostGauge == null and ParentControl.get_parent():
			CustomBoostGauge = ParentControl.get_parent().get_node_or_null("BoostGauge") as Control
		GameOverRect = ParentControl.get_node_or_null("GameOverRect") as Control
		if GameOverRect == null and ParentControl.get_parent():
			GameOverRect = ParentControl.get_parent().get_node_or_null("GameOverRect") as Control

func Applystyles() -> void:
	if RingText == null or TimeText == null or ScoreText == null:
		Cachenodes()
	if RingText != null:
		Applystyletoitem(RingText, "Ring")
		RingBlinkWhiteMode = false
	if TimeText != null:
		Applystyletoitem(TimeText, "Time")
	if ScoreText != null:
		Applystyletoitem(ScoreText, "Score")
	Updateringblink(0.0)

func Applystyletoitem(LocalLabel: Label, Prefix: String) -> void:
	var Settings := Labelsettings(LocalLabel)
	Settings.font_color = Safecolor(get("Priv" + Prefix + "Color"), Color(1, 1, 1, 1))
	Settings.outline_color = Safecolor(get("Priv" + Prefix + "OutlineColor"), Color(0, 0, 0, 1))
	Settings.outline_size = Safeint(get("Priv" + Prefix + "OutlineSize"), 15)
	Applycomplexshader(LocalLabel, Prefix)

func Applycomplexshader(LocalLabel: Label, Prefix: String) -> void:
	var UseGrad = get("Priv" + Prefix + "UseGradient")
	if !UseGrad:
		LocalLabel.material = null
		return
	var Mat = LocalLabel.material as ShaderMaterial
	if Mat == null or Mat.shader == null:
		Mat = ShaderMaterial.new()
		if CachedHudShader == null:
			CachedHudShader = Shader.new()
			CachedHudShader.code = HudShaderCode
		Mat.shader = CachedHudShader
		LocalLabel.material = Mat
	Mat.set_shader_parameter("top_color", get("Priv" + Prefix + "GradientTop"))
	Mat.set_shader_parameter("bottom_color", get("Priv" + Prefix + "GradientBottom"))
	Mat.set_shader_parameter("rotation", get("Priv" + Prefix + "GradientRotation"))
	Mat.set_shader_parameter("offset", get("Priv" + Prefix + "GradientOffset"))

func Labelsettings(LocalLabel: Label) -> LabelSettings:
	var Settings := LocalLabel.label_settings
	if Settings == null:
		Settings = LabelSettings.new()
	elif !LocalLabel.has_meta("dse_unique_label_settings"):
		Settings = Settings.duplicate(true)
	LocalLabel.set_meta("dse_unique_label_settings", true)
	LocalLabel.label_settings = Settings
	return Settings

func Safecolor(Value: Variant, Fallback: Color) -> Color:
	if Value is Color:
		return Value
	return Fallback

func Safeint(Value: Variant, Fallback: int) -> int:
	if Value is int or Value is float:
		return maxi(int(Value), 0)
	return Fallback

func Safevec2(Value: Variant, Fallback: Vector2) -> Vector2:
	if Value is Vector2:
		return Value
	return Fallback

func Safefloat(Value: Variant, Fallback: float) -> float:
	if Value is float or Value is int:
		return float(Value)
	return Fallback

func Refreshvalues() -> void:
	if !is_inside_tree():
		return
	Ringchange(RingCount)
	Timechange(TimeCount)
	Scorechange(ScoreCount)
	if Engine.is_editor_hint():
		if RingText != null:
			RingText.self_modulate = Color(1, 1, 1, 1)
	else:
		Updateringblink(0.0)

func Requestrefresh() -> void:
	if !is_inside_tree():
		return
	if Engine.is_editor_hint():
		call_deferred("Applyall")
	else:
		Applyall()

func Setgradient(Enabled: bool, TopColor: Color, BottomColor: Color) -> void:
	PrivRingUseGradient = Enabled
	PrivRingGradientTop = TopColor
	PrivRingGradientBottom = BottomColor
	PrivTimeUseGradient = Enabled
	PrivTimeGradientTop = TopColor
	PrivTimeGradientBottom = BottomColor
	PrivScoreUseGradient = Enabled
	PrivScoreGradientTop = TopColor
	PrivScoreGradientBottom = BottomColor
	Requestrefresh()

func Applyall() -> void:
	Cachenodes()
	Applystyles()
	Refreshvalues()

func Updateringblink(Delta: float) -> void:
	if RingText == null:
		return
	var Mat := RingText.material as ShaderMaterial
	if RingCount == 0:
		if not RingBlinkWhiteMode:
			RingBlinkWhiteMode = true
			if Mat:
				Mat.set_shader_parameter("top_color", Color(1, 1, 1, 1))
				Mat.set_shader_parameter("bottom_color", Color(1, 1, 1, 1))
		RingBlinkt += Delta
		RingBlink = 1.0 - (cos(RingBlinkt * 3.0) / 2.0 + 0.5)
	else:
		if RingBlinkWhiteMode:
			RingBlinkWhiteMode = false
			if Mat:
				Mat.set_shader_parameter("top_color", PrivRingGradientTop)
				Mat.set_shader_parameter("bottom_color", PrivRingGradientBottom)
		RingBlink *= pow(0.9, Delta * 60.0)
		RingBlinkt = 0.0
	RingText.self_modulate = Color(1, 1, 1, 1).lerp(Color(1, 0, 0, 1), RingBlink)

func Padvalue(Value: int, Digits: int) -> String:
	var Negative := Value < 0
	var AbsValue := absi(Value)
	var TextValue := str(AbsValue)
	if TextValue.length() < Digits:
		TextValue = "0".repeat(Digits - TextValue.length()) + TextValue
	if Negative:
		return "-" + TextValue
	return TextValue

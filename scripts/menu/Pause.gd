class_name Pausemenu
extends CanvasLayer

const Presets: Array[String] = ["Low", "Medium", "High", "Ultra"]
const ShadowLabels: Array[String] = ["Off", "Low", "Medium", "High", "Ultra"]
const Scales: Array[float] = [0.5, 0.65, 0.85, 1.0]
const MsaaLabels: Array[String] = ["Off", "2x", "4x", "8x"]
const WindowModes: Array[String] = ["Windowed", "Borderless", "Fullscreen"]
const FovValues: Array[float] = [65.0, 75.0, 85.0, 95.0]
const SensValues: Array[float] = [0.5, 1.0, 1.5, 2.0]
const VolumeValues: Array[float] = [0.0, 0.25, 0.5, 0.75, 1.0]
const CharacterIds: Array[String] = ["sonic", "super_sonic", "tails", "knuckles"]
const CharacterLabels: Dictionary = {
	"sonic": "Sonic",
	"super_sonic": "Super Sonic",
	"tails": "Tails",
	"knuckles": "Knuckles",
}

const ActionLabels := {
	"move_up": "  Move forward",
	"move_down": "  Move backward",
	"move_left": "  Move left",
	"move_right": "  Move right",
	"jump": "  Jump / Homing Attack",
	"roll": "  Roll / Spindash",
	"boost": "  Boost",
	"drift": "  Drift",
	"super_transform": "  Super Transform",
	"super_fly": "  Super Fly",
	"secondary_action": "  Secondary Action",
	"tertiary_action": "  Tertiary Action"
}

const SfxHover := "res://assets/audio/sound/ui/Menuhover.wav"
const SfxOption := "res://assets/audio/sound/ui/Menuoption.wav"
const SfxSlider := "res://assets/audio/sound/ui/Menuslider.wav"
const SfxTab := "res://assets/audio/sound/ui/Menutab.wav"
const SfxPause := "res://assets/audio/sound/ui/Menupause.wav"
const SfxClose := "res://assets/audio/sound/ui/Menuclose.wav"
const SfxBack := "res://assets/audio/sound/ui/Menuback.wav"
const SfxRebind := "res://assets/audio/sound/ui/Menurebind.wav"
const SfxConfirm := "res://assets/audio/sound/ui/Menuconfirm.wav"
const SfxReset := "res://assets/audio/sound/ui/Menureset.wav"

const AbilityDefs: Array = [
	{&"key": &"CanBoost", "label": "  Boost", "desc": "Enables ground, air and rail Boost for this character."},
	{&"key": &"CanAirBoost", "label": "  Air Boost", "desc": "Allows starting Boost while airborne."},
	{&"key": &"CanDrift", "label": "  Drift", "desc": "Allows Sonic Unleashed-style high-speed corner drifting."},
	{&"key": &"CanHomingAttack", "label": "  Homing Attack", "desc": "Enables homing lock-on reticle and target attack."},
	{&"key": &"CanAirDash", "label": "  Air Dash", "desc": "Enables forward air dash when pressing Jump without a target."},
	{&"key": &"CanSpindash", "label": "  Spindash", "desc": "Enables charging a Spindash with Roll."},
	{&"key": &"CanRoll", "label": "  Roll", "desc": "Allows curling into a rolling ball."},
	{&"key": &"CanBounce", "label": "  Bounce", "desc": "Allows downward Bounce attack in mid-air."},
	{&"key": &"CanLightSpeedDash", "label": "  Light Speed Dash", "desc": "Allows dashing along nearby ring trails."},
	{&"key": &"CanAirKick", "label": "  Air Kick", "desc": "Allows performing mid-air kicks."},
	{&"key": &"CanJump", "label": "  Jump", "desc": "Enables standard jumping."},
	{&"key": &"CanFly", "label": "  Fly (Tails)", "desc": "Allows mid-air propeller flight."},
	{&"key": &"CanGlide", "label": "  Glide (Knuckles)", "desc": "Allows gliding when holding Jump in mid-air."},
	{&"key": &"CanWallClimb", "label": "  Wall Climb", "desc": "Allows climbing walls grabbed during Glide."},
	{&"key": &"CanSuperTransform", "label": "  Super Transform", "desc": "Allows transforming with 50+ rings."},
	{&"key": &"CanSuperFly", "label": "  Super Flight", "desc": "Allows free 3D flight in Super form."},
	{&"key": &"ShowBoostHud", "label": "  Show Boost HUD", "desc": "Shows the Boost gauge in HUD when Boost is enabled."},
]

var Gm = null
var RootControl: Control = null
var Backdrop: ColorRect = null
var SettingsPanel: Panel = null
var GraphicsTabBtn: Button = null
var ControlsTabBtn: Button = null
var AbilitiesTabBtn: Button = null
var GraphicsScroll: ScrollContainer = null
var ControlsScroll: ScrollContainer = null
var AbilitiesScroll: ScrollContainer = null
var GraphicsContent: VBoxContainer = null
var ControlsContent: VBoxContainer = null
var AbilitiesContent: VBoxContainer = null
var KeybindList: VBoxContainer = null
var DeviceLabel: Label = null
var SettingsDescLabel: Label = null
var ActiveTab: String = "graphics"
var AbilityTargetCharId: String = "sonic"
var AbilityTargetBtn: Button = null
var AbilityButtons: Dictionary = {}
var ResetAbilitiesBtn: Button = null

var PresetBtn: Button = null
var ScaleBtn: Button = null
var BlurBtn: Button = null
var VsyncBtn: Button = null
var MsaaBtn: Button = null
var GlowBtn: Button = null
var SsaoBtn: Button = null
var ShadowsBtn: Button = null
var CloudsBtn: Button = null
var WindowModeBtn: Button = null
var FovBtn: Button = null
var SensBtn: Button = null
var VolumeBtn: Button = null
var CharacterBtn: Button = null
var ResetKeysBtn: Button = null
var ResumeBtn: Button = null
var MainMenuBtn: Button = null

var SfxPlayer: AudioStreamPlayer = null
var SfxHoverPlayer: AudioStreamPlayer = null
var SfxPlayers: Array[AudioStreamPlayer] = []
var SfxIdx: int = 0
var HoverPlayers: Array[AudioStreamPlayer] = []
var HoverIdx: int = 0

var StylePanel: StyleBoxFlat = null
var StyleTabActive: StyleBoxFlat = null
var StyleTabInactive: StyleBoxFlat = null
var StyleRowActive: StyleBoxFlat = null
var StyleRowIdle: StyleBoxEmpty = null
var StyleBtnNormal: StyleBoxFlat = null
var StyleBtnHover: StyleBoxFlat = null
var FontRes: Font = null

var WaitingRebindAction: String = ""
var WaitingRebindBtn: Button = null
var KeybindButtons: Dictionary = {}
var IsClosing: bool = false
var LeavingToMenu: bool = false
var SwitchingCharacter: bool = false
var PanelTween: Tween = null

func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	Gm = get_node_or_null("/root/GameManager")
	if ResourceLoader.exists("res://assets/textures/HUD/Fonts/Vipnagorgiallabdit.otf"):
		FontRes = load("res://assets/textures/HUD/Fonts/Vipnagorgiallabdit.otf")
	Buildaudio()
	Buildstyles()
	Buildui()
	Refreshalllabels()
	if Gm and Gm.has_signal("DeviceChanged"):
		Gm.Devicechanged.connect(Ondevicechanged)

func Buildaudio() -> void:
	SfxPlayers.clear()
	for I in range(2):
		var Sfx := AudioStreamPlayer.new()
		Sfx.name = "UISfxPlayer" + ("" if I == 0 else str(I + 1))
		Sfx.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(Sfx)
		SfxPlayers.append(Sfx)
	SfxPlayer = SfxPlayers[0]

	HoverPlayers.clear()
	for I in range(2):
		var Hov := AudioStreamPlayer.new()
		Hov.name = "UIHoverPlayer" + ("" if I == 0 else str(I + 1))
		Hov.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(Hov)
		HoverPlayers.append(Hov)
	SfxHoverPlayer = HoverPlayers[0]

func Killvoicetween(PlayerNode: AudioStreamPlayer) -> void:
	if PlayerNode != null and PlayerNode.has_meta("_fade_tw"):
		var Tw = PlayerNode.get_meta("_fade_tw")
		if Tw is Tween and Tw.is_valid():
			Tw.kill()
		PlayerNode.remove_meta("_fade_tw")

func Playuisound(Path: String, VolumeDbVal: float = 0.0, IsHover: bool = false) -> void:
	if not ResourceLoader.exists(Path):
		return
	var Pool: Array[AudioStreamPlayer] = HoverPlayers if IsHover else SfxPlayers
	if Pool.is_empty():
		return
	var Idx: int = HoverIdx if IsHover else SfxIdx
	var CurPlayer := Pool[Idx]
	var PrevPlayer := Pool[(Idx - 1 + Pool.size()) % Pool.size()]
	if PrevPlayer != CurPlayer and is_instance_valid(PrevPlayer) and PrevPlayer.playing:
		Killvoicetween(PrevPlayer)
		if PrevPlayer.is_inside_tree():
			var FadeOutTw := PrevPlayer.create_tween()
			FadeOutTw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			FadeOutTw.tween_property(PrevPlayer, "volume_db", -42.0, 0.07).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			FadeOutTw.tween_callback(func():
				if is_instance_valid(PrevPlayer):
					PrevPlayer.stop()
			)
			PrevPlayer.set_meta("_fade_tw", FadeOutTw)
		else:
			PrevPlayer.stop()

	Killvoicetween(CurPlayer)
	CurPlayer.stream = load(Path)
	CurPlayer.pitch_scale = 1.0
	if CurPlayer.is_inside_tree():
		CurPlayer.volume_db = VolumeDbVal - 18.0
		CurPlayer.play()
		var FadeInTw := CurPlayer.create_tween()
		FadeInTw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		FadeInTw.tween_property(CurPlayer, "volume_db", VolumeDbVal, 0.025).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		CurPlayer.set_meta("_fade_tw", FadeInTw)
	else:
		CurPlayer.volume_db = VolumeDbVal
		CurPlayer.play()

	var NextIdx: int = (Idx + 1) % Pool.size()
	if IsHover:
		HoverIdx = NextIdx
	else:
		SfxIdx = NextIdx

func Buildstyles() -> void:
	StylePanel = StyleBoxFlat.new()
	StylePanel.bg_color = Color(0.96, 0.98, 1.0, 0.90)

	StyleTabActive = StyleBoxFlat.new()
	StyleTabActive.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	StyleTabActive.border_width_bottom = 3
	StyleTabActive.border_color = Color(0.24, 0.72, 0.96, 1.0)

	StyleTabInactive = StyleBoxFlat.new()
	StyleTabInactive.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	StyleTabInactive.border_width_bottom = 1
	StyleTabInactive.border_color = Color(0.55, 0.6, 0.66, 0.45)

	StyleRowActive = StyleBoxFlat.new()
	StyleRowActive.bg_color = Color(0.22, 0.44, 0.6, 0.96)
	StyleRowActive.corner_radius_top_left = 2
	StyleRowActive.corner_radius_top_right = 2
	StyleRowActive.corner_radius_bottom_right = 2
	StyleRowActive.corner_radius_bottom_left = 2
	StyleRowActive.content_margin_left = 8.0
	StyleRowActive.content_margin_right = 8.0

	StyleRowIdle = StyleBoxEmpty.new()
	StyleRowIdle.content_margin_left = 8.0
	StyleRowIdle.content_margin_right = 8.0

	StyleBtnNormal = StyleBoxFlat.new()
	StyleBtnNormal.bg_color = Color(0.97, 0.98, 1.0, 0.92)
	StyleBtnNormal.border_width_left = 2
	StyleBtnNormal.border_width_top = 2
	StyleBtnNormal.border_width_right = 2
	StyleBtnNormal.border_width_bottom = 2
	StyleBtnNormal.border_color = Color(0.38, 0.76, 0.94, 0.9)
	StyleBtnNormal.corner_radius_top_left = 2
	StyleBtnNormal.corner_radius_top_right = 2
	StyleBtnNormal.corner_radius_bottom_right = 2
	StyleBtnNormal.corner_radius_bottom_left = 2

	StyleBtnHover = StyleBoxFlat.new()
	StyleBtnHover.bg_color = Color(0.22, 0.44, 0.6, 0.96)
	StyleBtnHover.border_width_left = 2
	StyleBtnHover.border_width_top = 2
	StyleBtnHover.border_width_right = 2
	StyleBtnHover.border_width_bottom = 2
	StyleBtnHover.border_color = Color(0.38, 0.82, 1.0, 1.0)
	StyleBtnHover.corner_radius_top_left = 2
	StyleBtnHover.corner_radius_top_right = 2
	StyleBtnHover.corner_radius_bottom_right = 2
	StyleBtnHover.corner_radius_bottom_left = 2

func Createmistmaterial() -> ShaderMaterial:
	var LocalShader := Shader.new()
	LocalShader.code = "shader_type canvas_item;\nvoid fragment() {\n\tfloat v = 0.89 + 0.04 * sin(UV.x * 6.0 + UV.y * 4.0) * cos(UV.y * 5.0 - UV.x * 3.0);\n\tfloat center = 1.0 - smoothstep(0.15, 0.9, length((UV - vec2(0.5, 0.45)) * vec2(1.0, 1.3)));\n\tvec3 col = vec3(v - 0.02, v, v + 0.03) + vec3(0.05) * center;\n\tCOLOR = vec4(col, 0.86);\n}"
	var Mat := ShaderMaterial.new()
	Mat.shader = LocalShader
	return Mat

func Buildui() -> void:
	RootControl = Control.new()
	RootControl.name = "PauseRoot"
	RootControl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	RootControl.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(RootControl)

	Backdrop = ColorRect.new()
	Backdrop.name = "Backdrop"
	Backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Backdrop.color = Color(0.04, 0.08, 0.14, 0.55)
	Backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	RootControl.add_child(Backdrop)

	SettingsPanel = Panel.new()
	SettingsPanel.name = "SettingsPanel"
	SettingsPanel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	SettingsPanel.add_theme_stylebox_override("panel", StylePanel)
	RootControl.add_child(SettingsPanel)

	var Mist := ColorRect.new()
	Mist.name = "MistBackdrop"
	Mist.material = Createmistmaterial()
	Mist.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Mist.mouse_filter = Control.MOUSE_FILTER_IGNORE
	SettingsPanel.add_child(Mist)

	var Margin := MarginContainer.new()
	Margin.name = "Margin"
	Margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Margin.add_theme_constant_override("margin_left", 180)
	Margin.add_theme_constant_override("margin_right", 180)
	Margin.add_theme_constant_override("margin_top", 42)
	Margin.add_theme_constant_override("margin_bottom", 46)
	SettingsPanel.add_child(Margin)

	var Vbox := VBoxContainer.new()
	Vbox.name = "VBox"
	Vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	Vbox.add_theme_constant_override("separation", 14)
	Margin.add_child(Vbox)

	var Header := Label.new()
	Header.text = "Options"
	Header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Header.add_theme_color_override("font_color", Color(0.2, 0.64, 0.92, 1.0))
	Header.add_theme_font_size_override("font_size", 26)
	if FontRes:
		Header.add_theme_font_override("font", FontRes)
	Vbox.add_child(Header)

	var Tabs := HBoxContainer.new()
	Tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	Tabs.add_theme_constant_override("separation", 40)
	Vbox.add_child(Tabs)

	GraphicsTabBtn = Button.new()
	GraphicsTabBtn.text = "Graphics"
	GraphicsTabBtn.custom_minimum_size = Vector2(170, 38)
	GraphicsTabBtn.pressed.connect(func(): Tab("graphics"))
	GraphicsTabBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	Stylebuttonfont(GraphicsTabBtn, 18)
	Tabs.add_child(GraphicsTabBtn)

	ControlsTabBtn = Button.new()
	ControlsTabBtn.text = "Controls"
	ControlsTabBtn.custom_minimum_size = Vector2(170, 38)
	ControlsTabBtn.pressed.connect(func(): Tab("controls"))
	ControlsTabBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	Stylebuttonfont(ControlsTabBtn, 18)
	Tabs.add_child(ControlsTabBtn)

	AbilitiesTabBtn = Button.new()
	AbilitiesTabBtn.text = "Abilities"
	AbilitiesTabBtn.custom_minimum_size = Vector2(170, 38)
	AbilitiesTabBtn.pressed.connect(func(): Tab("abilities"))
	AbilitiesTabBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	Stylebuttonfont(AbilitiesTabBtn, 18)
	Tabs.add_child(AbilitiesTabBtn)

	var Divider := ColorRect.new()
	Divider.custom_minimum_size = Vector2(0, 1)
	Divider.color = Color(0.55, 0.6, 0.66, 0.45)
	Vbox.add_child(Divider)

	var ContentHolder := Control.new()
	ContentHolder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	Vbox.add_child(ContentHolder)

	GraphicsScroll = ScrollContainer.new()
	GraphicsScroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsScroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ContentHolder.add_child(GraphicsScroll)

	GraphicsContent = VBoxContainer.new()
	GraphicsContent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GraphicsContent.add_theme_constant_override("separation", 12)
	GraphicsScroll.add_child(GraphicsContent)

	CharacterBtn = Createoptionrow(GraphicsContent, "  Character", Cyclecharacter, "Switch playable character immediately during gameplay.")
	PresetBtn = Createoptionrow(GraphicsContent, "  Quality preset", Cyclepreset, "Adjusts overall visual quality and post-processing preset.")
	ScaleBtn = Createoptionrow(GraphicsContent, "  Resolution scale", Cyclescale, "Changes internal 3D rendering resolution scale.")
	BlurBtn = Createoptionrow(GraphicsContent, "  Motion blur", Toggleblur, "Toggles directional camera & speed motion blur.")
	VsyncBtn = Createoptionrow(GraphicsContent, "  V-Sync", Togglevsync, "Synchronizes frame presentation with display refresh rate.")
	MsaaBtn = Createoptionrow(GraphicsContent, "  Anti-Aliasing", Cyclemsaa, "Adjusts multisample anti-aliasing smoothing level.")
	GlowBtn = Createoptionrow(GraphicsContent, "  Glow / Bloom", Toggleglow, "Toggles HDR glow and bloom lighting effects.")
	SsaoBtn = Createoptionrow(GraphicsContent, "  Ambient Occlusion", Togglessao, "Toggles screen-space ambient occlusion shadows.")
	ShadowsBtn = Createoptionrow(GraphicsContent, "  Shadows", Cycleshadows, "Adjusts directional shadow detail and cascade quality.")
	CloudsBtn = Createoptionrow(GraphicsContent, "  Sky clouds", Toggleclouds, "Toggles procedural sky clouds for higher performance.")
	WindowModeBtn = Createoptionrow(GraphicsContent, "  Window mode", Cyclewindowmode, "Switches between Windowed, Borderless, and Fullscreen display modes.")
	FovBtn = Createoptionrow(GraphicsContent, "  Camera FOV", Cyclefov, "Adjusts base camera field of view during gameplay.")
	SensBtn = Createoptionrow(GraphicsContent, "  Mouse sensitivity", Cyclesens, "Adjusts camera mouse look sensitivity multiplier.")
	VolumeBtn = Createoptionrow(GraphicsContent, "  Master volume", Cyclevolume, "Adjusts master audio volume level.")

	ControlsScroll = ScrollContainer.new()
	ControlsScroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ControlsScroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	ControlsScroll.visible = false
	ContentHolder.add_child(ControlsScroll)

	ControlsContent = VBoxContainer.new()
	ControlsContent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ControlsContent.add_theme_constant_override("separation", 10)
	ControlsScroll.add_child(ControlsContent)

	var DevRow := HBoxContainer.new()
	DevRow.alignment = BoxContainer.ALIGNMENT_CENTER
	DevRow.add_theme_constant_override("separation", 32)
	ControlsContent.add_child(DevRow)

	var DevTitle := Label.new()
	DevTitle.custom_minimum_size = Vector2(280, 34)
	DevTitle.text = "  Active device"
	DevTitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	DevTitle.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1.0))
	DevTitle.add_theme_font_size_override("font_size", 19)
	if FontRes:
		DevTitle.add_theme_font_override("font", FontRes)
	DevRow.add_child(DevTitle)

	DeviceLabel = Label.new()
	DeviceLabel.custom_minimum_size = Vector2(260, 34)
	DeviceLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	DeviceLabel.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	DeviceLabel.add_theme_color_override("font_color", Color(0.16, 0.56, 0.85, 1.0))
	DeviceLabel.add_theme_font_size_override("font_size", 18)
	if FontRes:
		DeviceLabel.add_theme_font_override("font", FontRes)
	DeviceLabel.text = Gm.CurrentDevice.to_upper() if Gm else "PC"
	DevRow.add_child(DeviceLabel)

	KeybindList = VBoxContainer.new()
	KeybindList.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	KeybindList.add_theme_constant_override("separation", 8)
	ControlsContent.add_child(KeybindList)

	Populatekeybinds()

	ResetKeysBtn = Button.new()
	ResetKeysBtn.text = "Reset to defaults"
	ResetKeysBtn.custom_minimum_size = Vector2(240, 36)
	ResetKeysBtn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Applyoptionbtnstyle(ResetKeysBtn, 17)
	ResetKeysBtn.pressed.connect(Onresetcontrols)
	ResetKeysBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	ControlsContent.add_child(ResetKeysBtn)

	AbilitiesScroll = ScrollContainer.new()
	AbilitiesScroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	AbilitiesScroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	AbilitiesScroll.visible = false
	ContentHolder.add_child(AbilitiesScroll)

	AbilitiesContent = VBoxContainer.new()
	AbilitiesContent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	AbilitiesContent.add_theme_constant_override("separation", 10)
	AbilitiesScroll.add_child(AbilitiesContent)

	AbilityTargetBtn = Createoptionrow(AbilitiesContent, "  Character", Cycleabilitytargetcharacter, "Select which character's abilities you want to customize.")
	AbilityButtons.clear()
	for Def in AbilityDefs:
		var AKey: StringName = Def[&"key"]
		var ALbl: String = Def[&"label"]
		var ADesc: String = Def[&"desc"]
		var AbBtn := Createoptionrow(AbilitiesContent, ALbl, func(): Togglecharacterability(AKey), ADesc)
		AbilityButtons[AKey] = AbBtn

	ResetAbilitiesBtn = Button.new()
	ResetAbilitiesBtn.text = "Reset character defaults"
	ResetAbilitiesBtn.custom_minimum_size = Vector2(260, 36)
	ResetAbilitiesBtn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Applyoptionbtnstyle(ResetAbilitiesBtn, 17)
	ResetAbilitiesBtn.pressed.connect(Onresetabilities)
	ResetAbilitiesBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	AbilitiesContent.add_child(ResetAbilitiesBtn)

	SettingsDescLabel = Label.new()
	SettingsDescLabel.text = "Adjusts display and graphics quality settings."
	SettingsDescLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	SettingsDescLabel.add_theme_color_override("font_color", Color(0.3, 0.34, 0.4, 0.92))
	SettingsDescLabel.add_theme_font_size_override("font_size", 16)
	if FontRes:
		SettingsDescLabel.add_theme_font_override("font", FontRes)
	Vbox.add_child(SettingsDescLabel)

	var FooterDivider := ColorRect.new()
	FooterDivider.custom_minimum_size = Vector2(0, 1)
	FooterDivider.color = Color(0.55, 0.6, 0.66, 0.45)
	Vbox.add_child(FooterDivider)

	var Prompts := Label.new()
	Prompts.text = "Enter  Select     Esc  Resume     R  Reset to default"
	Prompts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Prompts.add_theme_color_override("font_color", Color(0.18, 0.22, 0.26, 0.9))
	Prompts.add_theme_font_size_override("font_size", 14)
	if FontRes:
		Prompts.add_theme_font_override("font", FontRes)
	Vbox.add_child(Prompts)

	var Footer := HBoxContainer.new()
	Footer.alignment = BoxContainer.ALIGNMENT_CENTER
	Footer.add_theme_constant_override("separation", 32)
	Vbox.add_child(Footer)

	ResumeBtn = Button.new()
	ResumeBtn.text = "Resume"
	ResumeBtn.custom_minimum_size = Vector2(180, 40)
	Applyoptionbtnstyle(ResumeBtn, 18)
	ResumeBtn.pressed.connect(Closepause)
	ResumeBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	Footer.add_child(ResumeBtn)

	MainMenuBtn = Button.new()
	MainMenuBtn.text = "Main Menu"
	MainMenuBtn.custom_minimum_size = Vector2(180, 40)
	Applyoptionbtnstyle(MainMenuBtn, 18)
	MainMenuBtn.pressed.connect(Onmainmenupressed)
	MainMenuBtn.mouse_entered.connect(func(): Playuisound(SfxHover, -6.0, true))
	Footer.add_child(MainMenuBtn)

	Applytabstyles("graphics")

func Stylebuttonfont(Btn: Button, Size: int) -> void:
	Btn.add_theme_font_size_override("font_size", Size)
	if FontRes:
		Btn.add_theme_font_override("font", FontRes)

func Applyoptionbtnstyle(Btn: Button, FontSizeVal: int = 18) -> void:
	Btn.add_theme_stylebox_override("normal", StyleBtnNormal)
	Btn.add_theme_stylebox_override("hover", StyleBtnHover)
	Btn.add_theme_stylebox_override("pressed", StyleBtnHover)
	Btn.add_theme_stylebox_override("focus", StyleBtnHover)
	Btn.add_theme_color_override("font_color", Color(0.14, 0.17, 0.22, 1.0))
	Btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
	Btn.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0, 1.0))
	Btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
	Stylebuttonfont(Btn, FontSizeVal)

func Connectoptionrow(Btn: Button, RowLabel: Label, DescText: String) -> void:
	Btn.mouse_entered.connect(func():
		Onoptionrowfocus(RowLabel, DescText, true)
		Playuisound(SfxHover, -6.0, true)
	)
	Btn.focus_entered.connect(func(): Onoptionrowfocus(RowLabel, DescText, true))
	Btn.mouse_exited.connect(func(): Onoptionrowfocus(RowLabel, DescText, false))
	Btn.focus_exited.connect(func(): Onoptionrowfocus(RowLabel, DescText, false))

func Onoptionrowfocus(RowLabel: Label, DescText: String, Active: bool) -> void:
	if is_instance_valid(RowLabel):
		if Active:
			RowLabel.add_theme_stylebox_override("normal", StyleRowActive)
			RowLabel.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		else:
			RowLabel.add_theme_stylebox_override("normal", StyleRowIdle)
			RowLabel.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1.0))
	if Active and is_instance_valid(SettingsDescLabel):
		SettingsDescLabel.text = DescText

func Createoptionrow(Parent: VBoxContainer, LabelText: String, Callback: Callable, DescText: String) -> Button:
	var Row := HBoxContainer.new()
	Row.alignment = BoxContainer.ALIGNMENT_CENTER
	Row.add_theme_constant_override("separation", 32)
	Parent.add_child(Row)

	var Lbl := Label.new()
	Lbl.text = LabelText
	Lbl.custom_minimum_size = Vector2(280, 36)
	Lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Lbl.add_theme_stylebox_override("normal", StyleRowIdle)
	Lbl.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1.0))
	Lbl.add_theme_font_size_override("font_size", 20)
	if FontRes:
		Lbl.add_theme_font_override("font", FontRes)
	Row.add_child(Lbl)

	var Btn := Button.new()
	Btn.custom_minimum_size = Vector2(260, 36)
	Applyoptionbtnstyle(Btn, 18)
	Btn.pressed.connect(Callback)
	Connectoptionrow(Btn, Lbl, DescText)
	Row.add_child(Btn)
	return Btn

func Populatekeybinds() -> void:
	for Child in KeybindList.get_children():
		Child.queue_free()
	KeybindButtons.clear()

	if Gm == null:
		return

	for Action in Gm.DefaultKeybinds.keys():
		var Row := HBoxContainer.new()
		Row.alignment = BoxContainer.ALIGNMENT_CENTER
		Row.add_theme_constant_override("separation", 32)
		KeybindList.add_child(Row)

		var Lbl := Label.new()
		Lbl.text = ActionLabels.get(Action, "  " + Action.capitalize())
		Lbl.custom_minimum_size = Vector2(280, 34)
		Lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Lbl.add_theme_stylebox_override("normal", StyleRowIdle)
		Lbl.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1.0))
		Lbl.add_theme_font_size_override("font_size", 18)
		if FontRes:
			Lbl.add_theme_font_override("font", FontRes)
		Row.add_child(Lbl)

		var Btn := Button.new()
		Btn.custom_minimum_size = Vector2(260, 34)
		Applyoptionbtnstyle(Btn, 17)
		Btn.text = Gm.Actionkeyname(Action)
		var BoundAction: String = Action
		Btn.pressed.connect(func(): Startrebind(BoundAction, Btn))
		Connectoptionrow(Btn, Lbl, "Press Enter or click to rebind " + Lbl.text.strip_edges() + ".")
		Row.add_child(Btn)
		KeybindButtons[Action] = Btn

func Styletabbutton(Btn: Button, IsActive: bool) -> void:
	if Btn == null:
		return
	Btn.add_theme_color_override("font_color", Color(0.14, 0.17, 0.22, 1.0) if IsActive else Color(0.38, 0.42, 0.48, 0.82))
	Btn.add_theme_color_override("font_hover_color", Color(0.14, 0.17, 0.22, 1.0))
	Btn.add_theme_stylebox_override("normal", StyleTabActive if IsActive else StyleTabInactive)
	Btn.add_theme_stylebox_override("hover", StyleTabActive if IsActive else StyleTabInactive)
	Btn.add_theme_stylebox_override("focus", StyleTabActive if IsActive else StyleTabInactive)

func Applytabstyles(TabName: String) -> void:
	ActiveTab = TabName
	var IsGraphics := TabName == "graphics"
	var IsControls := TabName == "controls"
	var IsAbilities := TabName == "abilities"
	GraphicsScroll.visible = IsGraphics
	ControlsScroll.visible = IsControls
	if AbilitiesScroll:
		AbilitiesScroll.visible = IsAbilities

	Styletabbutton(GraphicsTabBtn, IsGraphics)
	Styletabbutton(ControlsTabBtn, IsControls)
	Styletabbutton(AbilitiesTabBtn, IsAbilities)

func Activetabcontent() -> VBoxContainer:
	match ActiveTab:
		"controls":
			return ControlsContent
		"abilities":
			return AbilitiesContent
		_:
			return GraphicsContent

func Tab(TabName: String) -> void:
	Cancelrebind()
	Playuisound(SfxTab)
	Applytabstyles(TabName)
	if SettingsDescLabel:
		match TabName:
			"controls":
				SettingsDescLabel.text = "Rebind keyboard controls or restore defaults."
			"abilities":
				SettingsDescLabel.text = "Toggle individual abilities ON/OFF per character."
			_:
				SettingsDescLabel.text = "Adjusts display and graphics quality settings."
	Staggerrows(Activetabcontent().get_children(), 0.025)

func Punch(C: Control) -> void:
	if not is_instance_valid(C):
		return
	C.pivot_offset = C.size * 0.5
	var Tw := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Tw.tween_property(C, "scale", Vector2(1.06, 1.06), 0.07)
	Tw.tween_property(C, "scale", Vector2.ONE, 0.18)

func Staggerrows(Nodes: Array, Step: float = 0.025) -> void:
	for I in range(Nodes.size()):
		var N = Nodes[I]
		if N is Control:
			N.modulate.a = 0.0
			N.pivot_offset = Vector2(0.0, N.size.y * 0.5)
			N.scale = Vector2(0.96, 0.96)
			var Tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			Tw.tween_property(N, "modulate:a", 1.0, 0.22).set_delay(I * Step)
			Tw.tween_property(N, "scale", Vector2.ONE, 0.26).set_delay(I * Step)

func Findclosestfloatidx(Arr: Array, Value: float) -> int:
	var CurIdx := 0
	var BestDiff := 999.0
	for I in range(Arr.size()):
		var Diff := absf(float(Arr[I]) - Value)
		if Diff < BestDiff:
			BestDiff = Diff
			CurIdx = I
	return CurIdx

func Cyclepreset() -> void:
	if Gm == null:
		return
	var CurIdx: int = maxi(Presets.find(Gm.GraphicsPreset.capitalize()), 0)
	var NextIdx: int = (CurIdx + 1) % Presets.size()
	Gm.Setgraphicspreset(Presets[NextIdx].to_lower())
	Refreshalllabels()
	Punch(PresetBtn)
	Playuisound(SfxOption)

func Cyclescale() -> void:
	if Gm == null:
		return
	var CurIdx := Findclosestfloatidx(Scales, Gm.RenderScale)
	var NextIdx: int = (CurIdx + 1) % Scales.size()
	Gm.Setrenderscale(Scales[NextIdx])
	Refreshalllabels()
	Punch(ScaleBtn)
	Playuisound(SfxSlider)

func Toggleblur() -> void:
	if Gm == null:
		return
	Gm.Setmotionblur(not Gm.MotionBlurEnabled)
	Refreshalllabels()
	Punch(BlurBtn)
	Playuisound(SfxOption)

func Togglevsync() -> void:
	if Gm == null:
		return
	Gm.Setvsync(not Gm.VsyncEnabled)
	Refreshalllabels()
	Punch(VsyncBtn)
	Playuisound(SfxOption)

func Cyclemsaa() -> void:
	if Gm == null:
		return
	Gm.Setmsaa((Gm.MsaaLevel + 1) % MsaaLabels.size())
	Refreshalllabels()
	Punch(MsaaBtn)
	Playuisound(SfxOption)

func Toggleglow() -> void:
	if Gm == null:
		return
	Gm.Setglow(not Gm.GlowEnabled)
	Refreshalllabels()
	Punch(GlowBtn)
	Playuisound(SfxOption)

func Togglessao() -> void:
	if Gm == null:
		return
	Gm.Setssao(not Gm.SsaoEnabled)
	Refreshalllabels()
	Punch(SsaoBtn)
	Playuisound(SfxOption)

func Cycleshadows() -> void:
	if Gm == null:
		return
	var Idx := (maxi(ShadowLabels.find(Gm.ShadowQuality.capitalize()), 0) + 1) % ShadowLabels.size()
	Gm.Setshadowquality(ShadowLabels[Idx].to_lower())
	Refreshalllabels()
	Punch(ShadowsBtn)
	Playuisound(SfxOption)

func Toggleclouds() -> void:
	if Gm == null:
		return
	Gm.Setclouds(not Gm.CloudsEnabled)
	Refreshalllabels()
	Punch(CloudsBtn)
	Playuisound(SfxOption)

func Cyclewindowmode() -> void:
	if Gm == null:
		return
	Gm.Setwindowmode((Gm.WindowMode + 1) % WindowModes.size())
	Refreshalllabels()
	Punch(WindowModeBtn)
	Playuisound(SfxOption)

func Cyclefov() -> void:
	if Gm == null:
		return
	var NextIdx := (Findclosestfloatidx(FovValues, Gm.CameraFov) + 1) % FovValues.size()
	Gm.Setcamerafov(FovValues[NextIdx])
	Refreshalllabels()
	Punch(FovBtn)
	Playuisound(SfxSlider)

func Cyclesens() -> void:
	if Gm == null:
		return
	var NextIdx := (Findclosestfloatidx(SensValues, Gm.MouseSensitivity) + 1) % SensValues.size()
	Gm.Setmousesensitivity(SensValues[NextIdx])
	Refreshalllabels()
	Punch(SensBtn)
	Playuisound(SfxSlider)

func Cyclevolume() -> void:
	if Gm == null:
		return
	var NextIdx := (Findclosestfloatidx(VolumeValues, Gm.MasterVolume) + 1) % VolumeValues.size()
	Gm.Setmastervolume(VolumeValues[NextIdx])
	Refreshalllabels()
	Punch(VolumeBtn)
	Playuisound(SfxSlider)

func Cyclecharacter() -> void:
	if SwitchingCharacter:
		return
	SwitchingCharacter = true
	var P := get_parent()
	var CurId: String = ""
	if P != null and "CharacterId" in P:
		CurId = str(P.CharacterId)
	elif Gm != null and "SelectedCharacterId" in Gm:
		CurId = str(Gm.SelectedCharacterId)
	var CurIdx: int = maxi(CharacterIds.find(CurId), 0)
	var NextId: String = CharacterIds[(CurIdx + 1) % CharacterIds.size()]
	if Gm != null and Gm.has_method("Selectchar"):
		Gm.Selectchar(NextId)
	if P != null and P.has_method("Morph"):
		P.Morph(NextId)
	AbilityTargetCharId = NextId
	Refreshalllabels()
	Punch(CharacterBtn)
	Playuisound(SfxConfirm)
	SwitchingCharacter = false

func Playernode() -> Node:
	return get_parent()

func Cycleabilitytargetcharacter() -> void:
	var CurIdx: int = maxi(CharacterIds.find(AbilityTargetCharId), 0)
	AbilityTargetCharId = CharacterIds[(CurIdx + 1) % CharacterIds.size()]
	Refreshabilitylabels()
	Punch(AbilityTargetBtn)
	Playuisound(SfxOption)

func Togglecharacterability(AbilityKey: StringName) -> void:
	var P := Playernode()
	var Ab: Characterabilities = P.Charmoves(AbilityTargetCharId) if (P != null and P.has_method("Charmoves")) else null
	if Ab == null:
		return
	var NewVal: bool = not Ab.Isenabled(AbilityKey)
	if P.has_method("Toggleability"):
		P.Toggleability(AbilityKey, NewVal, AbilityTargetCharId)
	else:
		Ab.Setenabled(AbilityKey, NewVal)
	Refreshabilitylabels()
	var Btn: Button = AbilityButtons.get(AbilityKey, null) as Button
	if Btn:
		Punch(Btn)
	Playuisound(SfxOption)

func Onresetabilities() -> void:
	var P := Playernode()
	if P != null and P.has_method("Resetabilities"):
		P.Resetabilities(AbilityTargetCharId)
	Refreshabilitylabels()
	if ResetAbilitiesBtn:
		Punch(ResetAbilitiesBtn)
	Playuisound(SfxReset)

func Refreshabilitylabels() -> void:
	if AbilityTargetBtn:
		AbilityTargetBtn.text = str(CharacterLabels.get(AbilityTargetCharId, AbilityTargetCharId.capitalize()))
	var P := Playernode()
	var Ab: Characterabilities = null
	if P != null and P.has_method("Charmoves"):
		Ab = P.Charmoves(AbilityTargetCharId)
	else:
		Ab = Charinfo.Getabilities(AbilityTargetCharId)
	for AbilityKey in AbilityButtons.keys():
		var Btn: Button = AbilityButtons[AbilityKey]
		if is_instance_valid(Btn):
			var Enabled: bool = Ab.Isenabled(AbilityKey) if Ab != null else true
			Btn.text = "ON" if Enabled else "OFF"

func Startrebind(Action: String, Btn: Button) -> void:
	Cancelrebind()
	WaitingRebindAction = Action
	WaitingRebindBtn = Btn
	Btn.text = "PRESS ANY KEY..."
	Punch(Btn)
	Playuisound(SfxRebind)

func Cancelrebind() -> void:
	if WaitingRebindAction != "" and is_instance_valid(WaitingRebindBtn) and Gm != null:
		WaitingRebindBtn.text = Gm.Actionkeyname(WaitingRebindAction)
	WaitingRebindAction = ""
	WaitingRebindBtn = null

func Onresetcontrols() -> void:
	Cancelrebind()
	if Gm != null:
		Gm.Resetkeybinds()
	Refreshalllabels()
	Punch(ResetKeysBtn)
	Playuisound(SfxReset)

func Resetcurrenttabtodefaults() -> void:
	if ActiveTab == "controls" or (ControlsScroll and ControlsScroll.visible):
		Onresetcontrols()
	elif ActiveTab == "abilities" or (AbilitiesScroll and AbilitiesScroll.visible):
		Onresetabilities()
	elif Gm != null:
		Gm.Setwindowmode(0)
		Gm.Setcamerafov(75.0)
		Gm.Setmousesensitivity(1.0)
		Gm.Setmastervolume(1.0)
		Gm.Setgraphicspreset("high")
		Refreshalllabels()
		Playuisound(SfxConfirm)

func Ondevicechanged(Device: String) -> void:
	if is_instance_valid(DeviceLabel):
		DeviceLabel.text = Device.to_upper()

func Refreshalllabels() -> void:
	if Gm == null:
		return
	if PresetBtn:
		PresetBtn.text = Presets[maxi(Presets.find(Gm.GraphicsPreset.capitalize()), 0)]
	if ScaleBtn:
		ScaleBtn.text = "%d%%" % int(round(Gm.RenderScale * 100.0))
	if BlurBtn:
		BlurBtn.text = "ON" if Gm.MotionBlurEnabled else "OFF"
	if VsyncBtn:
		VsyncBtn.text = "ON" if Gm.VsyncEnabled else "OFF"
	if MsaaBtn:
		MsaaBtn.text = MsaaLabels[clampi(Gm.MsaaLevel, 0, MsaaLabels.size() - 1)]
	if GlowBtn:
		GlowBtn.text = "ON" if Gm.GlowEnabled else "OFF"
	if SsaoBtn:
		SsaoBtn.text = "ON" if Gm.SsaoEnabled else "OFF"
	if ShadowsBtn:
		ShadowsBtn.text = ShadowLabels[maxi(ShadowLabels.find(Gm.ShadowQuality.capitalize()), 0)]
	if CloudsBtn:
		CloudsBtn.text = "ON" if Gm.CloudsEnabled else "OFF"
	if WindowModeBtn:
		WindowModeBtn.text = WindowModes[clampi(Gm.WindowMode, 0, WindowModes.size() - 1)]
	if FovBtn:
		FovBtn.text = "%d" % int(round(Gm.CameraFov))
	if SensBtn:
		SensBtn.text = "%.1fx" % Gm.MouseSensitivity
	if VolumeBtn:
		VolumeBtn.text = "%d%%" % int(round(Gm.MasterVolume * 100.0))
	if CharacterBtn:
		var P := get_parent()
		var CurChar: String = str(P.CharacterId) if (P != null and "CharacterId" in P) else str(Gm.SelectedCharacterId)
		CharacterBtn.text = str(CharacterLabels.get(CurChar, CurChar.capitalize()))
	if DeviceLabel:
		DeviceLabel.text = Gm.CurrentDevice.to_upper()
	for Action in KeybindButtons.keys():
		var Btn: Button = KeybindButtons[Action]
		if is_instance_valid(Btn):
			Btn.text = Gm.Actionkeyname(Action)
	Refreshabilitylabels()

func Musicmanager():
	var P := get_parent()
	if P != null and "MusicManager" in P:
		return P.MusicManager
	return null

func Onmainmenupressed() -> void:
	if LeavingToMenu or IsClosing:
		return
	LeavingToMenu = true
	Cancelrebind()
	Playuisound(SfxBack)
	var Mm = Musicmanager()
	if Mm != null and Mm.has_method("Fadeout"):
		Mm.Fadeout(0.32)
	if PanelTween and PanelTween.is_valid():
		PanelTween.kill()
	if Backdrop and SettingsPanel and is_inside_tree():
		PanelTween = create_tween().set_parallel(true)
		PanelTween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		PanelTween.tween_property(SettingsPanel, "modulate:a", 0.0, 0.25)
		PanelTween.tween_property(Backdrop, "color", Color(0.0, 0.0, 0.0, 1.0), 0.35)
		PanelTween.chain().tween_callback(Finishreturntomenu)
	else:
		Finishreturntomenu()

func Finishreturntomenu() -> void:
	visible = false
	IsClosing = false
	LeavingToMenu = false
	if Gm != null and Gm.has_method("Clearcheckpoint"):
		Gm.Clearcheckpoint()
	var SceneTreeRef := get_tree()
	if SceneTreeRef:
		SceneTreeRef.paused = false
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		SceneTreeRef.change_scene_to_file("res://scenes/title/Main.tscn")

func Openpause() -> void:
	if LeavingToMenu:
		return
	if IsClosing:
		if PanelTween and PanelTween.is_valid():
			PanelTween.kill()
		IsClosing = false
	Gm = get_node_or_null("/root/GameManager")
	var P := Playernode()
	if P != null and "CharacterId" in P:
		AbilityTargetCharId = "super_sonic" if ("IsSuperSonic" in P and P.IsSuperSonic) else str(P.CharacterId)
	elif Gm != null and "SelectedCharacterId" in Gm:
		AbilityTargetCharId = str(Gm.SelectedCharacterId)
	Cancelrebind()
	Refreshalllabels()
	visible = true
	var SceneTreeRef := get_tree()
	if SceneTreeRef:
		SceneTreeRef.paused = true
	var Mm = Musicmanager()
	if Mm != null and Mm.has_method("Setpaused"):
		Mm.Setpaused(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Playuisound(SfxPause)

	if Backdrop and SettingsPanel:
		Backdrop.color = Color(0.04, 0.08, 0.14, 0.55)
		Backdrop.modulate.a = 0.0
		SettingsPanel.pivot_offset = SettingsPanel.size * 0.5
		SettingsPanel.modulate.a = 0.0
		SettingsPanel.scale = Vector2(0.92, 0.92)
		SettingsPanel.position.y = 28.0
		if PanelTween and PanelTween.is_valid():
			PanelTween.kill()
		PanelTween = create_tween().set_parallel(true)
		PanelTween.tween_property(Backdrop, "modulate:a", 1.0, 0.2)
		PanelTween.tween_property(SettingsPanel, "modulate:a", 1.0, 0.22)
		PanelTween.tween_property(SettingsPanel, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		PanelTween.tween_property(SettingsPanel, "position:y", 0.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	Staggerrows(Activetabcontent().get_children(), 0.025)
	if ResumeBtn:
		ResumeBtn.grab_focus()

func Closepause() -> void:
	if not visible or IsClosing or LeavingToMenu:
		return
	IsClosing = true
	Cancelrebind()
	Playuisound(SfxClose)
	var Mm = Musicmanager()
	if Mm != null and Mm.has_method("Setpaused"):
		Mm.Setpaused(false)

	if Backdrop and SettingsPanel:
		SettingsPanel.pivot_offset = SettingsPanel.size * 0.5
		if PanelTween and PanelTween.is_valid():
			PanelTween.kill()
		PanelTween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		PanelTween.tween_property(Backdrop, "modulate:a", 0.0, 0.16)
		PanelTween.tween_property(SettingsPanel, "modulate:a", 0.0, 0.16)
		PanelTween.tween_property(SettingsPanel, "scale", Vector2(0.95, 0.95), 0.16)
		PanelTween.chain().tween_callback(Finishclosepause)
	else:
		Finishclosepause()

func Finishclosepause() -> void:
	IsClosing = false
	visible = false
	if SettingsPanel:
		SettingsPanel.scale = Vector2.ONE
		SettingsPanel.position.y = 0.0
		SettingsPanel.modulate.a = 1.0
	if Backdrop:
		Backdrop.modulate.a = 1.0
	var SceneTreeRef := get_tree()
	if SceneTreeRef:
		SceneTreeRef.paused = false
	if DisplayServer.get_name() != "headless":
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func Togglepause() -> void:
	if LeavingToMenu:
		return
	if visible and not IsClosing:
		Closepause()
	elif not visible:
		Openpause()

func _input(Event: InputEvent) -> void:
	if not visible or IsClosing or LeavingToMenu:
		return
	if WaitingRebindAction != "":
		if Event is InputEventKey and Event.pressed and not Event.echo:
			var Code: Key = Event.physical_keycode if Event.physical_keycode != 0 else Event.keycode
			if Code == KEY_ESCAPE:
				Cancelrebind()
				Playuisound(SfxBack)
			else:
				if Gm != null:
					Gm.Rebindactionkey(WaitingRebindAction, Code)
				Cancelrebind()
				Refreshalllabels()
				Playuisound(SfxConfirm)
			var Vp := get_viewport()
			if Vp:
				Vp.set_input_as_handled()
		return

	if Event is InputEventKey and Event.pressed and not Event.echo:
		if Event.keycode == KEY_R:
			Resetcurrenttabtodefaults()
			var VpR := get_viewport()
			if VpR:
				VpR.set_input_as_handled()
			return
		if Event.keycode == KEY_ESCAPE:
			Closepause()
			var VpEsc := get_viewport()
			if VpEsc:
				VpEsc.set_input_as_handled()

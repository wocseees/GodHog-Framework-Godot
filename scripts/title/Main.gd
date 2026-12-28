extends Control

@export var LevelScenePath: String = "res://scenes/levels/Level.tscn"
@export var LoadingScenePath: String = "res://scenes/menu/Loading.tscn"

enum MenuState {
	Title,
	MainMenu,
	CharSelect,
	Settings,
	Credits
}

var CurrentState: int = MenuState.Title
var PromptTimer: float = 0.0
var PromptFade: float = 0.0
var LogoOff: float = 0.0
var StartingGame: bool = false
var ViewTween: Tween

@onready var Gm = get_node_or_null("/root/GameManager")

@onready var MenuEnv: Node3D = $MenuEnvironment
@onready var TitleView: Control = $TitleView
@onready var MainMenuView: Control = $MainMenuView
@onready var CharSelectView: Control = $CharSelectView
@onready var SettingsPanel: Control = $SettingsPanel
@onready var CreditsPanel: Control = $CreditsPanel
@onready var FadeRect: ColorRect = $FadeRect
@onready var AudioPlayer: AudioStreamPlayer = $AudioStreamPlayer
@onready var PromptLabel: Label = $TitleView/PromptLabel
@onready var LogoContainer: Control = $TitleView/LogoContainer
@onready var AllViews: Array[Control] = [TitleView, MainMenuView, CharSelectView, SettingsPanel, CreditsPanel]

@onready var BtnNewGame: Button = $MainMenuView/MenuButtons/BtnNewGame
@onready var BtnCharacters: Button = $MainMenuView/MenuButtons/BtnCharacters
@onready var BtnOptions: Button = $MainMenuView/MenuButtons/BtnOptions
@onready var BtnCredits: Button = $MainMenuView/MenuButtons/BtnCredits
@onready var BtnQuit: Button = $MainMenuView/MenuButtons/BtnQuit

@onready var CharDisplay: Characterdisplay = Finddisplay()
@onready var CharNameLabel: Label = CharSelectView.find_child("CharNameLabel", true, false)
@onready var CharDescLabel: Label = CharSelectView.find_child("CharDescLabel", true, false)
@onready var SpeedBar: ProgressBar = Getbar("SpeedBar", 0)
@onready var AccelBar: ProgressBar = Getbar("AccelBar", 1)
@onready var HandleBar: ProgressBar = Getbar("HandleBar", 2)
@onready var BtnPrevChar: Button = CharSelectView.find_child("BtnPrevChar", true, false)
@onready var BtnNextChar: Button = CharSelectView.find_child("BtnNextChar", true, false)
@onready var BtnCharBack: Button = CharSelectView.find_child("BtnCharBack", true, false)

@onready var GraphicsTabBtn: Button = $SettingsPanel/VBox/Tabs/GraphicsTabBtn
@onready var ControlsTabBtn: Button = $SettingsPanel/VBox/Tabs/ControlsTabBtn
@onready var GraphicsContent: Control = $SettingsPanel/VBox/GraphicsContent
@onready var ControlsContent: Control = $SettingsPanel/VBox/ControlsContent
@onready var SettingsDescLabel: Label = $SettingsPanel/VBox/SettingsDescLabel

@onready var PresetBtn: Button = $SettingsPanel/VBox/GraphicsContent/PresetRow/PresetBtn
@onready var ScaleBtn: Button = $SettingsPanel/VBox/GraphicsContent/ScaleRow/ScaleBtn
@onready var BlurBtn: Button = $SettingsPanel/VBox/GraphicsContent/BlurRow/BlurBtn
@onready var VsyncBtn: Button = $SettingsPanel/VBox/GraphicsContent/VsyncRow/VsyncBtn
@onready var MsaaBtn: Button = $SettingsPanel/VBox/GraphicsContent/MsaaRow/MsaaBtn

@onready var DeviceLabel: Label = $SettingsPanel/VBox/ControlsContent/DeviceRow/DeviceLabel
@onready var KeybindContainer: VBoxContainer = $SettingsPanel/VBox/ControlsContent/KeybindContainer
@onready var ResetKeysBtn: Button = $SettingsPanel/VBox/ControlsContent/ResetKeysBtn
@onready var SettingsBackBtn: Button = $SettingsPanel/VBox/SettingsBackBtn
@onready var CreditsCloseBtn: Button = $CreditsPanel/VBox/CreditsCloseBtn
@onready var CreditsList: Control = $CreditsPanel/VBox/CreditsList

var GlowBtn: Button = null
var SsaoBtn: Button = null
var ShadowsBtn: Button = null
var CloudsBtn: Button = null
var WindowModeBtn: Button = null
var FovBtn: Button = null
var SensBtn: Button = null
var VolumeBtn: Button = null

var WaitingRebindAction: String = ""
var WaitingRebindBtn: Button = null

var CharacterList: Array = []
var SelectedCharIdx: int = 0
var CharBaseScale

const Presets := ["Low", "Medium", "High", "Ultra"]
const ShadowLabels := ["Off", "Low", "Medium", "High", "Ultra"]
const Scales := [0.5, 0.65, 0.85, 1.0]
const MsaaLabels := ["Off", "2x", "4x", "8x"]
const WindowModes := ["Windowed", "Borderless", "Fullscreen"]
const FovValues := [65.0, 75.0, 85.0, 95.0]
const SensValues := [0.5, 1.0, 1.5, 2.0]
const VolumeValues := [0.0, 0.25, 0.5, 0.75, 1.0]

const SfxHover := "res://assets/audio/sound/ui/Menuhover.wav"
const SfxSelect := "res://assets/audio/sound/ui/Menuselect.wav"
const SfxOption := "res://assets/audio/sound/ui/Menuoption.wav"
const SfxSlider := "res://assets/audio/sound/ui/Menuslider.wav"
const SfxSliderDown := "res://assets/audio/sound/ui/Menusliderdown.wav"
const SfxTab := "res://assets/audio/sound/ui/Menutab.wav"
const SfxStart := "res://assets/audio/sound/ui/Menustart.wav"
const SfxOpenSub := "res://assets/audio/sound/ui/Menuopensub.wav"
const SfxClose := "res://assets/audio/sound/ui/Menuclose.wav"
const SfxBack := "res://assets/audio/sound/ui/Menuback.wav"
const SfxRebind := "res://assets/audio/sound/ui/Menurebind.wav"
const SfxConfirm := "res://assets/audio/sound/ui/Menuconfirm.wav"
const SfxReset := "res://assets/audio/sound/ui/Menureset.wav"
const BgmMenu := "res://assets/audio/music/Menutheme.mp3"

var HoverAudioPlayer: AudioStreamPlayer = null
var BgmPlayer: AudioStreamPlayer = null
var BgmTween: Tween = null
var SuppressHoverSfx: bool = false
var LastHoveredBtn: Control = null
var SfxPlayers: Array[AudioStreamPlayer] = []
var SfxIdx: int = 0
var HoverPlayers: Array[AudioStreamPlayer] = []
var HoverIdx: int = 0

var MenuButtons: Array[Button] = []
var MenuStyleActive: StyleBoxFlat
var MenuStyleIdle: StyleBoxEmpty
var TabStyleActive: StyleBoxFlat
var TabStyleInactive: StyleBoxFlat
var RowStyleActive: StyleBoxFlat
var RowStyleIdle: StyleBoxEmpty
var OptBtnNormal: StyleBoxFlat
var OptBtnActive: StyleBoxFlat

func Initstyles() -> void:
	MenuStyleActive = StyleBoxFlat.new()
	MenuStyleActive.bg_color = Color(0, 0, 0, 0)
	MenuStyleActive.border_width_left = 5
	MenuStyleActive.border_color = Color(0.5, 0.86, 1.0, 1.0)
	MenuStyleActive.content_margin_left = 11.0
	MenuStyleActive.content_margin_top = 4.0
	MenuStyleActive.content_margin_right = 8.0
	MenuStyleActive.content_margin_bottom = 4.0

	MenuStyleIdle = StyleBoxEmpty.new()
	MenuStyleIdle.content_margin_left = 16.0
	MenuStyleIdle.content_margin_top = 4.0
	MenuStyleIdle.content_margin_right = 8.0
	MenuStyleIdle.content_margin_bottom = 4.0

	TabStyleActive = StyleBoxFlat.new()
	TabStyleActive.bg_color = Color(0, 0, 0, 0)
	TabStyleActive.border_width_bottom = 3
	TabStyleActive.border_color = Color(0.24, 0.72, 0.96, 1.0)

	TabStyleInactive = StyleBoxFlat.new()
	TabStyleInactive.bg_color = Color(0, 0, 0, 0)
	TabStyleInactive.border_width_bottom = 1
	TabStyleInactive.border_color = Color(0.55, 0.6, 0.66, 0.45)

	RowStyleActive = StyleBoxFlat.new()
	RowStyleActive.bg_color = Color(0.22, 0.44, 0.6, 0.96)
	RowStyleActive.corner_radius_top_left = 2
	RowStyleActive.corner_radius_top_right = 2
	RowStyleActive.corner_radius_bottom_right = 2
	RowStyleActive.corner_radius_bottom_left = 2
	RowStyleActive.content_margin_left = 8.0
	RowStyleActive.content_margin_right = 8.0

	RowStyleIdle = StyleBoxEmpty.new()
	RowStyleIdle.content_margin_left = 8.0
	RowStyleIdle.content_margin_right = 8.0

	OptBtnNormal = StyleBoxFlat.new()
	OptBtnNormal.bg_color = Color(0.97, 0.98, 1.0, 0.92)
	OptBtnNormal.border_width_left = 2
	OptBtnNormal.border_width_top = 2
	OptBtnNormal.border_width_right = 2
	OptBtnNormal.border_width_bottom = 2
	OptBtnNormal.border_color = Color(0.38, 0.76, 0.94, 0.9)
	OptBtnNormal.corner_radius_top_left = 2
	OptBtnNormal.corner_radius_top_right = 2
	OptBtnNormal.corner_radius_bottom_right = 2
	OptBtnNormal.corner_radius_bottom_left = 2

	OptBtnActive = StyleBoxFlat.new()
	OptBtnActive.bg_color = Color(0.22, 0.44, 0.6, 0.96)
	OptBtnActive.border_width_left = 2
	OptBtnActive.border_width_top = 2
	OptBtnActive.border_width_right = 2
	OptBtnActive.border_width_bottom = 2
	OptBtnActive.border_color = Color(0.38, 0.82, 1.0, 1.0)
	OptBtnActive.corner_radius_top_left = 2
	OptBtnActive.corner_radius_top_right = 2
	OptBtnActive.corner_radius_bottom_right = 2
	OptBtnActive.corner_radius_bottom_left = 2

func Finddisplay() -> Characterdisplay:
	var Found = MenuEnv.find_child("CharacterDisplay", true, false)
	if Found:
		return Found
	for N in MenuEnv.find_children("*", "", true, false):
		if N is Characterdisplay:
			return N
	return null

func Getbar(BarName: String, Idx: int) -> ProgressBar:
	var Bar = find_child(BarName, true, false)
	if Bar:
		return Bar
	var All = CharSelectView.find_children("*", "ProgressBar", true, false)
	if Idx < All.size():
		return All[Idx]
	return null

func Newtween(LocalNode: Object, Trans: int = Tween.TRANS_BACK) -> Tween:
	if LocalNode.has_meta("tw"):
		LocalNode.get_meta("tw").kill()
	var Tw = create_tween().set_trans(Trans).set_ease(Tween.EASE_OUT)
	LocalNode.set_meta("tw", Tw)
	return Tw

func Pop(C: Control) -> void:
	C.pivot_offset = C.size * 0.5
	C.modulate.a = 0.0
	C.scale = Vector2(0.94, 0.94)
	var Tw = Newtween(C).set_parallel(true)
	Tw.tween_property(C, "modulate:a", 1.0, 0.28)
	Tw.tween_property(C, "scale", Vector2.ONE, 0.36)

func Punch(C: Control) -> void:
	C.pivot_offset = C.size * 0.5
	var Tw = Newtween(C)
	Tw.tween_property(C, "scale", Vector2(1.06, 1.06), 0.07)
	Tw.tween_property(C, "scale", Vector2.ONE, 0.2)

func Stagger(Nodes: Array, Step: float = 0.05, LocalPop: bool = true) -> void:
	for N in Nodes:
		N.modulate.a = 0.0
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var Tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	for I in Nodes.size():
		var N = Nodes[I]
		Tw.tween_property(N, "modulate:a", 1.0, 0.28).set_delay(I * Step)
		if LocalPop:
			N.pivot_offset = Vector2(0.0, N.size.y * 0.5)
			N.scale = Vector2(0.96, 0.96)
			Tw.tween_property(N, "scale", Vector2.ONE, 0.32).set_delay(I * Step)

func Tweenbar(Bar: ProgressBar, V: float) -> void:
	if not Bar:
		return
	Newtween(Bar, Tween.TRANS_CUBIC).tween_property(Bar, "value", V, 0.55)

func Connectoptionrow(Btn: Button, RowLabel: Label, DescText: String) -> void:
	if not Btn:
		return
	Btn.mouse_entered.connect(func():
		Onoptionrowfocus(RowLabel, DescText, true)
		Playhoversound()
	)
	Btn.focus_entered.connect(func():
		Onoptionrowfocus(RowLabel, DescText, true)
		if not SuppressHoverSfx:
			Playhoversound()
	)
	Btn.mouse_exited.connect(func(): Onoptionrowfocus(RowLabel, DescText, false))
	Btn.focus_exited.connect(func(): Onoptionrowfocus(RowLabel, DescText, false))

func Onoptionrowfocus(RowLabel: Label, DescText: String, Active: bool) -> void:
	if RowLabel:
		if Active:
			RowLabel.add_theme_stylebox_override("normal", RowStyleActive)
			RowLabel.add_theme_color_override("font_color", Color(1, 1, 1, 1))
		else:
			RowLabel.add_theme_stylebox_override("normal", RowStyleIdle)
			RowLabel.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1))
	if Active and SettingsDescLabel:
		SettingsDescLabel.text = DescText

func Setupaudioplayers() -> void:
	SfxPlayers.clear()
	if AudioPlayer:
		SfxPlayers.append(AudioPlayer)
	var Sfx2 := AudioStreamPlayer.new()
	Sfx2.name = "AudioStreamPlayer2"
	add_child(Sfx2)
	SfxPlayers.append(Sfx2)

	HoverPlayers.clear()
	var H1 := AudioStreamPlayer.new()
	H1.name = "HoverAudioPlayer"
	add_child(H1)
	HoverAudioPlayer = H1
	HoverPlayers.append(H1)

	var H2 := AudioStreamPlayer.new()
	H2.name = "HoverAudioPlayer2"
	add_child(H2)
	HoverPlayers.append(H2)

	BgmPlayer = AudioStreamPlayer.new()
	BgmPlayer.name = "MenuBgmPlayer"
	BgmPlayer.finished.connect(Onbgmfinished)
	add_child(BgmPlayer)

	if ResourceLoader.exists(BgmMenu):
		var BgmStream = load(BgmMenu)
		if BgmStream is AudioStreamMP3:
			BgmStream.loop = true
		BgmPlayer.stream = BgmStream
		BgmPlayer.volume_db = -36.0
		BgmPlayer.play()
		BgmTween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		BgmTween.tween_property(BgmPlayer, "volume_db", -6.0, 1.1)

func Onbgmfinished() -> void:
	if is_inside_tree() and not StartingGame and BgmPlayer != null and BgmPlayer.stream != null:
		BgmPlayer.play()

func Fadeoutbgm(Duration: float = 0.4) -> void:
	if BgmPlayer != null and BgmPlayer.playing:
		if BgmTween and BgmTween.is_valid():
			BgmTween.kill()
		if BgmPlayer.is_inside_tree():
			BgmTween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			BgmTween.tween_property(BgmPlayer, "volume_db", -42.0, Duration)
		else:
			BgmPlayer.stop()

func Killvoicetween(PlayerNode: AudioStreamPlayer) -> void:
	if PlayerNode != null and PlayerNode.has_meta("_fade_tw"):
		var Tw = PlayerNode.get_meta("_fade_tw")
		if Tw is Tween and Tw.is_valid():
			Tw.kill()
		PlayerNode.remove_meta("_fade_tw")

func Playsmoothonpool(Pool: Array[AudioStreamPlayer], Idx: int, Path: String, Pitch: float, TargetDb: float) -> int:
	if Pool.is_empty() or not ResourceLoader.exists(Path):
		return Idx
	var CurPlayer := Pool[Idx]
	var PrevPlayer := Pool[(Idx - 1 + Pool.size()) % Pool.size()]
	if PrevPlayer != CurPlayer and is_instance_valid(PrevPlayer) and PrevPlayer.playing:
		Killvoicetween(PrevPlayer)
		if PrevPlayer.is_inside_tree():
			var FadeOutTw := PrevPlayer.create_tween()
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
	CurPlayer.pitch_scale = Pitch
	if CurPlayer.is_inside_tree():
		CurPlayer.volume_db = TargetDb - 18.0
		CurPlayer.play()
		var FadeInTw := CurPlayer.create_tween()
		FadeInTw.tween_property(CurPlayer, "volume_db", TargetDb, 0.025).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		CurPlayer.set_meta("_fade_tw", FadeInTw)
	else:
		CurPlayer.volume_db = TargetDb
		CurPlayer.play()
	return (Idx + 1) % Pool.size()

func Playhoversound() -> void:
	HoverIdx = Playsmoothonpool(HoverPlayers, HoverIdx, SfxHover, 1.0, -5.0)

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Initstyles()
	Setupaudioplayers()

	MenuButtons = [BtnNewGame, BtnCharacters, BtnOptions, BtnCredits, BtnQuit]
	for Btn in MenuButtons:
		Btn.mouse_entered.connect(func(): Onmenubtnhover(Btn))
		Btn.focus_entered.connect(func(): Onmenubtnhover(Btn))
		Btn.mouse_exited.connect(func(): Onmenubtnunhover(Btn))
		Btn.focus_exited.connect(func(): Onmenubtnunhover(Btn))
		Stylemenubutton(Btn, false)

	for ExtraBtn in [BtnPrevChar, BtnNextChar, BtnCharBack, SettingsBackBtn, CreditsCloseBtn, GraphicsTabBtn, ControlsTabBtn, ResetKeysBtn]:
		if ExtraBtn:
			ExtraBtn.mouse_entered.connect(func(): Playhoversound())

	BtnNewGame.pressed.connect(Onnewgamepressed)
	BtnCharacters.pressed.connect(Oncharacterspressed)
	BtnOptions.pressed.connect(Onoptionspressed)
	BtnCredits.pressed.connect(Oncreditspressed)
	BtnQuit.pressed.connect(Onquitpressed)

	BtnPrevChar.pressed.connect(Prevcharacter)
	BtnNextChar.pressed.connect(Nextcharacter)
	BtnCharBack.pressed.connect(Onsubpanelback)

	SettingsBackBtn.pressed.connect(Onsubpanelback)
	CreditsCloseBtn.pressed.connect(Onsubpanelback)

	GraphicsTabBtn.pressed.connect(func(): Switchsettingstab(true))
	ControlsTabBtn.pressed.connect(func(): Switchsettingstab(false))

	PresetBtn.pressed.connect(Cyclepreset)
	ScaleBtn.pressed.connect(Cyclescale)
	BlurBtn.pressed.connect(Cycleblur)
	VsyncBtn.pressed.connect(Cyclevsync)
	MsaaBtn.pressed.connect(Cyclemsaa)
	ResetKeysBtn.pressed.connect(Resetkeys)

	Connectoptionrow(PresetBtn, $SettingsPanel/VBox/GraphicsContent/PresetRow/Label, "Adjusts overall visual quality and post-processing preset.")
	Connectoptionrow(ScaleBtn, $SettingsPanel/VBox/GraphicsContent/ScaleRow/Label, "Changes internal 3D rendering resolution scale.")
	Connectoptionrow(BlurBtn, $SettingsPanel/VBox/GraphicsContent/BlurRow/Label, "Toggles radial motion blur at high speed.")
	Connectoptionrow(VsyncBtn, $SettingsPanel/VBox/GraphicsContent/VsyncRow/Label, "Synchronizes frame presentation with display refresh rate.")
	Connectoptionrow(MsaaBtn, $SettingsPanel/VBox/GraphicsContent/MsaaRow/Label, "Adjusts multisample anti-aliasing smoothing level.")
	Setupextragraphicsrows()

	if CharDisplay:
		CharBaseScale = CharDisplay.scale
		CharacterList = CharDisplay.Characterlist()
		if Gm and "SelectedCharacterId" in Gm:
			var SavedIdx := CharacterList.find(Gm.SelectedCharacterId)
			if SavedIdx >= 0:
				SelectedCharIdx = SavedIdx
		Updatecharacterui()

	if Gm:
		Gm.Devicechanged.connect(Ondevicechanged)
		Ondevicechanged(Gm.CurrentDevice)

	Refreshuilabels()
	Populatekeybinds()
	Applytabstyles(true)
	Setstate(MenuState.Title, true)

	FadeRect.visible = true
	FadeRect.modulate.a = 1.0
	var LocalTween = create_tween()
	LocalTween.tween_property(FadeRect, "modulate:a", 0.0, 0.55)
	Playintro()

func Playintro() -> void:
	LogoContainer.modulate.a = 0.0
	await get_tree().process_frame
	if not is_inside_tree():
		return
	LogoContainer.pivot_offset = LogoContainer.size * 0.5
	LogoContainer.scale = Vector2(0.88, 0.88)
	var Tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Tw.tween_property(LogoContainer, "modulate:a", 1.0, 0.75)
	Tw.tween_property(LogoContainer, "scale", Vector2.ONE, 0.95)
	Tw.tween_property(self, "PromptFade", 1.0, 0.55).set_delay(0.7)

func _process(Delta: float) -> void:
	if CurrentState == MenuState.Title and PromptLabel:
		PromptTimer += Delta * 3.5
		PromptLabel.modulate.a = (0.45 + sin(PromptTimer) * 0.55) * PromptFade
		var Off = sin(PromptTimer * 0.35) * 4.0
		LogoContainer.position.y += Off - LogoOff
		LogoOff = Off

func _unhandled_input(Event: InputEvent) -> void:
	if WaitingRebindAction != "":
		if Event is InputEventKey and Event.pressed and not Event.echo:
			var Code = Event.physical_keycode if Event.physical_keycode != 0 else Event.keycode
			if Code != KEY_ESCAPE and Gm:
				Gm.Rebindactionkey(WaitingRebindAction, Code)
			Finishrebind(Code == KEY_ESCAPE)
		return

	if CurrentState == MenuState.Title:
		if Event.is_action_pressed("ui_accept") or (Event is InputEventKey and Event.pressed and Event.keycode in [KEY_SPACE, KEY_ENTER]) or (Event is InputEventJoypadButton and Event.pressed) or (Event is InputEventMouseButton and Event.pressed and Event.button_index == MOUSE_BUTTON_LEFT):
			Transitiontitletomainmenu()
		return

	if CurrentState == MenuState.CharSelect:
		if Event.is_action_pressed("ui_left"):
			Prevcharacter()
			return
		elif Event.is_action_pressed("ui_right"):
			Nextcharacter()
			return

	if CurrentState == MenuState.Settings and Event is InputEventKey and Event.pressed and Event.keycode == KEY_R:
		Resetsettingstodefault()
		return

	if Event.is_action_pressed("ui_cancel") or (Event is InputEventKey and Event.pressed and Event.keycode == KEY_ESCAPE):
		if CurrentState in [MenuState.CharSelect, MenuState.Settings, MenuState.Credits]:
			Onsubpanelback()

func Resetsettingstodefault() -> void:
	if ControlsContent.visible:
		Resetkeys()
	elif Gm:
		Gm.Setwindowmode(0)
		Gm.Setcamerafov(75.0)
		Gm.Setmousesensitivity(1.0)
		Gm.Setmastervolume(1.0)
		Gm.Setgraphicspreset("high")
		Refreshuilabels()
		Sound(SfxConfirm, 1.0)

func Transitiontitletomainmenu() -> void:
	Sound(SfxStart, 1.0)
	var LocalTween = create_tween()
	LocalTween.tween_property(FadeRect, "modulate:a", 0.25, 0.14)
	LocalTween.tween_property(FadeRect, "modulate:a", 0.0, 0.3)
	Setstate(MenuState.MainMenu)

func View(State: int) -> Control:
	match State:
		MenuState.Title:
			return TitleView
		MenuState.MainMenu:
			return MainMenuView
		MenuState.CharSelect:
			return CharSelectView
		MenuState.Settings:
			return SettingsPanel
	return CreditsPanel

func Viewtransition(OldView: Control, NewView: Control) -> void:
	NewView.visible = true
	NewView.modulate.a = 0.0
	NewView.pivot_offset = NewView.size * 0.5
	NewView.scale = Vector2(0.98, 0.98)
	ViewTween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	ViewTween.tween_property(NewView, "modulate:a", 1.0, 0.26).set_delay(0.06)
	ViewTween.tween_property(NewView, "scale", Vector2.ONE, 0.32).set_delay(0.06)
	if OldView != NewView:
		OldView.pivot_offset = OldView.size * 0.5
		ViewTween.tween_property(OldView, "modulate:a", 0.0, 0.18)
		ViewTween.tween_callback(OldView.hide).set_delay(0.18)

func Setstate(NewState: int, Instant: bool = false) -> void:
	var OldView = View(CurrentState)
	var NewView = View(NewState)
	CurrentState = NewState
	if ViewTween:
		ViewTween.kill()
	for V in AllViews:
		if V != NewView and (Instant or V != OldView):
			V.visible = false
	if Instant:
		NewView.visible = true
		NewView.modulate.a = 1.0
		NewView.scale = Vector2.ONE
	else:
		Viewtransition(OldView, NewView)

	match NewState:
		MenuState.Title:
			if CharDisplay:
				CharDisplay.visible = false
		MenuState.MainMenu:
			await Stagger(MenuButtons, 0.05, false)
			if is_inside_tree():
				SuppressHoverSfx = true
				LastHoveredBtn = BtnNewGame
				BtnNewGame.grab_focus()
				for B in MenuButtons:
					Stylemenubutton(B, B == BtnNewGame)
				SuppressHoverSfx = false
			if CharDisplay:
				CharDisplay.visible = false
		MenuState.CharSelect:
			for B in [SpeedBar, AccelBar, HandleBar]:
				if B:
					B.value = 0.0
			if CharDisplay:
				CharDisplay.visible = true
			Updatecharacterui()
		MenuState.Settings:
			if CharDisplay:
				CharDisplay.visible = false
			Applytabstyles(GraphicsContent.visible)
			Stagger(GraphicsContent.get_children() if GraphicsContent.visible else ControlsContent.get_children(), 0.04, false)
			await get_tree().process_frame
			if is_inside_tree() and GraphicsContent.visible and PresetBtn:
				SuppressHoverSfx = true
				PresetBtn.grab_focus()
				SuppressHoverSfx = false
		MenuState.Credits:
			if CharDisplay:
				CharDisplay.visible = false
			Stagger(CreditsList.get_children(), 0.07, false)

func Onmenubtnhover(Btn: Button) -> void:
	if not SuppressHoverSfx and LastHoveredBtn != Btn:
		Playhoversound()
	LastHoveredBtn = Btn
	for B in MenuButtons:
		if B != Btn:
			Stylemenubutton(B, false)
	Stylemenubutton(Btn, true)

func Onmenubtnunhover(Btn: Button) -> void:
	if Btn.has_focus():
		return
	Stylemenubutton(Btn, false)

func Stylemenubutton(Btn: Button, Active: bool) -> void:
	var RawText = Btn.get_meta("raw_text", "")
	if RawText == "":
		RawText = Btn.text.replace("| ", "").strip_edges()
		Btn.set_meta("raw_text", RawText)
	Btn.text = RawText
	Btn.pivot_offset = Vector2(0.0, Btn.size.y * 0.5)
	var Tw = Newtween(Btn, Tween.TRANS_CUBIC)

	if Active:
		Btn.add_theme_stylebox_override("normal", MenuStyleActive)
		Btn.add_theme_stylebox_override("hover", MenuStyleActive)
		Btn.add_theme_stylebox_override("focus", MenuStyleActive)
		Btn.add_theme_stylebox_override("pressed", MenuStyleActive)
		Btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_color_override("font_shadow_color", Color(0.32, 0.76, 1.0, 0.45))
		Tw.tween_property(Btn, "scale", Vector2(1.03, 1.03), 0.16)
	else:
		Btn.add_theme_stylebox_override("normal", MenuStyleIdle)
		Btn.add_theme_stylebox_override("hover", MenuStyleIdle)
		Btn.add_theme_stylebox_override("focus", MenuStyleIdle)
		Btn.add_theme_stylebox_override("pressed", MenuStyleIdle)
		Btn.add_theme_color_override("font_color", Color(0.8, 0.84, 0.88, 0.72))
		Btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_color_override("font_shadow_color", Color(0.0, 0.04, 0.1, 0.45))
		Tw.tween_property(Btn, "scale", Vector2.ONE, 0.14)

func Onnewgamepressed() -> void:
	if StartingGame:
		return
	StartingGame = true
	Sound(SfxStart, 1.0)
	Fadeoutbgm(0.42)
	if Gm:
		Gm.Resetgame()

	MainMenuView.pivot_offset = MainMenuView.size * 0.5
	var LocalTween = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	LocalTween.tween_property(FadeRect, "modulate:a", 1.0, 0.45)
	LocalTween.tween_property(MainMenuView, "scale", Vector2(1.04, 1.04), 0.45)
	LocalTween.chain().tween_callback(func():
		if ResourceLoader.exists(LoadingScenePath):
			get_tree().change_scene_to_file(LoadingScenePath)
		else:
			get_tree().change_scene_to_file(LevelScenePath)
	)

func Oncharacterspressed() -> void:
	Sound(SfxOpenSub, 1.0)
	Opensubpanel(MenuState.CharSelect)

func Onoptionspressed() -> void:
	Sound(SfxOpenSub, 1.0)
	Opensubpanel(MenuState.Settings)

func Oncreditspressed() -> void:
	Sound(SfxOpenSub, 1.0)
	Opensubpanel(MenuState.Credits)

func Onquitpressed() -> void:
	Sound(SfxReset, 1.0)
	Fadeoutbgm(0.35)
	var LocalTween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	LocalTween.tween_property(FadeRect, "modulate:a", 1.0, 0.4)
	LocalTween.tween_callback(func(): get_tree().quit())

func Opensubpanel(State: int) -> void:
	Setstate(State)

func Onsubpanelback() -> void:
	Sound(SfxClose, 1.0)
	Setstate(MenuState.MainMenu)

func Prevcharacter() -> void:
	if CharacterList.size() == 0:
		return
	SelectedCharIdx = (SelectedCharIdx - 1 + CharacterList.size()) % CharacterList.size()
	Punch(BtnPrevChar)
	Sound(SfxSliderDown, 1.0)
	Updatecharacterui()

func Nextcharacter() -> void:
	if CharacterList.size() == 0:
		return
	SelectedCharIdx = (SelectedCharIdx + 1) % CharacterList.size()
	Punch(BtnNextChar)
	Sound(SfxSlider, 1.0)
	Updatecharacterui()

func Updatecharacterui() -> void:
	if CharacterList.size() == 0 or not CharDisplay:
		return
	var CharId = CharacterList[SelectedCharIdx]
	if Gm and Gm.has_method("Selectchar"):
		Gm.Selectchar(CharId)
	CharDisplay.Spawncharacter(CharId)
	var Data = CharDisplay.Characterdata(CharId)
	if CharNameLabel:
		CharNameLabel.text = Data.get("name", CharId).to_upper()
		Pop(CharNameLabel)
	if CharDescLabel:
		CharDescLabel.text = Data.get("description", "")
		Pop(CharDescLabel)
	Tweenbar(SpeedBar, Data.get("speed", 5) * 10)
	Tweenbar(AccelBar, Data.get("acceleration", 5) * 10)
	Tweenbar(HandleBar, Data.get("handling", 5) * 10)
	CharDisplay.scale = CharBaseScale * 0.8
	Newtween(CharDisplay).tween_property(CharDisplay, "scale", CharBaseScale, 0.55)

func Applytabstyles(IsGraphics: bool) -> void:
	GraphicsContent.visible = IsGraphics
	ControlsContent.visible = not IsGraphics
	GraphicsTabBtn.add_theme_color_override("font_color", Color(0.14, 0.17, 0.22, 1.0) if IsGraphics else Color(0.38, 0.42, 0.48, 0.82))
	ControlsTabBtn.add_theme_color_override("font_color", Color(0.14, 0.17, 0.22, 1.0) if not IsGraphics else Color(0.38, 0.42, 0.48, 0.82))
	GraphicsTabBtn.add_theme_stylebox_override("normal", TabStyleActive if IsGraphics else TabStyleInactive)
	GraphicsTabBtn.add_theme_stylebox_override("hover", TabStyleActive if IsGraphics else TabStyleInactive)
	GraphicsTabBtn.add_theme_stylebox_override("focus", TabStyleActive if IsGraphics else TabStyleInactive)
	ControlsTabBtn.add_theme_stylebox_override("normal", TabStyleActive if not IsGraphics else TabStyleInactive)
	ControlsTabBtn.add_theme_stylebox_override("hover", TabStyleActive if not IsGraphics else TabStyleInactive)
	ControlsTabBtn.add_theme_stylebox_override("focus", TabStyleActive if not IsGraphics else TabStyleInactive)

func Switchsettingstab(IsGraphics: bool) -> void:
	Sound(SfxTab, 1.0)
	Applytabstyles(IsGraphics)
	if SettingsDescLabel:
		SettingsDescLabel.text = "Adjusts display and graphics quality settings." if IsGraphics else "Rebind keyboard controls or restore defaults."
	Stagger(GraphicsContent.get_children() if IsGraphics else ControlsContent.get_children(), 0.04, false)

func Setupextragraphicsrows() -> void:
	if not GraphicsContent:
		return
	var FontRes = load("res://assets/textures/HUD/Fonts/Vipnagorgiallabdit.otf")
	GlowBtn = Addgraphicsrow("  Glow / Bloom", FontRes, Cycleglow, "Toggles HDR glow and bloom lighting effects.")
	SsaoBtn = Addgraphicsrow("  Ambient Occlusion", FontRes, Cyclessao, "Toggles screen-space ambient occlusion shadows.")
	ShadowsBtn = Addgraphicsrow("  Shadows", FontRes, Cycleshadows, "Adjusts directional shadow detail and cascade quality.")
	CloudsBtn = Addgraphicsrow("  Sky clouds", FontRes, Cycleclouds, "Toggles procedural sky clouds for higher performance.")
	WindowModeBtn = Addgraphicsrow("  Window mode", FontRes, Cyclewindowmode, "Switches between Windowed, Borderless, and Fullscreen display modes.")
	FovBtn = Addgraphicsrow("  Camera FOV", FontRes, Cyclefov, "Adjusts base camera field of view during gameplay.")
	SensBtn = Addgraphicsrow("  Mouse sensitivity", FontRes, Cyclesens, "Adjusts camera mouse look sensitivity multiplier.")
	VolumeBtn = Addgraphicsrow("  Master volume", FontRes, Cyclevolume, "Adjusts master audio volume level.")

func Addgraphicsrow(LabelText: String, FontRes: Font, Callback: Callable, DescText: String) -> Button:
	var Row := HBoxContainer.new()
	Row.add_theme_constant_override("separation", 32)
	Row.alignment = BoxContainer.ALIGNMENT_CENTER

	var Lbl := Label.new()
	Lbl.custom_minimum_size = Vector2(280, 36)
	Lbl.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1))
	if FontRes:
		Lbl.add_theme_font_override("font", FontRes)
	Lbl.add_theme_font_size_override("font_size", 20)
	Lbl.text = LabelText
	Lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Row.add_child(Lbl)

	var Btn := Button.new()
	Btn.custom_minimum_size = Vector2(260, 36)
	Btn.add_theme_color_override("font_color", Color(0.14, 0.17, 0.22, 1))
	Btn.add_theme_color_override("font_focus_color", Color(1, 1, 1, 1))
	Btn.add_theme_color_override("font_hover_color", Color(1, 1, 1, 1))
	if FontRes:
		Btn.add_theme_font_override("font", FontRes)
	Btn.add_theme_font_size_override("font_size", 18)
	Btn.add_theme_stylebox_override("normal", OptBtnNormal)
	Btn.add_theme_stylebox_override("hover", OptBtnActive)
	Btn.add_theme_stylebox_override("focus", OptBtnActive)
	Btn.pressed.connect(Callback)
	Connectoptionrow(Btn, Lbl, DescText)
	Row.add_child(Btn)

	GraphicsContent.add_child(Row)
	return Btn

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
	if not Gm:
		return
	var Idx = (maxi(Presets.find(Gm.GraphicsPreset.capitalize()), 0) + 1) % Presets.size()
	Gm.Setgraphicspreset(Presets[Idx].to_lower())
	Refreshuilabels()
	Punch(PresetBtn)
	Sound(SfxOption, 1.0)

func Cyclescale() -> void:
	if not Gm:
		return
	var CurIdx := Findclosestfloatidx(Scales, Gm.RenderScale)
	var NextIdx = (CurIdx + 1) % Scales.size()
	Gm.Setrenderscale(Scales[NextIdx])
	Refreshuilabels()
	Punch(ScaleBtn)
	Sound(SfxSlider, 1.0)

func Cycleblur() -> void:
	if not Gm:
		return
	Gm.Setmotionblur(not Gm.MotionBlurEnabled)
	Refreshuilabels()
	Punch(BlurBtn)
	Sound(SfxOption, 1.0)

func Cyclevsync() -> void:
	if not Gm:
		return
	Gm.Setvsync(not Gm.VsyncEnabled)
	Refreshuilabels()
	Punch(VsyncBtn)
	Sound(SfxOption, 1.0)

func Cyclemsaa() -> void:
	if not Gm:
		return
	Gm.Setmsaa((Gm.MsaaLevel + 1) % MsaaLabels.size())
	Refreshuilabels()
	Punch(MsaaBtn)
	Sound(SfxOption, 1.0)

func Cycleglow() -> void:
	if not Gm:
		return
	Gm.Setglow(not Gm.GlowEnabled)
	Refreshuilabels()
	Punch(GlowBtn)
	Sound(SfxOption, 1.0)

func Cyclessao() -> void:
	if not Gm:
		return
	Gm.Setssao(not Gm.SsaoEnabled)
	Refreshuilabels()
	Punch(SsaoBtn)
	Sound(SfxOption, 1.0)

func Cycleshadows() -> void:
	if not Gm:
		return
	var Idx := (maxi(ShadowLabels.find(Gm.ShadowQuality.capitalize()), 0) + 1) % ShadowLabels.size()
	Gm.Setshadowquality(ShadowLabels[Idx].to_lower())
	Refreshuilabels()
	Punch(ShadowsBtn)
	Sound(SfxOption, 1.0)

func Cycleclouds() -> void:
	if not Gm:
		return
	Gm.Setclouds(not Gm.CloudsEnabled)
	Refreshuilabels()
	Punch(CloudsBtn)
	Sound(SfxOption, 1.0)

func Cyclewindowmode() -> void:
	if not Gm:
		return
	Gm.Setwindowmode((Gm.WindowMode + 1) % WindowModes.size())
	Refreshuilabels()
	Punch(WindowModeBtn)
	Sound(SfxOption, 1.0)

func Cyclefov() -> void:
	if not Gm:
		return
	var NextIdx := (Findclosestfloatidx(FovValues, Gm.CameraFov) + 1) % FovValues.size()
	Gm.Setcamerafov(FovValues[NextIdx])
	Refreshuilabels()
	Punch(FovBtn)
	Sound(SfxSlider, 1.0)

func Cyclesens() -> void:
	if not Gm:
		return
	var NextIdx := (Findclosestfloatidx(SensValues, Gm.MouseSensitivity) + 1) % SensValues.size()
	Gm.Setmousesensitivity(SensValues[NextIdx])
	Refreshuilabels()
	Punch(SensBtn)
	Sound(SfxSlider, 1.0)

func Cyclevolume() -> void:
	if not Gm:
		return
	var NextIdx := (Findclosestfloatidx(VolumeValues, Gm.MasterVolume) + 1) % VolumeValues.size()
	Gm.Setmastervolume(VolumeValues[NextIdx])
	Refreshuilabels()
	Punch(VolumeBtn)
	Sound(SfxSlider, 1.0)

func Refreshuilabels() -> void:
	if not Gm:
		return
	PresetBtn.text = Presets[maxi(Presets.find(Gm.GraphicsPreset.capitalize()), 0)]
	ScaleBtn.text = "%d%%" % int(round(Gm.RenderScale * 100.0))
	BlurBtn.text = "ON" if Gm.MotionBlurEnabled else "OFF"
	VsyncBtn.text = "ON" if Gm.VsyncEnabled else "OFF"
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

func Resetkeys() -> void:
	if Gm:
		Gm.Resetkeybinds()
	Populatekeybinds()
	Punch(ResetKeysBtn)
	Sound(SfxReset, 1.0)

func Toidx(V: Variant, Labels: Array) -> int:
	if V is String:
		return maxi(Labels.find(V), 0)
	return clampi(int(V), 0, Labels.size() - 1)

func Populatekeybinds() -> void:
	for Child in KeybindContainer.get_children():
		Child.queue_free()

	var Actions = [
		{"action": "move_up", "label": "  Move forward"},
		{"action": "move_down", "label": "  Move backward"},
		{"action": "move_left", "label": "  Move left"},
		{"action": "move_right", "label": "  Move right"},
		{"action": "jump", "label": "  Jump / Homing Attack"},
		{"action": "roll", "label": "  Roll / Spindash"},
		{"action": "boost", "label": "  Boost"}
	]

	var FontRes = load("res://assets/textures/HUD/Fonts/Vipnagorgiallabdit.otf")
	for Item in Actions:
		var Row = HBoxContainer.new()
		Row.alignment = BoxContainer.ALIGNMENT_CENTER
		Row.add_theme_constant_override("separation", 32)
		Row.custom_minimum_size = Vector2(0, 34)

		var Lbl = Label.new()
		Lbl.text = Item["label"]
		Lbl.custom_minimum_size = Vector2(280, 34)
		Lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Lbl.add_theme_font_override("font", FontRes)
		Lbl.add_theme_font_size_override("font_size", 19)
		Lbl.add_theme_color_override("font_color", Color(0.15, 0.18, 0.22, 1.0))
		Row.add_child(Lbl)

		var Btn = Button.new()
		Btn.custom_minimum_size = Vector2(260, 34)
		Btn.add_theme_font_override("font", FontRes)
		Btn.add_theme_font_size_override("font_size", 18)
		Btn.add_theme_color_override("font_color", Color(0.14, 0.17, 0.22, 1.0))
		Btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
		Btn.add_theme_stylebox_override("normal", OptBtnNormal)
		Btn.add_theme_stylebox_override("hover", OptBtnActive)
		Btn.add_theme_stylebox_override("focus", OptBtnActive)
		Btn.text = Actionkeyname(Item["action"])
		var ActName = Item["action"]
		Btn.pressed.connect(func(): Startrebind(ActName, Btn))
		Connectoptionrow(Btn, Lbl, "Press Enter or click to rebind " + Item["label"].strip_edges() + ".")
		Row.add_child(Btn)

		KeybindContainer.add_child(Row)

func Actionkeyname(Action: String) -> String:
	for Event in InputMap.action_get_events(Action):
		if Event is InputEventKey:
			return OS.get_keycode_string(Event.physical_keycode if Event.physical_keycode != 0 else Event.keycode)
	return "None"

func Startrebind(Action: String, Btn: Button) -> void:
	WaitingRebindAction = Action
	WaitingRebindBtn = Btn
	Btn.text = "PRESS ANY KEY..."
	Punch(Btn)
	Sound(SfxRebind, 1.0)

func Finishrebind(Cancelled: bool = false) -> void:
	if WaitingRebindBtn and WaitingRebindAction != "":
		WaitingRebindBtn.text = Actionkeyname(WaitingRebindAction)
		Punch(WaitingRebindBtn)
	WaitingRebindAction = ""
	WaitingRebindBtn = null
	Sound(SfxBack if Cancelled else SfxConfirm, 1.0)

func Ondevicechanged(Device: String) -> void:
	if DeviceLabel:
		DeviceLabel.text = Device.to_upper()

func Sound(Path: String, Pitch: float = 1.0, Volume: float = 0.0) -> void:
	SfxIdx = Playsmoothonpool(SfxPlayers, SfxIdx, Path, Pitch, Volume)

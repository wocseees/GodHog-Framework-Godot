extends Node

signal Liveschanged(new_lives: int)
signal Gameovertriggered()
signal Devicechanged(new_device: String)
signal Checkpointreached(pos: Vector3)
signal Characterselected(character_id: String)

var Lives: int = 3
var Score: int = 0
var Rings: int = 0
var RingsForLifeCounter: int = 0
var SelectedCharacterId: String = "sonic"

var CheckpointActive: bool = false
var CheckpointScenePath: String = ""
var CheckpointIndex: int = -1
var CheckpointPos: Vector3 = Vector3.ZERO
var CheckpointBasis: Basis = Basis.IDENTITY
var CheckpointTime: float = 0.0
var PassedCheckpoints: Array[String] = []

var CurrentDevice: String = "PC"

var MotionBlurEnabled: bool = true
var GlowEnabled: bool = true
var SsaoEnabled: bool = true
var CloudsEnabled: bool = true
var RenderScale: float = 1.0
var VsyncEnabled: bool = true
var MsaaLevel: int = 1
var ShadowQuality: String = "high"
var GraphicsPreset: String = "high"
var EffectsQuality: String = "high"
var WindowMode: int = 0
var CameraFov: float = 75.0
var MouseSensitivity: float = 1.0
var MasterVolume: float = 1.0
var LastSceneId: int = 0
var GraphicsApplyQueued: bool = false

const SettingsVersion: int = 8

const DefaultKeybinds := {
	"move_up": KEY_W,
	"move_down": KEY_S,
	"move_left": KEY_A,
	"move_right": KEY_D,
	"jump": KEY_SPACE,
	"roll": KEY_E,
	"boost": KEY_SHIFT,
	"drift": KEY_CTRL,
	"super_transform": KEY_T,
	"super_fly": KEY_Y,
	"secondary_action": KEY_Q,
	"tertiary_action": KEY_R
}

func _ready() -> void:
	Loadsettings()
	Applygraphicssettings()

func _process(_Delta: float) -> void:
	var SceneTreeRef := get_tree()
	if SceneTreeRef and SceneTreeRef.current_scene:
		var Sid := SceneTreeRef.current_scene.get_instance_id()
		if Sid != LastSceneId:
			LastSceneId = Sid
			call_deferred("Applyscenegraphics", SceneTreeRef.current_scene)

func _input(Event: InputEvent) -> void:
	var Prev = CurrentDevice
	if Event is InputEventJoypadButton or Event is InputEventJoypadMotion:
		CurrentDevice = "CONSOLE"
	elif Event is InputEventKey or Event is InputEventMouse:
		CurrentDevice = "PC"
	elif Event is InputEventScreenTouch:
		CurrentDevice = "PHONE"
	if CurrentDevice != Prev:
		Devicechanged.emit(CurrentDevice)

func Setcheckpoint(ScenePath: String, CpKey: String, Order: int, SpawnPos: Vector3, SpawnBasis: Basis, ElapsedTime: float = 0.0) -> void:
	CheckpointActive = true
	CheckpointScenePath = ScenePath
	CheckpointIndex = Order
	CheckpointPos = SpawnPos
	CheckpointBasis = SpawnBasis
	CheckpointTime = ElapsedTime
	PassedCheckpoints.clear()
	if CpKey != "" and not PassedCheckpoints.has(CpKey):
		PassedCheckpoints.append(CpKey)
	Checkpointreached.emit(SpawnPos)

func Hascheckpointfor(ScenePath: String) -> bool:
	return CheckpointActive and ScenePath != "" and CheckpointScenePath == ScenePath

func Ischeckpointpassed(ScenePath: String, CpKey: String) -> bool:
	if not Hascheckpointfor(ScenePath):
		return false
	return CpKey != "" and PassedCheckpoints.has(CpKey)

func Clearcheckpoint() -> void:
	CheckpointActive = false
	CheckpointScenePath = ""
	CheckpointIndex = -1
	CheckpointPos = Vector3.ZERO
	CheckpointBasis = Basis.IDENTITY
	CheckpointTime = 0.0
	PassedCheckpoints.clear()

func Selectchar(CharId: String) -> void:
	if not (CharId in ["sonic", "super_sonic", "tails", "knuckles"]):
		CharId = "sonic"
	if SelectedCharacterId != CharId:
		SelectedCharacterId = CharId
		Characterselected.emit(SelectedCharacterId)

func Resetgame() -> void:
	Lives = 3
	Score = 0
	Rings = 0
	RingsForLifeCounter = 0
	Clearcheckpoint()
	Liveschanged.emit(Lives)

func Addlife(Amount: int = 1) -> void:
	Lives += Amount
	Liveschanged.emit(Lives)

func Addscore(Amount: int) -> void:
	Score += Amount

func Addrings(Amount: int, Player = null) -> void:
	Rings += Amount
	RingsForLifeCounter += Amount
	if RingsForLifeCounter >= 100:
		RingsForLifeCounter -= 100
		Addlife(1)
		if Player and is_instance_valid(Player):
			Soundmanager.Sound(Player, "ExtraLife")

func Loselife() -> void:
	Lives = maxi(Lives - 1, 0)
	Liveschanged.emit(Lives)

func Handledeath(SceneTreeRef: SceneTree, GameOverScenePath: String = "res://scenes/title/Main.tscn") -> void:
	Lives -= 1
	Liveschanged.emit(Lives)
	if Lives > 0:
		SceneTreeRef.reload_current_scene()
	else:
		Gameovertriggered.emit()
		await SceneTreeRef.create_timer(3.0).timeout
		if not is_instance_valid(SceneTreeRef):
			return
		Resetgame()
		SceneTreeRef.change_scene_to_file(GameOverScenePath)

func Setrenderscale(Value: float) -> void:
	RenderScale = clampf(Value, 0.5, 1.0)
	Applygraphicssettings()
	Savesettings()

func Setmsaa(Level: int) -> void:
	MsaaLevel = clampi(Level, 0, 3)
	Applygraphicssettings()
	Savesettings()

func Setvsync(Enabled: bool) -> void:
	VsyncEnabled = Enabled
	Applygraphicssettings()
	Savesettings()

func Setmotionblur(Enabled: bool) -> void:
	MotionBlurEnabled = Enabled
	Savesettings()

func Setglow(Enabled: bool) -> void:
	GlowEnabled = Enabled
	Applygraphicssettings()
	Savesettings()

func Setssao(Enabled: bool) -> void:
	SsaoEnabled = Enabled
	Applygraphicssettings()
	Savesettings()

func Setclouds(Enabled: bool) -> void:
	CloudsEnabled = Enabled
	Applygraphicssettings()
	Savesettings()

func Setshadowquality(QualityName: String) -> void:
	ShadowQuality = QualityName.to_lower()
	Applygraphicssettings()
	Savesettings()

func Setwindowmode(Mode: int) -> void:
	WindowMode = clampi(Mode, 0, 2)
	Applygraphicssettings()
	Savesettings()

func Setcamerafov(FovVal: float) -> void:
	CameraFov = clampf(FovVal, 60.0, 110.0)
	Savesettings()

func Setmousesensitivity(Sens: float) -> void:
	MouseSensitivity = clampf(Sens, 0.25, 3.0)
	Savesettings()

func Setmastervolume(Vol: float) -> void:
	MasterVolume = clampf(Vol, 0.0, 1.0)
	Applyaudiosettings()
	Savesettings()

func Applyaudiosettings() -> void:
	var BusIdx := AudioServer.get_bus_index("Master")
	if BusIdx >= 0:
		AudioServer.set_bus_mute(BusIdx, MasterVolume <= 0.001)
		AudioServer.set_bus_volume_db(BusIdx, linear_to_db(maxf(MasterVolume, 0.0001)))

func Setgraphicspreset(PresetName: String) -> void:
	GraphicsPreset = PresetName.to_lower()
	match GraphicsPreset:
		"low":
			RenderScale = 0.75
			MsaaLevel = 0
			MotionBlurEnabled = false
			GlowEnabled = false
			SsaoEnabled = false
			CloudsEnabled = false
			ShadowQuality = "off"
			EffectsQuality = "low"
		"medium":
			RenderScale = 1.0
			MsaaLevel = 0
			MotionBlurEnabled = true
			GlowEnabled = true
			SsaoEnabled = false
			CloudsEnabled = true
			ShadowQuality = "medium"
			EffectsQuality = "medium"
		"high":
			RenderScale = 1.0
			MsaaLevel = 1
			MotionBlurEnabled = true
			GlowEnabled = true
			SsaoEnabled = true
			CloudsEnabled = true
			ShadowQuality = "high"
			EffectsQuality = "high"
		"ultra":
			RenderScale = 1.0
			MsaaLevel = 1
			MotionBlurEnabled = true
			GlowEnabled = true
			SsaoEnabled = true
			CloudsEnabled = true
			ShadowQuality = "ultra"
			EffectsQuality = "ultra"
	Applygraphicssettings()
	Savesettings()

func Applygraphicssettings() -> void:
	if GraphicsApplyQueued:
		return
	GraphicsApplyQueued = true
	call_deferred("Applygraphicsdeferred")

func Applygraphicsdeferred() -> void:
	GraphicsApplyQueued = false
	if not is_inside_tree():
		return
	var Vp := get_viewport()
	if Vp:
		var ClampedScale: float = clampf(RenderScale, 0.5, 1.0)
		Vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		Vp.scaling_3d_scale = ClampedScale
		Vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if GraphicsPreset == "low" else Viewport.SCREEN_SPACE_AA_FXAA
		Vp.use_debanding = GraphicsPreset != "low"
		Vp.msaa_2d = Viewport.MSAA_DISABLED
		if ClampedScale < 0.99:
			Vp.msaa_3d = Viewport.MSAA_DISABLED
		else:
			match MsaaLevel:
				0:
					Vp.msaa_3d = Viewport.MSAA_DISABLED
				1:
					Vp.msaa_3d = Viewport.MSAA_2X
				2:
					Vp.msaa_3d = Viewport.MSAA_4X
				_:
					Vp.msaa_3d = Viewport.MSAA_8X

	match ShadowQuality:
		"off", "low":
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_HARD)
		"medium":
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW)
		"high":
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
		_:
			RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
			RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)

	if DisplayServer.get_name() != "headless":
		match WindowMode:
			1:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			2:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
			_:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(
			DisplayServer.VSYNC_ENABLED if VsyncEnabled else DisplayServer.VSYNC_DISABLED
		)

	Applyaudiosettings()

	var SceneTreeRef := get_tree()
	if SceneTreeRef and SceneTreeRef.current_scene:
		Applyscenegraphics(SceneTreeRef.current_scene)

func Applyscenegraphics(SceneRoot: Node) -> void:
	if not is_instance_valid(SceneRoot):
		return

	var Sky3d := SceneRoot.find_child("Sky3D", true, false)
	var SunLight := SceneRoot.find_child("SunLight", true, false) as DirectionalLight3D
	var MoonLight := SceneRoot.find_child("MoonLight", true, false) as DirectionalLight3D
	var ReflProbe := SceneRoot.find_child("ReflectionProbe", true, false) as ReflectionProbe
	var SkyDomeNode := SceneRoot.find_child("SkyDome", true, false)

	var Env: Environment = null
	if Sky3d and Sky3d is WorldEnvironment:
		Env = Sky3d.environment
	else:
		var WorldEnv := SceneRoot.find_child("WorldEnvironment", true, false) as WorldEnvironment
		if WorldEnv:
			Env = WorldEnv.environment

	var IsLow := GraphicsPreset == "low"
	var IsMedium := GraphicsPreset == "medium"
	var IsUltra := GraphicsPreset == "ultra"

	if SunLight:
		if ShadowQuality == "off":
			SunLight.shadow_enabled = false
			SunLight.directional_shadow_blend_splits = false
		elif ShadowQuality == "low":
			SunLight.shadow_enabled = true
			SunLight.shadow_opacity = 0.72
			SunLight.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			SunLight.directional_shadow_blend_splits = false
			SunLight.directional_shadow_max_distance = 75.0
			SunLight.light_angular_distance = 0.0
		elif ShadowQuality == "medium":
			SunLight.shadow_enabled = true
			SunLight.shadow_opacity = 0.78
			SunLight.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			SunLight.directional_shadow_blend_splits = false
			SunLight.directional_shadow_max_distance = 105.0
			SunLight.light_angular_distance = 0.0
		elif ShadowQuality == "ultra":
			SunLight.shadow_enabled = true
			SunLight.shadow_opacity = 0.88
			SunLight.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			SunLight.directional_shadow_blend_splits = false
			SunLight.directional_shadow_max_distance = 165.0
			SunLight.light_angular_distance = 0.0
		else:
			SunLight.shadow_enabled = true
			SunLight.shadow_opacity = 0.84
			SunLight.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			SunLight.directional_shadow_blend_splits = false
			SunLight.directional_shadow_max_distance = 135.0
			SunLight.light_angular_distance = 0.0

	if MoonLight and MoonLight.light_energy <= 0.001:
		MoonLight.shadow_enabled = false
		MoonLight.visible = false

	if ReflProbe:
		ReflProbe.update_mode = ReflectionProbe.UPDATE_ONCE
		ReflProbe.enable_shadows = false

	var ShowCirrus: bool = CloudsEnabled and not IsLow
	var ShowCumulus: bool = CloudsEnabled and not IsLow and not IsMedium

	if Sky3d:
		if "sun_shadow_opacity" in Sky3d:
			Sky3d.sun_shadow_opacity = 0.0 if ShadowQuality == "off" else (0.78 if IsMedium else (0.88 if IsUltra else 0.84))
		if "cloud_intensity" in Sky3d:
			Sky3d.cloud_intensity = 0.0 if not ShowCirrus else (0.45 if IsMedium else (0.85 if IsUltra else 0.65))

	if SkyDomeNode:
		if "cirrus_visible" in SkyDomeNode:
			SkyDomeNode.cirrus_visible = ShowCirrus
		if "cumulus_visible" in SkyDomeNode:
			SkyDomeNode.cumulus_visible = ShowCumulus
		if "cumulus_intensity" in SkyDomeNode:
			SkyDomeNode.cumulus_intensity = 0.0 if not ShowCumulus else (0.95 if IsUltra else 0.8)
		if "cirrus_intensity" in SkyDomeNode:
			SkyDomeNode.cirrus_intensity = 0.0 if not ShowCirrus else (0.7 if IsMedium else 1.1)
		if "atm_sun_mie_intensity" in SkyDomeNode:
			SkyDomeNode.atm_sun_mie_intensity = 0.0 if IsLow else (0.45 if IsMedium else (0.95 if IsUltra else 0.8))

	if Env and Env.sky:
		Env.sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		Env.sky.radiance_size = Sky.RADIANCE_SIZE_64
		if Env.sky.sky_material is ShaderMaterial:
			var Smat := Env.sky.sky_material as ShaderMaterial
			Smat.set_shader_parameter("cirrus_visible", ShowCirrus)
			Smat.set_shader_parameter("cumulus_visible", ShowCumulus)
			Smat.set_shader_parameter("atm_sun_mie_intensity", 0.0 if IsLow else (0.45 if IsMedium else (0.95 if IsUltra else 0.8)))

	if Env:
		Env.ssao_enabled = SsaoEnabled
		Env.ssao_radius = 1.4
		Env.ssao_detail = 0.35
		Env.glow_enabled = GlowEnabled
		# Reduce HDR color spill when a graphics preset is changed at runtime.
		Env.glow_intensity = 0.28 if IsUltra else 0.22
		Env.glow_strength = 0.7
		Env.glow_bloom = 0.02
		Env.glow_hdr_threshold = 1.5
		Env.ssr_enabled = false
		Env.sdfgi_enabled = false
		# Keep color grading off: the sky shader and HDR emission already provide
		# their own color, while runtime grading caused red/yellow color spill.
		Env.adjustment_enabled = false

	Applyparticlequality(SceneRoot)

func Applyparticlequality(Root: Node) -> void:
	var Ratio := 1.0
	if GraphicsPreset == "low":
		Ratio = 0.3
	elif GraphicsPreset == "medium":
		Ratio = 0.65

	var Queue: Array[Node] = [Root]
	while not Queue.is_empty():
		var Cur: Node = Queue.pop_back()
		if Cur is CPUParticles3D:
			Cur.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if not Cur.has_meta("base_amount"):
				Cur.set_meta("base_amount", Cur.amount)
			var BaseAmt: int = int(Cur.get_meta("base_amount"))
			var TargetAmt: int = maxi(int(round(BaseAmt * Ratio)), 1)
			# Changing amount reallocates the particle buffer; skip when unchanged and
			# clear idle particles afterwards so uninitialized quads never render.
			if Cur.amount != TargetAmt:
				var WasEmitting: bool = Cur.emitting
				Cur.amount = TargetAmt
				Cur.restart()
				Cur.emitting = WasEmitting
		for Child in Cur.get_children():
			Queue.append(Child)

func Actionkeyname(Action: String) -> String:
	if not InputMap.has_action(Action):
		return "-"
	for Ev in InputMap.action_get_events(Action):
		if Ev is InputEventKey:
			return OS.get_keycode_string(Ev.physical_keycode if Ev.physical_keycode != 0 else Ev.keycode)
	return "-"

func Rebindactionkey(Action: String, NewKeycode: Key) -> void:
	if not InputMap.has_action(Action):
		return
	var KeptEvents = []
	for Ev in InputMap.action_get_events(Action):
		if not Ev is InputEventKey:
			KeptEvents.append(Ev)
	InputMap.action_erase_events(Action)
	for Ev in KeptEvents:
		InputMap.action_add_event(Action, Ev)
	var NewEvent = InputEventKey.new()
	NewEvent.physical_keycode = NewKeycode
	NewEvent.pressed = true
	InputMap.action_add_event(Action, NewEvent)
	Savesettings()

func Resetkeybinds() -> void:
	for Action in DefaultKeybinds.keys():
		Rebindactionkey(Action, DefaultKeybinds[Action])
	Savesettings()

func Savesettings() -> void:
	var Cfg = ConfigFile.new()
	Cfg.set_value("graphics", "settings_version", SettingsVersion)
	Cfg.set_value("graphics", "preset", GraphicsPreset)
	Cfg.set_value("graphics", "render_scale", RenderScale)
	Cfg.set_value("graphics", "motion_blur", MotionBlurEnabled)
	Cfg.set_value("graphics", "glow", GlowEnabled)
	Cfg.set_value("graphics", "ssao", SsaoEnabled)
	Cfg.set_value("graphics", "clouds", CloudsEnabled)
	Cfg.set_value("graphics", "vsync", VsyncEnabled)
	Cfg.set_value("graphics", "msaa", MsaaLevel)
	Cfg.set_value("graphics", "shadows", ShadowQuality)
	Cfg.set_value("graphics", "effects_quality", EffectsQuality)
	Cfg.set_value("graphics", "window_mode", WindowMode)
	Cfg.set_value("graphics", "camera_fov", CameraFov)
	Cfg.set_value("graphics", "mouse_sensitivity", MouseSensitivity)
	Cfg.set_value("graphics", "master_volume", MasterVolume)

	for Action in DefaultKeybinds.keys():
		Cfg.set_value("controls", Action, Actionkeyname(Action))
	Cfg.save("user://settings.cfg")

func Loadsettings() -> void:
	var Cfg = ConfigFile.new()
	if Cfg.load("user://settings.cfg") != OK:
		return
	var Version := int(Cfg.get_value("graphics", "settings_version", 1))
	GraphicsPreset = str(Cfg.get_value("graphics", "preset", GraphicsPreset)).to_lower()
	RenderScale = clampf(float(Cfg.get_value("graphics", "render_scale", RenderScale)), 0.5, 1.0)
	MotionBlurEnabled = bool(Cfg.get_value("graphics", "motion_blur", MotionBlurEnabled))
	GlowEnabled = bool(Cfg.get_value("graphics", "glow", GraphicsPreset != "low"))
	SsaoEnabled = bool(Cfg.get_value("graphics", "ssao", GraphicsPreset == "high" or GraphicsPreset == "ultra"))
	CloudsEnabled = bool(Cfg.get_value("graphics", "clouds", GraphicsPreset != "low"))
	ShadowQuality = str(Cfg.get_value("graphics", "shadows", ShadowQuality)).to_lower()
	EffectsQuality = str(Cfg.get_value("graphics", "effects_quality", GraphicsPreset)).to_lower()
	WindowMode = clampi(int(Cfg.get_value("graphics", "window_mode", WindowMode)), 0, 2)
	CameraFov = clampf(float(Cfg.get_value("graphics", "camera_fov", CameraFov)), 60.0, 110.0)
	MouseSensitivity = clampf(float(Cfg.get_value("graphics", "mouse_sensitivity", MouseSensitivity)), 0.25, 3.0)
	MasterVolume = clampf(float(Cfg.get_value("graphics", "master_volume", MasterVolume)), 0.0, 1.0)
	if Version < SettingsVersion:
		VsyncEnabled = true
		MsaaLevel = clampi(int(Cfg.get_value("graphics", "msaa", 1)), 0, 1)
		RenderScale = clampf(RenderScale, 0.5, 1.0)
		Savesettings()
	else:
		VsyncEnabled = bool(Cfg.get_value("graphics", "vsync", true))
		MsaaLevel = clampi(int(Cfg.get_value("graphics", "msaa", 1)), 0, 3)

	for Action in DefaultKeybinds.keys():
		var KeyStr = Cfg.get_value("controls", Action, "")
		if (Version < 5 and (Action == "roll" or Action == "boost")) or (Version < 6 and Action == "boost") or (Version < 8 and Action == "drift"):
			Rebindactionkey(Action, DefaultKeybinds[Action])
		elif KeyStr != "":
			var Code = OS.find_keycode_from_string(KeyStr)
			if Code != KEY_NONE:
				Rebindactionkey(Action, Code)
	if Version < SettingsVersion:
		Savesettings()

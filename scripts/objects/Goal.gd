@tool
extends Baseobject
class_name Goalring

@export var TouchRadius: float = 3.2
@export var PostTouchRunTime: float = 0.25
@export var WhiteFadeInTime: float = 0.42
@export var WhiteHoldTime: float = 0.12
@export var WhiteFadeOutTime: float = 0.38
@export var CamDistance: float = 4.2
@export var CamHeight: float = 0.95
@export var CamSideShift: float = 1.4
@export var ScoreSRank: int = 25000
@export var ScoreARank: int = 18000
@export var ScoreBRank: int = 12000
@export var ScoreCRank: int = 7500
@export var ScoreDRank: int = 3500
@export var ParTimeSec: float = 60.0
@export var MaxTimeBonus: int = 15000
@export var PlayerMarkerPath: NodePath = NodePath("PlayerMarker")
@export var CameraMarkerPath: NodePath = NodePath("CameraMarker")
@export var YawFix: float = 0.0

var Cleared: bool = false
var Elapsed: float = 0.0
var RingPivot: Node3D = null
var BurstParticles: CPUParticles3D = null
var GlowLight: OmniLight3D = null
var HaloMesh: MeshInstance3D = null
var OuterHaloMesh: MeshInstance3D = null
var AnimPlayer: AnimationPlayer = null
var FlashLayer: CanvasLayer = null
var FlashRect: ColorRect = null
var ResultCam: Camera3D = null
var Hero = null
var LockPos: Vector3
var LockBasis: Basis
var Pose: String = ""
var VisScale: Vector3 = Vector3.ONE

const RESULTS_SCENE := preload("res://scenes/hud/Results.tscn")
const WARM_GLOW_COLOR := Color(1.0, 0.84, 0.28)
const WARM_EMISSION_COLOR := Color(1.0, 0.72, 0.18)

func _ready() -> void:
	process_priority = 1000
	process_physics_priority = 1000
	RingPivot = get_node_or_null("RingPivot") as Node3D
	BurstParticles = get_node_or_null("ClearBurst") as CPUParticles3D
	GlowLight = get_node_or_null("GoalLight") as OmniLight3D
	HaloMesh = get_node_or_null("RingPivot/Halo") as MeshInstance3D
	OuterHaloMesh = get_node_or_null("RingPivot/OuterHalo") as MeshInstance3D
	AnimPlayer = get_node_or_null("AnimationPlayer") as AnimationPlayer
	if AnimPlayer != null:
		if Engine.is_editor_hint():
			AnimPlayer.stop()
		elif AnimPlayer.has_animation("Idle"):
			AnimPlayer.play("Idle")
	if GlowLight != null:
		GlowLight.light_color = WARM_GLOW_COLOR
	Applyenhancedmaterials()
	if not Engine.is_editor_hint():
		super._ready()
		HomingTarget = true

func Applyenhancedmaterials() -> void:
	var Model: Node = get_node_or_null("RingPivot/Model")
	if Model == null:
		return
	for Node3 in Model.find_children("*", "MeshInstance3D", true, false):
		var Mi := Node3 as MeshInstance3D
		if Mi == null or Mi.mesh == null:
			continue
		for I in range(Mi.mesh.get_surface_count()):
			var Src: Material = Mi.mesh.surface_get_material(I)
			if Src == null:
				Src = Mi.get_active_material(I)
			if Src == null:
				continue
			if not (Src.resource_name.to_lower().contains("metal") or str(Mi.name).to_lower().contains("torus")):
				continue
			var M := StandardMaterial3D.new()
			M.resource_name = "GoalRingEnhancedMetal"
			M.albedo_color = Color(1.0, 1.0, 1.0)
			M.metallic = 0.9
			M.roughness = 0.2
			M.cull_mode = BaseMaterial3D.CULL_DISABLED
			M.emission_enabled = true
			M.emission = WARM_EMISSION_COLOR
			M.emission_energy_multiplier = 0.7
			M.rim_enabled = true
			M.rim = 0.35
			M.rim_tint = 0.65
			if Src is StandardMaterial3D:
				var O := Src as StandardMaterial3D
				M.albedo_texture = O.albedo_texture
				if O.normal_texture != null:
					M.normal_enabled = true
					M.normal_texture = O.normal_texture
					M.normal_scale = O.normal_scale
				if O.roughness_texture != null:
					M.roughness_texture = O.roughness_texture
				if O.metallic_texture != null:
					M.metallic_texture = O.metallic_texture
			Mi.set_surface_override_material(I, M)

func _process(_Delta: float) -> void:
	Lock()

func _physics_process(_Delta: float) -> void:
	Lock()

func Radius() -> float:
	return TouchRadius

func Center() -> Vector3:
	return global_position + Vector3(0.0, 2.65, 0.0)

func Middle() -> Vector3:
	return Center()

func Computetimebonus(StageTime: float) -> int:
	if ParTimeSec <= 0.0:
		return 0
	return int(round(clampf(1.0 - StageTime / ParTimeSec, 0.0, 1.0) * float(MaxTimeBonus)))

func Computerankscore(StageScore: int, TimeBonus: int, RingBonus: int) -> int:
	return StageScore + TimeBonus + RingBonus

func Touch(Player) -> void:
	if Cleared or Player == null or not is_instance_valid(Player):
		return
	Cleared = true
	HomingTarget = false
	if "GoalTimerFrozen" in Player:
		Player.GoalTimerFrozen = true
	var StageTime: float = float(Player.get("GameTime")) if "GameTime" in Player else 0.0
	var StageRings: int = int(Player.get("Rings")) if "Rings" in Player else 0
	var StageScore: int = int(Player.get("Score")) if "Score" in Player else 0
	var TimeBonus: int = Computetimebonus(StageTime)
	var RingBonus: int = StageRings * 100
	var Total: int = StageScore + TimeBonus + RingBonus
	var Rank: String = Computeclearrank(Computerankscore(StageScore, TimeBonus, RingBonus))
	if AnimPlayer != null and AnimPlayer.has_animation("Touch"):
		AnimPlayer.play("Touch")
		AnimPlayer.animation_finished.connect(func(AnimName: StringName):
			if AnimName == &"Touch" and RingPivot != null:
				RingPivot.visible = false
		, CONNECT_ONE_SHOT)
	elif RingPivot != null:
		RingPivot.visible = false
	if BurstParticles != null:
		BurstParticles.emitting = true
	if GlowLight != null:
		GlowLight.visible = false
	if not is_inside_tree():
		return
	Soundmanager.Sound(Player, "GoalRing")
	var Mm = Player.get("MusicManager")
	if Mm != null and is_instance_valid(Mm) and Mm.has_method("Fadeout"):
		Mm.Fadeout(PostTouchRunTime)
	Stopothersounds(Player, true)
	Hidehud(Player)
	Runfinish(Player, StageTime, StageRings, StageScore, TimeBonus, RingBonus, Total, Rank)

func Marker(Path: NodePath, Alt: String) -> Marker3D:
	var M := get_node_or_null(Path) as Marker3D
	return M if M != null else get_node_or_null(Alt) as Marker3D

func Freeze(Player) -> void:
	for F in ["set_process", "set_physics_process", "set_process_input", "set_process_unhandled_input"]:
		Player.call(F, false)
	var M := Marker(PlayerMarkerPath, "PlayerMarker")
	LockPos = Player.global_position
	LockBasis = M.global_basis.orthonormalized() if M != null else Basis(Vector3.UP, Player.global_rotation.y)
	var Vis := Player.get("Visual") as Node3D
	if Vis != null:
		VisScale = Vis.global_basis.get_scale()
	Hero = Player

func Lock() -> void:
	if Engine.is_editor_hint() or Hero == null or not is_instance_valid(Hero):
		return
	Hero.global_position = LockPos
	for K in ["Pos", "PrevPos", "RenderPos"]:
		if K in Hero:
			Hero.set(K, LockPos)
	for K in ["Spd", "Gspd"]:
		if K in Hero:
			Hero.set(K, Vector3.ZERO)
	for K in ["VisualDriftYaw", "VisualDriftRoll", "VisualDriftDrop", "VisualRailBalance", "VisualClimbLean", "VisualClimbPitch", "VisualSuperFlyRoll", "VisualSuperFlyPitch"]:
		if K in Hero:
			Hero.set(K, 0.0)
	if "Ang" in Hero:
		Hero.Ang = Hero.Anglefromrbx(LockBasis) if Hero.has_method("Anglefromrbx") else LockBasis * Basis(Vector3.UP, PI / 2.0)
	if "VisAng" in Hero:
		Hero.VisAng = LockBasis
	var Vis := Hero.get("Visual") as Node3D
	if Vis != null:
		var Off: float = float(Hero.Characteryoff()) if Hero.has_method("Characteryoff") else 0.0
		var B: Basis = LockBasis * Basis(Vector3.UP, deg_to_rad(YawFix))
		Vis.global_transform = Transform3D(B * Basis.from_scale(VisScale), LockPos + LockBasis.y * Off)
	var Ap := Hero.get("AnimPlayer") as AnimationPlayer
	if Ap != null and Pose != "" and Ap.assigned_animation != Pose:
		Ap.play(Pose, 0.0)

func Stopgameplay(Player) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	if Player.has_method("Cancelboost"):
		Player.Cancelboost(false)
	elif Player.has_method("Stopboost"):
		Player.Stopboost()
	if Player.has_method("Uncurl"):
		Player.Uncurl()
	if "Spd" in Player:
		Player.Spd = Vector3.ZERO
	if "Gspd" in Player:
		Player.Gspd = Vector3.ZERO
	if "GoalClear" in Player:
		Player.GoalClear = true

func Stopothersounds(Player, KeepMusic: bool = false) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	var Keep: Array = []
	if Player.get("Sounds") != null:
		for N in ["GoalRing", "StageClear"]:
			var S = Player.Sounds.get(N)
			if S != null and is_instance_valid(S):
				Keep.append(S)
	var Mm = Player.get("MusicManager")
	if KeepMusic and Mm != null and is_instance_valid(Mm):
		for K in ["Main", "MainPrev", "Overlay"]:
			var S = Mm.get(K)
			if S != null and is_instance_valid(S):
				Keep.append(S)
	Soundmanager.Stopallsounds(Player, ["GoalRing", "StageClear"])
	if is_inside_tree():
		Stopaudiobranch(get_tree().root, Keep)

func Stopaudiobranch(Target: Node, Keep: Array) -> void:
	if Target == null or not is_instance_valid(Target) or Keep.has(Target):
		return
	if Target is AudioStreamPlayer or Target is AudioStreamPlayer3D:
		if Target.playing:
			Target.stop()
		return
	for C in Target.get_children():
		Stopaudiobranch(C, Keep)

func Runfinish(Player, StageTime: float, StageRings: int, StageScore: int, TimeBonus: int, RingBonus: int, Total: int, Rank: String) -> void:
	await get_tree().create_timer(PostTouchRunTime, true, false, true).timeout
	if not is_instance_valid(self) or not is_inside_tree():
		return
	var Host: Node = get_tree().current_scene if get_tree().current_scene != null else get_parent()
	FlashLayer = CanvasLayer.new()
	FlashLayer.name = "GoalWhiteFlash"
	FlashLayer.layer = 99
	FlashLayer.process_mode = Node.PROCESS_MODE_ALWAYS
	FlashRect = ColorRect.new()
	FlashRect.color = Color(1.0, 1.0, 1.0, 0.0)
	FlashRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FlashRect.set_anchors_preset(Control.PRESET_FULL_RECT)
	FlashLayer.add_child(FlashRect)
	if Host != null:
		Host.add_child(FlashLayer)
	else:
		add_child(FlashLayer)
	var In := create_tween()
	In.set_ignore_time_scale(true)
	In.tween_property(FlashRect, "color:a", 1.0, WhiteFadeInTime).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await In.finished
	if not is_instance_valid(self) or not is_inside_tree():
		return
	Engine.time_scale = 1.0
	Hidehud(Player)
	if Player != null and is_instance_valid(Player):
		Stopgameplay(Player)
		Freeze(Player)
		Stopothersounds(Player, true)
		Playgoalpose(Player, Rank)
		Hidefx(Player)
		Setcam(Player, Host)
	await get_tree().create_timer(WhiteHoldTime, true, false, true).timeout
	if not is_instance_valid(self) or not is_instance_valid(FlashRect):
		return
	var Out := create_tween()
	Out.set_ignore_time_scale(true)
	Out.tween_property(FlashRect, "color:a", 0.0, WhiteFadeOutTime).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await Out.finished
	if is_instance_valid(FlashLayer):
		FlashLayer.queue_free()
		FlashLayer = null
		FlashRect = null
	if not is_instance_valid(Player):
		return
	Stopothersounds(Player)
	Soundmanager.Sound(Player, "StageClear")
	var Results := RESULTS_SCENE.instantiate()
	if Host != null:
		Host.add_child(Results)
		if Results.has_method("Show"):
			Results.Show(StageTime, StageRings, StageScore, TimeBonus, RingBonus, Total, Rank, Player)
	Playposes(Player, Rank)

func Hidefx(Player) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	var Vis: Node3D = Player.get("Visual") as Node3D
	var Rig = Player.get("MeshNormal")
	if Rig != null and is_instance_valid(Rig) and Rig is Node3D and Vis != null and Rig.get_parent() == Vis:
		Rig.visible = true
	if Vis != null and is_instance_valid(Vis):
		for C in Vis.get_children():
			if C == Rig:
				continue
			if C.name == "Rig" or C.name == "SuperRig" or str(C.name).begins_with("CustomRig_"):
				if C is Node3D:
					C.visible = false
				continue
			Hidenodeeffects(C)
	for N in ["FootstepDust", "FootstepWater", "FootstepRipple", "LandDust", "SkidDust", "RibbonTrail"]:
		var Fx = Player.get_node_or_null(N)
		if Fx != null and is_instance_valid(Fx):
			if Fx.has_method("Clear"):
				Fx.Clear()
			Hidenodeeffects(Fx)
	for N in ["TailsBallNode", "Shield"]:
		var Item = Player.get(N)
		if Item != null and is_instance_valid(Item) and Item is Node3D:
			Item.visible = false
	if is_inside_tree():
		Stopworldfx(get_tree().root, Player)

func Hidenodeeffects(Target: Node) -> void:
	if Target == null or not is_instance_valid(Target):
		return
	if Target is CPUParticles3D or Target is GPUParticles3D:
		Target.emitting = false
	if Target is Node3D:
		Target.visible = false
	for C in Target.get_children():
		Hidenodeeffects(C)

func Stopworldfx(Target: Node, Player) -> void:
	if Target == null or not is_instance_valid(Target):
		return
	if Target is Boostshockwavering:
		Target.queue_free()
		return
	if Target is CPUParticles3D or Target is GPUParticles3D:
		Target.emitting = false
		Target.visible = false
	for C in Target.get_children():
		Stopworldfx(C, Player)

func Hidehud(Player) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	var Hud = Player.get("Hud")
	if Hud != null and is_instance_valid(Hud):
		var Canvas = Hud
		while Canvas != null and not (Canvas is CanvasLayer):
			Canvas = Canvas.get_parent()
		if Canvas != null:
			Canvas.visible = false
		else:
			Hud.visible = false
	var Reticle = Player.get("ReticleHud")
	if Reticle != null and is_instance_valid(Reticle):
		Reticle.visible = false
	if is_inside_tree():
		Hidecanvases(get_tree().root)

func Hidecanvases(Target: Node) -> void:
	if Target == null or not is_instance_valid(Target):
		return
	if Target is CanvasLayer and str(Target.name) != "GoalWhiteFlash" and str(Target.name) != "ResultsUI":
		Target.visible = false
	for C in Target.get_children():
		Hidecanvases(C)

func Setcam(Player, Host: Node) -> void:
	if Player == null or not is_instance_valid(Player) or Host == null:
		return
	var P := Marker(PlayerMarkerPath, "PlayerMarker")
	if P != null:
		LockPos = P.global_position
		Lock()
	ResultCam = Camera3D.new()
	ResultCam.name = "GoalResultCamera"
	ResultCam.fov = 52.0
	Host.add_child(ResultCam)
	ResultCam.make_current()
	var C := Marker(CameraMarkerPath, "CameraMarker")
	if C != null:
		ResultCam.global_transform = C.global_transform
		return
	var Fwd: Vector3 = -LockBasis.z
	Fwd.y = 0.0
	Fwd = Vector3.FORWARD if Fwd.length_squared() < 0.001 else Fwd.normalized()
	var Side: Vector3 = Vector3.UP.cross(Fwd).normalized() * CamSideShift
	ResultCam.global_position = LockPos + Fwd * CamDistance + Side + Vector3.UP * CamHeight
	ResultCam.look_at(LockPos + Side + Vector3.UP * (CamHeight - 0.05), Vector3.UP)

func Configureposes(Player) -> AnimationPlayer:
	if Player == null or not is_instance_valid(Player) or not is_inside_tree():
		return null
	var Ap: AnimationPlayer = Player.get("AnimPlayer") as AnimationPlayer
	if Ap == null:
		return null
	if Player.has_meta("_locomotion_tree"):
		var Cached = Player.get_meta("_locomotion_tree")
		if Cached != null and is_instance_valid(Cached) and Cached is AnimationTree:
			Cached.active = false
	var Parent := Ap.get_parent()
	if Parent != null:
		var Tree3 := Parent.get_node_or_null("LocomotionTree") as AnimationTree
		if Tree3 != null:
			Tree3.active = false
	Ap.active = true
	Ap.speed_scale = 1.0
	return Ap

func Playgoalpose(Player, Rank: String) -> void:
	var Ap: AnimationPlayer = Configureposes(Player)
	if Ap == null:
		return
	for N in ["Goal", "ResultLook", "Result" + Rank, "Idle"]:
		if Ap.has_animation(N):
			Pose = N
			Player.AnimName = N
			Ap.play(N, 0.0)
			Ap.advance(0.0)
			return

func Playposes(Player, Rank: String) -> void:
	var Ap: AnimationPlayer = Configureposes(Player)
	if Ap == null:
		return
	await get_tree().create_timer(1.65, true, false, true).timeout
	if not is_instance_valid(self) or not is_instance_valid(Player) or not is_inside_tree():
		return
	var N: String = "Result" + Rank
	if Ap.has_animation(N):
		Pose = N
		Player.AnimName = N
		Ap.play(N, 0.2)

func Computeclearrank(Value: int) -> String:
	if Value >= ScoreSRank:
		return "S"
	if Value >= ScoreARank:
		return "A"
	if Value >= ScoreBRank:
		return "B"
	if Value >= ScoreCRank:
		return "C"
	if Value >= ScoreDRank:
		return "D"
	return "E"

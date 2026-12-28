extends Baseobject
class_name Spinnerenemy

@export var TouchRadius: float = 2.0
@export var CenterOffset: Vector3 = Vector3(0.0, 0.25, 0.0)
@export var EffectTailTimeSec: float = 2.0
@export var HoverAmplitude: float = 0.14
@export var HoverSpeed: float = 2.8
@export var RotorSpeedScale: float = 3.5
@export var TrackPlayerRange: float = 14.0

var OriginTransform: Transform3D = Transform3D.IDENTITY
var ModelNode: Node3D = null
var AnimPlayer: AnimationPlayer = null
var WingAnimPlayer: AnimationPlayer = null
var FlyHumPlayer: AudioStreamPlayer3D = null
var Meshes: Array[MeshInstance3D] = []

var IsRespawning: bool = false
var ResetGen: int = 0
var HoverTime: float = 0.0

func _ready() -> void:
	super._ready()
	add_to_group("Enemies")
	HomingTarget = true
	OriginTransform = transform
	ModelNode = get_node_or_null("Model") as Node3D
	AnimPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer
	Meshes = Objectcommon.Collectmeshes(self)
	Rotors()
	Flyhum()
	Playidleanim()

func Rotors() -> void:
	if AnimPlayer == null or ModelNode == null:
		return
	if not AnimPlayer.has_animation("spn_roll_wing_loop"):
		return
	var WingAnim: Animation = AnimPlayer.get_animation("spn_roll_wing_loop")
	if WingAnim == null:
		return
	WingAnim.loop_mode = Animation.LOOP_LINEAR
	var WingLib := AnimationLibrary.new()
	WingLib.add_animation(&"spn_roll_wing_loop", WingAnim)
	WingAnimPlayer = AnimationPlayer.new()
	WingAnimPlayer.name = "WingAnimPlayer"
	ModelNode.add_child(WingAnimPlayer)
	WingAnimPlayer.root_node = NodePath("..")
	WingAnimPlayer.add_animation_library(&"", WingLib)
	WingAnimPlayer.speed_scale = RotorSpeedScale

func Flyhum() -> void:
	var Stream: AudioStream = Objectcommon.ENEMY_FLY_STREAM
	if Stream == null:
		return
	if Stream is AudioStreamOggVorbis:
		(Stream as AudioStreamOggVorbis).loop = true
	FlyHumPlayer = AudioStreamPlayer3D.new()
	FlyHumPlayer.name = "FlyHumPlayer"
	FlyHumPlayer.stream = Stream
	FlyHumPlayer.volume_db = -12.0
	FlyHumPlayer.unit_size = 4.0
	FlyHumPlayer.max_distance = 16.0
	add_child(FlyHumPlayer)

func Playidleanim() -> void:
	if AnimPlayer != null and AnimPlayer.has_animation("spn_idle_loop"):
		AnimPlayer.playback_default_blend_time = 0.18
		var IdleAnim: Animation = AnimPlayer.get_animation("spn_idle_loop")
		if IdleAnim != null:
			IdleAnim.loop_mode = Animation.LOOP_LINEAR
		AnimPlayer.play("spn_idle_loop", 0.2)
	if WingAnimPlayer != null and WingAnimPlayer.has_animation("spn_roll_wing_loop"):
		WingAnimPlayer.playback_default_blend_time = 0.1
		WingAnimPlayer.play(&"spn_roll_wing_loop", 0.15)
	if FlyHumPlayer != null and is_inside_tree() and not FlyHumPlayer.playing:
		FlyHumPlayer.play()

func Quiet() -> void:
	if FlyHumPlayer != null and FlyHumPlayer.playing:
		FlyHumPlayer.stop()

func _physics_process(Dt: float) -> void:
	if IsRespawning or not HomingTarget:
		return
	HoverTime += Dt
	position.y = OriginTransform.origin.y + sin(HoverTime * HoverSpeed) * HoverAmplitude

	var Player = Dseobjectmanager.Instance.Getplayer() if Dseobjectmanager.Instance != null else null
	if Player != null and is_instance_valid(Player):
		var PlayerPos: Vector3 = Player.Pos if ("Pos" in Player) else Player.global_position
		var ToPl := Vector3(PlayerPos.x - global_position.x, 0.0, PlayerPos.z - global_position.z)
		var DistSq: float = ToPl.length_squared()
		if DistSq > 0.25 and DistSq <= TrackPlayerRange * TrackPlayerRange:
			Aim(ToPl.normalized(), 3.2 * Dt)

func Aim(TargetDir: Vector3, MaxStepRad: float) -> void:
	var CurFwd := Vector3(transform.basis.y.x, 0.0, transform.basis.y.z)
	if CurFwd.length_squared() < 0.0001:
		return
	var SignedAng: float = Vectorhelpers.Signedangle(CurFwd.normalized(), TargetDir.normalized(), Vector3.UP)
	var StepAng: float = clampf(SignedAng, -MaxStepRad, MaxStepRad)
	if absf(StepAng) > 0.0005:
		transform.basis = Basis(Vector3.UP, StepAng) * transform.basis

func Radius() -> float:
	return TouchRadius

func Center() -> Vector3:
	return global_position + CenterOffset

func Middle() -> Vector3:
	return Center()

func Touch(Player) -> void:
	if IsRespawning or not HomingTarget:
		return
	if Objectcommon.Vulnerable(Player):
		Detonate(Player)
	else:
		if Player.has_method("Damage"):
			Player.Damage(Center())

func Detonate(Player) -> void:
	if IsRespawning:
		return
	IsRespawning = true
	HomingTarget = false
	Quiet()
	Objectcommon.Unrevive(Meshes)
	Objectcommon.Reward(Player)

	var CenterPos: Vector3 = Middle()
	Objectcommon.Sfx3d(self, CenterPos, Objectcommon.ENEMY_HIT_STREAM, 0.0, 0.92, 1.08)
	var ExplLen: float = Objectcommon.Sfx3d(self, CenterPos, Objectcommon.ENEMY_EXPLODE_STREAM, 1.5, 0.95, 1.05)
	Objectcommon.Blast(self, CenterPos, 1.4)
	Objectcommon.Showmeshes(Meshes, false)

	var WaitTime: float = maxf(EffectTailTimeSec, ExplLen + EffectTailTimeSec)
	var MyGen: int = ResetGen
	if is_inside_tree():
		get_tree().create_timer(WaitTime).timeout.connect(func():
			if not is_instance_valid(self) or MyGen != ResetGen:
				return
			Respawn(MyGen)
		)

func Respawn(MyGen: int) -> void:
	if MyGen != ResetGen:
		return
	IsRespawning = false
	HomingTarget = true
	HoverTime = 0.0
	transform = OriginTransform
	Objectcommon.Showmeshes(Meshes, true)
	Playidleanim()
	Objectcommon.Revivefx(self, Meshes, MyGen, func(): return ResetGen)

func Reset() -> void:
	ResetGen += 1
	IsRespawning = false
	HomingTarget = true
	HoverTime = 0.0
	transform = OriginTransform
	Objectcommon.Unrevive(Meshes)
	Objectcommon.Showmeshes(Meshes, true)
	Playidleanim()

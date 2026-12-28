@tool
extends Baseobject
class_name Checkpoint

@export var CheckpointIndex: int = 0
@export var SpawnOffset: Vector3 = Vector3(0.0, 1.0, 0.0)

var Activated: bool = false
var AnimPlayer: AnimationPlayer = null
var CheckpointMesh: MeshInstance3D = null
var InactiveMaterial: StandardMaterial3D = null
var CheckpointLight: OmniLight3D = null
var SparkBurst: CPUParticles3D = null
var ActivateTween: Tween = null
var PulseTime: float = 0.0

const INACTIVECOLOR := Color(1.0, 0.16, 0.12, 1.0)
const ACTIVECOLOR   := Color(1.0, 0.85, 0.0, 1.0)
const ANIMCLOSED        := "Armature|Closed"
const ANIMIDLELOOP     := "Armature|IdleLoop"
const ANIMOPEN          := "Armature|Open"
const ANIMOPENEDLOOP   := "Armature|OpenedLoop"

func _ready() -> void:
	Cachenodes()
	if Engine.is_editor_hint():
		if AnimPlayer != null and AnimPlayer.has_animation(ANIMIDLELOOP):
			AnimPlayer.play(ANIMIDLELOOP)
		return
	super._ready()
	var Gm := get_node_or_null("/root/GameManager")
	var CurScene := get_tree().current_scene
	var ScenePath := CurScene.scene_file_path if CurScene != null else ""
	if Gm != null and Gm.has_method("Ischeckpointpassed") and Gm.Ischeckpointpassed(ScenePath, str(get_path())):
		Setpreactivated()
	else:
		Playanimsafe(ANIMIDLELOOP)
		Setlightcolor(INACTIVECOLOR, 1.1)

func Cachenodes() -> void:
	AnimPlayer = find_child("AnimationPlayer", true, false) as AnimationPlayer
	CheckpointMesh = get_node_or_null("Checkpoint/Armature/Skeleton3D/Checkpoint_004") as MeshInstance3D
	if CheckpointMesh != null:
		InactiveMaterial = CheckpointMesh.material_override as StandardMaterial3D
	CheckpointLight = get_node_or_null("CheckpointLight") as OmniLight3D
	SparkBurst = get_node_or_null("SparkBurst") as CPUParticles3D
	if SparkBurst != null and not Engine.is_editor_hint():
		SparkBurst.emitting = false
		SparkBurst.visible = false

func Setcheckpointcolor(Col: Color) -> void:
	if CheckpointMesh == null:
		return
	var LocalMaterial := CheckpointMesh.material_override as StandardMaterial3D
	if LocalMaterial == null:
		return
	var ActiveMaterial := LocalMaterial.duplicate() as StandardMaterial3D
	ActiveMaterial.albedo_color = Col
	ActiveMaterial.emission = Col
	CheckpointMesh.material_override = ActiveMaterial

func Playanimsafe(AnimName: String, Speed: float = 1.0) -> void:
	if AnimPlayer == null or not AnimPlayer.has_animation(AnimName):
		return
	AnimPlayer.speed_scale = Speed
	AnimPlayer.play(AnimName)

func Setlightcolor(Col: Color, Energy: float) -> void:
	if CheckpointLight == null:
		return
	CheckpointLight.light_color = Col
	CheckpointLight.light_energy = Energy

func Setpreactivated() -> void:
	Activated = true
	Playanimsafe(ANIMOPENEDLOOP)
	Setcheckpointcolor(ACTIVECOLOR)
	Setlightcolor(ACTIVECOLOR, 1.8)

func Deactivate() -> void:
	if not Activated:
		return
	Activated = false
	if ActivateTween != null and ActivateTween.is_valid():
		ActivateTween.kill()
	var CloseDuration := 0.5
	if AnimPlayer != null and AnimPlayer.has_animation(ANIMCLOSED):
		CloseDuration = AnimPlayer.get_animation(ANIMCLOSED).length
		AnimPlayer.animation_finished.connect(Onclosefinished, CONNECT_ONE_SHOT)
		Playanimsafe(ANIMCLOSED)
	else:
		Playanimsafe(ANIMIDLELOOP)
	ActivateTween = create_tween()
	ActivateTween.set_parallel(true)
	if CheckpointMesh != null and InactiveMaterial != null:
		var ActiveMaterial := CheckpointMesh.material_override as StandardMaterial3D
		if ActiveMaterial != null:
			ActivateTween.tween_property(ActiveMaterial, "albedo_color", InactiveMaterial.albedo_color, CloseDuration)
			ActivateTween.tween_property(ActiveMaterial, "emission", InactiveMaterial.emission, CloseDuration)
	if CheckpointLight != null:
		ActivateTween.tween_property(CheckpointLight, "light_color", INACTIVECOLOR, CloseDuration)
		ActivateTween.tween_property(CheckpointLight, "light_energy", 1.1, CloseDuration)
	if AnimPlayer == null or not AnimPlayer.has_animation(ANIMCLOSED):
		ActivateTween.chain().tween_callback(Restoreinactivematerial)

func Onclosefinished(AnimName: StringName) -> void:
	if AnimName != ANIMCLOSED or Activated:
		return
	Playanimsafe(ANIMIDLELOOP)
	Restoreinactivematerial()

func Restoreinactivematerial() -> void:
	if not Activated and CheckpointMesh != null:
		CheckpointMesh.material_override = InactiveMaterial

func _process(Delta: float) -> void:
	if Engine.is_editor_hint():
		return
	PulseTime += Delta

func Radius() -> float:
	return 2.8

func Center() -> Vector3:
	return global_position + Vector3(0.0, 1.4, 0.0)

func Middle() -> Vector3:
	return Center()

func Touch(Player) -> void:
	if Engine.is_editor_hint() or Activated:
		return
	if Player == null or not is_instance_valid(Player):
		return
	if Player.State == Constants.State.Dead or Player.State == Constants.State.Hurt:
		return

	var LocalP := to_local(Player.Middle())
	if absf(LocalP.x) > 3.0:
		return
	if LocalP.y < -0.6 or LocalP.y > 4.5:
		return
	if absf(LocalP.z) > 2.0:
		return

	Activate(Player)

func Activate(Player) -> void:
	if Activated:
		return
	Activated = true
	Setcheckpointcolor(ACTIVECOLOR)

	var SpawnWorld := to_global(SpawnOffset)
	var Fwd := -global_basis.z
	Fwd.y = 0.0
	if Fwd.length_squared() < 0.0001:
		Fwd = Vector3.FORWARD
	else:
		Fwd = Fwd.normalized()
	var SpawnBasis := Basis.looking_at(Fwd, Vector3.UP)

	Player.RespawnPos = SpawnWorld
	Player.RespawnAng = Player.Anglefromrbx(SpawnBasis)

	var Gm := get_node_or_null("/root/GameManager")
	var CurScene := get_tree().current_scene
	var ScenePath := CurScene.scene_file_path if CurScene != null else ""
	for LocalObject in get_tree().get_nodes_in_group("DSE_Object"):
		if LocalObject is Checkpoint and LocalObject != self:
			LocalObject.Deactivate()
	if Gm != null and Gm.has_method("Setcheckpoint"):
		Gm.Setcheckpoint(ScenePath, str(get_path()), CheckpointIndex, SpawnWorld, SpawnBasis, float(Player.GameTime))

	Soundmanager.Sound(Player, "Checkpoint")

	# Play open animation then loop the opened-loop
	if AnimPlayer != null:
		if AnimPlayer.has_animation(ANIMOPEN):
			AnimPlayer.play(ANIMOPEN)
			# Queue the opened loop to play after Open finishes
			AnimPlayer.animation_finished.connect(Onopenfinished, CONNECT_ONE_SHOT)
		else:
			Playanimsafe(ANIMOPENEDLOOP)

	# Particle burst
	if SparkBurst != null:
		SparkBurst.visible = true
		SparkBurst.restart()
		SparkBurst.emitting = true

	# Tween light to active
	if ActivateTween != null and ActivateTween.is_valid():
		ActivateTween.kill()
	ActivateTween = create_tween()
	if CheckpointLight != null:
		CheckpointLight.light_color = Color(1.0, 1.0, 0.8, 1.0)
		CheckpointLight.light_energy = 4.5
		ActivateTween.set_parallel(true)
		ActivateTween.tween_property(CheckpointLight, "light_color", ACTIVECOLOR, 0.4)
		ActivateTween.tween_property(CheckpointLight, "light_energy", 1.8, 0.5)

func Onopenfinished(AnimName: StringName) -> void:
	if AnimName != ANIMOPEN or not Activated:
		return
	Playanimsafe(ANIMOPENEDLOOP)

extends Baseobject
class_name Ring

var Spd: Vector3 = Vector3.ZERO
var AttractForce: float = 0.0
var AttractPlayer = null
var Collected: bool = false

func _ready() -> void:
	super._ready()

func Radius() -> float:
	return 2.1

func Center() -> Vector3:
	return global_position

func Update(_OscTime: float) -> void:
	if Collected:
		return

	if AttractPlayer != null:
		if not is_instance_valid(AttractPlayer) or not AttractPlayer.is_inside_tree():
			AttractPlayer = null
			return
		var TargetPos: Vector3 = AttractPlayer.Middle()
		var Diff: Vector3 = TargetPos - global_position
		var Dist: float = Diff.length()
		if Dist > 0.001:
			var Direction: Vector3 = Diff / Dist
			var TargetSpd: Vector3 = Direction * clampf(Dist * 0.5, 1.0, 12.0)
			Spd = Spd.lerp(TargetSpd, AttractForce * 0.1)
		AttractForce = minf(AttractForce + 0.015, 1.0)
		global_position += Spd

func Touch(Player) -> void:
	if Collected:
		return

	Collected = true
	if Dseobjectmanager.Instance:
		Dseobjectmanager.Instance.Unregisterobject(self)

	if "Rings" in Player:
		Player.Rings += 1
		if Player.get("Hud"):
			Player.Hud.Flashringtext(Player.Rings)
	if Player.has_method("Energize"):
		Player.Energize(Player.BoostRingGain)
	if "Score" in Player:
		Player.Score += 10

	Soundmanager.Sound(Player, "Ring")

	var RingMesh := get_node_or_null("RingMesh")
	if RingMesh:
		RingMesh.visible = false
	var Anim := get_node_or_null("AnimationPlayer2")
	if Anim and Anim.has_method("stop"):
		Anim.stop()

	var Effects := get_node_or_null("Effects")
	if Effects:
		for P in Effects.get_children():
			if P is CPUParticles3D or P is GPUParticles3D:
				P.emitting = true
				if P.has_method("restart"):
					P.restart()

	if is_inside_tree():
		get_tree().create_timer(1.0).timeout.connect(Safefree)

func Safefree() -> void:
	if is_instance_valid(self):
		queue_free()

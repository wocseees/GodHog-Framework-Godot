extends Baseobject
class_name Itembox

var Debounce: int = 0
@onready var Icon = $Icon
@onready var Model = $Model
@export var Value: String
@export var Air: bool
var Broken: bool = false

var StaticBody: StaticBody3D = null

func _ready() -> void:
	super._ready()
	self.name = "ItemBox_" + str(get_instance_id())
	self.visible = true

	var AirBottom = Model.find_child("AirBottom", true, false)
	if AirBottom:
		AirBottom.visible = Air
	var Bottom = Model.find_child("Bottom", true, false)
	if Bottom:
		Bottom.visible = not Air

	if Icon:
		match Value:
			"5Rings": Icon.frame = 0
			"10Rings": Icon.frame = 1
			"20Rings": Icon.frame = 2
			"Shield": Icon.frame = 3
			"MagnetShield": Icon.frame = 4
			"SpeedShoes": Icon.frame = 5
			"1Up": Icon.frame = 6
			"Invincibility": Icon.frame = 7

	HomingTarget = true
	StaticBody = Model.get_node_or_null("StaticBody3D")

	if StaticBody:
		if Air:
			StaticBody.collision_layer = 0
			StaticBody.collision_mask = 0
			var Col := StaticBody.get_node_or_null("CollisionShape3D")
			if Col and Col is CollisionShape3D:
				Col.set_deferred("disabled", true)
	else:
		if not Air:
			StaticBody = StaticBody3D.new()
			StaticBody.collision_layer = 1
			StaticBody.collision_mask = 0
			var ColShape := CollisionShape3D.new()
			var Cylinder := CylinderShape3D.new()
			Cylinder.height = 1.2
			Cylinder.radius = 0.6
			ColShape.shape = Cylinder
			ColShape.position = Vector3(0.0, 0.6, 0.0)
			StaticBody.add_child(ColShape)
			add_child(StaticBody)

func _physics_process(_Delta: float) -> void:
	if Broken:
		set_physics_process(false)
		return
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 1.65

func Center() -> Vector3:
	return global_position + Vector3(0.0, 0.8, 0.0)

func Middle() -> Vector3:
	return Center()

func Isplayerstandingonbox(Player) -> bool:
	if StaticBody == null or not is_instance_valid(StaticBody):
		return false
	if Player.get("FloorNode") == null:
		return false
	return Player.FloorNode == StaticBody

func Touch(Player, LandedOnTop: bool = false) -> void:
	if Broken or Debounce > 0 or not HomingTarget:
		return

	if not Air:
		var CanBreak := false
		if LandedOnTop or Isplayerstandingonbox(Player):
			CanBreak = true
			LandedOnTop = true
		elif Player.has_method("Curled") and Player.Curled():
			CanBreak = true
		elif Player.get("State") != null and Player.State in [
			Constants.State.Homing, Constants.State.Bounce,
			Constants.State.Roll, Constants.State.AirKick,
			Constants.State.Airborne
		]:
			CanBreak = true
		if not CanBreak:
			return

	Broken = true
	HomingTarget = false
	Debounce = 30
	set_physics_process(false)
	if Dseobjectmanager.Instance:
		Dseobjectmanager.Instance.Unregisterobject(self)

	if Player.has_method("Grant"):
		Player.Grant(Value)
		if Icon:
			Player.Showcard(Icon.frame)

	if Player.has_method("Award"):
		Player.Award(100)

	if LandedOnTop or Isplayerstandingonbox(Player):
		if Player.has_method("Rebound"):
			Player.Flag.grounded = false
			Player.FloorNode = null
			Player.Rebound()
	elif not Player.Flag.grounded and Player.has_method("Rebound"):
		Player.Rebound()

	for FxName in ["ExplosionFire", "ExplosionSmoke", "ExplosionDust", "ExplosionFlash"]:
		var Fx = get_node_or_null(FxName)
		if Fx and (Fx is CPUParticles3D or Fx is GPUParticles3D):
			Fx.restart()
			Fx.emitting = true

	Soundmanager.Sound(Player, "ItemBox")

	if StaticBody and is_instance_valid(StaticBody):
		StaticBody.collision_layer = 0
		StaticBody.collision_mask = 0
		var Col := StaticBody.get_node_or_null("CollisionShape3D")
		if Col and Col is CollisionShape3D:
			Col.set_deferred("disabled", true)

	if not Air:
		var ParentNode: Node = StaticBody if (StaticBody and is_instance_valid(StaticBody)) else Model
		if ParentNode:
			for Child in ParentNode.get_children():
				if Child is MeshInstance3D and Child.name != "Bottom":
					Child.visible = false
		if Icon:
			Icon.visible = false
	else:
		if Model:
			Model.visible = false
		if Icon:
			Icon.visible = false
		if is_inside_tree():
			get_tree().create_timer(0.8).timeout.connect(Safefree)

func Safefree() -> void:
	if is_instance_valid(self):
		queue_free()

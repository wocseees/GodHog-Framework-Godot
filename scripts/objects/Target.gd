extends Baseobject
class_name Homingtest

var Debounce: int = 0

func _ready() -> void:
	super._ready()
	self.name = "HomingTest_" + str(get_instance_id())
	HomingTarget = true

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Update(_OscTime: float) -> void:
	if not HomingTarget and Dseobjectmanager.Instance:
		var Player = Dseobjectmanager.Instance.Getplayer()
		if Player and global_position.distance_squared_to(Player.Pos) > 100.0:
			HomingTarget = true
			Debounce = 0

func Radius() -> float:
	return 1.5

func Center() -> Vector3:
	return global_position

func Middle() -> Vector3:
	return global_position

func Touch(Player) -> void:
	if Debounce <= 0:
		if not Player.Flag.grounded and ((Player.has_method("Curled") and Player.Curled()) or Player.State == Constants.State.Homing):
			if Player.has_method("Middle"):
				Player.Pos += global_position - Player.Middle()
			else:
				Player.Pos += global_position - Player.Pos
			Player.PrevPos = Player.Pos

			if Player.has_method("Rebound"):
				Player.Rebound()

			if has_node("AnimationPlayer"):
				$AnimationPlayer.play("Touch")

			Debounce = 30
			HomingTarget = false

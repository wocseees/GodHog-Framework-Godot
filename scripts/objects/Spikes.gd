extends Baseobject
class_name Spiketrap

var Debounce: int = 0
var Active: bool = true

func _ready() -> void:
	super._ready()

func _physics_process(_Delta: float) -> void:
	if Debounce > 0:
		Debounce = maxi(Debounce - 1, 0)

func Radius() -> float:
	return 1.45

func Center() -> Vector3:
	return Root.global_position if is_instance_valid(Root) else global_position

func Touch(Player) -> void:
	if Active and Debounce <= 0:
		if Player.get("InvulnerabilityTime") != null and Player.InvulnerabilityTime > 0:
			return
		if Player.get("InvincibilityTime") != null and Player.InvincibilityTime > 0:
			return

		var SpikeCenter: Vector3 = Center()
		if Player.has_method("Damage"):
			if Player.Damage(SpikeCenter):
				Debounce = 180

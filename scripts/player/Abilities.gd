class_name Characterabilities
extends Resource

@export_group("Core Movement")
@export var CanJump: bool = true
@export var CanRoll: bool = true
@export var CanSpindash: bool = true
@export var CanBounce: bool = true
@export var CanDrift: bool = true

@export_group("Boost & Dash")
@export var CanBoost: bool = true
@export var CanAirBoost: bool = true
@export var CanLightSpeedDash: bool = true
@export var ShowBoostHud: bool = true

@export_group("Combat & Air")
@export var CanHomingAttack: bool = true
@export var CanAirDash: bool = true
@export var CanAirKick: bool = true

@export_group("Character Specials")
@export var CanFly: bool = false
@export var CanGlide: bool = false
@export var CanWallClimb: bool = false

@export_group("Super Form")
@export var CanSuperTransform: bool = false
@export var CanSuperFly: bool = false

const ALLABILITYKEYS: Array[StringName] = [
	&"CanJump",
	&"CanRoll",
	&"CanSpindash",
	&"CanBounce",
	&"CanDrift",
	&"CanBoost",
	&"CanAirBoost",
	&"CanLightSpeedDash",
	&"ShowBoostHud",
	&"CanHomingAttack",
	&"CanAirDash",
	&"CanAirKick",
	&"CanFly",
	&"CanGlide",
	&"CanWallClimb",
	&"CanSuperTransform",
	&"CanSuperFly",
]

func Clone() -> Characterabilities:
	var Copy := Characterabilities.new()
	for Key in ALLABILITYKEYS:
		Copy.set(Key, bool(get(Key)))
	return Copy

func Copyfrom(Other: Characterabilities) -> void:
	if Other == null:
		return
	for Key in ALLABILITYKEYS:
		set(Key, bool(Other.get(Key)))

func Isenabled(AbilityName: StringName) -> bool:
	if AbilityName in ALLABILITYKEYS:
		return bool(get(AbilityName))
	return false

func Setenabled(AbilityName: StringName, Enabled: bool) -> void:
	if AbilityName in ALLABILITYKEYS:
		set(AbilityName, Enabled)

static func Createfromdict(Data: Dictionary) -> Characterabilities:
	var Res := Characterabilities.new()
	for Key in ALLABILITYKEYS:
		var KStr := String(Key)
		if Data.has(KStr):
			Res.set(Key, bool(Data[KStr]))
		elif Data.has(Key):
			Res.set(Key, bool(Data[Key]))
	return Res

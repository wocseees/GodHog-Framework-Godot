class_name Characterdisplay
extends Node3D

signal Characterchanged(character_id: String)

@export var CurrentCharacterId: String = "sonic"
@export var CharacterScale: Vector3 = Vector3(1.0, 1.0, 1.0)
@export var EnableMouseLook: bool = true
@export var MouseRotationStrength: float = 0.25

var CharacterInstance: Node3D = null
var AnimPlayer: AnimationPlayer = null
var BaseRotationY: float = 0.0
var TargetRotationY: float = 0.0
var SceneCache: Dictionary = {}

const Characters: Dictionary = {
	"sonic": {
		"name": "Sonic The Hedgehog",
		"title": "The Blue Blur",
		"scene": "res://scenes/player/Sonic.tscn",
		"idle_anim": "Idle",
		"speed": 10,
		"acceleration": 9,
		"handling": 8,
		"difficulty": "Normal",
		"description": "The fastest hedgehog alive, capable of breaking the sound barrier."
	},
	"super_sonic": {
		"name": "Super Sonic",
		"title": "Golden Ultimate Form",
		"scene": "res://scenes/player/Sonic.tscn",
		"idle_anim": "Idle",
		"speed": 10,
		"acceleration": 10,
		"handling": 9,
		"difficulty": "Super",
		"description": "Powered by the seven Chaos Emeralds, blazing with golden speed and aura."
	},
	"tails": {
		"name": "Miles \"Tails\" Prower",
		"title": "Two-Tailed Fox",
		"scene": "res://scenes/player/Sonic.tscn",
		"idle_anim": "Idle",
		"speed": 8,
		"acceleration": 9,
		"handling": 10,
		"difficulty": "Easy",
		"description": "Sonic's loyal two-tailed best friend with nimble control and high jump."
	},
	"knuckles": {
		"name": "Knuckles The Echidna",
		"title": "Guardian of Angel Island",
		"scene": "res://scenes/player/Sonic.tscn",
		"idle_anim": "Idle",
		"speed": 8,
		"acceleration": 8,
		"handling": 8,
		"difficulty": "Normal",
		"description": "Strong and determined guardian with powerhouse momentum."
	}
}

func _ready() -> void:
	BaseRotationY = rotation.y
	TargetRotationY = BaseRotationY
	Spawncharacter(CurrentCharacterId)

func _process(Delta: float) -> void:
	if EnableMouseLook:
		var VpSize = get_viewport().get_visible_rect().size
		if VpSize.x > 0.0:
			var MouseNormX = (get_viewport().get_mouse_position().x / VpSize.x) - 0.5
			TargetRotationY = BaseRotationY + (MouseNormX * MouseRotationStrength)
	rotation.y = lerp_angle(rotation.y, TargetRotationY, 1.0 - exp(-6.0 * Delta))

func Characterlist() -> Array:
	return Characters.keys()

func Characterdata(CharId: String) -> Dictionary:
	return Characters.get(CharId, {})

func Spawncharacter(CharId: String) -> void:
	if not Characters.has(CharId):
		CharId = "sonic"
	var Data = Characters[CharId]
	if CharacterInstance != null and is_instance_valid(CharacterInstance) and CurrentCharacterId == CharId:
		if AnimPlayer:
			var IdleAnim = Data.get("idle_anim", "Idle")
			if AnimPlayer.has_animation(IdleAnim) and AnimPlayer.current_animation != IdleAnim:
				AnimPlayer.play(IdleAnim)
		Characterchanged.emit(CurrentCharacterId)
		return

	CurrentCharacterId = CharId

	if CharacterInstance != null and is_instance_valid(CharacterInstance):
		CharacterInstance.queue_free()
		CharacterInstance = null
		AnimPlayer = null

	var ScenePath: String = Data["scene"]
	if not SceneCache.has(ScenePath):
		SceneCache[ScenePath] = load(ScenePath)
	var CharScene = SceneCache.get(ScenePath)
	if CharScene:
		CharacterInstance = CharScene.instantiate()
		if "CharacterId" in CharacterInstance:
			CharacterInstance.CharacterId = CharId
		if "PreviewMode" in CharacterInstance:
			CharacterInstance.PreviewMode = true
		CharacterInstance.scale = CharacterScale
		add_child(CharacterInstance)

		AnimPlayer = CharacterInstance.AnimPlayer if ("AnimPlayer" in CharacterInstance and CharacterInstance.AnimPlayer != null) else CharacterInstance.find_child("AnimationPlayer", true, false)
		if AnimPlayer:
			var IdleAnim = Data.get("idle_anim", "Idle")
			if AnimPlayer.has_animation(IdleAnim):
				AnimPlayer.play(IdleAnim)
				AnimPlayer.advance(0.0)

	Characterchanged.emit(CurrentCharacterId)

func Playanimation(AnimName: String) -> void:
	if AnimPlayer and AnimPlayer.has_animation(AnimName):
		AnimPlayer.play(AnimName)

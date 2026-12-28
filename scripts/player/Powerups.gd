extends RefCounted

var ShieldNode: MeshInstance3D = null
var MagnetShieldNode: MeshInstance3D = null
var InvincibilityParticles: CPUParticles3D = null

var ShieldTime: float = 0.0
var ShieldRotation: Vector3 = Vector3.ZERO

var MagnetShieldTime: float = 0.0
var MagnetShieldRotation: Vector3 = Vector3.ZERO
var MagnetShieldBeams: Array = []

func _init(VisualNode: Node3D) -> void:
	if VisualNode == null:
		return
	ShieldNode = VisualNode.get_node_or_null("Shield")
	MagnetShieldNode = VisualNode.get_node_or_null("MagnetShield")
	if MagnetShieldNode:
		for Child in MagnetShieldNode.get_children():
			if Child is MeshInstance3D:
				MagnetShieldBeams.append(Child)

	InvincibilityParticles = VisualNode.get_node_or_null("Invincibility")

func Enableshield() -> void:
	if ShieldNode:
		ShieldNode.visible = true
		ShieldTime = 0.0
		ShieldRotation = Vector3.ZERO

func Disableshield() -> void:
	if ShieldNode:
		ShieldNode.visible = false

func Enablemagnetshield() -> void:
	if MagnetShieldNode:
		MagnetShieldNode.visible = true
		MagnetShieldTime = 0.0
		MagnetShieldRotation = Vector3.ZERO

func Disablemagnetshield() -> void:
	if MagnetShieldNode:
		MagnetShieldNode.visible = false

func Enableinvincibility() -> void:
	if InvincibilityParticles:
		InvincibilityParticles.visible = true
		InvincibilityParticles.emitting = true
		if InvincibilityParticles.has_method("restart"):
			InvincibilityParticles.restart()

func Disableinvincibility() -> void:
	if InvincibilityParticles:
		InvincibilityParticles.emitting = false
		InvincibilityParticles.visible = false

func Disableallshields() -> void:
	Disableshield()
	Disablemagnetshield()

func Transparency(TimeVal: float, Offset: float, Power: float) -> float:
	var Phase: float = (TimeVal * 1.4) + (PI * 2.0 * Offset)
	var CosVal: float = cos(Phase)
	var Clamped: float = clampf(CosVal, 0.0, 1.0)
	return 1.0 - pow(Clamped, Power)

func Update(Dt: float) -> void:
	if ShieldNode and ShieldNode.visible:
		ShieldTime += Dt

		ShieldRotation.x += Dt * 0.16
		ShieldRotation.y += Dt * 0.21
		ShieldRotation.z += Dt * 0.19
		ShieldNode.rotation = ShieldRotation

		var Trans1: float = Transparency(ShieldTime, 0.0, 3.0)

		var Mat = ShieldNode.material_override
		if Mat and Mat is ShaderMaterial:
			Mat.set_shader_parameter("shield_opacity", Trans1)

	if MagnetShieldNode and MagnetShieldNode.visible:
		MagnetShieldTime += Dt

		MagnetShieldRotation.x += Dt * 0.16
		MagnetShieldRotation.y += Dt * 0.21
		MagnetShieldRotation.z += Dt * 0.19
		MagnetShieldNode.rotation = MagnetShieldRotation

		var Trans1: float = Transparency(MagnetShieldTime, 0.0, 2.5)

		var Mat = MagnetShieldNode.material_override
		if Mat and Mat is ShaderMaterial:
			Mat.set_shader_parameter("shield_opacity", Trans1)

		var BeamsEnabled: bool = Trans1 < 0.75
		for Beam in MagnetShieldBeams:
			if is_instance_valid(Beam):
				Beam.visible = BeamsEnabled

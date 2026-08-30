extends Node

var shield_node: MeshInstance3D = null
var magnet_shield_node: MeshInstance3D = null
var invincibility_particles: CPUParticles3D = null

var shield_time: float = 0.0
var shield_rotation: Vector3 = Vector3.ZERO

var magnet_shield_time: float = 0.0
var magnet_shield_rotation: Vector3 = Vector3.ZERO
var magnet_shield_beams: Array = []

# init
func _init(visual_node: Node3D):
	shield_node = visual_node.get_node_or_null("Shield")
	magnet_shield_node = visual_node.get_node_or_null("MagnetShield")
	if magnet_shield_node:
		for child in magnet_shield_node.get_children():
			if child is MeshInstance3D:
				magnet_shield_beams.append(child)

	invincibility_particles = visual_node.get_node_or_null("Invincibility")

# enable shield
func EnableShield():
	if shield_node:
		shield_node.visible = true
		shield_time = 0.0
		shield_rotation = Vector3.ZERO

# disable shield
func DisableShield():
	if shield_node:
		shield_node.visible = false

# enable magnet shield
func EnableMagnetShield():
	if magnet_shield_node:
		magnet_shield_node.visible = true
		magnet_shield_time = 0.0
		magnet_shield_rotation = Vector3.ZERO

# disable magnet shield
func DisableMagnetShield():
	if magnet_shield_node:
		magnet_shield_node.visible = false

func EnableInvincibility():
	if invincibility_particles:
		invincibility_particles.visible = true
		invincibility_particles.emitting = true
		if invincibility_particles.has_method("restart"):
			invincibility_particles.restart()

func DisableInvincibility():
	if invincibility_particles:
		invincibility_particles.emitting = false
		invincibility_particles.visible = false

# disable all shields
func DisableAllShields():
	DisableShield()
	DisableMagnetShield()

# shield transparency
func GetTransparency(time: float, offset: float, power: float) -> float:
	var phase = (time * 1.4) + (PI * 2.0 * offset)
	var cos_val = cos(phase)
	var clamped = clamp(cos_val, 0.0, 1.0)
	return 1.0 - pow(clamped, power)

# update powerup visuals
func Update(dt: float):
	if shield_node and shield_node.visible:
		shield_time += dt

		shield_rotation.x += dt * 0.16
		shield_rotation.y += dt * 0.21
		shield_rotation.z += dt * 0.19
		shield_node.rotation = shield_rotation

		var trans1 = GetTransparency(shield_time, 0.000, 3.0)

		var mat = shield_node.material_override
		if mat and mat is ShaderMaterial:
			mat.set_shader_parameter("shield_opacity", trans1)

	if magnet_shield_node and magnet_shield_node.visible:
		magnet_shield_time += dt

		magnet_shield_rotation.x += dt * 0.16
		magnet_shield_rotation.y += dt * 0.21
		magnet_shield_rotation.z += dt * 0.19
		magnet_shield_node.rotation = magnet_shield_rotation

		var trans1 = GetTransparency(magnet_shield_time, 0.000, 2.5)

		var mat = magnet_shield_node.material_override
		if mat and mat is ShaderMaterial:
			mat.set_shader_parameter("shield_opacity", trans1)

		var beams_enabled = trans1 < 0.75
		for beam in magnet_shield_beams:
			if beam:
				beam.visible = beams_enabled

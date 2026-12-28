@tool
class_name Supersonicvfx
extends Node3D

@export var Enabled: bool = true:
	set(Val):
		Enabled = Val
		Applyvfxstate()

@export_range(0.0, 3.0, 0.05) var AuraIntensity: float = 1.0:
	set(Val):
		AuraIntensity = Val
		Applyvfxstate()

@export var AuraColor: Color = Color(1.0, 0.82, 0.22, 1.0):
	set(Val):
		AuraColor = Val
		Applyvfxstate()

@export var RimColor: Color = Color(1.0, 0.96, 0.72, 1.0):
	set(Val):
		RimColor = Val
		Applyvfxstate()

@export_range(0.0, 8.0, 0.1) var PulseSpeed: float = 4.2

@export var HyperRainbowMode: bool = false:
	set(Val):
		HyperRainbowMode = Val
		Applyvfxstate()

@export var TargetMeshPath: NodePath = NodePath("../Super_Sonic_Armature/Skeleton3D"):
	set(Val):
		TargetMeshPath = Val
		TargetMeshes.clear()
		Applyvfxstate()

var PrivTime: float = 0.0
var FlameMesh: MeshInstance3D = null
var AuraLight: OmniLight3D = null
var Wisps: GPUParticles3D = null
var Sparkles: GPUParticles3D = null
var Sparks: GPUParticles3D = null
var TargetMeshes: Array[MeshInstance3D] = []


func _ready() -> void:
	Cachenodes()
	Applyvfxstate()


func _process(Delta: float) -> void:
	PrivTime += Delta
	Applyvfxstate()


func Cachenodes() -> void:
	if FlameMesh == null:
		FlameMesh = get_node_or_null("AuraFlameMesh") as MeshInstance3D
	if AuraLight == null:
		AuraLight = get_node_or_null("AuraLight") as OmniLight3D
	if Wisps == null:
		Wisps = get_node_or_null("RisingAuraWisps") as GPUParticles3D
	if Sparkles == null:
		Sparkles = get_node_or_null("GoldenSparkles") as GPUParticles3D
	if Sparks == null:
		Sparks = get_node_or_null("EnergySparks") as GPUParticles3D
	if TargetMeshes.is_empty():
		var TargetRoot: Node = get_node_or_null(TargetMeshPath) if not TargetMeshPath.is_empty() else null
		if TargetRoot == null and get_parent() != null:
			TargetRoot = get_parent().find_child("Skeleton3D", true, false)
		if TargetRoot is MeshInstance3D:
			TargetMeshes.append(TargetRoot as MeshInstance3D)
		elif TargetRoot != null:
			for Child in TargetRoot.find_children("*", "MeshInstance3D", true, false):
				var Mi := Child as MeshInstance3D
				if Mi != null:
					TargetMeshes.append(Mi)


func Applyvfxstate() -> void:
	if not is_inside_tree():
		return
	Cachenodes()

	var EffectiveIntensity := AuraIntensity if Enabled else 0.0
	var ActiveCore := AuraColor
	var ActiveRim := RimColor
	if HyperRainbowMode:
		var Hue := fmod(PrivTime * 0.75, 1.0)
		ActiveCore = Color.from_hsv(Hue, 0.78, 1.0, 1.0)
		ActiveRim = Color.from_hsv(fmod(Hue + 0.08, 1.0), 0.35, 1.0, 1.0)

	for MeshNode in TargetMeshes:
		if MeshNode != null and MeshNode.material_overlay is ShaderMaterial:
			var Overlay := MeshNode.material_overlay as ShaderMaterial
			Overlay.set_shader_parameter("aura_intensity", EffectiveIntensity)
			Overlay.set_shader_parameter("core_color", ActiveCore)
			Overlay.set_shader_parameter("rim_color", ActiveRim)

	if FlameMesh:
		FlameMesh.visible = Enabled and AuraIntensity > 0.01
		var FlameMat := FlameMesh.get_active_material(0) as ShaderMaterial
		if FlameMat == null and FlameMesh.mesh:
			FlameMat = FlameMesh.mesh.surface_get_material(0) as ShaderMaterial
		if FlameMat:
			FlameMat.set_shader_parameter("aura_intensity", EffectiveIntensity)
			FlameMat.set_shader_parameter("core_color", ActiveCore)
			FlameMat.set_shader_parameter("rim_color", ActiveRim)

	if AuraLight:
		AuraLight.visible = Enabled and AuraIntensity > 0.01
		AuraLight.light_color = ActiveCore.lerp(Color.WHITE, 0.2)
		var Pulse := 1.15 + 0.35 * sin(PrivTime * PulseSpeed)
		AuraLight.light_energy = Pulse * EffectiveIntensity

	var EmitParticles := Enabled and AuraIntensity > 0.01
	var ParticleTint := ActiveCore.lerp(Color.WHITE, 0.45) if HyperRainbowMode else Color.WHITE
	for P in [Wisps, Sparkles, Sparks]:
		if P == null:
			continue
		P.emitting = EmitParticles
		if P.process_material is ParticleProcessMaterial:
			(P.process_material as ParticleProcessMaterial).color = ParticleTint

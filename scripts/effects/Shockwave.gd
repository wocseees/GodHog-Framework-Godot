class_name Boostshockwavering
extends Node3D

@export var Duration: float = 0.42
@export var StartScale: float = 0.55
@export var EndScale: float = 4.95
@export var ZStretchStart: float = 0.65
@export var ZStretchEnd: float = 1.65
@export var SpinSpeed: float = 5.4
@export var ForwardDrift: float = 1.15
@export var RefractStrength: float = 0.13
@export var GustRefractPeak: float = 0.22

var Elapsed: float = 0.0
var SizeMult: float = 1.0
var RingMesh: MeshInstance3D = null
var TearsMesh: MeshInstance3D = null
var ShockMesh: MeshInstance3D = null
var BoomLight: OmniLight3D = null
var RingMat: ShaderMaterial = null
var TearsMat: ShaderMaterial = null
var ShockMat: StandardMaterial3D = null
var BaseLightEnergy: float = 9.0

func _ready() -> void:
	RingMesh = get_node_or_null("WindRing") as MeshInstance3D
	TearsMesh = get_node_or_null("WindTears") as MeshInstance3D
	ShockMesh = get_node_or_null("SonicBoomRing") as MeshInstance3D
	BoomLight = get_node_or_null("BoomLight") as OmniLight3D
	if RingMesh != null:
		var M := RingMesh.get_surface_override_material(0)
		if M == null and RingMesh.mesh != null and RingMesh.mesh.get_surface_count() > 0:
			M = RingMesh.mesh.surface_get_material(0)
		if M is ShaderMaterial:
			RingMat = (M as ShaderMaterial).duplicate(true) as ShaderMaterial
			RingMesh.set_surface_override_material(0, RingMat)
	if TearsMesh != null:
		var M2 := TearsMesh.get_surface_override_material(0)
		if M2 == null and TearsMesh.mesh != null and TearsMesh.mesh.get_surface_count() > 0:
			M2 = TearsMesh.mesh.surface_get_material(0)
		if M2 is ShaderMaterial:
			TearsMat = (M2 as ShaderMaterial).duplicate(true) as ShaderMaterial
			TearsMesh.set_surface_override_material(0, TearsMat)
	if ShockMesh != null:
		var M3 := ShockMesh.get_surface_override_material(0)
		if M3 == null and ShockMesh.material_override != null:
			M3 = ShockMesh.material_override
		if M3 is StandardMaterial3D:
			ShockMat = (M3 as StandardMaterial3D).duplicate(true) as StandardMaterial3D
			ShockMesh.material_override = ShockMat
	if BoomLight != null:
		BaseLightEnergy = BoomLight.light_energy
	var BoomSparks := get_node_or_null("BoomSparks") as CPUParticles3D
	if BoomSparks != null:
		BoomSparks.emitting = true

	scale = Vector3(StartScale * SizeMult, StartScale * SizeMult, ZStretchStart * SizeMult)
	Applyuniforms(1.0, 0.0, GustRefractPeak)

func Setup(TintCol: Color = Color.WHITE, LocalSizeMult: float = 1.0, CustomEnergyStrength: float = -1.0) -> void:
	SizeMult = maxf(LocalSizeMult, 0.1)
	if ShockMat != null:
		ShockMat.albedo_color = Color(TintCol.r * 1.9, TintCol.g * 1.9, TintCol.b * 2.1, 0.95)
	if BoomLight != null:
		BoomLight.light_color = TintCol
		if CustomEnergyStrength > 0.0:
			BaseLightEnergy = 9.0 * CustomEnergyStrength
	if is_inside_tree():
		var T := clampf(Elapsed / maxf(Duration, 0.05), 0.0, 1.0)
		var EaseOut := 1.0 - pow(1.0 - T, 3.2)
		var Xy := lerpf(StartScale, EndScale, EaseOut) * SizeMult
		var Zz := lerpf(ZStretchStart, ZStretchEnd, EaseOut) * SizeMult
		scale = Vector3(Xy, Xy, Zz)
		var CurRefract := lerpf(GustRefractPeak, RefractStrength * 0.5, EaseOut)
		Applyuniforms(clampf(1.0 - smoothstep(0.28, 1.0, T), 0.0, 1.0), smoothstep(0.12, 1.0, T), CurRefract)

func Applyuniforms(FadeVal: float, DissolveVal: float, CurRefract: float) -> void:
	if RingMat != null:
		RingMat.set_shader_parameter("fade", FadeVal)
		RingMat.set_shader_parameter("dissolve", DissolveVal)
		RingMat.set_shader_parameter("refract_strength", CurRefract)
	if TearsMat != null:
		TearsMat.set_shader_parameter("fade", FadeVal)
		TearsMat.set_shader_parameter("dissolve", DissolveVal)
		TearsMat.set_shader_parameter("refract_strength", CurRefract)
	if ShockMat != null:
		var C := ShockMat.albedo_color
		ShockMat.albedo_color = Color(C.r, C.g, C.b, FadeVal * 0.95)
	if BoomLight != null:
		BoomLight.light_energy = BaseLightEnergy * FadeVal * FadeVal

func _process(Delta: float) -> void:
	var Dt := maxf(Delta, 0.0)
	Elapsed += Dt
	var T := clampf(Elapsed / maxf(Duration, 0.05), 0.0, 1.0)
	var EaseOut := 1.0 - pow(1.0 - T, 3.2)
	var Xy := lerpf(StartScale, EndScale, EaseOut) * SizeMult
	var Zz := lerpf(ZStretchStart, ZStretchEnd, EaseOut) * SizeMult
	scale = Vector3(Xy, Xy, Zz)
	if ForwardDrift != 0.0:
		global_position += global_basis.z.normalized() * ForwardDrift * Dt * (1.0 - T)
	rotate_object_local(Vector3.BACK, SpinSpeed * Dt)

	var FadeVal := clampf(1.0 - smoothstep(0.28, 1.0, T), 0.0, 1.0)
	var DissolveVal := smoothstep(0.12, 1.0, T)
	var CurRefract := lerpf(GustRefractPeak, RefractStrength * 0.5, EaseOut)
	Applyuniforms(FadeVal, DissolveVal, CurRefract)

	if T >= 1.0:
		queue_free()

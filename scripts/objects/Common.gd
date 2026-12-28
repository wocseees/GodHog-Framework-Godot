class_name Objectcommon

const ENEMY_HIT_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemyhit.ogg")
const ENEMY_EXPLODE_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemyexplode.ogg")
const ENEMY_DEFEAT_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemydefeat.ogg")
const ENEMY_ALERT_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemyalert.ogg")
const ENEMY_FLY_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemyfly.ogg")
const ENEMY_IMPACT_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemyimpact.ogg")
const ENEMY_CHARGE_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemycharge.ogg")
const ENEMY_DASH_STREAM: AudioStream = preload("res://assets/audio/sound/enemies/Enemyswing.ogg")

static var ExplosionCache: Dictionary = {}

static func Boosting(Player) -> bool:
	if Player == null or not is_instance_valid(Player):
		return false
	var St = Player.get("State")
	return bool(Player.get("IsBoosting")) or (St != null and St in [Constants.State.Boost, Constants.State.Airboost])

static func Speedmps(Player) -> float:
	if Player == null or not is_instance_valid(Player):
		return 0.0
	var SpdVal = Player.get("Spd")
	if SpdVal == null or not (SpdVal is Vector3):
		return 0.0
	var WVel: Vector3 = Player.Worldvec(SpdVal) if Player.has_method("Worldvec") else (SpdVal as Vector3)
	var HorizLen: float = Vector2(WVel.x, WVel.z).length()
	var PScale: float = 0.1274
	var Param = Player.get("P")
	if Param != null and "scale" in Param:
		PScale = float(Param.scale)
	return HorizLen * PScale * float(Constants.Framerate)

static func Launchdir(Player, EnemyPos: Vector3) -> Vector3:
	if Player == null or not is_instance_valid(Player):
		return Vector3.FORWARD
	var PlayerPos: Vector3 = Player.Pos if ("Pos" in Player) else Player.global_position
	var Away := Vector3(EnemyPos.x - PlayerPos.x, 0.0, EnemyPos.z - PlayerPos.z)
	var Look := Vector3.ZERO
	if Player.has_method("Heading"):
		var Lk: Vector3 = Player.Heading()
		Look = Vector3(Lk.x, 0.0, Lk.z)
	if Boosting(Player):
		var VelFwd := Vector3.ZERO
		if Player.has_method("Worldvec") and Player.get("Spd") != null:
			var WVel: Vector3 = Player.Worldvec(Player.Spd)
			VelFwd = Vector3(WVel.x, 0.0, WVel.z)
		var BoostFwd: Vector3 = VelFwd.normalized() if VelFwd.length_squared() > 0.16 else (Look.normalized() if Look.length_squared() > 0.001 else Vector3.ZERO)
		if BoostFwd != Vector3.ZERO:
			if Away.length_squared() > 0.001:
				var AwayDir: Vector3 = Away.normalized()
				if AwayDir.dot(BoostFwd) > 0.0:
					return (BoostFwd * 0.88 + AwayDir * 0.12).normalized()
			return BoostFwd
	if Away.length_squared() > 0.0001:
		return Away.normalized()
	if Look.length_squared() > 0.0001:
		return Look.normalized()
	return Vector3.FORWARD

static func Hitanim(Player) -> String:
	if Player == null or not is_instance_valid(Player):
		return "efn_damage_b"
	if Boosting(Player):
		return "efs_damage_roll"
	var St = Player.get("State")
	if St == Constants.State.Homing:
		return "efn_damage_f"
	return "efn_damage_b"

static func Vulnerable(Player) -> bool:
	if Player == null or not is_instance_valid(Player):
		return false
	if bool(Player.get("IsBoosting")) or bool(Player.get("IsSuperSonic")):
		return true
	if Player.get("InvincibilityTime") != null and float(Player.InvincibilityTime) > 0.0:
		return true
	if Player.has_method("Curled") and Player.Curled():
		return true
	var St = Player.get("State")
	if St != null and St in [
		Constants.State.Boost,
		Constants.State.Airboost,
		Constants.State.Homing,
		Constants.State.Bounce,
		Constants.State.Roll,
		Constants.State.Spindash,
		Constants.State.AirKick,
	]:
		return true
	return false

static func Reward(Player) -> void:
	if Player == null or not is_instance_valid(Player):
		return
	if Player.has_method("Award"):
		Player.Award(100)
	var GainVal = Player.get("BoostEnemyGain")
	if GainVal != null and float(GainVal) > 0.0 and Player.has_method("Energize"):
		Player.Energize(float(GainVal))
	var IsBoostingNow: bool = Boosting(Player)
	if IsBoostingNow and Player.has_method("Slowmo"):
		Player.Slowmo()
	var IsHomingNow: bool = (Player.get("State") == Constants.State.Homing)
	var IsGrounded: bool = bool(Player.Flag.grounded) if Player.get("Flag") != null else true
	if (IsHomingNow or (not IsGrounded and not IsBoostingNow)) and Player.has_method("Rebound"):
		Player.Rebound()

static func Collectmeshes(Root: Node) -> Array[MeshInstance3D]:
	var Result: Array[MeshInstance3D] = []
	if Root == null or not is_instance_valid(Root):
		return Result
	for Child in Root.find_children("*", "MeshInstance3D", true, false):
		var Mi := Child as MeshInstance3D
		if Mi != null:
			Result.append(Mi)
	return Result

static func Showmeshes(Meshes: Array[MeshInstance3D], IsVisible: bool) -> void:
	for Mi in Meshes:
		if is_instance_valid(Mi):
			Mi.visible = IsVisible

static func Unrevive(Meshes: Array[MeshInstance3D]) -> void:
	for Mi in Meshes:
		if is_instance_valid(Mi):
			Mi.material_overlay = null

static func Revivefx(Host: Node, Meshes: Array[MeshInstance3D], Gen: int, GetGen: Callable) -> void:
	Unrevive(Meshes)
	if Host == null or not is_instance_valid(Host) or not Host.is_inside_tree():
		return
	var Mat := StandardMaterial3D.new()
	Mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	Mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	Mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	Mat.no_depth_test = false
	Mat.albedo_color = Color(0.55, 0.92, 1.0, 0.85)
	for Mi in Meshes:
		if is_instance_valid(Mi):
			Mi.material_overlay = Mat
	var Tw := Host.create_tween()
	Tw.tween_property(Mat, "albedo_color:a", 0.0, 3.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Tw.tween_callback(func():
		if not GetGen.is_valid() or int(GetGen.call()) == Gen:
			Unrevive(Meshes)
	)

static func Sfx3d(Anchor: Node, WorldPos: Vector3, Stream: AudioStream, VolumeDb: float = 0.0, PitchMin: float = 0.94, PitchMax: float = 1.06) -> float:
	if Anchor == null or not is_instance_valid(Anchor) or not Anchor.is_inside_tree() or Stream == null:
		return 0.0
	var TreeRef := Anchor.get_tree()
	var ParentNode: Node = TreeRef.current_scene if (TreeRef != null and TreeRef.current_scene != null) else Anchor.get_parent()
	if ParentNode == null:
		ParentNode = Anchor
	var Asp := AudioStreamPlayer3D.new()
	Asp.stream = Stream
	Asp.volume_db = VolumeDb
	Asp.pitch_scale = randf_range(PitchMin, PitchMax)
	Asp.unit_size = 8.0
	Asp.max_distance = 75.0
	Asp.bus = &"Master"
	if TreeRef != null:
		var Pl := TreeRef.get_first_node_in_group("Player")
		if Pl != null and Pl.get("Flag") != null and bool(Pl.Flag.get("underwater", false)):
			Asp.bus = &"Underwater"
	ParentNode.add_child(Asp)
	Asp.global_position = WorldPos
	Asp.finished.connect(func():
		if is_instance_valid(Asp):
			Asp.queue_free()
	)
	Asp.play()
	return Stream.get_length()

static func Explcache() -> Dictionary:
	if not ExplosionCache.is_empty():
		return ExplosionCache
	var TexFire := load("res://assets/textures/effects/Efexplosionfire.png") as Texture2D
	var TexSmoke := load("res://assets/textures/effects/Efsmokeplume.png") as Texture2D
	var TexRing := load("res://assets/textures/effects/Efshockwavering.png") as Texture2D
	var TexFlash := load("res://assets/textures/effects/Efhitflash.png") as Texture2D
	var TexSpark := load("res://assets/textures/effects/Efsparkstreak.png") as Texture2D
	var ShDust := load("res://assets/shaders/Vfxsoftdust.gdshader") as Shader

	var MatFire := StandardMaterial3D.new()
	MatFire.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	MatFire.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MatFire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	MatFire.vertex_color_use_as_albedo = true
	MatFire.albedo_color = Color(2.4, 1.35, 0.35, 1.0)
	MatFire.albedo_texture = TexFire
	MatFire.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	MatFire.billboard_keep_scale = true
	MatFire.proximity_fade_enabled = true
	MatFire.proximity_fade_distance = 0.55
	var MeshFire := QuadMesh.new()
	MeshFire.material = MatFire
	MeshFire.size = Vector2(1.95, 1.95)
	var CurveFire := Curve.new()
	CurveFire.add_point(Vector2(0.0, 0.35))
	CurveFire.add_point(Vector2(0.28, 1.55))
	CurveFire.add_point(Vector2(1.0, 0.0))
	var GradFire := Gradient.new()
	GradFire.set_offsets(PackedFloat32Array([0.0, 0.25, 0.68, 1.0]))
	GradFire.set_colors(PackedColorArray([Color(2.6, 2.0, 0.7, 1.0), Color(2.0, 0.95, 0.18, 0.95), Color(1.3, 0.32, 0.04, 0.55), Color(0.7, 0.08, 0.0, 0.0)]))

	var MatCore := StandardMaterial3D.new()
	MatCore.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	MatCore.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MatCore.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	MatCore.vertex_color_use_as_albedo = true
	MatCore.albedo_color = Color(3.2, 2.6, 1.4, 1.0)
	MatCore.albedo_texture = TexFlash
	MatCore.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	MatCore.billboard_keep_scale = true
	var MeshCore := QuadMesh.new()
	MeshCore.material = MatCore
	MeshCore.size = Vector2(1.75, 1.75)

	var MatSmoke := ShaderMaterial.new()
	MatSmoke.shader = ShDust
	MatSmoke.set_shader_parameter("albedo_tex", TexSmoke)
	MatSmoke.set_shader_parameter("top_tint", Color(0.92, 0.88, 0.84, 1.0))
	MatSmoke.set_shader_parameter("bottom_tint", Color(0.42, 0.44, 0.48, 1.0))
	MatSmoke.set_shader_parameter("proximity_fade", 0.75)
	MatSmoke.set_shader_parameter("erosion_softness", 0.44)
	MatSmoke.set_shader_parameter("alpha_boost", 1.05)
	var MeshSmoke := QuadMesh.new()
	MeshSmoke.material = MatSmoke
	MeshSmoke.size = Vector2(2.75, 2.75)
	var CurveSmoke := Curve.new()
	CurveSmoke.add_point(Vector2(0.0, 0.45))
	CurveSmoke.add_point(Vector2(0.35, 1.35))
	CurveSmoke.add_point(Vector2(1.0, 2.55))
	var GradSmoke := Gradient.new()
	GradSmoke.set_offsets(PackedFloat32Array([0.0, 0.12, 0.48, 1.0]))
	GradSmoke.set_colors(PackedColorArray([Color(1.0, 0.78, 0.55, 0.0), Color(0.68, 0.62, 0.58, 0.78), Color(0.46, 0.47, 0.5, 0.45), Color(0.32, 0.34, 0.38, 0.0)]))

	var MatRing := StandardMaterial3D.new()
	MatRing.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	MatRing.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MatRing.cull_mode = BaseMaterial3D.CULL_DISABLED
	MatRing.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	MatRing.vertex_color_use_as_albedo = true
	MatRing.albedo_color = Color(2.2, 1.65, 0.55, 1.0)
	MatRing.albedo_texture = TexRing
	MatRing.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	MatRing.billboard_keep_scale = true
	var MeshRing := QuadMesh.new()
	MeshRing.material = MatRing
	MeshRing.size = Vector2(4.2, 4.2)

	var MatWave := StandardMaterial3D.new()
	MatWave.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	MatWave.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MatWave.cull_mode = BaseMaterial3D.CULL_DISABLED
	MatWave.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	MatWave.vertex_color_use_as_albedo = true
	MatWave.albedo_color = Color(1.9, 1.35, 0.45, 0.9)
	MatWave.albedo_texture = TexRing
	var MeshWave := PlaneMesh.new()
	MeshWave.material = MatWave
	MeshWave.size = Vector2(5.2, 5.2)

	var CurveRing := Curve.new()
	CurveRing.add_point(Vector2(0.0, 0.22))
	CurveRing.add_point(Vector2(0.42, 1.35))
	CurveRing.add_point(Vector2(1.0, 2.35))
	var GradRing := Gradient.new()
	GradRing.set_offsets(PackedFloat32Array([0.0, 0.35, 1.0]))
	GradRing.set_colors(PackedColorArray([Color(2.2, 1.75, 0.65, 1.0), Color(1.5, 0.78, 0.18, 0.68), Color(1.0, 0.25, 0.0, 0.0)]))

	var MatFlash := StandardMaterial3D.new()
	MatFlash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	MatFlash.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MatFlash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	MatFlash.vertex_color_use_as_albedo = true
	MatFlash.albedo_color = Color(3.0, 2.5, 1.4, 1.0)
	MatFlash.albedo_texture = TexFlash
	MatFlash.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	MatFlash.billboard_keep_scale = true
	var MeshFlash := QuadMesh.new()
	MeshFlash.material = MatFlash
	MeshFlash.size = Vector2(3.8, 3.8)
	var GradFlash := Gradient.new()
	GradFlash.set_offsets(PackedFloat32Array([0.0, 0.22, 1.0]))
	GradFlash.set_colors(PackedColorArray([Color(3.2, 2.8, 1.6, 1.0), Color(1.8, 1.05, 0.45, 0.8), Color(1.0, 0.4, 0.05, 0.0)]))

	var MatSpark := StandardMaterial3D.new()
	MatSpark.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	MatSpark.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	MatSpark.cull_mode = BaseMaterial3D.CULL_DISABLED
	MatSpark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	MatSpark.vertex_color_use_as_albedo = true
	MatSpark.albedo_color = Color(3.0, 2.0, 0.65, 1.0)
	MatSpark.albedo_texture = TexSpark
	var MeshSpark := QuadMesh.new()
	MeshSpark.material = MatSpark
	MeshSpark.size = Vector2(0.16, 1.35)
	var CurveSpark := Curve.new()
	CurveSpark.add_point(Vector2(0.0, 1.0))
	CurveSpark.add_point(Vector2(0.6, 0.72))
	CurveSpark.add_point(Vector2(1.0, 0.0))
	var GradSpark := Gradient.new()
	GradSpark.set_offsets(PackedFloat32Array([0.0, 0.35, 0.75, 1.0]))
	GradSpark.set_colors(PackedColorArray([Color(1.0, 0.98, 0.85, 1.0), Color(1.0, 0.72, 0.2, 1.0), Color(1.0, 0.32, 0.04, 0.7), Color(0.8, 0.1, 0.0, 0.0)]))

	ExplosionCache = {
		"mesh_fire": MeshFire, "curve_fire": CurveFire, "grad_fire": GradFire,
		"mesh_core": MeshCore,
		"mesh_smoke": MeshSmoke, "curve_smoke": CurveSmoke, "grad_smoke": GradSmoke,
		"mesh_ring": MeshRing, "mesh_wave": MeshWave, "curve_ring": CurveRing, "grad_ring": GradRing,
		"mesh_flash": MeshFlash, "grad_flash": GradFlash,
		"mesh_spark": MeshSpark, "curve_spark": CurveSpark, "grad_spark": GradSpark,
	}
	return ExplosionCache

static func Warmupfx(Host: Node) -> Node3D:
	if Host == null or not is_instance_valid(Host) or DisplayServer.get_name() == "headless":
		return null
	var Existing := Host.get_node_or_null("EnemyFxWarmup") as Node3D
	if Existing != null:
		return Existing
	var Cache: Dictionary = Explcache()
	var Root := Node3D.new()
	Root.name = "EnemyFxWarmup"
	Root.visible = false
	Host.add_child(Root)
	for Key in ["mesh_fire", "mesh_core", "mesh_smoke", "mesh_ring", "mesh_wave", "mesh_flash", "mesh_spark"]:
		var Mi := MeshInstance3D.new()
		Mi.mesh = Cache.get(Key)
		Mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Mi.scale = Vector3(0.0005, 0.0005, 0.0005)
		Mi.visible = false
		Root.add_child(Mi)
	var RevMesh := MeshInstance3D.new()
	RevMesh.mesh = SphereMesh.new()
	var RevMat := StandardMaterial3D.new()
	RevMat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	RevMat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	RevMat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	RevMesh.material_overlay = RevMat
	RevMesh.scale = Vector3(0.0005, 0.0005, 0.0005)
	RevMesh.visible = false
	Root.add_child(RevMesh)
	return Root

static func Blast(Anchor: Node, WorldPos: Vector3, ScaleMul: float = 1.0) -> void:
	if Anchor == null or not is_instance_valid(Anchor) or not Anchor.is_inside_tree():
		return
	var TreeRef := Anchor.get_tree()
	var ParentNode: Node = TreeRef.current_scene if (TreeRef != null and TreeRef.current_scene != null) else Anchor.get_parent()
	if ParentNode == null:
		return
	var Cache: Dictionary = Explcache()
	var Holder := Node3D.new()
	Holder.name = "EnemyExplosionFx"
	Holder.scale = Vector3.ONE * ScaleMul
	ParentNode.add_child(Holder)
	Holder.global_position = WorldPos

	var FlashLight := OmniLight3D.new()
	FlashLight.light_color = Color(1.0, 0.68, 0.25, 1.0)
	FlashLight.light_energy = 16.0 * ScaleMul
	FlashLight.omni_range = 18.0 * ScaleMul
	FlashLight.omni_attenuation = 1.4
	Holder.add_child(FlashLight)
	if TreeRef != null:
		var LightTween := Holder.create_tween()
		LightTween.tween_property(FlashLight, "light_energy", 0.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	var Fire := CPUParticles3D.new()
	Fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Fire.one_shot = true
	Fire.amount = 26
	Fire.lifetime = 0.62
	Fire.explosiveness = 0.94
	Fire.randomness = 0.28
	Fire.mesh = Cache["mesh_fire"]
	Fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	Fire.emission_sphere_radius = 0.55
	Fire.direction = Vector3.UP
	Fire.spread = 180.0
	Fire.gravity = Vector3(0.0, 3.5, 0.0)
	Fire.initial_velocity_min = 3.8
	Fire.initial_velocity_max = 9.2
	Fire.angular_velocity_min = -160.0
	Fire.angular_velocity_max = 160.0
	Fire.damping_min = 2.6
	Fire.damping_max = 5.2
	Fire.scale_amount_min = 0.85
	Fire.scale_amount_max = 1.65
	Fire.scale_amount_curve = Cache["curve_fire"]
	Fire.color_ramp = Cache["grad_fire"]
	Holder.add_child(Fire)

	var Core := CPUParticles3D.new()
	Core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Core.one_shot = true
	Core.amount = 10
	Core.lifetime = 0.34
	Core.explosiveness = 0.98
	Core.mesh = Cache["mesh_core"]
	Core.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	Core.emission_sphere_radius = 0.3
	Core.direction = Vector3.UP
	Core.spread = 180.0
	Core.gravity = Vector3.ZERO
	Core.initial_velocity_min = 1.5
	Core.initial_velocity_max = 4.2
	Core.scale_amount_min = 0.9
	Core.scale_amount_max = 1.5
	Core.scale_amount_curve = Cache["curve_fire"]
	Core.color_ramp = Cache["grad_flash"]
	Holder.add_child(Core)

	var Smoke := CPUParticles3D.new()
	Smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Smoke.one_shot = true
	Smoke.amount = 18
	Smoke.lifetime = 1.45
	Smoke.explosiveness = 0.78
	Smoke.randomness = 0.32
	Smoke.mesh = Cache["mesh_smoke"]
	Smoke.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	Smoke.emission_sphere_radius = 0.85
	Smoke.direction = Vector3.UP
	Smoke.spread = 72.0
	Smoke.gravity = Vector3(0.0, 1.4, 0.0)
	Smoke.initial_velocity_min = 1.6
	Smoke.initial_velocity_max = 4.5
	Smoke.angular_velocity_min = -90.0
	Smoke.angular_velocity_max = 90.0
	Smoke.damping_min = 1.4
	Smoke.damping_max = 2.8
	Smoke.angle_min = -180.0
	Smoke.angle_max = 180.0
	Smoke.scale_amount_min = 1.15
	Smoke.scale_amount_max = 2.45
	Smoke.scale_amount_curve = Cache["curve_smoke"]
	Smoke.color_ramp = Cache["grad_smoke"]
	Holder.add_child(Smoke)

	var RingFx := CPUParticles3D.new()
	RingFx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RingFx.one_shot = true
	RingFx.amount = 1
	RingFx.lifetime = 0.38
	RingFx.explosiveness = 1.0
	RingFx.mesh = Cache["mesh_ring"]
	RingFx.spread = 0.0
	RingFx.gravity = Vector3.ZERO
	RingFx.scale_amount_curve = Cache["curve_ring"]
	RingFx.color_ramp = Cache["grad_ring"]
	Holder.add_child(RingFx)

	var GroundWave := CPUParticles3D.new()
	GroundWave.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	GroundWave.one_shot = true
	GroundWave.amount = 1
	GroundWave.lifetime = 0.42
	GroundWave.explosiveness = 1.0
	GroundWave.mesh = Cache["mesh_wave"]
	GroundWave.spread = 0.0
	GroundWave.gravity = Vector3.ZERO
	GroundWave.scale_amount_curve = Cache["curve_ring"]
	GroundWave.color_ramp = Cache["grad_ring"]
	Holder.add_child(GroundWave)

	var Sparks := CPUParticles3D.new()
	Sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Sparks.one_shot = true
	Sparks.amount = 28
	Sparks.lifetime = 0.65
	Sparks.explosiveness = 0.96
	Sparks.randomness = 0.35
	Sparks.mesh = Cache["mesh_spark"]
	Sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	Sparks.emission_sphere_radius = 0.45
	Sparks.particle_flag_align_y = true
	Sparks.direction = Vector3(0.0, 0.7, 0.0)
	Sparks.spread = 180.0
	Sparks.gravity = Vector3(0.0, -28.0, 0.0)
	Sparks.initial_velocity_min = 12.0
	Sparks.initial_velocity_max = 26.0
	Sparks.scale_amount_min = 0.75
	Sparks.scale_amount_max = 1.45
	Sparks.scale_amount_curve = Cache["curve_spark"]
	Sparks.color_ramp = Cache["grad_spark"]
	Holder.add_child(Sparks)

	var FlashFx := CPUParticles3D.new()
	FlashFx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	FlashFx.one_shot = true
	FlashFx.amount = 1
	FlashFx.lifetime = 0.18
	FlashFx.explosiveness = 1.0
	FlashFx.mesh = Cache["mesh_flash"]
	FlashFx.spread = 0.0
	FlashFx.gravity = Vector3.ZERO
	FlashFx.scale_amount_min = 1.15
	FlashFx.scale_amount_max = 1.45
	FlashFx.color_ramp = Cache["grad_flash"]
	Holder.add_child(FlashFx)

	for P in [Fire, Core, Smoke, RingFx, GroundWave, Sparks, FlashFx]:
		P.emitting = true

	if TreeRef != null:
		TreeRef.create_timer(1.65).timeout.connect(func():
			if is_instance_valid(Holder):
				Holder.queue_free()
		)

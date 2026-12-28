class_name Supersonicsystem
extends RefCounted

const SUPERRINGREQUIREMENT: int = 50
const SUPERRINGDRAINSEC: float = 1.0
const STARTDURATION: float = 0.35
const GATHERDURATION: float = 1.35
const TOTALTRANSFORMDURATION: float = 1.73
const SUPERTRANSFORMFXSCENE: PackedScene = preload("res://scenes/effects/Transform.tscn")

var Player: Node = null
var Fx: Node3D = null
var CutsceneCam: Camera3D = null
var PrevCam: Camera3D = null
var FlashLayer: CanvasLayer = null
var FlashRect: ColorRect = null
var CamBaseYaw: float = 0.0
var CamReturning: bool = false
var CamReturnTimer: float = 0.0
const CAMRETURNDUR: float = 0.48
var CamReturnStartXf: Transform3D = Transform3D.IDENTITY
var CamReturnStartFov: float = 56.0

var TransformTimer: float = 0.0
var BurstDone: bool = false
var DrainAccum: float = 0.0
var StartPos: Vector3 = Vector3.ZERO


func _init(PlayerNode: Node) -> void:
	Player = PlayerNode


func Prewarmfx(LocalPlayer: Node) -> Node3D:
	return Ensurefx(LocalPlayer)


func Fxwarmupnodes(LocalPlayer: Node) -> Array:
	var LocalFx := Ensurefx(LocalPlayer)
	if LocalFx:
		return LocalFx.Warmupnodes()
	return []


func Ensurefx(LocalPlayer: Node) -> Node3D:
	if Fx != null and is_instance_valid(Fx):
		return Fx
	if LocalPlayer == null or LocalPlayer.get("Visual") == null:
		return null
	var Vis: Node3D = LocalPlayer.Visual
	var Existing := Vis.get_node_or_null("SuperTransformFX") as Node3D
	if Existing:
		Fx = Existing
		return Fx
	Fx = SUPERTRANSFORMFXSCENE.instantiate() as Node3D
	if Fx:
		Fx.name = "SuperTransformFX"
		Vis.add_child(Fx)
	return Fx


func Cantransform(LocalPlayer: Node) -> bool:
	if LocalPlayer == null:
		return false
	if not LocalPlayer.Capable(&"CanSuperTransform"):
		return false
	if LocalPlayer.IsSuperSonic or LocalPlayer.IsTransformingSuper:
		return false
	if LocalPlayer.Rings < SUPERRINGREQUIREMENT:
		return false
	if LocalPlayer.DeathFreeze or LocalPlayer.IsFatalHurt:
		return false
	if LocalPlayer.State in [Constants.State.Dead, Constants.State.Hurt, Constants.State.Drown, Constants.State.Pulley, Constants.State.Transform]:
		return false
	return true


func Starttransform(LocalPlayer: Node) -> void:
	if LocalPlayer == null:
		return
	LocalPlayer.IsTransformingSuper = true
	TransformTimer = 0.0
	BurstDone = false
	DrainAccum = 0.0

	LocalPlayer.State = Constants.State.Transform
	LocalPlayer.Disengage()
	LocalPlayer.Uncurl()
	LocalPlayer.Spd = Vector3.ZERO
	LocalPlayer.Gspd = Vector3.ZERO
	LocalPlayer.Flag.grounded = false

	StartPos = LocalPlayer.Pos

	var UpDir: Vector3 = -LocalPlayer.Gravity.normalized()
	if UpDir.length_squared() < 0.001:
		UpDir = Vector3.UP
	var CurUp: Vector3 = LocalPlayer.Upvec()
	if CurUp.dot(UpDir) < 0.999:
		LocalPlayer.Setangle(Cframehelpers.Fromtorotation(CurUp, UpDir) * LocalPlayer.Ang)

	if LocalPlayer.AnimPlayer and LocalPlayer.AnimPlayer.has_animation("TransformStart"):
		LocalPlayer.AnimName = "TransformStart"
	else:
		LocalPlayer.AnimName = "TransformLoop"
	LocalPlayer.ResetAnim = true

	var LocalFx := Ensurefx(LocalPlayer)
	if LocalFx:
		LocalFx.Startgather(GATHERDURATION)

	Startcam(LocalPlayer)
	Soundmanager.Sound(LocalPlayer, "TransformVoice" if LocalPlayer.CharacterId == "sonic" else "TransformSFX")


func Detransform(LocalPlayer: Node) -> void:
	if LocalPlayer == null or not LocalPlayer.IsSuperSonic:
		return
	Stopcam(LocalPlayer)
	DrainAccum = 0.0
	var LocalFx := Ensurefx(LocalPlayer)
	if LocalFx:
		LocalFx.Hideemeralds()
	LocalPlayer.Setsupersonicform(false)
	if LocalPlayer.CharacterId == "super_sonic":
		LocalPlayer.CharacterId = "sonic"
		if LocalPlayer.Gm != null:
			LocalPlayer.Gm.Selectchar("sonic")
	LocalPlayer.Findhud()
	if LocalPlayer.Hud != null:
		LocalPlayer.Hud.Characterchange(LocalPlayer.CharacterId, false)


func Startcam(LocalPlayer: Node) -> void:
	if LocalPlayer == null or not LocalPlayer.is_inside_tree():
		return
	Stopcam(LocalPlayer)
	var Fwd: Vector3 = LocalPlayer.Heading() if LocalPlayer.has_method("Heading") else -LocalPlayer.global_basis.z
	Fwd.y = 0.0
	if Fwd.length_squared() < 0.001:
		Fwd = Vector3.FORWARD
	Fwd = Fwd.normalized()
	CamBaseYaw = atan2(Fwd.x, Fwd.z)
	PrevCam = LocalPlayer.get_viewport().get_camera_3d()
	CutsceneCam = Camera3D.new()
	CutsceneCam.name = "SuperTransformCam"
	CutsceneCam.fov = 52.0
	CutsceneCam.near = 0.1
	CutsceneCam.far = 2500.0
	LocalPlayer.get_tree().current_scene.add_child(CutsceneCam)
	CutsceneCam.make_current()
	Updatecam(LocalPlayer, 0.0)


func Updatecam(LocalPlayer: Node, U: float) -> void:
	if CutsceneCam == null or not is_instance_valid(CutsceneCam) or LocalPlayer == null:
		return
	var OrbitYaw: float = CamBaseYaw + lerpf(-0.65, 0.35, U)
	var Dist: float = lerpf(5.8, 3.6, clampf(U / 0.78, 0.0, 1.0))
	if BurstDone:
		Dist = lerpf(3.6, 5.2, clampf((U - 0.78) / 0.22, 0.0, 1.0))
	var Height: float = lerpf(0.75, 1.85, clampf(U, 0.0, 1.0))
	var Target: Vector3 = LocalPlayer.Pos + Vector3(0.0, 1.25, 0.0)
	var Offset := Vector3(sin(OrbitYaw) * Dist, Height, cos(OrbitYaw) * Dist)
	CutsceneCam.global_position = Target + Offset
	CutsceneCam.look_at(Target, Vector3.UP)
	CutsceneCam.fov = lerpf(52.0, 64.0, clampf(U, 0.0, 1.0)) if not BurstDone else lerpf(64.0, 56.0, clampf((U - 0.78) / 0.22, 0.0, 1.0))


func Flash(LocalPlayer: Node) -> void:
	if LocalPlayer == null or not LocalPlayer.is_inside_tree():
		return
	if FlashLayer != null and is_instance_valid(FlashLayer):
		FlashLayer.queue_free()
	FlashLayer = CanvasLayer.new()
	FlashLayer.layer = 95
	FlashRect = ColorRect.new()
	FlashRect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	FlashRect.color = Color(1.0, 0.98, 0.88, 0.95)
	FlashRect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FlashLayer.add_child(FlashRect)
	LocalPlayer.get_tree().root.add_child(FlashLayer)
	var Tw := FlashLayer.create_tween()
	Tw.tween_property(FlashRect, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Tw.tween_callback(func():
		if FlashLayer != null and is_instance_valid(FlashLayer):
			FlashLayer.queue_free()
		FlashLayer = null
		FlashRect = null
	)


func Clearflash() -> void:
	if FlashLayer != null and is_instance_valid(FlashLayer):
		FlashLayer.queue_free()
	FlashLayer = null
	FlashRect = null


func Stopcam(LocalPlayer: Node, Smooth: bool = false) -> void:
	if Smooth and CutsceneCam != null and is_instance_valid(CutsceneCam):
		var TargetCam: Camera3D = PrevCam if (PrevCam != null and is_instance_valid(PrevCam)) else (LocalPlayer.get("CameraNode") if LocalPlayer != null else null)
		if TargetCam != null and is_instance_valid(TargetCam):
			CamReturning = true
			CamReturnTimer = 0.0
			CamReturnStartXf = CutsceneCam.global_transform
			CamReturnStartFov = CutsceneCam.fov
			return
	Clearflash()
	TransformTimer = 0.0
	BurstDone = false
	DrainAccum = 0.0
	CamReturning = false
	CamReturnTimer = 0.0
	if CutsceneCam != null and is_instance_valid(CutsceneCam):
		CutsceneCam.queue_free()
	CutsceneCam = null
	if PrevCam != null and is_instance_valid(PrevCam):
		PrevCam.make_current()
	elif LocalPlayer != null and LocalPlayer.get("CameraNode") != null and is_instance_valid(LocalPlayer.CameraNode):
		LocalPlayer.CameraNode.make_current()
	PrevCam = null


func Updatecamreturn(LocalPlayer: Node, Dt: float) -> void:
	if not CamReturning:
		return
	if CutsceneCam == null or not is_instance_valid(CutsceneCam):
		CamReturning = false
		return
	var TargetCam: Camera3D = PrevCam if (PrevCam != null and is_instance_valid(PrevCam)) else (LocalPlayer.get("CameraNode") if LocalPlayer != null else null)
	if TargetCam == null or not is_instance_valid(TargetCam):
		Stopcam(LocalPlayer, false)
		return
	CamReturnTimer += Dt
	# Cubic ease-out back to live gameplay camera so detransform/finish never hard-cuts
	var T: float = clampf(CamReturnTimer / CAMRETURNDUR, 0.0, 1.0)
	var Ease: float = 1.0 - pow(1.0 - T, 3.0)
	CutsceneCam.global_transform = CamReturnStartXf.interpolate_with(TargetCam.global_transform, Ease)
	CutsceneCam.fov = lerpf(CamReturnStartFov, TargetCam.fov, Ease)
	if T >= 1.0:
		Stopcam(LocalPlayer, false)


func Updatephysics(LocalPlayer: Node, Dt: float) -> void:
	if LocalPlayer == null:
		return

	Updatecamreturn(LocalPlayer, Dt)

	if LocalPlayer.IsTransformingSuper:
		TransformTimer += Dt
		var UpDir: Vector3 = -LocalPlayer.Gravity.normalized()
		if UpDir.length_squared() < 0.001:
			UpDir = Vector3.UP
		var GatherU := clampf(TransformTimer / GATHERDURATION, 0.0, 1.0)
		var Lift := 1.35 * (1.0 - pow(1.0 - GatherU, 3.0))
		LocalPlayer.Pos = StartPos + UpDir * Lift
		LocalPlayer.Spd = Vector3.ZERO
		LocalPlayer.Gspd = Vector3.ZERO
		LocalPlayer.Flag.grounded = false
		Playermovement.Aligntogravity(LocalPlayer)

		var EndDur: float = TOTALTRANSFORMDURATION
		if LocalPlayer.AnimPlayer and LocalPlayer.AnimPlayer.has_animation("TransformEnd"):
			EndDur = GATHERDURATION + LocalPlayer.AnimPlayer.get_animation("TransformEnd").length + 0.02
		if not BurstDone:
			if TransformTimer < STARTDURATION and LocalPlayer.AnimPlayer and LocalPlayer.AnimPlayer.has_animation("TransformStart"):
				LocalPlayer.AnimName = "TransformStart"
			elif LocalPlayer.AnimName != "TransformLoop":
				LocalPlayer.AnimName = "TransformLoop"
				LocalPlayer.ResetAnim = true
			if TransformTimer >= GATHERDURATION:
				BurstDone = true
				Soundmanager.Sound(LocalPlayer, "TransformSFX")
				Flash(LocalPlayer)
				var LocalFx := Ensurefx(LocalPlayer)
				if LocalFx:
					LocalFx.Triggerburst()
				LocalPlayer.Setsupersonicform(true)
				LocalPlayer.AnimName = "TransformEnd"
				LocalPlayer.ResetAnim = true
		elif TransformTimer >= EndDur:
			Stopcam(LocalPlayer, true)
			LocalPlayer.IsTransformingSuper = false
			LocalPlayer.State = Constants.State.Airborne
			LocalPlayer.Spd = Vector3.ZERO
			LocalPlayer.AnimName = "Fall"
			LocalPlayer.ResetAnim = true
		if not CamReturning:
			Updatecam(LocalPlayer, clampf(TransformTimer / maxf(EndDur, 0.01), 0.0, 1.0))
	elif LocalPlayer.IsSuperSonic:
		if LocalPlayer.AppInput.get("button_press", {}).get("super_transform", false) and not (LocalPlayer.State in [Constants.State.Dead, Constants.State.Drown, Constants.State.Transform]) and not LocalPlayer.DeathFreeze:
			Detransform(LocalPlayer)
			return
		if LocalPlayer.State != Constants.State.Dead and not LocalPlayer.DeathFreeze:
			if LocalPlayer.CharacterId == "tails":
				Magnetrings(LocalPlayer, Dt)
			DrainAccum += Dt
			while DrainAccum >= SUPERRINGDRAINSEC:
				DrainAccum -= SUPERRINGDRAINSEC
				LocalPlayer.Rings = maxi(LocalPlayer.Rings - 1, 0)
				LocalPlayer.Findhud()
				if LocalPlayer.Hud:
					if LocalPlayer.Rings <= 10:
						LocalPlayer.Hud.Flashringtext(LocalPlayer.Rings)
					else:
						LocalPlayer.Hud.Ringchange(LocalPlayer.Rings)
				if LocalPlayer.Rings <= 0:
					Detransform(LocalPlayer)
					break
	else:
		if LocalPlayer.AppInput.get("button_press", {}).get("super_transform", false) and Cantransform(LocalPlayer):
			Starttransform(LocalPlayer)


func Magnetrings(LocalPlayer: Node, Dt: float) -> void:
	if not LocalPlayer.is_inside_tree():
		return
	var PullPos: Vector3 = LocalPlayer.global_position + Vector3(0.0, 1.0, 0.0)
	# Only pull actual collectible Ring nodes; GoalRing/DashRing also contain "Ring" in their name
	for NodeCur in LocalPlayer.get_tree().get_nodes_in_group("DSE_Object"):
		if NodeCur == null or not is_instance_valid(NodeCur):
			continue
		if not (NodeCur is Ring):
			continue
		if NodeCur.get("Collected") == true:
			continue
		if not NodeCur.visible:
			continue
		var Dist: float = NodeCur.global_position.distance_to(PullPos)
		if Dist > 0.1 and Dist <= 22.0:
			NodeCur.global_position = NodeCur.global_position.move_toward(PullPos, 56.0 * Dt)
			if Dist <= 2.2:
				NodeCur.Touch(LocalPlayer)

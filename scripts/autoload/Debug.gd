extends Node

var DebugEnabled: bool = false
var Canvas: CanvasLayer = null
var PrivLabel: Label = null
var RayMesh: ImmediateMesh = null
var RayMeshInstance: MeshInstance3D = null
var RayMat: StandardMaterial3D = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -1000
	process_priority = 1000

	Canvas = CanvasLayer.new()
	Canvas.name = "DebugCanvas"
	Canvas.layer = 120
	Canvas.visible = false
	add_child(Canvas)

	PrivLabel = Label.new()
	PrivLabel.name = "DebugLabel"
	PrivLabel.anchor_left = 1.0
	PrivLabel.anchor_top = 1.0
	PrivLabel.anchor_right = 1.0
	PrivLabel.anchor_bottom = 1.0
	PrivLabel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	PrivLabel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	PrivLabel.offset_left = -8.0
	PrivLabel.offset_bottom = -8.0
	PrivLabel.offset_right = -8.0
	PrivLabel.offset_top = -8.0
	PrivLabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	PrivLabel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	PrivLabel.add_theme_font_size_override("font_size", 14)
	PrivLabel.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
	PrivLabel.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
	PrivLabel.add_theme_constant_override("outline_size", 2)
	Canvas.add_child(PrivLabel)

	RayMesh = ImmediateMesh.new()
	RayMat = StandardMaterial3D.new()
	RayMat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	RayMat.vertex_color_use_as_albedo = true
	RayMat.no_depth_test = true
	RayMat.render_priority = 127
	RayMat.cull_mode = BaseMaterial3D.CULL_DISABLED

	RayMeshInstance = MeshInstance3D.new()
	RayMeshInstance.name = "DebugRayMesh"
	RayMeshInstance.mesh = RayMesh
	RayMeshInstance.material_override = RayMat
	RayMeshInstance.top_level = true
	RayMeshInstance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RayMeshInstance.extra_cull_margin = 16384.0
	RayMeshInstance.visible = false
	add_child(RayMeshInstance)

func Setdebugenabled(Enabled: bool) -> void:
	DebugEnabled = Enabled
	Collisionhelpers.DebugRecord = Enabled
	if Canvas:
		Canvas.visible = Enabled
	if RayMeshInstance:
		RayMeshInstance.visible = Enabled
	if not Enabled:
		Collisionhelpers.Cleardebugrays()
		if RayMesh:
			RayMesh.clear_surfaces()

func _unhandled_input(Event: InputEvent) -> void:
	if Event is InputEventKey and Event.pressed and not Event.echo and (Event.keycode == KEY_L or Event.physical_keycode == KEY_L):
		Setdebugenabled(not DebugEnabled)
		var Vp := get_viewport()
		if Vp:
			Vp.set_input_as_handled()

func _physics_process(_Delta: float) -> void:
	if DebugEnabled:
		Collisionhelpers.Beginphysicsframe()

func _process(Delta: float) -> void:
	if not DebugEnabled:
		return

	var Player = Findactiveplayer()
	var PhysRays: Array[Dictionary] = Collisionhelpers.DebugRays if Collisionhelpers.DebugRays.size() > 0 else Collisionhelpers.LastFrameRays
	var RenderRays: Array[Dictionary] = Collisionhelpers.DebugRenderRays

	var HitCount: int = Drawrays(PhysRays, RenderRays, Player)
	var TotalRays: int = PhysRays.size() + RenderRays.size()
	Collisionhelpers.DebugRenderRays.clear()

	var Fps: int = int(Engine.get_frames_per_second())
	var FrameMs: float = Delta * 1000.0
	var MemMb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	var ObjCount: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var DrawCalls: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var SceneTreeRef := get_tree()
	var SceneName: String = str(SceneTreeRef.current_scene.name) if (SceneTreeRef and SceneTreeRef.current_scene) else "none"

	var Lines: Array[String] = []
	Lines.append("FPS: %d (%.1f ms)" % [Fps, FrameMs])
	Lines.append("MEM: %.1f MB | OBJ: %d | DC: %d" % [MemMb, ObjCount, DrawCalls])
	Lines.append("SCENE: %s" % SceneName)

	if Player != null:
		var StateKeys: Array = Constants.State.keys()
		var StIdx: int = int(Player.State)
		var StName: String = str(StateKeys[StIdx]) if StIdx >= 0 and StIdx < StateKeys.size() else str(StIdx)
		var AnimName: String = str(Player.AnimName)
		var SpdScale: float = float(Player.AnimPlayer.speed_scale) if Player.AnimPlayer != null else 1.0
		var PPos: Vector3 = Player.Pos
		var PSpd: Vector3 = Player.Spd
		var GroundedStr: String = "true" if bool(Player.Flag.get("grounded", false)) else "false"
		var BallStr: String = "true" if bool(Player.Flag.get("ball_aura", false)) else "false"
		Lines.append("STATE: %s | ANIM: %s (%.2fx)" % [StName, AnimName, SpdScale])
		Lines.append("POS: %.2f, %.2f, %.2f" % [PPos.x, PPos.y, PPos.z])
		Lines.append("SPD: %.2f, %.2f, %.2f (|v|=%.2f)" % [PSpd.x, PSpd.y, PSpd.z, PSpd.length()])
		Lines.append("GND: %s | BALL: %s | DOTP: %.2f | RINGS: %d" % [GroundedStr, BallStr, float(Player.Dotp), int(Player.Rings)])
	else:
		Lines.append("PLAYER: none")

	Lines.append("RAYS: %d (hits: %d)" % [TotalRays, HitCount])
	if PrivLabel:
		PrivLabel.text = "\n".join(Lines)

func Findactiveplayer():
	var SceneTreeRef := get_tree()
	if SceneTreeRef == null:
		return null
	for LocalNode in SceneTreeRef.get_nodes_in_group("Player"):
		if is_instance_valid(LocalNode) and "State" in LocalNode and "Pos" in LocalNode:
			if "PreviewMode" in LocalNode and LocalNode.PreviewMode:
				continue
			return LocalNode
	return null

func Raycolor(Tag: String, Hit: bool) -> Color:
	match Tag:
		"floor":
			return Color(0.15, 1.0, 0.25) if Hit else Color(1.0, 0.55, 0.1)
		"wall", "attach":
			return Color(1.0, 0.2, 0.2) if Hit else Color(0.25, 0.55, 1.0)
		"ceil":
			return Color(1.0, 0.25, 0.95) if Hit else Color(0.65, 0.25, 0.95)
		"clip":
			return Color(1.0, 0.92, 0.2)
		"cam":
			return Color(0.65, 0.65, 0.65)
		"homing":
			return Color(0.55, 1.0, 0.25)
		_:
			return Color(0.15, 0.95, 1.0)

func Pushline(Verts: PackedVector3Array, Cols: PackedColorArray, A: Vector3, B: Vector3, Col: Color) -> void:
	if A.is_finite() and B.is_finite() and A.distance_squared_to(B) > 0.000001:
		Verts.append(A)
		Verts.append(B)
		Cols.append(Col)
		Cols.append(Col)

func Appendrays(Verts: PackedVector3Array, Cols: PackedColorArray, Rays: Array[Dictionary]) -> int:
	var Hits: int = 0
	for R in Rays:
		var From: Vector3 = R.get("from", Vector3.ZERO)
		var To: Vector3 = R.get("to", Vector3.ZERO)
		var Hit: bool = bool(R.get("hit", false))
		var HitPos: Vector3 = R.get("hit_pos", To)
		var HitNormal: Vector3 = R.get("hit_normal", Vector3.UP)
		var Tag: String = str(R.get("tag", ""))
		var MainCol: Color = Raycolor(Tag, Hit)
		if Hit:
			Hits += 1
			Pushline(Verts, Cols, From, HitPos, MainCol)
			Pushline(Verts, Cols, HitPos, To, Color(0.35, 0.2, 0.2))
			var S: float = 0.08
			Pushline(Verts, Cols, HitPos - Vector3(S, 0.0, 0.0), HitPos + Vector3(S, 0.0, 0.0), Color(1.0, 1.0, 1.0))
			Pushline(Verts, Cols, HitPos - Vector3(0.0, S, 0.0), HitPos + Vector3(0.0, S, 0.0), Color(1.0, 1.0, 1.0))
			Pushline(Verts, Cols, HitPos - Vector3(0.0, 0.0, S), HitPos + Vector3(0.0, 0.0, S), Color(1.0, 1.0, 1.0))
			if HitNormal.length_squared() > 0.0001:
				Pushline(Verts, Cols, HitPos, HitPos + HitNormal.normalized() * 0.55, Color(1.0, 1.0, 0.2))
		else:
			Pushline(Verts, Cols, From, To, MainCol)
	return Hits

func Drawrays(PhysRays: Array[Dictionary], RenderRays: Array[Dictionary], Player) -> int:
	var Verts := PackedVector3Array()
	var Cols := PackedColorArray()
	var HitCount: int = Appendrays(Verts, Cols, PhysRays)
	HitCount += Appendrays(Verts, Cols, RenderRays)

	if Player != null and Player.has_method("Middle"):
		var Mid: Vector3 = Player.Middle()
		var UpV: Vector3 = Player.Upvec()
		var LookV: Vector3 = Player.Heading()
		Pushline(Verts, Cols, Mid, Mid + UpV * 0.9, Color(0.2, 1.0, 0.2))
		Pushline(Verts, Cols, Mid, Mid + LookV * 0.9, Color(0.25, 0.65, 1.0))
		if Player.Spd.length() > 0.05:
			var VelW: Vector3 = Player.Worldvec(Player.Spd) * 0.6
			Pushline(Verts, Cols, Mid, Mid + VelW, Color(1.0, 0.55, 0.15))

	if RayMesh:
		RayMesh.clear_surfaces()
		if Verts.size() >= 2:
			RayMesh.surface_begin(Mesh.PRIMITIVE_LINES)
			for I in range(Verts.size()):
				RayMesh.surface_set_color(Cols[I])
				RayMesh.surface_add_vertex(Verts[I])
			RayMesh.surface_end()
	return HitCount

func _exit_tree() -> void:
	Collisionhelpers.DebugRecord = false
	Collisionhelpers.Cleardebugrays()

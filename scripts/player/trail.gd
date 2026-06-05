extends Node3D
class_name PlayerTrail

@export var trail_lifetime: float = 0.4
@export var trail_brightness: float = 0.3
@export var trail_alpha: float = 1.0
@export var trail_fade_time: float = 0.3

var mat: StandardMaterial3D
var _history: Array = []
var _trail_mesh: MeshInstance3D
var _imesh: ImmediateMesh
var _trail_active := false
var _trail_order: Array[int] = []
var _base_color: Color = Color.WHITE
var _old_trails: Array = []

# initialize trail
func _ready():
	_imesh = ImmediateMesh.new()
	_trail_mesh = MeshInstance3D.new()
	_trail_mesh.mesh = _imesh
	_trail_mesh.top_level = true
	add_child(_trail_mesh)

	mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(1.0, 1.0, 1.0)
	mat.no_depth_test = false

	_trail_mesh.material_override = mat

# setup trail markers
func setup_markers(count: int) -> void:
	_history.clear()
	_trail_order.clear()
	for i in range(count):
		_history.append([])
		_trail_order.append(i)
	_trail_order.append(0)

# setup trail color
func setup_color(c: Color):
	_base_color = c
	mat.albedo_color = Color(1.0, 1.0, 1.0)

# add trail points
func add_points(positions: Array) -> void:
	if _history.size() != positions.size():
		return
	var now = Time.get_ticks_msec() / 1000.0
	if not _trail_active:
		_save_old_trail()
		for i in range(_history.size()): _history[i].clear()
	_trail_active = true
	for i in range(positions.size()):
		_history[i].append({"pos": positions[i], "t": now})

# stop trail
func stop_trail() -> void:
	_trail_active = false

# clear trail
func clear() -> void:
	_trail_active = false
	for i in range(_history.size()): _history[i].clear()
	_imesh.clear_surfaces()
	_clear_old_trails()

# save old trail
func _save_old_trail() -> void:
	if _imesh and _trail_mesh and _imesh.get_surface_count() > 0:
		var old_mesh = _imesh.duplicate()
		var old_mesh_inst = MeshInstance3D.new()
		old_mesh_inst.mesh = old_mesh
		old_mesh_inst.top_level = true
		old_mesh_inst.material_override = mat.duplicate()
		add_child(old_mesh_inst)
		_old_trails.append({"mesh": old_mesh_inst, "time": Time.get_ticks_msec() / 1000.0})

# clear old trails
func _clear_old_trails() -> void:
	for trail_data in _old_trails:
		if trail_data.mesh and is_instance_valid(trail_data.mesh):
			trail_data.mesh.queue_free()
	_old_trails.clear()

# update trail
func _process(delta: float) -> void:
	if not _imesh or not _trail_mesh or _history.size() == 0:
		return
	_update_trail()
	_update_old_trails(delta)

# update old trails
func _update_old_trails(_delta: float) -> void:
	var now = Time.get_ticks_msec() / 1000.0
	var to_remove = []

	for i in range(_old_trails.size()):
		var trail_data = _old_trails[i]
		var elapsed = now - trail_data.time
		var alpha = 1.0 - (elapsed / trail_fade_time)

		if alpha <= 0:
			to_remove.append(i)
		elif trail_data.mesh and trail_data.mesh.material_override:
			trail_data.mesh.material_override.albedo_color = Color(1.0, 1.0, 1.0, alpha)

	for i in range(to_remove.size() - 1, -1, -1):
		var idx = to_remove[i]
		if _old_trails[idx].mesh and is_instance_valid(_old_trails[idx].mesh):
			_old_trails[idx].mesh.queue_free()
		_old_trails.remove_at(idx)

# update trail mesh
func _update_trail() -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var count := _history.size()

	for i in range(count):
		while _history[i].size() > 0 and now - _history[i][0]["t"] > trail_lifetime:
			_history[i].pop_front()

	var min_len := 9999
	for i in range(count):
		min_len = mini(min_len, _history[i].size())

	_imesh.clear_surfaces()
	if min_len < 2:
		if not _trail_active and min_len == 0:
			_trail_mesh.visible = false
		return

	_trail_mesh.visible = true
	_imesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)

	for k in range(_trail_order.size() - 1):
		var idx_a: int = _trail_order[k]
		var idx_b: int = _trail_order[k+1]
		if idx_a >= count or idx_b >= count or idx_a < 0 or idx_b < 0:
			continue

		var hist_a: Array = _history[idx_a]
		var hist_b: Array = _history[idx_b]
		var pts := mini(hist_a.size(), hist_b.size())

		for j in range(pts - 1):
			var age0: float = (now - hist_a[j]["t"]) / trail_lifetime
			var age1: float = (now - hist_a[j+1]["t"]) / trail_lifetime

			var col0 := Color(
				_base_color.r * trail_brightness,
				_base_color.g * trail_brightness,
				_base_color.b * trail_brightness,
				trail_alpha * (1.0 - age0)
			)
			var col1 := Color(
				_base_color.r * trail_brightness,
				_base_color.g * trail_brightness,
				_base_color.b * trail_brightness,
				trail_alpha * (1.0 - age1)
			)

			var a0: Vector3 = hist_a[j]["pos"]
			var a1: Vector3 = hist_a[j+1]["pos"]
			var b0: Vector3 = hist_b[j]["pos"]
			var b1: Vector3 = hist_b[j+1]["pos"]

			_imesh.surface_set_color(col0); _imesh.surface_add_vertex(a0)
			_imesh.surface_set_color(col1); _imesh.surface_add_vertex(a1)
			_imesh.surface_set_color(col0); _imesh.surface_add_vertex(b0)
			_imesh.surface_set_color(col1); _imesh.surface_add_vertex(a1)
			_imesh.surface_set_color(col1); _imesh.surface_add_vertex(b1)
			_imesh.surface_set_color(col0); _imesh.surface_add_vertex(b0)

	_imesh.surface_end()

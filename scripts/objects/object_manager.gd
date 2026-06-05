class_name DSEObjectManager
extends Node

var objects: Array = []
var update_osc_time: float = 0

static var instance = null

# ready
func _ready():
	instance = self
	add_to_group("DSEObjectManager")

	await get_tree().process_frame
	for obj in get_tree().get_nodes_in_group("DSE_Object"):
		register_object(obj)

# physics process
func _physics_process(_delta):
	update_all()

	var player = get_tree().get_first_node_in_group("Player")
	if player:
		touch_player(player)

# register object
func register_object(obj):
	if not objects.has(obj):
		objects.append(obj)

# touch player with objects
func touch_player(player):
	if objects.is_empty():
		for obj in get_tree().get_nodes_in_group("DSE_Object"):
			register_object(obj)
		if objects.is_empty():
			return

	var player_sphere = player.GetSphere()

	for v in objects:
		if not is_instance_valid(v):
			continue
		if not v is BaseObject:
			continue
		if v.root == null:
			continue
		if not v.has_method("touch_player"):
			continue

		var obj_pos = v.root.global_position
		var dist_sq = (obj_pos - player_sphere.center).length_squared()
		var radius_sum = 2.0 + player_sphere.radius

		if dist_sq <= radius_sum * radius_sum:
			v.touch_player(player)

# unregister object
func unregister_object(obj):
	objects.erase(obj)

# update all objects
func update_all():
	for v in objects:
		if not is_instance_valid(v):
			continue
		if v.has_method("update"):
			v.update(update_osc_time)
	update_osc_time += 1
	objects = objects.filter(func(o): return is_instance_valid(o))

# draw all objects
func draw_all(dt: float):
	for v in objects:
		if not is_instance_valid(v):
			continue
		if v.has_method("draw"):
			v.draw(dt)

# get nearest object
func GetNearest(pos: Vector3, max_dist: float, cond_init: Callable = Callable(), cond_dist: Callable = Callable()):
	var nearest_obj = null
	var nearest_dis = INF

	for v in objects:
		if not v is BaseObject:
			continue
		if v.root == null:
			continue

		if cond_init.is_valid() and not cond_init.call(v):
			continue

		var target_pos = v.root.global_position
		if v.has_method("GetMiddle"):
			target_pos = v.GetMiddle()

		var dis = (target_pos - pos).length()

		if dis <= max_dist and dis <= nearest_dis:
			if not cond_dist.is_valid() or cond_dist.call(v):
				nearest_dis = dis
				nearest_obj = v

	return nearest_obj

# get nearest by direction
func GetNearestDot(pos: Vector3, dir: Vector3, max_dist: float, max_dot: float, w1: float, w2: float, cond_init: Callable = Callable(), cond_dist: Callable = Callable()):
	var obj_list = []

	for v in objects:
		if not v is BaseObject:
			continue
		if v.root == null:
			continue

		if cond_init.is_valid() and not cond_init.call(v):
			continue

		var target_pos = v.root.global_position
		if v.has_method("GetMiddle"):
			target_pos = v.GetMiddle()

		var dif = (target_pos - pos)
		var dis = dif.length()
		var unit_dif = dif.normalized() if dis != 0 else Vector3.ZERO
		var dot = unit_dif.dot(dir)

		if dis <= max_dist and dot >= max_dot:
			if not cond_dist.is_valid() or cond_dist.call(v):
				obj_list.append({
					"obj": v,
					"dis": 1.0 - (dis / max_dist),
					"dot": dot,
				})

	obj_list.sort_custom(func(a, b):
		return ((a.dis * w1) + (a.dot * w2)) > ((b.dis * w1) + (b.dot * w2))
	)

	if obj_list.size() > 0:
		return obj_list[0].obj

	return null

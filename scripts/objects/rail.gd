class_name PlayerRail

# linear interpolation
static func _lerp(x: float, y: float, z: float) -> float:
	return x + (y - x) * z

# get rail transform
static func _get_rail_transform(rail_node) -> Transform3D:
	if rail_node is Path3D:
		return rail_node.global_transform

	for child in rail_node.get_children():
		if child is CollisionShape3D:
			return child.global_transform

	if rail_node is VisualInstance3D:
		var aabb = rail_node.get_aabb()
		return rail_node.global_transform * Transform3D(Basis.IDENTITY, aabb.get_center())
	for child in rail_node.get_children():
		if child is VisualInstance3D:
			var aabb = child.get_aabb()
			return child.global_transform * Transform3D(Basis.IDENTITY, aabb.get_center())

	return rail_node.global_transform

# get rail size
static func _get_rail_size(rail_node) -> Vector3:
	for child in rail_node.get_children():
		if child is CollisionShape3D:
			if child.shape is BoxShape3D:
				return child.shape.size
			elif child.shape is CylinderShape3D:
				return Vector3(child.shape.radius * 2, child.shape.height, child.shape.radius * 2)
			elif child.shape is CapsuleShape3D:
				return Vector3(child.shape.radius * 2, child.shape.height, child.shape.radius * 2)
			elif child.shape is SphereShape3D:
				return Vector3(child.shape.radius * 2, child.shape.radius * 2, child.shape.radius * 2)

	if rail_node is VisualInstance3D:
		return rail_node.get_aabb().size
	for child in rail_node.get_children():
		if child is VisualInstance3D:
			return child.get_aabb().size

	if rail_node.has_meta("size"):
		return rail_node.get_meta("size")
	return Vector3.ONE

# initialize rail system
static func Initialize(player):
	player.rail_cons = []

# cleanup rail system
static func Quit(player):
	player.rail_cons = []

# get rails in region
static func GetRailsInRegion(player, center: Vector3, radius: float) -> Array:
	var hit_rails: Array = []

	var space_state = player.get_world_3d().direct_space_state
	var query = PhysicsShapeQueryParameters3D.new()
	var shape = SphereShape3D.new()
	shape.radius = radius
	query.set_shape(shape)
	query.transform = Transform3D(Basis.IDENTITY, center)
	query.collision_mask = 4
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var results = space_state.intersect_shape(query)
	for res in results:
		hit_rails.append(res.collider)

	var rails_in_group = player.get_tree().get_nodes_in_group("Rails")
	for node in rails_in_group:
		if node in hit_rails:
			continue
		var r_size = _get_rail_size(node)
		var r_transform = _get_rail_transform(node)

		if node is Path3D:
			var local_center = node.to_local(center)
			var closest = node.curve.get_closest_point(local_center)
			if local_center.distance_to(closest) <= (radius / player.p.scale):
				hit_rails.append(node)
		elif CollisionHelpers.TestSphereRotatedBox(center, radius, r_transform, r_size):
			hit_rails.append(node)

	if hit_rails.size() == 0 and rails_in_group.size() > 0:
		pass

	return hit_rails

# get touching rail
static func GetTouchingRail(player):
	var radius: float = player.p.rad * 2.0 * player.p.scale
	var center: Vector3 = player.pos + player.GetUp() * (player.p.height * 0.5 * player.p.scale)
	var rails = GetRailsInRegion(player, center, radius)
	var hit = null
	for v in rails:
		var size = _get_rail_size(v)
		if v is Path3D:
			hit = v
			break
		if CollisionHelpers.TestSphereRotatedBox(center, radius, _get_rail_transform(v), size):
			hit = v
			break
	return hit

# get rail angle
static func GetAngle(player):
	if player.rail != null:
		if player.rail is Path3D:
			var curve = player.rail.curve
			var local_pos = player.rail.to_local(player.pos)
			var offset = curve.get_closest_offset(local_pos)

			var tangent: Vector3
			if offset + 0.1 < curve.get_baked_length():
				tangent = (curve.sample_baked(offset + 0.1) - curve.sample_baked(offset)).normalized()
			else:
				tangent = (curve.sample_baked(offset) - curve.sample_baked(offset - 0.1)).normalized()

			var up = curve.sample_baked_up_vector(offset, true)
			if up.length() < 0.01:
				up = Vector3.UP

			var path_basis = Basis.looking_at(tangent, up)
			if player.rail_dir < 0:
				path_basis = path_basis * Basis(Vector3.UP, PI)
			return player.AngleFromRbx(path_basis)

		var rail_t = _get_rail_transform(player.rail)
		var basis  = rail_t.basis.orthonormalized()
		if player.rail_dir < 0:
			basis = basis * Basis(Vector3.UP, PI)
		return player.AngleFromRbx(basis)
	return player.ang

# get position on rail
static func GetPosition(player) -> Vector3:
	if player.rail is Path3D:
		var path_local_pos = player.rail.to_local(player.pos)
		return player.rail.to_global(player.rail.curve.get_closest_point(path_local_pos))

	var rail_t   = _get_rail_transform(player.rail)
	var size     = _get_rail_size(player.rail)
	var local_pos: Vector3 = rail_t.inverse() * player.pos
	return rail_t * Vector3(0, size.y / 2.0, local_pos.z)

# set player rail
static func SetRail(player, rail) -> void:
	if rail != null:
		if player.rail == rail:
			return
		var rail_t = _get_rail_transform(rail)
		var look: Vector3 = -rail_t.basis.z.normalized()
		var dir_dot: float = player.GetLook().dot(look)
		var spd_dot: float = player.ToGlobal(player.spd).dot(look)
		var rail_dir: float = sign(dir_dot) if dir_dot != 0 else (sign(spd_dot) if spd_dot != 0 else 1.0)

		if player.rail == null:
			player.ResetObjectState()
			player.Land()
			player.state = Constants.State.rail
			player.rail_debounce    = 15

			player.rail             = rail
			player.rail_dir         = rail_dir
			player.rail_balance     = 0.0
			player.rail_tgt_balance = 0.0
			player.rail_balance_fail= 0.0
			player.rail_off         = Vector3.ZERO
			player.rail_trick       = 0.0
			player.rail_snd         = false
			player.rail_grace       = null
			player.rail_bonus_time  = 0

			var prev_pos: Vector3 = player.pos
			var prev_spd: Vector3 = player.ToGlobal(player.spd)
			player.SetAngle(GetAngle(player))
			player.spd = player.ToLocal(prev_spd) * Vector3(1, 0, 0)

			var vertical_spd = player.ToLocal(prev_spd).y
			if vertical_spd < -1.5:
				player.animation = "RailLand"
				SoundManager.PlaySound(player, "GrindLand")
			else:
				player.animation = "Rail"
				if vertical_spd < 0.0:
					SoundManager.PlaySound(player, "GrindLand")

			player.pos = GetPosition(player)

			player.rail_switch_lerp = 0.0
			player.rail_switch_visual_off = prev_pos - player.pos
			player.rail_switch_visual_off_start = prev_pos - player.pos
			player.rail_is_switching = false

		elif player.rail != rail:
			var old_t   = _get_rail_transform(player.rail)
			var dot: float = clamp(old_t.basis.x.normalized().dot(look), -0.999, 0.999)

			var prev_pos = player.pos
			var prev_ang_q = player.ang.get_rotation_quaternion()

			player.rail     = rail
			player.rail_dir = rail_dir
			var balance: float = asin(dot) * (player.spd.x / 10.0)
			player.rail_balance     = clamp(player.rail_balance     - balance * 1.625, deg_to_rad(-80), deg_to_rad(80))
			player.rail_tgt_balance = clamp(player.rail_tgt_balance + balance * 1.125, deg_to_rad(-70), deg_to_rad(70))

			player.SetAngle(GetAngle(player))
			player.pos = GetPosition(player)

			player.rail_switch_pos_from = prev_pos
			player.rail_switch_pos_to = player.pos
			player.rail_switch_ang_from = prev_ang_q
			player.rail_switch_ang_to = player.ang.get_rotation_quaternion()
			player.rail_switch_lerp = 0.0
			player.rail_switch_visual_off = prev_pos - player.pos
			player.rail_switch_visual_off_start = prev_pos - player.pos
			player.rail_is_switching = true
		else:
			return

		if rail.get_parent() and rail.get_parent().has_node("Balance"):
			player.rail_do_balance = rail.get_parent().get_node("Balance").value
		else:
			player.rail_do_balance = false

	elif player.rail != null:
		player.rail         = null
		player.rail_debounce = 15
		SoundManager.StopSound(player, "Grind")

# check rail collision
static func CollideRails(player) -> bool:
	if player.rail_debounce <= 0:
		var rail = GetTouchingRail(player)
		if rail != null:
			SetRail(player, rail)
	return player.state == Constants.State.rail

# active grind check
static func GrindActive(player) -> bool:
	return player.state == Constants.State.rail and player.rail_switch_lerp >= 1.0

# camera stick x
static func _get_cam_stick_x(player) -> float:
	if not player.has_node("CameraPivot/SpringArm3D/Camera3D"):
		return player.input.get("stick_x", 0.0)
	var cam = player.camera_node
	var cam_fwd   = Vector3(-cam.global_basis.z.x, 0.0, -cam.global_basis.z.z)
	var cam_right = Vector3( cam.global_basis.x.x, 0.0,  cam.global_basis.x.z)
	if cam_fwd.length()   > 0.0: cam_fwd   = cam_fwd.normalized()
	if cam_right.length() > 0.0: cam_right = cam_right.normalized()
	var sx: float = player.input.get("stick_x", 0.0)
	var sy: float = player.input.get("stick_y", 0.0)
	var world = cam_right * sx + cam_fwd * -sy
	var pr = player.ang.z
	pr.y = 0.0
	if pr.length() > 0.0: pr = pr.normalized()
	return world.dot(pr)

static func CheckSwitch(player) -> bool:
	if player.get("rail_switch_cooldown") != null and player.rail_switch_cooldown > 0.0:
		return false
	var cam_stick: float = _get_cam_stick_x(player)
	if player.rail != null and abs(cam_stick) > 0.675 and player.spd.x != 0:
		var dir: float = sign(cam_stick) * sign(player.spd.x) * player.rail_dir
		var rail_t    = _get_rail_transform(player.rail)
		var local_pos: Vector3 = rail_t.inverse() * player.pos
		var along_pos: Vector3 = rail_t * Vector3(0.0, 0.0, local_pos.z)
		var switch_dir: Vector3 = rail_t.basis.x.normalized() * dir
		var hit_result = CollisionHelpers.Raycast(
			player.get_world_3d().direct_space_state,
			along_pos + switch_dir,
			switch_dir * 9.0,
			4,
			true
		)
		if hit_result.has("hit"):
			var prev_pos: Vector3 = player.pos
			SetRail(player, hit_result.hit)
			player.rail_grace = null
			player.rail_off   = prev_pos - player.pos
			player.rail_switch_cooldown = 0.15
			player.reset_anim = true
			var switch_right: bool = (dir * sign(player.rail_dir)) > 0
			if switch_right:
				player.animation = "RailSwitchRight"
			else:
				player.animation = "RailSwitchLeft"
			if abs(player.spd.x) >= 8.0:
				player.GiveScore(200)
			return true
	return false

# check rail trick
static func CheckTrick(player) -> bool:
	if (player.spd.x * player.rail_dir) > 0 and player.rail != null:
		var trick: float
		if player.rail.has_meta("Trick"):
			trick = player.rail.get_meta("Trick")
		else:
			return false

		trick = min((trick * abs(player.spd.x) / 15.0) - 0.5, 1.0)
		if trick < 0:
			return false

		player.GiveScore(min(500 + int(floor(trick * 300)) * 10, 3500))

		if   trick > 0.675: player.animation = "TrickRail1"
		elif trick > 0.425: player.animation = "TrickRail2"
		elif trick > 0.1:   player.animation = "TrickRail3"
		else:               player.animation = "TrickRail4"
		player.rail_trick = 0.35 + trick * 1.125

		SetRail(player, null)
		player.rail_debounce = 30
		player.state         = Constants.State.airborne
		player.flag.air_kick = true
		if player.spd.x < 0:
			player.Turn(PI)
			player.spd *= -1.0
		player.spd *= (1.0 + player.rail_trick * 0.35)
		return true
	return false

# rail movement
static func Movement(player) -> bool:
	if player.rail == null:
		return true

	if player.rail is Path3D:
		var curve = player.rail.curve
		var local_pos = player.rail.to_local(player.pos)
		var offset = curve.get_closest_offset(local_pos)

		var path_weight: float = player.p.weight * 0.45 if player.flag.underwater else player.p.weight
		var gravity_vec = player.ToLocal(player.gravity)
		var tangent = curve.sample_baked_with_rotation(offset).basis.z
		var local_tangent = player.rail.global_transform.basis.inverse() * tangent
		var gravity_force = gravity_vec.dot(local_tangent) * path_weight

		player.spd.x += gravity_force
		player.spd.x *= 0.998

		offset += player.spd.x * player.p.scale

		while true:
			player.pos = player.rail.to_global(curve.sample_baked(offset))
			player.SetAngle(GetAngle(player))

			if not curve.closed and (offset <= 0 or offset >= curve.get_baked_length()):
				var rail_t = _get_rail_transform(player.rail)
				var dir = player.rail_dir * sign(player.spd.x)
				var ray_start = rail_t.origin
				var ray_dir = -rail_t.basis.z.normalized() * ((player.rail.curve.get_baked_length() / 2.0) + 1.0) * dir

				var hit_result = CollisionHelpers.Raycast(
					player.get_world_3d().direct_space_state,
					ray_start,
					ray_dir,
					4,
					true
				)

				if hit_result.has("hit") and hit_result.hit != player.rail:
					SetRail(player, hit_result.hit)
					player.rail_is_switching = false
					player.rail_switch_lerp = 1.0
				else:
					player.rail_grace = 1 + int(floor(abs(player.spd.x) / 3.5))
					break
			else:
				break

		if player.rail_grace != null:
			player.rail_grace = max(player.rail_grace - 1, 0)
			if player.rail_grace <= 0:
				SetRail(player, null)
				return true

		if not player.rail_snd:
			SoundManager.PlaySound(player, "Grind")
			player.rail_snd = true

		return false

	var crouch: bool = player.input.button.get("roll", false)

	var weight: float = player.p.weight * 0.45 if player.flag.underwater else player.p.weight
	var gravity: float = (player.ToLocal(player.gravity) * weight).x

	if sign(gravity) == sign(player.spd.x):
		gravity *= (1.125 + (abs(player.spd.x) / 8.0))
	else:
		gravity *= (0.5 / (1.0 + (abs(player.spd.x) / 3.5))) * (0.75 if crouch else 1.0)

	var off: float = player.rail_balance - player.rail_tgt_balance
	player.rail_tgt_balance *= 0.875

	var drag_factor: float
	if player.rail_do_balance:
		drag_factor = 0.5 + (1.0 - cos(clamp(off, -PI / 2.0, PI / 2.0))) * 3.125
	else:
		drag_factor = 0.95

	player.spd.x += gravity
	player.spd.x += player.spd.x * player.p.air_resist * (0.675 if crouch else 0.875) * drag_factor

	if player.spd.x == 0:
		player.spd.x = player.p.jog_speed
	elif abs(player.dotp) > 0.95:
		player.spd.x = max(abs(player.spd.x), player.p.jog_speed) * sign(player.spd.x)

	if abs(player.spd.x) >= 8.0:
		player.rail_bonus_time += 1
		if player.rail_bonus_time >= 60:
			player.GiveScore(1000 if (player.spd.x < 0) else 700)
			player.rail_bonus_time = 0
	else:
		player.rail_bonus_time = max(player.rail_bonus_time - 2, 0)

	var stick_x: float = _get_cam_stick_x(player)
	if GrindActive(player) and player.rail_do_balance:
		var bal_drag: float = _lerp(cos(player.rail_tgt_balance), 1.0, 0.25)
		player.rail_balance *= _lerp(1.0, 0.9675 if crouch else 0.825, bal_drag)

		var adjust_force: float
		if sign(player.rail_balance) == sign(stick_x):
			adjust_force = cos(player.rail_balance) * 1.2125
		else:
			adjust_force = 1.6125 + abs(player.rail_balance / 1.35)
		adjust_force *= 0.8975 if crouch else 1.0

		player.rail_balance += stick_x * adjust_force * deg_to_rad(3.5 + abs(player.spd.x) / 2.825)
		if sign(stick_x) == sign(player.rail_tgt_balance):
			var bal_off: float = player.rail_tgt_balance - player.rail_balance
			player.rail_balance += bal_off * abs(stick_x) * abs(sin(player.rail_tgt_balance)) * 0.15
	else:
		player.rail_balance = _lerp(player.rail_balance, stick_x * deg_to_rad(35), 0.1)

	player.pos += player.ToGlobal(player.spd) * player.p.scale
	player.rail_off *= 0.95

	if abs(player.rail_balance - player.rail_tgt_balance) >= deg_to_rad(25):
		player.rail_balance_fail = min(player.rail_balance_fail + 0.1,  1.0)
	else:
		player.rail_balance_fail = max(player.rail_balance_fail - 0.04, 0.0)

	var new_snd: bool = GrindActive(player)
	if new_snd:
		if not player.rail_snd:
			SoundManager.PlaySound(player, "Grind")
	else:
		if player.rail_snd:
			SoundManager.StopSound(player, "Grind")
	player.rail_snd = new_snd

	if player.animation == "RailSwitchLeft" or player.animation == "RailSwitchRight":
		if player.anim_player.is_playing() and player.anim_player.current_animation_position < player.anim_player.current_animation_length - 0.05:
			pass
		else:
			player.animation = "RailCrouch" if crouch else "Rail"
			player.anim_speed = player.spd.x
	elif GrindActive(player) or not player.rail_is_switching:
		if player.animation != "RailLand":
			if player.rail_balance_fail >= 0.3 and player.rail_do_balance:
				player.animation = "RailBalance"
			else:
				player.animation   = "RailCrouch" if crouch else "Rail"
				player.anim_speed  = player.spd.x
	else:
		var loc_off: Vector3 = player.AngleToRbx(player.ang).inverse() * player.rail_switch_visual_off_start
		var switch_x: float = loc_off.x * sign(player.rail_dir)
		if   switch_x > 0: player.animation = "RailSwitchRight"
		elif switch_x < 0: player.animation = "RailSwitchLeft"

	if player.rail_grace != null:
		player.rail_grace = max(player.rail_grace - 1, 0)
		if player.rail_grace <= 0:
			SetRail(player, null)
			return true
	else:
		while true:
			player.pos = GetPosition(player)
			player.ang = GetAngle(player)

			var dir: float = player.rail_dir * sign(player.spd.x)
			var rail_t     = _get_rail_transform(player.rail)
			var size       = _get_rail_size(player.rail)
			var local_pos: Vector3 = rail_t.inverse() * player.pos

			if player.spd.x != 0 and (local_pos.z * -dir) > size.z / 2.0:
				var ray_start: Vector3 = rail_t.origin
				var ray_dir: Vector3   = -rail_t.basis.z.normalized() * ((size.z / 2.0) + 1.0) * dir
				var hit_result = CollisionHelpers.Raycast(
					player.get_world_3d().direct_space_state,
					ray_start,
					ray_dir,
					4,
					true
				)
				if hit_result.has("hit") and hit_result.hit != player.rail:
					SetRail(player, hit_result.hit)
					player.rail_is_switching = false
					player.rail_switch_lerp = 1.0
				else:
					player.rail_grace = 1 + int(floor(abs(player.spd.x) / 3.5))
					break
			else:
				break

	return false

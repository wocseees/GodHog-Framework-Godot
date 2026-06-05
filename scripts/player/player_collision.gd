class_name PlayerCollision

# linear interpolation
static func _lerp(x: float, y: float, z: float) -> float:
	return x + (y - x) * z

# align to surface normal
static func GetAligned(player, normal: Vector3) -> Basis:
	if player.GetUp().dot(normal) < -0.999:
		return Basis(Vector3.RIGHT, PI) * player.ang
	var rot = CFrameHelpers.FromToRotation(player.GetUp(), normal)
	return rot * player.ang

# align player to normal
static func AlignNormal(player, normal: Vector3) -> void:
	player.SetAngle(GetAligned(player, normal))

# cancel velocity along normal
static func VelCancel(vel: Vector3, normal: Vector3) -> Vector3:
	var dot = vel.dot(normal.normalized())
	if dot < 0:
		return vel - (normal.normalized()) * dot
	return vel

# local space velocity cancel
static func LocalVelCancel(player, vel: Vector3, normal: Vector3) -> Vector3:
	return player.ToLocal(VelCancel(player.ToGlobal(vel), normal.normalized()))

# wall collision raycast
static func WallRay(player, y: float, dir: Vector3, vel: float) -> Array:
	var rdir = dir * player.p.rad * player.p.scale
	var from = player.pos + player.GetUp() * y
	var fdir = dir * (player.p.rad + vel) * player.p.scale

	var result = CollisionHelpers.Raycast(player.space_state, from, fdir, 1)

	if result.has("hit"):
		return [(result.position - rdir) - from, result.normal, result.position]
	return [null, null, null]

# wall attach conditions
static func CheckWallAttach(player, dir: Vector3, nor: Vector3) -> bool:
	var ddot = dir.dot(nor)
	var sdot = player.ToGlobal(player.spd).dot(nor)
	var udot = player.GetUp().dot(nor)
	return (ddot < -0.35 and sdot < -1.16 and udot > 0.5)

# attach to wall
static func WallAttach(player, nor: Vector3) -> void:
	var fup = player.p.height * player.p.scale
	var fdown = fup + (player.p.pos_error * player.p.scale)
	var result = CollisionHelpers.Raycast(player.space_state, player.pos + player.GetUp() * fup, nor * -fdown, 1)
	if result.has("hit"):
		player.pos = result.position
		player.SetAngle(GetAligned(player, result.normal))

# handle wall hit
static func WallHit(player, nor: Vector3) -> void:
	player.spd = LocalVelCancel(player, player.spd, nor)

# wall collision handler
static func WallCollide(player, y: float, dir: Vector3, vel: float, fattach: bool, battach: bool) -> bool:
	var wf = WallRay(player, y, dir, max(vel, 0))
	var wb = WallRay(player, y, -dir, max(-vel, 0))
	var wf_pos = wf[0]
	var wf_nor = wf[1]
	var wb_pos = wb[0]
	var wb_nor = wb[1]

	var do_move = true
	if wf_pos != null and wb_pos != null:
		player.pos += (wf_pos + wb_pos) / 2.0
		var mid = wf_nor + wb_nor
		if mid.length() != 0:
			wf_nor = mid.normalized()
		else:
			wf_nor = null
		wb_nor = null
		do_move = false
	elif wf_pos != null:
		player.pos += wf_pos
	elif wb_pos != null:
		player.pos += wb_pos

	if wf_nor != null:
		if fattach and CheckWallAttach(player, dir, wf_nor):
			WallAttach(player, wf_nor)
			do_move = false
		else:
			WallHit(player, wf_nor)
	if wb_nor != null:
		if battach and CheckWallAttach(player, -dir, wb_nor):
			WallAttach(player, wb_nor)
			do_move = false
		else:
			WallHit(player, wb_nor)
	return do_move

# run collision detection
static func Run(player) -> void:
	var _prev_spd = player.ToGlobal(player.spd)
	if player.flag.grounded and player.floor_node != null and player.floor_last != null:
		var prev_world = player.floor_last * player.floor_off
		var new_world_transform: Transform3D
		if is_instance_valid(player.floor_node):
			new_world_transform = player.floor_node.global_transform * player.floor_off
		else:
			new_world_transform = prev_world
			player.floor_node = null
		var rt_rot = CFrameHelpers.FromToRotation(prev_world.basis.x, new_world_transform.basis.x)
		player.floor_move = new_world_transform.origin - prev_world.origin
		player.pos += player.floor_move
		player.SetAngle(rt_rot * player.ang)

	for _i in range(4):
		var _prev_pos = player.pos
		var prev_mid = player.GetMiddle()

		var height_scale = 0.8 if (player.state == Constants.State.roll) else 1.0
		var heights = [
			player.p.height * 0.85 * player.p.scale * height_scale,
			player.p.height * 1.25 * player.p.scale * height_scale,
			player.p.height * 1.95 * player.p.scale * height_scale,
		]

		var xmove = true
		var zmove = true
		for idx in range(heights.size()):
			var v = heights[idx]
			if WallCollide(player, v, player.GetLook(), player.spd.x, (player.flag.grounded or (player.spd.y <= 0)) and (idx == 0), false) == false:
				xmove = false
			if WallCollide(player, v, player.GetRight(), player.spd.z, false, false) == false:
				zmove = false

		if xmove:
			player.pos += player.GetLook() * player.spd.x * player.p.scale
		if zmove:
			player.pos += player.GetRight() * player.spd.z * player.p.scale

		var cup = player.p.height * player.p.scale
		var cdown = cup

		if player.spd.y > 0:
			cdown += player.spd.y * player.p.scale
		elif player.spd.y < 0:
			cup += player.spd.y * player.p.scale

		var c_from = player.pos + player.GetUp() * cup
		var c_dir = player.GetUp() * cdown
		var c_result = CollisionHelpers.Raycast(player.space_state, c_from, c_dir, 1)

		if c_result.has("hit"):
			if player.flag.grounded:
				player.flag.ceiling_clip = c_result.normal.dot(player.gravity.normalized()) > 0.9
			else:
				player.pos = c_result.position - (player.GetUp() * (player.p.height * 2 * player.p.scale))
				player.spd = LocalVelCancel(player, player.spd, c_result.normal)
				player.flag.ceiling_clip = false
		else:
			player.flag.ceiling_clip = false

		var pos_error = (player.p.pos_error * player.p.scale) if player.flag.grounded else 0.0
		var fup = player.p.height * player.p.scale
		var fdown = -(fup + pos_error)

		if player.spd.y < 0:
			fdown += player.spd.y * player.p.scale
		elif player.spd.y > 0:
			fup += player.spd.y * player.p.scale

		var f_from = player.pos + player.GetUp() * fup
		var f_dir = player.GetUp() * fdown
		var f_result = CollisionHelpers.Raycast(player.space_state, f_from, f_dir, 1)

		var hit_valid = f_result.has("hit")
		if hit_valid:
			var drop = false
			var nor = f_result.normal

			if player.flag.grounded:
				if player.GetUp().dot(nor) < 0.3:
					drop = true
				elif nor.dot(-player.gravity.normalized()) < 0.4:
					var stick_min = player.loop_stick_speed if "loop_stick_speed" in player else 1.16
					var is_loop_assist = player.get("loop_assist") == true
					if not is_loop_assist:
						if ((player.spd.x * player.spd.x) + (player.spd.z * player.spd.z)) < (stick_min * stick_min):
							drop = true
					else:
						if ((player.spd.x * player.spd.x) + (player.spd.z * player.spd.z)) < (stick_min * 0.5 * stick_min * 0.5):
							drop = true
			else:
				var next_spd = VectorHelpers.Flatten(player.ToGlobal(player.spd), nor)
				var next_ang = GetAligned(player, nor)
				var next_lspd = (next_ang.inverse() * next_spd) * Vector3(1, 0, 1)
				if nor.dot(-player.gravity.normalized()) < 0.4:
					var stick_min = player.loop_stick_speed if "loop_stick_speed" in player else 1.16
					var is_loop_assist = player.get("loop_assist") == true
					if not is_loop_assist:
						if next_lspd.length() < stick_min:
							drop = true
					else:
						if next_lspd.length() < stick_min * 0.5:
							drop = true

			if drop:
				player.spd = LocalVelCancel(player, player.spd, nor)
				player.pos = f_result.position
				hit_valid = false

		if hit_valid:
			player.pos = f_result.position
			player.floor_node = f_result.hit
			player.floor_shape_idx = f_result.get("shape", -1)

			if not player.flag.grounded:
				player.spd = VectorHelpers.Flatten(player.ToGlobal(player.spd), f_result.normal)

				player.flag.grounded = true
				AlignNormal(player, f_result.normal)

				player.spd = player.ToLocal(player.spd)
			else:
				player.flag.grounded = true
				AlignNormal(player, f_result.normal)

			player.spd = VectorHelpers.SetY(player.spd, 0)
		else:
			player.pos += player.GetUp() * player.spd.y * player.p.scale
			player.flag.grounded = false
			player.floor_node = null

		var new_mid = player.GetMiddle()
		if new_mid != prev_mid:
			var new_add = (new_mid - prev_mid).normalized() * (player.p.rad * player.p.scale)
			var new_end = new_mid
			var clip_result = CollisionHelpers.Raycast(player.space_state, prev_mid, new_end - prev_mid, 1)
			if clip_result.has("hit"):
				player.pos += (clip_result.position - new_add) - new_mid
				player.spd = LocalVelCancel(player, player.spd * 0.8, clip_result.normal)
			else:
				break
		else:
			break

	if player.flag.grounded and player.floor_node != null:
		if is_instance_valid(player.floor_node):
			player.floor_off = player.floor_node.global_transform.inverse() * Transform3D(player.ang, player.pos)
			player.floor_last = player.floor_node.global_transform
			if player.floor_move == null:
				player.floor_move = Vector3.ZERO
		else:
			player.floor_node = null
			player.floor_off = Transform3D.IDENTITY
			player.floor_last = null
			player.UseFloorMove()
	else:
		player.floor_node = null
		player.floor_off = Transform3D.IDENTITY
		player.floor_last = null
		player.UseFloorMove()

	player.gspd = player.ToGlobal(player.spd)

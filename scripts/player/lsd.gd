class_name Playerlsd

static func Lsdinit(_Player, V) -> bool:
	return is_instance_valid(V) and V is Ring and not V.Collected

static func Lsddist(Player, V) -> bool:
	if not is_instance_valid(V) or not V is Baseobject or V.Root == null:
		return false
	var Mypos = Player.Middle()
	var TargetPos = V.Middle() if V.has_method("Middle") else V.Root.global_position
	var SpaceState = Player.get_world_3d().direct_space_state if Player.has_method("get_world_3d") and Player.get_world_3d() else null
	if SpaceState:
		var Query = PhysicsRayQueryParameters3D.create(Mypos, TargetPos)
		if Player.has_method("get_rid"):
			Query.exclude = [Player.get_rid()]
		var Res = SpaceState.intersect_ray(Query)
		if not Res.is_empty():
			if Res.collider != V and Res.collider != V.Root and not V.is_ancestor_of(Res.collider):
				return false
	return true

static func Lsdobject(Player, ObjectInstance):
	if not ObjectInstance:
		ObjectInstance = Dseobjectmanager.Instance
	if not ObjectInstance:
		return null
	var Dis = 25.0 if Player.LsdObj != null else 12.0
	var Dot = -0.3 if Player.LsdObj != null else 0.2
	return ObjectInstance.Nearestdot(Player.Middle(), Player.Heading(), Dis, Dot, 1.0, 0.5,
		func(V): return Lsdinit(Player, V),
		func(V): return Lsddist(Player, V)
	)

static func Validatestartlsd(Player, _ObjectInstance) -> bool:
	if Player.LsdObj != null and is_instance_valid(Player.LsdObj) and Player.LsdObj is Baseobject and Player.LsdObj.Root != null:
		return true
	return false

static func Checkstartlsd(Player, ObjectInstance) -> bool:
	Player.LsdObj = Lsdobject(Player, ObjectInstance)
	return Validatestartlsd(Player, ObjectInstance)

static func Runlsd(Player, ObjectInstance) -> bool:
	if not ObjectInstance:
		ObjectInstance = Dseobjectmanager.Instance
	Player.Flag.grounded = false
	Player.Setangle(Cframehelpers.Fromtorotation(Player.Upvec(), -Player.Gravity.normalized()) * Player.Ang)

	Player.LsdObj = Lsdobject(Player, ObjectInstance)
	if Player.LsdObj == null or not is_instance_valid(Player.LsdObj) or not Player.LsdObj is Baseobject or Player.LsdObj.Root == null:
		if Player.Spd.length() != 0:
			Player.Spd = Player.Spd.normalized() * 5.0
		return true

	var TargetPos = Player.LsdObj.Middle() if Player.LsdObj.has_method("Middle") else Player.LsdObj.Root.global_position
	var WorldCf = Transform3D(Player.Ang, Player.Pos)
	WorldCf.origin += Player.Upvec() * (Player.P.height * Player.P.scale)
	var LocalPos = WorldCf.inverse() * TargetPos
	var LocalTurnpos = Vector3(LocalPos.x, 0, LocalPos.z)
	var LocalDir = LocalTurnpos.normalized() if LocalTurnpos.length() > 0.0001 else Vector3(1, 0, 0)

	var MaxTurn = deg_to_rad(45.0)
	var Turn = Vectorhelpers.Signedangle(Vector3(1, 0, 0), LocalDir, Vector3(0, 1, 0))
	Player.Turn(clampf(Turn, -MaxTurn, MaxTurn))

	var WorldCf2 = Transform3D(Player.Ang, Player.Pos)
	WorldCf2.origin += Player.Upvec() * (Player.P.height * Player.P.scale)
	var LocalPos2 = WorldCf2.inverse() * TargetPos
	var Power = clampf(LocalPos2.length() / max(Player.P.scale, 0.001), 3.0, 10.0)

	if LocalPos2.length() > 0.0001:
		Player.Spd = LocalPos2.normalized() * Power

	return false

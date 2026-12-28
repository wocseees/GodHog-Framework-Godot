class_name Playerhomingattack

static func Homingcondinit(_Player, V):
	return is_instance_valid(V) and "HomingTarget" in V and V.HomingTarget

static func Homingconddist(Player, V):
	if not is_instance_valid(V) or not V is Baseobject or V.Root == null:
		return false
	var Root = V.Root
	var WorldCf = Transform3D(Player.Ang, Player.Pos)
	var LocalPos = WorldCf.inverse() * Root.global_position

	if LocalPos.y > 20 * Player.P.scale:
		return false

	var Mypos = Player.Middle()
	var TargetPos = Root.global_position
	if V.has_method("Middle"):
		TargetPos = V.Middle()

	var Query = PhysicsRayQueryParameters3D.create(Mypos, TargetPos, 1)
	var Result = Player.get_world_3d().direct_space_state.intersect_ray(Query)
	if Collisionhelpers.DebugRecord:
		Collisionhelpers.Recorddebugray(Mypos, TargetPos, not Result.is_empty(), Result.position if not Result.is_empty() else TargetPos, Result.normal if not Result.is_empty() else Vector3.UP, "homing")

	if Result.is_empty():
		return true
	var Col = Result.collider
	return Col == Root or Root.is_ancestor_of(Col) or Col.is_ancestor_of(Root)

static func Homingobject(Player, ObjMgr):
	if not ObjMgr:
		ObjMgr = Dseobjectmanager.Instance
	if not ObjMgr:
		return null

	return ObjMgr.Nearestdot(Player.Pos, Player.Heading(), 100 * Player.P.scale, 0.3825, 1.0, 0.5,
		func(V): return Homingcondinit(Player, V),
		func(V): return Homingconddist(Player, V)
	)

static func Checkstarthoming(Player, ObjMgr):
	var Target = Homingobject(Player, ObjMgr)
	if Target != null:
		Player.HomingObj = Target
		return true
	return false

static func Runhoming(Player, _ObjMgr = null) -> bool:
	if Player.HomingObj != null and is_instance_valid(Player.HomingObj) and Player.HomingObj.Root != null:
		if "HomingTarget" in Player.HomingObj and not Player.HomingObj.HomingTarget:
			return true

		Playermovement.Aligntogravity(Player)

		var RootPos = Player.HomingObj.Root.global_position
		if Player.HomingObj.has_method("Middle"):
			RootPos = Player.HomingObj.Middle()

		var WorldCf = Transform3D(Player.Ang, Player.Pos)
		WorldCf.origin += Player.Upvec() * (Player.P.height * Player.P.scale)
		var LocalPos = WorldCf.inverse() * RootPos

		if LocalPos.length() < 1.2 * Player.P.scale:
			var HitTarget = Player.HomingObj
			Player.Pos = RootPos - Player.Upvec() * (Player.P.height * Player.P.scale)
			if is_instance_valid(HitTarget) and HitTarget.has_method("Touch"):
				HitTarget.Touch(Player)
			if Player.State == Constants.State.Homing:
				Player.Rebound()
			return true

		var LocalTurnpos = Vector3(LocalPos.x, 0, LocalPos.z)
		var LocalDir = LocalTurnpos.normalized() if LocalTurnpos.length() > 0.0001 else Vector3(1, 0, 0)

		var MaxTurn = deg_to_rad(11.25)
		MaxTurn *= 1.0 + (Player.HomingTimer / 40.0)

		var Turn = Vectorhelpers.Signedangle(Vector3(1, 0, 0), LocalDir, Vector3(0, 1, 0))
		Player.Turn(clampf(Turn, -MaxTurn, MaxTurn))

		var Power = 12.0
		var Dist = LocalPos.length()

		if Dist > 0.0001:
			var LocalSpdDir = LocalPos.normalized()
			var StepPower = min(Power, Dist / maxf(Player.P.scale, 0.001))
			Player.Spd = LocalSpdDir * StepPower

		Player.HomingTimer += 1
		if Player.HomingTimer > 60:
			return true

		var HitDist = 2.5 * Player.P.scale + 0.5
		var IsHit = LocalPos.length() <= HitDist
		var NextPos = Player.Pos + Player.Worldvec(Player.Spd) * Player.P.scale
		var PosDiff = RootPos - NextPos
		if not IsHit and PosDiff.length() > 0.0001 and Player.HomingTimer > 2:
			if PosDiff.normalized().dot(Player.Heading()) < -0.1:
				IsHit = true

		if IsHit:
			var Target = Player.HomingObj
			Player.Pos = RootPos - Player.Upvec() * (Player.P.height * Player.P.scale)
			if is_instance_valid(Target) and Target.has_method("Touch"):
				Target.Touch(Player)
			if Player.State == Constants.State.Homing:
				Player.Rebound()
			return true

		return false
	else:
		Player.Spd *= 0.98
		var Weight: float = Player.Weight()
		Player.Spd += Player.Localvec(Player.Gravity) * Weight
		Player.Spd += Player.Spd * Vector3(
			Player.P.air_resist_air,
			Player.Airresisty(),
			Player.P.air_resist_z
		)
		Player.HomingTimer += 1
		return Player.HomingTimer >= 15

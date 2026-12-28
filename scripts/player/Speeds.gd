class_name Animationspeeds extends Resource

@export_group("Locomotion")
@export_range(0.1, 3.0, 0.01) var LocoSpeed: float = 1.0

@export_group("Standing & Air")
@export_range(0.1, 3.0, 0.01) var Idle: float = 1.0
@export_range(0.1, 3.0, 0.01) var Fall: float = 1.0
@export_range(0.1, 3.0, 0.01) var Land: float = 1.0
@export_range(0.1, 3.0, 0.01) var Skid: float = 1.0
@export_range(0.1, 3.0, 0.01) var SpringSpeed: float = 1.0

@export_group("Actions")
@export_range(0.1, 3.0, 0.01) var Jump: float = 1.0
@export_range(0.1, 3.0, 0.01) var Roll: float = 1.0
@export_range(0.1, 3.0, 0.01) var Drift: float = 1.0
@export_range(0.1, 3.0, 0.01) var Hurt: float = 1.0
@export_range(0.1, 3.0, 0.01) var Fly: float = 1.0
@export_range(0.1, 3.0, 0.01) var Glide: float = 1.0
@export_range(0.1, 3.0, 0.01) var WallClimb: float = 1.25
@export_range(0.1, 3.0, 0.01) var WallClimbIdle: float = 1.0

@export_group("Rail")
@export_range(0.1, 3.0, 0.01) var Rail: float = 1.0

@export_group("Pulley")
@export_range(0.1, 3.0, 0.01) var PulleySpeed: float = 0.75

## Returns playback speed for a specific animation.
## Used by AnimationManager to set speed_scale.
func Speed(AnimName: String) -> float:
	match AnimName:
		"Idle", "Idle1", "Idle2", "Idle3", "Idle4", "IdleSleepStart", "IdleSleepLoop":
			return Idle
		"Fall", "FallSpeed", "AirKick", "AirKickUp":
			return Fall
		"Land", "RailLand", "StandUP":
			return Land
		"Skid":
			return Skid
		"Drift", "DriftL", "DriftR", "DriftLStart", "DriftRStart", "DriftLEnd", "DriftREnd":
			return Drift
		"Spring", "SpringStart", "DashRing", "RainbowRing", "DashRamp":
			return SpringSpeed
		"Jump", "Drown":
			return Jump
		"Roll", "Spindash":
			return Roll
		"Fly":
			return Fly
		"Glide":
			return Glide
		"WallClimb":
			return WallClimb
		"WallClimbIdle":
			return WallClimbIdle
		"Hurt", "Hurt1", "Hurt2", "HurtBig", "HurtF", "HurtL", "HurtR", "HurtElectric", "HurtNear", "HurtFar":
			return Hurt
		"Rail", "RailCrouch", "RailBalance", "RailSwitchLeft", "RailSwitchRight":
			return Rail
		"Pulley", "PulleyStart", "PulleyEnd", "PulleyUp", "PulleyUpStart", "PulleyJump":
			return PulleySpeed
		"Walk", "WalkFast", "Jog1", "Jog2", "Run", "Mach", "Boost":
			return LocoSpeed
	return 1.0

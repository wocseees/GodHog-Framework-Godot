class_name Constants

# framerate
const FRAMERATE: int = 60

# player states
enum State {
	idle,
	walk,
	skid,
	spindash,
	roll,
	airborne,
	homing,
	bounce,
	rail,
	light_speed_dash,
	air_kick,
	hurt,
	dead,
	drown
}

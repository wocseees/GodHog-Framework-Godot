class_name Constants

# framerate
const FRAMERATE: int = 60

# player states
class State:
	const idle: int = 0
	const walk: int = 1
	const skid: int = 2
	const spindash: int = 3
	const roll: int = 4
	const airborne: int = 5
	const homing: int = 6
	const bounce: int = 7
	const rail: int = 8
	const light_speed_dash: int = 9
	const air_kick: int = 10
	const hurt: int = 11
	const dead: int = 12
	const drown: int = 13

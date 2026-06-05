class_name CharInfo
extends RefCounted

var physics: Dictionary = {}
var visual_params: Dictionary = {}
var character_id: String = "sonic"

# default physics templates
static var _physics_templates := {
	"sonic": {
	"ball_trail_color": Color("5bbeffff"),  # trail color when rolling
	"scale": 0.1274,  # character world scale
	"jump2_timer": 60,  # double jump window (frames)
	"pos_error": 2,  # position correction threshold
	"lim_h_spd": 16,  # horizontal speed cap
	"lim_v_spd": 16,  # vertical speed cap
	"max_x_spd": 3,  # max grounded x speed
	"max_psh_spd": 0.6,  # max pushable speed
	"jmp_y_spd": 1.66,  # jump launch velocity
	"nocon_spd": 3,  # no-control speed threshold
	"slide_speed": 0.23,  # slope slide speed
	"jog_speed": 0.46,  # jog speed threshold
	"run_speed": 1.39,  # run speed threshold
	"rush_speed": 2.3,  # rush speed threshold
	"crash_speed": 3.7,  # crash/spin speed threshold
	"dash_speed": 5.09,  # dash panel launch speed
	"jmp_addit": 0.076,  # extra jump velocity
	"run_accel": 0.05,  # ground running accel
	"air_accel": 0.031,  # air acceleration
	"slow_down": -0.06,  # natural deceleration
	"run_break": -0.18,  # ground braking force
	"air_break": -0.17,  # air braking force
	"air_resist_air": -0.028,  # airborne air resistance
	"air_resist": -0.008,  # general air resistance
	"air_resist_y": -0.01,  # vertical air resistance
	"air_resist_z": -0.4,  # z-axis air resistance
	"grd_frict": -0.1,  # ground friction
	"grd_frict_z": -0.6,  # z-axis ground friction
	"lim_frict": -0.2825,  # speed limit friction
	"rat_bound": 0.3,  # rotation angle threshold
	"rad": 3,  # collision cylinder radius
	"height": 5,  # collision cylinder height
	"weight": 0.08,  # gravity weight multiplier
	"eyes_height": 7,  # eye position height
	"center_height": 5.4,  # center of mass height
	}
}

# default visual templates
static var _visual_templates := {
	"sonic": {
	"hrp_size_y": 1.3,  # hip sprite y scale
	"hip_height": 0.0,  # hip vertical offset
	}
}

# init
func _init(id: String = "sonic"):
	character_id = id
	physics = _physics_templates.get(id, _physics_templates["sonic"]).duplicate(true)
	visual_params = _visual_templates.get(id, _visual_templates["sonic"]).duplicate(true)

# create instance
static func CreateInstance(id: String = "sonic") -> CharInfo:
	return CharInfo.new(id)

# get physics dict
static func GetPhysics(_char_id: String = "sonic") -> Dictionary:
	return _physics_templates.get(_char_id, _physics_templates["sonic"]).duplicate(true)

# get visual params
static func GetVisualParams(_char_id: String = "sonic") -> Dictionary:
	return _visual_templates.get(_char_id, _visual_templates["sonic"]).duplicate(true)

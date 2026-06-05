class_name SoundManager

# load sound files
static func LoadSounds(_player) -> void:
	UnloadSounds(_player)
	_player.sound_source = Node3D.new()
	_player.sound_source.name = "SoundSource"
	_player.add_child(_player.sound_source)
	_player.sounds = {}
	_player.sound_volume = {}
	_player.footstep_sounds = {}

	var scan_dir = func(path: String, caller):
		if DirAccess.dir_exists_absolute(path):
			var dir = DirAccess.open(path)
			dir.list_dir_begin()
			var file_name = dir.get_next()
			while file_name != "":
				if dir.current_is_dir():
					if file_name != "." and file_name != "..":
						caller.call(path + file_name + "/", caller)
				else:
					var ext = file_name.get_extension().to_lower()
					if ext != "wav" and ext != "ogg" and ext != "mp3":
						file_name = dir.get_next()
						continue
					var s_name = file_name.get_basename()
					var stream = load(path + file_name)
					if stream:
						var player_node = AudioStreamPlayer.new()
						player_node.name = s_name
						player_node.stream = stream
						_player.sound_source.add_child(player_node)
						_player.sounds[s_name] = player_node
						_player.sound_volume[s_name] = 1.0
				file_name = dir.get_next()
	scan_dir.call("res://assets/audio/sound/", scan_dir)

	var footsteps_path = "res://assets/audio/sound/footsteps/"
	if DirAccess.dir_exists_absolute(footsteps_path):
		var dir = DirAccess.open(footsteps_path)
		dir.list_dir_begin()
		var material_name = dir.get_next()
		while material_name != "":
			if dir.current_is_dir() and material_name != "." and material_name != "..":
				var mat_path = footsteps_path + material_name + "/"
				var mat_dir = DirAccess.open(mat_path)
				if mat_dir:
					_player.footstep_sounds[material_name] = []
					mat_dir.list_dir_begin()
					var file_name = mat_dir.get_next()
					while file_name != "":
						var ext = file_name.get_extension().to_lower()
						if ext == "wav" or ext == "ogg" or ext == "mp3":
							var stream = load(mat_path + file_name)
							if stream:
								var player_node = AudioStreamPlayer.new()
								player_node.name = material_name + "_" + file_name.get_basename()
								player_node.stream = stream
								_player.sound_source.add_child(player_node)
								_player.footstep_sounds[material_name].append(player_node)
						file_name = mat_dir.get_next()
			material_name = dir.get_next()

# unload all sounds
static func UnloadSounds(_player) -> void:
	if _player.sounds != null:
		for v in _player.sounds.values():
			if is_instance_valid(v):
				v.queue_free()
		_player.sounds = {}
	if _player.get("footstep_sounds") != null:
		for arr in _player.footstep_sounds.values():
			for v in arr:
				if is_instance_valid(v):
					v.queue_free()
		_player.footstep_sounds = {}
	var sound_source = _player.sound_source
	if sound_source != null and is_instance_valid(sound_source):
		sound_source.queue_free()
		_player.sound_source = null

# play sound by name
static func PlaySound(_player, _name: String) -> void:
	if _player.sounds.has(_name):
		_player.sounds[_name].play()

# stop sound by name
static func StopSound(_player, _name: String) -> void:
	if _player.sounds.has(_name):
		_player.sounds[_name].stop()

# set sound volume
static func SetSoundVolume(_player, _name: String, _vol: float) -> void:
	if _player.sounds.has(_name):
		var base_vol = _player.sound_volume.get(_name, 1.0)
		_player.sounds[_name].volume_db = linear_to_db(max(base_vol * _vol, 0.0001))

# set sound pitch
static func SetSoundPitch(_player, _name: String, _pitch: float) -> void:
	if _player.sounds.has(_name):
		_player.sounds[_name].pitch_scale = _pitch

# random footstep sound
static func PlayFootstep(_player, _material: String) -> void:
	if not _player.footstep_sounds.has(_material):
		return
	var variants = _player.footstep_sounds[_material]
	if variants.is_empty():
		return
	var node: AudioStreamPlayer = variants[randi() % variants.size()]
	node.volume_db = linear_to_db(0.7)
	node.pitch_scale = randf_range(0.9, 1.1)
	node.play()

static var _underwater_bus_ready: bool = false

# ensure underwater bus
static func _ensure_underwater_bus() -> void:
	if _underwater_bus_ready:
		return
	for i in range(AudioServer.bus_count):
		if AudioServer.get_bus_name(i) == &"Underwater":
			_underwater_bus_ready = true
			return
	var idx = AudioServer.bus_count
	AudioServer.add_bus(idx)
	AudioServer.set_bus_name(idx, "Underwater")
	AudioServer.set_bus_send(idx, "Master")
	AudioServer.set_bus_volume_db(idx, linear_to_db(0.5))
	var lpf = AudioEffectLowPassFilter.new()
	lpf.cutoff_hz = 600.0
	lpf.resonance = 0.7
	AudioServer.add_bus_effect(idx, lpf)
	var reverb = AudioEffectReverb.new()
	reverb.room_size = 0.85
	reverb.damping = 0.7
	reverb.wet = 0.35
	reverb.dry = 0.65
	AudioServer.add_bus_effect(idx, reverb)
	_underwater_bus_ready = true

# update audio bus
static func UpdateSource(_player) -> void:
	_ensure_underwater_bus()
	var is_underwater: bool = _player.flag.get("underwater", false)
	var target_bus: StringName = &"Underwater" if is_underwater else &"Master"
	var sound_source = _player.sound_source
	if sound_source != null and is_instance_valid(sound_source):
		for child in sound_source.get_children():
			if child is AudioStreamPlayer and child.bus != target_bus:
				child.bus = target_bus
	if _player.music_manager != null and _player.music_manager.main != null:
		if _player.music_manager.main.bus != target_bus:
			_player.music_manager.main.bus = target_bus
		if _player.music_manager.overlay != null and _player.music_manager.overlay.bus != target_bus:
			_player.music_manager.overlay.bus = target_bus

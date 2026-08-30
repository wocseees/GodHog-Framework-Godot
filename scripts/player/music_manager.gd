var main: AudioStreamPlayer
var overlay: AudioStreamPlayer
var main_id: String = "0"
var main_volume: float = 0.0
var overlay_id: String = ""

static var _stream_cache: Dictionary = {
	"Invincibility": preload("res://assets/audio/music/Invincibility.wav"),
	"SpeedShoes": preload("res://assets/audio/music/SpeedShoes.wav"),
	"Grind": preload("res://assets/audio/sound/objects/rail/Grind.wav")
}

func _init(parent: Node):
	main = AudioStreamPlayer.new()
	main.name = "Music"
	main.finished.connect(_on_main_finished)
	parent.add_child(main)

	overlay = AudioStreamPlayer.new()
	overlay.name = "OverlayMusic"
	overlay.finished.connect(_on_overlay_finished)
	parent.add_child(overlay)

func Destroy():
	if main != null:
		main.finished.disconnect(_on_main_finished)
		main.queue_free()
		main = null
	if overlay != null:
		overlay.finished.disconnect(_on_overlay_finished)
		overlay.queue_free()
		overlay = null

func _on_main_finished():
	if main_id == "Invincibility" or main_id == "SpeedShoes":
		main.play()

func _on_overlay_finished():
	if overlay_id == "Grind":
		overlay.play()

func _get_stream(id: String) -> AudioStream:
	if _stream_cache.has(id):
		return _stream_cache[id]
	var path = _find_path(id)
	if path != "" and ResourceLoader.exists(path):
		var stream = load(path)
		if stream:
			_stream_cache[id] = stream
			return stream
	return null

func Update(id: String, volume: float, reset: bool):
	if id == "Grind":
		if overlay_id != "Grind":
			overlay.stop()
			var stream = _get_stream(id)
			if stream:
				overlay.stream = stream
				overlay_id = "Grind"
				overlay.play()
		overlay.volume_db = linear_to_db(max(volume, 0.0001))
		return

	if overlay_id != "" and id != "Grind":
		overlay.stop()
		overlay.stream = null
		overlay_id = ""

	if id != main_id or reset:
		main.stop()
		var stream = _get_stream(id)
		if stream:
			main.stream = stream
			main_id = id
			main.play()
		else:
			main_id = id

	if volume != main_volume:
		main.volume_db = linear_to_db(max(volume, 0.0001))
		main_volume = volume

func _find_path(id: String) -> String:
	if id == "Grind":
		var grind_path = "res://assets/audio/sound/objects/rail/Grind.wav"
		if ResourceLoader.exists(grind_path):
			return grind_path
	for ext in [".ogg", ".mp3", ".wav"]:
		var path = "res://assets/audio/music/" + id + ext
		if ResourceLoader.exists(path):
			return path
	return ""

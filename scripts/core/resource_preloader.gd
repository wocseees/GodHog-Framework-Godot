extends Node
class_name DSEResourcePreloader

static var _cache: Dictionary = {}
static var _loaded: bool = false

# preload all resources
static func preload_all() -> void:
	if _loaded:
		return

	var paths = [
		"res://scenes/objects/",
		"res://assets/audio/sound/",
		"res://assets/audio/music/",
		"res://assets/shaders/",
	]

	for path in paths:
		_scan_and_load(path)

	_loaded = true

# scan and load directory
static func _scan_and_load(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return

	var dir = DirAccess.open(path)
	if not dir:
		return

	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var full_path = path + file_name
		if dir.current_is_dir():
			if file_name != "." and file_name != "..":
				_scan_and_load(full_path + "/")
		else:
			var ext = file_name.get_extension().to_lower()
			if ext == "import" or ext == "uid":
				file_name = dir.get_next()
				continue
			if ResourceLoader.exists(full_path):
				if not _cache.has(full_path):
					var res = load(full_path)
					if res:
						_cache[full_path] = res
		file_name = dir.get_next()

# get cached resource
static func get_resource(path: String):
	if _cache.has(path):
		return _cache[path]
	if ResourceLoader.exists(path):
		var res = load(path)
		if res:
			_cache[path] = res
		return res
	return null

# preload scene
static func preload_scene(path: String) -> PackedScene:
	var res = get_resource(path)
	if res is PackedScene:
		return res
	return null

# check preload status
static func is_ready() -> bool:
	return _loaded

# cache size
static func get_cache_size() -> int:
	return _cache.size()

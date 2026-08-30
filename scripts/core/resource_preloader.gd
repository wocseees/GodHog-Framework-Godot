extends Node
class_name DSEResourcePreloader

static var _cache: Dictionary = {}
static var _loaded: bool = false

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
			if not _cache.has(full_path) and ResourceLoader.exists(full_path):
				if _dependencies_ok(full_path):
					var res = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REUSE)
					if res:
						_cache[full_path] = res
		file_name = dir.get_next()

static func _dependencies_ok(path: String) -> bool:
	var deps = ResourceLoader.get_dependencies(path)
	for dep in deps:
		var dep_path = dep.get_slice("::", 0) if dep.find("::") != -1 else dep
		if dep_path.begins_with("res://") and not ResourceLoader.exists(dep_path):
			return false
	return true

static func get_resource(path: String):
	if _cache.has(path):
		return _cache[path]
	if ResourceLoader.exists(path) and _dependencies_ok(path):
		var res = load(path)
		if res:
			_cache[path] = res
		return res
	return null

static func preload_scene(path: String) -> PackedScene:
	var res = get_resource(path)
	if res is PackedScene:
		return res
	return null

static func is_ready() -> bool:
	return _loaded

static func get_cache_size() -> int:
	return _cache.size()

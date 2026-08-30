extends Node

var preloaded_resources: Dictionary = {}
var _valid_paths: Dictionary = {}

const valid := [
	"tscn", "scn", "tres", "res", "gdshader",
	"png", "jpg", "jpeg", "webp",
	"ogg", "wav", "mp3",
	"obj", "fbx", "glb", "gltf", "mesh"
]

func _enter_tree() -> void:
	_preload_dir("res://scripts")
	_preload_dir("res://scenes/objects")
	_preload_dir("res://assets/shaders")
	_preload_dir("res://assets/audio")
	_purge_stale_cache()

func _preload_dir(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var dir = DirAccess.open(path)
	if not dir:
		return
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name != "." and file_name != "..":
			var full_path = path.path_join(file_name)
			if dir.current_is_dir():
				_preload_dir(full_path)
			else:
				var clean_path = full_path
				if clean_path.ends_with(".remap"):
					clean_path = clean_path.trim_suffix(".remap")
				elif clean_path.ends_with(".import"):
					file_name = dir.get_next()
					continue

				var ext = clean_path.get_extension().to_lower()
				if ext in valid:
					_valid_paths[clean_path] = true
					if not preloaded_resources.has(clean_path) and ResourceLoader.exists(clean_path):
						if _dependencies_ok(clean_path):
							ResourceLoader.load_threaded_request(clean_path)
		file_name = dir.get_next()

func _process(_delta: float) -> void:
	for path in _valid_paths.keys():
		if preloaded_resources.has(path):
			continue
		var status = ResourceLoader.load_threaded_get_status(path)
		match status:
			ResourceLoader.THREAD_LOAD_LOADED:
				var res = ResourceLoader.load_threaded_get(path)
				if res:
					preloaded_resources[path] = res
			ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				preloaded_resources[path] = null

func _dependencies_ok(path: String) -> bool:
	var deps = ResourceLoader.get_dependencies(path)
	for dep in deps:
		var dep_path = dep.get_slice("::", 0) if dep.find("::") != -1 else dep
		if dep_path.begins_with("res://") and not ResourceLoader.exists(dep_path):
			return false
	return true

func _purge_stale_cache() -> void:
	var stale_keys = []
	for key in preloaded_resources.keys():
		if not ResourceLoader.exists(key):
			stale_keys.append(key)
	for key in stale_keys:
		preloaded_resources.erase(key)

func clear_cache() -> void:
	preloaded_resources.clear()
	_valid_paths.clear()

func get_resource(path: String):
	if preloaded_resources.has(path):
		return preloaded_resources[path]
	if ResourceLoader.exists(path) and _dependencies_ok(path):
		var res = load(path)
		if res:
			preloaded_resources[path] = res
		return res
	return null

func is_ready() -> bool:
	for path in _valid_paths.keys():
		if not preloaded_resources.has(path):
			return false
	return true

func get_cache_size() -> int:
	return preloaded_resources.size()

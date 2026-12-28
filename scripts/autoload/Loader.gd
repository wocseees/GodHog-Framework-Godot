extends Node

var PreloadedResources: Dictionary = {}
var ValidPaths: Dictionary = {}
var QueuedPaths: Array[String] = []
var WarmupDelay: int = 2

const ValidExtensions := [
	"tres", "res", "gdshader",
	"png", "jpg", "jpeg", "webp",
	"ogg", "wav", "mp3"
]

func _enter_tree() -> void:
	Preloaddir("res://assets/shaders")
	Preloaddir("res://assets/audio")
	for CharScene in ["res://scenes/player/Tails.tscn", "res://scenes/player/Knuckles.tscn"]:
		if ResourceLoader.exists(CharScene) and not ValidPaths.has(CharScene):
			ValidPaths[CharScene] = true
			if not PreloadedResources.has(CharScene) and Dependenciesok(CharScene):
				QueuedPaths.append(CharScene)
	Purgestalecache()
	if QueuedPaths.is_empty():
		set_process(false)

func _exit_tree() -> void:
	QueuedPaths.clear()
	PreloadedResources.clear()
	ValidPaths.clear()

func Preloaddir(Path: String) -> void:
	if not DirAccess.dir_exists_absolute(Path):
		return
	var Dir := DirAccess.open(Path)
	if not Dir:
		return
	Dir.list_dir_begin()
	var FileName := Dir.get_next()
	while FileName != "":
		if FileName != "." and FileName != "..":
			var FullPath := Path.path_join(FileName)
			if Dir.current_is_dir():
				Preloaddir(FullPath)
			else:
				var CleanPath := FullPath
				if CleanPath.ends_with(".remap"):
					CleanPath = CleanPath.trim_suffix(".remap")
				elif CleanPath.ends_with(".import") or CleanPath.ends_with(".uid"):
					FileName = Dir.get_next()
					continue

				var Ext := CleanPath.get_extension().to_lower()
				if Ext in ValidExtensions:
					ValidPaths[CleanPath] = true
					if not PreloadedResources.has(CleanPath) and ResourceLoader.exists(CleanPath):
						if Dependenciesok(CleanPath):
							QueuedPaths.append(CleanPath)
						else:
							PreloadedResources[CleanPath] = null
		FileName = Dir.get_next()

var ActiveThreadedPath: String = ""

func _process(_Delta: float) -> void:
	if WarmupDelay > 0:
		WarmupDelay -= 1
		return
	var SceneTreeRef := get_tree()
	if SceneTreeRef and SceneTreeRef.current_scene and SceneTreeRef.current_scene.name == "LoadingScreen":
		return
	if ActiveThreadedPath != "":
		var Status := ResourceLoader.load_threaded_get_status(ActiveThreadedPath)
		if Status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return
		elif Status == ResourceLoader.THREAD_LOAD_LOADED:
			PreloadedResources[ActiveThreadedPath] = ResourceLoader.load_threaded_get(ActiveThreadedPath)
		else:
			PreloadedResources[ActiveThreadedPath] = null
		ActiveThreadedPath = ""
		return
	while not QueuedPaths.is_empty():
		var Candidate: String = QueuedPaths.pop_front()
		if PreloadedResources.has(Candidate):
			continue
		if ResourceLoader.exists(Candidate) and Dependenciesok(Candidate):
			if Candidate.ends_with(".tscn") or Candidate.ends_with(".res"):
				var ReqErr := ResourceLoader.load_threaded_request(Candidate)
				if ReqErr == OK:
					ActiveThreadedPath = Candidate
					return
			var Res = ResourceLoader.load(Candidate, "", ResourceLoader.CACHE_MODE_REUSE)
			PreloadedResources[Candidate] = Res
		else:
			PreloadedResources[Candidate] = null
		return
	set_process(false)

func Dependenciesok(Path: String) -> bool:
	var Deps := ResourceLoader.get_dependencies(Path)
	for Dep in Deps:
		var DepPath := Dep.get_slice("::", 0) if Dep.find("::") != -1 else Dep
		if DepPath.begins_with("res://") and not ResourceLoader.exists(DepPath):
			return false
	return true

func Purgestalecache() -> void:
	var StaleKeys: Array = []
	for Key in PreloadedResources.keys():
		if not ResourceLoader.exists(Key):
			StaleKeys.append(Key)
	for Key in StaleKeys:
		PreloadedResources.erase(Key)

func Clearcache() -> void:
	PreloadedResources.clear()
	ValidPaths.clear()
	QueuedPaths.clear()
	ActiveThreadedPath = ""
	set_process(false)

func Getresource(Path: String):
	if PreloadedResources.has(Path):
		return PreloadedResources[Path]
	if ActiveThreadedPath == Path:
		var ResThreaded = ResourceLoader.load_threaded_get(Path)
		ActiveThreadedPath = ""
		if ResThreaded:
			PreloadedResources[Path] = ResThreaded
		return ResThreaded
	if ResourceLoader.exists(Path) and Dependenciesok(Path):
		var Res = ResourceLoader.load(Path, "", ResourceLoader.CACHE_MODE_REUSE)
		if Res:
			PreloadedResources[Path] = Res
		return Res
	return null

func Isready() -> bool:
	return QueuedPaths.is_empty() and ActiveThreadedPath == ""

func Getprogress() -> float:
	if ValidPaths.is_empty():
		return 1.0
	return clampf(float(PreloadedResources.size()) / float(ValidPaths.size()), 0.0, 1.0)

func Isdone() -> bool:
	return Isready()

func Loadedresource(Path: String):
	return Getresource(Path)

func Resourcecount() -> int:
	return ValidPaths.size()

func Cachesize() -> int:
	return PreloadedResources.size()

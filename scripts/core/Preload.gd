extends Node
class_name Dseresourcepreloader

static var Cache: Dictionary = {}
static var Loaded: bool = false

static func Preloadall() -> void:
	if Loaded:
		return
	Syncfromloadmanager()
	Loaded = true

static func Syncfromloadmanager() -> void:
	var SceneTreeRef := Engine.get_main_loop() as SceneTree
	if SceneTreeRef == null or SceneTreeRef.root == null:
		return
	var Lm = SceneTreeRef.root.get_node_or_null("LoadManager")
	if Lm == null:
		return
	for Key in Lm.PreloadedResources.keys():
		var Res = Lm.PreloadedResources[Key]
		if Res != null:
			Cache[Key] = Res

static func Scanandload(Path: String) -> void:
	if not DirAccess.dir_exists_absolute(Path):
		return
	var Dir = DirAccess.open(Path)
	if not Dir:
		return
	Dir.list_dir_begin()
	var FileName = Dir.get_next()
	while FileName != "":
		var FullPath = Path + FileName
		if Dir.current_is_dir():
			if FileName != "." and FileName != "..":
				Scanandload(FullPath + "/")
		else:
			var Ext = FileName.get_extension().to_lower()
			if Ext == "import" or Ext == "uid":
				FileName = Dir.get_next()
				continue
			if not Cache.has(FullPath) and ResourceLoader.exists(FullPath):
				if Dependenciesok(FullPath):
					var Res = ResourceLoader.load(FullPath, "", ResourceLoader.CACHE_MODE_REUSE)
					if Res:
						Cache[FullPath] = Res
		FileName = Dir.get_next()

static func Dependenciesok(Path: String) -> bool:
	var Deps = ResourceLoader.get_dependencies(Path)
	for Dep in Deps:
		var DepPath = Dep.get_slice("::", 0) if Dep.find("::") != -1 else Dep
		if DepPath.begins_with("res://") and not ResourceLoader.exists(DepPath):
			return false
	return true

static func Getresource(Path: String):
	if Cache.has(Path):
		return Cache[Path]
	var SceneTreeRef := Engine.get_main_loop() as SceneTree
	if SceneTreeRef and SceneTreeRef.root:
		var Lm = SceneTreeRef.root.get_node_or_null("LoadManager")
		if Lm and Lm.PreloadedResources.has(Path):
			var LmRes = Lm.PreloadedResources[Path]
			if LmRes:
				Cache[Path] = LmRes
			return LmRes
	if ResourceLoader.exists(Path) and Dependenciesok(Path):
		var Res = ResourceLoader.load(Path, "", ResourceLoader.CACHE_MODE_REUSE)
		if Res:
			Cache[Path] = Res
		return Res
	return null

static func Preloadscene(Path: String) -> PackedScene:
	var Res = Getresource(Path)
	if Res is PackedScene:
		return Res
	return null

static func Isready() -> bool:
	return Loaded

static func Cachesize() -> int:
	return Cache.size()

@tool
extends EditorScript
const out := "res://scripts/player/sound_manifest.gd"
const root := "res://assets/audio/"
const foot := "res://assets/audio/sound/footsteps/"
const exts := ["wav", "ogg", "mp3"]
func _run() -> void:
	var lines: Array[String] = []
	lines.append("class_name SoundManifest")
	lines.append("")
	lines.append("static func get_sounds() -> Dictionary:")
	lines.append("\treturn {")
	_scan_sounds(root, lines)
	lines.append("\t}")
	lines.append("")
	lines.append("static func get_footsteps() -> Dictionary:")
	lines.append("\treturn {")
	_scan_footsteps(foot, lines)
	lines.append("\t}")
	var f := FileAccess.open(out, FileAccess.WRITE)
	if f == null:
		push_error("Could not write " + out)
		return
	f.store_string("\n".join(lines) + "\n")
	f.close()
func _scan_sounds(path: String, lines: Array[String]) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var dir := DirAccess.open(path)
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if dir.current_is_dir():
			if file_name != "." and file_name != "..":
				_scan_sounds(path + file_name + "/", lines)
		else:
			var e := file_name.get_extension().to_lower()
			if e in exts:
				var s_name := file_name.get_basename()
				lines.append('\t\t"%s": preload("%s"),' % [s_name, path + file_name])
		file_name = dir.get_next()
func _scan_footsteps(path: String, lines: Array[String]) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var dir := DirAccess.open(path)
	dir.list_dir_begin()
	var material_name := dir.get_next()
	while material_name != "":
		if dir.current_is_dir() and material_name != "." and material_name != "..":
			var mat_path := path + material_name + "/"
			var mat_dir := DirAccess.open(mat_path)
			if mat_dir:
				var entries: Array[String] = []
				mat_dir.list_dir_begin()
				var file_name := mat_dir.get_next()
				while file_name != "":
					var e := file_name.get_extension().to_lower()
					if e in exts:
						entries.append('preload("%s")' % (mat_path + file_name))
					file_name = mat_dir.get_next()
				lines.append('\t\t"%s": [%s],' % [material_name, ", ".join(entries)])
		material_name = dir.get_next()

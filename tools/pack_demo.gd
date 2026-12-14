extends SceneTree
# Offline playable build. Ship only the runtime meshes and scripts.
const DIR = "res://build/AfterClass-v0.5.0/"
func _initialize():
	var dest = ProjectSettings.globalize_path(DIR)
	DirAccess.make_dir_recursive_absolute(dest)
	var pack = PCKPacker.new()
	var files = PackedStringArray(["project.godot","scenes/main.tscn","assets/Xiaoman.glb","assets/Xiaoman_Actor.glb","tests/route.gd","tests/walk.gd"])
	files.append("assets/Father_Actor.glb")
	files.append("assets/Recorder.glb")
	files.append("assets/EastGate.glb")
	files.append("tests/chapters.gd")
	for file in DirAccess.get_files_at("res://scripts"):
		if file.get_extension() in ["gd","gdshader"]:
			files.append("scripts/"+file)
	if pack.pck_start(dest+"AfterClass.pck")!=OK:
		quit(1)
		return
	for file in files:
		if pack.add_file("res://"+file,"res://"+file)!=OK:
			push_error("Missing "+file)
			quit(1)
			return
	if pack.flush()!=OK:
		quit(1)
		return
	var f = FileAccess.open(dest+"Godot-LICENSE.txt",FileAccess.WRITE)
	f.store_line(Engine.get_license_text())
	for part in Engine.get_copyright_info():
		f.store_line(part.name)
		for entry in part.parts:
			f.store_line("\n".join(entry.copyright))
			f.store_line(entry.license)
	for name in Engine.get_license_info():
		f.store_line(name)
		f.store_line(Engine.get_license_info()[name])
	f.close()
	print("PACKED ", files.size(), " files")
	quit()

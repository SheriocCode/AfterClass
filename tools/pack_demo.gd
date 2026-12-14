extends SceneTree
# Build raw assets exactly as the running project opens them. No editor
# cache, reference images, saved games or workstation paths in the PCK.
const Catalog=preload("res://tools/manifest.gd")
const DIR="res://build/AfterClass-v"+Catalog.VERSION+"/"

func fail(reason):
	push_error("Build: "+reason)
	quit(1)

func _initialize():
	if ProjectSettings.get_setting("application/config/version","")!=Catalog.VERSION:
		fail("project.godot and manifest.gd version mismatch")
		return
	var dest=ProjectSettings.globalize_path(DIR)
	if DirAccess.make_dir_recursive_absolute(dest)!=OK:
		fail("cannot create "+dest)
		return
	var pack=PCKPacker.new()
	var files=Catalog.files()
	for path in files:
		if not FileAccess.file_exists("res://"+path):
			fail("missing "+path)
			return
	if pack.pck_start(dest+"AfterClass.pck")!=OK:
		fail("cannot open pack")
		return
	for path in files:
		if pack.add_file("res://"+path,"res://"+path)!=OK:
			fail("failed to add "+path)
			return
	if pack.flush()!=OK:
		fail("cannot flush pack")
		return
	for path in ["assets/fonts/LXGWWenKai-OFL.txt","assets/fonts/SmileySans-OFL.txt","docs/试玩说明.txt"]:
		var full=ProjectSettings.globalize_path("res://"+path)
		if DirAccess.copy_absolute(full,dest+path.get_file())!=OK:
			fail("could not copy "+path)
			return
	var f=FileAccess.open(dest+"Godot-LICENSE.txt",FileAccess.WRITE)
	if not f:
		fail("cannot write license")
		return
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
	print("PACKED ",files.size()," files for ",Catalog.VERSION)
	quit()

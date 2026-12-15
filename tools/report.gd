extends RefCounted
# Compare normalized UTF-8, only rewrite when content changes.
static func up_to_date(path,contents):
	var current=FileAccess.get_file_as_string(path).replace("\r","") if FileAccess.file_exists(path) else ""
	if current==contents:return true
	if "--verify" in OS.get_cmdline_user_args():return false
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))!=OK:return false
	var f=FileAccess.open(path,FileAccess.WRITE)
	if not f:return false
	f.store_string(contents)
	f.close()
	return FileAccess.get_file_as_string(path)==contents

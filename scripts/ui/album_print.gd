extends RefCounted
# Both albums share the local photo directory. A name is acquired once
# per print, even if two different leaves are printed in the same second.
const STOCK="user://相册"

static func print_page(image,prefix,isolated):
	if image==null or image.is_empty():return ""
	var folder="res://.test" if isolated else STOCK
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))!=OK:return ""
	var stamp=Time.get_datetime_string_from_system().replace(":","-")
	var base=folder+"/"+prefix+"_"+stamp
	var count=0
	var path=base+".png"
	while FileAccess.file_exists(path):
		count+=1
		path=base+"_"+str(count)+".png"
	return path if image.save_png(path)==OK else ""

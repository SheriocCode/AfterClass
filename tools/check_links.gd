extends SceneTree
# Source-tree only. Separate from asset_index which audits the contents of
# the actual PCK. Never crawl ignored/private folders or follow web links.
const Pack=preload("res://tools/manifest.gd")
var invalid=[]
var documents=[]
var code=[]
var links=0

func collect(dir,ext,dest):
	for item in DirAccess.get_files_at("res://"+dir):
		if item.get_extension() in ext:dest.append(dir.path_join(item))
	if dir=="" or dir=="assets":return
	for child in DirAccess.get_directories_at("res://"+dir):
		if not child.begins_with(".") and child!="__pycache__":collect(dir.path_join(child),ext,dest)

func verify_path(base,file):
	var path=file.get_slice("#",0).uri_decode().strip_edges()
	if path.is_empty() or path.contains("://") or path.begins_with("mailto:"):return
	var normalized=base.get_base_dir().path_join(path).simplify_path()
	if normalized.begins_with("..") or normalized.is_absolute_path():
		invalid.append("Outside project: "+base+" -> "+path)
		return
	links+=1
	if not FileAccess.file_exists("res://"+normalized) and not DirAccess.dir_exists_absolute("res://"+normalized):
		invalid.append(base+" -> "+path)

func _initialize():
	var link=RegEx.new()
	link.compile("\\]\\(([^)]+)\\)")
	for dir in ["","docs","tools"]:collect(dir,["md"],documents)
	for file in documents:
		var text=FileAccess.get_file_as_string("res://"+file)
		for hit in link.search_all(text):verify_path(file,hit.get_string(1))
	var path=RegEx.new()
	path.compile('res://((?:scripts|shaders|tests|scenes|tools|assets)/[A-Za-z_0-9./-]+\\.(?:tscn|gd|gdshader|glb|png|wav|ttf))\\b')
	for dir in ["","scripts","tests","tools","scenes"]:collect(dir,["gd","tscn","cmd"],code)
	for file in code:
		var raw=FileAccess.get_file_as_string("res://"+file)
		if file.begins_with("scripts/") and file!="scripts/chapters/old_names.gd":
			var old=preload("res://scripts/chapters/old_names.gd")
			if file!="scripts/bookmarks.gd":
				for site in ["大河浦","东寨镇","忻州","七一路","少年宫","北城一中"]:
					if raw.contains(site):invalid.append("Real or retired place in "+file+" / "+site)
			for name in old.BEFORE:
				if raw.contains(name):invalid.append("Earlier cast name in "+file+" / "+name)
		for hit in path.search_all(raw):verify_path(file.get_file(),hit.get_string(1))
	var manual=FileAccess.get_file_as_string("res://docs/试玩说明.txt")
	var release=FileAccess.get_file_as_string("res://tools/release.ps1")
	# Hard-coded path in Invoke-GodotCheck, plus the dynamic capture list.
	for hit in path.search_all(release):verify_path("release.ps1",hit.get_string(1))
	var checks=release.get_slice("$checks = [ordered]@{",1).get_slice("}",0)
	var id=RegEx.new()
	id.compile("(?m)^\\s*([a-z_][a-z_0-9]*)\\s*=")
	if id.search_all(checks).is_empty():invalid.append("Missing GPU checks in release.ps1")
	for hit in id.search_all(checks):verify_path("release.ps1","tests/"+hit.get_string(1)+".gd")
	if not manual.get_slice("\n",0).contains(Pack.VERSION):invalid.append("Update version in docs/试玩说明.txt")
	for file in Pack.files():
		if file.begins_with("tools/") or file.begins_with("assets/archive/") or file.begins_with("assets/incoming/") or file.get_extension() in ["blend","py","md"]:
			invalid.append("Source in package: "+file)
	if invalid.size():
		for item in invalid:push_error(item)
	else:print("REPO_OK docs=",documents.size()," source=",code.size()," refs=",links)
	quit(1 if invalid.size() else 0)

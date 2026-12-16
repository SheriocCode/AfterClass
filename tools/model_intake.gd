extends SceneTree
# Inventory only. Never import, decode textures, modify the source directory,
# upload local art or resolve external URIs in a supplied model.
const Catalog=preload("res://tools/manifest.gd")
const OUT="res://.test/actor-intake.json"

func meta(path):
	var fd=FileAccess.open("res://"+path,FileAccess.READ)
	if not fd or fd.get_length()<=24:return {"issue":"unavailable or incomplete"}
	if fd.get_32()!=0x46546c67 or fd.get_32()!=2 or fd.get_32()!=fd.get_length():return {"issue":"not a complete GLB 2.0"}
	var n=fd.get_32()
	if n<=0 or n>min(16777216,fd.get_length()-20) or fd.get_32()!=0x4e4f534a:return {"issue":"invalid JSON chunk or over 16 MiB"}
	var parsed=JSON.parse_string(fd.get_buffer(n).get_string_from_utf8())
	if not parsed is Dictionary or not parsed.get("meshes") is Array or not parsed.get("accessors") is Array:return {"issue":"missing meshes or accessors"}
	var size=fd.get_length()
	var bytes="%.2f MiB"%(float(size)/1048576.)
	var result={"file":path,"size":bytes,"bytes":size,"triangles":0,"vertices":0,"images":0,"skins":0,"joints":0,"animations":0,"external":0,"extensions":[]}
	for k in ["images","buffers","animations","skins","extensionsUsed"]:
		if not parsed.get(k,[]) is Array:return {"issue":"malformed "+k}
	for k in ["images","animations","skins"]:result[k]=parsed.get(k,[]).size()
	for skin in parsed.get("skins",[]):
		if not skin is Dictionary or not skin.get("joints") is Array:return {"issue":"malformed skin"}
		result.joints+=skin.joints.size()
	for data in parsed.get("images",[])+parsed.get("buffers",[]):
		if not data is Dictionary:return {"issue":"malformed buffer"}
		if data.has("uri") and not str(data.uri).begins_with("data:"):result.external+=1
	for ext in parsed.get("extensionsUsed",[]):
		if ext is String:result.extensions.append(ext.left(64))
	for mesh in parsed.meshes:
		if not mesh is Dictionary or not mesh.get("primitives") is Array:return {"issue":"malformed mesh"}
		for piece in mesh.primitives:
			if not piece is Dictionary or not piece.get("attributes") is Dictionary:return {"issue":"malformed primitive"}
			var pos=piece.attributes.get("POSITION")
			var numbers=[]
			for value in [pos,piece.get("indices",pos)]:
				if not value is float or int(value)!=value or value<0 or value>=parsed.accessors.size():return {"issue":"invalid accessor"}
				var record=parsed.accessors[int(value)]
				if not record is Dictionary or not record.get("count") is float or record.count<0 or record.count>4294967295.:return {"issue":"invalid vertex count"}
				numbers.append(int(record.count))
			result.vertices+=numbers[0]
			if piece.get("mode",4)==4:result.triangles+=floori(numbers[1]/3.)
			elif piece.get("mode",4) in [5,6]:result.triangles+=maxi(numbers[1]-2,0)
			else:result["non_triangles"]=true
	return result

func _initialize():
	var files=[]
	var failed=false
	assert(Catalog.inbox("assets/actors/AfterClass_Name.glb"))
	for f in ["assets/actors/Name.glb","assets/scenes/AfterClass_X.glb","assets/actors/AfterClass_.glb","assets/actors/AfterClass_X/Other.glb","assets/actors/AfterClass_X.png"]:
		assert(not Catalog.inbox(f))
	var live=Catalog.files()
	for folder in ["assets/actors","assets/incoming"]:
		if not DirAccess.dir_exists_absolute("res://"+folder):continue
		for name in DirAccess.get_files_at("res://"+folder):
			var path=folder+"/"+name
			if not (Catalog.inbox(path) or (folder=="assets/incoming" and name.get_extension().to_lower()=="glb")):continue
			if path in live:
				push_error("Incoming model in runtime "+path)
				quit(2)
				return
			var facts=meta(path)
			if facts.has("issue"):
				facts.file=path
				failed=true
			files.append(facts)
			print("UNPACKED ",JSON.stringify(facts))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://.test"))
	var report=FileAccess.open(OUT,FileAccess.WRITE)
	if not report:
		push_error("Cannot create "+OUT)
		quit(2)
		return
	report.store_string(JSON.stringify(files,"\t")+"\n")
	report.close()
	print("INTAKE_REVIEW " if failed else "INTAKE_OK ",files.size()," staged, none in PCK" if not failed else " staged, check the issue field")
	quit(2 if failed else 0)

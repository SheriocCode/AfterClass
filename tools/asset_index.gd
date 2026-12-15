extends SceneTree
# Check raw assets even though .gdignore deliberately disables the editor
# importer. Read GLB headers and accessor counts without allocating their meshes.
const Catalog=preload("res://tools/manifest.gd")
const Prints=preload("res://scripts/ui/sleeve.gd")
const OUTPUT="res://docs/资源目录.md"
var bad=false
var lines=PackedStringArray()
var runtime={}
var libraries={}
var sc_bytes=0
var total=0

func expect(ok,why):
	if not ok:
		bad=true
		push_error("Catalog: "+why)
	return ok

func exists(path):
	return expect(FileAccess.file_exists("res://"+path),path)

func size_of(path):
	var fd=FileAccess.open("res://"+path,FileAccess.READ)
	if not fd:return 0
	return fd.get_length()

func link(path,label=""):
	if label=="":label=path.get_file()
	return "["+label+"](../"+path+")"

func glb(path):
	var file=FileAccess.open("res://"+path,FileAccess.READ)
	if not expect(file and file.get_length()>25,path+" empty GLB"):return [0,0]
	if not expect(file.get_32()==0x46546c67 and file.get_32()==2 and file.get_32()==file.get_length(),path+" corrupt header"):return [0,0]
	var length=file.get_32()
	if not expect(length>0 and length<=file.get_length()-20 and file.get_32()==0x4e4f534a,path+" missing JSON"):return [0,0]
	var data=JSON.parse_string(file.get_buffer(length).get_string_from_utf8())
	if not expect(data is Dictionary and data.get("meshes") is Array and data.get("accessors") is Array,path+" no meshes"):return [0,0]
	var n=0
	for mesh in data.meshes:
		for p in mesh.primitives:
			if not expect(p.get("mode",4)==4 and p.has("attributes"),path+" triangle primitive expected"):continue
			var index=int(p.get("indices",p.attributes.POSITION))
			if expect(index>=0 and index<data.accessors.size(),path+" missing accessor"):
				var count=int(data.accessors[index].count)
				expect(count>0 and count%3==0,path+" incomplete triangle")
				n+=int(count/3.)
	for ref in data.get("images",[])+data.get("buffers",[]):
		expect(not ref.has("uri") or str(ref.uri).begins_with("data:"),path+" requires external content")
	return [data.meshes.size(),n]

func describe(asset,reason,source,builder,runner):
	for f in [asset,source,builder,runner]:exists(f)
	var stats=glb(asset)
	var mib="%.2f MiB"%(size_of(asset)/1048576.)
	lines.append("| %s | %s | %s | %s | %s | %s | %d | %d |"%[reason,link(asset),link(source),link(builder),link(runner),mib,stats[0],stats[1]])

func gather():
	var scan=RegEx.new()
	var rooms=RegEx.new()
	scan.compile('res://(?:assets|shaders|scripts|tests|scenes)/[a-zA-Z0-9_/.-]+\\.(?:glb|ttf|png|webp|tscn|wav|gdshader|gd)\\b')
	rooms.compile('(?:kit|load_set)\\("([A-Za-z0-9_]+)"')
	var pack=Catalog.files()
	for path in pack:
		expect(not runtime.has(path),"duplicate "+path)
		runtime[path]=true
		if exists(path):
			var length=size_of(path)
			expect(length>0,"empty file "+path)
			total+=length
	for path in pack:
		if path.get_extension() not in ["gd","tscn","gdshader","godot"]:continue
		var code=FileAccess.get_file_as_string("res://"+path)
		for hit in scan.search_all(code):
			var dep=hit.get_string().trim_prefix("res://")
			expect(runtime.has(dep),path+" references unpacked "+dep)
		for hit in rooms.search_all(code):
			var title=hit.get_string(1)
			libraries[title]=true
			expect(Catalog.ROOMS.has(title),path+" needs "+title)
	for folder in ["scenes","actors","props","music","fonts"]:
		var folder_res="assets/"+folder
		for each in DirAccess.get_files_at("res://"+folder_res):
			if each.get_extension() in ["wav","glb","ttf","otf","webp","png"]:expect(runtime.has(folder_res+"/"+each),"unlisted resource "+each)
	for file in DirAccess.get_files_at("res://tools/v06/"):
		if file.get_extension()!="blend":continue
		var stem=file.get_basename()
		expect(Catalog.ROOMS.has(stem) or stem in Catalog.ACTORS,"unpaired project "+stem)

func wave(id):
	var title=Catalog.Score.ALL[id]
	var src="assets/music/"+title+".wav"
	var file=FileAccess.open("res://"+src,FileAccess.READ)
	if not expect(file and file.get_length()>=44,title+" missing"):return 0.
	var part=file.get_buffer(44)
	if not expect(part.decode_u32(0)==0x46464952 and part.decode_u16(20)==1 and part.decode_u16(22)==2 and part.decode_u32(24)==24000 and part.decode_u16(34)==16 and part.decode_u32(36)==0x61746164 and part.decode_u32(40)+44==file.get_length(),src+" needs PCM 24 kHz S16 stereo"):return 0.
	var s=part.decode_u32(40)/96000.
	var place="%.1f"%(Catalog.Score.CHANNELS[id]*.1) if id<Catalog.Score.CHANNELS.size() else "配乐"
	var name=Catalog.Score.TITLES[id] if id<Catalog.Score.TITLES.size() else Catalog.Score.SCENES[id-Catalog.Score.TITLES.size()]
	lines.append("| %s | %s | %s | %.2f 秒 |"%[place,name,link(src),s])
	return s

func relate_prints():
	var img=Image.new()
	var sheet=Prints.SHEET.trim_prefix("res://")
	expect(img.load_webp_from_buffer(FileAccess.get_file_as_bytes(Prints.SHEET))==OK,"contact sheet")
	for id in Prints.Book.PAGES:
		expect(Prints.CUTS.count(id)==1,"missing or duplicate frame "+id)
	for i in Prints.CUTS.size():
		expect(Prints.Book.PAGES.has(Prints.CUTS[i]),"unknown frame "+Prints.CUTS[i])
		var cut=Prints.box(i)
		if not expect(Rect2i(Vector2i.ZERO,img.get_size()).encloses(cut),"truncated sheet"):continue
		# Check the picture itself, not just the dimensions of the sheet.
		var lo=1.
		var hi=0.
		for y in range(cut.position.y+9,cut.end.y-9,19):
			for x in range(cut.position.x+9,cut.end.x-9,23):
				var value=img.get_pixel(x,y).get_luminance()
				lo=minf(lo,value)
				hi=maxf(hi,value)
		expect(hi-lo>.035,"blank proof "+Prints.CUTS[i])
	exists("tools/contact_print.gd")
	lines.append("## 取片袋")
	lines.append("")
	lines.append("%s · %d 个书签，%d × %d 像素一格。%s 从对应场景重新取景，%s 负责裁格和反面对白。"%[link(sheet),Prints.CUTS.size(),Prints.FRAME.x,Prints.FRAME.y,link("tools/contact_print.gd"),link("scripts/ui/sleeve.gd")])
	lines.append("")

func startup():
	for name in ["NightBus","Fare"]:
		var path="assets/props/"+name+".png"
		var key="application/boot_splash/image" if name=="NightBus" else "application/config/icon"
		expect(ProjectSettings.get_setting(key,"")=="res://"+path,"project setting "+key)
		var mark=Image.new()
		expect(mark.load_png_from_buffer(FileAccess.get_file_as_bytes("res://"+path))==OK,path)
		expect(mark.get_size()==(Vector2i(840,440) if name=="NightBus" else Vector2i(256,256)),path+" shape")
	exists("tools/cold_start.gd")
	lines.append("## 乘车前")
	lines.append("")
	lines.append("启动用的[末班站牌](../assets/props/NightBus.png)和[车头图标](../assets/props/Fare.png)由 [cold_start.gd](../tools/cold_start.gd) 绘制。引擎启动期间直接读取两张 PNG。")
	lines.append("")

func _initialize():
	gather()
	lines.append("# 放学以后 · 资源目录")
	lines.append("")
	lines.append("版本 %s，用 [清单](../tools/manifest.gd) 和 [检查脚本](../tools/asset_index.gd) 生成。只统计实际导出的网格原型。场景里的重复摆放、镜头剔除、灯光和阴影会影响提交给显卡的数量。"%Catalog.VERSION)
	lines.append("")
	lines.append("## 场景、人物和物件")
	lines.append("")
	lines.append("| 用途 | 运行资源 | 制作源 | 生成脚本 | 接入 | 大小 | 网格 | 三角形 |")
	lines.append("| --- | --- | --- | --- | --- | --- | ---: | ---: |")
	for key in Catalog.ROOMS:
		var part=Catalog.ROOMS[key]
		expect(libraries.has(key),key+" has no loader")
		var src="assets/scenes/"+key+".glb"
		sc_bytes+=size_of(src)
		describe(src,part[1],"tools/v06/"+key+".blend","tools/v06/"+part[0]+".py","scripts/"+part[2]+".gd")
	for key in ["Xiaoman","Father"]:
		describe("assets/actors/"+key+"06.glb","赵小满" if key=="Xiaoman" else "周父","tools/v06/"+key+"06.blend","tools/v06/actors.py","scripts/actors/"+("xiaoman_rig" if key=="Xiaoman" else "father")+".gd")
	describe("assets/actors/Xiaoman.glb","旧版小满预览","tools/Xiaoman.blend","tools/build_xiaoman.py","scripts/actors/xiaoman.gd")
	describe("assets/props/Recorder.glb","操场录音机","tools/Recorder_Decoded.glb","tools/build_recorder.py","scripts/world/court.gd")
	lines.append("")
	lines.append("共 %d 个场景文件，%.2f MiB。生成方法及依赖见 [Blender 制作说明](../tools/v06/README.md)。"%[Catalog.ROOMS.size(),sc_bytes/1048576.])
	lines.append("")
	startup()
	relate_prints()
	lines.append("## 听力机与场景配乐")
	lines.append("")
	lines.append("| 频率 | 题名 | 文件 | 播放时长 |")
	lines.append("| ---: | --- | --- | ---: |")
	var duration=0.
	for id in Catalog.Score.ALL.size():duration+=wave(id)
	lines.append("")
	lines.append("共 %.2f 秒。前六首在听力机中可选。原曲算法见 [music.py](../tools/v06/music.py) 和 [score_suite.py](../tools/v06/score_suite.py)，场景切换和用户音量见 [score.gd](../scripts/audio/score.gd)。"%duration)
	lines.append("")
	lines.append("## 字体")
	lines.append("")
	for name in Catalog.FONTS:
		var src="assets/fonts/"+name
		lines.append("- %s · %.2f MiB"%[link(src),size_of(src)/1048576.])
	lines.append("")
	lines.append("标题四字由 [edition.gd](../scripts/ui/edition.gd) 按笔画采样绘制。发布时两份 OFL 原文另附于程序目录。")
	if not bad:
		var contents="\n".join(lines)+"\n"
		if "--verify" in OS.get_cmdline_user_args():
			expect(FileAccess.file_exists(OUTPUT) and FileAccess.get_file_as_string(OUTPUT).replace("\r","")==contents,"regenerate "+OUTPUT)
		else:
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://docs"))
			var dst=FileAccess.open(OUTPUT,FileAccess.WRITE)
			if expect(dst!=null,"cannot write "+OUTPUT):
				dst.store_string(contents)
				dst.close()
	if not bad:print("ASSETS_OK rooms=",Catalog.ROOMS.size()," GLB=",Catalog.ROOMS.size()+4," runtime=",runtime.size()," MiB=%.2f"%(total/1048576.)," music=%.2f"%duration)
	quit(2 if bad else 0)

extends SceneTree
const Record=preload("res://scripts/chapters/page_store.gd")
const PREFIX="user://afterclass06_test_paperback_"
const PATH=PREFIX+"blink.dat"
var failed=false
func _initialize():call_deferred("run")

func check(value,label):
	if value:return
	failed=true
	push_error("PAGE_FAIL "+label)

func alter(path,mode):
	var bytes=FileAccess.get_file_as_bytes(path)
	if mode=="cut":bytes.resize(147)
	if mode=="flip":bytes[bytes.size()-8]^=0x11
	if mode=="size":bytes.encode_u32(8,0x7fffffff)
	if mode=="index":bytes.encode_u32(12,123)
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_buffer(bytes)
	f.close()

func run():
	var g=preload("res://scripts/main.gd").new()
	g.preview_save=true
	root.add_child(g)
	g.testing=true
	var save=g.saves
	save.prefix=PREFIX
	g.saves.preview(g,"blink")
	g.ui.side_trip=false
	g.ui.history=[["远然","我的那一页。"]]
	save.save(g)
	var bytes=FileAccess.get_file_as_bytes(PATH)
	var v=save.read_page("blink")
	var before=var_to_bytes(v)
	check(not v.is_empty() and v.marks==g.mist.marks.get_data(),"mist loss")
	check(bytes.size()<before.size()/2,"unexpected compression ratio")
	check(save.read_page("blink",true).size()==2,"index unpacked the full record")
	# The actual old Godot store_var encoding. Only write a scratch copy.
	var old_page=v.duplicate(true)
	old_page.erase("term")
	old_page.erase("cast")
	old_page.read.underline=["赵小满","周远，周三来。"]
	old_page.history=[["周远","2014 年，市三中站。"],["报站","下一站，少年宫。"],["赵爷爷","周建平，进来坐。"]]
	var old=PREFIX+"earlier.dat"
	var f=FileAccess.open(old,FileAccess.WRITE)
	f.store_var(old_page,false)
	f.close()
	var digest=FileAccess.get_sha256(old)
	var page=save.read_file(old,"blink",false,true)
	check(page.history[0][1]=="2000 年，县中站。" and page.history[1][1]=="下一站，老书店。","legacy transcript")
	check(page.history[0][0]=="远然" and page.history[2]==["陈爷爷","远万平，进来坐。"],"cast in older transcript")
	check(page.read.underline==["陈小满","远然，周三来。"],"copied line preserves weekday")
	check(FileAccess.get_sha256(old)==digest and Record.read(old,"blink").history==old_page.history,"mutated older file")
	var revision=preload("res://scripts/chapters/old_names.gd")
	var earlier={"cast":1,"history":[["远然",revision.TOWEL]],"read":{"underline":["远然",revision.TOWEL]}}
	revision.page(earlier)
	var towel=preload("res://scripts/chapters/first_coach.gd").AFTER_RIDE[0].split("|")[1]
	check(earlier.history[0]==["远然",towel] and earlier.read.underline==earlier.history[0],"towel stitch in first cast")
	check(revision.translate(revision.TOWEL)==towel and towel.contains("走之"),"towel stitch before rename")
	var marks=PackedByteArray()
	marks.resize(560*315*3)
	for i in 3200:
		marks[(i*427)%marks.size()]=i%247
	var second=marks.duplicate()
	second.resize(540*360*3)
	g.read.recent_pixels=marks
	g.read.recent_to="class"
	g.read.recent_era=2000
	g.read.class_print=second
	g.read.sunspot=true
	save.save(g)
	check(save.read_page("blink").read.recent_pixels==marks and save.read_page("blink").read.class_print==second,"changed pixels")
	var recent=FileAccess.get_file_as_bytes(PATH)
	var backup=FileAccess.get_sha256(PATH+".bak")
	check(FileAccess.get_file_as_bytes(PATH+".bak")==bytes,"no rotation")
	for reason in ["flip","cut","size","index"]:
		f=FileAccess.open(PATH,FileAccess.WRITE)
		f.store_buffer(recent)
		f.close()
		alter(PATH,reason)
		check(Record.read(PATH,"blink").is_empty(),"undetected "+reason)
		var safe=save.read_page("blink")
		check(save.recovered and safe.read==v.read,"lost backup "+reason)
		save.save(g)
		check(FileAccess.get_sha256(PATH+".bak")==backup,"rotated broken data "+reason)
		check(not save.read_page("blink").is_empty() and not save.recovered,"rewrite "+reason)
	g.read.seat_for="door"
	save.remember_walk(g)
	check(save.read_page("blink").read.get("seat_for")=="door","unwritten margin note")
	# A quotation or a station can be changed before the scene ends.
	g.read.tile_elbow=true
	g.read.underline=["远然","空的。"]
	save.remember_note(g,"underline")
	var noted=save.read_page("blink")
	check(not noted.read.has("tile_elbow") and noted.read.underline==g.read.underline and not save.recovered,"uncommitted trigger in quote")
	g.read.erase("underline")
	save.remember_note(g,"underline")
	check(not save.read_page("blink").read.has("underline"),"forgot to erase quote")
	g.read.erase("tile_elbow")
	var original=FileAccess.get_sha256(PATH)
	g.ui.side_trip=true
	g.read.frequency=3
	save.remember_note(g,"frequency")
	g.read.erase("frequency")
	g.read.seat_for="row"
	save.remember_walk(g)
	save.save(g)
	check(FileAccess.get_sha256(PATH)==original,"overwrote main during preview")
	g.ui.side_trip=false
	# A valid packet with an incompatible decision is still not playable.
	var invalid=save.read_page("blink")
	invalid.read.seat_for="bad"
	check(Record.write(PATH,invalid,true),"test injection")
	check(save.read_page("blink").read.seat_for=="door" and save.recovered,"schema check")
	save.save(g)
	var a=save.read_page("blink")
	check(a.read.seat_for=="row" and not save.recovered,"recovery after semantic error")
	for bad in [{"thumbbook":"yes","rail_story":[[],0]},{"thumbbook":true},{"rail_story":42},{"pack_bag":1},{"weigh":false},{"rain_reply":5},{"teastall":"是"},{"lantern":1,"glass_path":[1,3]},{"coach_egg":"dark"}]:
		var record=a.duplicate(true)
		record.read.merge(bad,true)
		check(Record.write(PATH,record,true),"insert a stale note")
		var restored=save.read_page("blink")
		check(not restored.is_empty() and restored.read==a.read and save.recovered,"lost valid backup for "+str(bad))
		save.save(g)
	if failed:
		quit(2)
		return
	print("PAGES_PASS ",before.size()," -> ",bytes.size()," mixed=",recent.size()," archive backup preview checksum images")
	await g.shutdown()

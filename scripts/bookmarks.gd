extends RefCounted
# Each page is independent. Returning to an earlier chapter leaves the other pages intact.
const PAGES=preload("res://scripts/chapters/timetable.gd").PAGES
var prefix="user://afterclass06_"
var index=0
var last_page=""
var pages=[]

func scan(g,qa):
	if qa: prefix="user://afterclass06_test_"
	for id in PAGES:
		var data=read_page(id)
		if not data.is_empty(): pages.append(data if qa else {"id":id,"time":data.time})
	pages.sort_custom(func(a,b):return a.time>b.time)
	if not pages.is_empty(): select(g,0)

func select(g,step):
	if pages.is_empty(): return
	index=posmod(index+step,pages.size())
	g.ui.resume_label=PAGES[pages[index].id]

func read_page(id):
	var path=prefix+id+".dat"
	# Import a compatible 0.5 bookmark only if there is no new page for this chapter.
	if prefix=="user://afterclass06_" and not FileAccess.file_exists(path):
		path="user://afterclass05_"+id+".dat"
	if not FileAccess.file_exists(path): return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>4935000 or f.get_length()<8: return {}
	var data=f.get_var(false)
	if not data is Dictionary or data.get("id")!=id or data.get("version")!=1: return {}
	if not data.get("time") is float or not data.get("history") is Array: return {}
	if not data.get("marks") is PackedByteArray or data.marks.size()!=512*640*4: return {}
	if not data.get("read") is Dictionary or not data.get("wish") in [0,1,2]: return {}
	if data.read.get("seat_for","") not in ["","row","door"]:return {}
	var trip=data.read.get("rail_marks",[])
	if not trip is Array or trip.size()>44 or not data.read.get("rail_wait",false) is bool:return {}
	for arc in trip:
		if not (arc is int or arc is float) or not is_finite(float(arc)) or arc< -1.1 or arc>69.:return {}
	var seen=data.read.get("paper_seen",0)
	var sold=data.read.get("paper_sold",[])
	if not seen is int or seen<0 or seen>7 or not sold is Array or sold.size()>3:return {}
	for i in sold:
		if not i is int or not i in [0,1,2] or sold.count(i)!=1:return {}
	for k in ["paper_torn","paper_bill","paper_wait","sunspot","rubbed","empty_list"]:
		if not data.read.get(k,false) is bool:return {}
	for k in ["heard","truth","praised"]:
		if not data.get(k) is bool: return {}
	for pair in data.history:
		if not pair is Array or pair.size()!=2 or not pair[0] is String or not pair[1] is String: return {}
		if path.begins_with("user://afterclass05_"):
			for part in 2:pair[part]=translate_old(pair[part])
	return data

# Only strings in a legacy transcript are migrated. The old .dat stays intact.
static func translate_old(words):
	var places={"市三中至少年宫":"和平街至图书大厦","市青少年宫":"七一路画室","下一站，少年宫":"下一站，图书大厦",
		"市三中站":"和平街站","市三中":"北城一中","少年宫":"画室","三中东门":"北城东门",
		"2014":"2020","2016":"2022","2006":"2012","二〇一四":"二〇二〇","二〇〇六":"二〇一二",
		"十年":"四年","十二月十二号":"十二月十一号","十二月十五日":"十二月十四日"}
	for source in places:words=words.replace(source,places[source])
	return words

func save(g):
	if g.ui.side_trip or not g.phase in PAGES: return
	var data={"id":g.phase,"time":Time.get_unix_time_from_system(),"version":1,
		"marks":g.mist.marks.get_data(),"history":g.ui.history,"read":g.read,"wish":g.wish,
		"heard":g.heard,"truth":g.truth,"praised":g.praised}
	write_data(g,data)

func remember_walk(g):
	# Update only the margin notes of this run's last committed page. Never
	# turn a mid-cutscene position into a checkpoint or modify version 0.5.
	if g.ui.side_trip or last_page=="" or not PAGES.has(last_page):return
	var data=read_page(last_page)
	if data.is_empty():return
	if g.read.has("frequency"):data.read.frequency=g.read.frequency
	else:data.read.erase("frequency")
	if g.read.has("underline"):data.read.underline=g.read.underline
	else:data.read.erase("underline")
	for field in g.read:
		# Dict.dot and Dict["key"] can produce different key types in Godot.
		if not (field is String or field is StringName):continue
		var key=String(field)
		if key.begins_with("west_") or key.begins_with("paper_") or key in ["sunspot","seat_for","recent_era","recent_to","recent_pixels","recent_frame"]:data.read[key]=g.read[field]
	write_data(g,data)

func write_data(g,data):
	var path=prefix+data.id+".dat"
	var f=FileAccess.open(path+".part",FileAccess.WRITE)
	if f:
		f.store_var(data,false)
		f.flush()
		var ok=f.get_error()==OK
		f.close()
		if ok and DirAccess.rename_absolute(path+".part",path)==OK:
			g.ui.bookmark=PAGES[data.id]
			last_page=data.id
			return
	g.ui.tip("本章进度未能保存",5.)

func resume(g):
	if pages.is_empty(): return
	var data=read_page(pages[index].id)
	if data.is_empty():
		g.ui.resume_label="无法读取这一页，请换一页"
		return
	g.heard=data.heard
	g.truth=data.truth
	g.praised=data.praised
	g.wish=data.wish
	g.ui.history=data.history.duplicate(true)
	g.read=data.read.duplicate()
	g.ui.replay.picked=g.read.underline.duplicate() if g.ui.replay.safe_quote(g.read.get("underline")) else []
	g.ui.title=false
	g.ui.bookmark=PAGES[data.id]
	last_page=data.id
	g.mist.marks.set_data(512,640,false,Image.FORMAT_RGBA8,data.marks)
	g.mist.tex.update(g.mist.marks)
	restore(g,data.id)
	g.ui.tip(g.ui.bookmark+"    ·    Tab 回看",3.)
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func preview(g,id):
	g.ui.side_trip=true
	g.ui.title=false
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if id=="stop":
		if not g.last_bus.body: g.last_bus.install(g)
		g.last_bus.begin(g)
		return
	restore(g,id)
	g.ui.tip(g.spots[id][2]+"    ·    H 提示",5.)

func restore(g,id):
	g.snd.silent=true
	if id=="bus":
		g.term.scene(g,"bus")
		g.place(Vector3(100.653,0,1.35),g.spots.bus[0])
	elif id in ["newmate","duty","rank","ride","girl","camera","lastdesk"]:
		g.term.scene(g,id)
	elif id=="goodbye":
		g.term.scene(g,"camera")
		g.place(Vector3(101.431,0,1.543),Vector3(100.619,1.159,-1.38))
	elif id in ["bags","swipe","walkout"]:g.night.enter(g,id)
	elif id=="soda":g.stage_scene("pavilion_day")
	elif id=="proof":g.stage_scene("dawn_day")
	elif id=="breakfast":g.meal.enter(g)
	elif id=="dorm":g.dorm.enter(g)
	elif id=="blink":g.sunny.enter(g)
	elif id=="player":
		restore_winter(g,"window")
		for parent in g.room.parents: parent.hide()
		g.stage_scene("seek_day")
		g.dad.hide()
	elif id=="slip":
		g.report.enter(g)
	elif id in ["palace","racks","snack"]:
		g.term.scene(g,"ride")
		g.stage_scene({"palace":"palace_day","racks":"back_foyer_day","snack":"later"}[id])
	else:
		restore_winter(g,"monday" if id=="exhibit" else id)
		if id=="exhibit": g.stage_scene("spring_day")
	g.notices.update(g)
	g.pending=id
	g.set_phase(id,false)
	g.snd.silent=false
	g.snd.fx("paper",-14)

func restore_winter(g,id):
	g.term.scene(g,"girl")
	g.ui.date_time=0.
	g.mist.show()
	g.room.arrange_fruit(true)
	g.room.book.position=Vector3(-2.77,.722,.15)
	g.girl.hold_item=""
	g.girl.position=Vector3(-2.78,0,.575)
	g.place(Vector3(-2.42,0,.96),Vector3(-2.78,1.18,.575))
	var n=["podium","window","roll","return","father","monday"].find(id)
	if n>=1:
		g.stage_scene("meeting")
	if n>=2:
		for parent in g.room.parents: parent.hide()
		g.stage_scene("yard")
	if n>=3: g.stage_scene("cut")
	if n>=4:
		g.room.orange.hide()
		g.room.barrier.set_deferred("disabled",true)
		g.room.hall_end.set_deferred("disabled",false)
		g.room.tubes[0].light_energy=.24
		g.room.tubes[1].light_energy=.51
		g.stage_scene("outside")
	if n>=5: g.stage_scene("new_day")

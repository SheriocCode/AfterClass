extends RefCounted
# Each page is independent. Returning to an earlier chapter leaves the other pages intact.
const PAGES=preload("res://scripts/chapters/timetable.gd").PAGES
const Record=preload("res://scripts/chapters/page_store.gd")
const Names=preload("res://scripts/chapters/old_names.gd")
const CURRENT="user://afterclass06_"
const LEGACY="user://afterclass05_"
var prefix=CURRENT
var recovered=false
var index=0
var last_page=""
var pages=[]
# A bookmark just written in the active run is not in the title index yet.
var written=[]

func scan(g,qa):
	# Photo tests and story runs both visit the shop. A single shot must not
	# replace tomorrow's bookmark while we are reading yesterday's route.
	if qa:
		prefix="user://afterclass06_test_"
		var flags=OS.get_cmdline_user_args()
		if "--route" in flags or "--shots" in flags or "--check-saves" in flags:
			prefix+="story_%x_"%ProjectSettings.globalize_path("res://").hash()
	pages.clear()
	written.clear()
	index=0
	g.ui.resume_label=""
	g.ui.sleeve.attach(self)
	var verify="--check-saves" in OS.get_cmdline_user_args()
	# Visiting a chapter from the map never opens another save picker.
	if g.preview_save and not verify:return
	var full=qa and verify and not g.preview_save
	for id in PAGES:
		var data=read_page(id,not full)
		if not data.is_empty():pages.append(data if full else {"id":id,"time":data.time})
	pages.sort_custom(func(a,b):return a.time>b.time)
	if not pages.is_empty():select(g,0)

func select(g,step):
	if pages.is_empty(): return
	index=posmod(index+step,pages.size())
	g.ui.resume_label=PAGES[pages[index].id]

func read_page(id,brief=false):
	recovered=false
	if not PAGES.has(id):return {}
	var path=prefix+id+".dat"
	for name in [path,path+".bak"]:
		var data=read_file(name,id,brief,false)
		if data.is_empty():continue
		recovered=name!=path
		return data
	# The 0.5 files are read-only. Never read them from QA or preview saves.
	if prefix==CURRENT and not FileAccess.file_exists(path) and not FileAccess.file_exists(path+".bak"):
		return read_file(LEGACY+id+".dat",id,brief,true)
	return {}

func read_file(path,id,brief,legacy):
	var data=Record.read(path,id,brief)
	if data.is_empty():return {}
	if brief and data.size()==2 and data.get("time") is float and is_finite(data.time):return data
	if not data is Dictionary or data.get("id")!=id or data.get("version")!=1: return {}
	if not data.get("time") is float or not is_finite(data.time) or not data.get("history") is Array:return {}
	if not data.get("marks") is PackedByteArray or data.marks.size()!=512*640*4: return {}
	if not data.get("read") is Dictionary or not data.get("wish") in [0,1,2]: return {}
	if not preload("res://scripts/play/three_seconds.gd").valid(data.read):return {}
	if not preload("res://scripts/audio/tin_keys.gd").valid(data.read):return {}
	if not preload("res://scripts/play/noon_work.gd").valid(data.read):return {}
	if not preload("res://scripts/play/pendulum.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/first_coach.gd").valid(data.read):return {}
	if not preload("res://scripts/play/rail_lines.gd").check(data.read):return {}
	if not preload("res://scripts/play/raindrops.gd").valid(data.read):return {}
	if not preload("res://scripts/play/two_doors.gd").valid(data.read):return {}
	if data.read.has("fish_by") or data.read.has("fish_grid") or data.read.has("paw_mark"):
		if not preload("res://scripts/play/grid_fish.gd").new().valid(data.read):return {}
	if data.read.has("glass_path") and (not data.read.get("lantern") is bool or not data.read.lantern or preload("res://scripts/play/mirror_path.gd").picked(data.read)<0):return {}
	if not preload("res://scripts/chapters/before_snow.gd").valid(data.read):return {}
	if not preload("res://scripts/play/winter_hands.gd").valid(data.read):return {}
	if not preload("res://scripts/play/light_writing.gd").valid(data.read):return {}
	if not preload("res://scripts/play/sun_basket.gd").valid(data.read):return {}
	if not preload("res://scripts/play/field_play.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/first_milk.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/behind_gate.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/creek_day.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/two_spoons.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/one_inch.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/borrowed_oven.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/second_landing.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/before_boarding.gd").valid(data.read,id):return {}
	if not preload("res://scripts/chapters/late_summer.gd").valid(data.read):return {}
	if not preload("res://scripts/play/petals.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/noodle_day.gd").valid(data.read):return {}
	if not preload("res://scripts/play/night_table.gd").valid(data.read):return {}
	if not preload("res://scripts/play/custard.gd").valid(data.read):return {}
	if not preload("res://scripts/play/cold_pipe.gd").valid(data.read):return {}
	if not preload("res://scripts/play/jar_light.gd").valid(data.read):return {}
	if not preload("res://scripts/play/pick.gd").valid(data.read):return {}
	if not preload("res://scripts/play/little_sun.gd").valid(data.read):return {}
	if not preload("res://scripts/play/seed_face.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/byway.gd").valid(data.read):return {}
	if not preload("res://scripts/play/shops.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/steam_traces.gd").valid(data.read):return {}
	if not preload("res://scripts/play/slipstream.gd").valid(data.read):return {}
	if not preload("res://scripts/play/pennants.gd").valid(data.read):return {}
	if not preload("res://scripts/chapters/three_oclock.gd").valid(data.read):return {}
	if data.read.has("pouch_way"):
		if not preload("res://scripts/play/waybill.gd").valid(data.read.pouch_way):return {}
		if not data.read.get("pouch_route") is bool or not data.read.pouch_route:return {}
	else:data.read.erase("pouch_route")
	var keep=data.read.get("pouch_keep","")
	if not keep is String or (keep!="" and not keep in preload("res://scripts/play/things.gd").OBJECT):return {}
	if not preload("res://scripts/ui/map_ink.gd").valid(data.read.get("map_marks",[])):return {}
	if data.read.has("eve_paper") and not preload("res://scripts/play/rosette.gd").valid(data.read.eve_paper):return {}
	if data.read.get("eve_message","call") not in ["call","note"]:return {}
	if data.read.has("slate_keep") and (not data.read.slate_keep is int or data.read.slate_keep not in [0,1,2,3]):return {}
	if data.read.get("seat_for","") not in ["","row","door"]:return {}
	for field in ["recent_pixels","west_negative","class_print","charcoal"]:
		if data.read.has(field) and not data.read[field] is PackedByteArray:return {}
	if data.read.has("recent_pixels") and data.read.recent_pixels.size()!=560*315*3:return {}
	if data.read.has("class_print") and data.read.class_print.size()!=540*360*3:return {}
	if data.read.get("west_negative",PackedByteArray()).size() not in [0,702*468]:return {}
	if data.read.has("recent_era"):
		if data.read.recent_era not in [2000,2006,2020,2026]:return {}
		if data.read.recent_era>=2020:data.read.recent_era-=20
	if data.read.get("recent_to","me") not in ["me","class"]:return {}
	var trip=data.read.get("rail_marks",[])
	if not trip is Array or trip.size()>44 or not data.read.get("rail_wait",false) is bool:return {}
	for arc in trip:
		if not (arc is int or arc is float) or not is_finite(float(arc)) or arc< -1.1 or arc>69.:return {}
	if data.read.has("flight") and data.read.flight not in preload("res://scripts/play/airflow.gd").OUTCOMES:return {}
	var drawn=data.read.get("glide_line",[])
	if not drawn is Array or drawn.size()>38:return {}
	for pt in drawn:
		if not pt is Vector2 or not pt.is_finite() or absf(pt.x)>34. or pt.y<-.16 or pt.y>104.:return {}
	if not data.read.get("alongside",false) is bool or not data.read.get("sortie",0) is int:return {}
	if data.read.get("sortie",0)<0 or data.read.get("sortie",0)>100:return {}
	var covered=data.read.get("covered",0)
	var opened=data.read.get("opened",0)
	if not covered is int or covered<0 or covered>7 or not opened is int or (opened&covered)!=opened:return {}
	var response=data.read.get("front_reply",0)
	if not response is int or response<0 or response>2:return {}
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
		if data.get("term")!=2000:
			for part in 2:pair[part]=translate_old(pair[part],legacy)
	data.term=2000
	Names.page(data)
	return data

# Only strings in a legacy transcript are migrated. The old .dat stays intact.
static func translate_old(words,legacy=true):
	# Only convert an early release's 2006 flashback when this is a 0.5 file.
	if legacy:
		words=words.replace("2006","1992").replace("二〇〇六","一九九二")
		words=words.replace("十年","四年").replace("十二月十二号","十二月十五号").replace("十二月十五日","十二月十八日")
	var places={"市三中至少年宫":"县中至老书店","市青少年宫":"后街口画室","下一站，少年宫":"下一站，老书店",
		"市三中站":"县中站","市三中":"县第一中学","少年宫":"画室","三中东门":"县中东门",
		"2014":"2000","2016":"2002","二〇一四":"二〇〇〇","2012":"1992","二〇一二":"一九九二",
		"2020":"2000","2021":"2001","2022":"2002","2026":"2006","二〇二六":"二〇〇六","二〇二〇":"二〇〇〇",
		"和平街":"县中","图书大厦":"老书店","北城一中":"县第一中学","七一路":"后街口","太原":"省城","忻州":"县里"}
	for source in places:words=words.replace(source,places[source])
	return words

func snapshot(g):
	return {"cast":Names.EDITION,"term":2000,"id":g.phase,"time":Time.get_unix_time_from_system(),"version":1,
		"marks":g.mist.marks.get_data(),"history":g.ui.history,"read":g.read,"wish":g.wish,
		"heard":g.heard,"truth":g.truth,"praised":g.praised}

func save(g):
	if g.ui.side_trip or not g.phase in PAGES:return
	write_data(g,snapshot(g))

# Optional scenes may finish between two full story checkpoints.
const MARGINS=["fan_","jar_","peach_","photo_","batch_","bean_","loft_","creek_","fair_","feast_","field_","grove_","husk_","lane_","mill_","noon_","north_","paper_","pipe_","porter_","patch_","pouch_","shade_","south_","tile_","town_","west_","yard_"]
func margin_page(g):
	if g.ui.side_trip or last_page=="" or not PAGES.has(last_page):return {}
	return read_page(last_page)

# These controls also work during dialogue or an unfinished activity.
# Its temporary flags must never escape into the last completed checkpoint.
func remember_note(g,key):
	if key not in ["frequency","underline"]:return
	var data=margin_page(g)
	if data.is_empty():return
	if g.read.has(key):data.read[key]=g.read[key]
	else:data.read.erase(key)
	write_data(g,data)

func remember_walk(g,window=false):
	# Commit a finished optional activity without moving the checkpoint.
	var data=margin_page(g)
	if data.is_empty():return
	if window and g.phase=="lastglass" and g.read.has("sill_pair"):
		data.marks=g.mist.marks.get_data()
		data.read["sill_pair"]=g.read.sill_pair
	for field in g.read:
		# Dict.dot and Dict["key"] can produce different key types in Godot.
		if not (field is String or field is StringName):continue
		var key=String(field)
		if MARGINS.any(func(beginning):return key.begins_with(beginning)) or key in ["rail_story","thumbbook","map_marks","covered","opened","sunspot","seat_for","recent_era","recent_to","recent_pixels","recent_frame","glide_line","alongside","flight","sortie","oldbib","shuttle","signout","racquet","invite"]:
			data.read[key]=g.read[field]
	write_data(g,data)

func write_data(g,data):
	if g.ui.side_trip or not PAGES.has(data.id):return
	var path=prefix+data.id+".dat"
	var rotate=FileAccess.file_exists(path) and not read_file(path,data.id,false,false).is_empty()
	if Record.write(path,data,rotate):
		if data.id not in written:written.append(data.id)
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
	restore_data(g,data)
	g.ui.tip(("已找回上一份   " if recovered else "")+g.ui.bookmark+"    ·    Tab 回看",5. if recovered else 3.)

func restore_data(g,data,as_guest=false,enter_room=true):
	# The scene preview owns its own copy of every mutable record.
	g.ui.side_trip=as_guest
	g.heard=data.heard
	g.truth=data.truth
	g.praised=data.praised
	g.wish=data.wish
	g.ui.history=data.history.duplicate(true)
	g.read=data.read.duplicate(true)
	g.ui.replay.picked=g.read.underline.duplicate() if g.ui.replay.safe_quote(g.read.get("underline")) else []
	g.ui.title=false
	g.ui.bookmark=PAGES[data.id]
	last_page="" if as_guest else data.id
	g.mist.marks.set_data(512,640,false,Image.FORMAT_RGBA8,data.marks)
	g.mist.tex.update(g.mist.marks)
	if enter_room:restore(g,data.id)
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
	g.ui.date_card=""
	g.ui.date_time=.0
	if id=="bus":
		g.term.scene(g,"bus")
		g.place(Vector3(100.653,0,1.35),g.spots.bus[0])
	elif id in ["newmate","duty","rank","ride","girl","camera","lastdesk"]:
		g.term.scene(g,id)
	elif id=="watchdesk":g.clocks.enter(g)
	elif id=="eaves":g.drizzle.enter(g)
	elif id in ["sendoff","mailbox"]:g.station.enter(g,id)
	elif id in ["noontable","reopen"]:g.market.enter(g,id=="reopen")
	elif id in ["northyard","snowcut","nightline","firelight","yardmeal","midnight"]:g.eve.enter(g,id)
	elif id in ["blackrag","raincheck"]:g.june.enter(g,id)
	elif id=="goodbye":
		g.term.scene(g,"camera")
		if g.read.has("photo_timer"):
			g.place(g.graduation.SIDE,g.spots.goodbye[0])
		else:
			g.place(Vector3(101.431,0,1.543),g.spots.goodbye[0])
	elif id in ["bags","swipe","walkout"]:g.night.enter(g,id)
	elif id=="soda":g.stage_scene("pavilion_day")
	elif id in ["terminal","send_17"]:g.lab.enter(g,id)
	elif id=="proof":g.stage_scene("dawn_day")
	elif id=="breakfast":g.meal.enter(g)
	elif id=="oldfair":g.fair.enter(g)
	elif id=="backhill":g.field.enter(g)
	elif id=="longstreet":g.town.enter(g)
	elif id=="beanmorning":g.beans.land.enter(g)
	elif id=="waterlane":g.creek.land.enter(g)
	elif id=="dorm":g.dorm.enter(g)
	elif id=="studio":g.studio.arrive(g)
	elif id=="peachyard":g.peach.land.enter(g)
	elif id=="moonoven":g.batch.land.enter(g)
	elif id=="halfstorey":g.loft.land.enter(g)
	elif id=="stand":g.pe.enter(g)
	elif id in ["village","apricot","hill","homebus"]:g.north.enter(g,id)
	elif id=="blink":g.sunny.enter(g)
	elif id=="gatehouse":
		restore_winter(g,"window")
		g.porter.land.enter(g)
	elif id=="player":
		restore_winter(g,"window")
		for parent in g.room.parents: parent.hide()
		g.stage_scene("seek_day")
		g.dad.hide()
	elif id=="slip":
		g.report.enter(g)
	elif id=="dub":g.stage_scene("dub_day")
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
	if id=="podium":g.stage_scene("chair")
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

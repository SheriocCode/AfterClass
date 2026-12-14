extends RefCounted
# Each page is independent. Returning to an earlier chapter leaves the other pages intact.
const PAGES={
	"newmate":"一  新同桌","duty":"二  值日生","rank":"三  月考","ride":"四  星期六","girl":"五  家长会那天",
	"podium":"讲台上的周老师", "window":"家长进校", "roll":"六  第七排",
	"return":"三班门口", "father":"校门外的雪", "monday":"七  换座",
	"camera":"八  毕业照","lastdesk":"尾声  放学以后"
}
var prefix="user://afterclass05_"
var index=0
var pages=[]

func scan(g,qa):
	if qa: prefix="user://afterclass05_test_"
	for id in PAGES:
		var data=read_page(id)
		if not data.is_empty(): pages.append(data)
	pages.sort_custom(func(a,b):return a.time>b.time)
	if not pages.is_empty(): select(g,0)

func select(g,step):
	if pages.is_empty(): return
	index=posmod(index+step,pages.size())
	g.ui.resume_label=PAGES[pages[index].id]

func read_page(id):
	var path=prefix+id+".dat"
	if not FileAccess.file_exists(path): return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if not f or f.get_length()>2200000 or f.get_length()<8: return {}
	var data=f.get_var(false)
	if not data is Dictionary or data.get("id")!=id or data.get("version")!=1: return {}
	if not data.get("time") is float or not data.get("history") is Array: return {}
	if not data.get("marks") is PackedByteArray or data.marks.size()!=512*640*4: return {}
	if not data.get("read") is Dictionary or not data.get("wish") in [0,1,2]: return {}
	for k in ["heard","truth","praised"]:
		if not data.get(k) is bool: return {}
	for pair in data.history:
		if not pair is Array or pair.size()!=2 or not pair[0] is String or not pair[1] is String: return {}
	return data

func save(g):
	if not g.phase in PAGES: return
	var data={"id":g.phase,"time":Time.get_unix_time_from_system(),"version":1,
		"marks":g.mist.marks.get_data(),"history":g.ui.history,"read":g.read,"wish":g.wish,
		"heard":g.heard,"truth":g.truth,"praised":g.praised}
	var path=prefix+g.phase+".dat"
	var f=FileAccess.open(path+".part",FileAccess.WRITE)
	if f:
		f.store_var(data,false)
		f.flush()
		var ok=f.get_error()==OK
		f.close()
		if ok and DirAccess.rename_absolute(path+".part",path)==OK:
			g.ui.bookmark=PAGES[g.phase]
			return
	g.ui.tip("本章进度未能保存",5.)

func resume(g):
	if pages.is_empty(): return
	var data=pages[index]
	g.heard=data.heard
	g.truth=data.truth
	g.praised=data.praised
	g.wish=data.wish
	g.ui.history=data.history.duplicate(true)
	g.read=data.read.duplicate()
	g.ui.title=false
	g.ui.bookmark=PAGES[data.id]
	g.snd.silent=true
	g.mist.marks.set_data(512,640,false,Image.FORMAT_RGBA8,data.marks)
	g.mist.tex.update(g.mist.marks)
	if data.id in ["newmate","duty","rank","ride","girl","camera","lastdesk"]:
		g.term.scene(g,data.id)
	else:
		restore_winter(g,data.id)
	g.pending=data.id
	g.set_phase(data.id,false)
	g.snd.silent=false
	g.snd.fx("paper",-14)
	g.ui.tip(g.ui.bookmark+"    ·    Tab 回看",3.)
	if not g.testing: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func restore_winter(g,id):
	g.term.scene(g,"girl")
	g.ui.date_time=0.
	g.mist.show()
	g.room.orange.get_child(-1).hide()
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

extends RefCounted
# Can be checked before loading a single mesh. References come from the
# same constant maps used by main. No handwritten duplicate dialogue list.
const Valley=preload("res://scripts/ui/river_map.gd")
const Tube=preload("res://scripts/play/cold_pipe.gd")
const Flat=preload("res://scripts/chapters/second_landing.gd")
const Scenario=preload("res://scripts/chapters/scenario.gd")
const Book=Scenario.Book
const Atlas=preload("res://scripts/chapters/atlas_data.gd")
const Kit=preload("res://scripts/play/things.gd")
const OUTPUT="res://docs/场次与分歧.md"
const Market=preload("res://scripts/chapters/market_day.gd")
const Work=Market.Work
const Lab=preload("res://scripts/chapters/computer_class.gd")
const Way=Lab.Way
const Ticket=preload("res://scripts/chapters/students_ticket.gd")
const July=preload("res://scripts/ui/july_copy.gd")
const Coach=preload("res://scripts/chapters/first_coach.gd")
const Rain=preload("res://scripts/chapters/rain_walk.gd")
const Drip=Rain.Yard.WALK
const Essay=preload("res://scripts/chapters/cat_essay.gd")
const Glow=preload("res://scripts/chapters/small_light.gd")
const Beam=Glow.Rule
const WetNote=preload("res://scripts/ui/wet_note.gd")
const Ringer=preload("res://scripts/chapters/clock_street.gd")
const Beat=Ringer.Beat
const Slip=preload("res://scripts/ui/clock_stub.gd")
const Disk=preload("res://scripts/ui/soft_disk.gd")
const Lunch=preload("res://scripts/ui/lunch_copy.gd")
var replies={}
var failures=[]
var cue_names={}
var choices=[]
var anchors={}
var gear={}
var actors={}
var counts={}
var seen={}
var destinations={}
var chapter={}
var outputs=PackedStringArray()

func require(condition,note):
	if not condition:failures.append(str(note))
	return condition

func numbers(choices_count,refs,phases):
	var total=0
	for stops in Book.STOPS:total+=stops.size()
	return {"chapters":Book.CHAPTERS.size(),"phases":phases,"stops":total,"pages":Book.PAGES.size(),
		"actions":Kit.USES.size(),"items":Kit.OBJECT.size(),"people":Atlas.THREAD.size(),
		"choices":choices_count,"cues":refs,"places":Atlas.PLACES.size(),"walkable":phases-Book.RIDING.size()}

func source(file):
	return FileAccess.get_file_as_string("res://scripts/"+file+".gd").replace("\r","")

func cues_for(file,method,prefix="",all_names=false):
	var text=source(file)
	var fragment=text.split("\nfunc "+method+"(",true,1)
	if not require(fragment.size()==2,"No dispatcher "+file+"."+method):return
	var table=fragment[1].split("\nfunc ",true,1)[0]
	var names=RegEx.new()
	names.compile('"([a-z][a-z0-9_]*)"')
	for line in table.split("\n"):
		var l=line.strip_edges()
		if not all_names and not (l.begins_with('"') or l.begins_with("if cmd") or l.begins_with("elif cmd")):continue
		for hit in names.search_all(l.get_slice(":",0)):
			var k=prefix+hit.get_string(1)
			cue_names[k]=file

func register_events():
	cues_for("main","cue")
	cues_for("main","late_cue")
	cues_for("main","stage_scene")
	cues_for("chapters/semester","event")
	cues_for("chapters/north_lane","event","north_")
	cues_for("chapters/garden","event","patch_")
	cues_for("chapters/behind_gate","event","grove_")
	cues_for("chapters/blue_day","event","tile_")
	cues_for("chapters/noodle_day","event","mill_")
	cues_for("chapters/sundown","event","husk_")
	cues_for("chapters/before_boarding","event","parcel_")
	cues_for("chapters/late_summer","event","shade_")
	cues_for("chapters/byway","event","lane_")
	cues_for("chapters/fair_day","event","fair_")
	cues_for("chapters/town_day","event","town_")
	cues_for("chapters/first_milk","event","bean_")
	cues_for("chapters/creek_day","event","creek_")
	cues_for("chapters/second_landing","event","loft_")
	cues_for("chapters/one_inch","event","sample_")
	cues_for("chapters/two_spoons","event","syrup_")
	cues_for("chapters/borrowed_oven","event","batch_")
	cues_for("chapters/three_oclock","event","south_")
	cues_for("chapters/field_day","event","field_")
	cues_for("chapters/upper_path","event","field_")
	cues_for("chapters/eve","event")
	cues_for("chapters/snow_day","event","yard_")
	cues_for("chapters/before_snow","event","porter_")
	cues_for("chapters/last_bowl","event","feast_")
	cues_for("chapters/market_day","event")
	cues_for("chapters/clock_street","event")
	cues_for("chapters/cat_essay","event")
	cues_for("chapters/rain_walk","event")
	cues_for("chapters/first_coach","event")
	cues_for("chapters/computer_class","event")

func check_lines(s,id,rows,owner):
	var people=[]
	var events=[]
	var i=0
	var spoken=0
	var previous=""
	var key=owner+" / "+id
	require(rows.size()>0,"Empty scene "+key)
	for row in rows:
		i+=1
		var at=key+" #"+str(i)
		if row is Array:
			if not require(row.size()==4 and row.all(func(v):return v is String and not v.strip_edges().is_empty()),"Bad choice "+at):continue
			require(i==rows.size(),"Choice discards the lines after it "+at)
			require(row[2]!=row[3] and row[0]!=row[1],"Ambiguous choice "+at)
			for j in 2:require(s.lines.has(row[j+2]),"Dangling choice "+at+" -> "+row[j+2])
			choices.append([id,previous,row,owner])
			continue
		if not require(row is String and not row.is_empty(),"Bad row "+at):continue
		if row.begins_with("!"):
			var cue=row.substr(1)
			if require(cue_names.has(cue),"Unknown cue "+row+" in "+at):
				events.append(cue)
				seen[cue]=true
			continue
		var pieces=row.split("|")
		if not require(pieces.size()==2 and pieces[0].strip_edges()!="" and pieces[1].strip_edges()!="","Expected speaker|text in "+at):continue
		if not pieces[0] in people:people.append(pieces[0])
		previous=pieces[0]+" 「"+pieces[1]+"」"
		spoken+=1
	actors[id]=people
	counts[id]=[spoken,events]

func check_graph(s):
	for note in s.errors:failures.append(note)
	destinations=Book.routes()
	for i in Book.CHAPTERS.size():
		for id in Book.CHAPTERS[i].split(" ",false):
			require(not chapter.has(id),"Repeated phase "+id)
			chapter[id]=i
			require(s.points.has(id),"No action point "+id)
			if id not in Book.ENDINGS:require(destinations.has(id),"Missing exit "+id)
	for origin in destinations:
		require(s.points.has(origin) or s.lines.has(origin),"Unknown entrance "+origin)
		var unique={}
		for stop in destinations[origin]:
			require(chapter.has(stop),"Unknown destination "+origin+" -> "+stop)
			require(not unique.has(stop),"Duplicate edge "+origin+" -> "+stop)
			unique[stop]=true
		require(s.next.get(origin)==destinations[origin][0],"Wrong default "+origin)
	var reached={}
	var stack=[Book.CONTENTS[0][0]]
	while stack.size():
		var here=stack.pop_back()
		if reached.has(here):continue
		reached[here]=true
		stack.append_array(destinations.get(here,[]))
	for id in chapter:
		# The two cards are alternatives in the same schoolyard.
		require(reached.has(id) or id=="rewind","Unreachable phase "+id)
		var cursor=id
		var walked={}
		while cursor not in Book.ENDINGS and s.next.has(cursor) and not walked.has(cursor):
			walked[cursor]=true
			cursor=s.next[cursor]
		require(cursor in Book.ENDINGS,"Blocked default route at "+id+" -> "+cursor)

func check_folds(owner,entries):
	var sheets=Atlas.sheets(owner,entries,"school")
	var expected=Atlas.FOLDS.get(owner,[])
	require(sheets.size()==maxi(1,expected.size()) and sheets.size()<=5,"Unknown paper fold "+owner)
	for i in sheets.size():
		var item=sheets[i]
		var size=item[1]-item[0]
		require(size>0 and size<=7 and (i>0 or item[0]==0),"Story strip too long or incomplete "+owner)
		if i<expected.size():require(entries[item[0]][0]==expected[i][0] and item[2]!="","Folds out of order "+owner)

func check_data(s):
	for row in Atlas.PLACE:
		for key in row[0].split(" ",false):
			require(chapter.has(key) and not anchors.has(key),"Unknown or duplicate date "+key)
			anchors[key]=[row[1],row[2]]
	for row in Kit.DAYS:
		var list=row[1].split(" ",false)
		for item in list:require(Kit.OBJECT.has(item),"Unknown carried item "+item)
		for key in row[0].split(" ",false):
			require(chapter.has(key) and not gear.has(key),"Unknown or duplicate day "+key)
			gear[key]=list
	for id in chapter:
		require(anchors.has(id),"Missing date "+id)
		require(gear.has(id),"Missing pocket list "+id)
	for id in Atlas.QUESTION:require(Book.PAGES.has(id) or id=="stop","Unreachable map question "+id)
	for id in Book.PAGES:require(Atlas.QUESTION.has(id),"Missing map question "+id)
	var cast={}
	var slips=preload("res://scripts/chapters/paper_trail.gd")
	var guide=preload("res://scripts/ui/threads.gd")
	for id in Atlas.SHORT:require(Atlas.QUESTION.has(id) and Atlas.SHORT[id]!="","Unused short label "+id)
	require(Atlas.MOODS.size()==Book.STOPS.size(),"Each chapter needs a horizon")
	var readers=[]
	for n in Book.STOPS.size():
		readers.append(Book.CONTENTS[n][2])
		check_folds(Book.CONTENTS[n][2],Book.STOPS[n])
	for i in Atlas.THREAD.size():
		readers.append(Atlas.THREAD[i][0])
		check_folds(Atlas.THREAD[i][0],guide.entries(i))
	for site in Atlas.PLACES:
		if site[1]=="":continue
		readers.append(site[0])
		check_folds(site[0],Array(site[1].split(" ",false)).map(func(key):return [key]))
	for owner in Atlas.FOLDS:require(owner in readers,"No chapter, person or place for "+owner)
	for person in Atlas.THREAD:
		require(not cast.has(person[0]),"Repeated map name "+person[0])
		cast[person[0]]=true
		var links={}
		for key in person[2].split(" ",false):
			require(not links.has(key) and Atlas.QUESTION.has(key),"Unknown or duplicate scene on "+person[0]+" / "+key)
			links[key]=true
		if person.size()>3:
			for id in person[3]:
				var note=slips.find(person[3][id])
				require(links.has(id) and not note.is_empty() and (note.entry==id or guide.stop_for(note.entry)==id),"Misplaced invitation on "+person[0]+" / "+id)
		for id in Atlas.ANGLE.get(person[0],{}):
			require(links.has(id),"Unused question on "+person[0]+" / "+id)
	for name in Atlas.ANGLE:require(cast.has(name),"Unlisted reader "+name)
	for id in s.points:
		var p=s.points[id]
		require(p.size()==4 and p[0] is Vector3 and p[0].is_finite() and p[1] is String and p[2] is String and (p[3]>0 or (id in Book.RIDING and p[3]==0 and not p[2].is_empty())),"Invalid spot "+id)
	for id in Kit.USES:
		var act=Kit.USES[id]
		for key in act[0].split(" ",false):
			var visit={"read":{"cap":true,"red_loop":true},"phase":key,"west":{"active":key=="west"}}
			require((key=="west" or gear.has(key)) and act[1] in Kit.carry(visit),"Unavailable "+act[1]+" for "+id+" / "+key)
		check_lines(s,"I · "+id,act[6],"scripts/play/things.gd")

func check_anchors(s):
	# Consumer files are discovered from code. Don't maintain a second hand
	# list of every line, and don't let raw Chinese prose be used as a key.
	var rx=RegEx.new()
	rx.compile('scenario\\.anchor\\((?:g\\.)?timeline,\\s*"([a-z_0-9]+)"\\)')
	var lookup=RegEx.new()
	lookup.compile('timeline\\.find\\(\\s*"[^"!]*\\|')
	var files=[]
	preload("res://tools/manifest.gd").scan("scripts","gd",files)
	files.sort()
	for path in files:
		var content=FileAccess.get_file_as_string("res://"+path)
		require(lookup.search(content)==null,"Prose as a dialogue key in "+path)
		for found in rx.search_all(content):
			var k=found.get_string(1)
			require(s.anchors.has(k),"Unknown reply anchor "+k+" in "+path)
			if not replies.has(k):replies[k]=[]
			if path not in replies[k]:replies[k].append(path)
	for k in s.anchors:
		var record=s.anchors[k]
		require(s.lines.has(record[0]) and s.lines[record[0]].count(record[1])==1,"Lost or repeated line "+k+" in "+record[0])
		require(replies.has(k),"Unused reply anchor "+k)
	for name in ["hold_chalk","offer_return","may_first","after_may","leave_seats","bead_four","bead_five","bead_other","seam_page","seam_fold","seam_spoons"]:
		require(s.lines.has(name),"Missing insert "+name)
	for who in ["help_out","give_chalk"]:
		if s.lines.has(who):require(s.lines[who].size()==1,"Action drops extra text "+who)
	for route in Work.LABEL:
		require(Market.AFTER.has(route) and Market.TONIGHT.has(route) and Work.NOTICE.has(route) and Lunch.TITLE.has(route) and Lunch.BEFORE.has(route) and Lunch.LATER.has(route),"Missing market response "+route)
		if route!="guest":
			var id="plan_"+route
			require(Work.RESULT.has(route) and s.lines.has(id) and not s.lines[id].is_empty() and s.lines[id][-1]=="!shop_july","Market plan cannot rejoin summer "+id)
		if Market.AFTER.has(route):check_lines(s,"after."+route,Market.AFTER[route],s.origins.noontable)
		if Market.TONIGHT.has(route):check_lines(s,"night."+route,Market.TONIGHT[route],s.origins.noontable)
	if s.lines.has("offer_return") and s.lines.has("lastglass"):
		require(s.lines.lastglass.has("!end") and s.lines.lastglass[-1]=="!end","Market visit must replace the end of lastglass")
	if s.lines.has("after_may"):
		require(s.lines.after_may.has("!north_summer"),"Missing July invitation")

func check_lab(s):
	var chapter_path=s.origins.get("terminal","scripts/chapters/computer_class.gd")
	for name in ["lab_intro","lab_close","lab_keep","lab_give","lab_retry","send_17","terminal"]:
		require(s.lines.has(name),"Missing computer scene "+name)
	for name in ["lab_keep","lab_give"]:
		require(s.lines.has(name) and not s.lines[name].is_empty() and s.lines[name][-1]=="!lab_end","No bell after "+name)
	if s.lines.has("lab_close"):require(s.lines.lab_close.has("!dawn_day"),"Missing next period after computer class")
	if s.lines.has("send_17"):require(not s.lines.send_17.is_empty() and s.lines.send_17[-1] is Array and s.lines.send_17[-1].slice(2)==["lab_keep","lab_give"],"Broken presentation choice")
	if s.lines.has("terminal"):
		var rows=s.lines.terminal
		var sequence=["!lab_walk","!lab_steps","!lab_dark","!lab_paperwork","!lab_rows","!lab_lift"]
		var prev=-1
		for key in sequence:
			var at=rows.find(key)
			require(at>prev and rows.count(key)==1,"Wrong keyboard cue order "+key)
			prev=at
	for result in Way.RESULT:
		if require(Lab.FIRST.has(result) and Disk.TURN.has(result),"Missing walk response "+result):
			check_lines(s,"lab."+result,Lab.FIRST[result],chapter_path)
	for cut in Way.CUTS:
		if require(Lab.WORKSHOP.has(cut) and Disk.NAME.has(cut) and Disk.WORD.has(cut),"Missing showing "+cut):
			check_lines(s,"report."+cut,[Lab.WORKSHOP[cut]],chapter_path)
		if cut!="private" and require(Lab.SHOW.has(cut),"No image at "+cut):check_lines(s,"project."+cut,Lab.SHOW[cut],chapter_path)
	for setting in [0,1,-1]:
		var key=Lab.Register.kind(setting)
		if require(Lab.Register.RESPONSES.has(key) and Lab.Register.DECEMBER.has(key),"No blank form branch "+key):
			check_lines(s,"form."+key,Lab.Register.RESPONSES[key],"scripts/play/blank_form.gd")
			check_lines(s,"receipt."+key,Lab.Register.DECEMBER[key],"scripts/play/blank_form.gd")

func lab_report(s):
	outputs.append("")
	outputs.append("## 十七号机")
	outputs.append("")
	outputs.append("十月底，两个人用一副方向键。表格里的路线从[同一对起点和砖路](../scripts/play/two_doors.gd)走出来，接到[微机课台本](../scripts/chapters/computer_class.gd)和[错题本](../scripts/ui/soft_disk.gd)。可以中途松手。上台前能回原机重走，仍以最后一次为准。")
	outputs.append("")
	outputs.append("| 键盘留下的路 | 例子 | 一起讲时她选的画 | 远然自己讲 |")
	outputs.append("| --- | --- | --- | --- |")
	var first=PackedByteArray(Way.solve(0,Way.start(0)))
	var walks=[[],[PackedByteArray([0,0,0,0,0,1,1])],[PackedByteArray([0,0,0,0,0,3])],[first]]
	for same in [false,true]:walks.append([first,PackedByteArray(Way.solve(1,Way.start(1),same))])
	for index in walks.size():
		var strips=walks[index]
		var r={"lab_keys":strips,"lab_copy":"give"}
		var name=Way.result(r)
		require(Way.valid(r) and name==Way.RESULT[index],"Keyboard example no longer reaches "+Way.RESULT[index])
		var line=Disk.note(r)
		var steps=[]
		for keys in strips:
			var arrows=""
			for d in keys:arrows+=Way.ARROW[d]
			steps.append(arrows)
		r.lab_copy="keep"
		outputs.append("| %s | %s | %s | %s |"%[line[1],"接着上学".join(steps) if steps else "把键盘让给她",line[0],Disk.note(r)[0]])
	outputs.append("")
	outputs.append("选择「"+s.lines.send_17[-1][0]+"」或「"+s.lines.send_17[-1][1]+"」。到了十二月，车间电话之后的小满会接着讲。")
	outputs.append("")
	for cut in Way.CUTS:outputs.append("- "+Disk.NAME[cut]+"　"+Lab.WORKSHOP[cut].get_slice("|",1))
	outputs.append("")
	outputs.append("另一条支线来自[登记样表](../scripts/play/blank_form.gd)。上台前还可以去别的电脑改。放下样表不写，不替玩家补出一张。")
	outputs.append("")
	outputs.append("| 样表 | 当时 | 家长会前 |")
	outputs.append("| --- | --- | --- |")
	for setting in [0,1,-1]:
		var key=Lab.Register.kind(setting)
		outputs.append("| %s | %s | %s |"%[{"blank":"留空","rows":"另起一行","wide":"越过纸边"}[key],Lab.Register.RESPONSES[key][0].get_slice("|",1),Lab.Register.DECEMBER[key][0].get_slice("|",1)])

func check_clock(s):
	var path=s.origins.get("watchdesk","scripts/chapters/clock_street.gd")
	for id in ["take_watch","watchdesk","clock_door","clock_then","clock_school","bell_unhook","nap_old","nap_new"]:
		require(s.lines.has(id),"Missing watchmaker scene "+id)
	for key in ["watchdesk","clock_door"]:
		require(s.next.get(key)=="noontable" and s.next.get("take_watch")=="watchdesk","Cannot return the clock from "+key)
	require("watchdesk" in destinations.get("noontable",[]),"Clock not reachable before chalk")
	var expected={"clock_door":"!clock_back","bell_unhook":"!clock_back","take_watch":"!clock_day","watchdesk":"!clock_test","plan_nap":"!clock_nap"}
	for id in expected:require(s.lines.has(id) and s.lines[id].count(expected[id])==1,"Watchmaker cue "+expected[id]+" missing from "+id)
	if s.lines.has("clock_school"):
		var wall=s.lines.clock_school
		require(wall.count("!clock_same")==1 and wall.count("!clock_loose")==1 and wall.find("!clock_same")<wall.find("!clock_loose"),"Missing reset after class signal")
	for series in [Beat.DIAL,Beat.FACE,Beat.SEAT,Beat.WORDS,Ringer.SALE,Ringer.JUNE,Ringer.WAIT,Ringer.PHOTO,Slip.NOTES,Slip.RESPONSES]:
		require(series.size()==Beat.TIMES.size(),"Unmatched alarm time")
	for row in Way.CUTS+[""]:
		if require(Ringer.WINDOWS.has(row),"Missing window for "+row):check_lines(s,"clock.window."+row,Ringer.WINDOWS[row],path)
	if not failures.is_empty():return
	for i in Beat.TIMES.size():
		var k=str(Beat.TIMES[i])
		var info={"watch_time":Beat.TIMES[i]}
		require(Beat.valid(info) and Beat.index(info)==i and Slip.back(info)!=Slip.RESPONSES[i],"Forgot the early stub at "+k)
		info.noon_voice="help"
		require(Slip.back(info)==Slip.RESPONSES[i] and Slip.note(info)==Slip.NOTES[i],"Wrong lunch at "+k)
		check_lines(s,"clock.lunch."+k,Ringer.SALE[i],path)
		check_lines(s,"clock.last."+k,Ringer.JUNE[i],path)
		check_lines(s,"clock.echo."+k,Ringer.WAIT[i],path)
		check_lines(s,"clock.photo."+k,[Ringer.PHOTO[i]],path)

func clock_report():
	outputs.append("")
	outputs.append("## 对街的钟")
	outputs.append("")
	outputs.append("主路照常去挂小黑板。可选的去处在门上方，或从 G 的旧菜站进入修表铺。两条回来的路都保留椅子、算珠和针脚。从珠帘出去，取钟单空着，回来还可以再试。")
	outputs.append("")
	outputs.append("窗边那张图取决于十月。第一次见小满的人从最后一行开始。")
	outputs.append("")
	outputs.append("| 十七号机 | 五月从对面看 |")
	outputs.append("| --- | --- |")
	for cut in Way.CUTS+[""]:outputs.append("| %s | %s |"%[Disk.NAME[cut] if cut!="" else "没有上机记录",Ringer.WINDOWS[cut][0].get_slice("|",1)])
	outputs.append("")
	outputs.append("在[工作台](../scripts/play/alarm_hand.gd)上下调铜片，可以请小满帮忙。五次过中线后由[摆动规则](../scripts/play/pendulum.gd)判定。只在按下确认挂回去时记录时间，[取钟单](../scripts/ui/clock_stub.gd)和[对街台本](../scripts/chapters/clock_street.gd)共读这一笔。饭铃在挂牌时响，跟小满写哪种周日计划分开算。")
	outputs.append("")
	outputs.append("| 饭铃 | 吃饭时 | 毕业照 | 五年后回去看钟 | 等到换班 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	for i in Beat.TIMES.size():
		outputs.append("| %s | %s | %s | %s | %s |"%[Beat.DIAL[i],Ringer.SALE[i][0].get_slice("|",1),Ringer.PHOTO[i].get_slice("|",1),Ringer.JUNE[i][0].get_slice("|",1),Ringer.WAIT[i][0].get_slice("|",1)])
	outputs.append("")
	outputs.append("县中绿钟的修理单可单独读。十月踮过脚的玩家能认出躲在分针后面的红针。全墙对表后，离开这一段必须恢复指针、光线、视角和报时声。")

func check_fish(s):
	for key in ["calico","porchcat"]:
		if not require(s.lines.has(key) and s.points.has(key),"Cat encounter missing "+key):return
		require(not s.next.has(key),"Cat encounter displaced the next page "+key)
	for key in ["grid_play","grid_skip","ink_end","duty"]:
		if not require(s.lines.has(key) and not s.lines[key].is_empty(),"Byline missing "+key):return
	require(s.lines.grid_play.back()=="!grid_paper" and s.lines.grid_skip.back()=="!paw_name","Both byline routes must rejoin the lesson")
	require(s.lines.calico.back()=="!paw_chit" and s.lines.ink_end.back()=="!release","Unfinished receipt or paper")
	var labels=Essay.Rule.NAMES
	var marks=Essay.Cat.SIGNERS
	var entries={"name":Essay.NAMES,"award":Essay.RECEIVED,"saturday":Essay.AFTER,"return":Essay.YEARS}
	if not require(labels.size()==Essay.TEASERS.size(),"Missing score-day reply"):return
	for i in labels.size():check_lines(s,"cat.rank"+str(i),[Essay.TEASERS[i]],s.origins.calico)
	for k in entries:
		var row=entries[k]
		if not require(row.size()==(labels.size() if k=="name" else marks.size()),"Missing cat dialogue "+k):continue
		for i in row.size():check_lines(s,"cat."+k+str(i),row[i],s.origins.calico)

func fish_report():
	outputs.append("")
	outputs.append("## 猫的理想")
	outputs.append("")
	outputs.append("值日接过蓝笔。横竖两点连线，封住格子就再画一次。[三张开局](../scripts/play/grid_fish.gd)都能换先手。`fish_by` 记谁署名，`fish_grid` 只记下完的一局。没有替猫起名可以照样领稿费。")
	outputs.append("")
	outputs.append("| 署名 | 值日后 | 月考点名 |")
	outputs.append("| --- | --- | --- |")
	for i in Essay.NAMES.size():
		var name=Essay.Rule.NAMES[i] if i!=Essay.Rule.PAW else "空着"
		outputs.append("| %s | %s | %s |"%[name,Essay.NAMES[i][0].get_slice("|",1),Essay.TEASERS[i].get_slice("|",1)])
	outputs.append("")
	outputs.append("三号窗口柱子下可以敲木板。`paw_mark` 按接住爪子的那一栏填写。在[小摊](../scripts/chapters/semester.gd)多听一段话，毕业四年后再回教室，后墙根的箱子上多了一只[猫](../scripts/world/canteen_cat.gd)。错过食堂，可以直接去读榜。")
	outputs.append("")
	outputs.append("| 领条签名 | 早读以后 | 冷面摊 | 空教室 |")
	outputs.append("| --- | --- | --- | --- |")
	for i in Essay.Cat.SIGNERS.size():
		outputs.append("| %s | %s | %s | %s |"%[Essay.Cat.SIGNERS[i],Essay.RECEIVED[i][0].get_slice("|",1),Essay.AFTER[i][0].get_slice("|",1),Essay.YEARS[i][0].get_slice("|",1)])
	outputs.append("")
	outputs.append("联调时看[稿费和回话](../scripts/chapters/cat_essay.gd)、[错题本里的一局](../scripts/ui/paw_page.gd)、[全局面回归](../tests/grid_fish.gd)和[两次敲木箱](../tests/cat.gd)。")

func check_lamp(s):
	if not require(s.lines.has("lantern") and s.points.has("lantern") and not s.lines.lantern.is_empty() and s.lines.lantern.back()=="!glass_show","Missing lantern entry"):return
	require(not s.next.has("lantern"),"The projector must return to the lectern")
	var file=s.origins.lantern
	var letters={"first":Glow.FIND,"before":Glow.THANKS,"mother":Glow.MEETING,"may":Glow.IN_MAY,"later":Glow.IN_JUNE}
	for seq in letters:
		var outcomes=letters[seq]
		if not require(outcomes.size()==Beam.END[Beam.LAST].size(),"Lantern replies "+seq):continue
		for i in outcomes.size():check_lines(s,"lamp."+seq+str(i),outcomes[i],file)
	for page in Beam.OBJECTS.size():
		var ends=Beam.END[page]
		require(ends.size()==Beam.SIGN[page].size(),"Lantern targets "+str(page))
		require(Beam.ray(page,Beam.OPEN[page]).end<0,"Projector starts solved")
		var found=[]
		for bits in Beam.count(page):
			var hit=Beam.ray(page,bits).end
			if hit>=0 and not hit in found:found.append(hit)
		require(found.size()==ends.size(),"Unreachable window "+str(page))
	require(Beam.WINDOWS.size()==Beam.END[Beam.LAST].size(),"Missing lantern tag")

func lamp_report():
	outputs.append("")
	outputs.append("## 谁来接")
	outputs.append("")
	outputs.append("家长会前，第一排的[投影仪](../scripts/world/slide_lamp.gd)能用，直接上讲台会错过。三张[投影片](../scripts/ui/acetate.gd)的镜片朝向一起写入 `glass_path`。中途关灯仍可再来，选哪扇窗都能回到讲台。")
	outputs.append("")
	outputs.append("| 最后一束光 | 当时 | 散会时 | 五一抬桌子 | 四年后从北窗看 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	for j in Beam.SIGN[Beam.LAST].size():
		outputs.append("| %s | %s | %s | %s | %s |"%[Beam.SIGN[Beam.LAST][j],Glow.FIND[j][0].get_slice("|",1),Glow.MEETING[j][0].get_slice("|",1),Glow.IN_MAY[j][0].get_slice("|",1),Glow.IN_JUNE[j][0].get_slice("|",1)])
	outputs.append("")
	outputs.append("修改时可对照[分支台词](../scripts/chapters/small_light.gd)、[镜面反射](../scripts/play/mirror_path.gd)、[抽取登记表](../scripts/play/wait_light.gd)和[逐窗回归](../tests/lamps.gd)。")

func check_eaves(s):
	var file=s.origins.get("eaves","scripts/chapters/rain_walk.gd")
	for id in ["rain_join","rain_home","rain_sign","eaves","raincheck","rain_meet","rain_mail"]:
		require(s.lines.has(id),"Missing umbrella scene "+id)
	if not failures.is_empty():return
	require(destinations.get("raincheck")==["lastdesk","eaves"] and s.next.get("rain_join")=="eaves","Umbrella entry")
	for id in ["raincheck","rain_home","sendoff","mailbox"]:require(s.next.get(id)=="lastdesk","No way back from "+id)
	for id in ["raincheck","rain_home","sendoff","mailbox"]:
		require(s.lines[id].count("!adult_day")==1,"Unreturned from rain "+id)
	var move=s.lines.eaves
	require(s.lines.rain_join.count("!rain_day")==1 and move.count("!rain_start")==1 and move.count("!rain_song")==1 and move.find("!rain_song")>move.find("!rain_start"),"Broken shelter entry")
	var promise=move.back() if not move.is_empty() else null
	require(promise is Array and promise.slice(2)==["rain_meet","rain_mail"],"Two promises required")
	for key in ["meet","mail"]:
		var answer=s.lines["rain_"+key]
		var event="!rain_"+key
		var trip=Coach.ARRIVE[key]
		require(trip[0] in destinations.get("eaves",[]) and s.next.get(trip[0])=="lastdesk","Unreachable coach "+key)
		require(answer.count(event)==1 and answer.count("!"+trip[1])==1 and answer.find(event)<answer.find("!"+trip[1]) and "!adult_day" not in answer,"Unwritten promise "+key)
		check_lines(s,"rain.later."+key,Rain.LATER[key],file)
	require(s.lines.sendoff.front()=="!coach_board" and s.lines.sendoff.count("!coach_board")==1,"Missing coach at the platform")
	require(July.NOTE.size()==Coach.Case.HOLD.size() and July.LETTER.size()==(1<<Coach.Mail.WEIGHT.size()),"Incomplete coach notes")
	for page in July.NOTE+July.LETTER:require(page.size()==4 and not "" in page,"Incomplete note on the back")
	for row in Coach.ON_KNEES:require(row.size()>=3,"Missing coach dialogue")
	for i in Coach.ON_KNEES.size():check_lines(s,"coach.lap."+str(i),Coach.ON_KNEES[i],s.origins.sendoff)
	check_lines(s,"coach.later",Coach.AFTER_RIDE,s.origins.sendoff)
	check_lines(s,"coach.paper",Coach.ENCLOSED,s.origins.mailbox)
	check_lines(s,"coach.mail",Coach.POSTAGE,s.origins.mailbox)
	require(Coach.ON_KNEES.size()==Coach.Case.HOLD.size() and Coach.AFTER_RIDE.size()==Coach.ON_KNEES.size(),"Lost a passenger memory")
	require(Coach.ENCLOSED.size()==Coach.Mail.WEIGHT.size() and Coach.POSTAGE.size()==Coach.Mail.VALUES.size(),"Missing mail content")
	for id in ["pack_bag","weigh","coach_seat","teastall","coach_notice"]:
		require(not s.next.has(id) and s.lines.has(id) and s.points.has(id),"Station activity replaced departure "+id)
	for id in ["sendoff","mailbox"]:
		var action="!coach_roll" if id=="sendoff" else "!coach_drop"
		var rows=s.lines[id]
		require(rows.count(action)==1 and rows.find(action)<rows.find("!adult_day"),"Lost departure "+id)
	for id in ["pack_bag","weigh"]:
		var action="!coach_pack" if id=="pack_bag" else "!coach_weigh"
		require(s.lines.has(id) and s.lines[id].count(action)==1 and s.lines[id].back()==action,"Lost station game "+id)
	for wet in Drip.LINE.size():check_lines(s,"rain.sleeves."+str(wet),Drip.LINE[wet],file)

func check_tickets(s):
	if not require(s.lines.has("thumbbook") and s.points.has("thumbbook") and s.lines.thumbbook.count("!leaf_begin")==1 and s.lines.thumbbook.back()=="!leaf_begin","Missing ticket book at desk"):return
	require(not s.next.has("thumbbook"),"Ticket book cannot prevent the return to the desk")
	var owner=s.origins.thumbbook
	var path=Ticket.Road.new()
	var written={}
	for i in Ticket.Road.SKEL.size():
		check_lines(s,"ticket.height."+str(i),Ticket.WINDOWS[i],owner)
		check_lines(s,"ticket.wait."+str(i),Ticket.WAIT[i],owner)
		path.shape(Ticket.Road.SKEL[i])
		require(path.region()==i,"No matching pencil stroke")
		for j in Ticket.Road.STOPS.size():
			path.wait_at(path.pos(Ticket.Road.STOPS[j]))
			var row=Ticket.later({"rail_story":path.record()})
			if not require(path.stop()==j and row.size()==3 and not "" in row,"Lost ticket answer"):continue
			require(not written.has(row[0]),"Duplicate ticket answer")
			written[row[0]]=true
			check_lines(s,"ticket.postcard.%d.%d"%[i,j],[row[0]],owner)
	require(written.size()==9,"Expected the nine replies")

func ticket_report():
	outputs.append("")
	outputs.append("## 借你一格")
	outputs.append("")
	outputs.append("[窗户两边](../scripts/chapters/steam_traces.gd)各记一件做过的事。← 翻家里的，→ 翻同桌的。F 敲两下，在车票前一张留印。直接 E 离开照常接上正篇。片尾拿近按 ↑ 或 ↓ 读其余的。没有经历过的地方不补写。")
	outputs.append("")
	outputs.append("在三〇六放完影戏，朝床单看可以给查寝的留糖，低头看纸船可以给小满留座。正篇里留过座，毕业那天再到木凳旁问过她，才会知道右边窗上那只篮筐的位置。两回都只用看向那只船，按 E。")
	outputs.append("")
	outputs.append("在最后一张双人桌，摸桌缝前后都能翻[小满的车票](../scripts/chapters/students_ticket.gd)。[铅笔线](../scripts/play/rail_lines.gd)两头归到钉子上，中间九个落脚点的平均高度决定她看见什么。远然站在断口前、中间或后面，影响窗前的一句话和片尾的背面。纸上存 %d 个落脚高度和一处会合位置，能重放 %d 页。按 X 先放回，走到窗边之前还可以再来。"%[Ticket.Road.N,Ticket.Road.LAST+1])
	outputs.append("")
	outputs.append("| 笔迹 | 站在 | 小满想起 | 玻璃上的回话 | 翻面 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	var path=Ticket.Road.new()
	for i in Ticket.Road.SKEL.size():
		path.shape(Ticket.Road.SKEL[i])
		for j in Ticket.Road.STOPS.size():
			path.wait_at(path.pos(Ticket.Road.STOPS[j]))
			var row=Ticket.later({"rail_story":path.record()})
			outputs.append("| %s | %s | %s | %s | %s |"%[["晾衣绳","气窗","车棚"][path.region()],["路口","食品站","下一站"][path.stop()],Ticket.WINDOWS[path.region()][0].get_slice("|",1),row[0].get_slice("|",1),row[1]+row[2]])
	outputs.append("")
	outputs.append("开场坐过窗边、送站时留下铅笔盒、信里带上七路小册，各自还能接上不同的一句。参看[桌上操作](../scripts/play/thumb_game.gd)、[逐页画稿](../scripts/ui/rail_picture.gd)和[片尾重放](../scripts/ui/rail_print.gd)。")

func coach_report(s):
	outputs.append("")
	outputs.append("## 七月的车站")
	outputs.append("")
	outputs.append("[行李台与邮政代办所](../scripts/chapters/first_coach.gd)共用[同一座车站](../scripts/world/coach_yard.gd)。两天都能到茶摊、看长椅上的留言、找价目表后面的信。有笔的话，在长椅边坐一会。只去车门或邮筒也能把照片交出去，不会补发没有经手的物件。台本的东门约定决定来的是哪一天。")
	outputs.append("")
	outputs.append("| 从东门出发 | 进入 | 可以先做 | 离开 | 回到 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	for j in 2:
		var path=s.lines.eaves.back()
		var exit=Coach.ARRIVE[path[j+2].trim_prefix("rain_")][0]
		var game="pack_bag" if exit=="sendoff" else "weigh"
		outputs.append("| %s | `%s` | %s | %s | `%s` |"%[path[j],exit,s.points[game][1],s.points[exit][1],s.next[exit]])
	outputs.append("")
	outputs.append("### 留在膝头的一件")
	outputs.append("")
	outputs.append("[装箱](../scripts/play/case_game.gd)必须放进画夹和外套，填满箱子再挑一件留下。按[摆放规则](../scripts/play/bag_tiles.gd)存六件东西各自的位置和方向。没有装进箱子的那件决定车上要抱什么。")
	outputs.append("")
	outputs.append("| 留在外面 | 合箱时 | 回到课桌 | 行李签背后 |")
	outputs.append("| --- | --- | --- | --- |")
	for i in Coach.Case.HOLD.size():
		var words=Coach.ON_KNEES[i]
		outputs.append("| %s | %s | %s | %s |"%[Coach.Case.NAMES[i+2],words[2].get_slice("|",1),Coach.AFTER_RIDE[i].get_slice("|",1),July.NOTE[i][0]])
	outputs.append("")
	outputs.append("### 贴在信角的第一张")
	outputs.append("")
	outputs.append("[过秤](../scripts/play/post_game.gd)时两张照片连信封重 %d 克。附页可以全放，也能全抽出来。[邮资](../scripts/play/local_stamps.gd)按整封信算。准许贴 %d 张以内。每种附件都能从回信里找到去向，贴在最先的那张票会让小满想起别的事。"%[Coach.Mail.INITIAL,Coach.Mail.LIMIT])
	outputs.append("")
	outputs.append("| 另夹带 | 克 | 邮资（角） | 信封背后 | 回话开头 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	for bits in 1<<Coach.Mail.WEIGHT.size():
		var letter=July.LETTER[bits]
		outputs.append("| %s | %d | %d | %s | %s |"%[Coach.Mail.explain(bits) if bits else "无",Coach.Mail.grams(bits),Coach.Mail.price(bits),letter[0],letter[1]])
	outputs.append("")
	outputs.append("| 第一张 | 票面（角） | 课桌前听到的回话 |")
	outputs.append("| --- | --- | --- |")
	for i in Coach.Mail.STAMPS.size():outputs.append("| %s | %d | %s |"%[Coach.Mail.STAMPS[i],Coach.Mail.VALUES[i],Coach.POSTAGE[i].get_slice("|",1)])
	outputs.append("")
	outputs.append("在 [B 错题本](../scripts/ui/july_copy.gd)按 R 细看摆法或贴法，按 F 翻背面。车门和邮筒之前只见到当日的字，交出照片后再翻，才见到上表的回话。")

func rain_report(s):
	outputs.append("")
	outputs.append("## 第四把伞")
	outputs.append("")
	outputs.append("最后一次值日，拎水桶会直接去尾声。拿红伞后还可以回楼上，走到东门才问照片的去处。重走时查看[楼门口台本](../scripts/chapters/rain_walk.gd)、[撑伞与敲盆](../scripts/play/under_one_roof.gd)、[湿袖口](../scripts/play/raindrops.gd)和[借伞簿](../scripts/ui/wet_note.gd)。")
	outputs.append("")
	outputs.append("| 在校门口说 | 留下的约定 | 四年后 | 借伞簿背后 |")
	outputs.append("| --- | --- | --- | --- |")
	var row=s.lines.eaves.back()
	for j in 2:
		var id=row[j+2].trim_prefix("rain_")
		outputs.append("| %s | `rain_reply = %s` | %s | %s |"%[row[j],id,Rain.LATER[id][0].get_slice("|",1),WetNote.back({"rain_reply":id})[0]])
	outputs.append("")
	outputs.append("伞沿在路上留下 %d 处记录，停下不重复计数。能不进雨棚，也能敲出 %d 段不同的回声。选好约定后，`rain_path` 和 `rain_beats` 一起写入。回到旧教室，敲过的四声从窗台响起来。"%[Drip.POSTS.size(),int(pow(3.,Drip.CALL.size()))])
	outputs.append("")
	outputs.append("| 湿了的地方 | 到东门时 |")
	outputs.append("| --- | --- |")
	for i in Drip.LINE.size():outputs.append("| %s | %s |"%[Drip.LABELS[i],Drip.LINE[i][0].get_slice("|",1)])

func check_tube(s):
	var things=Tube.Story.THINGS
	var places=[]
	require(s.lines.get("tile_elbow",[]).count("!tile_scope")==1,"No open view at the stove")
	require(s.lines.get("loft_roof",[]).count("!loft_back")==1,"Missing way down after the cat")
	for table in [Tube.TITLES,Tube.SAID,Tube.TALK,Tube.WITH_HER,Tube.Knock.PITCH,Tube.Reply.WHERE,Tube.Reply.LINES]:
		if not require(table.size()==things.size(),"A view has no note, pitch or reply"):return
	require(Tube.Story.OBJECTS.size()+1==things.size() and things[-1]=="wind","Keep the opening to the empty sky")
	for i in things.size():
		var name=things[i]
		var spot=Tube.Reply.waiting({"pipe_kept":name})
		if not require(spot!="" and not spot in places and spot in Flat.TARGETS and spot in s.lines,"Lost or repeated winter reply "+name):continue
		places.append(spot)
		if not require(Tube.Reply.LINES.has(name) and Tube.Reply.WHERE[name].size()==4,"No winter reply "+name):continue
		check_lines(s,"tile_elbow."+name,Tube.TALK[i]+["陈小满|"+Tube.WITH_HER[i]],"scripts/play/cold_pipe.gd")
		check_lines(s,"pipe_later."+name,Tube.Reply.LINES[name],"scripts/chapters/spring_reply.gd")
		require(Tube.Reply.waiting({"pipe_kept":name,spot:true})==spot,"Previous winter visit locked "+name)
		var data={"tile_elbow":true,"pipe_taps":[],"pipe_kept":name,"pipe_later":spot,spot:true}
		require(Tube.valid(data) and Tube.Reply.waiting(data)=="","Invalid photo after "+spot)

func check_lane(s):
	check_tube(s)
	# The stand-alone route can change the words or cut to July, but it
	# cannot lose the July invitation, the courtyard, or the ride back.
	require(Valley.DAYS.size()==Valley.TITLE.size() and Valley.DAYS.size()==Valley.CLUE.size() and Valley.DAYS.size()==Valley.Sketch.LOC.size(),"Unpaired North Lane map labels")
	for i in Valley.DAYS.size():
		var site=Valley.DAYS[i]
		require(Valley.Route.ENTRIES.count(site)==1 and Valley.parent(site)==i,"Unmapped memory "+site)
	var sides=[]
	for place in Valley.Corners.BACK:
		require(place in Valley.DAYS and place in Valley.Corners.NAMES,"Unmarked street "+place)
		for room in Valley.Corners.BACK[place]:
			require(room in Valley.Route.ENTRIES and room not in Valley.DAYS and room not in sides and room in Valley.Corners.NAMES and room in Valley.Corners.CLUE,"Bad subpage "+room)
			sides.append(room)
	for id in Valley.Corners.WORDS:
		var paper=Valley.Corners.Trail.find(id)
		require(not paper.is_empty() and paper.entry in Valley.Route.ENTRIES and paper.spot!="" and Valley.parent(paper.entry)>=0,"Loose corner "+id)
	for id in Valley.Route.Words.WORDS:
		var p=Valley.Corners.Trail.find(id)
		if not require(not p.is_empty() and p.entry in Valley.Route.ENTRIES,"Missing address "+id):continue
		require(Valley.Route.Words.address(p.spot)==p,"Ambiguous reply trigger "+id)
		require(s.points.has(p.spot) and s.lines.has(p.spot) and p.when!="","Not an encounter "+id)
		var lines=Valley.Route.Words.WORDS[id]
		if not require(lines.size()==4 and lines.all(func(t):return t is String and t.strip_edges()!=""),"Missing message "+id):continue
		require(lines[0].length()<=4 and lines[1].length()<=25 and not lines[1].contains("|"),"Map quote too long "+id)
		for sentence in lines.slice(2):
			require(sentence.count("|")==1 and not sentence.begins_with("!") and sentence.get_slice("|",0)!="" and sentence.get_slice("|",1)!="","Broken reply "+id)
	for site in Valley.Route.ENTRIES:
		require(s.points.has(site) and Book.PAGES.has(site) and Valley.parent(site)>=0,"Missing independent page "+site)
	for site in Valley.Route.CHAPTER:
		var name=Valley.Route.CHAPTER[site]
		require(s.lines.has(site) and s.lines.has(name),"Missing family dialogue "+site+" / "+name)
	for id in ["same_bus","at_work"]:
		var rows=s.lines.get(id,[])
		require(rows.count("!village_day")==1 and rows[-1]=="!north_tip" and "!north_september" not in rows and "!sample_day" not in rows,"July invitation bypasses the bridge in "+id)
	for pair in [["summer_text","same_bus","at_work"],["lane_line","lane_ladle","lane_knock"]]:
		var last=s.lines.get(pair[0],[])
		require(not last.is_empty() and last.back() is Array and last.back().slice(2)==pair.slice(1),"Missing July or winter choice "+pair[0])
	for item in [["lane_ladle","!lane_give","!eve_fire"],["lane_knock","!lane_wait","!lane_tap","!eve_fire"],["fair_arrive","!fair_day","!fair_hello"],["oldfair","!fair_later","!fair_town"],["town_flags","!town_low","!town_shoes","!town_now"],["town_leave","!town_home","!town_cart","!town_bubbles","!town_then"],["lane_supper","!lane_time","!july_day","!north_summer"],["homebus","!husk_board","!husk_window","!husk_roll","!sample_day"],["lane_end","!lane_put"]]:
		var steps=s.lines.get(item[0],[])
		var prev=-1
		for key in item.slice(1):
			require(steps.count(key)==1 and steps.find(key)>prev,"Missing family action "+key+" at "+item[0])
			prev=steps.find(key)
	for id in ["lane_supper","lane_end","homebus"]:
		var last=s.lines.get(id,[])
		require(not last.is_empty() and last[-1]=={"lane_supper":"!north_summer","lane_end":"!lane_put","homebus":"!sample_day"}[id],"Stray dialogue after a change of day in "+id)
	for id in ["lane_ring","lane_line","lane_ladle","lane_knock","lane_open","lane_supper","lane_end"]:
		for key in ["!eve_tv_on","!eve_dial","!north_eaves","!spring_day","!sample_day","!north_september"]:
			require(key not in s.lines.get(id,[]),"Unexpected school cut in "+id)
	require(s.next.get("town_alarm")=="beanmorning" and s.next.get("beanmorning")=="longstreet","The clock must lead back to town")
	require(s.lines.get("town_alarm",[]).count("!bean_day")==1 and s.lines.get("beanmorning",[])[-1].slice(2)==["bean_mum","bean_name"],"Lost dawn")
	for wake in ["bean_name","bean_mum"]:require(s.lines.get(wake,[]).count("!bean_back")==1,"No return from "+wake)
	var gate_steps={"grove_latch":"open","grove_coat":"shake","grove_slab":"play","grove_cup":"drip"}
	for cue in gate_steps:
		var call=gate_steps[cue]
		require(s.points.has(cue) and s.lines.get(cue,[]).count("!grove_"+call)==1,"Missing hillside action "+cue)
	require(s.lines.grove_take[-1].slice(2)==["grove_sis","grove_ours"],"No way to share fruit")
	require(s.lines.get("bean_basin",[]).count("!bean_peel")==1 and s.lines.get("bean_songbook",[]).count("!bean_leaf")==1,"No leaves or milk")
	require(destinations.get("longstreet")==["backhill","waterlane","beanmorning"] and s.next.get("town_sandal")=="waterlane" and s.next.get("waterlane")=="longstreet","Goose lane must return to the bench")
	require(s.lines.get("town_sandal",[]).count("!creek_day")==1 and s.lines.get("waterlane",[]).count("!creek_back")==1,"Broken creek crossing")
	require(s.lines.get("creek_leafboat",[]).count("!creek_float")==1,"No current under leaf")
	require(s.next.get("homebus")=="studio" and s.next.get("studio")=="peachyard" and s.next.get("peachyard")=="dorm" and s.lines.studio[-1]=="!sample_leave","Missing the shop between town and September")
	require(s.lines.peach_album[-1].slice(2)==["peach_school","peach_mum"],"Missing the two students in the album")
	require(s.lines.photo_clip[-1].slice(2)==["photo_knock","photo_stay"],"No one to help Wang Jie")
	for pair in [["photo_camera","!sample_shoot"],["photo_tray","!sample_bath"],["photo_steps","!sample_paste"],["photo_straight","!syrup_arrive"],["photo_lean","!syrup_arrive"],["peach_bowls","!syrup_table"],["peachyard","!syrup_out"]]:
		require(s.lines[pair[0]][-1]==pair[1],"Lost a portrait "+pair[0])
	require(s.next.get("dorm")=="moonoven" and s.next.get("moonoven")=="halfstorey" and s.next.get("halfstorey")=="stand","New Year must fit between the dorm and the last PE lesson")
	require(s.lines.dorm[-1]=="!batch_day" and s.lines.batch_flat==["!loft_day"] and s.lines.loft_spring[0]=="!stand_day","Lost a change of season")
	require(s.lines.moonoven[-1].slice(2)==["batch_me","batch_them"] and s.lines.batch_home[-1]=="!batch_fold","Forgot the mooncake addressee")
	for who in ["batch_me","batch_them"]:
		require(s.lines[who][-1]=="!batch_waiting","Missing batch return "+who)
	for pair in [["batch_turn","!batch_wait"],["batch_wrapping","!batch_wrap"],["batch_crumb","!batch_split"]]:
		require(s.lines[pair[0]][-1]==pair[1],"Bad shop invitation "+pair[0])
	require(s.lines.halfstorey[-1].slice(2)==["loft_alone","loft_pair"],"Lost the half-landing choice")
	require(s.lines.loft_alone[-1]=="!loft_later" and s.lines.loft_pair[-1]=="!loft_later" and s.lines.loft_there[-1]=="!loft_fold","Lost way out of the family flats")
	var joins=Valley.Route.round_trip()
	joins.erase("waterlane")
	joins.erase("beanmorning")
	for i in joins.size()-1:
		if joins[i]!="midnight":require(s.next.get(joins[i])==joins[i+1],"Broken north lane path after "+joins[i])

func lane_report(s):
	outputs.append("")
	outputs.append("## 回北巷")
	outputs.append("")
	outputs.append("按 J 打开[沿河的图](../scripts/ui/river_map.gd)。这一趟另存。词条和落脚点取自同一份图。每次换地方，已做的事和留下的物件随玩家一起走。")
	outputs.append("")
	outputs.append("| 键 | 地点 | 书签 | 图上写的 |")
	outputs.append("| --- | --- | --- | --- |")
	for i in Valley.DAYS.size():
		var names=[]
		for slot in Valley.Route.ENTRIES:
			if Valley.parent(slot)==i:names.append(link(s.origins[slot],slot))
		outputs.append("| %s | %s | %s | %s |"%[Valley.shortcut(i),Valley.TITLE[i],"、".join(names),Valley.CLUE[i]])
	outputs.append("")
	outputs.append("同一个地点里用 ↑↓ 再选一次。以下小路要在这本里走过才能直接回去。")
	outputs.append("")
	for main in Valley.Corners.BACK:
		var paths=[]
		for place in Valley.Corners.BACK[main]:paths.append(Valley.Corners.NAMES[place])
		outputs.append("- "+Valley.Corners.NAMES[main]+"　→　"+"、".join(paths))
	outputs.append("")
	outputs.append("除夕电话换成姑姑从宿舍打来。递给奶奶，暑假会收到一张照片。敲糖盘，间隔留在土电话里。只听姑姑敲，也有后文。人物在书签上的留念由[手绘地图](../scripts/ui/river_ink.gd)逐项读取。")
	outputs.append("")
	for id in Valley.Route.CHAPTER:
		var variant=Valley.Route.CHAPTER[id]
		outputs.append("- "+link(s.origins[id],id)+"　→　"+link(s.origins[variant],variant))
	outputs.append("- 在 "+link(s.origins.homebus,"homebus")+" 把车窗推开或隔雾招手，再接 "+link(s.origins.lane_end,"lane_end")+"。正篇回县城还摄像机，再到九月。")
	outputs.append("- 在回程那页按 R 能换一张便条，回车赴约。按 K 直达 "+link(s.origins.studio,"studio")+"。试光、洗印、捏夹子都能分开玩。选好样片可以和小满回家，或留下来替王杰扶凳子。先跟小满走的人可以从相框回访。")
	outputs.append("- 按 T 单去 "+link(s.origins.peachyard,"peachyard")+"。正篇即使不试光也到这里。扶凳子的是次日早上到，另两种都在傍晚。小院内侧掩门后再进九月。")
	outputs.append("- 按 G 去 "+link(s.origins.dorm,"dorm")+"。从小满家带出来的罐头瓶还在，空手也能借。放下手电能折页，走正篇到毕业，等第二声快门响过，再去合影台找那只瓶子。小满会问起最后留下的图样。")
	outputs.append("- 按 Y 单去 "+link(s.origins.moonoven,"moonoven")+"。合上包袱会回到手记。正篇从三〇六到中秋，再从这里去元旦的家属院。")
	outputs.append("- 按 L 能单去 "+link(s.origins.halfstorey,"halfstorey")+"。走到车库，两个选择都在合上明信片后回到本子。正篇从这里接四月的体育课。")
	outputs.append("")
	outputs.append("### 一小圈天")
	outputs.append("")
	outputs.append("在 "+link(s.origins.tile_elbow,"tile_elbow")+" 反复拿起炉筒，同一本最多留七张。从《回北巷》手记点一张小样，按回车去赴约，或继续正篇走到元旦。去过的家属楼物件也能再看。把[院里的话](../scripts/play/cold_pipe.gd)和[楼里的回答](../scripts/chapters/spring_reply.gd)放在一起校读。最后一列到达时才写进同一本手记。")
	outputs.append("")
	outputs.append("| 当时看见的 | 父子俩的末一句 | 小满怎么接 | 元旦去哪儿 | 写在照片旁 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	for i in Tube.Story.THINGS.size():
		var from=Tube.Reply.WHERE[Tube.Story.THINGS[i]]
		outputs.append("| %s | %s | %s | %s　%s | %s |"%[Tube.TITLES[i],Tube.TALK[i][-1].replace("|","　"),Tube.WITH_HER[i],link(s.origins[from[0]],from[0]),from[2],from[3]])
	outputs.append("")
	outputs.append("### 没做完的事")
	outputs.append("")
	outputs.append("按 H 翻[折角](../scripts/chapters/paper_corners.gd)，E 去找。这里只收录手里放下的事。既没动过，也没人催。")
	outputs.append("")
	outputs.append("| 入口 | 纸条 | 物件 | 折角上的话 |")
	outputs.append("| --- | --- | --- | --- |")
	for id in Valley.Corners.WORDS:
		var paper=Valley.Corners.Trail.find(id)
		outputs.append("| %s | %s | `%s` | %s |"%[link(s.origins[paper.entry],paper.entry),paper.title,paper.spot,Valley.Corners.WORDS[id]])
	outputs.append("")
	outputs.append("### 还有人捎话")
	outputs.append("")
	outputs.append("去过才会有人提。J 图上按 V 翻一句，E 自己走过去。到了物件跟前才会听见回答。自己先找着的，也会把这几句夹进 J → F 的末页。下面 %d 处取自[口信原稿](../scripts/chapters/word_from_home.gd)。试过的事和手上放到一半的事都不在这里。"%Valley.Route.Words.WORDS.size())
	outputs.append("")
	outputs.append("| 入口 | 谁捎来的 | 捎的话 | 走到跟前 | 落脚处 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	for id in Valley.Route.Words.WORDS:
		var p=Valley.Corners.Trail.find(id)
		var letter=Valley.Route.Words.WORDS[id]
		var reply=PackedStringArray()
		for sentence in letter.slice(2):reply.append(sentence.replace("|","　"))
		outputs.append("| %s | %s | %s | %s | %s |"%[link(s.origins[p.entry],p.entry),letter[0],letter[1]," ／ ".join(reply),link(s.origins[p.spot],p.spot)])
	outputs.append("")
	outputs.append("两种答复都会抵达河湾桥。七月二十六日先给奶奶打电话。跟爸爸去送货，会带着他画的路在二十九日回来。换日期时还要核对奶奶的电话、庙坡的馒头铺、摄像机日期、站牌和回程。")

func check(s):
	register_events()
	check_graph(s)
	for id in s.lines:check_lines(s,id,s.lines[id],s.origins[id])
	check_anchors(s)
	check_lab(s)
	check_clock(s)
	check_eaves(s)
	check_tickets(s)
	check_fish(s)
	check_lamp(s)
	check_data(s)
	check_lane(s)
	return failures.is_empty()

func link(path,id):
	return "[`"+id+"`](../"+path+")"

func flow_report(s):
	outputs.append("")
	outputs.append("## 小满的北窗")
	outputs.append("")
	outputs.append("在旧菜站可以径直走去挂黑板。以下用[实际玩法判定](../scripts/play/noon_work.gd)算出代表走法，接到[台本和后来](../scripts/chapters/market_day.gd)与[错题本和洗印](../scripts/ui/lunch_copy.gd)。次数、先后和算盘没有隐藏的好感分。")
	outputs.append("")
	outputs.append("| 门口怎么答 | 之前做了什么 | 牌子 | 七月之前 | 2006 年翻开本子 |")
	outputs.append("| --- | --- | --- | --- | --- |")
	var line=PackedByteArray()
	for i in Work.POINTS:line.append(roundi(Work.CENTER+Work.width_at(i)))
	for option in 2:
		for sample in 2:
			var r={"noon_voice":"help" if option==0 else "chalk"}
			var note="不动凳子" if option==0 else "没留能放下一整张画的兜"
			if sample and option==0:
				r.noon_seats=Work.swap(Work.START,1,2)
				note=Work.marks(r)[0]
			if sample and option==1:
				r.noon_stitch=line
				note=Work.marks(r)[0]
			var how=Work.result(r)
			var phrase=Market.LINES.noontable[-1][option]
			outputs.append("| %s | %s | %s | %s | %s |"%[phrase,note,Work.LABEL[how],Work.RESULT[how],Market.AFTER[how][0].get_slice("|",1)])
	outputs.append("")
	outputs.append("五月写过牌子的人，在毕业前的教室里看见装粉笔头的碗，成年后可以拜托门卫捎回，或去旧菜站。在北窗前又能选择等到换班或约明早。直接选读尾声、旧版存档没有这段经历时，不加这份记忆。单独选读北窗有独立开场。")
	outputs.append("")
	outputs.append("## 插入回话的位置")
	outputs.append("")
	outputs.append("台本在原句处写一对名称和台词，程序凭名称找到插入点。改动句子后请检查右栏的回应是否依然读得通。")
	outputs.append("")
	outputs.append("| 场次 | 位置 | 紧邻的台词 | 可能回应的脚本 |")
	outputs.append("| --- | --- | --- | --- |")
	for id in s.anchors:
		var row=s.anchors[id]
		var files=[]
		for path in replies[id]:files.append(link(path,path.get_file().get_basename()))
		outputs.append("| %s | `%s` | %s | %s |"%[link(s.origins[row[0]],row[0]),id,row[1].replace("|","　")," · ".join(files)])

func build(s):
	var meta=numbers(choices.size(),seen.size(),chapter.size())
	outputs.append("# 场次与分歧")
	outputs.append("")
	outputs.append("含剧透。由[章节装配](../scripts/chapters/scenario.gd)、[时刻表](../scripts/chapters/timetable.gd)、[场次资料](../scripts/chapters/atlas_data.gd)和[剧情检查](../tools/plot_index.gd)生成。改源文件后重建。人物动机与未落地的设想另见[全篇设计](全篇设计.md)。")
	outputs.append("")
	outputs.append("共 %d 段登记台本，%d 处台本内二选一，%d 种在台本或手上物件中直接调用的指令。临场插入的句子、物件状态与按键操作单独计算，表中行数不表示游玩时间。"%[s.lines.size(),meta.choices,meta.cues])
	outputs.append("")
	outputs.append("## 开口时")
	outputs.append("")
	outputs.append("| 台本 | 上一句 | 第一项 | 接往 | 第二项 | 接往 |")
	outputs.append("| --- | --- | --- | --- | --- | --- |")
	for pick in choices:
		var row=pick[2]
		outputs.append("| %s | %s | %s | %s | %s | %s |"%[link(pick[3],pick[0]),pick[1],row[0],link(s.origins[row[2]],row[2]),row[1],link(s.origins[row[3]],row[3])])
	lab_report(s)
	clock_report()
	fish_report()
	lamp_report()
	rain_report(s)
	coach_report(s)
	ticket_report()
	flow_report(s)
	lane_report(s)
	outputs.append("")
	outputs.append("## 走到哪里")
	outputs.append("")
	outputs.append("每行第一条路是默认去处。能绕过的地方还列出别的去向。操场上两张回执相互替代，去录音机听过才能再回来填表。各场书签、地图与口袋入口见[章节索引](章节索引.md)。")
	for i in Book.CHAPTERS.size():
		outputs.append("")
		outputs.append("### "+Book.CONTENTS[i][1]+"　"+Book.CONTENTS[i][2])
		outputs.append("")
		outputs.append("| 操作点 | 日期 | 场地 | 主要说话人 | 直接台词 | 默认与分路 |")
		outputs.append("| --- | --- | --- | --- | ---: | --- |")
		for id in Book.CHAPTERS[i].split(" ",false):
			var path=link(s.origins.get(id,s.landmarks[id]),id)
			var to=destinations.get(id,[]).duplicate()
			if id in Book.ENDINGS and not to.is_empty():to.append("收束")
			if s.extensions.has(id):path+=" · "+link(s.extensions[id],"续")
			outputs.append("| %s | %s | %s | %s | %d | %s |"%[path,anchors[id][0],anchors[id][1],"、".join(actors.get(id,[])),counts.get(id,[0])[0]," 或 ".join(to) if to.size() else "收束"])
	outputs.append("")
	outputs.append("## 补段与现场回应")
	outputs.append("")
	outputs.append("| 台本 | 说话人 | 直接台词 | 调用的演出 |")
	outputs.append("| --- | --- | ---: | --- |")
	for id in s.lines:
		if not chapter.has(id):outputs.append("| %s | %s | %d | %s |"%[link(s.origins[id],id),"、".join(actors[id]),counts[id][0]," · ".join(counts[id][1])])
	return "\n".join(outputs)+"\n"

extends RefCounted
# Can be checked before loading a single mesh. References come from the
# same constant maps used by main. No handwritten duplicate dialogue list.
const Scenario=preload("res://scripts/chapters/scenario.gd")
const Book=Scenario.Book
const Atlas=preload("res://scripts/chapters/atlas_data.gd")
const Kit=preload("res://scripts/play/things.gd")
const OUTPUT="res://docs/场次与分歧.md"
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
	cues_for("chapters/eve","event")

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
			if id!="lastglass":require(destinations.has(id),"Missing exit "+id)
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
		while cursor!="lastglass" and s.next.has(cursor) and not walked.has(cursor):
			walked[cursor]=true
			cursor=s.next[cursor]
		require(cursor=="lastglass","Blocked default route at "+id+" -> "+cursor)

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
	for person in Atlas.THREAD:
		var links={}
		for key in person[2].split(" ",false):
			require(not links.has(key) and Atlas.QUESTION.has(key),"Unknown or duplicate scene on "+person[0]+" / "+key)
			links[key]=true
	for id in s.points:
		var p=s.points[id]
		require(p.size()==4 and p[0] is Vector3 and p[0].is_finite() and p[1] is String and p[2] is String and (p[3]>0 or (id in Book.RIDING and p[3]==0 and not p[2].is_empty())),"Invalid spot "+id)
	for id in Kit.USES:
		var act=Kit.USES[id]
		for key in act[0].split(" ",false):
			var visit={"read":{"cap":true,"red_loop":true},"phase":key,"west":{"active":key=="west"}}
			require((key=="west" or gear.has(key)) and act[1] in Kit.carry(visit),"Unavailable "+act[1]+" for "+id+" / "+key)
		check_lines(s,"I · "+id,act[6],"scripts/play/things.gd")

func check(s):
	register_events()
	check_graph(s)
	for id in s.lines:check_lines(s,id,s.lines[id],s.origins[id])
	check_data(s)
	return failures.is_empty()

func link(path,id):
	return "[`"+id+"`](../"+path+")"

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
			var to=destinations.get(id,[])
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

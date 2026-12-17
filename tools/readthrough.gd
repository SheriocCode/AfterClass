extends SceneTree
# Build a self-contained reading copy from fresh school and family QA histories.
# The package carries no manuscript, editor or HTML. Only the test driver
# prints marked rows and only with the explicit read-through option.
const Book=preload("res://scripts/chapters/timetable.gd")
const Scenario=preload("res://scripts/chapters/scenario.gd")
const Atlas=preload("res://scripts/chapters/atlas_data.gd")
const Note=preload("res://scripts/chapters/paper_trail.gd")
const Catalog=preload("res://tools/manifest.gd")
const Ending=preload("res://scripts/play/memory.gd")
const OUT="res://build/AfterClass-v%s-Readthrough.html"
const PAGES=["first","first-back","second","second-back","porter","porter-second","river-give","river-wait"]
const FAMILY=preload("res://scripts/chapters/byway.gd")
const BEGIN="READ_ROWS "
const END="READ_END "
var origin=preload("res://tools/line_index.gd").new()
var tags={}
var failed=false
var total=0
var scene=Scenario.new()

func require(test,why):
	if not test:
		failed=true
		push_error("Read-through "+why)
	return test

func sections():
	var stop_names={}
	var sites={}
	var slips={}
	var result=[]
	for set_of_stops in Book.STOPS:
		for entry in set_of_stops:stop_names[entry[0]]=entry[1]
	for place in Atlas.PLACE:
		for step in place[0].split(" ",false):sites[step]=place
	for pile in Note.PILES:
		for note in pile.notes:
			if not slips.has(note.entry):slips[note.entry]=[]
			slips[note.entry].append([note.title,note.script,note.qa,note.when])
	var edges=Book.routes()
	for i in Book.CHAPTERS.size():
		var section={"label":Book.CONTENTS[i][1],"title":Book.CONTENTS[i][2],"pages":[]}
		var memory=""
		for key in Book.CHAPTERS[i].split(" ",false):
			if stop_names.has(key):memory=stop_names[key]
			if not require(scene.points.has(key) and sites.has(key),"missing scene metadata "+key):continue
			var point=scene.points[key]
			var words=stop_names.get(key,point[1])
			if words=="":words=Book.PAGES.get(key,key)
			var page={"id":key,"name":words,"place":sites[key][2],"date":sites[key][1],"at":memory,
				"moves":edges.get(key,[]),"slips":slips.get(key,[]),"book":Book.PAGES.get(key,""),
				"owner":scene.origins.get(key,scene.landmarks.get(key,"")),"action":point[1]}
			tags[key]=page
			section.pages.append(page)
		result.append(section)
	return result

func unpack_log(file,name):
	var page=[]
	var meta={}
	var doc=FileAccess.open(file,FileAccess.READ)
	if not require(doc!=null,"missing log "+file):return {}
	while doc.get_position()<doc.get_length():
		var line=doc.get_line()
		if line.begins_with(BEGIN):
			var short=JSON.parse_string(line.trim_prefix(BEGIN))
			if not require(short is Array and not short.is_empty() and meta.is_empty(),"malformed rows in "+file):return {}
			page.append_array(short)
		if line.begins_with(END):
			var receipt=JSON.parse_string(line.trim_prefix(END))
			if not require(receipt is Dictionary and meta.is_empty(),"missing or repeated receipt"):return {}
			meta=receipt
	if not require(not page.is_empty() and meta.get("length")==page.size(),"truncated "+file):return {}
	var choices=0
	var by_id={}
	var order=[]
	var people={}
	for i in page.size():
		var row=page[i]
		if not require(row is Array and row.size() in [4,5] and tags.has(row[0]),"unknown phase in "+str(row)):return {}
		var id=row[0]
		if not by_id.has(id):by_id[id]=[]
		if order.is_empty() or order.back()!=id:order.append(id)
		people[row[2]]=people.get(row[2],0)+1
		total+=1
		var line=[row[2],row[3],i+1,row[1]]
		if row.size()==5:
			if not require(row[4] is Array and row[4].size()==2 and row[3] in row[4],"choice lost on line "+str(i+1)):return {}
			if id=="beanmorning":require(row[2]=="陈小满","A child speaks for herself in "+file)
			choices+=1
			line.append(row[4])
		origin.index(row)
		by_id[id].append(line)
	require(meta.get("choices")==choices,"choice count in "+file)
	if not name.ends_with("-back"):
		var called=name in ["second","porter-second","river-wait"]
		require(meta.flags.get("pipe_kept")==("kite" if called else "cuff"),"Missing spring view "+file)
		require(meta.flags.get("pipe_taps",[]).size()==(0 if called else 3),"Rhythm in the stovepipe "+file)
		require(meta.flags.get("pipe_later")==("loft_strip" if called else "loft_two"),"Missing winter answer "+file)
		require(meta.flags.get("patch_warm")==("paw" if called else "flower") and meta.flags.get("patch_light")==(not called) and meta.flags.get("patch_rice")== (1 if called else 2),"Lost the egg "+file)
		require(meta.flags.get("grove_game")==("red" if called else "both"),"Apricot pits "+file)
		require(meta.flags.get("grove_water")== (1 if called else 7),"Mug "+file)
		require(meta.flags.get("grove_share")==("ours" if called else "sis"),"Blemished fruit "+file)
		require(meta.flags.get("grove_yield",[]).count(true)==(2 if called else 5),"Jacket "+file)
		require(meta.flags.get("bean_call")==("name" if called else "mum"),"Dawn name "+file)
		require(meta.flags.get("bean_share")==("keep" if called else "nibble"),"Dawn basin "+file)
		require(meta.flags.get("bean_song",[]).size()==(3 if called else 4),"Dawn leaves "+file)
		require("beanmorning" in meta.pages and not by_id.get("beanmorning",[]).is_empty(),"Missing dawn "+file)
	else:require(not meta.flags.has("bean_call") and "beanmorning" not in meta.pages,"Spurious dawn "+file)
	if name.begins_with("river-"):
		var answer=name.trim_prefix("river-")
		require(meta.get("family")==true and meta.flags.get("lane_reply")==answer and meta.flags.get("lane_round")==true,"wrong trip "+file)
		require(meta.get("title")==("敲糖盘" if answer=="wait" else "举听筒"),"wrong family title "+file)
		require(meta.flags.get("creek_leaf")==("keep" if answer=="wait" else "send"),"Lost leaf "+file)
		require(meta.flags.get("creek_touch")==("sleeve" if answer=="wait" else "through"),"Lost minnow "+file)
		require(meta.flags.get("creek_first")==("sold" if answer=="wait" else "borrow"),"Lost second question "+file)
		require(meta.pages==FAMILY.round_trip()+["studio","peachyard","dorm","moonoven","halfstorey"],"lost a family stop in "+file)
		require(meta.flags.get("photo_for")==("glass" if answer=="wait" else "door") and meta.flags.get("peach_out"),"Lost the family outing "+file)
		require(meta.flags.get("jar_seen")==("whale" if answer=="wait" else "bus"),"Lost the lamp in the family album "+file)
		require(order.slice(-6)==["homebus","studio","peachyard","dorm","moonoven","halfstorey"],"album visit lost in "+file)
		for visit in ["moonoven","halfstorey"]:
			var dialogue=by_id.get(visit,[])
			var opening=scene.lines["batch_first" if visit=="moonoven" else "loft_first"][0]
			require(not dialogue.is_empty() and dialogue[0][0]+"|"+dialogue[0][1]==opening,"Missing arrival in "+visit)
		require(meta.flags.get("batch_for")==("them" if answer=="wait" else "me"),"Missing parcel "+file)
		require(meta.flags.get("loft_exit")==("pair" if answer=="wait" else "alone"),"Missing New Year "+file)
		require(not people.has("校内广播"),"school announcement escaped into family route "+file)
	else:
		require(meta.get("family",false)==false and meta.get("title")==Ending.ending(meta.heard,meta.truth),"wrong title in "+file)
		require(meta.flags.get("loft_exit") in ["alone","pair"],"Missing stairway choice "+file)
		require(meta.flags.get("sill_pair",[]).size()==(0 if name=="second-back" else 2),"Glass pairing lost "+file)
		var alone=meta.flags.get("loft_exit")=="alone"
		require(meta.flags.get("loft_page")==([0.,1.,0.] if alone else [1.,0.,1.]),"Lost the three pictures "+file)
		require(meta.flags.has("loft_ate")==alone,"Unexpected pear "+file)
		var next=meta.pages.find("dorm")
		require(next>=2 and meta.pages.slice(next-2,next)==["studio","peachyard"] and meta.flags.get("peach_out")==true,"The camera bag must not skip the yard "+file)
		var stayed=name in ["second","second-back","porter-second"]
		var photo=not name.ends_with("-back")
		require(meta.flags.get("photo_spoken",false)==(name=="porter"),"Missing the unprinted portrait in "+file)
		if photo:
			require(meta.flags.get("photo_for")==("glass" if stayed else "door"),"The wrong walk home "+file)
			require(meta.flags.get("peach_name")==("mum" if stayed else "school") and meta.flags.get("peach_jar")==true,"Missing summer album "+file)
			require(meta.flags.get("peach_served")=={"first":"apron","second":"her","porter":"cup","porter-second":"me"}[name],"A different bowl "+file)
			if stayed:
				require(meta.flags.get("photo_tabs")==15 and meta.flags.get("photo_pasted")==("straight" if name=="second" else "lean"),"Lost the sign off "+file)
		else:
			require(not meta.flags.has("photo_for") and not meta.flags.has("peach_served") and not meta.flags.has("peach_jar"),"Unexpected print or jar "+file)
		var jar={"first":"yard","porter":"bus","first-back":"whale"}.get(name,"")
		require(meta.flags.get("jar_seen","")==jar,"Lost the dorm ceiling "+file)
		require(meta.flags.get("photo_timer",false),"Missing second shutter "+file)
		require(meta.flags.get("dorm_ticket",false)==(name=="porter"),"Spare seat "+file)
		require(meta.flags.get("gate_boat",false)==(jar!="") and meta.flags.get("gate_jar",false)==(jar!=""),"A different night in 306 "+file)
		var doubled=by_id.get("lastglass",[]).any(func(row):return row[1].contains("两只篮筐"))
		require(doubled==(name=="porter"),"The pane must come from this boat "+file)
		require(next>=0 and meta.pages.slice(next,next+4)==["dorm","moonoven","halfstorey","stand"],"Missing autumn or new year "+file)
		require(meta.flags.get("batch_for")==("me" if alone else "them"),"Lost parcel "+file)
		var helped=not name.ends_with("-back")
		require(meta.flags.get("batch_gold",[]).size()==(24 if helped else 0),"Lost trays "+file)
		require(meta.flags.get("batch_piece")==(("hers" if alone else "paper") if helped else null),"Lost kernel "+file)
		require(meta.flags.get("batch_knot")==(("bottom" if alone else "top") if helped else null),"Lost bow "+file)
		if name.begins_with("porter"):
			var talk="hear" if name=="porter" else "hush"
			require(meta.flags.get("porter_asked")==talk and "gatehouse" in meta.pages and "roll" not in meta.pages,"wrong meeting "+file)
			require(by_id.get("roll",[]).is_empty() and by_id.get("player",[]).is_empty(),"schoolyard in daytime "+file)
			meta.title+=" · 传达室"
		else:require("roll" in meta.pages and "gatehouse" not in meta.pages,"lost night meeting "+file)
	meta.content=by_id
	meta.order=order
	meta.people=people
	return meta

# These scenes begin at a map entry or the luggage bench. Keep their line
# numbers and choices out of the eight runs that really went end to end.
const SIDEWAYS={
	"ice_box":["village","河湾桥边的小卖部","M　7　暑假 · 一起回村。过桥前去小卖部，把冰柜门拉开。"],
	"mill_press":["apricot","十三号院的面案","M　7　北巷十二号。敲开对面的红铁门，进院帮忙摇三把面。"],
	"mill_pool":["apricot","井台边的搪瓷盆","M　7　北巷十二号。敲十三号的门，到井台边用勺子等一等。"],
	"parcel_lift":["longstreet","长街东头的三轮","J　0　E。从还没坐过三轮的那册出发，到行李凳上拿纸包。回镇上，走到街东头。"],
	"teastall":["sendoff","车站的茶叶蛋","M　8　第一班车或六角邮票。沿站棚走到最外头，敲一敲锅沿。"]}

func mark_answer(selected,key,trigger,side):
	# The same words on the desk and in the porter's office have
	# different consequences. Count each script entry separately.
	var sites=origin.replies.get(key,[])
	if sites.size()>1:sites=sites.filter(func(site):return site.from==trigger)
	if not require(sites.size()==1 and side in [0,1],"unclear choice "+trigger+" "+key):return
	var address=sites[0].from+"|"+key
	selected[address]=selected.get(address,0)|(1<<side)

func side_notes(folder,reads):
	var extra={}
	var selected={}
	for run in reads:
		for rows in run.content.values():
			for line in rows:
				if line.size()!=5:continue
				var key="|".join(line[4])
				mark_answer(selected,key,line[3],line[4].find(line[1]))
	var counts=origin.count.duplicate(true)
	for side in 2:
		var file=folder+"/side-"+str(side+1)+".log"
		var doc=FileAccess.open(file,FileAccess.READ)
		if not require(doc!=null,"missing "+file):return {}
		var seen=[]
		var ended=false
		while doc.get_position()<doc.get_length():
			var s=doc.get_line()
			if s.begins_with("SIDE_READ_PASS "):
				require(not ended and s=="SIDE_READ_PASS %d %d"%[side+1,SIDEWAYS.size()],"wrong short walk "+file)
				ended=true
			if not s.begins_with("SIDE_ROWS "):continue
			var rows=JSON.parse_string(s.trim_prefix("SIDE_ROWS "))
			if not require(not ended and rows is Array and rows.size()>=3,"bad excerpt "+file):return {}
			var choice=""
			var trigger=""
			var act=""
			var pick=-1
			var text=[]
			for j in rows.size():
				var row=rows[j]
				if not require(row is Array and row.size() in [4,5] and SIDEWAYS.has(row[1]),"bad excerpt line "+file):return {}
				if j==0:
					trigger=row[1]
					act="mailbox" if side and trigger=="teastall" else SIDEWAYS[trigger][0]
					require(not trigger in seen,"duplicate "+trigger)
					seen.append(trigger)
				require(row[0]==act and row[1]==trigger,"mixed short scenes in "+file)
				if row.size()==5:
					if not require(pick<0 and row[4] is Array and row[4].size()==2 and row[3]==row[4][side],"unplayed option in "+file):return {}
					choice="|".join(row[4])
					var sites=origin.replies.get(choice,[])
					require(sites.any(func(n):return n.from==trigger),"wrong prompt "+trigger)
					pick=j
				origin.index(row)
				text.append([row[2],row[3]])
			if not require(pick>0 and pick<rows.size()-1,"missing answer or response "+trigger):return {}
			if not extra.has(choice):extra[choice]={"id":trigger,"title":SIDEWAYS[trigger][1],"entry":SIDEWAYS[trigger][2],"sides":[]}
			require(extra[choice].id==trigger and extra[choice].sides.size()==side,"unpaired "+trigger)
			extra[choice].sides.append({"scene":act,"chosen":pick,"lines":text})
			mark_answer(selected,choice,trigger,side)
		require(ended and seen.size()==SIDEWAYS.size(),"truncated short walk "+file)
	for key in origin.replies:
		for site in origin.replies[key]:
			var address=site.from+"|"+key
			require(selected.get(address,0)==3,"missing a response to "+address)
	# Keep trace source links for the supplementary lines but do not add
	# these encounters to the spoken totals for the full routes.
	origin.count=counts
	if not failed:print("SIDE_CHECK_OK ",extra.size()," scenes, ",origin.replies.size()," pairs at ",selected.size()," prompts")
	return extra

func _initialize():
	var args=OS.get_cmdline_user_args()
	var check=RegEx.new()
	check.compile("^release-[0-9]{8}-[0-9]{6}-[0-9]{3}$")
	var with_sides=args.size()==2 and args[1]=="--sides"
	if not require((args.size()==1 or with_sides) and check.search(args[0])!=null,"needs the current local QA folder"):
		quit(2)
		return
	scene.load_chapters()
	var blocks=sections()
	origin.setup(scene,Catalog.files())
	var reads=[]
	var titles={}
	var all_pages={}
	var appeared={}
	for name in PAGES:
		var trace=unpack_log("res://.test/"+args[0]+"/"+name+".log",name)
		if failed:break
		require(not titles.has(trace.title),"duplicate ending")
		titles[trace.title]=true
		reads.append(trace)
		if not name.begins_with("river-"):
			for id in trace.pages:all_pages[id]=true
		for id in trace.order:appeared[id]=true
	if failed:
		quit(2)
		return
	var extra=side_notes("res://.test/"+args[0],reads) if with_sides else {}
	for reason in origin.invalid:require(false,reason)
	var found=origin.count.dialogue+origin.count.pair+origin.count.words+origin.count.choice
	require(found+origin.count.template==total,"Untraced spoken lines")
	for id in Book.PAGES:require(all_pages.has(id),"no fresh save at "+id)
	var text=FileAccess.get_file_as_string("res://tools/reading.html")
	require(text.count("@@MANUSCRIPT@@")==1,"reading template")
	if failed:
		quit(2)
		return
	var data={"version":Catalog.VERSION,"book":blocks,"scans":reads,"notes":extra,"replies":origin.replies,"source":origin.used,"kind":origin.detail,"forms":origin.count,"count":total,"exact":found}
	var clean=JSON.stringify(data).replace("<","\\u003c").replace(">","\\u003e").replace("&","\\u0026")
	var out=OUT%Catalog.VERSION
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var html=text.replace("@@MANUSCRIPT@@",clean)
	var target=FileAccess.open(out,FileAccess.WRITE)
	if not require(target!=null,"output path"):
		quit(2)
		return
	target.store_string(html)
	target.close()
	require(FileAccess.get_file_as_string(out)==html,"short write")
	if not failed:print("READ_THROUGH_OK ",reads.size()," routes, ",total," lines, ",found," literal matches, ",origin.count.template," template matches, ",appeared.size()," speaking stages, ",all_pages.size()," saves")
	quit(2 if failed else 0)

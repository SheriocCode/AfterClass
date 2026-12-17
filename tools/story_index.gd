extends SceneTree
# Build the same phase graph the game uses. The chapter list and save slots
# live in the game, so editing a hand-maintained count cannot make a test pass.
const Program=preload("res://scripts/main.gd")
const Book=preload("res://scripts/chapters/timetable.gd")
const Memory=preload("res://scripts/play/memory.gd")
const Writer=preload("res://tools/report.gd")
const Audit=preload("res://tools/plot_index.gd")
const OUTPUT="res://docs/章节索引.md"
const Games=preload("res://tools/activity_index.gd")
var failed=false
var game
var report=PackedStringArray()

func _initialize():call_deferred("run")
func require(value,detail):
	if not value:
		failed=true
		push_error("Story index: "+detail)

func run():
	game=Program.new()
	game.preview_save=true
	root.add_child(game)
	game.testing=true
	game.last_bus.install(game)
	var count=Book.CONTENTS.size()
	require(count==Book.STOPS.size() and count==Book.CHAPTERS.size(),"chapter list lengths")
	var all={}
	var previews={}
	var grouped=[]
	var games=Games.new()
	for i in count:
		var row=Book.CONTENTS[i]
		var ids=Book.CHAPTERS[i].split(" ",false)
		require(ids[0]==row[0] and Book.STOPS[i][0][0]==row[0],row[2]+" must start at "+ids[0])
		for id in ids:
			require(not all.has(id),"duplicate phase "+id)
			var separate=id in Book.RIDING and game.saturday.has_method("pedal")
			if id=="breakfast":separate=game.meal.TARGETS.has(id) and game.meal.has_method("use")
			require(game.spots.has(id) and (game.story.has(id) or separate),"missing prompt or text for "+id)
			all[id]=true
		for stop in Book.STOPS[i]:
			var id=stop[0]
			require(id in ids and not previews.has(id),"misplaced stop "+id)
			require(id=="stop" or Book.PAGES.has(id),"no restore point "+id)
			previews[id]=stop[1]
		grouped.append(ids)
	games.scan(game.scenario,all)
	for issue in games.failures:require(false,issue)
	for id in Book.PAGES:require(all.has(id),"unlisted checkpoint "+id)
	var places={}
	var people={}
	var uses={}
	var atlas=game.ui.atlas
	var threads=preload("res://scripts/ui/threads.gd")
	for site in atlas.county.PLACES:
		if site.size()!=6 or not site[5] is Dictionary or not site[5].has_all(["lane","me","paste","margin","post"]):
			require(false,"Missing county pin information for "+site[0])
			continue
		var meta=site[5]
		require(meta.post is Array and meta.post.size()==2 and meta.post.all(func(line):return line is String and not line.is_empty() and line.length()<=22),"Missing or long postcard lines for "+site[0])
		require(meta.margin is Array and meta.margin.size()==3 and atlas.county.Items.USES.has(meta.margin[0]),"No pocket margin for "+site[0])
		require(meta.me is Vector2 and meta.paste is Vector2 and meta.lane is Array and meta.lane.all(func(p):return p is Vector2 and p.is_finite()),"Bad county coordinates "+site[0])
		var pos=site[2]+meta.paste
		require(atlas.ink.BOUNDS.has_point(pos),"Outside photo margin "+site[0])
		for other in atlas.county.PLACES:
			var half=Vector2(14*other[0].length(),18)
			var label=Rect2(other[2]+other[3]-Vector2(0,9)-half,half*2.)
			require(not label.intersects(Rect2(pos-Vector2(47,36),Vector2(94,72))),site[0]+" photo overlaps "+other[0])
		for key in site[1].split(" ",false):
			require(not places.has(key) and (Book.PAGES.has(key) or key=="stop"),"misplaced stop on county map "+key)
			places[key]=site[0]
	for key in Book.PAGES:require(places.has(key),"missing county map entry "+key)
	for person in threads.THREAD:
		for key in person[2].split(" ",false):
			require(places.has(key) and threads.QUESTION.has(key),"orphaned people link "+key)
			if not people.has(key):people[key]=[]
			people[key].append(person[0])
	for key in Book.TIMES:require(previews.has(key) or people.has(key) or places.has(key),"orphaned time label "+key)
	var things=game.ui.pocket.Notes
	for use_id in things.USES:
		var act=things.USES[use_id]
		require(things.OBJECT.has(act[1]) and game.snd.bank.has(act[5]),"pocket item "+use_id)
		var spot=act[2]
		require((game.west.OBJECTS if act[0]=="west" else game.spots).has(spot),"pocket landmark "+use_id)
		for key in act[0].split(" "):
			require(key=="west" or all.has(key),"orphaned pocket action "+use_id)
			if not uses.has(key):uses[key]=[]
			var name=things.OBJECT[act[1]][0]
			uses[key].append(name+" · "+act[3])
	for id in all:
		if id in Book.ENDINGS:continue
		if game.next.has(id):require(all.has(game.next[id]),"unlisted destination for "+id)
	report.append("# 放学以后 · 章节与回读索引")
	report.append("")
	report.append("从 [游戏内时刻表](../scripts/chapters/timetable.gd) 和主场景载入。修改剧情后运行 [生成脚本](../tools/story_index.gd)，手工笔记写在 [全篇设计](全篇设计.md)。")
	report.append("")
	report.append("共 %d 章，%d 个记忆位置，%d 个按章选读入口，%d 个独立书签。记忆位置包括可选回头路，不能据此推算单次游玩时长。"%[count,all.size(),previews.size(),Book.PAGES.size()])
	report.append("")
	report.append("标题或自由行走时按 M，数字 0 至 9 翻章，方向键上下选择同章小站，E 进入。长章、人物和地点页可点页名或按 PgUp / PgDn 翻页。Tab 切到人物，G 按地点，N 在身边的平面图上看小物件。表中空格表示这一刻没有相应入口。标识符沿用旧存档。")
	report.append("")
	report.append("G 图上有 %d 处地点，含单独探索的西楼和 %d 处故事时刻。表中 I 列列出可以在对应场景里按 R 试的小事，有些做一次便不会再出现。%d 件随身物，%d 种用法。"%[atlas.county.PLACES.size(),places.size(),things.OBJECT.size(),things.USES.size()])
	report.append("")
	report.append("### 图上的折页")
	report.append("")
	report.append("| 章、人物或地点 | 从左到右，页名和第一站 |")
	report.append("| --- | --- |")
	for owner in Audit.Atlas.FOLDS:
		var starts=Audit.Atlas.FOLDS[owner].map(func(first):return "%s `%s`"%[first[1],first[0]])
		report.append("| "+owner+" | "+" · ".join(starts)+" |")
	report.append("")
	report.append("V 收到[课间纸条](玩法与回响.md)。下表按到达场景归类，每章的脚本链接由台本、交互点、纸条和这些文件直接引用的组件生成。")
	for i in count:
		var row=Book.CONTENTS[i]
		report.append("")
		report.append("## %d · %s　%s"%[i,row[2],row[3]])
		report.append("")
		report.append(games.chapter_files(grouped[i],game.scenario))
		report.append("")
		report.append("| 位置 | M 选读 | 续玩书签 | 对准时显示 | G 县城 | Tab 人物 | I 口袋 | V 纸条 |")
		report.append("| --- | --- | --- | --- | --- | --- | --- | --- |")
		for id in grouped[i]:
			var prompt=game.spots.get(id,["",""])[1]
			if prompt=="":prompt=game.spots[id][2]
			report.append("| `%s` | %s | %s | %s | %s | %s | %s | %s |"%[id,previews.get(id,""),Book.PAGES.get(id,""),prompt.replace("|"," / "),places.get(id,""),"、".join(people.get(id,[])),"、".join(uses.get(id,[])),games.str_for(id)])
	report.append("")
	report.append("## 四份回忆")
	report.append("")
	report.append("广播原带和校门口的谈话，影响周一那一小段回忆，决定尾声标题。其他变化见[叙事设计](全篇设计.md)。")
	report.append("")
	report.append("| 录音机 | 推车时 | 尾声 | 周一传回的话 |")
	report.append("| --- | --- | --- | --- |")
	for heard in [true,false]:
		for spoke in [true,false]:
			var k=Memory.ending(heard,spoke)
			var ending=Memory.afterword(heard,spoke)
			var p0=ending[ending.size()-1].split("|")[1]
			require(game.ui.stack.PAIR.has(k),k+" missing ending")
			report.append("| %s | %s | %s | %s |"%["听完" if heard else "走过","说出来" if spoke else "没说完",k,p0])
	report.append("")
	report.append("## 旁路")
	report.append("")
	report.append("西楼可以从标题单独进，也可以从主线中途借道。雨廊、借阅室、播音室、暗房、球台和水面用[同一套场景](../scripts/world/west.gd)。互动由[课间脚本](../scripts/play/recess.gd)和[公示栏](../scripts/play/backboard.gd)接回主线。西楼口袋互动有"+"、".join(uses.get("west",[]))+"。")
	var audit=Audit.new()
	audit.check(game.scenario)
	for message in audit.failures:require(false,message)
	if not failed:
		require(Writer.up_to_date(OUTPUT,"\n".join(report)+"\n"),"regenerate "+OUTPUT)
		require(Writer.up_to_date(Audit.OUTPUT,audit.build(game.scenario)),"regenerate "+Audit.OUTPUT)
		require(Writer.up_to_date(Games.OUTPUT,"\n".join(games.index)+"\n"),"regenerate "+Games.OUTPUT)
		require(Writer.up_to_date(Games.GUIDE,games.guide),"regenerate "+Games.GUIDE)
		var stats=audit.numbers(audit.choices.size(),audit.seen.size(),all.size())
		stats.invites=games.total
		stats.spots=games.pointed
		print("STORY_COUNTS ",JSON.stringify(stats))
	if not failed:print("TIMETABLE_OK ",count," phases=",all.size()," stops=",previews.size()," pages=",Book.PAGES.size())
	game.score.stop()
	root.remove_child(game)
	game.free()
	await process_frame
	quit(2 if failed else 0)
